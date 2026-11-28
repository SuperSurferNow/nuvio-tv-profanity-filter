#!/usr/bin/env bash
# Builds Nuvio TV with the profanity filter patch applied, for Samsung Tizen
# (.wgt), LG webOS (.ipk) or both.
#
#  1. Checks out the official Nuvio TV source at the tag in UPSTREAM_TAG.
#  2. Applies every patch in patches/.
#  3. Reuses the runtime settings (nuvio.env.js) from the official release of
#     the same version, so sign-in, sync and TMDB keep working.
#  4. Runs the filter's unit tests and packages each platform. Packages are
#     unsigned; the Nuvio TV Installer signs them when you install.
#
# Usage: tv-app/build.sh [tizen|webos|all] [output-dir]
#        (needs git, node 20+, npm, curl, unzip, ar, tar)
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLATFORM="${1:-all}"
case "$PLATFORM" in
  tizen | webos | all) ;;
  *)
    echo "Usage: $0 [tizen|webos|all] [output-dir]" >&2
    exit 2
    ;;
esac
TAG="$(tr -d '[:space:]' < "$HERE/UPSTREAM_TAG")"
OUT="$(mkdir -p "${2:-$HERE/out}" && cd "${2:-$HERE/out}" && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

UPSTREAM_REPO="https://github.com/NuvioMedia/NuvioTVSmart"
RELEASE_URL="$UPSTREAM_REPO/releases/download/$TAG"

echo "==> Fetching Nuvio TV $TAG source"
git clone --quiet --depth 1 --branch "$TAG" "$UPSTREAM_REPO.git" "$WORK/src"

echo "==> Applying patches"
for patch in "$HERE"/patches/*.patch; do
  echo "    $(basename "$patch")"
  git -C "$WORK/src" apply --whitespace=nowarn "$patch"
done

# Both official packages carry the same nuvio.env.js; take it from whichever
# one downloads.
official_env() {
  mkdir -p "$WORK/official"
  if curl -fsSL -o "$WORK/official/app.wgt" "$RELEASE_URL/NuvioTV-Tizen-$TAG.wgt" &&
    unzip -o -q "$WORK/official/app.wgt" nuvio.env.js -d "$WORK/official"; then
    return 0
  fi
  if curl -fsSL -o "$WORK/official/app.ipk" "$RELEASE_URL/NuvioTV-webOS-$TAG.ipk"; then
    (cd "$WORK/official" && ar x app.ipk data.tar.gz &&
      tar -xzf data.tar.gz --wildcards --strip-components=4 '*/nuvio.env.js') && return 0
  fi
  return 1
}

echo "==> Reusing runtime settings from the official $TAG release"
if official_env && [ -s "$WORK/official/nuvio.env.js" ]; then
  node "$HERE/scripts/env-from-official-wgt.mjs" "$WORK/official/nuvio.env.js" "$WORK/src/local.properties"
else
  echo "WARNING: could not read the official $TAG packages from $RELEASE_URL" >&2
  echo "WARNING: building without them: sign-in, sync and TMDB metadata will not work." >&2
  cp "$WORK/src/local.example.properties" "$WORK/src/local.properties"
fi

echo "==> Installing dependencies"
(cd "$WORK/src" && npm ci --no-audit --no-fund)

echo "==> Testing the profanity filter"
(cd "$WORK/src" && node --test js/core/player/profanityFilter.test.mjs js/core/player/profanityMuteController.test.mjs js/data/local/profanityFilterStore.test.mjs)

if [ "$PLATFORM" = tizen ] || [ "$PLATFORM" = all ]; then
  echo "==> Packaging Samsung Tizen (.wgt)"
  (cd "$WORK/src" && npm run package:tizen)
  WGT="$(ls "$WORK"/src/NuvioTV001_*.wgt 2>/dev/null | head -n 1 || true)"
  [ -n "$WGT" ] || { echo "ERROR: no .wgt was produced" >&2; exit 1; }
  cp "$WGT" "$OUT/NuvioTV-Tizen-$TAG-profanity-filter.wgt"
  echo "    $OUT/NuvioTV-Tizen-$TAG-profanity-filter.wgt"
fi

if [ "$PLATFORM" = webos ] || [ "$PLATFORM" = all ]; then
  echo "==> Packaging LG webOS (.ipk)"
  (cd "$WORK/src" && NUVIO_REQUIRE_LOCAL_PROPERTIES=1 npm run package:webos)
  IPK="$(ls "$WORK"/src/space.nuvio.webos_*_all.ipk 2>/dev/null | head -n 1 || true)"
  [ -n "$IPK" ] || { echo "ERROR: no .ipk was produced" >&2; exit 1; }
  cp "$IPK" "$OUT/NuvioTV-webOS-$TAG-profanity-filter.ipk"
  echo "    $OUT/NuvioTV-webOS-$TAG-profanity-filter.ipk"
fi

echo
echo "Done. Install with the Nuvio TV Installer: Custom Installation > Samsung or LG > Browse > the package."
