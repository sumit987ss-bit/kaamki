#!/usr/bin/env bash
set -euo pipefail
ZIP_FILE="$(find . -maxdepth 1 -type f -name 'KaamKi_V10_Individual_Tool_Pages_FINAL*.zip' -print -quit)"
if [[ -z "${ZIP_FILE}" ]]; then echo "KaamKi V10 ZIP archive not found in repository root."; exit 1; fi
rm -rf dist
mkdir -p dist
unzip -q -o "${ZIP_FILE}" -d dist
if [[ ! -f dist/index.html ]]; then echo "Build failed: dist/index.html is missing."; exit 1; fi
for page in age-calculator image-to-pdf image-compressor percentage-calculator word-counter qr-code-generator photo-size-reducer signature-resizer passport-photo-crop jpg-png-converter; do
  if [[ ! -f "dist/${page}/index.html" ]]; then echo "Build failed: missing dist/${page}/index.html"; exit 1; fi
done
python3 - <<'PY'
from pathlib import Path
p = Path("dist/index.html")
s = p.read_text(encoding="utf-8")
s = s.replace('<title>KaamKi — Everyday Tools, Made Simple</title>', '<link rel="icon" type="image/svg+xml" href="/favicon.svg">\n<title>KaamKi — Free Online Tools for Everyday Tasks</title>')
s = s.replace("</head>", '<meta name="google-site-verification" content="tLpcd2wXC4hb8-PJw13jJc75lIA3mnq_8xGRHKPcE8U" />\\n</head>', 1)
s = s.replace('KaamKi offers free, easy online tools including age and percentage calculators, image to PDF, image compression, QR code generation and India form photo utilities.', 'Use KaamKi free online tools for age and percentage calculations, image to PDF, image compression, QR codes, photo resizing and everyday tasks.')
s = s.replace('<footer>KaamKi © Everyday utility tools · Simple, helpful and free. Where supported, files are processed right in your browser.</footer>', '<footer><strong>KaamKi</strong> · Free everyday online tools<br>Simple, helpful and made for everyday tasks. Where supported, files are processed right in your browser.<br><nav aria-label="Legal"><a href="/privacy-policy/">Privacy Policy</a> · <a href="/terms/">Terms of Use</a></nav><span>© 2026 KaamKi. All rights reserved.</span></footer>')
p.write_text(s, encoding="utf-8")
PY
mkdir -p dist/privacy-policy dist/terms
cp privacy-policy/index.html dist/privacy-policy/index.html
cp terms/index.html dist/terms/index.html
cp favicon.svg dist/favicon.svg
for file in robots.txt sitemap.xml; do if [[ -f "$file" ]]; then cp "$file" "dist/$file"; fi; done
echo "KaamKi V10 verified: homepage, all 10 tool pages, branding, favicon and policy pages are ready in dist."
