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
        html = html.replace('<footer>KaamKi © Everyday utility tools · Simple, helpful and free. Where supported, files are processed right in your browser.</footer>', '<footer><strong>KaamKi</strong> · Free everyday online tools<br>Simple, helpful and made for everyday tasks. Where supported, files are processed right in your browser.<br><nav aria-label="Tool guides"><a href="/guides/">Browse all tool guides</a></nav><nav aria-label="Legal"><a href="/privacy-policy/">Privacy Policy</a> · <a href="/terms/">Terms of Use</a></nav><span>© 2026 KaamKi. All rights reserved.</span></footer>')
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

    "image-to-pdf": """
<section id="kaamki-helpful-guide" class="kaamki-guide" aria-labelledby="kaamki-guide-title">
  <h2 id="kaamki-guide-title">How to convert JPG and PNG images into one PDF</h2>
  <p>Converting photos or scanned pages into a PDF can make them easier to submit, share and keep together. Use this tool to prepare a PDF from supported image files.</p>
  <h3>Steps to create an image PDF</h3>
  <ol><li>Choose the JPG or PNG images you want to include.</li><li>Check that each image is clear and correctly oriented.</li><li>Arrange or review the selected images using the tool's available controls.</li><li>Create the PDF, open the downloaded file and check every page before sharing it.</li></ol>
  <h3>Helpful tips</h3>
  <ul><li>Use sharp, well-lit scans so text remains readable.</li><li>Crop unnecessary borders before converting if needed.</li><li>Check page order, orientation and file size before uploading to a form.</li><li>Keep an original copy of important documents.</li></ul>
  <h3>Frequently asked questions</h3>
  <details><summary>Can I combine several images into one PDF?</summary><p>Use the image selection and PDF creation controls provided by the tool, then verify the downloaded document contains the intended pages.</p></details>
  <details><summary>Why does my PDF look blurry?</summary><p>The PDF cannot restore detail missing from the original image. Start with a higher-quality photo or scan.</p></details>
  <details><summary>Will every application accept the same PDF?</summary><p>No. Check the receiving portal's rules for file size, page count, orientation and accepted formats.</p></details>
  <p><strong>Related tools:</strong> <a href="/image-compressor/">Image Compressor</a> · <a href="/jpg-png-converter/">JPG/PNG Converter</a> · <a href="/photo-size-reducer/">Photo Size Reducer</a></p>
</section>
""",
    "image-compressor": """
<section id="kaamki-helpful-guide" class="kaamki-guide" aria-labelledby="kaamki-guide-title">
  <h2 id="kaamki-guide-title">How to compress an image and reduce its file size</h2>
  <p>Large image files can take longer to upload or share. Image compression reduces file size; the best result balances a smaller file with enough visual detail for its intended use.</p>
  <h3>How to compress an image</h3>
  <ol><li>Select the image you want to compress.</li><li>Use the available quality or compression controls.</li><li>Preview the result and compare it with the original.</li><li>Download the compressed image and check its file size and clarity.</li></ol>
  <h3>Choose a sensible result</h3>
  <ul><li>Keep a copy of the original image.</li><li>For text, documents and diagrams, check small details after compression.</li><li>Avoid repeatedly compressing an already compressed image.</li><li>Follow the target format and file-size rules of the website where you plan to upload it.</li></ul>
  <h3>Frequently asked questions</h3>
  <details><summary>Does compression always reduce quality?</summary><p>It depends on the format and compression method. Some methods reduce image detail; inspect the result before using it.</p></details>
  <details><summary>What file size should I target?</summary><p>Use the limit stated by the destination website. There is no single ideal size for every image or application.</p></details>
  <details><summary>Is a compressed image suitable for printing?</summary><p>Not always. Keep the original high-resolution file for printing or other uses that need fine detail.</p></details>
  <p><strong>Related tools:</strong> <a href="/photo-size-reducer/">Photo Size Reducer</a> · <a href="/image-to-pdf/">Image to PDF</a> · <a href="/jpg-png-converter/">JPG/PNG Converter</a></p>
</section>
""",
    "age-calculator": """
<section id="kaamki-helpful-guide" class="kaamki-guide" aria-labelledby="kaamki-guide-title">
  <h2 id="kaamki-guide-title">How to calculate your exact age in years, months and days</h2>
  <p>An age calculator works out the time between a date of birth and a selected date. It is useful for checking an age in years, months and days without manually counting calendar days.</p>
  <h3>How to use an age calculator</h3>
  <ol><li>Enter the date of birth carefully.</li><li>Choose the date you want to calculate age on, if the tool provides that option.</li><li>Run the calculation and review the years, months and days shown.</li><li>Check the dates again if the result is being used for an official form.</li></ol>
  <h3>Important date checks</h3>
  <ul><li>Make sure the day, month and year are entered in the correct order.</li><li>Leap years and different month lengths affect calendar-age calculations.</li><li>Official eligibility rules may define age on a specific cut-off date.</li><li>Use the authority's instructions for admissions, exams, jobs or applications.</li></ul>
  <h3>Frequently asked questions</h3>
  <details><summary>Why can age in days differ between calculators?</summary><p>Some calculators count the starting day differently or calculate to a different end date. Compare the dates and counting convention.</p></details>
  <details><summary>Which date should I use for an application?</summary><p>Use the cut-off date specified in that application's official notice, not automatically today's date.</p></details>
  <details><summary>Does a leap year change the result?</summary><p>Yes. Leap years add a calendar day, which can affect a total number of days.</p></details>
  <p><strong>Related tool:</strong> <a href="/percentage-calculator/">Percentage Calculator</a></p>
</section>
""",
    "percentage-calculator": """
<section id="kaamki-helpful-guide" class="kaamki-guide" aria-labelledby="kaamki-guide-title">
  <h2 id="kaamki-guide-title">How to calculate percentages, increases and decreases</h2>
  <p>Percentages express a value as parts per hundred. A percentage calculator can help with marks, discounts, comparisons and everyday number calculations.</p>
  <h3>Common percentage calculations</h3>
  <ul><li><strong>Find X% of a number:</strong> multiply the number by X and divide by 100.</li><li><strong>Find what percent A is of B:</strong> divide A by B and multiply by 100, when B is not zero.</li><li><strong>Percentage increase:</strong> divide the increase by the original value and multiply by 100.</li><li><strong>Percentage decrease:</strong> divide the decrease by the original value and multiply by 100.</li></ul>
  <h3>How to avoid mistakes</h3>
  <ol><li>Identify the original value and the value being compared.</li><li>Check whether the question asks for a percentage, percentage change or final value.</li><li>Enter numbers without swapping the original and new values.</li><li>Round only at the end if an exact result is needed.</li></ol>
  <h3>Frequently asked questions</h3>
  <details><summary>How do I calculate a percentage of marks?</summary><p>Divide marks obtained by total marks and multiply by 100.</p></details>
  <details><summary>Is a 20% increase followed by a 20% decrease equal to the original?</summary><p>No. The second percentage is applied to the increased value, so the two changes do not cancel out.</p></details>
  <details><summary>Can the original value be zero?</summary><p>Percentage change from a zero starting value is undefined using the usual formula because it requires division by the original value.</p></details>
  <p><strong>Related tool:</strong> <a href="/age-calculator/">Age Calculator</a></p>
</section>
""",
    "word-counter": """
<section id="kaamki-helpful-guide" class="kaamki-guide" aria-labelledby="kaamki-guide-title">
  <h2 id="kaamki-guide-title">How to count words and characters in text</h2>
  <p>A word counter helps check text length for assignments, articles, forms, captions and other writing with a word or character limit.</p>
  <h3>How to check your text length</h3>
  <ol><li>Paste or type your text into the counter.</li><li>Review the displayed word and character totals.</li><li>Edit the text to meet the limit, then check the count again.</li><li>Copy the final text only after proofreading it.</li></ol>
  <h3>Word count versus character count</h3>
  <ul><li>Word count estimates how many separate words are in the text.</li><li>Character count measures letters, numbers, spaces and punctuation according to the counter's counting rules.</li><li>Some platforms count spaces; others specify characters without spaces.</li><li>Hyphenated words, emojis and special characters can be counted differently by different systems.</li></ul>
  <h3>Frequently asked questions</h3>
  <details><summary>Why does another website show a different count?</summary><p>Tools may use different rules for hyphens, symbols, line breaks and languages. Follow the counting method required by your destination.</p></details>
  <details><summary>Do spaces count as characters?</summary><p>It depends on whether the displayed metric includes spaces. Check the label and the destination platform's rules.</p></details>
  <details><summary>Can a word counter improve writing?</summary><p>It helps manage length, but clarity, accuracy and proofreading still matter.</p></details>
  <p><strong>Related tool:</strong> <a href="/percentage-calculator/">Percentage Calculator</a></p>
</section>
""",
    "qr-code-generator": """
<section id="kaamki-helpful-guide" class="kaamki-guide" aria-labelledby="kaamki-guide-title">
  <h2 id="kaamki-guide-title">How to create and test a QR code</h2>
  <p>A QR code stores information that a compatible camera or scanner can read. It can be used to share a website address or other supported text without typing it manually.</p>
  <h3>Steps to create a QR code</h3>
  <ol><li>Choose the information type supported by the generator.</li><li>Enter the web address or text carefully.</li><li>Generate the QR code and download the image.</li><li>Test the saved image with a second device or scanner before printing or sharing it.</li></ol>
  <h3>Make QR codes easier to scan</h3>
  <ul><li>Keep a clear margin around the code and avoid stretching it.</li><li>Use strong contrast between the code and its background.</li><li>Test the final downloaded image at the size where it will be displayed.</li><li>For payment QR codes, verify the recipient details in the payment app before approving any transaction.</li></ul>
  <h3>Frequently asked questions</h3>
  <details><summary>Why might a QR code fail to scan?</summary><p>It may be too small, blurry, low contrast, cropped or damaged. Test the original downloaded image and preserve its clear border.</p></details>
  <details><summary>Does a QR code guarantee a website or payment is safe?</summary><p>No. A QR code can point to an unsafe destination or an incorrect recipient. Check the destination and payment details before proceeding.</p></details>
  <details><summary>Should I test before printing?</summary><p>Yes. Scan a printed proof at the intended size and from a normal viewing distance.</p></details>
  <p><strong>Related tools:</strong> <a href="/jpg-png-converter/">JPG/PNG Converter</a> · <a href="/image-to-pdf/">Image to PDF</a></p>
</section>
""",
    "jpg-png-converter": """
<section id="kaamki-helpful-guide" class="kaamki-guide" aria-labelledby="kaamki-guide-title">
  <h2 id="kaamki-guide-title">JPG to PNG and PNG to JPG: when to use each format</h2>
  <p>JPG and PNG are common image formats, but they suit different tasks. Converting between them changes the file format; it does not automatically improve image quality.</p>
  <h3>Choosing a format</h3>
  <ul><li><strong>JPG:</strong> often useful for photographs where smaller file sizes matter.</li><li><strong>PNG:</strong> often useful for graphics, screenshots, sharp text and images that need transparency.</li><li>JPG does not support transparent backgrounds; transparent areas may be filled when converting to JPG.</li><li>Repeated JPG saving can reduce image quality, so keep the original when quality matters.</li></ul>
  <h3>How to convert an image</h3>
  <ol><li>Select the image file.</li><li>Choose the output format supported by the converter.</li><li>Convert and download the result.</li><li>Open the saved file to check appearance, dimensions and file extension.</li></ol>
  <h3>Frequently asked questions</h3>
  <details><summary>Will converting JPG to PNG restore lost quality?</summary><p>No. PNG can preserve the pixels it receives, but it cannot recover detail already lost in a JPG image.</p></details>
  <details><summary>Will transparency remain when converting PNG to JPG?</summary><p>No. JPG does not support transparency, so transparent areas need a solid background.</p></details>
  <details><summary>Which format is smaller?</summary><p>It depends on the image content and settings. Photographs are often smaller as JPG, while simple graphics may work well as PNG.</p></details>
  <p><strong>Related tools:</strong> <a href="/image-compressor/">Image Compressor</a> · <a href="/image-to-pdf/">Image to PDF</a> · <a href="/photo-size-reducer/">Photo Size Reducer</a></p>
</section>
"""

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

