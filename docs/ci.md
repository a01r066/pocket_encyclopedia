# Continuous integration

`.github/workflows/ci.yml` runs on every push to `main`, every pull request
and by hand (Actions → CI → Run workflow). It needs no secrets and deploys
nothing.

| Job | What it checks |
|---|---|
| App | Flutter version equals `.fvmrc`; translations in `lib/l10n/gen` are up to date; `flutter analyze`; `flutter test`; the web reader builds (dev) |
| Admin portal | `admin`: analyze and test; `admin/contract_test`: portal writes read correctly in the app; the portal's web build |
| Rules, functions, seed, packages | Firestore + Storage rules on the emulator; Cloud Functions unit tests and emulator tests; `tool/seed` dry runs (with and without mock data); `tool/content_package` tests and the example package |
| Android dev build | `flutter build apk --debug --flavor dev` (pushes to `main` and manual runs only, because it is slow) |

iOS builds need a Mac with Xcode, so they stay in `build/build_check.sh`
on your machine.

## When it fails
- **Translations are generated:** run `flutter gen-l10n` and commit
  `lib/l10n/gen`.
- **Flutter version matches .fvmrc:** after upgrading Flutter, change
  `FLUTTER_VERSION` in the workflow to the same version.
- **Rules / functions:** run the same command locally (see the README's test
  list); the emulators need Java 21.

## Branch protection (suggested)
GitHub → Settings → Branches → add a rule for `main` that requires the
**App**, **Admin portal** and **Rules, functions, seed, packages** checks to
pass before merging.
