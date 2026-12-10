#!/usr/bin/env python3
"""Generate KaamKi V12 unified, crawlable homepage with all 13 tools."""
from pathlib import Path
import json

BASE = "https://kaamki.pages.dev"
TOOLS = [
    ("age-calculator", "Age Calculator", "Calculate your age in years, months and days.", "Calculators", "🎂"),
    ("percentage-calculator", "Percentage Calculator", "Work out percentages, increases, decreases and everyday values.", "Calculators", "%"),
    ("time-duration-calculator", "Time Duration Calculator", "Calculate elapsed time, overnight shifts and work hours.", "Calculators", "⏱"),
    ("aspect-ratio-calculator", "Aspect Ratio Calculator", "Calculate image and video ratios without stretching.", "Calculators", "📐"),
    ("image-to-pdf", "Image to PDF", "Combine JPG and PNG images into a PDF document.", "Image Tools", "📄"),
    ("image-compressor", "Image Compressor", "Reduce image file size while checking visual quality.", "Image Tools", "🗜"),
    ("photo-size-reducer", "Photo Size Reducer", "Reduce a photo toward a required KB file-size limit.", "Image Tools", "📷"),
    ("signature-resizer", "Signature Resizer", "Resize a signature image to custom dimensions.", "Image Tools", "✍"),
    ("passport-photo-crop", "Passport Photo Crop", "Crop a portrait to a 35×45 mm layout and review it.", "Image Tools", "🪪"),
    ("jpg-png-converter", "JPG / PNG Converter", "Convert images between JPG and PNG formats.", "Image Tools", "🔄"),
    ("qr-code-generator", "QR Code Generator", "Create a QR code for supported text and web links.", "QR & Sharing", "▦"),
    ("word-counter", "Word Counter", "Count words, characters and text length instantly.", "Text & Developer", "🔤"),
    ("json-formatter", "JSON Formatter", "Format, minify and validate JSON in your browser.", "Text & Developer", "{ }"),
]
cards = []
for slug, name, desc, category, icon in TOOLS:
    cards.append(
        f'<a class="tool-card" href="/{slug}/" data-category="{category}" '
        f'data-search="{name.lower()} {desc.lower()} {category.lower()}">'
        f'<span class="tool-icon" aria-hidden="true">{icon}</span>'
        f'<span class="tool-card-copy"><strong>{name}</strong><span>{desc}</span></span>'
        f'<span class="card-arrow" aria-hidden="true">↗</span></a>'
    )
