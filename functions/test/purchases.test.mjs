// Pure tests for src/purchases.js (no emulator needed):
//   node --test test/purchases.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  appleEntitlement,
  decodeJwsPayload,
  linkDocId,
  parseReceipt,
  playEntitlement,
  verifyPurchase,
} from '../src/purchases.js';

const NOW = Date.UTC(2026, 11, 9);
const DAY = 86_400_000;
const BUNDLE = 'com.pocketencyclopedia.app';

const jws = (payload) =>
  ['e30', Buffer.from(JSON.stringify(payload)).toString('base64url'), 'sig'].join('.');

const appleTx = (over = {}) => ({
  bundleId: BUNDLE,
  productId: 'premium_annual',
  originalTransactionId: '2000001',
  transactionId: '2000009',
  expiresDate: NOW + 30 * DAY,
  inAppOwnershipType: 'PURCHASED',
  ...over,
});

const statuses = (...items) => ({ data: [{ subscriptionGroupIdentifier: 'g', lastTransactions: items }] });

test('decodeJwsPayload reads the middle part and rejects junk', () => {
  assert.deepEqual(decodeJwsPayload(jws({ a: 1 })), { a: 1 });
  assert.equal(decodeJwsPayload('nope'), null);
  assert.equal(decodeJwsPayload('a.%%%.c'), null);
  assert.equal(decodeJwsPayload(42), null);
});

test('apple: active subscription with trial, family sharing and renewal', () => {
  const ent = appleEntitlement(
    statuses({
      status: 1,
      originalTransactionId: '2000001',
      signedTransactionInfo: jws(appleTx({ offerDiscountType: 'FREE_TRIAL', inAppOwnershipType: 'FAMILY_SHARED' })),
      signedRenewalInfo: jws({ autoRenewStatus: 1 }),
    }),
    { bundleId: BUNDLE, now: NOW },
  );
  assert.equal(ent.active, true);
  assert.equal(ent.trial, true);
  assert.equal(ent.familyShared, true);
  assert.equal(ent.willRenew, true);
  assert.equal(ent.linkId, 'app_store:2000001');
});

test('apple: expired, revoked, other app and other product are not Premium', () => {
  const cases = [
    { status: 2, signedTransactionInfo: jws(appleTx({ expiresDate: NOW - DAY })) },
    { status: 1, signedTransactionInfo: jws(appleTx({ revocationDate: NOW - DAY })) },
    { status: 1, signedTransactionInfo: jws(appleTx({ bundleId: 'com.other.app' })) },
    { status: 1, signedTransactionInfo: jws(appleTx({ productId: 'coins_100' })) },
    { status: 3, signedTransactionInfo: jws(appleTx()) },
  ];
  for (const item of cases) {
    assert.equal(appleEntitlement(statuses(item), { bundleId: BUNDLE, now: NOW }).active, false);
  }
});

test('apple: grace period uses the grace end date; active beats expired', () => {
  const grace = appleEntitlement(
    statuses(
      { status: 2, signedTransactionInfo: jws(appleTx({ productId: 'premium_monthly', expiresDate: NOW + 90 * DAY })) },
      {
        status: 4,
        signedTransactionInfo: jws(appleTx({ expiresDate: NOW - DAY })),
        signedRenewalInfo: jws({ gracePeriodExpiresDate: NOW + 5 * DAY, autoRenewStatus: 1 }),
      },
    ),
    { bundleId: BUNDLE, now: NOW },
  );
  assert.equal(grace.active, true);
  assert.equal(grace.productId, 'premium_annual');
  assert.equal(grace.expiresAt, NOW + 5 * DAY);
});

