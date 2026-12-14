# Pocket Encyclopedia

Illustrated topics, question-style search, bookmarks and quizzes. Flutter app
on Riverpod 3 + Firebase, with `dev` and `prod` flavors. Browsing works as a
guest; accounts are for parents/adults and only add synced bookmarks.

This is an independent project: the writing in `tool/seed/content.json` and
`tool/content_package/example/` is original sample content, and no third-party
encyclopedia text, artwork or branding is included in this repository.
Licensed content from a publisher arrives as a **content package** that the
publisher supplies, and is imported with its own credit line (see below).

## What's in v1

| Area | Where | Notes |
|---|---|---|
| Navigation & look (v2.0) | `core/routing/shell_scaffold.dart`, `core/theme/` | Discover · Explore · Search · Saved · Profile; editorial design tokens (`docs/design-system.md`); sidebar and reading column on wide screens |
| Discover & Explore (v2.0) | `encyclopedia/presentation/pages/discover_page.dart`, `features/explore` | Featured article and Today on Discover; subjects, editors' picks, trending and recently updated on Explore |
| Profile & settings (v2.0) | `features/profile` | Account, readers, Premium, settings (language, appearance, reading, notifications, privacy with account deletion), policy pages |
| Reading library (v2.0) | `features/history`, `features/collections`, `bookmarks_page.dart` | History synced across devices (newest wins) with "continue where you left off"; editor-made collections; Saved tab with articles, collections and history |
| Richer articles (v2.0) | `article_blocks.dart`, `article_block_view.dart`, `features/feedback` | Callouts, quotes, lists, infoboxes, tables, timelines; numbered citations; people/places/events; whole-article language rule; Report a problem |
| Timeline and Map (v2.2) | `features/atlas`, `assets/maps/` | Dated articles in periods; places on an offline Equal Earth world map (Natural Earth outline, no map service) with a list view; "On the timeline / On the map" in articles |
| Connections and offline (v2.2) | `connections_providers.dart`, `connections_page.dart`, `field_guides_providers.dart` | Typed links between articles shown from both sides with a walkable explorer; "Because you read …" on Discover; single articles saved on the device for offline reading (up to 50, no account) |
| Reading counts (v2.0) | `features/usage`, `functions/src/stats.js` | Anonymous totals (views, searches, words that found nothing) batched to the `logUsage` function; trending list rebuilt daily |
| Web reader (v2.0) | `web/`, `docs/web-reader.md` | The same app in the browser (`--dart-define=FLAVOR=…`) |
| Topic browser | `features/encyclopedia` | Categories grid → article list → article |
| Illustrated articles | `article_page.dart`, `labelled_illustration.dart` | Tappable image labels, key facts, “Keep exploring” trail, sources, visible review status |
| Search | `features/search` | Topic names *and* questions (“Why do volcanoes erupt?”), debounced, ranked, recent searches |
| Bookmarks | `features/bookmarks` | One Firestore listener, per-article selectors, optimistic toggle with rollback, swipe-to-remove + undo |
| Quizzes | `features/quizzes` | Instant feedback, explanations, link back to the article, score screen |
| Today | `features/today` | Finite daily picks on Explore: curiosity of the day, question of the day, continue reading; hide/customise per device |
| Reading levels | `reading_providers.dart`, `glossary_text.dart` | Younger/Older text switch, read-along with word highlighting in the content language (device TTS), listen from any section, tap-to-define glossary words |
| Reading appearance | `core/theme/appearance.dart`, `appearance_sheet.dart` | System / Light / Sepia / Dark themes, article text size on top of the phone's setting, dimmed pictures in dark (device setting) |
| Picture viewer | `picture_viewer.dart` | Full-screen picture: pinch or double-tap zoom, tappable labels, caption, swipe down to close |
| Surprise me | `surprise_providers.dart` | Random published article from Explore and the end of each article; never repeats the last five |
| Speed & offline | `core/widgets/skeleton.dart`, `core/riverpod/cache_for.dart`, `bootstrap.dart` | Skeleton loading, 5-minute article cache, preview prefetch, display-size image decoding, reading progress bar, 100 MB Firestore offline cache |
| Readers | `features/profiles` | Up to 5 readers per device (1 free), each with a name, picture and reading level; "Who's reading?" switcher on Explore |
| Premium | `features/premium`, `functions/src/purchases.js` | Family yearly (7-day trial) / monthly subscriptions via App Store & Google Play, checked server-side; parental gate before purchases and settings. Setup: `docs/premium-setup.md` |
| Field guides | `features/field_guides` | Download themed article sets with pictures for offline reading; free and Premium guides; editors manage them in the admin portal |
| Quick answers | `features/answers`, `search_page.dart` | Editor-written answer card above Search results for questions, in the reader's level |
| Learning paths | `features/paths` | Ordered trails of articles with per-reader progress and an optional quiz; free and Premium paths |
| Streaks & reminder | `features/progress` | Per-reader streak with one rest day a week; optional daily local reminder behind the parental gate |
| Fact cards | `features/sharing` | Share an article's key facts as branded square pictures (behind the parental gate) |
| Explore by picture | `features/pictures` | Grid of labelled pictures and a "find it" tapping game |
| Side-by-side reading | `bilingual_providers.dart`, `article_page.dart` | English under Vietnamese (or the reverse), paragraph by paragraph |
| Family report | `features/progress/presentation/pages/family_report_page.dart` | Each reader's week for parents, with a question to talk about |
| Web sign-up | `premium/presentation/widgets/web_checkout.dart`, `functions/src/paypal.js` | In the web reader (`/family`), parents subscribe with PayPal; Premium follows the account into the app. Setup: `docs/web-onboarding.md` |
| Link previews & contents | `article_preview_sheet.dart`, `article_page.dart` | Peek at related topics before leaving; jump-to-section sheet |
| Auth | `features/auth` | Email/password; guest mode everywhere; `/account` requires sign-in |
| L10n | `lib/l10n/*.arb`, `core/firestore/localized_json.dart` | English + Vietnamese UI; content shows `i18n.vi` on Vietnamese devices with per-string English fallback |
| Admin portal | `admin/`, `functions/` | Flutter web portal for editors and admins: bilingual editors, publishing workflow, Today calendar, packages, roles; since v2.0 review queue with request changes, scheduling, revisions, media library, translations, home sections, reader feedback and audit log. See `docs/admin-portal.md` |
| Credits | `features/about`, `article_page.dart` | Credit line under each article; About lists every content source and the open-source licences |

