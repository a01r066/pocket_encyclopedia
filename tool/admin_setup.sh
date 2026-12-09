#!/usr/bin/env bash
# Admin portal (admin/) setup and deploys. Run from anywhere on your Mac:
#
#   ./tool/admin_setup.sh                          # set up both projects
#   ./tool/admin_setup.sh --only dev               # just one (dev or prod)
#   ./tool/admin_setup.sh --deploy                 # ...and build + deploy the portal
#   ./tool/admin_setup.sh --only dev --grant-admin you@example.com
#   ./tool/admin_setup.sh --reconfigure            # re-run flutterfire for the web apps
#
# Setting up a project means: register the portal's web app and write its
# config, create the Hosting site <project>-admin, install and deploy the
# Cloud Functions, deploy Firestore + Storage rules and indexes, and allow
# the portal to show Storage pictures (CORS).
#
# Needs: Firebase CLI, FlutterFire CLI, Node 22, Flutter (fvm is used if
# present). --grant-admin and CORS also need the Google Cloud CLI and
# `gcloud auth application-default login`.
#
# Keep this file plain ASCII and write variables as ${name}: macOS's bash 3.2
# can read a non-ASCII character right after $name as part of the name.
set -euo pipefail
cd "$(dirname "$0")/.."

ONLY=""
DEPLOY=0
RECONFIGURE=0
GRANT_ADMIN=""
while [ $# -gt 0 ]; do
  case "$1" in
    --only) ONLY="${2:-}"; shift ;;
    --deploy) DEPLOY=1 ;;
    --reconfigure) RECONFIGURE=1 ;;
    --grant-admin) GRANT_ADMIN="${2:-}"; shift ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done
case "${ONLY}" in
  "") FLAVORS="dev prod" ;;
  dev|prod) FLAVORS="${ONLY}" ;;
  *) echo "--only takes dev or prod" >&2; exit 2 ;;
esac

need() {
  command -v "$1" >/dev/null 2>&1 || { echo "x '$1' not found. $2" >&2; exit 1; }
}
need firebase "Install with: npm install -g firebase-tools"
need flutterfire "Install with: dart pub global activate flutterfire_cli"
need node "Install Node 22 (the Cloud Functions runtime)."
if command -v fvm >/dev/null 2>&1; then FLUTTER="fvm flutter"; else need flutter "Install Flutter or fvm."; FLUTTER="flutter"; fi

project_for() {
  if [ "$1" = "prod" ]; then echo "pocketencyclopedia-b7757"; else echo "pocketencyclopedia-dev"; fi
}

echo "==> Checking Firebase login..."
firebase login:list 2>/dev/null | grep -q '@' || firebase login

echo "==> Installing Cloud Functions dependencies..."
(cd functions && npm install --no-audit --no-fund)

for flavor in ${FLAVORS}; do
  project="$(project_for "${flavor}")"
  site="${project}-admin"
  options="admin/lib/core/firebase/firebase_options_${flavor}.dart"
  echo
  echo "======== ${flavor}: ${project} ========"

  if [ "${RECONFIGURE}" = "1" ] || grep -q "No Firebase web config" "${options}"; then
    echo "==> Registering the portal's web app and writing ${options}..."
    (cd admin && flutterfire configure --project="${project}" --platforms=web \
      --out="lib/core/firebase/firebase_options_${flavor}.dart" --yes)
  else
    echo "==> Web config already in ${options} (use --reconfigure to redo)."
  fi

  echo "==> Hosting site ${site}..."
  if firebase hosting:sites:list --project "${project}" 2>/dev/null | grep -q "${site}"; then
    echo "    exists."
  else
    firebase hosting:sites:create "${site}" --project "${project}" --non-interactive
  fi

  echo "==> Deploying rules, indexes and Cloud Functions to ${project}..."
  firebase deploy --only firestore,functions --project "${project}" --non-interactive
  if ! firebase deploy --only storage --project "${project}" --non-interactive; then
    echo "! Storage rules not deployed: turn on Storage in the console (Build > Storage), then run again." >&2
  fi

  echo "==> Letting the portal show Storage pictures (CORS)..."
  if command -v gcloud >/dev/null 2>&1; then
    gcloud storage buckets update "gs://${project}.firebasestorage.app" \
      --cors-file=firebase/storage.cors.json --project "${project}" \
      || echo "! CORS not set (is Storage on?). Pictures may not show in the portal editor." >&2
  else
    echo "! gcloud not found: run this once Storage is on:" >&2
    echo "  gcloud storage buckets update gs://${project}.firebasestorage.app --cors-file=firebase/storage.cors.json" >&2
  fi

  if [ -n "${GRANT_ADMIN}" ]; then
    echo "==> Making ${GRANT_ADMIN} an admin of ${project}..."
    (cd functions && npm run --silent grant-role -- --project "${project}" --email "${GRANT_ADMIN}" --role admin)
  fi

  if [ "${DEPLOY}" = "1" ]; then
    echo "==> Building the portal for ${flavor}..."
    (cd admin && ${FLUTTER} pub get && ${FLUTTER} build web --release --no-web-resources-cdn --dart-define="FLAVOR=${flavor}")
    echo "==> Deploying to https://${site}.web.app ..."
    firebase deploy --only hosting:admin --project "${project}" --non-interactive
  fi
done

echo
echo "Done. Next steps:"
echo "  - First admin: sign up in the app (or with Google on the portal), then"
echo "      ./tool/admin_setup.sh --only dev --grant-admin you@example.com"
echo "  - Google sign-in on the portal: add <project>-admin.web.app under"
echo "      Firebase console > Authentication > Settings > Authorized domains."
echo "  - Deploy the portal: ./tool/admin_setup.sh --only dev --deploy"
