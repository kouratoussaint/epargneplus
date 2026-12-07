#!/usr/bin/env bash
# Publie la version de pubspec.yaml sur GitHub Releases (variante github) :
#   4 APK signés avec la clé de publication (arm64-v8a, armeabi-v7a, x86_64, universel),
#   update.json pour la mise à jour intégrée, notes release-notes/<version>.md.
# Chaque ABI est compilée séparément : le versionCode reste celui de pubspec (--split-per-abi le modifierait).
# La Release est créée en brouillon, complétée, puis publiée : l'application ne voit jamais une version incomplète.
#
# Variables requises : EPARGNE_KEYSTORE_PATH, EPARGNE_KEYSTORE_PASSWORD, EPARGNE_KEY_ALIAS, TARGET_COMMIT
# Facultatives : REPO (défaut kouratoussaint/epargneplus), GH_TOKEN (CI).
# Options : --dry-run (construit et vérifie, sans publier) ; --verify-only (revérifie les APK déjà construits
# dans build/release-dist) ; --publish-only (revérifie les APK déjà construits puis publie).
set -euo pipefail
cd "$(dirname "$0")/.."

REPO="${REPO:-kouratoussaint/epargneplus}"
: "${EPARGNE_KEYSTORE_PATH:?clé de publication manquante}"
: "${EPARGNE_KEYSTORE_PASSWORD:?mot de passe manquant}"
: "${EPARGNE_KEY_ALIAS:?alias manquant}"
: "${TARGET_COMMIT:?commit cible manquant}"

