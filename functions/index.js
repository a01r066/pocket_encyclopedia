// Callable functions for the admin portal (admin/). Each one checks the
// caller's `role` claim; see src/roles.js and firebase/firestore.rules.
import { setGlobalOptions } from 'firebase-functions';
import { onCall, onRequest } from 'firebase-functions/https';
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

// Premium bought on the web with PayPal (web_onboarding/). Settings in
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
