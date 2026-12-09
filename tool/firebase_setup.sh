#!/usr/bin/env bash
# One-time Firebase setup for both flavors. Run from anywhere on your Mac:
#
#   ./tool/firebase_setup.sh                  # configure apps (first run) + deploy rules/indexes
#   ./tool/firebase_setup.sh --seed-dev       # ...and load the sample content into dev
#   ./tool/firebase_setup.sh --seed-dev-mock  # ...sample content + dev mock data
#   ./tool/firebase_setup.sh --reconfigure    # re-run flutterfire configure even if done
#
# Needs: Firebase CLI (npm i -g firebase-tools), FlutterFire CLI
# (dart pub global activate flutterfire_cli), and a Google account with
# access to both projects. Safe to re-run.
#
# Console-only steps (done once, before this script): create the Firestore
# database (nam5) and enable Email/Password sign-in in each project.
#
# Keep this file plain ASCII and write variables as ${name}: macOS's bash 3.2
# can read a non-ASCII character right after $name as part of the name.
set -euo pipefail
cd "$(dirname "$0")/.."

DEV_PROJECT="pocketencyclopedia-dev"
PROD_PROJECT="pocketencyclopedia-b7757"
DEV_ID="com.pocketencyclopedia.app.dev"
PROD_ID="com.pocketencyclopedia.app"

SEED=""          # "", "sample" or "mock"
RECONFIGURE=0
for arg in "$@"; do
  case "${arg}" in
    --seed-dev) SEED="sample" ;;
    --seed-dev-mock) SEED="mock" ;;
    --reconfigure) RECONFIGURE=1 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 2 ;;
  esac
done

need() {
  command -v "$1" >/dev/null 2>&1 || { echo "x '$1' not found. $2" >&2; exit 1; }
}
need firebase "Install with: npm install -g firebase-tools"
need flutterfire "Install with: dart pub global activate flutterfire_cli (and add ~/.pub-cache/bin to PATH)"

echo "==> Checking Firebase login..."
firebase login:list 2>/dev/null | grep -q '@' || firebase login

check_firestore() {
  local project="$1"
  if ! firebase firestore:databases:list --project "${project}" 2>/dev/null | grep -q '(default)'; then
    echo "x ${project} has no Firestore database yet." >&2
    echo "  Create it in the console (Standard edition, location nam5, production mode):" >&2
    echo "  https://console.firebase.google.com/project/${project}/firestore" >&2
    exit 1
  fi
}

# True when this flavor's generated config is already in place.
is_configured() {
  local flavor="$1"
  [[ -f "lib/firebase_options_${flavor}.dart" ]] &&
    ! grep -q "REPLACE_ME" "lib/firebase_options_${flavor}.dart" &&
    [[ -f "android/app/src/${flavor}/google-services.json" ]] &&
    [[ -f "ios/flavors/${flavor}/GoogleService-Info.plist" ]]
}

# One run per iOS build configuration: FlutterFire adds a build phase that
# copies the right GoogleService-Info.plist for the configuration being built,
# so a dev build can never pick up the prod file. Android gets one
# google-services.json per flavor source set.
configure() {
  local flavor="$1" project="$2" app_id="$3"
  if [[ "${RECONFIGURE}" -eq 0 ]] && is_configured "${flavor}"; then
    echo "==> ${flavor}: already configured, skipping (use --reconfigure to redo)"
    return
  fi
  for config in Debug Profile Release; do
    echo "==> ${flavor}: configuring ${config}-${flavor} (${project})..."
    flutterfire configure \
      --yes \
      --project="${project}" \
      --platforms=android,ios \
      --out="lib/firebase_options_${flavor}.dart" \
      --android-package-name="${app_id}" \
      --android-out="android/app/src/${flavor}/google-services.json" \
      --ios-bundle-id="${app_id}" \
      --ios-build-config="${config}-${flavor}" \
      --ios-out="ios/flavors/${flavor}/GoogleService-Info.plist" \
      --overwrite-firebase-options
  done
}

deploy_rules() {
  local project="$1"
  echo "==> Deploying Firestore rules and indexes to ${project}..."
  firebase deploy --only firestore:rules,firestore:indexes --project "${project}" --non-interactive
  echo "==> Deploying Storage rules to ${project}..."
  if ! firebase deploy --only storage --project "${project}" --non-interactive; then
    echo "! Storage rules were not deployed to ${project}." >&2
    echo "  Turn on Storage in the Firebase console (Build > Storage > Get started), then run this script again." >&2
    echo "  Only needed before importing content packages with pictures." >&2
  fi
}

check_firestore "${DEV_PROJECT}"
check_firestore "${PROD_PROJECT}"

configure dev "${DEV_PROJECT}" "${DEV_ID}"
configure prod "${PROD_PROJECT}" "${PROD_ID}"

if grep -q "REPLACE_ME" lib/firebase_options_dev.dart lib/firebase_options_prod.dart; then
  echo "x Placeholder values are still in lib/firebase_options_*.dart - check the output above." >&2
  exit 1
fi

deploy_rules "${DEV_PROJECT}"
deploy_rules "${PROD_PROJECT}"

if [[ -n "${SEED}" ]]; then
  mock_flag=""
  label="sample content"
  if [[ "${SEED}" == "mock" ]]; then
    mock_flag="--with-mock"
    label="sample content and mock data"
  fi
  echo "==> Seeding ${label} into ${DEV_PROJECT}..."
  echo "    (uses Application Default Credentials: run 'gcloud auth application-default login' first)"
  (cd tool/seed && npm install --no-audit --no-fund && node seed.mjs --project "${DEV_PROJECT}" ${mock_flag})
fi

cat <<EOF

OK  Firebase is set up for both flavors.
    Try it:                     fvm flutter run --flavor dev
    Sample content (dev only):  ./tool/firebase_setup.sh --seed-dev
    + mock data (dev only):     ./tool/firebase_setup.sh --seed-dev-mock
EOF
