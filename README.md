# Pocket Encyclopedia

Illustrated topics, question-style search, bookmarks and quizzes. Flutter app
on Riverpod 3 + Firebase, with `dev` and `prod` flavors. Browsing works as a
guest; accounts are for parents/adults and only add synced bookmarks.

This is an independent project: the writing in `tool/seed/content.json` is
original sample content, and no third-party encyclopedia text, artwork or
branding is used.

## What's in v1

| Area | Where | Notes |
|---|---|---|
| Topic browser | `features/encyclopedia` | Categories grid → article list → article |
| Illustrated articles | `article_page.dart`, `labelled_illustration.dart` | Tappable image labels, key facts, “Keep exploring” trail, sources, visible review status |
| Search | `features/search` | Topic names *and* questions (“Why do volcanoes erupt?”), debounced, ranked, recent searches |
| Bookmarks | `features/bookmarks` | One Firestore listener, per-article selectors, optimistic toggle with rollback, swipe-to-remove + undo |
| Quizzes | `features/quizzes` | Instant feedback, explanations, link back to the article, score screen |
| Today | `features/today` | Finite daily picks on Explore: curiosity of the day, question of the day, continue reading; hide/customise per device |
| Reading levels | `reading_providers.dart`, `glossary_text.dart` | Younger/Older text switch, read-aloud (device TTS), tap-to-define glossary words |
| Link previews & contents | `article_preview_sheet.dart`, `article_page.dart` | Peek at related topics before leaving; jump-to-section sheet |
| Auth | `features/auth` | Email/password; guest mode everywhere; `/account` requires sign-in |
| L10n | `lib/l10n/*.arb` | English + Vietnamese UI (content is English for now) |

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

The script refuses project ids that don't look like dev/demo/staging unless
`--allow-prod` is passed. It leaves `reviewedAt` empty: an editor should
fact-check each article and set it, and the app shows “Not yet editorially
reviewed” until then.

### 3. Run

```bash
flutter run --flavor dev
flutter run --flavor prod --release
```

Native flavors (bundle ids, app names, iOS schemes) are already applied via
`flavorizr.yaml`. Re-run only the native processors listed in that file
after editing it.

## Tests

```bash
flutter analyze
flutter test                            # 66 tests: unit, datasource (fake Firestore), widget, seed-content
cd firebase/rules-test && npm install && npm test   # 9 security-rules tests on the emulator
```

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
