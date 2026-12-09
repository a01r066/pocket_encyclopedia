// Premium bought on the web with PayPal Subscriptions. The web page creates
// the subscription with `custom_id` = the buyer's Firebase uid; these
// functions ask PayPal what it says and write entitlements/{uid}, the same
// document the app already reads for account Premium (src/purchases.js).
//
// PayPal is always asked directly (OAuth client credentials); nothing the
// browser sends is trusted beyond the subscription id.
import { HttpsError } from 'firebase-functions/https';
import { FieldValue, Timestamp } from 'firebase-admin/firestore';

import { linkDocId } from './purchases.js';

export const API = {
  sandbox: 'https://api-m.sandbox.paypal.com',
  live: 'https://api-m.paypal.com',
};

const DAY = 86_400_000;

/** Days after a missed renewal before Premium stops (PayPal retries payment). */
export const GRACE_DAYS = 3;

/** Length of each plan's billing period, for cancelled subscriptions. */
const PERIOD_DAYS = { premium_annual: 366, premium_monthly: 31 };

const SUBSCRIPTION_ID = /^I-[A-Z0-9]{6,40}$/;

/**
 * A small PayPal REST client. [fetchImpl] is injectable for tests.
 */
export function paypalClient({ env, clientId, secret, fetchImpl = fetch }) {
  if (!clientId || !secret) throw new Error('PayPal is not configured (see docs/web-onboarding.md).');
  const base = API[env];
  if (!base) throw new Error(`PAYPAL_ENV must be "sandbox" or "live", not "${env}".`);
  let token = null;
  let tokenUntil = 0;

  async function accessToken() {
    if (token && Date.now() < tokenUntil) return token;
    const res = await fetchImpl(`${base}/v1/oauth2/token`, {
      method: 'POST',
      headers: {
        Authorization: `Basic ${Buffer.from(`${clientId}:${secret}`).toString('base64')}`,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: 'grant_type=client_credentials',
    });
    if (!res.ok) throw new Error(`PayPal OAuth failed (${res.status})`);
    const json = await res.json();
    token = json.access_token;
    tokenUntil = Date.now() + Math.max(0, (json.expires_in ?? 300) - 60) * 1000;
    return token;
  }

  async function call(method, path, body) {
    const res = await fetchImpl(`${base}${path}`, {
      method,
      headers: { Authorization: `Bearer ${await accessToken()}`, 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    if (res.status === 404) return null;
    if (!res.ok) throw new Error(`PayPal ${method} ${path} failed (${res.status})`);
    return res.status === 204 ? {} : res.json();
  }

  return {
    getSubscription: (id) => call('GET', `/v1/billing/subscriptions/${encodeURIComponent(id)}`),

    /** Asks PayPal whether a webhook delivery is genuine. */
    async verifyWebhook({ headers, event, webhookId }) {
      if (!webhookId) return false; // not set up yet: accept nothing
      const h = (name) => headers[name] ?? headers[name.toLowerCase()];
      const result = await call('POST', '/v1/notifications/verify-webhook-signature', {
        auth_algo: h('paypal-auth-algo'),
        cert_url: h('paypal-cert-url'),
        transmission_id: h('paypal-transmission-id'),
        transmission_sig: h('paypal-transmission-sig'),
        transmission_time: h('paypal-transmission-time'),
        webhook_id: webhookId,
        webhook_event: event,
      });
      return result?.verification_status === 'SUCCESS';
    },

    call,
  };
}

/**
 * Premium from a PayPal subscription.
 * [plans] maps PayPal plan ids to the app's product ids.
 */
export function paypalEntitlement(sub, { plans, now = Date.now() }) {
  const productId = plans[sub?.plan_id];
  const none = {
    active: false,
    productId: productId ?? null,
    expiresAt: null,
    trial: false,
    familyShared: false,
    willRenew: false,
    linkId: sub?.id ? `paypal:${sub.id}` : null,
  };
  if (!sub || !productId) return none;

  const billing = sub.billing_info ?? {};
  const next = Date.parse(billing.next_billing_time ?? '') || null;
  const lastPaid = Date.parse(billing.last_payment?.time ?? '') || null;
  const inTrial = (billing.cycle_executions ?? []).some(
    (c) => c.tenure_type === 'TRIAL' && (c.cycles_completed ?? 0) < (c.total_cycles ?? 1),
  ) && !lastPaid;

  switch (sub.status) {
    case 'ACTIVE': {
      const expiresAt = next ? next + GRACE_DAYS * DAY : now + 2 * DAY;
      return { ...none, active: expiresAt > now, expiresAt, trial: inTrial, willRenew: true };
    }
    case 'CANCELLED':
    case 'EXPIRED': {
      // Paid time is kept until the end of the period that was paid for.
      const until = lastPaid ? lastPaid + PERIOD_DAYS[productId] * DAY : null;
      return { ...none, active: !!until && until > now, expiresAt: until, willRenew: false };
    }
    default:
      // APPROVAL_PENDING, APPROVED (not yet active), SUSPENDED (payment failed).
      return none;
  }
}

/** Writes Premium for [uid] unless the subscription belongs to someone else. */
async function record(db, { uid, sub, ent }) {
  const linkRef = db.collection('purchaseLinks').doc(linkDocId(ent.linkId));
  const owner = await db.runTransaction(async (tx) => {
    const snap = await tx.get(linkRef);
    if (snap.exists) return snap.get('uid');
    tx.set(linkRef, { uid, platform: 'paypal', createdAt: FieldValue.serverTimestamp() });
    return uid;
  });
  if (owner !== uid) return false;

  // Don't replace a longer-lasting store subscription with a PayPal one.
  const ref = db.collection('entitlements').doc(uid);
  const current = (await ref.get()).data();
  const currentEnd = current?.expiresAt?.toMillis?.() ?? 0;
  if (current?.active && current.platform !== 'paypal' && currentEnd > (ent.expiresAt ?? 0)) return true;

  await ref.set({
    active: ent.active,
    productId: ent.productId,
    expiresAt: ent.expiresAt ? Timestamp.fromMillis(ent.expiresAt) : null,
    trial: ent.trial,
    familyShared: false,
    willRenew: ent.willRenew,
    platform: 'paypal',
    linkId: ent.linkId,
    paypalSubscriptionId: sub.id,
    checkedAt: FieldValue.serverTimestamp(),
  });
  return true;
}

/** The web page reports a new subscription; check it with PayPal. */
export async function verifyPaypalSubscription(db, { uid, data, paypal, plans, now = Date.now() }) {
  if (!uid) throw new HttpsError('unauthenticated', 'Sign in first.');
  const id = typeof data?.subscriptionId === 'string' ? data.subscriptionId.trim() : '';
  if (!SUBSCRIPTION_ID.test(id)) throw new HttpsError('invalid-argument', 'Not a PayPal subscription id.');
  const sub = await paypal.getSubscription(id);
  if (!sub) throw new HttpsError('not-found', 'PayPal has no such subscription.');
  if (sub.custom_id !== uid) {
    throw new HttpsError('permission-denied', 'This subscription was started for another account.');
  }
  if (!plans[sub.plan_id]) throw new HttpsError('failed-precondition', 'Unknown plan.');
  const ent = paypalEntitlement(sub, { plans, now });
  const mine = await record(db, { uid, sub, ent });
  return {
    active: ent.active,
    productId: ent.productId,
    expiresAt: ent.expiresAt,
    trial: ent.trial,
    status: sub.status,
    linkedToAnotherAccount: !mine,
  };
}

/** Re-reads a subscription and updates whoever it belongs to. */
export async function refreshSubscription(db, { id, paypal, plans, now = Date.now() }) {
  const sub = await paypal.getSubscription(id);
  if (!sub?.custom_id || !plans[sub.plan_id]) return null;
  const ent = paypalEntitlement(sub, { plans, now });
  await record(db, { uid: sub.custom_id, sub, ent });
  return ent;
}

const SUBSCRIPTION_EVENTS = new Set([
  'BILLING.SUBSCRIPTION.ACTIVATED',
  'BILLING.SUBSCRIPTION.UPDATED',
  'BILLING.SUBSCRIPTION.RE-ACTIVATED',
  'BILLING.SUBSCRIPTION.CANCELLED',
  'BILLING.SUBSCRIPTION.SUSPENDED',
  'BILLING.SUBSCRIPTION.EXPIRED',
  'BILLING.SUBSCRIPTION.PAYMENT.FAILED',
]);

/** The subscription a webhook event is about, or null for other events. */
export function subscriptionIdOf(event) {
  if (SUBSCRIPTION_EVENTS.has(event?.event_type)) return event.resource?.id ?? null;
  if (event?.event_type === 'PAYMENT.SALE.COMPLETED' || event?.event_type === 'PAYMENT.SALE.REFUNDED') {
    return event.resource?.billing_agreement_id ?? null;
  }
  return null;
}

/** Handles a webhook delivery. Returns the HTTP status to answer. */
export async function handleWebhook(db, { headers, event, paypal, plans, webhookId, now = Date.now() }) {
  if (!event || typeof event !== 'object') return 400;
  if (!(await paypal.verifyWebhook({ headers, event, webhookId }))) return 401;
  const id = subscriptionIdOf(event);
  if (id) await refreshSubscription(db, { id, paypal, plans, now });
  return 200;
}

/** Daily: refresh PayPal entitlements that end within two days. */
export async function syncExpiring(db, { paypal, plans, now = Date.now() }) {
  const snap = await db
    .collection('entitlements')
    .where('platform', '==', 'paypal')
    .where('expiresAt', '<=', Timestamp.fromMillis(now + 2 * DAY))
    .limit(500)
    .get();
  let refreshed = 0;
  for (const doc of snap.docs) {
    const id = doc.get('paypalSubscriptionId');
    if (!id) continue;
    try {
      await refreshSubscription(db, { id, paypal, plans, now });
      refreshed++;
    } catch (e) {
      console.warn(`PayPal refresh failed for ${doc.id}: ${e.message}`);
    }
  }
  return refreshed;
}
