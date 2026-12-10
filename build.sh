#!/usr/bin/env bash
# Rebuild the press kit page from "../Press Kit/": copies assets, zips them, writes index.html.
set -euo pipefail
cd "$(dirname "$0")"

SRC="../Press Kit"
ZIP="Eldwaters_PressKit.zip"

rm -rf PressKit "$ZIP"
cp -r "$SRC" PressKit
(cd PressKit && zip -qr "../$ZIP" . -x '.*')

{
cat <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>The Eldwaters – Press Kit</title>
<style>
  body { font-family: sans-serif; background: #ddd; margin: 0 auto; padding: 2em 1em; max-width: 1280px; text-align: center; }
  .download { display: block; padding: 1em; margin-bottom: 3em; background: #006680; color: #fff; font-size: 2em; font-weight: bold; text-decoration: none; }
  .download:hover { background: #009999; }
  figure { margin: 0 0 3em; }
  img { max-width: 100%; height: auto; }
  figcaption a { color: #333; }
  pre { text-align: left; white-space: pre-wrap; font-family: inherit; line-height: 1.5; background: #fff; padding: 1.5em; margin: 0 0 0.5em; }
</style>
</head>
<body>
EOF
echo "<a class=\"download\" href=\"$ZIP\" download>Download Press Kit (ZIP, $(du -h "$ZIP" | cut -f1))</a>"
# Text files: shown inline (HTML-escaped, URLs made clickable) with a download link.
find PressKit -type f -iname '*.txt' | sort | while read -r f; do
  echo "<figure><pre>"
  sed -e 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' -e 's#\(https\?://[^ ]*\)#<a href="\1">\1</a>#g' "$f"
  echo "</pre><figcaption><a href=\"$f\" download>$(basename "$f")</a></figcaption></figure>"
done
# Order: top-level files (logos, capsules, heroes), then screenshots, then the other subfolders.
{
  find PressKit -maxdepth 1 -type f | sort
  find PressKit -mindepth 2 -type f -path 'PressKit/Screenshots/*' | sort
  find PressKit -mindepth 2 -type f -not -path 'PressKit/Screenshots/*' | sort
} | grep -iE '\.(png|jpe?g|gif|webp)$' | while read -r f; do
  echo "<figure><a href=\"$f\"><img src=\"$f\" alt=\"$(basename "$f")\" loading=\"lazy\"></a><figcaption><a href=\"$f\" download>$(basename "$f")</a></figcaption></figure>"
done
cat <<'EOF'
</body>
</html>
EOF
} > index.html

echo "Built index.html and $ZIP"