def inject_breadcrumb(html, slug):
    if not slug:
        return html
    html = re.sub(r'<!-- KAAMKI-BREADCRUMB-START -->.*?<!-- KAAMKI-BREADCRUMB-END -->\s*', '', html, flags=re.I | re.S)
    title = PAGES[slug]["title"].split(" | ")[0].split(" – ")[0]
    nav = (
        '<!-- KAAMKI-BREADCRUMB-START -->'
        '<nav aria-label="Breadcrumb" style="max-width:1100px;margin:12px auto;padding:0 16px;font:14px/1.5 system-ui;color:#64748b">'
        '<a href="/" style="color:#155eef">Home</a> <span aria-hidden="true">›</span> '
        '<a href="/guides/" style="color:#155eef">Guides</a> <span aria-hidden="true">›</span> '
        '<span aria-current="page">' + title + '</span></nav>'
        '<!-- KAAMKI-BREADCRUMB-END -->'
    )
    return re.sub(r'(<body\b[^>]*>)', lambda m: m.group(1) + nav, html, count=1, flags=re.I)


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
    html = inject_breadcrumb(html, slug)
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
    breadcrumb_schema = {
        "@context": "https://schema.org",
        "@type": "BreadcrumbList",
        "itemListElement": [
            {"@type": "ListItem", "position": 1, "name": "Home", "item": BASE + "/"},
            {"@type": "ListItem", "position": 2, "name": "Guides", "item": BASE + "/guides/"},
            {"@type": "ListItem", "position": 3, "name": meta["title"].split(" – ")[0].split(" | ")[0], "item": BASE + f"/{slug}/"},
        ],
    }
    breadcrumb_script = '<script type="application/ld+json">' + json.dumps(breadcrumb_schema, ensure_ascii=False) + '</script>'
    html = re.sub(r"</head>", script + "\n" + breadcrumb_script + "\n</head>", html, count=1, flags=re.I)
    page.write_text(html, encoding="utf-8")

