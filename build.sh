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

def defer_noncritical_vendor_scripts(html):
    # Keep jsPDF and QRCode out of the parser-blocking path.
    # defer preserves execution order and runs before DOMContentLoaded.
    targets = ("jspdf.umd.min.js", "qrcode.min.js")

    def update_tag(match):
        tag = match.group(0)
        if not any(name in tag.lower() for name in targets):
            return tag
        if re.search(r"\b(?:async|defer)\b", tag, flags=re.I):
            return tag
        return re.sub(r"<script\b", "<script defer", tag, count=1, flags=re.I)

    return re.sub(
        r"<script\b[^>]*\bsrc\s*=\s*(['\"])[^'\"]*(?:jspdf\.umd\.min\.js|qrcode\.min\.js)[^'\"]*\1[^>]*>\s*</script\s*>",
        update_tag,
        html,
        flags=re.I | re.S,
    )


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


# Helpful, page-specific guides for the three strongest India-focused use cases.
# Keep this content visible, useful and distinct from the tool controls.
GUIDES = {
    "photo-size-reducer": """
<section id="kaamki-helpful-guide" class="kaamki-guide" aria-labelledby="kaamki-guide-title">
  <h2 id="kaamki-guide-title">How to reduce a photo to a target KB size</h2>
  <p>When an online form sets a file-size limit, a photo may need to be smaller before it can be uploaded. KaamKi's Photo Size Reducer helps you work towards a target file size while keeping the image usable.</p>
  <h3>How to use the photo size reducer</h3>
  <ol>
    <li>Choose the photo you want to prepare from your device.</li>
    <li>Enter the maximum file size requested by the form, in KB.</li>
    <li>Use the available controls to reduce the file size and review the result.</li>
    <li>Download the result and check its file size and appearance before uploading.</li>
  </ol>
  <h3>Tips for getting a usable result</h3>
  <ul>
    <li>Start with a clear, well-lit original image; avoid repeatedly compressing the same file.</li>
    <li>If the image becomes difficult to read, try a slightly larger target if the form permits it.</li>
    <li>Check whether the application asks for JPG, PNG or another format as well as a KB limit.</li>
    <li>Do not assume a target size is accepted by every portal. Follow the exact instructions shown on the application website.</li>
  </ul>
  <h3>Frequently asked questions</h3>
  <details><summary>Will the photo always reach the exact KB value?</summary><p>Not necessarily. The final size depends on image dimensions, format and image content. Treat the target as a size goal, then check the downloaded file.</p></details>
  <details><summary>Does a smaller file always mean a better upload?</summary><p>No. A very small file can lose useful detail. Stay within the portal's limit while keeping text, faces and important details clear.</p></details>
  <details><summary>What size should I choose for an application?</summary><p>Use the file-size and format requirements published by that specific application or authority. Requirements can differ between forms.</p></details>
  <p><strong>Related KaamKi tools:</strong> <a href="/passport-photo-crop/">Passport Photo Crop</a> · <a href="/signature-resizer/">Signature Resizer</a> · <a href="/image-compressor/">Image Compressor</a></p>
</section>
""",
    "passport-photo-crop": """
<section id="kaamki-helpful-guide" class="kaamki-guide" aria-labelledby="kaamki-guide-title">
  <h2 id="kaamki-guide-title">Prepare a 35×45 mm passport-size photo online</h2>
  <p>Some forms request a portrait photo in a specific size. This KaamKi tool helps crop an image to a 35×45 mm layout. That dimension is common in some applications, but it is not a universal passport-photo rule.</p>
  <h3>How to crop your photo</h3>
  <ol>
    <li>Select a clear portrait photo from your device.</li>
    <li>Position the crop so your face is comfortably inside the frame and not cut off.</li>
    <li>Review the preview carefully, including the top of the head and shoulders.</li>
    <li>Download the cropped image and confirm the file format and dimensions required by your application.</li>
  </ol>
  <h3>Before you upload</h3>
  <ul>
    <li>Use even lighting and a sharp, unfiltered photo.</li>
    <li>Keep the face unobstructed and follow the background and expression rules stated by the receiving authority.</li>
    <li>Check whether the portal specifies pixels, millimetres, file type, file size or a recent-photo rule.</li>
    <li>Do not rely on 35×45 mm alone: some authorities and online forms use different dimensions and photo standards.</li>
  </ul>
  <h3>Frequently asked questions</h3>
  <details><summary>Is 35×45 mm accepted everywhere?</summary><p>No. Photo requirements vary by country, authority and application. Always check the official instructions for the form you are submitting.</p></details>
  <details><summary>Does cropping guarantee that my photo meets official rules?</summary><p>No. Cropping sets the frame, but it cannot verify every rule about background, lighting, image age, face position or identity-document standards.</p></details>
  <details><summary>Should I check the downloaded image?</summary><p>Yes. Open the saved file and confirm that it looks clear and matches the dimensions, format and file-size limits requested by the portal.</p></details>
  <p><strong>Related KaamKi tools:</strong> <a href="/photo-size-reducer/">Photo Size Reducer</a> · <a href="/signature-resizer/">Signature Resizer</a> · <a href="/image-to-pdf/">Image to PDF</a></p>
</section>
""",
    "signature-resizer": """
<section id="kaamki-helpful-guide" class="kaamki-guide" aria-labelledby="kaamki-guide-title">
  <h2 id="kaamki-guide-title">How to resize a signature image to custom dimensions</h2>
  <p>Online applications sometimes ask for a scanned signature with specific width and height limits. KaamKi's Signature Resizer helps prepare an image at custom dimensions so you can check it against those instructions.</p>
  <h3>How to resize your signature</h3>
  <ol>
    <li>Prepare a clear image of your signature on a plain, uncluttered background.</li>
    <li>Select the image in the Signature Resizer.</li>
    <li>Enter the width and height requested by the application.</li>
    <li>Review the preview, download the result and check its saved dimensions.</li>
  </ol>
  <h3>Important checks before submitting</h3>
  <ul>
    <li>Use your own signature and make sure it is legible at the final size.</li>
    <li>Check whether the portal specifies pixels, centimetres, file format, file size or background colour.</li>
    <li>Resizing changes image dimensions; it does not automatically satisfy every portal's file-size or signature rules.</li>
    <li>Never upload a signature to a website unless you trust the service and understand how the file is handled.</li>
  </ul>
  <h3>Frequently asked questions</h3>
  <details><summary>What dimensions should I enter?</summary><p>Use the exact width and height stated in the official application instructions. There is no single standard for every form.</p></details>
  <details><summary>Will resizing change the signature itself?</summary><p>Resizing changes the image's displayed pixel dimensions. If the source is small or blurry, enlarging it cannot restore detail that was not present in the original.</p></details>
  <details><summary>Why should I check the downloaded file?</summary><p>Some portals enforce both dimensions and file-size limits. Check the saved image properties and preview it before submitting.</p></details>
  <p><strong>Related KaamKi tools:</strong> <a href="/photo-size-reducer/">Photo Size Reducer</a> · <a href="/passport-photo-crop/">Passport Photo Crop</a> · <a href="/jpg-png-converter/">JPG/PNG Converter</a></p>
</section>
""",
}

