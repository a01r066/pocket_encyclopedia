# Web reader

The reader app also builds for the web from the same code. Wide browsers get
a sidebar and a reading column with the contents beside it; narrow ones get
the phone layout.

## Run and build

Flavors don't exist on the web, so the project is chosen with a define:

```bash
flutter run -d chrome --dart-define=FLAVOR=dev
flutter build web --release --no-web-resources-cdn --dart-define=FLAVOR=dev
# prod
flutter build web --release --no-web-resources-cdn --dart-define=FLAVOR=prod
```

`--no-web-resources-cdn` bundles the Flutter engine; fonts are bundled
already. FlutterFire still loads the Firebase JS SDK from `gstatic.com`.

## Firebase web app

- **Dev** uses the project's existing web app (the one the admin portal
  uses), in `lib/firebase_options_dev.dart`.
- **Prod** is a placeholder (`REPLACE_ME`) until a web app is registered in
  `pocketencyclopedia-b7757`. Run
  `flutterfire configure --project=pocketencyclopedia-b7757 --out=lib/firebase_options_prod.dart --platforms=android,ios,web`
  (or copy the web app's config by hand). The web build refuses to start
  while the placeholder is there.
- Add the hosting domain to **Authentication → Settings → Authorized
  domains** if you use your own domain.

## What differs from the mobile app

| | Mobile | Web |
|---|---|---|
| Premium | App Store / Google Play, or the family account | Family plan with PayPal (`/family`, see `docs/web-onboarding.md`), or sign in to an account that has Premium |
| Field guides | Download for offline reading | Read online; no download |
| Daily reminder | Local notification | Not available (Settings hides it) |
| Crash reports | Crashlytics | Browser console |
| App Check | Play Integrity / App Attest | Off unless `--dart-define=RECAPTCHA_SITE_KEY=…` is given |
| Fact cards | Share sheet | Browser share or download |

## Hosting

The web reader is the project's default Hosting site (target `web`):

```bash
firebase use dev
firebase deploy --only hosting:web    # predeploy: tool/build_web.sh $GCLOUD_PROJECT
```

`tool/build_web.sh` maps the project to the flavor (dev / prod), refuses a
prod build while the web app config is `REPLACE_ME`, and writes `build/web`.
Every path falls back to `index.html`, so links such as `/article/volcanoes`
or `/family` open directly. `/join` redirects to `/family`.

## Search engines and link previews

The reader is drawn in the browser, so search engines that don't run
JavaScript and chat apps building link previews would see an empty page.
Three Cloud Functions (`functions/src/seo.js`) fill the gap; Hosting
rewrites to them and its CDN caches the answers:

| Path | Function | What it returns |
|---|---|---|
| `/article/<id>` | `seoArticle` | The app's own `index.html` with the article's title, description, canonical link, `hreflang` links, Open Graph and Twitter tags, JSON-LD (`Article`) and the article's text inside `<noscript>`. The app then starts as usual. Unknown or unpublished ids get a 404 with the plain app page. |
| `/sitemap.xml` | `sitemap` | Discover, Explore, every subject, published collection and published article, with a Vietnamese entry (`?lang=vi`) for fully translated articles. |
| `/robots.txt` | `robots` | Dev (`SITE_INDEXABLE=false`): `Disallow: /`. Live: allows public pages, keeps Saved, Profile, Settings, sign-in and reader pages out, points to the sitemap. |

**Languages:** English at `/article/<id>`, Vietnamese at
`/article/<id>?lang=vi`, only when the whole article is translated (the
app's one-language rule); otherwise the page is English and the canonical
link points to the English address. Opening a link with `?lang=vi` (or
`en`) shows the reader in that language for the visit.

While the reader moves around, the app keeps the tab title, description,
canonical link and `<html lang>` in step (`lib/core/web/`): articles,
subjects and collections describe themselves; other pages use the tab name.
Private pages get no canonical link.

Check after a deploy: `curl -s https://<site>/article/volcanoes | head -40`
should show the article's `<title>` and meta tags.
