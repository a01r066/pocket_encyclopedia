// Checks App Store / Google Play subscriptions for the app's Premium plans
// and records who has Premium. The app never decides this itself: it sends
// what the store gave it, and this asks Apple or Google directly.
//
// Writes (Admin SDK, rules deny clients):
//   entitlements/{uid}       what the app reads for a signed-in reader
//   purchaseLinks/{linkId}   which account a subscription belongs to, so one
//                            purchase can't unlock many accounts
import { createHash } from 'node:crypto';
import { HttpsError } from 'firebase-functions/https';
import { FieldValue, Timestamp } from 'firebase-admin/firestore';

export const PRODUCTS = new Set(['premium_annual', 'premium_monthly']);
const PLATFORMS = new Set(['app_store', 'google_play']);

// App Store subscription statuses: 1 active, 2 expired, 3 billing retry,
// 4 billing grace period, 5 revoked.
const APPLE_ACTIVE = new Set([1, 4]);

const PLAY_ACTIVE = new Set([
  'SUBSCRIPTION_STATE_ACTIVE',
  'SUBSCRIPTION_STATE_IN_GRACE_PERIOD',
  // Cancelled = won't renew, but paid time remains until expiryTime.
  'SUBSCRIPTION_STATE_CANCELED',
]);

export const INACTIVE = Object.freeze({
  active: false,
  productId: null,
  expiresAt: null,
  trial: false,
  familyShared: false,
  willRenew: false,
  linkId: null,
});

/** The payload of a JWS (header.payload.signature), unverified; null if malformed. */
export function decodeJwsPayload(jws) {
  if (typeof jws !== 'string') return null;
  const parts = jws.split('.');
  if (parts.length !== 3) return null;
  try {
    return JSON.parse(Buffer.from(parts[1], 'base64url').toString('utf8'));
  } catch {
    return null;
  }
}

/**
 * Premium from an App Store Server API `getAllSubscriptionStatuses` response.
 * The response comes straight from Apple over TLS with our key, so its
 * signed fields are trusted as returned.
 */
export function appleEntitlement(response, { bundleId, now = Date.now(), decode = decodeJwsPayload }) {
  let best = null;
  for (const group of response?.data ?? []) {
    for (const item of group.lastTransactions ?? []) {
      const tx = decode(item.signedTransactionInfo);
      if (!tx || tx.bundleId !== bundleId || !PRODUCTS.has(tx.productId)) continue;
      const renewal = item.signedRenewalInfo ? decode(item.signedRenewalInfo) : null;
      const expiresAt =
        item.status === 4 ? (renewal?.gracePeriodExpiresDate ?? tx.expiresDate) : tx.expiresDate;
      const candidate = {
        active: APPLE_ACTIVE.has(item.status) && !tx.revocationDate && (expiresAt ?? 0) > now,
        productId: tx.productId,
        expiresAt: expiresAt ?? null,
        trial: tx.offerDiscountType === 'FREE_TRIAL',
        familyShared: tx.inAppOwnershipType === 'FAMILY_SHARED',
        willRenew: renewal?.autoRenewStatus === 1,
        linkId: tx.originalTransactionId ? `app_store:${tx.originalTransactionId}` : null,
      };
      if (better(candidate, best)) best = candidate;
    }
  }
  return best ?? { ...INACTIVE };
}

/** Premium from a Play Developer API `purchases.subscriptionsv2.get` result. */
export function playEntitlement(sub, { token, now = Date.now() }) {
  const items = (sub?.lineItems ?? []).filter((li) => PRODUCTS.has(li.productId));
  let best = null;
  for (const item of items) {
    const expiresAt = Date.parse(item.expiryTime ?? '') || null;
    const state = sub.subscriptionState;
    const candidate = {
      active: PLAY_ACTIVE.has(state) && (expiresAt ?? 0) > now,
      productId: item.productId,
      expiresAt,
      trial: Boolean(item.offerPhase?.freeTrial),
      familyShared: false,
      willRenew: state !== 'SUBSCRIPTION_STATE_CANCELED' && item.autoRenewingPlan?.autoRenewEnabled === true,
      // Order ids look like GPA.1234-5678-9012-34567..2 (renewal 2): the part
      // before ".." stays the same for the life of the subscription.
      linkId: `google_play:${(sub.latestOrderId ?? '').split('..')[0] || sha(token)}`,
    };
    if (better(candidate, best)) best = candidate;
  }
  return best ?? { ...INACTIVE };
}

