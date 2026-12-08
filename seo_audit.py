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

# Every tool must appear as a visible, server-rendered card inside one unified homepage grid.
tool_grid = re.search(r'<div class="tool-grid" id="tool-grid">(.*?)</div>', home, re.I | re.S)
if not tool_grid:
    errors.append("Homepage is missing the unified tool grid")
else:
    grid_html = tool_grid.group(1)
    for slug in TOOLS:
        pattern = r'<a[^>]+class="tool-card"[^>]+href="/' + re.escape(slug) + r'/"'
        if not re.search(pattern, grid_html, re.I):
            errors.append(f"Unified homepage grid is missing visible card for {slug}")
    card_count = len(re.findall(r'<a[^>]+class="tool-card"[^>]+href="/[^"]+/"', grid_html, re.I))
    if card_count != len(TOOLS):
        errors.append(f"Homepage grid should contain exactly {len(TOOLS)} tool cards, found {card_count}")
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
expected_urls = {
    f"{BASE}/", f"{BASE}/guides/",
    *(f"{BASE}/{slug}/" for slug in TOOLS),
    f"{BASE}/privacy-policy/", f"{BASE}/terms/",
}
try:
    root = ET.fromstring(sitemap)
    ns = {"s": "http://www.sitemaps.org/schemas/sitemap/0.9"}
    if root.tag != "{http://www.sitemaps.org/schemas/sitemap/0.9}urlset":
        errors.append("Sitemap root must be the standard sitemap urlset element")
    loc_nodes = root.findall(".//s:loc", ns)
    loc_values = [(node.text or "").strip() for node in loc_nodes]
    urls = set(loc_values)
    if len(loc_values) != len(urls):
        errors.append("Sitemap contains duplicate URLs")
    missing = sorted(expected_urls - urls)
    unexpected = sorted(urls - expected_urls)
    for url in missing:
        errors.append(f"Sitemap missing expected page: {url}")
    for url in unexpected:
        errors.append(f"Sitemap contains unexpected URL: {url}")
    for url in urls:
        parsed_url = urlsplit(url)
        if parsed_url.scheme != "https" or parsed_url.netloc != "kaamki.pages.dev":
            errors.append(f"Sitemap URL must use the canonical HTTPS host: {url}")
        if parsed_url.query or parsed_url.fragment:
            errors.append(f"Sitemap URL must not contain a query or fragment: {url}")
except Exception as exc:
    errors.append(f"Invalid sitemap XML: {exc}")

robots = read("dist/robots.txt")
sitemap_directives = re.findall(r"^\\s*Sitemap:\\s*(\\S+)\\s*$", robots, re.I | re.M)
if sitemap_directives != [f"{BASE}/sitemap.xml"]:
    errors.append("robots.txt must contain exactly one canonical Sitemap directive")

headers = read("dist/_headers")
if not re.search(r"(?ms)^/sitemap\\.xml\\s*\\n(?:[ \\t]+[^\\n]*\\n)*[ \\t]+Content-Type:\\s*application/xml(?:;|\\s|$)", headers):
    errors.append("_headers must declare application/xml for /sitemap.xml")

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
