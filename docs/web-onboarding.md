# Web onboarding with PayPal

Parents can sign up on the web and pay with PayPal. The app unlocks Premium
when someone signs in with that account. No app update is needed when prices
or plans change.

```
web page (Firebase Hosting, target "web")
  1 parent check → 2 reader (optional, never sent) → 3 plan → 4 account → 5 PayPal
        │ Firebase Auth (email/password)        │ PayPal JS SDK: subscription with custom_id = uid
        ▼                                        ▼
  verifyPaypalSubscription (callable) ──► PayPal API: GET /v1/billing/subscriptions/{id}
        │ checks custom_id == caller's uid and the plan id
        ▼
  entitlements/{uid}  { active, productId, expiresAt, trial, willRenew, platform: "paypal", paypalSubscriptionId }
  purchaseLinks/paypal:{id}  (one subscription → one account)
        ▲
  paypalWebhook (renewals, cancels, payment failures)   paypalDailySync (03:10 Asia/Ho_Chi_Minh, safety net)
        │
  app: accountEntitlementProvider streams entitlements/{uid} → Premium on every device signed in to the account
```

| Piece | Where |
|---|---|
| Page source | `web_onboarding/src/` (`main.js` flow, `logic.js` pure helpers, `i18n.js` EN/VI) |
| Page shell | `web_onboarding/public/` (`index.html`, `styles.css`, `logo.png`) |
| Settings per project | `web_onboarding/config/<projectId>.json` (public values only) |
| Build | `web_onboarding/build.mjs`: writes `public/config.js`, bundles `public/app.js` (both git-ignored) |
| Backend | `functions/src/paypal.js`, exported from `functions/index.js` |
| PayPal products and plans | `functions/scripts/paypal-setup.mjs` |
| App | `Entitlement.platform` / `boughtOnWeb` in `premium_models.dart`; status card in `premium_page.dart` |

## 1. PayPal developer apps

1. Sign in at <https://developer.paypal.com> with the business account that
   will receive payments.
2. **Apps & Credentials → Sandbox → Create App** (type *Merchant*). Note the
   **Client ID** and **Secret**. Repeat under **Live** when you are ready for
   real payments.
3. For sandbox testing, **Testing Tools → Sandbox Accounts** gives you a
   personal (buyer) account to pay with.

Keep the secret out of git and out of this repo's config files. It goes only
into Secret Manager (step 3).

## 2. Create the product and plans

The script creates one product and two plans whose prices match the store
prices: yearly with a 7-day free trial, and monthly. It prints the ids.

```bash
cd functions
PAYPAL_CLIENT_ID=… PAYPAL_CLIENT_SECRET=… npm run paypal-setup -- --env sandbox --currency USD --annual 29.99 --monthly 3.99
```

Run it again with `--env live` and the live credentials for production.
Plans can't change price once subscribers exist; create new plans and update
the ids instead.

## 3. Server settings

Fill in the PayPal lines in `functions/.env.pocketencyclopedia-dev`
(sandbox) and `functions/.env.pocketencyclopedia-b7757` (live):

```
PAYPAL_ENV=sandbox            # live in the prod file
PAYPAL_CLIENT_ID=…
PAYPAL_PLAN_ANNUAL=P-…
PAYPAL_PLAN_MONTHLY=P-…
PAYPAL_WEBHOOK_ID=            # after step 5
```

Then store the secret for each project:

```bash
firebase use dev
firebase functions:secrets:set PAYPAL_CLIENT_SECRET
firebase deploy --only functions,firestore:indexes
```

The deploy adds the `entitlements (platform, expiresAt)` index used by the
daily sync. Repeat with `firebase use prod` and the live secret.

## 4. Page settings

Edit `web_onboarding/config/<projectId>.json`:

- `firebase`: the project's **web app** config (Firebase console → Project
  settings → Your apps → Web). Dev is filled in. Prod still has `REPLACE_ME`:
  add a web app to `pocketencyclopedia-b7757` (or run `tool/admin_setup.sh`
  for prod, which registers one) and copy its values.