# Add site-level WebSite metadata to the homepage.
home = Path("dist/index.html")
home_html = home.read_text(encoding="utf-8")
website_schema = {
    "@context": "https://schema.org",
    "@type": "WebSite",
    "name": "KaamKi",
    "url": BASE + "/",
    "description": PAGES[""]["description"],
}
website_script = '<script type="application/ld+json">' + json.dumps(website_schema, ensure_ascii=False) + '</script>'
if '"@type": "WebSite"' not in home_html and '"@type":"WebSite"' not in home_html:
    home_html = re.sub(r"</head>", website_script + "\n</head>", home_html, count=1, flags=re.I)
home.write_text(home_html, encoding="utf-8")

# Build a crawlable guide hub that connects visitors and search engines to every tool guide.
guide_hub = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Free Online Tools Guides – Photo, PDF, QR & Calculators | KaamKi</title>
<meta name="description" content="Practical guides for using free online tools: reduce photo size, crop passport photos, resize signatures, convert images to PDF, create QR codes and more.">
<link rel="canonical" href="https://kaamki.pages.dev/guides/">
<meta name="robots" content="index,follow">
<style>
body{margin:0;background:#f6f8fc;color:#172033;font:16px/1.65 system-ui,-apple-system,Segoe UI,sans-serif}
main{max-width:900px;margin:0 auto;padding:32px 18px 56px}
h1{font-size:clamp(2rem,5vw,3rem);line-height:1.15}
.intro{font-size:1.08rem;color:#46536a}
ul{list-style:none;padding:0;display:grid;gap:12px}
li{background:#fff;border:1px solid #e1e7f0;border-radius:14px;padding:16px}
a{color:#155eef;font-weight:650;text-decoration:none}
a:hover{text-decoration:underline}
small{display:block;color:#526078;margin-top:4px;font-size:.95rem}
footer{margin-top:28px;color:#64748b;font-size:.92rem}
</style>
</head>
<body><main>
<p><a href="/">← KaamKi home</a></p>
<h1>Practical guides for everyday online tasks</h1>
<p class="intro">Simple explanations and step-by-step tips to help you choose the right format, prepare files and check your results before sharing or uploading them.</p>
<ul>
<li><a href="/photo-size-reducer/">Reduce a photo to a target KB size</a><small>Understand photo file size, quality and the checks to make before uploading.</small></li>
<li><a href="/passport-photo-crop/">Prepare a 35×45 mm passport-size photo</a><small>Learn about cropping, image clarity and checking the receiving portal's requirements.</small></li>
<li><a href="/signature-resizer/">Resize a signature image to custom dimensions</a><small>Prepare a signature image and verify dimensions and file-size rules.</small></li>
<li><a href="/image-to-pdf/">Convert JPG and PNG images into one PDF</a><small>Review image order, orientation, scan quality and PDF checks.</small></li>
<li><a href="/image-compressor/">Compress an image and reduce its file size</a><small>Balance a smaller image with enough detail for its intended use.</small></li>
<li><a href="/age-calculator/">Calculate exact age in years, months and days</a><small>Understand date inputs, leap years and application cut-off dates.</small></li>
<li><a href="/percentage-calculator/">Calculate percentages and percentage changes</a><small>Learn common percentage formulas and avoid mixing up original and new values.</small></li>
<li><a href="/word-counter/">Count words and characters in text</a><small>Understand word counts, character counts and differences between platforms.</small></li>
<li><a href="/qr-code-generator/">Create and test a QR code</a><small>Make QR codes easier to scan and verify the destination before sharing.</small></li>
<li><a href="/jpg-png-converter/">Choose between JPG and PNG formats</a><small>Learn about image quality, transparency and common format use cases.</small></li>
<li><a href="/time-duration-calculator/">Calculate time duration and work hours</a><small>Calculate elapsed time, overnight shifts, breaks and weekly work totals.</small></li>
<li><a href="/aspect-ratio-calculator/">Calculate image and video aspect ratios</a><small>Find simplified ratios and resize dimensions without stretching.</small></li>
<li><a href="/json-formatter/">Format, minify and validate JSON</a><small>Beautify JSON, check syntax and download formatted output in your browser.</small></li>
</ul>
<footer><a href="/privacy-policy/">Privacy Policy</a> · <a href="/terms/">Terms of Use</a></footer>
</main></body></html>"""
hub_path = Path("dist/guides/index.html")
hub_path.parent.mkdir(parents=True, exist_ok=True)
hub_path.write_text(guide_hub, encoding="utf-8")

# Add social preview metadata and a truthful CollectionPage description to the guides hub.
hub_html = hub_path.read_text(encoding="utf-8")
hub_extra = (
    '<meta property="og:type" content="website">\n'
    '<meta property="og:title" content="Practical Online Tool Guides | KaamKi">\n'
    '<meta property="og:description" content="Step-by-step guides for photo sizes, signatures, image PDFs, QR codes, calculators and more.">\n'
    '<meta property="og:url" content="' + BASE + '/guides/">\n'
    '<meta name="twitter:card" content="summary">\n'
    '<meta name="twitter:title" content="Practical Online Tool Guides | KaamKi">\n'
    '<meta name="twitter:description" content="Step-by-step guides for everyday online tasks.">'
)
hub_schema = {
    "@context": "https://schema.org",
    "@type": "CollectionPage",
    "name": "Practical guides for everyday online tasks",
    "url": BASE + "/guides/",
    "description": "Step-by-step guides for using KaamKi's free online tools.",
    "isPartOf": {"@type": "WebSite", "name": "KaamKi", "url": BASE + "/"},
}
hub_schema_script = '<script type="application/ld+json">' + json.dumps(hub_schema, ensure_ascii=False) + '</script>'
hub_html = re.sub(r"</head>", hub_extra + "\n" + hub_schema_script + "\n</head>", hub_html, count=1, flags=re.I)
hub_path.write_text(hub_html, encoding="utf-8")

print("SEO metadata and guide hub generated for homepage and all 10 tools.")
PY
mkdir -p dist/privacy-policy dist/terms
cp privacy-policy/index.html dist/privacy-policy/index.html
cp terms/index.html dist/terms/index.html
cp favicon.svg dist/favicon.svg
for file in robots.txt sitemap.xml; do if [[ -f "$file" ]]; then cp "$file" "dist/$file"; fi; done
if [[ -f "_headers" ]]; then cp "_headers" "dist/_headers"; fi
echo "KaamKi V10 verified: homepage, all 10 tool pages, branding, favicon and policy pages are ready in dist."

# Cloudflare Web Analytics: trigger a fresh Pages deployment after enabling project analytics.

# Generate V11 tools and refresh homepage, guides and sitemap.
python3 -m py_compile enhance_tools.py
python3 enhance_tools.py

# Keep all 13 homepage links crawlable, but render the new tools as matching cards in the main grid.
python3 - <<'PY'
from pathlib import Path
import re

home = Path("dist/index.html")
html = home.read_text(encoding="utf-8")

tools = [
    ("age-calculator", "🎂 Age Calculator"),
    ("percentage-calculator", "🧮 Percentage Calculator"),
    ("image-to-pdf", "📄 Image to PDF"),
    ("image-compressor", "🖼️ Image Compressor"),
    ("word-counter", "✍️ Word Counter"),
    ("qr-code-generator", "🔳 QR Code Generator"),
    ("photo-size-reducer", "📸 Photo Size Reducer"),
    ("signature-resizer", "✍️ Signature Resizer"),
    ("passport-photo-crop", "🪪 Passport Photo Crop"),
    ("jpg-png-converter", "🔄 JPG / PNG Converter"),
    ("time-duration-calculator", "⏱️ Time Duration Calculator"),
    ("aspect-ratio-calculator", "📐 Aspect Ratio Calculator"),
    ("json-formatter", "🧩 JSON Formatter"),
]
descriptions = {
    "time-duration-calculator": "Calculate elapsed time, overnight shifts, breaks and weekly work hours.",
    "aspect-ratio-calculator": "Find simplified image and video ratios and resize without stretching.",
    "json-formatter": "Format, validate and minify JSON, then copy or download the result.",
}
# Correct the visible count in the actual server-rendered HTML.
html, count = re.subn(r"10\s+tools\s+available", "13 tools available", html, count=1, flags=re.I)
if count == 0:
    html = re.sub(r"10(?=\s*</?[^>]*>\s*tools)", "13", html, count=1, flags=re.I)

# Replace the previous JS integration with a small, predictable card integration.
script = r"""<script id="kaamki-v14-home-integration">
(function(){
  const tools = [
    ["time-duration-calculator","⏱️ Time Duration Calculator","Calculate elapsed time, overnight shifts, breaks and weekly work hours."],
    ["aspect-ratio-calculator","📐 Aspect Ratio Calculator","Find simplified image and video ratios and resize without stretching."],
    ["json-formatter","🧩 JSON Formatter","Format, validate and minify JSON, then copy or download the result."]
  ];
  const hrefFor = slug => "/"+slug+"/";
  const links = Array.from(document.querySelectorAll('a[href]'));
  const toolPath = a => { try { return new URL(a.getAttribute("href") || "", location.href).pathname.replace(/\\/+$/, ""); } catch(e) { return (a.getAttribute("href") || "").replace(/\\/+$/, ""); } };
  const primary = links.find(a => toolPath(a).endsWith("/age-calculator"));
  if (!primary) return;
  const popular = ["age-calculator","percentage-calculator","image-to-pdf","image-compressor","word-counter","qr-code-generator"];
  let grid = null;
  for (let node=primary.parentElement; node; node=node.parentElement) {
    const directCards = Array.from(node.children).filter(child => {
      const anchors = [...(child.matches?.("a[href]") ? [child] : []), ...Array.from(child.querySelectorAll?.("a[href]") || [])];
      return anchors.some(a => popular.some(slug => toolPath(a).endsWith("/" + slug)));
    });
    if (directCards.length >= 6) { grid=node; break; }
  }
  if (!grid) return;
  const style=document.createElement("style");
  style.textContent='.kaamki-extra-tool-card{display:flex!important;flex-direction:column;justify-content:flex-start;gap:9px;min-height:150px;padding:18px;border:1px solid #dce5f5;border-radius:16px;background:#fff;color:inherit;text-decoration:none;box-shadow:0 6px 20px rgba(24,59,113,.06)}.kaamki-extra-tool-card strong{font-size:inherit;font-weight:700}.kaamki-extra-tool-card span{font-size:.92em;line-height:1.5;opacity:.78}.kaamki-extra-tool-card:hover{border-color:#9bb8f5;transform:translateY(-2px)}';
  document.head.appendChild(style);
  tools.forEach(([slug,title,description])=>{
    if (grid.querySelector('a[href="'+hrefFor(slug)+'"]')) return;
    const card=primary.cloneNode(false);
    card.href=hrefFor(slug);
    card.classList.add("kaamki-extra-tool-card");
    card.innerHTML="<strong>"+title+"</strong><span>"+description+"</span>";
    card.setAttribute("aria-label",title);
    grid.appendChild(card);
  });
  const oldSection=document.getElementById("all-kaamki-tools");
  if(oldSection) oldSection.remove();
  const countNodes=Array.from(document.querySelectorAll("body *")).filter(el=>el.children.length===0);
  countNodes.forEach(el=>{if(/10\s+tools\s+available/i.test(el.textContent||""))el.textContent=el.textContent.replace(/10\s+tools\s+available/i,"13 tools available")});
  const search=document.querySelector('input[placeholder*="Search tools"],input[aria-label*="Search tools"],input[type="search"]');
  const allCards=()=>Array.from(grid.querySelectorAll("a[href]")).filter(a=>/\/(age-calculator|percentage-calculator|image-to-pdf|image-compressor|word-counter|qr-code-generator|photo-size-reducer|signature-resizer|passport-photo-crop|jpg-png-converter|time-duration-calculator|aspect-ratio-calculator|json-formatter)\//.test(a.getAttribute("href")||""));
  let category="all";
  const categories={"age-calculator":"calculators","percentage-calculator":"calculators","time-duration-calculator":"calculators","image-to-pdf":"image-pdf","image-compressor":"image-pdf","photo-size-reducer":"india-forms","signature-resizer":"india-forms","passport-photo-crop":"india-forms","jpg-png-converter":"image-pdf","aspect-ratio-calculator":"image-pdf","word-counter":"everyday","qr-code-generator":"everyday","json-formatter":"everyday"};
  function apply(){
    const q=(search?.value||"").trim().toLowerCase();
    allCards().forEach(a=>{
      const slug=(a.getAttribute("href")||"").split("/").filter(Boolean).pop();
      a.hidden=!(category==="all"||categories[slug]===category) || (!!q&&!((a.textContent+" "+slug).toLowerCase().includes(q)));
    });
  }
  if(search) search.addEventListener("input",apply);
  document.querySelectorAll("button").forEach(b=>{
    const key=(b.textContent||"").trim().toLowerCase();
    const map={"all tools":"all","calculators":"calculators","image & pdf":"image-pdf","everyday tools":"everyday","india forms":"india-forms"};
    if(map[key]) b.addEventListener("click",()=>{category=map[key];apply()});
  });
  apply();
})();
</script>"""
integration_pattern = r'<script\s+id=["\']kaamki-v14-home-integration["\']>.*?</script>'
if re.search(integration_pattern, html, flags=re.I|re.S):
    html = re.sub(integration_pattern, lambda _: script, html, count=1, flags=re.I|re.S)
else:
    # The V10 homepage does not contain this integration yet; insert it instead of silently doing nothing.
    html, inserted = re.subn(r'</body\s*>', lambda m: script + '\n' + m.group(0), html, count=1, flags=re.I)
    if inserted != 1:
        raise SystemExit("Homepage integration failed: </body> not found")
if 'id="kaamki-v14-home-integration"' not in html:
    raise SystemExit("Homepage integration failed: script was not inserted")
# Keep all tool URLs in server-rendered HTML for crawlers and no-JS navigation.
links = "".join(f'<a href="/{slug}/">{label}</a>' for slug,label in tools)
nav = '<nav aria-label="All KaamKi tools" class="kaamki-crawlable-links" style="position:absolute;width:1px;height:1px;padding:0;margin:-1px;overflow:hidden;clip:rect(0,0,0,0);white-space:nowrap;border:0">' + links + '</nav>'
html = re.sub(r'<nav\s+aria-label=["\']All KaamKi tools["\'][^>]*>.*?</nav>', '', html, flags=re.I|re.S)
html = re.sub(r'</body\s*>', nav + '\n</body>', html, count=1, flags=re.I)
# Run the card integration only after the crawlable links have been parsed into the DOM.
match = re.search(r'<script\s+id=["\']kaamki-v14-home-integration["\']>.*?</script>', html, flags=re.I | re.S)
if match:
    integration_block = match.group(0)
    html = html[:match.start()] + html[match.end():]
    html = re.sub(r'</body\s*>', lambda _: integration_block + '\n</body>', html, count=1, flags=re.I)
home.write_text(html, encoding="utf-8")
print("Homepage updated: 13 tools, matching card grid, no duplicate plain list.")
PY

for page in time-duration-calculator aspect-ratio-calculator json-formatter; do
  if [[ ! -s "dist/${page}/index.html" ]]; then echo "Build failed: missing V11 tool page ${page}"; exit 1; fi
done

# Run the SEO integrity gate before publishing to Cloudflare Pages.
python3 -m py_compile seo_audit.py
python3 seo_audit.py