test('play: active, cancelled-with-time-left, expired and on hold', () => {
  const sub = (state, expiry, over = {}) => ({
    subscriptionState: state,
    latestOrderId: 'GPA.1234-5678-9012-34567..3',
    lineItems: [
      {
        productId: 'premium_monthly',
        expiryTime: new Date(expiry).toISOString(),
        autoRenewingPlan: { autoRenewEnabled: true },
        ...over,
      },
    ],
  });
  const active = playEntitlement(sub('SUBSCRIPTION_STATE_ACTIVE', NOW + DAY, { offerPhase: { freeTrial: {} } }), {
    token: 't',
    now: NOW,
  });
  assert.equal(active.active, true);
  assert.equal(active.trial, true);
  assert.equal(active.willRenew, true);
  assert.equal(active.linkId, 'google_play:GPA.1234-5678-9012-34567');

  const cancelled = playEntitlement(sub('SUBSCRIPTION_STATE_CANCELED', NOW + DAY), { token: 't', now: NOW });
  assert.equal(cancelled.active, true);
  assert.equal(cancelled.willRenew, false);

  assert.equal(playEntitlement(sub('SUBSCRIPTION_STATE_EXPIRED', NOW - DAY), { token: 't', now: NOW }).active, false);
  assert.equal(playEntitlement(sub('SUBSCRIPTION_STATE_ON_HOLD', NOW + DAY), { token: 't', now: NOW }).active, false);
  assert.equal(playEntitlement({ lineItems: [{ productId: 'other' }] }, { token: 't', now: NOW }).active, false);
});

test('parseReceipt rejects unknown stores, products and empty tokens', () => {
  assert.throws(() => parseReceipt({ platform: 'fake', productId: 'premium_annual', token: 'x'.repeat(20) }));
  assert.throws(() => parseReceipt({ platform: 'app_store', productId: 'gold', token: 'x'.repeat(20) }));
  assert.throws(() => parseReceipt({ platform: 'google_play', productId: 'premium_annual', token: '' }));
  assert.ok(parseReceipt({ platform: 'google_play', productId: 'premium_annual', token: 'x'.repeat(20) }));
});

test('linkDocId keeps ids Firestore-safe', () => {
  assert.equal(linkDocId('app_store:200/01'), 'app_store:200_01');
});

// A tiny in-memory stand-in for the Admin SDK's Firestore.
function memoryDb() {
  const docs = new Map();
  const ref = (path) => ({
    path,
    async set(data) {
      docs.set(path, data);
    },
  });
  return {
    docs,
    collection: (c) => ({ doc: (id) => ref(`${c}/${id}`) }),
    async runTransaction(fn) {
      return fn({
        get: async (r) => ({ exists: docs.has(r.path), get: (k) => docs.get(r.path)?.[k] }),
        set: (r, data) => docs.set(r.path, data),
      });
    },
  };
}

const appleStore = (response) => ({ getAllSubscriptionStatuses: async () => response });
const noPlay = { getSubscription: async () => null };

test('verifyPurchase: guests get an answer, nothing is stored', async () => {
  const db = memoryDb();
  const result = await verifyPurchase(db, {
    data: { platform: 'app_store', productId: 'premium_annual', token: jws(appleTx()) },
    uid: null,
    apple: appleStore(statuses({ status: 1, signedTransactionInfo: jws(appleTx()) })),
    play: noPlay,
    bundleId: BUNDLE,
    now: NOW,
  });
  assert.equal(result.active, true);
  assert.equal(result.expiresAt, NOW + 30 * DAY);
  assert.equal(db.docs.size, 0);
});

test('verifyPurchase: the first account keeps the subscription', async () => {
  const db = memoryDb();
  const args = (uid) => ({
    data: { platform: 'app_store', productId: 'premium_annual', token: jws(appleTx()) },
    uid,
    apple: appleStore(statuses({ status: 1, signedTransactionInfo: jws(appleTx()) })),
    play: noPlay,
    bundleId: BUNDLE,
    now: NOW,
  });
  const first = await verifyPurchase(db, args('alice'));
  assert.equal(first.linkedToAnotherAccount, false);
  assert.equal(db.docs.get('entitlements/alice').active, true);
  assert.equal(db.docs.get('purchaseLinks/app_store:2000001').uid, 'alice');

  const second = await verifyPurchase(db, args('bob'));
  assert.equal(second.active, true); // still Premium on the buyer's device
  assert.equal(second.linkedToAnotherAccount, true);
  assert.equal(db.docs.has('entitlements/bob'), false);
});

test('verifyPurchase: a token that is not a StoreKit 2 transaction is rejected', async () => {
  await assert.rejects(
    verifyPurchase(memoryDb(), {
      data: { platform: 'app_store', productId: 'premium_annual', token: 'bm90LWEtandz' },
      uid: null,
      apple: appleStore(null),
      play: noPlay,
      bundleId: BUNDLE,
    }),
    /StoreKit 2/,
  );
});
