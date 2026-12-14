#!/usr/bin/env bash
# Builds the web reader (the Flutter app for browsers) for a Firebase
# project. Run by `firebase deploy --only hosting:web` (predeploy), or by hand:
#
#   ./tool/build_web.sh pocketencyclopedia-dev
#   ./tool/build_web.sh pocketencyclopedia-b7757
#
# Output: build/web. Extra flutter build arguments can follow the project,
# e.g. --dart-define=RECAPTCHA_SITE_KEY=... for App Check.
#
# Keep this file plain ASCII (macOS bash 3.2).
set -euo pipefail

project="${1:-}"
if [ -z "${project}" ]; then
  echo "Usage: tool/build_web.sh <firebase-project-id> [flutter build args]" >&2
  exit 64
fi
shift

case "${project}" in
  pocketencyclopedia-dev) flavor="dev" ;;
  pocketencyclopedia-b7757) flavor="prod" ;;
  *) echo "Unknown project ${project}; expected pocketencyclopedia-dev or pocketencyclopedia-b7757." >&2; exit 64 ;;
esac

cd "$(dirname "$0")/.."
if command -v fvm >/dev/null 2>&1 && [ -f .fvmrc ]; then FLUTTER="fvm flutter"; else FLUTTER="flutter"; fi

if [ "${flavor}" = "prod" ] && grep -q "REPLACE_ME" lib/firebase_options_prod.dart; then
  echo "lib/firebase_options_prod.dart still has REPLACE_ME for the web app. See docs/web-reader.md." >&2
  exit 1
fi

echo "Building the web reader (${flavor}) for ${project}"
${FLUTTER} pub get
${FLUTTER} build web --release --no-web-resources-cdn --dart-define="FLAVOR=${flavor}" "$@"