## Architecture

Feature-first `data / domain / presentation`, as in the
*flutter-riverpod-firebase-architecture* conventions:

- Datasources throw, repositories return `ResultFuture<T>`
  (`Either<Failure, T>`) via `mapToFailure`. Widgets only ever show
  `failure.displayMessage(l10n)`.
- Models (freezed + json, Firestore `Timestamp` converter) → `toEntity()`;
  entities have no Firestore types.
- DI with plain `Provider`s; reads are `FutureProvider`/`StreamProvider`;
  mutations are `StateNotifier`s with freezed state.
- `bookmarksProvider` returns an empty stream for guests, so they never hit
  `users/…` and never see permission errors.
- `bootstrap.dart`: Firebase (DEFAULT app, Dart-side options) → App Check →
  prefs → `ProviderContainer` (network-only retry policy) → Crashlytics →
  eager `sessionCleanupProvider` → `runApp`.
- Sign-out: `BeforeSignOutHooks` (empty in v1; FCM token removal goes here
  later) then `sessionCleanupProvider` wipes per-user local state.
- Content is never written by the app. Rules allow reading only
  `status == 'published'` articles/quizzes; bookmarks are owner-only,
  immutable, shape-checked, and `createdAt` must equal `request.time`.

## Setup

Requires Flutter 3.50+ (uses `package:material_ui`), Node 20+, Java 21 (emulator).

```bash
flutter pub get
dart run build_runner build      # freezed / json
flutter gen-l10n                 # also runs automatically on build
```

### 1. Firebase projects

| Flavor | Project ID | App ID (Android package / iOS bundle) |
|---|---|---|
| dev | `pocketencyclopedia-dev` | `com.pocketencyclopedia.app.dev` |
| prod | `pocketencyclopedia-b7757` | `com.pocketencyclopedia.app` |

Firestore lives in **nam5** (US multi-region) in both projects. A
database's location can't be changed after it's created.

**One-time console steps per project** (already done for both):
Firestore database (Standard edition, nam5, production mode) and
Authentication → Email/Password.

