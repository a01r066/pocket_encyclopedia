# Pocket Encyclopedia admin portal

Flutter web app for staff: articles, categories, quizzes, Today picks, content
sources and packages, and roles. Setup, roles and deploys are described in
[../docs/admin-portal.md](../docs/admin-portal.md).

```bash
fvm flutter run -d chrome --dart-define=FLAVOR=dev
fvm flutter run -d chrome --dart-define=USE_EMULATORS=true
fvm flutter test && (cd contract_test && fvm flutter test)
```