function better(a, b) {
  if (!b) return true;
  if (a.active !== b.active) return a.active;
  return (a.expiresAt ?? 0) > (b.expiresAt ?? 0);
}

function sha(value) {
  return createHash('sha256').update(String(value)).digest('hex').slice(0, 40);
}

/** Firestore-safe document id for a link. */
export function linkDocId(linkId) {
  return linkId.replace(/[^A-Za-z0-9_.:-]/g, '_').slice(0, 200);
}

/** Validates the callable's input. */
export function parseReceipt(data) {
  const platform = data?.platform;
  const productId = data?.productId;
  const token = data?.token;
  if (!PLATFORMS.has(platform)) throw new HttpsError('invalid-argument', 'Unknown store.');
  if (!PRODUCTS.has(productId)) throw new HttpsError('invalid-argument', 'Unknown product.');
  if (typeof token !== 'string' || token.length < 10 || token.length > 20000) {
    throw new HttpsError('invalid-argument', 'Missing purchase token.');
  }
  return { platform, productId, token };
}

/**
 * Checks a receipt with the store and, for a signed-in caller, records the
 * entitlement on their account (unless the subscription already belongs to
 * another account).
 *
 * @param {object} deps
 * @param {{getAllSubscriptionStatuses(id: string): Promise<object>}} deps.apple
 * @param {{getSubscription(token: string): Promise<object|null>}} deps.play
 */
export async function verifyPurchase(db, { data, uid, apple, play, bundleId, now = Date.now() }) {
  const receipt = parseReceipt(data);

  let ent;
  if (receipt.platform === 'app_store') {
    const payload = decodeJwsPayload(receipt.token);
    const transactionId = payload?.originalTransactionId ?? payload?.transactionId;
    if (!transactionId) throw new HttpsError('invalid-argument', 'Not a StoreKit 2 transaction.');
    const statuses = await apple.getAllSubscriptionStatuses(String(transactionId));
    ent = statuses ? appleEntitlement(statuses, { bundleId, now }) : { ...INACTIVE };
  } else {
    const sub = await play.getSubscription(receipt.token);
    ent = sub ? playEntitlement(sub, { token: receipt.token, now }) : { ...INACTIVE };
  }

  let linkedToAnotherAccount = false;
  if (uid && ent.linkId) {
    const linkRef = db.collection('purchaseLinks').doc(linkDocId(ent.linkId));
    const owner = await db.runTransaction(async (tx) => {
      const snap = await tx.get(linkRef);
      if (snap.exists) return snap.get('uid');
      tx.set(linkRef, { uid, platform: receipt.platform, createdAt: FieldValue.serverTimestamp() });
      return uid;
    });
    linkedToAnotherAccount = owner !== uid;
    if (!linkedToAnotherAccount) {
      await db.collection('entitlements').doc(uid).set({
        active: ent.active,
        productId: ent.productId,
        expiresAt: ent.expiresAt ? Timestamp.fromMillis(ent.expiresAt) : null,
        trial: ent.trial,
        familyShared: ent.familyShared,
        willRenew: ent.willRenew,
        platform: receipt.platform,
        linkId: ent.linkId,
        checkedAt: FieldValue.serverTimestamp(),
      });
    }
  }

  return {
    active: ent.active,
    productId: ent.productId,
    expiresAt: ent.expiresAt,
    trial: ent.trial,
    familyShared: ent.familyShared,
    willRenew: ent.willRenew,
    linkedToAnotherAccount,
  };
}