item_list = {
    "@context": "https://schema.org",
    "@type": "ItemList",
    "name": "Free online tools by KaamKi",
    "numberOfItems": len(TOOLS),
    "itemListElement": [
        {"@type": "ListItem", "position": i, "url": BASE + "/" + item[0] + "/",
         "name": item[1]} for i, item in enumerate(TOOLS, 1)
    ],
}
website = {
    "@context": "https://schema.org", "@type": "WebSite",
    "name": "KaamKi", "url": BASE + "/",
    "description": "Free online tools for everyday tasks, images, calculations, text and files."
}
html = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>KaamKi – 13 Free Online Tools for Images, PDF, QR & Calculators</title>
<meta name="description" content="Use 13 free online tools by KaamKi: image to PDF, image compressor, photo and signature resizer, QR code, age and percentage calculators, word counter and JSON formatter.">
<meta name="robots" content="index,follow,max-image-preview:large">
<link rel="canonical" href="https://kaamki.pages.dev/">
<meta name="google-site-verification" content="tLpcd2wXC4hb8-PJw13jJc75lIA3mnq_8xGRHKPcE8U">
<meta property="og:type" content="website">
<meta property="og:title" content="KaamKi – Free Online Tools for Everyday Tasks">
<meta property="og:description" content="13 simple, free online tools for images, PDFs, QR codes, calculations and text.">
<meta property="og:url" content="https://kaamki.pages.dev/">
<meta name="twitter:card" content="summary">
<meta name="twitter:title" content="KaamKi – Free Online Tools">
<meta name="twitter:description" content="13 free tools for everyday tasks.">
<script type="application/ld+json">__WEBSITE_SCHEMA__</script>
<script type="application/ld+json">__ITEMLIST_SCHEMA__</script>
<style>
:root{color-scheme:light;--ink:#17233d;--muted:#60708a;--line:#e0e7f2;--blue:#245bdb;--bg:#f5f8fd}
*{box-sizing:border-box}html{scroll-behavior:smooth}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.6 system-ui,-apple-system,"Segoe UI",sans-serif}
a{color:inherit}.site-header{background:#fff;border-bottom:1px solid var(--line)}.header-inner{max-width:1120px;margin:auto;padding:15px 20px;display:flex;align-items:center;justify-content:space-between;gap:16px}
.brand{font-size:1.45rem;font-weight:850;letter-spacing:-.05em;text-decoration:none;color:#1b2e5a}.brand-mark{display:inline-grid;place-items:center;background:#1b2e5a;color:white;border-radius:10px;width:32px;height:32px;margin-right:7px;font-size:1rem}
.header-nav{display:flex;gap:20px;align-items:center}.header-nav a{text-decoration:none;color:#42516a;font-size:.93rem;font-weight:650}.header-nav a:hover{color:var(--blue)}
main{max-width:1120px;margin:auto;padding:35px 20px 64px}.hero{border-radius:26px;padding:clamp(25px,5vw,54px);background:linear-gradient(125deg,#172d61,#245bdb 62%,#6788ed);color:#fff;box-shadow:0 18px 45px #214c9c2b}
.eyebrow{font-size:.76rem;font-weight:800;letter-spacing:.13em;text-transform:uppercase;color:#d9e5ff}.hero h1{font-size:clamp(2.1rem,5vw,3.5rem);line-height:1.08;letter-spacing:-.055em;max-width:760px;margin:12px 0}
.hero p{font-size:1.08rem;color:#e7edff;max-width:700px;margin:0}.hero-points{display:flex;flex-wrap:wrap;gap:10px;margin-top:22px}.hero-points span{border:1px solid #ffffff42;background:#ffffff16;border-radius:999px;padding:6px 12px;font-size:.85rem}.share-site{border:1px solid #fff;background:#fff;color:#1b3f91;border-radius:999px;padding:7px 14px;font:700 .85rem system-ui;cursor:pointer}.share-site:hover{background:#eaf0ff}.share-site:focus-visible{outline:3px solid #fff;outline-offset:3px}#share-status{font-size:.82rem;color:#fff}
.tools-section{padding-top:38px}.section-heading{display:flex;justify-content:space-between;align-items:end;gap:15px;margin-bottom:18px}.section-heading h2{font-size:clamp(1.55rem,3vw,2rem);letter-spacing:-.035em;margin:0}.section-heading p{margin:4px 0 0;color:var(--muted)}
.tool-count{white-space:nowrap;border:1px solid #dce5f4;background:#fff;border-radius:999px;padding:7px 12px;color:#41516c;font-size:.88rem;font-weight:700}
.controls{display:grid;grid-template-columns:minmax(220px,1fr) auto;gap:12px;margin:20px 0 18px}.search-wrap{position:relative}.search-wrap input{width:100%;height:48px;border:1px solid #cfd9e9;border-radius:13px;padding:0 15px 0 44px;background:#fff;color:var(--ink);font:inherit;outline:none}.search-wrap input:focus{border-color:#6087e6;box-shadow:0 0 0 3px #245bdb1a}.search-icon{position:absolute;left:15px;top:10px;color:#6a7890;font-size:1.2rem}
.filters{display:flex;gap:7px;flex-wrap:wrap;justify-content:flex-end}.filter-btn{border:1px solid #d5dfed;border-radius:999px;background:#fff;color:#41516c;padding:9px 13px;font:650 .88rem system-ui;cursor:pointer}.filter-btn[aria-pressed="true"]{background:#eaf0ff;border-color:#9db6ef;color:#1f4cae}
.tool-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:14px}.tool-card{display:flex;align-items:flex-start;gap:13px;min-height:132px;padding:18px;background:#fff;border:1px solid var(--line);border-radius:17px;text-decoration:none;box-shadow:0 5px 18px #1a31580a;transition:transform .16s,border-color .16s,box-shadow .16s}
.tool-card:hover{transform:translateY(-3px);border-color:#aec3f1;box-shadow:0 12px 26px #1a315815}.tool-icon{flex:0 0 42px;width:42px;height:42px;border-radius:12px;display:grid;place-items:center;background:#edf3ff;color:#214fae;font-size:1.35rem;font-weight:750}
.tool-card-copy{display:flex;flex-direction:column;gap:5px;min-width:0}.tool-card-copy strong{font-size:1rem;line-height:1.35}.tool-card-copy>span{font-size:.9rem;line-height:1.45;color:var(--muted)}.card-arrow{margin-left:auto;color:#8190a8;font-size:1.05rem}
.no-results{display:none;padding:24px;text-align:center;background:#fff;border:1px dashed #cbd6e6;border-radius:15px;color:var(--muted)}
.info-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:15px;margin-top:42px}.info-card{padding:19px;background:#fff;border:1px solid var(--line);border-radius:16px}.info-card h3{margin:0 0 7px;font-size:1.02rem}.info-card p{margin:0;color:var(--muted);font-size:.93rem}
.faq{margin-top:38px;background:#fff;border:1px solid var(--line);border-radius:18px;padding:22px}.faq h2{margin:0 0 12px}.faq details{border-top:1px solid var(--line);padding:13px 0}.faq summary{font-weight:700;cursor:pointer}.faq details p{margin:8px 0 0;color:var(--muted)}
.site-footer{background:#fff;border-top:1px solid var(--line);padding:25px 20px;text-align:center;color:var(--muted);font-size:.9rem}.site-footer nav{display:flex;justify-content:center;flex-wrap:wrap;gap:16px;margin:8px 0}.site-footer a{color:#245bdb;text-decoration:none}.site-footer a:hover{text-decoration:underline}
@media(max-width:850px){.tool-grid{grid-template-columns:repeat(2,minmax(0,1fr))}.controls{grid-template-columns:1fr}.filters{justify-content:flex-start}.info-grid{grid-template-columns:1fr 1fr}}
@media(max-width:560px){.header-inner{padding:12px 15px}.header-nav{gap:12px}.header-nav a{font-size:.84rem}.header-nav a:nth-child(2){display:none}main{padding:22px 14px 45px}.hero{border-radius:19px}.section-heading{align-items:flex-start;flex-direction:column}.tool-grid{grid-template-columns:1fr;gap:10px}.tool-card{min-height:unset;padding:15px}.info-grid{grid-template-columns:1fr}.faq{padding:17px}}
</style>
</head>
<body>
<header class="site-header"><div class="header-inner">
<a class="brand" href="/" aria-label="KaamKi home"><span class="brand-mark">K</span>KaamKi</a>
<nav class="header-nav" aria-label="Main navigation"><a href="#all-tools">All tools</a><a href="/guides/">Guides</a><a href="/privacy-policy/">Privacy</a></nav>
</div></header>
<main>
<section class="hero" aria-labelledby="hero-title">
<p class="eyebrow">Free everyday utility tools</p>
<h1 id="hero-title">Get everyday tasks done, simply.</h1>
<p>Useful online tools for images, PDFs, QR codes, calculations and text. Choose a tool below—no account needed for these browser-based utilities.</p>
<div class="hero-points"><span>13 free tools</span><span>Mobile-friendly</span><span>Simple to use</span><button class="share-site" id="share-kaamki" type="button">Share KaamKi ↗</button><span id="share-status" role="status" aria-live="polite"></span></div>
</section>
<section class="tools-section" id="all-tools" aria-labelledby="tools-title">
<div class="section-heading"><div><h2 id="tools-title">Explore all 13 free tools</h2><p>Search or filter to find the right tool for your task.</p></div><span class="tool-count" id="visible-count">13 tools available</span></div>
<div class="controls">
<div class="search-wrap"><span class="search-icon" aria-hidden="true">⌕</span><input id="tool-search" type="search" placeholder="Search tools (e.g. photo, PDF, age...)" aria-label="Search tools" autocomplete="off"></div>
<div class="filters" role="group" aria-label="Filter tools by category">
<button class="filter-btn" type="button" data-filter="All" aria-pressed="true">All tools</button>
<button class="filter-btn" type="button" data-filter="Image Tools" aria-pressed="false">Images</button>
<button class="filter-btn" type="button" data-filter="Calculators" aria-pressed="false">Calculators</button>
<button class="filter-btn" type="button" data-filter="QR & Sharing" aria-pressed="false">QR</button>
<button class="filter-btn" type="button" data-filter="Text & Developer" aria-pressed="false">Text & JSON</button>
</div>
</div>
<div class="tool-grid" id="tool-grid">
__TOOL_CARDS__
</div>
<p class="no-results" id="no-results" role="status">No tools match that search. Try another word or choose “All tools”.</p>
</section>
<section class="info-grid" aria-label="About KaamKi">
<article class="info-card"><h3>Simple everyday tools</h3><p>Quick utilities for common image, document, calculation and text tasks.</p></article>
<article class="info-card"><h3>Check your results</h3><p>Review downloaded files and calculations before using them for an application or important task.</p></article>
<article class="info-card"><h3>Privacy-aware use</h3><p>Tool processing can vary. Avoid entering passwords, payment details or sensitive personal information.</p></article>
</section>
<section class="faq" aria-labelledby="faq-title"><h2 id="faq-title">Frequently asked questions</h2>
<details><summary>Are KaamKi tools free to use?</summary><p>The tools listed here are provided free for everyday use. Some features may depend on your browser and device.</p></details>
<details><summary>Can I use KaamKi on a mobile phone?</summary><p>Yes. The homepage and tools are designed to adapt to mobile and desktop screens. For best results, use an up-to-date browser.</p></details>
<details><summary>Are my files uploaded to a server?</summary><p>Processing differs by tool. Some tasks run in your browser, but do not assume every tool is entirely local. Avoid using confidential or highly sensitive files.</p></details>
<details><summary>Will a resized photo meet every application requirement?</summary><p>No. Requirements vary by portal. Always check the official dimensions, file type, file-size and image rules before submitting.</p></details>
</section>
</main>
<footer class="site-footer"><strong>KaamKi</strong> · Free everyday online tools
<nav aria-label="Tool guides"><a href="/guides/">Browse tool guides</a></nav>
<nav aria-label="Legal"><a href="/privacy-policy/">Privacy Policy</a><a href="/terms/">Terms of Use</a></nav>
<span>© 2026 KaamKi. All rights reserved.</span>
</footer>
<script>
(function(){
 const input=document.getElementById('tool-search');
 const cards=Array.from(document.querySelectorAll('.tool-card'));
 const buttons=Array.from(document.querySelectorAll('.filter-btn'));
 const count=document.getElementById('visible-count');
 const empty=document.getElementById('no-results');
 let active='All';
 function apply(){
  const q=input.value.trim().toLowerCase();let shown=0;
  cards.forEach(card=>{
   const matchCategory=active==='All'||card.dataset.category===active;
   const matchSearch=!q||card.dataset.search.includes(q);
   const visible=matchCategory&&matchSearch;
   card.hidden=!visible;if(visible)shown++;
  });
  count.textContent=shown+' of 13 tools shown';
  empty.style.display=shown?'none':'block';
 }
 buttons.forEach(button=>button.addEventListener('click',()=>{
  active=button.dataset.filter;
  buttons.forEach(b=>b.setAttribute('aria-pressed',String(b===button)));
  apply();
 }));
 input.addEventListener('input',apply);
 const shareButton=document.getElementById('share-kaamki');
 const shareStatus=document.getElementById('share-status');
 if(shareButton){
  shareButton.addEventListener('click',async()=>{
   const shareData={title:'KaamKi – Free Online Tools',text:'Try KaamKi: free tools for images, PDFs, QR codes, calculations and text.',url:window.location.href};
   try{
    if(navigator.share){await navigator.share(shareData);shareStatus.textContent='Thanks for sharing KaamKi!';}
    else if(navigator.clipboard&&window.isSecureContext){await navigator.clipboard.writeText(shareData.url);shareStatus.textContent='Website link copied. Share it with others!';}
    else{shareStatus.textContent='Copy the website address from your browser to share KaamKi.';}
   }catch(error){if(error&&error.name!=='AbortError')shareStatus.textContent='Sharing is unavailable. You can copy the website address instead.';}
  });
 }
})();
</script>
</body></html>
"""
html = html.replace("__WEBSITE_SCHEMA__", json.dumps(website, ensure_ascii=False))
html = html.replace("__ITEMLIST_SCHEMA__", json.dumps(item_list, ensure_ascii=False))
html = html.replace("__TOOL_CARDS__", "\n".join(cards))
Path("dist/index.html").write_text(html, encoding="utf-8")
print("KaamKi V12 homepage generated: one responsive, searchable grid with all 13 visible tool links.")
