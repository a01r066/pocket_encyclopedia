# Content package format

A **content package** is a folder of JSON files and images that
`tool/content_package/import.mjs` loads into Firestore and Cloud Storage. Use
it for content you license from a publisher (convert their delivery files into
this format) and for your own original content.

The importer never decides who gets credit: the source name and credit line
come from the package's `manifest.json`, exactly as your licence requires.

## Layout

```
my-package/
  manifest.json          # who the content is from, credit line, languages
  categories.json        # optional: categories this package adds or updates
  articles/*.json        # one file per article
  quizzes/*.json         # optional: one file per quiz
  images/...             # pictures referenced by articles (jpg, png, webp; ≤ 5 MB each)
```

See `tool/content_package/example/` for a complete, valid package.

## Localised text

Every user-visible string is an object keyed by language: `{"en": "…", "vi": "…"}`.
`en` is required. Other languages are optional per string; the app falls back
to English for any string that has no translation. List the languages the
package provides in `manifest.languages`; the validator warns about strings
missing a listed language.

## manifest.json

```json
{
  "packageId": "example-2026-12",
  "version": "1.0.0",
  "languages": ["en", "vi"],
  "source": {
    "id": "pocket-original",
    "name": {"en": "Pocket Encyclopedia editorial team", "vi": "Nhóm biên tập Bách khoa bỏ túi"},
    "creditLine": {"en": "Text and illustrations © 2026 Pocket Encyclopedia", "vi": "Nội dung và hình minh họa © 2026 Bách khoa bỏ túi"},
    "url": "https://example.com/",
    "licenceRef": "internal"
  }
}
```

- `packageId`: `[a-z0-9-]`, unique per delivery. Every imported doc records it,
  so a package can be removed with `--remove-package`.
- `source.id`: `[a-z0-9-]`. Imported into `contentSources/{id}` and stamped on
  every article as `sourceId`; the app shows `creditLine` on each article and
  lists all sources on the About screen.
- `licenceRef`: free text for your records (agreement number, date). Not shown
  in the app.

## categories.json

```json
[
  {
    "id": "weather",
    "title": {"en": "Weather", "vi": "Thời tiết"},
    "description": {"en": "Rain, wind, storms and rainbows.", "vi": "Mưa, gió, bão và cầu vồng."},
    "icon": "earth",
    "accent": "#2F7FC1",
    "order": 20
  }
]
```

`icon` is one of `space earth living_world human_body history science culture other`.
Since v2.2 a category may have `"parentId"`: a top-level subject (in this
file or already in Firestore) it sits under, one level deep.
An article's `categoryId` must be a category in this file or one already in
Firestore (pass `--allow-existing-categories` to skip that check).

## articles/<id>.json

```json
{
  "id": "rainbows",
  "categoryId": "weather",
  "status": "published",
  "readingMinutes": 2,
  "title": {"en": "Rainbows", "vi": "Cầu vồng"},
  "summary": {"en": "…", "vi": "…"},
  "juniorSummary": {"en": "…", "vi": "…"},
  "hero": {
    "image": "images/rainbow.png",
    "altText": {"en": "…", "vi": "…"},
    "credit": {"en": "Illustration: …"},
    "labels": [{"text": {"en": "…"}, "x": 0.5, "y": 0.3, "detail": {"en": "…"}}]
  },
  "sections": [{"heading": {"en": "…"}, "body": {"en": "…"}, "juniorBody": {"en": "…"}}],
  "keyFacts": [{"label": {"en": "…"}, "value": {"en": "…"}}],
  "glossary": [{"term": {"en": "…"}, "definition": {"en": "…"}}],
  "relatedIds": ["clouds"],
  "sources": [{"title": "…", "url": "https://…"}],
  "keywords": {"en": ["light", "rain"], "vi": ["ánh sáng"]}
}
```

- `id`: `[a-z0-9-]`, unique across the package; it becomes the Firestore id.
- `status`: `draft` (default) or `published`. `import.mjs --publish` publishes
  everything in the package. Importing as draft first lets an editor check the
  content in the dev app before it goes live.
- `hero.image`: a path inside the package. The importer uploads it to Cloud
  Storage under `content/<packageId>/` and stores its download URL.
  `x`/`y` are fractions (0–1) of the picture's width and height.
- `glossary`: each term must appear (whole word) in that language's section text.
- `keywords`: extra search words. The importer also derives search terms from
  the title in every language.
- Optional: `juniorSummary`, `juniorBody`, `hero`, `keyFacts`, `glossary`,
  `relatedIds`, `sources`, `keywords`, and the v2.2 fields below.

### Since v2.2

