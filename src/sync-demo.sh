#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
site=${1:-../StevenBlock-Website}
[ -f "$site/demo/engine.js" ] || { echo "No StevenBlock website found in $site"; echo "Usage: sh src/sync-demo.sh <website-folder>"; exit 1; }
for dir in css js fonts; do
  rm -rf "${site:?}/demo/$dir"
  mkdir "$site/demo/$dir"
done
cp webroot/css/*.css "$site/demo/css/"
cp webroot/fonts/* "$site/demo/fonts/"
cp webroot/js/early.js "$site/demo/js/early.js"
{
  printf "(() => {\n'use strict';\n"
  for part in lib/format lib/bridge lib/dom lib/state lib/ui lib/jobs lib/actions views/home views/lists views/rules views/tools views/settings app; do
    sed -e '/^import /d' -e 's/^export //' "webroot/js/$part.js"
  done
  printf '})();\n'
} > "$site/demo/js/app.js"
sed -e 's|<title>StevenBlock</title>|<title>StevenBlock demo</title>|' \
  -e 's|^<script src="js/early.js|<link rel="stylesheet" href="demo.css">\n<script src="engine.js"></script>\n<script src="stage.js"></script>\n&|' \
  -e 's|<script type="module" src="js/app.js|<script defer src="js/app.js|' \
  webroot/index.html > "$site/demo/index.html"
echo "The website demo matches the WebUI."
