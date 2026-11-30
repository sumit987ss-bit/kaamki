#!/usr/bin/env bash
set -euo pipefail

ZIP_FILE="$(find . -maxdepth 1 -type f -name 'KaamKi_V10_Individual_Tool_Pages_FINAL*.zip' -print -quit)"
if [[ -z "${ZIP_FILE}" ]]; then
  echo "KaamKi V10 ZIP archive not found in repository root."
  exit 1
fi

rm -rf dist
mkdir -p dist
unzip -q -o "${ZIP_FILE}" -d dist

if [[ ! -f dist/index.html ]]; then
  echo "Build failed: dist/index.html is missing. Check the ZIP's folder structure."
  exit 1
fi

for page in age-calculator image-to-pdf image-compressor percentage-calculator word-counter qr-code-generator photo-size-reducer signature-resizer passport-photo-crop jpg-png-converter; do
  if [[ ! -f "dist/${page}/index.html" ]]; then
    echo "Build failed: missing dist/${page}/index.html"
    exit 1
  fi
done

# Publish SEO files from the repository root into the Pages output folder.
# Copy standalone policy pages into the Pages output folder.
mkdir -p dist/privacy-policy dist/terms
cp privacy-policy/index.html dist/privacy-policy/index.html
cp terms/index.html dist/terms/index.html

for file in robots.txt sitemap.xml; do
  if [[ -f "$file" ]]; then
    cp "$file" "dist/$file"
  fi
done

echo "KaamKi V10 verified: homepage and all 10 tool pages are ready in dist/."