```json
{
  "contentType": "place",
  "subtitle": {"en": "An ancient wonder at Giza, Egypt"},
  "hero": {"image": "images/pyramid.png", "altText": {"en": "…"},
           "credit": {"en": "Photo: A. Author, CC BY 4.0"},
           "licence": "cc-by", "sourceUrl": "https://…"},
  "sections": [{
    "heading": {"en": "…"},
    "body": {"en": "Built for King Khufu.[^aera]"},
    "blocks": [
      {"type": "callout", "tone": "tip", "title": {"en": "…"}, "text": {"en": "…"}},
      {"type": "list", "ordered": false, "items": [{"en": "…"}]},
      {"type": "quote", "text": {"en": "…"}, "attribution": {"en": "…"}},
      {"type": "infobox", "title": {"en": "…"}, "items": [{"label": {"en": "…"}, "value": {"en": "…"}}]},
      {"type": "table", "caption": {"en": "…"}, "columns": [{"en": "…"}], "rows": [[{"en": "…"}]]},
      {"type": "timeline", "items": [{"date": {"en": "2560 BCE"}, "title": {"en": "…"}, "text": {"en": "…"}}]}
    ]
  }],
  "sources": [{"id": "aera", "title": "…", "url": "https://…"}],
  "when": {"start": -2560, "end": -2540, "label": {"en": "About 2560 BCE"}},
  "place": {"lat": 29.9792, "lng": 31.1342, "label": {"en": "Giza, Egypt"}},
  "connections": [{"type": "locatedIn", "articleId": "egypt"}]
}
```

- `hero.licence` (**required with a picture**): `original`, `licensed`,
  `cc0`, `public-domain`, `cc-by` or `cc-by-sa`. `licensed` and the CC BY
  licences need `hero.credit`. The importer records each picture in the
  portal's media library (`media/<packageId>--<file>`) with its licence,
  credit and `sourceUrl`; removing the package removes those entries.
- `contentType`: `article` (default), `person`, `place`, `event`, `concept`,
  `organization` or `species`.
- Citations: `[^id]` in a section's text must match a source `id`
  (letters, digits, `-`, `_`). The app numbers them and links to the source.
  An uncited source is a warning.
- `blocks`: shown after the section's text. Table rows have one cell per
  column. A callout `tone` is `info`, `tip` or `warning`. `id`s are added
  when missing.
- `when`: whole years, negative for BCE; puts the article on the Timeline.
  `place`: degrees (stored to 4 decimals); puts it on the Map.
- `connections`: `type` is `partOf`, `includes`, `causes`, `causedBy`,
  `influenced`, `influencedBy`, `createdBy`, `created`, `locatedIn`,
  `locationOf` or `relatedTo`. Set each link once; the other article shows
  the opposite. The importer also writes `connectionIds`.
- Vietnamese for blocks, `subtitle`, `when.label` and `place.label` follows
  the usual `{"en": …, "vi": …}` objects. An article shows in Vietnamese only
  when its title, summary and every section are translated.

## quizzes/<id>.json

```json
{
  "id": "weather-basics",
  "categoryId": "weather",
  "status": "published",
  "order": 10,
  "title": {"en": "Weather basics", "vi": "…"},
  "description": {"en": "…"},
  "questions": [
    {
      "prompt": {"en": "…"},
      "options": [{"en": "…"}, {"en": "…"}],
      "correctIndex": 0,
      "explanation": {"en": "…"},
      "articleId": "rainbows"
    }
  ]
}
```

## How it lands in Firestore

English goes in the existing fields the app already reads (`title`, `summary`,
`sections[].body` …). Other languages go in `i18n.<lang>` with the same shape,
for example `i18n.vi.title` or `i18n.vi.sections[0].body`. The app shows
`i18n.vi` when the device language is Vietnamese, falling back to English
string by string. Every doc also gets `packageId` and `sourceId` (articles also
get `creditLine` in each language).

## Commands

```bash
cd tool/content_package && npm install
node validate.mjs ./example                                            # check a package
node import.mjs ./example --project pocketencyclopedia-dev --dry-run   # show what would change
node import.mjs ./example --project pocketencyclopedia-dev             # import (drafts stay drafts)
node import.mjs ./example --project pocketencyclopedia-dev --publish   # import and publish
node import.mjs --remove-package example-2026-12 --project pocketencyclopedia-dev
```

Authentication is Application Default Credentials
(`gcloud auth application-default login`). Projects whose id doesn't look like
dev/staging need `--allow-prod`. The storage bucket defaults to
`<project>.firebasestorage.app`; pass `--bucket` to override.

Pictures need Cloud Storage turned on (Firebase console → Build → Storage →
Get started) and `firebase/storage.rules` deployed; `tool/firebase_setup.sh`
deploys them and warns if Storage isn't on yet. The rules let anyone read
`content/**` and nobody write from the app; the importer uses the Admin SDK.

The importer also records the package in `contentPackages/{packageId}`
(version, source, counts, languages), which the admin portal lists under
Sources & packages; an admin can remove a package there too.

Running the importer twice is safe: documents and pictures are overwritten in
place. `--remove-package` deletes that package's articles, categories, quizzes
and pictures, and keeps its `contentSources` entry because other packages may
share it.

To try it without touching a real project, run it against the emulators:

```bash
firebase emulators:exec --only firestore,storage --project demo-encyclopedia \
  "cd tool/content_package && node import.mjs ./example --project demo-encyclopedia"
```

## How the app uses it

- Articles, categories, quizzes and content sources are read with
  `localizedJson` (`lib/core/firestore/localized_json.dart`), which lays
  `i18n.<lang>` over the English fields. Ids, links, positions and numbers are
  never taken from a translation, and quiz options switch language only when
  every option is translated.
- The language follows the device (`contentLanguageProvider`), the same way
  the app's own labels do, and the content reloads when it changes.
- Each article ends with its `creditLine`; tapping it opens About, which lists
  every `contentSources` entry with its name, credit and website.
- Categories come only from the `categories` collection, so a package's own
  `categories.json` decides the subjects shown on Explore.