def inject_guide(html, slug):
    # Remove a prior generated guide so the build stays repeatable.
    html = re.sub(r'<!-- KAAMKI-GUIDE-START -->.*?<!-- KAAMKI-GUIDE-END -->\s*', '', html, flags=re.I | re.S)
    guide = GUIDES.get(slug)
    if not guide:
        return html
    block = '<!-- KAAMKI-GUIDE-START -->\n' + guide.strip() + '\n<!-- KAAMKI-GUIDE-END -->\n'
    if not re.search(r'</body\s*>', html, flags=re.I):
        raise SystemExit(f"SEO build failed: missing body closing tag for {slug}")
    return re.sub(r'</body\s*>', lambda _: block + '</body>', html, count=1, flags=re.I)

def inject_privacy_reminder(html, slug):
    # Add a privacy reminder to tools that accept files or user-entered content.
    html = re.sub(r'<!-- KAAMKI-PRIVACY-REMINDER-START -->.*?<!-- KAAMKI-PRIVACY-REMINDER-END -->\s*', '', html, flags=re.I | re.S)
    file_tools = {"image-to-pdf", "image-compressor", "qr-code-generator", "photo-size-reducer", "signature-resizer", "passport-photo-crop", "jpg-png-converter", "word-counter"}
    if slug not in file_tools:
        return html
    notice = (
        '<aside class="kaamki-privacy-reminder" role="note" '
        'style="margin:16px auto;padding:12px 14px;border:1px solid #dbe3ef;border-radius:12px;background:#f7faff;color:#334155;font:14px/1.5 system-ui;max-width:960px">'
        '<strong>Privacy reminder:</strong> Avoid using this tool with confidential files or sensitive information. '
        'Review the result before sharing or uploading it elsewhere.</aside>'
    )
    block = '<!-- KAAMKI-PRIVACY-REMINDER-START -->\n' + notice + '\n<!-- KAAMKI-PRIVACY-REMINDER-END -->\n'
    if not re.search(r'</body\s*>', html, flags=re.I):
        raise SystemExit(f"Privacy build failed: missing body closing tag for {slug}")
    return re.sub(r'</body\s*>', lambda _: block + '</body>', html, count=1, flags=re.I)

for slug, meta in PAGES.items():
    page = Path("dist") / slug / "index.html" if slug else Path("dist/index.html")
    if not page.is_file():
        raise SystemExit(f"SEO build failed: missing {page}")
    url = BASE + (f"/{slug}/" if slug else "/")
    html = page.read_text(encoding="utf-8")
    html = defer_noncritical_vendor_scripts(html)
    if not re.search(r"<title>.*?</title>", html, flags=re.I | re.S):
        raise SystemExit(f"SEO build failed: missing title element in {page}")
    html = set_meta(html, meta["title"], meta["description"], url, is_home=(slug == ""))
    html = inject_guide(html, slug)
    html = inject_privacy_reminder(html, slug)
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
if [[ -f "_headers" ]]; then cp "_headers" "dist/_headers"; fi
echo "KaamKi V10 verified: homepage, all 10 tool pages, branding, favicon and policy pages are ready in dist."

# Cloudflare Web Analytics: trigger a fresh Pages deployment after enabling project analytics.