- `paypal`: the client id (sandbox for dev, live for prod) and both plan ids.
- `prices`: what the page shows. Keep it equal to the PayPal plans and the
  store prices.
- `links`: App Store and Google Play pages, privacy policy and terms (shown
  when filled in).

These values ship to every browser, which is normal for a Firebase web config
and a PayPal client id. Never put the PayPal secret here; a test checks for it.

Build locally (the deploy runs this for you):

```bash
cd web_onboarding && npm ci
node build.mjs --project pocketencyclopedia-dev       # fails while anything is REPLACE_ME
node build.mjs --project pocketencyclopedia-dev --allow-incomplete   # preview, payments switched off
npm test
```

## 5. Deploy the page and the webhook

```bash
firebase use dev
firebase deploy --only hosting:web
```

The page is served from the project's default site,
`https://pocketencyclopedia-dev.web.app` (prod:
`https://pocketencyclopedia-b7757.web.app`). The admin portal keeps its own
`-admin` site. To use your own domain, add it under Hosting and then under
**Authentication → Settings → Authorized domains**.

Webhook: in the PayPal app (**Webhooks → Add webhook**) enter the
`paypalWebhook` URL printed by the functions deploy (it looks like
`https://us-central1-<project>.cloudfunctions.net/paypalWebhook`) and tick
these events: `BILLING.SUBSCRIPTION.ACTIVATED`, `.UPDATED`, `.RE-ACTIVATED`,
`.CANCELLED`, `.SUSPENDED`, `.EXPIRED`, `.PAYMENT.FAILED`,
`PAYMENT.SALE.COMPLETED` and `PAYMENT.SALE.REFUNDED`. Copy the **Webhook ID** into `PAYPAL_WEBHOOK_ID`
and deploy functions again. The setup script can also create it:
`--webhook-url <url>`.

Without a webhook id the endpoint rejects every call (signature checks can't
run), and Premium still updates through the page and the daily sync.

## 6. Test (sandbox)

1. Open the dev page, go through the steps, create an account and subscribe
   with the sandbox buyer.
2. The page should say "Premium is on!". In Firestore,
   `entitlements/{uid}` has `platform: "paypal"`.
3. Sign in to the dev app with the same email: Premium is on, and the
   Premium page says the plan is managed where it was set up.
4. Cancel in the sandbox buyer's PayPal account (**Settings → Payments →
   Automatic payments**). The webhook sets `willRenew: false`; Premium stays on
   until the paid period ends.

Local runs: serve `web_onboarding/public` on `localhost` and add `?emulators=1`
to use the Auth/Firestore/Functions emulators. With `environment: "dev"`,
`?step=plan` (or `parent`, `child`, `account`) jumps to a step.

## Store rules (read before launch)

- The app never links to the web page and never mentions web or PayPal
  prices. For a web purchase it shows only "managed where it was set up".
  This follows App Store guideline 3.1.3(b) (multiplatform services) and
  Google Play's payments policy, which let people use what they bought
  elsewhere but restrict steering them out of the app. Check the current
  rules for each country before launch; they have been changing.
- Market the web page outside the app (your website, email, schools).
- The in-app subscriptions stay available, so app-only users can still buy.
- Accounts are for adults. The page asks the payer to confirm they are a
  parent or guardian aged 18+, and the child questions stay in the browser
  tab (`sessionStorage`) and are never sent.

## How Premium is decided

`paypalEntitlement()` in `functions/src/paypal.js`:

- **ACTIVE:** on until the next billing time + 3 days' grace; "trial" while
  the trial cycle hasn't been paid yet.
- **CANCELLED / EXPIRED:** on until the end of the last paid period
  (last payment + 1 year or 1 month).
- **APPROVAL_PENDING, APPROVED, SUSPENDED:** off. Right after approval PayPal
  can report APPROVED for a few seconds, so the page retries before showing
  "couldn't confirm yet"; the webhook turns Premium on either way.

A web subscription never shortens a longer store subscription on the same
account, and a PayPal subscription can belong to only one account.
