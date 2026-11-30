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
import json
import re

BASE = "https://kaamki.pages.dev"
PAGES = {
    "": {
        "title": "KaamKi – Free Online Tools for Everyday Tasks",
        "description": "Use free online tools for image to PDF, image compression, QR codes, photo resizing, calculators and more. Fast, simple and mobile-friendly.",
    },
    "age-calculator": {
        "title": "Age Calculator – Calculate Your Exact Age | KaamKi",
        "description": "Calculate your exact age in years, months and days with KaamKi's free online age calculator. Simple, fast and mobile-friendly.",
    },
    "image-to-pdf": {
        "title": "Image to PDF Converter – JPG & PNG to PDF | KaamKi",
        "description": "Convert JPG and PNG images into a PDF online with KaamKi. Create a PDF from your images quickly with a simple, mobile-friendly tool.",
    },
    "image-compressor": {
        "title": "Image Compressor – Reduce Photo File Size | KaamKi",
        "description": "Compress images online to reduce file size while keeping useful image quality. A simple, free image compressor from KaamKi.",
    },
    "percentage-calculator": {
        "title": "Percentage Calculator – Calculate Percentages | KaamKi",
        "description": "Calculate percentages, percentage increase and decrease, and everyday percentage values with KaamKi's free online calculator.",
    },
    "word-counter": {
        "title": "Word Counter – Count Words & Characters | KaamKi",
        "description": "Count words and characters in your text instantly with KaamKi's free online word counter. Useful for writing, study and everyday tasks.",
    },
    "qr-code-generator": {
        "title": "QR Code Generator – Create QR Codes Online | KaamKi",
        "description": "Create and download QR codes online with KaamKi. Generate clear QR codes for links and supported text with a simple free tool.",
    },
    "photo-size-reducer": {
        "title": "Photo Size Reducer – Resize Image to Target KB | KaamKi",
        "description": "Reduce a photo's file size to a target KB value with KaamKi's free online photo size reducer. Convenient on mobile and desktop.",
    },
    "signature-resizer": {
        "title": "Signature Resizer – Resize Signature Images | KaamKi",
        "description": "Resize signature images to custom dimensions with KaamKi's free online signature resizer. Prepare image dimensions quickly and easily.",
    },
    "passport-photo-crop": {
        "title": "Passport Photo Crop – 35×45 mm Photo Tool | KaamKi",
        "description": "Crop and prepare a passport-size photo in the 35×45 mm format with KaamKi's free online photo tool. Easy to use on mobile.",
    },
    "jpg-png-converter": {
        "title": "JPG to PNG & PNG to JPG Converter | KaamKi",
        "description": "Convert images between JPG and PNG formats online with KaamKi's free image converter. Simple, quick and mobile-friendly.",
    },
}

def set_meta(html, title, description, url, is_home=False):
    html = re.sub(r"<title>.*?</title>", "<title>" + title + "</title>", html, count=1, flags=re.I | re.S)
    desc_tag = '<meta name="description" content="' + description.replace("&", "&amp;").replace('"', "&quot;") + '">'
    if re.search(r'<meta\s+name=["\']description["\']', html, flags=re.I):
        html = re.sub(r'<meta\s+name=["\']description["\'][^>]*>', lambda _: desc_tag, html, count=1, flags=re.I)
    else:
        html = re.sub(r"</head>", desc_tag + "\n</head>", html, count=1, flags=re.I)
    # Remove previously generated tags so builds remain idempotent.
    for pattern in [
        r'<link\s+rel=["\']canonical["\'][^>]*>',
        r'<meta\s+property=["\']og:title["\'][^>]*>',
        r'<meta\s+property=["\']og:description["\'][^>]*>',
        r'<meta\s+property=["\']og:url["\'][^>]*>',
        r'<meta\s+property=["\']og:type["\'][^>]*>',
        r'<meta\s+name=["\']twitter:card["\'][^>]*>',
        r'<meta\s+name=["\']twitter:title["\'][^>]*>',
        r'<meta\s+name=["\']twitter:description["\'][^>]*>',
    ]:
        html = re.sub(pattern, "", html, flags=re.I)
    extra = (
        '<link rel="canonical" href="' + url + '">\n'
        '<meta property="og:type" content="website">\n'
        '<meta property="og:title" content="' + title.replace('"', "&quot;") + '">\n'
        '<meta property="og:description" content="' + description.replace("&", "&amp;").replace('"', "&quot;") + '">\n'
        '<meta property="og:url" content="' + url + '">\n'
        '<meta name="twitter:card" content="summary">\n'
        '<meta name="twitter:title" content="' + title.replace('"', "&quot;") + '">\n'
        '<meta name="twitter:description" content="' + description.replace("&", "&amp;").replace('"', "&quot;") + '">\n'
        '<meta name="robots" content="index,follow,max-image-preview:large">'
    )
    html = re.sub(r"</head>", extra + "\n</head>", html, count=1, flags=re.I)
    if is_home:
        html = html.replace("</head>", '<meta name="google-site-verification" content="tLpcd2wXC4hb8-PJw13jJc75lIA3mnq_8xGRHKPcE8U" />\n</head>', 1)
        html = html.replace('<footer>KaamKi © Everyday utility tools · Simple, helpful and free. Where supported, files are processed right in your browser.</footer>', '<footer><strong>KaamKi</strong> · Free everyday online tools<br>Simple, helpful and made for everyday tasks. Where supported, files are processed right in your browser.<br><nav aria-label="Legal"><a href="/privacy-policy/">Privacy Policy</a> · <a href="/terms/">Terms of Use</a></nav><span>© 2026 KaamKi. All rights reserved.</span></footer>')
    return html

for slug, meta in PAGES.items():
    page = Path("dist") / slug / "index.html" if slug else Path("dist/index.html")
    if not page.is_file():
        raise SystemExit(f"SEO build failed: missing {page}")
    url = BASE + (f"/{slug}/" if slug else "/")
    html = page.read_text(encoding="utf-8")
    if not re.search(r"<title>.*?</title>", html, flags=re.I | re.S):
        raise SystemExit(f"SEO build failed: missing title element in {page}")
    html = set_meta(html, meta["title"], meta["description"], url, is_home=(slug == ""))
    page.write_text(html, encoding="utf-8")

# Add accurate WebApplication structured data for each actual tool page.
for slug, meta in PAGES.items():
    if not slug:
        continue
    page = Path("dist") / slug / "index.html"
    html = page.read_text(encoding="utf-8")
    schema = {
        "@context": "https://schema.org",
        "@type": "WebApplication",
        "name": meta["title"].split(" – ")[0].split(" | ")[0],
        "url": BASE + f"/{slug}/",
        "description": meta["description"],
        "applicationCategory": "UtilitiesApplication",
        "operatingSystem": "Any",
        "offers": {"@type": "Offer", "price": "0", "priceCurrency": "INR"},
    }
    script = '<script type="application/ld+json">' + json.dumps(schema, ensure_ascii=False) + '</script>'
    html = re.sub(r"</head>", script + "\n</head>", html, count=1, flags=re.I)
    page.write_text(html, encoding="utf-8")

print("SEO metadata generated for homepage and all 10 tools.")
PY
mkdir -p dist/privacy-policy dist/terms
cp privacy-policy/index.html dist/privacy-policy/index.html
cp terms/index.html dist/terms/index.html
cp favicon.svg dist/favicon.svg
for file in robots.txt sitemap.xml; do if [[ -f "$file" ]]; then cp "$file" "dist/$file"; fi; done
echo "KaamKi V10 verified: homepage, all 10 tool pages, branding, favicon and policy pages are ready in dist."
