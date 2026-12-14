// Callable functions for the admin portal (admin/). Each one checks the
// caller's `role` claim; see src/roles.js and firebase/firestore.rules.
import { setGlobalOptions } from 'firebase-functions';
import { HttpsError, onCall, onRequest } from 'firebase-functions/https';
import { onSchedule } from 'firebase-functions/scheduler';
import { defineBoolean, defineSecret, defineString } from 'firebase-functions/params';
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';

import { requireAdmin, requireString } from './src/roles.js';
import { listUsers, setUserRole } from './src/users.js';
import { removePackage } from './src/packages.js';
import { verifyPurchase as verify } from './src/purchases.js';
import { deleteAccount } from './src/account.js';
import { computeTrending, publishScheduled, recordUsage } from './src/stats.js';
import {
  FALLBACK_INDEX,
  articleHead,
  articleIdFromPath,
  articleMeta,
  buildSitemap,
  injectIntoIndex,
  originOf,
  robotsTxt,
} from './src/seo.js';
import {
  handleWebhook,
  paypalClient,
  syncExpiring,
  verifyPaypalSubscription as verifyPaypal,
} from './src/paypal.js';

initializeApp();
setGlobalOptions({ maxInstances: 5 });

export const adminListUsers = onCall(async (request) => {
  requireAdmin(request);
  return listUsers(getAuth(), getFirestore(), request.data ?? {});
});

export const adminSetUserRole = onCall(async (request) => {
  const actorUid = requireAdmin(request);
  const uid = requireString(request.data, 'uid', { max: 128 });
  const role = request.data?.role ?? null;
  return setUserRole(getAuth(), getFirestore(), { actorUid, uid, role });
});

export const adminRemovePackage = onCall({ timeoutSeconds: 300 }, async (request) => {
  const actorUid = requireAdmin(request);
  const packageId = requireString(request.data, 'packageId', { max: 80 });
  return removePackage(getFirestore(), getStorage().bucket(), { actorUid, packageId });
});

// The signed-in reader deletes their own account (Profile → Privacy).
export const deleteMyAccount = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Sign in first.');
  return deleteAccount(getAuth(), getFirestore(), uid);
});

// Premium (app). Set per project in functions/.env.<projectId>; the App
// Store key is a secret. See docs/premium-setup.md.
const appBundleId = defineString('APP_BUNDLE_ID');
const androidPackage = defineString('ANDROID_PACKAGE');
const appleIssuerId = defineString('APPLE_ISSUER_ID', { default: '' });
const appleKeyId = defineString('APPLE_KEY_ID', { default: '' });
const enforceAppCheck = defineBoolean('ENFORCE_APP_CHECK', { default: false });
const applePrivateKey = defineSecret('APPLE_IAP_PRIVATE_KEY');

let stores;
async function storeClients() {
  if (stores) return stores;
  const { appleClient, playClient } = await import('./src/store_clients.js');
  let apple, play;
  stores = {
    // Built on first use, so a missing App Store key doesn't break Android.
    apple: {
      getAllSubscriptionStatuses: (id) => {
        apple ??= appleClient({
          privateKey: applePrivateKey.value(),
          keyId: appleKeyId.value(),
          issuerId: appleIssuerId.value(),
          bundleId: appBundleId.value(),
        });
        return apple.getAllSubscriptionStatuses(id);
      },
    },
    play: {
      getSubscription: (token) => {
        play ??= playClient({ packageName: androidPackage.value() });
        return play.getSubscription(token);
      },
    },
  };
  return stores;
}

// Open to guests (no account needed to subscribe); signed-in callers also
// get Premium recorded on their account.
export const verifyPurchase = onCall(
  { secrets: [applePrivateKey], enforceAppCheck, maxInstances: 10 },
  async (request) => {
    const { apple, play } = await storeClients();
    return verify(getFirestore(), {
      data: request.data,
      uid: request.auth?.uid ?? null,
      apple,
      play,
      bundleId: appBundleId.value(),
    });
  },
);

// Premium bought on the web reader with PayPal (lib/features/premium/
// presentation/widgets/web_checkout.dart). Settings in
// functions/.env.<projectId>; the client secret is a secret. See
// docs/web-onboarding.md.
const paypalEnv = defineString('PAYPAL_ENV', { default: 'sandbox' });
const paypalClientId = defineString('PAYPAL_CLIENT_ID', { default: '' });
const paypalPlanAnnual = defineString('PAYPAL_PLAN_ANNUAL', { default: '' });
const paypalPlanMonthly = defineString('PAYPAL_PLAN_MONTHLY', { default: '' });
const paypalWebhookId = defineString('PAYPAL_WEBHOOK_ID', { default: '' });
const paypalSecret = defineSecret('PAYPAL_CLIENT_SECRET');

let paypal;
function paypalApi() {
  paypal ??= paypalClient({
    env: paypalEnv.value(),
    clientId: paypalClientId.value(),
    secret: paypalSecret.value(),
  });
  return paypal;
}

function paypalPlans() {
  return {
    [paypalPlanAnnual.value()]: 'premium_annual',
    [paypalPlanMonthly.value()]: 'premium_monthly',
  };
}

