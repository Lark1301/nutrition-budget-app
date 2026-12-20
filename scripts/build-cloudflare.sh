#!/usr/bin/env bash
# Cloudflare Workers Builds entry point.
# Dashboard settings:
#   Build command:  bash scripts/build-cloudflare.sh
#   Deploy command: npx wrangler deploy   (default, unchanged)
# Mirrors .github/workflows/pages.yml, except base-href is "/" because
# Workers serves at the domain root (workers.dev / custom domain),
# not under the /nutrition-budget-app/ subpath used by GitHub Pages.
set -euo pipefail

UPSTREAM_REPO="https://github.com/simonoppowa/OpenNutriTracker.git"
UPSTREAM_COMMIT="5048a9b57f4ab08b17699af556c280f7f058e07c"
FLUTTER_VERSION="3.44.6"

# 1. Upstream app at the pinned commit + this repo's overlay.
rm -rf app
git clone "$UPSTREAM_REPO" app
git -C app checkout "$UPSTREAM_COMMIT"
cp -r overlay/. app/

# 2. Flutter SDK (Cloudflare build image does not preinstall it).
if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -x "$HOME/flutter/bin/flutter" ]; then
    git clone --depth 1 --branch "$FLUTTER_VERSION" \
      https://github.com/flutter/flutter.git "$HOME/flutter"
  fi
  export PATH="$HOME/flutter/bin:$PATH"
fi
flutter --version

# 3. Same preparation as the GitHub Pages workflow.
cd app
cp .env.example .env
mkdir -p web/icons
for f in web/favicon.png web/icons/Icon-192.png web/icons/Icon-512.png \
         web/icons/Icon-maskable-192.png web/icons/Icon-maskable-512.png; do
  cp assets/icon/ont_launcher_ios_color_back_1024x1024.png "$f"
done

flutter pub get
flutter build web --release --base-href /

# wrangler.jsonc serves ./app/build/web as static assets.
test -f build/web/index.html
echo "Cloudflare build OK: app/build/web ready"
