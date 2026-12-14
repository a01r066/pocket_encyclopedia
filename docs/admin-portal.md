# Admin portal

A Flutter web app in `admin/` for managing everything the app shows:
articles, categories, quizzes, Today picks, content sources and imported
packages, plus staff accounts. It talks to the same Firebase projects as the
app. Everything readers see is edited in English and Vietnamese side by side.

## Roles

Staff roles live in a `role` custom claim on the Firebase Auth account. The
same claim is checked in three places: the portal (what it shows), the
Firestore and Storage rules (what is allowed), and the Cloud Functions.

| | Reader (no role) | Editor | Admin |
|---|---|---|---|
| Sign in to the portal | no | yes | yes |
| Read every article and quiz, any status | no | yes | yes |
| Create and edit drafts, send them for review | no | yes | yes |
| Upload pictures | no | yes | yes |
| Change published or archived items | no | no | yes |
| Publish, unpublish, archive, mark reviewed | no | no | yes |
| Delete articles and quizzes | no | no | yes |
| Categories, Today schedule, content sources | no | view | edit |
| Remove imported packages | no | no | yes |
| Users page: give and remove roles | no | no | yes |

Rules a save follows (`admin/lib/core/model/workflow.dart`, mirrored in
`firebase/firestore.rules`):

- Every staff write records `updatedBy` (the user id) and `updatedAt` (server time).
- Changing what readers see on a reviewed article clears its review
  sign-off; an admin marks it reviewed again.
- Publishing sets `publishedAt` once (the first time) and keeps it.
- Nobody can change their own role, so there is always another admin who can undo it.
- Role changes and package removals are written to `adminAudit` (admins can read it).

## First-time setup

Once per project (dev, then prod), from your Mac:

```bash
./tool/admin_setup.sh                 # both projects; or --only dev
```

This registers the portal's web app and writes
`admin/lib/core/firebase/firebase_options_<flavor>.dart`. It creates the
Hosting site `<project>-admin`, deploys the Cloud Functions, the Firestore and
Storage rules and the indexes, and sets CORS on the bucket so the editor can
show pictures.

Then make yourself the first admin. Create an account first (in the app, or
with Google on the portal), then:

```bash
gcloud auth application-default login
./tool/admin_setup.sh --only dev --grant-admin you@example.com
```

After that, give roles to others on the Users page.

To use Google sign-in on the deployed portal, add `<project>-admin.web.app`
under Firebase console → Authentication → Settings → Authorized domains.

## Run and deploy

```bash
cd admin
fvm flutter run -d chrome --dart-define=FLAVOR=dev        # against the dev project
../tool/admin_setup.sh --only dev --deploy                # build + deploy to https://pocketencyclopedia-dev-admin.web.app
../tool/admin_setup.sh --only prod --deploy               # https://pocketencyclopedia-b7757-admin.web.app
```

The header shows which project you're in: DEV (blue), PRODUCTION (red) or
EMULATOR (green).

### Against local emulators (no real data touched)

```bash
firebase emulators:start --only auth,firestore,storage,functions --project demo-encyclopedia
cd functions && npm run emulator-seed          # admin@example.com / editor@example.com, password "password"
cd tool/content_package && node import.mjs ./example --project demo-encyclopedia --publish
cd admin && fvm flutter run -d chrome --dart-define=USE_EMULATORS=true
```

## Pages

- **Dashboard:** counts by status, published articles not yet reviewed, how
  many of the next 14 days have a Today pick, items waiting for review, and
  recent changes. Since v2.0, a "Reading, last 7 days" card with anonymous
  counts from the app: article views per day, the most read articles,
  searches, the share that found nothing and the words that found nothing.
- **Articles:** search (the same keywords the app's search uses, in either
  language), filter by status and category, and open the editor.
  - The editor covers title, summary, younger readers' text, the picture
    (upload, description, credit, and labels you place by clicking on the
    picture), sections, key facts, glossary, sources, related articles,
    extra search words and the credit line.
  - Since v2.0: the kind of article (person, place, event …) and a subtitle;
    blocks inside each section (callout, quote, list, infobox, table,
    timeline; one item per line); and an id per source, so the text can cite
    it as `[^id]` (readers see a number that jumps to the source).
  - Since v2.0, review has three outcomes for an admin: **Publish**,
    **Schedule** (pick a date and time; the `publishScheduledArticles`
    function publishes it within 15 minutes), **Request changes** (back to
    draft with a note the author sees as a banner) or **Reject** (archived,
    with a note). Every save keeps a revision; the History card lists them
    and **Restore** loads an older one into the editor (save to keep it).
  - **Timeline and map** (v2.2): a start year (negative for BCE), an
    optional end year and wording ("About 2560 BCE") put the article on the
    app's Timeline; latitude, longitude and a place name put it on the Map.
  - **How it connects** (v2.2): typed links to other articles (Part of,
    Led to, Influenced, Made by, Found in, Linked to …). The other article
    shows the opposite link, so add each once. Saving also writes
    `connectionIds` so the app can find links from the other side.
  - "Choose from library" in the picture section uses a picture from the
    media library, filling in its description and credit.
  - The Checks panel applies the same rules as the content-package
    validator. Errors block saving, "Before publishing" items block
    publishing, and the rest are warnings, such as untranslated text or a
    glossary word that isn't in the text. Citations that name no source and
    incomplete blocks block publishing. A warning says when Vietnamese
    readers would get the English version (the article is shown in
    Vietnamese only when title, summary and every section are translated).
