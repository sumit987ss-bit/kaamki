#!/usr/bin/env python3
"""Fail the KaamKi Pages build if important SEO files are incomplete."""
from pathlib import Path
import json
import re
import sys
import xml.etree.ElementTree as ET
from html.parser import HTMLParser
from urllib.parse import urljoin, urlsplit

BASE = "https://kaamki.pages.dev"
TOOLS = [
    "age-calculator", "image-to-pdf", "image-compressor",
    "percentage-calculator", "word-counter", "qr-code-generator",
    "photo-size-reducer", "signature-resizer", "passport-photo-crop",
    "jpg-png-converter", "time-duration-calculator",
    "aspect-ratio-calculator", "json-formatter",
]
errors = []

def read(path):
    p = Path(path)
    if not p.is_file():
        errors.append(f"Missing file: {path}")
        return ""
    return p.read_text(encoding="utf-8")

home = read("dist/index.html")
if "13 tools available" not in home:
    errors.append("Homepage tool count is not 13")

# The V11 tools must be visible in server-rendered HTML, not only hidden links or JavaScript.
visible_section = re.search(r'<section id="kaamki-additional-tools".*?</section>', home, re.I | re.S)
if not visible_section:
    errors.append("Homepage is missing the visible V11 tools section")
else:
    for slug in ("time-duration-calculator", "aspect-ratio-calculator", "json-formatter"):
        pattern = r'<a[^>]+href="/' + re.escape(slug) + r'/">'
        if not re.search(pattern, visible_section.group(0), re.I):
            errors.append(f"Homepage visible section is missing {slug}")
for slug in TOOLS:
    html = read(f"dist/{slug}/index.html")
    if not html:
        continue
    checks = {
        "unique canonical URL": f'<link rel="canonical" href="{BASE}/{slug}/">' in html,
        "title": bool(re.search(r"<title>\s*[^<]+</title>", html, re.I)),
        "meta description": bool(re.search(r'<meta\s+name="description"\s+content="[^"]+"', html, re.I)),
        "indexable robots": bool(re.search(r'<meta\s+name="robots"\s+content="index,follow', html, re.I)),
    }
    schemas = re.findall(r'<script\s+type="application/ld\+json">(.*?)</script>', html, re.I | re.S)
    parsed = []
    for raw in schemas:
        try:
            parsed.append(json.loads(raw))
        except Exception as exc:
            errors.append(f"{slug}: invalid JSON-LD ({exc})")
    checks["WebApplication schema"] = any(x.get("@type") == "WebApplication" for x in parsed if isinstance(x, dict))
    checks["BreadcrumbList schema"] = any(x.get("@type") == "BreadcrumbList" for x in parsed if isinstance(x, dict))
    for label, ok in checks.items():
        if not ok:
            errors.append(f"{slug}: missing/invalid {label}")

sitemap = read("dist/sitemap.xml")
try:
    root = ET.fromstring(sitemap)
    ns = {"s": "http://www.sitemaps.org/schemas/sitemap/0.9"}
    urls = {node.text for node in root.findall(".//s:loc", ns)}
    for slug in TOOLS:
        expected = f"{BASE}/{slug}/"
        if expected not in urls:
            errors.append(f"Sitemap missing {expected}")
    if f"{BASE}/" not in urls:
        errors.append("Sitemap missing homepage")
except Exception as exc:
    errors.append(f"Invalid sitemap XML: {exc}")

class HrefCollector(HTMLParser):
    def __init__(self):
        super().__init__()
        self.hrefs = []
    def handle_starttag(self, tag, attrs):
        for key, value in attrs:
            if key.lower() == "href" and value:
                self.hrefs.append(value.strip())

def linked_paths(html):
    parser = HrefCollector()
    parser.feed(html)
    paths = set()
    for href in parser.hrefs:
        absolute = urljoin(BASE + "/", href)
        path = urlsplit(absolute).path
        path = re.sub(r"/+", "/", path)
        path = path.rstrip("/")
        if path.endswith("/index.html"):
            path = path[:-11].rstrip("/")
        paths.add(path)
    return paths

home_paths = linked_paths(home)
for slug in TOOLS:
    if f"/{slug}" not in home_paths:
        errors.append(f"Homepage is missing a crawlable link to {slug}")

guide_hub = read("dist/guides/index.html")
guide_paths = linked_paths(guide_hub)
for slug in TOOLS:
    if f"/{slug}" not in guide_paths:
        errors.append(f"Guides hub is missing a crawlable link to {slug}")

if errors:
    print("KaamKi SEO build audit FAILED:")
    for err in errors:
        print(" - " + err)
    sys.exit(1)

print(f"KaamKi SEO build audit passed: {len(TOOLS)} tool pages, valid metadata/schema, and sitemap coverage.")