VERSION=$(sed -n 's/^version: *//p' pubspec.yaml)
NAME=${VERSION%%+*}
CODE=${VERSION##*+}
TAG="v$NAME"
NOTES="release-notes/$NAME.md"
[ -f "$NOTES" ] || { echo "Notes absentes : $NOTES" >&2; exit 1; }
EXPECTED=$(tr -d ' \n:' < android/release-cert.sha256 | tr 'A-F' 'a-f')
# build-tools stables uniquement (pas de préversion), contenant apksigner et aapt.
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/opt/android-sdk}}"
BT=""
for d in $(ls -d "$SDK"/build-tools/* | grep -E '/[0-9]+\.[0-9]+\.[0-9]+$' | sort -V -r); do
  if [ -x "$d/apksigner" ] && [ -x "$d/aapt" ]; then BT="$d"; break; fi
done
[ -n "$BT" ] || { echo "build-tools Android introuvables dans $SDK" >&2; exit 1; }
echo "build-tools : $BT"

MODE="${1:-}"
DIST=build/release-dist
if [ "$MODE" != "--publish-only" ] && [ "$MODE" != "--verify-only" ]; then
rm -rf "$DIST" && mkdir -p "$DIST"

build() { # $1 = ABI publiée, $2 = plate-forme Flutter (vide = universel)
  if [ -n "$2" ]; then
    flutter build apk --release --flavor github --target-platform "$2"
  else
    flutter build apk --release --flavor github
  fi
  cp build/app/outputs/flutter-apk/app-github-release.apk "$DIST/EpargnePlus-$NAME-$1.apk"
}
build arm64-v8a android-arm64
build armeabi-v7a android-arm
build x86_64 android-x64
build universal ""
fi

# Chaque APK ne contient que les bibliothèques natives de son ABI (l'universel : les trois, moteur compris).
for abi in arm64-v8a armeabi-v7a x86_64 universal; do
  f="$DIST/EpargnePlus-$NAME-$abi.apk"
  listing=$(unzip -Z1 "$f")
  dirs=$(sed -n 's#^lib/\([^/]*\)/.*#\1#p' <<< "$listing" | sort -u | tr '\n' ' ')
  if [ "$abi" = universal ]; then want="arm64-v8a armeabi-v7a x86_64 "; else want="$abi "; fi
  [ "$dirs" = "$want" ] || { echo "ABI inattendues dans $f : $dirs" >&2; exit 1; }
  for d in $want; do
    grep -qx "lib/$d/libflutter.so" <<< "$listing" || { echo "Moteur Flutter absent ($d) dans $f" >&2; exit 1; }
  done
done

for f in "$DIST"/*.apk; do
  # Validité de la signature : code de retour d'apksigner ; signataire : lu dans le bloc de signature
  # (indépendant du format de sortie d'apksigner, qui varie selon les versions).
  if ! "$BT/apksigner" verify "$f" > /dev/null; then echo "Signature invalide : $f" >&2; exit 1; fi
  got=$(python3 tool/apk_cert_sha256.py "$f")
  if [ "$got" != "$EXPECTED" ]; then
    echo "Signataire inattendu pour $f : $got (attendu $EXPECTED)" >&2
    "$BT/apksigner" verify --print-certs "$f" >&2 || true
    exit 1
  fi
  vc=$("$BT/aapt" dump badging "$f" | sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p")
  [ "$vc" = "$CODE" ] || { echo "versionCode $vc au lieu de $CODE pour $f" >&2; exit 1; }
  perms=$("$BT/aapt" dump permissions "$f")
  if grep -q "REQUEST_INSTALL_PACKAGES" <<< "$perms"; then :; else
    echo "Permission d'installation absente de $f" >&2; exit 1
  fi
done

python3 tool/make_update_manifest.py --repo "$REPO" --tag "$TAG" --version-name "$NAME" \
  --version-code "$CODE" --notes "$NOTES" --out "$DIST/update.json" "$DIST"/*.apk > /dev/null
(cd "$DIST" && sha256sum ./*.apk update.json > SHA256SUMS.txt)
echo "Artefacts prêts dans $DIST"
if [ "$MODE" = "--dry-run" ] || [ "$MODE" = "--verify-only" ]; then exit 0; fi

BODY=$(python3 - "$NOTES" "$REPO" "$TAG" "$NAME" <<'PY'
import sys
notes, repo, tag, name = sys.argv[1:5]
base = f"https://github.com/{repo}/releases/download/{tag}"
print(open(notes, encoding="utf-8").read().strip())
print()
print("### Télécharger")
print(f"- Téléphones récents (64 bits, la plupart) : [EpargnePlus-{name}-arm64-v8a.apk]({base}/EpargnePlus-{name}-arm64-v8a.apk)")
print(f"- Anciens téléphones (32 bits) : [EpargnePlus-{name}-armeabi-v7a.apk]({base}/EpargnePlus-{name}-armeabi-v7a.apk)")
print(f"- Tous les téléphones (plus lourd) : [EpargnePlus-{name}-universal.apk]({base}/EpargnePlus-{name}-universal.apk)")
print()
print("Empreintes SHA-256 : SHA256SUMS.txt. Les APK sont signés avec la clé de publication d'Épargne+ ;")
print("l'application installée vérifie aussi la signature avant toute mise à jour.")
PY
)

# Release déjà créée (par exemple depuis le site GitHub) : on la complète ; sinon brouillon puis publication.
ID=$(gh api "repos/$REPO/releases/tags/$TAG" --jq .id 2>/dev/null) || ID=""
if [[ "$ID" =~ ^[0-9]+$ ]]; then
  CURRENT_BODY=$(gh api "repos/$REPO/releases/$ID" --jq '.body // ""')
  if [ -z "$CURRENT_BODY" ]; then
    gh api --method PATCH "repos/$REPO/releases/$ID" -f body="$BODY" --jq .id > /dev/null
  else
    gh api --method PATCH "repos/$REPO/releases/$ID" -f body="$CURRENT_BODY

$BODY" --jq .id > /dev/null
  fi
  # Fichiers homonymes d'une tentative précédente : remplacés.
  for f in "$DIST"/*.apk "$DIST/update.json" "$DIST/SHA256SUMS.txt"; do
    old=$(gh api "repos/$REPO/releases/$ID/assets" --jq ".[] | select(.name == \"$(basename "$f")\") | .id")
    [ -z "$old" ] || gh api --method DELETE "repos/$REPO/releases/assets/$old"
  done
else
  ID=$(gh api "repos/$REPO/releases" -f tag_name="$TAG" -f target_commitish="$TARGET_COMMIT" \
    -f name="Épargne+ $NAME" -f body="$BODY" -F draft=true -F prerelease=false --jq .id)
fi
for f in "$DIST"/*.apk "$DIST/update.json" "$DIST/SHA256SUMS.txt"; do
  case "$f" in
    *.apk) type=application/vnd.android.package-archive ;;
    *.json) type=application/json ;;
    *) type=text/plain ;;
  esac
  gh api --method POST -H "Content-Type: $type" \
    "https://uploads.github.com/repos/$REPO/releases/$ID/assets?name=$(basename "$f")" \
    --input "$f" --jq .name
done
gh api --method PATCH "repos/$REPO/releases/$ID" -F draft=false -f make_latest=true --jq .html_url