- **Categories:** drag to reorder Explore; edit title, description, icon and
  colour. A category that is still in use can't be deleted. Since v2.2,
  "Sits under" makes it a sub-subject of a top-level subject (one level);
  sub-subjects show as chips on their subject's page.
- **Quizzes:** questions with 2–6 answers.
  - Mark the correct answer, add an explanation, and optionally link an
    article ("Read more").
  - Vietnamese answers are used only when every answer is translated.
- **Learning paths:** pick articles in order and write one sentence per
  step; optionally end with a quiz. Mark a few *Free*; the rest need Premium.
- **Answers:** a question, a two- or three-sentence answer (plus a
  younger-reader version), the article that explains it and extra keywords.
  The page shows which words Search will match.
- **Field guides:** articles readers download for offline use. Mark one or two
  *Free* as a sample; the rest need Premium. Changing the article list raises
  the version, so readers with an older download are offered an update.
- **Collections:** reading lists on a theme shown on Explore; readers can
  save them and see how many they've read. Same draft → publish workflow.
- **Today:** a month calendar. Pick a day's article, a teaser line and a quiz
  question. Empty days use the app's automatic rotation.
- **Sources & packages:** credits shown on the app's About screen, and the
  packages imported with `tool/content_package`. Removing a package deletes
  everything it imported, through the `adminRemovePackage` Cloud Function.
- **Quizzes, paths, collections, answers and field guides** (v2.2): the
  same Request changes / Reject (with a note), Schedule and History as
  articles.
- **Review queue:** everything in review across articles, quizzes,
  paths, answers, field guides and collections, oldest first, and drafts
  sent back with a note.
- **Home sections:** the featured article on Discover and up to 30 editors'
  picks on Explore (admins). Trending and recently updated fill themselves.
- **Translations:** each article's Vietnamese status (complete, partly done,
  none) and whether the English changed since; updated on every save.
- **Media library:** pictures with title, description, licence, credit and
  source link. Licences that require credit can't be saved without one; only
  complete entries can be picked in the editor. Removing an entry keeps the
  file, since articles may still use it.
- **Reader feedback:** "Report a problem" from the app, by status (new,
  looking into it, fixed, no change needed) with an optional note.
- **Audit log** (admins): role changes, package removals and scheduled
  publishing, written by Cloud Functions.
- **Users:** every account, with role and bookmark count. Roles change
  through the `adminSetUserRole` Cloud Function.

## How it's built

- Same conventions as the app: Riverpod, freezed models, go_router (with a
  role gate in `redirect` and an unsaved-changes guard on editor routes).
- Each feature lives in `features/<name>/{data,domain,presentation}`.
- The codecs (`*_codec.dart`) convert between the editing models, where each
  string is a `LocalizedText {en, vi}`, and the Firestore shape (English
  fields plus an `i18n.vi` overlay).
  - The contract tests in `admin/contract_test/` write documents with the
    portal's codecs and read them back with the app's own data sources, in
    both languages.
  - They also check that re-saving an imported article changes nothing
    readers see.
- Cloud Functions (`functions/`): `adminListUsers`, `adminSetUserRole`,
  `adminRemovePackage`. Each checks the caller's admin claim.
- Look: warm paper background, white rounded cards, serif page titles
  (Source Serif 4), Roboto text, terracotta main actions and green for good
  news. The palette and component styles live in `admin/lib/app/theme.dart`.
- The sidebar's EN/VI switch picks the language titles are shown in, across
  lists and the dashboard. Editors always show both languages side by side.
- Fonts and the Flutter engine are bundled (`--no-web-resources-cdn`). Roboto
  and Source Serif 4 are under the SIL Open Font Licence
  (`admin/assets/fonts/licences/`).

## Tests

```bash
cd admin && fvm flutter test                       # workflow rules + widget tests of the real pages
cd admin/contract_test && fvm flutter test         # portal writes ↔ app reads, EN + VI
cd functions && npm test                           # Cloud Functions on the emulators
cd firebase/rules-test && npm test                 # Firestore + Storage rules, incl. staff roles
```

## Troubleshooting

- **"You don't have permission" after a role change:** roles reach the
  browser with a fresh sign-in token. Press "Check again" on the no-access
  page, or sign out and in again.
- **"A Firestore index is still building":** new indexes take a few minutes
  after `firebase deploy`.
- **Pictures don't show in the editor:** set CORS on the bucket (see the
  setup script). The app itself isn't affected.
- **Google sign-in says the domain isn't authorized:** add the portal's
  domain under Authentication → Settings → Authorized domains.