**Then run once on your Mac:**

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
./tool/firebase_setup.sh
```

It registers the Android and iOS apps in each project and writes:
- `lib/firebase_options_{dev,prod}.dart`
- `android/app/src/{dev,prod}/google-services.json`
- `ios/flavors/{dev,prod}/GoogleService-Info.plist`

It then deploys the Firestore rules and indexes to both projects. The app
refuses to start while the placeholder options are still in place.

**iOS config files:** FlutterFire adds a build phase that copies the plist
for the build configuration being built (`Debug-dev`, `Release-prod`, …), so
a dev build never bundles the prod file. The plist is also what Crashlytics
uses to upload iOS crash symbols.

### 2. Seed content

```bash
cd tool/seed && npm install
npm run validate                                     # checks content.json
gcloud auth application-default login   # once, as yourself
node seed.mjs --project pocketencyclopedia-dev
# or simply: ./tool/firebase_setup.sh --seed-dev
```

**Dev mock data** (`tool/seed/mock_content.json`, generated by
`generate_mock.mjs`) fills dev with about 40 more articles, quizzes and two
weeks of Today picks, plus edge cases: drafts and archived articles, an empty
category, a 10-section article, a long title, a Vietnamese title, a broken
image, a quiz with an invalid question, and Today picks pointing at drafts.
The text is placeholder, every id starts with `mock-`, and the seed script
refuses to write mock data to any non-dev project.

```bash
cd tool/seed
npm run seed:dev:mock     # curated + mock into pocketencyclopedia-dev
npm run clean:dev:mock    # remove every mock doc again
npm run mock:generate     # regenerate mock_content.json after editing the generator
# or: ./tool/firebase_setup.sh --seed-dev-mock
```

The script refuses project ids that don't look like dev/demo/staging unless
`--allow-prod` is passed. It leaves `reviewedAt` empty: an editor should
fact-check each article and set it, and the app shows “Not yet editorially
reviewed” until then.

### 3. Import a content package (optional)

Articles, pictures, captions, labels, categories and quizzes from a publisher
(or your own team) come as a folder in the format described in
`docs/content-package.md`. The importer validates it, uploads pictures to
Cloud Storage and writes Firestore, stamping every document with the
package's source and credit line.

```bash
cd tool/content_package && npm install
node validate.mjs ./example
node import.mjs ./example --project pocketencyclopedia-dev --dry-run
node import.mjs ./example --project pocketencyclopedia-dev --publish
node import.mjs --remove-package example-2026-12 --project pocketencyclopedia-dev
```

Turn on Storage in the console first if the package has pictures.

### 4. Admin portal

```bash
./tool/admin_setup.sh                                           # web app config, Hosting site, functions, rules (both projects)
./tool/admin_setup.sh --only dev --grant-admin you@example.com  # first admin
./tool/admin_setup.sh --only dev --deploy                       # https://pocketencyclopedia-dev-admin.web.app
```

Details, roles and local emulator use are in `docs/admin-portal.md`.

### 5. Run

```bash
flutter run --flavor dev
flutter run --flavor prod --release
```

Native flavors (bundle ids, app names, iOS schemes) are already applied via
`flavorizr.yaml`. Re-run only the native processors listed in that file
after editing it.

## Tests

Every push and pull request runs all of these on GitHub Actions
(`.github/workflows/ci.yml`, see `docs/ci.md`).

```bash
flutter analyze
flutter test                            # app: unit, datasource (fake Firestore), widget, content
cd firebase/rules-test && npm ci && npm test        # Firestore + Storage rules, incl. staff roles
cd tool/content_package && npm ci && npm test       # content-package validator and Firestore mapping
cd functions && npm ci && npm run test:unit         # purchases, PayPal, SEO pages
cd functions && PATH=$PWD/../firebase/rules-test/node_modules/.bin:$PATH npm test   # functions on the emulators
cd tool/seed && npm ci && node seed.mjs --dry-run && npm test   # seed data is valid; data migrations
cd admin && fvm flutter test            # admin portal: workflow + page tests
cd admin/contract_test && fvm flutter test   # portal writes read correctly in the app (EN + VI)
```

Before a release, go through `docs/release-checklist.md`.

`test/content/seed_content_test.dart` loads the real `content.json` and checks
that every suggested question on the Search tab finds the intended article,
so content and search stay in sync.

Specs live in `docs/specs/`, one file per feature (index: `docs/specs/README.md`).

App icons, launch screens and the in-app logo are generated from SVG sources:
see `docs/branding.md` (`python3 tool/branding/generate_icons.py`).

**Scheduling Today:** add entries to `daily` in `tool/seed/content.json`
(`{date, articleId, hook?, quizId?, questionIndex?}`) and re-run the seed.
Days without an entry use an automatic rotation.

## Before launch: checklist

- [ ] Real illustrations in Firebase Storage (original or licensed); set `hero.imageUrl` and tune label `x`/`y`.
- [ ] Editorial review of every article (set `reviewedAt` / `reviewedBy` from tooling).
- [ ] Parental gate before any external link or account creation (Apple Kids category / Google Families policy). Sources are shown as text only for now.
- [ ] Privacy policy and data-safety forms: guests send no personal data; adult accounts store email + bookmarks.
- [ ] Register App Check debug tokens for dev devices; enforce App Check on Firestore once traffic looks right.
- [ ] Read-aloud: test voices on real devices; for Vietnamese content, switch the TTS language per locale (`SpeechService`).
- [ ] Translate content (add per-locale fields or a `locales/{lang}` subcollection) to go with the Vietnamese UI.
- [ ] Search: once the catalogue reaches thousands of articles or needs typo tolerance, swap `SearchRemoteDataSource` for the Algolia/Typesense extension (the repository interface stays).

## Next features (from the product brief)

Offline packs (Firestore bundles + downloaded images, cleared in
`sessionCleanupProvider`), family profiles with reading levels, “Curiosity of
the day” (Remote Config or a scheduled Function), compare cards, and timelines.
