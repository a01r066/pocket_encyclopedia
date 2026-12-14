# Data migrations

Firestore has no fixed schema, but older documents can miss fields that new
code relies on. `tool/seed/migrations.mjs` lists numbered, one-time
changes; `tool/seed/migrate.mjs` applies the ones a project hasn't had yet
and records them in `config/schema` (`version`, `applied[]`). Staff can
read that document; only the Admin SDK writes it.

```bash
cd tool/seed && npm install
node migrate.mjs --list
GOOGLE_APPLICATION_CREDENTIALS=key.json node migrate.mjs --project pocketencyclopedia-dev --dry-run
GOOGLE_APPLICATION_CREDENTIALS=key.json node migrate.mjs --project pocketencyclopedia-dev
GOOGLE_APPLICATION_CREDENTIALS=key.json node migrate.mjs --project pocketencyclopedia-b7757 --allow-prod
```

Use the same service-account key as the seed (`docs/` → seeding). Always
run on dev first and check the result in the app and the portal.

| # | Collection | What it does |
|---|---|---|
| 1 | articles | Adds `updatedAt` (from `publishedAt`, or now) where missing, for Recently updated and the sitemap |
| 2 | articles | Adds `translation {vi, viOutdated: false}` where missing (complete / partial / missing, the app's rule), so the portal's Translations page has no "not checked yet" rows |
| 3 | categories | Removes an empty or self `parentId`, and moves a sub-subject to the top level when its parent is missing or is itself a sub-subject |

## Adding a migration
1. Append `{ id: <next number>, name, collection, change(doc, {remove, now, all}) }`.
   `change` returns the fields to update, or `null`. It must be safe to
   run on a document that already has the change.
2. Add a case to `tool/seed/test/migrate.test.mjs` and run `npm test`.
3. Never edit or renumber a migration that has already run on dev or prod;
   add a new one instead.

CI runs the migration tests and `node migrate.mjs --list` on every push.
