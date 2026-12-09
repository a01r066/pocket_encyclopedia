// Pure tests for src/paypal.js (no emulator, no network):
//   node --test test/paypal.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  GRACE_DAYS,
  handleWebhook,
  paypalClient,
  paypalEntitlement,
  subscriptionIdOf,
  syncExpiring,
  verifyPaypalSubscription,
} from '../src/paypal.js';

const NOW = Date.UTC(2026, 11, 9);
const DAY = 86_400_000;
const plans = { 'P-ANNUAL': 'premium_annual', 'P-MONTHLY': 'premium_monthly' };

const sub = (over = {}) => ({
  id: 'I-ABC123DEF456',
  plan_id: 'P-ANNUAL',
  status: 'ACTIVE',
  custom_id: 'alice',
  billing_info: {
    next_billing_time: new Date(NOW + 7 * DAY).toISOString(),
    cycle_executions: [
      { tenure_type: 'TRIAL', sequence: 1, cycles_completed: 0, total_cycles: 1 },
      { tenure_type: 'REGULAR', sequence: 2, cycles_completed: 0, total_cycles: 0 },
    ],
  },
  ...over,
});

test('active trial: Premium until the first charge plus grace', () => {
  const ent = paypalEntitlement(sub(), { plans, now: NOW });
  assert.equal(ent.active, true);
  assert.equal(ent.trial, true);
  assert.equal(ent.productId, 'premium_annual');
  assert.equal(ent.expiresAt, NOW + (7 + GRACE_DAYS) * DAY);
  assert.equal(ent.linkId, 'paypal:I-ABC123DEF456');
});

test('paid, cancelled, suspended and unknown plans', () => {
  const paid = paypalEntitlement(
    sub({ billing_info: { next_billing_time: new Date(NOW + 300 * DAY).toISOString(), last_payment: { time: new Date(NOW - 65 * DAY).toISOString() }, cycle_executions: [] } }),
    { plans, now: NOW },
  );
  assert.equal(paid.trial, false);
  assert.equal(paid.active, true);

  const cancelled = paypalEntitlement(
    sub({ status: 'CANCELLED', plan_id: 'P-MONTHLY', billing_info: { last_payment: { time: new Date(NOW - 10 * DAY).toISOString() } } }),
    { plans, now: NOW },
  );
  assert.equal(cancelled.active, true, 'paid month still running');
  assert.equal(cancelled.willRenew, false);
  assert.equal(cancelled.expiresAt, NOW + 21 * DAY);

  const trialCancelled = paypalEntitlement(sub({ status: 'CANCELLED', billing_info: {} }), { plans, now: NOW });
  assert.equal(trialCancelled.active, false);

  assert.equal(paypalEntitlement(sub({ status: 'SUSPENDED' }), { plans, now: NOW }).active, false);
  assert.equal(paypalEntitlement(sub({ plan_id: 'P-OTHER' }), { plans, now: NOW }).active, false);
});

test('webhook events point at their subscription', () => {
  assert.equal(subscriptionIdOf({ event_type: 'BILLING.SUBSCRIPTION.CANCELLED', resource: { id: 'I-1' } }), 'I-1');
  assert.equal(subscriptionIdOf({ event_type: 'PAYMENT.SALE.COMPLETED', resource: { billing_agreement_id: 'I-2' } }), 'I-2');
  assert.equal(subscriptionIdOf({ event_type: 'CHECKOUT.ORDER.APPROVED', resource: { id: 'x' } }), null);
});

// In-memory Firestore stand-in (as in purchases.test.mjs) with a simple query.
function memoryDb() {
  const docs = new Map();
  const ref = (path) => ({
    path,
    async set(data) {
      docs.set(path, data);
    },
    async get() {
      return { data: () => docs.get(path), exists: docs.has(path) };
    },
  });
  return {
    docs,
    collection: (c) => ({
      doc: (id) => ref(`${c}/${id}`),
      where: () => ({
        where: () => ({
          limit: () => ({
            get: async () => ({
              docs: [...docs.entries()]
                .filter(([k, v]) => k.startsWith(`${c}/`) && v.platform === 'paypal')
                .map(([k, v]) => ({ id: k.split('/')[1], get: (f) => v[f] })),
            }),
          }),
        }),
      }),
    }),
    async runTransaction(fn) {
      return fn({
        get: async (r) => ({ exists: docs.has(r.path), get: (k) => docs.get(r.path)?.[k] }),
        set: (r, data) => docs.set(r.path, data),
      });
    },
  };
}

const fakePaypal = (subscription, { genuine = true } = {}) => ({
  getSubscription: async () => subscription,
  verifyWebhook: async () => genuine,
});

