# Premium setup (App Store, Google Play, Cloud Functions)

What has to exist outside the code before Premium can be bought. Do it for
**dev** first (`pocketencyclopedia-dev`, `com.pocketencyclopedia.app.dev`),
test, then repeat for **prod** (`pocketencyclopedia-b7757`,
`com.pocketencyclopedia.app`).

## 0. Try it without the stores (dev only)

```bash
fvm flutter run --flavor dev --dart-define=BILLING=fake
```

A pretend store sells both plans instantly (annual = 7-day trial). It never
talks to Apple, Google or the server, and is ignored in prod builds.

## 1. App Store Connect

1. **Agreements, Tax and Banking**: accept the Paid Apps agreement and add a
   bank account. Nothing can be sold until this is done.
2. App → **Subscriptions** → create a group *Pocket Premium* with:
   - `premium_annual`: 1 year, **Family Sharing on**, introductory offer
     **Free trial, 1 week** (the app says "7 days"; keep them the same, see
     `PremiumProducts.appStoreTrialDays`).
   - `premium_monthly`: 1 month, Family Sharing on.
   Add a display name, description and review screenshot (the paywall) for
   each, in English and Vietnamese.
3. **Users and Access → Integrations → In-App Purchase**: generate a key.
   Note the **Key ID** and **Issuer ID**, and download the `.p8` file once.
4. App Store review notes: the parental gate is a multiplication question;
   give the reviewer an example ("type the answer to the sum shown").

## 2. Google Play Console

1. **Monetize → Products → Subscriptions**: create
   - `premium_annual` with one base plan (yearly, auto-renewing) and an
     offer **Free trial 7 days** for new customers;
   - `premium_monthly` with one base plan (monthly).
2. **Users and permissions**: invite the Cloud Functions service account
   (`<project-number>-compute@developer.gserviceaccount.com`, or the one shown
   on the function in the Google Cloud console) with **View financial data,
   orders and cancellation survey responses** and **Manage orders and
   subscriptions**.
3. In Google Cloud for the same Firebase project, enable the **Google Play
   Android Developer API**.
4. Add testers under **License testing** so test purchases are free and
   renew quickly.

## 3. Server settings

Non-secret ids live in `functions/.env.<projectId>` (already created; fill in
the Apple ids):

```
APP_BUNDLE_ID=com.pocketencyclopedia.app.dev
ANDROID_PACKAGE=com.pocketencyclopedia.app.dev
APPLE_ISSUER_ID=…
APPLE_KEY_ID=…
ENFORCE_APP_CHECK=false   # true in prod
```

The App Store key is a secret (never commit the `.p8`; `*.p8` is ignored):

```bash
firebase use dev
firebase functions:secrets:set APPLE_IAP_PRIVATE_KEY < SubscriptionKey_XXXX.p8
firebase deploy --only functions:verifyPurchase,firestore:rules,firestore:indexes
```

## 4. Legal pages

The paywall must link to a privacy policy, and to terms of use (on iOS the
Apple standard licence is used when you don't have your own). Pass them at
build time:

```bash
--dart-define=PRIVACY_URL=https://example.com/privacy \
--dart-define=TERMS_URL=https://example.com/terms
```

Also fill in **App Privacy** (App Store) and **Data safety** (Play): purchase
history is used for app functionality, linked to the account when signed in.
No third-party analytics or ads SDKs are included.

## 5. Test

- iOS: a Sandbox Apple Account (Settings → App Store → Sandbox Account) on a
  real device, or a StoreKit configuration file in Xcode. The server tries
  the production API first and falls back to sandbox automatically.
- Android: an internal-testing build installed from Play, with a licence
  tester signed in.
- Check: buy annual → trial badge on the paywall's status card; sign in →
  `entitlements/{uid}` appears; sign in on another device → Premium there;
  cancel in the store → "Ends <date>" after the next check.

## How it works

```
App (in_app_purchase) ──receipt──▶ verifyPurchase ──▶ Apple / Google APIs
        ▲                                │
        │ entitlement (cached on device) ├─▶ entitlements/{uid}   (signed in)
        └────────────────────────────────┴─▶ purchaseLinks/{id}   (one account per subscription)
```

Not yet done (planned): App Store Server Notifications and Play real-time
developer notifications, so refunds and cancellations update without
waiting for the device's next check.

## Web sign-up (PayPal)

Parents can also subscribe on the web with PayPal; the app picks it up from
the signed-in account. Setup and store-policy notes: `docs/web-onboarding.md`.
