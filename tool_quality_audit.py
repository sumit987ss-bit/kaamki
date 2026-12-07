#!/usr/bin/env python3
"""KaamKi V13 structural quality gate for the 13 published tool pages.

This checks the generated HTML at build time. It does not claim to replace
interactive browser/device testing.
"""
from collections import Counter
from html.parser import HTMLParser
from pathlib import Path
import re
import sys

TOOLS = [
    "age-calculator", "image-to-pdf", "image-compressor",
    "percentage-calculator", "word-counter", "qr-code-generator",
    "photo-size-reducer", "signature-resizer", "passport-photo-crop",
    "jpg-png-converter", "time-duration-calculator",
    "aspect-ratio-calculator", "json-formatter",
]

class PageAudit(HTMLParser):
    VOID = {"area", "base", "br", "col", "embed", "hr", "img", "input",
            "link", "meta", "param", "source", "track", "wbr"}

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.h1 = 0
        self.controls = 0
        self.scripts = 0
        self.ids = []
        self.label_for = set()
        self.aria_controls = 0
        self.labels_open = 0
        self.unlabelled = []
        self.title = False
        self.description = False
        self.canonical = False
        self._title_depth = 0
        self._title_text = []

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "h1":
            self.h1 += 1
        if tag == "script":
            self.scripts += 1
        if "id" in a:
            self.ids.append(a["id"])
        if tag == "label":
            self.labels_open += 1
            if a.get("for"):
                self.label_for.add(a["for"])
        if tag in {"input", "textarea", "select"}:
            self.controls += 1
            ident = a.get("id")
            labelled = bool(a.get("aria-label") or a.get("aria-labelledby") or self.labels_open)
            if ident and ident in self.label_for:
                labelled = True
            if not labelled:
                self.unlabelled.append(ident or tag)
        if tag == "button":
            self.controls += 1
        if tag == "title":
            self._title_depth += 1
        if tag == "meta" and a.get("name", "").lower() == "description" and a.get("content", "").strip():
            self.description = True
        if tag == "link" and a.get("rel", "").lower() == "canonical" and a.get("href", "").strip():
            self.canonical = True

    def handle_endtag(self, tag):
        if tag == "label" and self.labels_open:
            self.labels_open -= 1
        if tag == "title" and self._title_depth:
            self._title_depth -= 1
            self.title = True

errors = []
warnings = []
for slug in TOOLS:
    path = Path("dist") / slug / "index.html"
    if not path.is_file():
        errors.append(f"{slug}: generated page is missing")
        continue
    html = path.read_text(encoding="utf-8")
    audit = PageAudit()
    try:
        audit.feed(html)
        audit.close()
    except Exception as exc:
        errors.append(f"{slug}: HTML parsing failed ({exc})")
        continue

    if audit.h1 != 1:
        errors.append(f"{slug}: expected exactly one H1, found {audit.h1}")
    if audit.controls < 1:
        errors.append(f"{slug}: no interactive controls found")
    if audit.scripts < 1:
        errors.append(f"{slug}: no script found for tool behaviour")
    if not re.search(r"<title>\s*[^<]+</title>", html, re.I):
        errors.append(f"{slug}: missing non-empty title")
    if not audit.description:
        errors.append(f"{slug}: missing meta description")
    if not audit.canonical:
        errors.append(f"{slug}: missing canonical link")

    duplicates = [ident for ident, count in Counter(audit.ids).items() if count > 1]
    if duplicates:
        warnings.append(f"{slug}: duplicate IDs: {', '.join(duplicates[:5])}")
    if audit.unlabelled:
        warnings.append(f"{slug}: controls needing accessible labels: {', '.join(audit.unlabelled[:5])}")

if errors:
    print("KaamKi V13 quality gate FAILED:")
    for item in errors:
        print(" - " + item)
    sys.exit(1)

print(f"KaamKi V13 quality gate passed: {len(TOOLS)} tool pages have one H1, interactive controls, scripts and core metadata.")
if warnings:
    print("Accessibility/markup warnings to review:")
    for item in warnings:
        print(" - " + item)
else:
    print("No duplicate-ID or unlabelled-control warnings detected.")
print("Note: this is a structural build check, not a substitute for real browser interaction tests.")