test('the web page\'s subscription is checked with PayPal and recorded for its owner', async () => {
  const db = memoryDb();
  const result = await verifyPaypalSubscription(db, {
    uid: 'alice',
    data: { subscriptionId: 'I-ABC123DEF456' },
    paypal: fakePaypal(sub()),
    plans,
    now: NOW,
  });
  assert.equal(result.active, true);
  assert.equal(result.trial, true);
  const ent = db.docs.get('entitlements/alice');
  assert.equal(ent.platform, 'paypal');
  assert.equal(ent.productId, 'premium_annual');
  assert.equal(db.docs.get('purchaseLinks/paypal:I-ABC123DEF456').uid, 'alice');
});

test('someone else\'s subscription id, junk ids and guests are refused', async () => {
  const db = memoryDb();
  const args = (over) => ({ uid: 'bob', data: { subscriptionId: 'I-ABC123DEF456' }, paypal: fakePaypal(sub()), plans, now: NOW, ...over });
  await assert.rejects(verifyPaypalSubscription(db, args({})), /another account/);
  await assert.rejects(verifyPaypalSubscription(db, args({ data: { subscriptionId: 'nope' } })), /Not a PayPal/);
  await assert.rejects(verifyPaypalSubscription(db, args({ uid: null })), /Sign in/);
  await assert.rejects(verifyPaypalSubscription(db, args({ uid: 'alice', paypal: fakePaypal(null) })), /no such/);
  assert.equal(db.docs.size, 0);
});

test('a longer store subscription is not replaced by PayPal', async () => {
  const db = memoryDb();
  db.docs.set('entitlements/alice', {
    active: true,
    platform: 'app_store',
    expiresAt: { toMillis: () => NOW + 200 * DAY },
  });
  await verifyPaypalSubscription(db, { uid: 'alice', data: { subscriptionId: 'I-ABC123DEF456' }, paypal: fakePaypal(sub()), plans, now: NOW });
  assert.equal(db.docs.get('entitlements/alice').platform, 'app_store');
});

test('webhooks: forged ones are rejected; genuine cancellations update Premium', async () => {
  const db = memoryDb();
  const event = { event_type: 'BILLING.SUBSCRIPTION.CANCELLED', resource: { id: 'I-ABC123DEF456' } };
  assert.equal(await handleWebhook(db, { headers: {}, event, paypal: fakePaypal(sub(), { genuine: false }), plans, now: NOW }), 401);
  assert.equal(db.docs.size, 0);

  const cancelled = sub({ status: 'CANCELLED', billing_info: {} });
  assert.equal(await handleWebhook(db, { headers: {}, event, paypal: fakePaypal(cancelled), plans, now: NOW }), 200);
  assert.equal(db.docs.get('entitlements/alice').active, false);
  assert.equal(await handleWebhook(db, { headers: {}, event: null, paypal: fakePaypal(cancelled), plans }), 400);
});

test('daily sync refreshes PayPal entitlements', async () => {
  const db = memoryDb();
  db.docs.set('entitlements/alice', { platform: 'paypal', paypalSubscriptionId: 'I-ABC123DEF456' });
  const n = await syncExpiring(db, { paypal: fakePaypal(sub()), plans, now: NOW });
  assert.equal(n, 1);
  assert.equal(db.docs.get('entitlements/alice').active, true);
});

test('the REST client gets a token once and reads subscriptions', async () => {
  const calls = [];
  const fetchImpl = async (url, init) => {
    calls.push([init.method, url.replace('https://api-m.sandbox.paypal.com', '')]);
    if (url.endsWith('/oauth2/token')) {
      assert.match(init.headers.Authorization, /^Basic /);
      return { ok: true, status: 200, json: async () => ({ access_token: 'T', expires_in: 3600 }) };
    }
    if (url.includes('/subscriptions/I-MISSING')) return { ok: false, status: 404 };
    assert.equal(init.headers.Authorization, 'Bearer T');
    return { ok: true, status: 200, json: async () => sub() };
  };
  const api = paypalClient({ env: 'sandbox', clientId: 'c', secret: 's', fetchImpl });
  assert.equal((await api.getSubscription('I-ABC123DEF456')).custom_id, 'alice');
  assert.equal(await api.getSubscription('I-MISSING'), null);
  assert.deepEqual(calls.map((c) => c[1]), [
    '/v1/oauth2/token',
    '/v1/billing/subscriptions/I-ABC123DEF456',
    '/v1/billing/subscriptions/I-MISSING',
  ]);
  assert.throws(() => paypalClient({ env: 'prod', clientId: 'c', secret: 's' }), /sandbox/);

  // No webhook id configured yet: every delivery is refused without asking PayPal.
  const before = calls.length;
  assert.equal(await api.verifyWebhook({ headers: {}, event: { id: 'WH-1' }, webhookId: '' }), false);
  assert.equal(calls.length, before);
});
