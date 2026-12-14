# Release checklist

Go through this before each store release and each deploy of the web
reader to the live project. It follows the product blueprint's MVP release
gate. Items marked **(CI)** are checked automatically on every push
(`docs/ci.md`); the rest need a person.

## 1. Builds and tests
- [ ] CI is green on the commit being released **(CI)**: app, admin portal,
      contract tests, rules, functions, seed, content packages, web builds,
      Android dev build.
- [ ] `build/build_check.sh` on the Mac passes: iOS dev build, `pod install`.
- [ ] Prod builds: `flutter build ipa --flavor prod`, `flutter build appbundle --flavor prod`,
      `./tool/build_web.sh pocketencyclopedia-b7757`.
- [ ] Release smoke test on a real iPhone and a real Android phone: open
      Discover, read an article to the end, search, save and unsave, switch
      language, switch theme, sign in and out.

## 2. Content and rights
- [ ] Every published article, picture and package has a written licence
      or is our own work; the media library has licence and credit for every
      picture in use.
- [ ] Citations and picture credits show on each article (spot-check five).
- [ ] Editorial review: the review badge reads "Reviewed …" on launch
      articles; younger-reader text checked.
- [ ] Vietnamese: articles shown in Vietnamese are fully translated
      (Translations page in the portal: nothing "Out of date" for launch
      articles).

## 3. Accessibility
- [ ] Automated: 200 % text on a small phone (EN and VI), 150 % in a wide
      browser, 48 dp touch targets, labelled controls, text contrast in light,
      sepia and dark (`test/accessibility/a11y_test.dart`) **(CI)**.
- [ ] VoiceOver (iOS) and TalkBack (Android): reach every tab, open an
      article, use contents, read-aloud, bookmark, settings.
- [ ] Keyboard only in the web reader: Tab through navigation, search,
      article links and the PayPal checkout; focus is visible.
- [ ] Reduce motion on: no essential animation is lost.

## 4. Web reader and SEO
- [ ] `https://<site>/robots.txt`: dev says `Disallow: /`; live lists the
      private pages and the sitemap.
- [ ] `https://<site>/sitemap.xml` lists the launch articles (with `?lang=vi`
      where translated).
- [ ] View source of `/article/<id>` (not the rendered page): title,
      description, canonical, `hreflang`, Open Graph and JSON-LD are there.
- [ ] Share an article link in a chat app: the preview shows title, summary
      and picture.
- [ ] Search Console: site verified, sitemap submitted.

## 5. Security, privacy and accounts
- [ ] Firestore and Storage rules deployed from this commit; App Check
      enforced in prod.
- [ ] Account deletion works (Settings → Privacy) and removes history,
      saved items and entitlements.
- [ ] Privacy page matches what the app does (anonymous reading counts,
      feedback without account details, on-device reader data).
- [ ] App Privacy (App Store) and Data safety (Google Play) forms match the
      privacy page.
- [ ] Parental gate before purchases, outside links, sharing and settings
      for grown-ups.

## 6. Payments
- [ ] Store products live; sandbox purchase, restore and cancel tested
      (`docs/premium-setup.md`).
- [ ] PayPal live client and plan ids in `web_checkout.dart` and
      `functions/.env.pocketencyclopedia-b7757`; webhook id set; a live
      subscription tested and cancelled (`docs/web-onboarding.md`).

## 7. After release
- [ ] Watch Crashlytics and the portal dashboard ("Reading, last 7 days",
      searches with no results) for a week.
- [ ] Reader feedback inbox triaged daily during the first week.
