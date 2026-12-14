#!/usr/bin/env node
// Creates the PayPal product, the two Premium plans and the webhook, and
// prints the ids to put in functions/.env.<projectId>.
//
//   PAYPAL_CLIENT_ID=… PAYPAL_CLIENT_SECRET=… node scripts/paypal-setup.mjs \
//     --env sandbox --annual 29.99 --monthly 3.99 --currency USD \
//     --webhook-url https://us-central1-pocketencyclopedia-dev.cloudfunctions.net/paypalWebhook
//
// Run once per PayPal environment (sandbox for dev, live for prod). It never
// reads or writes Firebase. See docs/web-onboarding.md.
import { paypalClient } from '../src/paypal.js';

const args = process.argv.slice(2);
const opt = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] ? args[i + 1] : fallback;
};

const env = opt('env', 'sandbox');
const currency = opt('currency', 'USD');
const annual = opt('annual', '29.99');
const monthly = opt('monthly', '3.99');
const trialDays = Number(opt('trial-days', '7'));
const webhookUrl = opt('webhook-url', '');

const api = paypalClient({
  env,
  clientId: process.env.PAYPAL_CLIENT_ID,
  secret: process.env.PAYPAL_CLIENT_SECRET,
});

const product = await api.call('POST', '/v1/catalogs/products', {
  name: 'Pocket Premium',
  description: 'Pocket Encyclopedia family subscription',
  type: 'DIGITAL',
});

const regular = (unit, price, sequence) => ({
  frequency: { interval_unit: unit, interval_count: 1 },
  tenure_type: 'REGULAR',
  sequence,
  total_cycles: 0,
  pricing_scheme: { fixed_price: { value: price, currency_code: currency } },
});

const preferences = {
  auto_bill_outstanding: true,
  payment_failure_threshold: 2,
};

const annualPlan = await api.call('POST', '/v1/billing/plans', {
  product_id: product.id,
  name: 'Pocket Premium – Family, yearly',
  billing_cycles: [
    ...(trialDays > 0
      ? [{
          frequency: { interval_unit: 'DAY', interval_count: trialDays },
          tenure_type: 'TRIAL',
          sequence: 1,
          total_cycles: 1,
        }]
      : []),
    regular('YEAR', annual, trialDays > 0 ? 2 : 1),
  ],
  payment_preferences: preferences,
});

const monthlyPlan = await api.call('POST', '/v1/billing/plans', {
  product_id: product.id,
  name: 'Pocket Premium – Family, monthly',
  billing_cycles: [regular('MONTH', monthly, 1)],
  payment_preferences: preferences,
});

let webhookId = '';
if (webhookUrl) {
  const hook = await api.call('POST', '/v1/notifications/webhooks', {
    url: webhookUrl,
    event_types: [
      'BILLING.SUBSCRIPTION.ACTIVATED',
      'BILLING.SUBSCRIPTION.UPDATED',
      'BILLING.SUBSCRIPTION.RE-ACTIVATED',
      'BILLING.SUBSCRIPTION.CANCELLED',
      'BILLING.SUBSCRIPTION.SUSPENDED',
      'BILLING.SUBSCRIPTION.EXPIRED',
      'BILLING.SUBSCRIPTION.PAYMENT.FAILED',
      'PAYMENT.SALE.COMPLETED',
      'PAYMENT.SALE.REFUNDED',
    ].map((name) => ({ name })),
  });
  webhookId = hook.id;
}

console.log(`
Add to functions/.env.<projectId>:

PAYPAL_ENV=${env}
PAYPAL_CLIENT_ID=${process.env.PAYPAL_CLIENT_ID}
PAYPAL_PLAN_ANNUAL=${annualPlan.id}
PAYPAL_PLAN_MONTHLY=${monthlyPlan.id}
PAYPAL_WEBHOOK_ID=${webhookId || '(run again with --webhook-url, or create it in the PayPal dashboard)'}

and to lib/features/premium/domain/web_checkout.dart (dev or prod): clientId, planAnnual, planMonthly, prices.
`);