// Called by the web page after PayPal approves a subscription.
export const verifyPaypalSubscription = onCall(
  { secrets: [paypalSecret], maxInstances: 10 },
  (request) =>
    verifyPaypal(getFirestore(), {
      uid: request.auth?.uid ?? null,
      data: request.data,
      paypal: paypalApi(),
      plans: paypalPlans(),
    }),
);

// PayPal webhook: renewals, cancellations, failed payments, refunds.
export const paypalWebhook = onRequest(
  { secrets: [paypalSecret], maxInstances: 5 },
  async (req, res) => {
    if (req.method !== 'POST') {
      res.status(405).send('POST only');
      return;
    }
    try {
      const status = await handleWebhook(getFirestore(), {
        headers: req.headers,
        event: req.body,
        paypal: paypalApi(),
        plans: paypalPlans(),
        webhookId: paypalWebhookId.value(),
      });
      res.status(status).send(status === 200 ? 'ok' : 'rejected');
    } catch (e) {
      console.error('PayPal webhook failed', e);
      // 500 makes PayPal retry later.
      res.status(500).send('error');
    }
  },
);

// Daily safety net in case a webhook was missed.
export const paypalDailySync = onSchedule(
  { schedule: 'every day 03:10', timeZone: 'Asia/Ho_Chi_Minh', secrets: [paypalSecret] },
  async () => {
    if (!paypalClientId.value()) return;
    const n = await syncExpiring(getFirestore(), { paypal: paypalApi(), plans: paypalPlans() });
    console.log(`PayPal daily sync refreshed ${n} subscription(s).`);
  },
);

// Anonymous usage counts from the app (Discover → Trending, admin
// dashboard). No sign-in needed; App Check is enforced in prod.
export const logUsage = onCall({ enforceAppCheck, maxInstances: 10 }, async (request) =>
  recordUsage(getFirestore(), request.data),
);

export const trendingDaily = onSchedule({ schedule: 'every day 03:30', timeZone: 'Asia/Ho_Chi_Minh' }, async () => {
  await computeTrending(getFirestore());
});

// Admin → article → Schedule.
export const publishScheduledArticles = onSchedule({ schedule: 'every 15 minutes', timeZone: 'Asia/Ho_Chi_Minh' }, async () => {
  await publishScheduled(getFirestore());
});

// Web reader SEO (functions/src/seo.js). Hosting rewrites /article/**,
// /sitemap.xml and /robots.txt here; responses are cached by the Hosting CDN.
const siteIndexable = defineBoolean('SITE_INDEXABLE', { default: false });

let indexCache = { html: null, at: 0, origin: null };

async function appIndex(origin) {
  const fresh = indexCache.html && indexCache.origin === origin && Date.now() - indexCache.at < 5 * 60 * 1000;
  if (fresh) return indexCache.html;
  try {
    // A static file, so Hosting serves it directly (no loop back here).
    const res = await fetch(`${origin}/index.html`, { signal: AbortSignal.timeout(4000) });
    if (!res.ok) throw new Error(`index.html: HTTP ${res.status}`);
    indexCache = { html: await res.text(), at: Date.now(), origin };
    return indexCache.html;
  } catch (e) {
    console.warn('Using the fallback index.html', e.message);
    return FALLBACK_INDEX;
  }
}

const defaultHost = () => `${process.env.GCLOUD_PROJECT}.web.app`;

export const seoArticle = onRequest({ maxInstances: 10, memory: '256MiB' }, async (req, res) => {
  const origin = originOf(req, defaultHost());
  const index = await appIndex(origin);
  const id = articleIdFromPath(req.path);
  const snap = id ? await getFirestore().doc(`articles/${id}`).get() : null;
  if (!snap?.exists || snap.get('status') !== 'published') {
    // The app shows its own "not found"; search engines get a 404.
    res.status(404).set('Cache-Control', 'public, max-age=60, s-maxage=300').send(index);
    return;
  }
  const meta = articleMeta(origin, id, snap.data(), String(req.query.lang ?? 'en'));
  res
    .status(200)
    .set('Content-Type', 'text/html; charset=utf-8')
    .set('Cache-Control', 'public, max-age=300, s-maxage=3600')
    .set('Content-Language', meta.lang)
    .send(injectIntoIndex(index, { ...articleHead(meta), lang: meta.lang }));
});

export const sitemap = onRequest({ maxInstances: 2 }, async (req, res) => {
  const origin = originOf(req, defaultHost());
  const db = getFirestore();
  const [articles, categories, collections] = await Promise.all([
    db.collection('articles').where('status', '==', 'published').limit(5000).get(),
    db.collection('categories').select().get(),
    db.collection('collections').where('status', '==', 'published').select().get(),
  ]);
  res
    .set('Content-Type', 'application/xml; charset=utf-8')
    .set('Cache-Control', 'public, max-age=3600, s-maxage=21600')
    .send(
      buildSitemap(origin, {
        articles: articles.docs.map((d) => ({ id: d.id, doc: d.data() })),
        categories: categories.docs.map((d) => d.id),
        collections: collections.docs.map((d) => d.id),
      }),
    );
});

export const robots = onRequest({ maxInstances: 2 }, (req, res) => {
  res
    .set('Content-Type', 'text/plain; charset=utf-8')
    .set('Cache-Control', 'public, max-age=3600, s-maxage=86400')
    .send(robotsTxt(originOf(req, defaultHost()), { indexable: siteIndexable.value() }));
});
