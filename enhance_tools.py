from pathlib import Path
import json, re

BASE = "https://kaamki.pages.dev"
TOOLS = {
"time-duration-calculator": {
"title":"Time Duration Calculator – Hours Between Two Times | KaamKi",
"description":"Calculate time between two times, handle overnight shifts, subtract breaks and total multiple work sessions with KaamKi's free time duration calculator.",
"name":"Time Duration Calculator",
"html": r"""
<h1>Time Duration Calculator</h1><p class="lead">Calculate elapsed time, overnight shifts, breaks and multiple work sessions. Results update instantly.</p>
<section class="panel"><h2>Single time duration</h2><div class="grid"><label>Start time<input id="start" type="time" value="09:00"></label><label>End time<input id="end" type="time" value="17:00"></label><label>Break (minutes)<input id="break" type="number" min="0" step="1" value="30"></label></div><p class="hint">If the end time is earlier than the start time, the calculator treats it as the next day.</p><div class="result" aria-live="polite"><span>Net duration</span><strong id="single">7h 30m</strong><small id="decimal">7.50 decimal hours</small></div></section>
<section class="panel"><h2>Multiple work sessions</h2><p>Add sessions to calculate a combined daily total.</p><div id="sessions"><div class="session grid"><label>Start<input type="time" value="09:00" class="ss"></label><label>End<input type="time" value="13:00" class="ee"></label><label>Break (min)<input type="number" min="0" value="0" class="bb"></label><button type="button" class="remove">Remove</button></div><div class="session grid"><label>Start<input type="time" value="14:00" class="ss"></label><label>End<input type="time" value="18:00" class="ee"></label><label>Break (min)<input type="number" min="0" value="0" class="bb"></label><button type="button" class="remove">Remove</button></div></div><div class="actions"><button id="add" type="button" class="secondary">+ Add session</button><button id="copy" type="button">Copy total</button></div><div class="result"><span>Combined total</span><strong id="total">8h 00m</strong><small id="totaldec">8.00 decimal hours</small></div></section>
<section class="panel"><h2>Weekly hours planner</h2><p>Enter daily hours and minutes to total a week.</p><div class="week" id="week"></div><div class="result"><span>Weekly total</span><strong id="weekly">0h 00m</strong><small id="weeklydec">0.00 decimal hours</small></div></section>
<section class="panel"><h2>How it works</h2><p>The calculator uses elapsed clock time. When an end time is earlier than its start time, it assumes the session crosses midnight. Break minutes are deducted from the elapsed duration. All calculations happen in your browser.</p><h3>Frequently asked questions</h3><details><summary>How do I calculate an overnight shift?</summary><p>Enter the start and end times normally. If the end time is earlier, the tool counts it as the following day.</p></details><details><summary>Can I add split shifts?</summary><p>Yes. Add each work period as a separate session; the combined total sums them.</p></details><details><summary>What are decimal hours?</summary><p>Decimal hours express minutes as a fraction of an hour. For example, 30 minutes is 0.50 hours.</p></details></section>
"""
},
"aspect-ratio-calculator": {
"title":"Aspect Ratio Calculator – Resize Images & Video | KaamKi",
"description":"Calculate aspect ratios, find proportional image dimensions and resize width or height without distortion using KaamKi's free aspect ratio calculator.",
"name":"Aspect Ratio Calculator",
"html": r"""
<h1>Aspect Ratio Calculator</h1><p class="lead">Find an image or video aspect ratio and calculate proportional dimensions without stretching.</p>
<section class="panel"><h2>Calculate aspect ratio</h2><div class="grid"><label>Width<input id="w" type="number" min="0.000001" step="any" value="1920"></label><label>Height<input id="h" type="number" min="0.000001" step="any" value="1080"></label></div><div class="result"><span>Simplified aspect ratio</span><strong id="ratio">16:9</strong><small id="ratioDecimal">1.7778 : 1</small></div></section>
<section class="panel"><h2>Find a proportional dimension</h2><div class="grid"><label>New width<input id="nw" type="number" min="0" step="any" value="1280"></label><label>New height<input id="nh" type="number" min="0" step="any" placeholder="Calculated automatically"></label></div><p class="hint">Change either new dimension to calculate the other using the source ratio.</p><button id="copy" type="button">Copy dimensions</button><p id="copymsg" class="hint" aria-live="polite"></p></section>
<section class="panel"><h2>Common aspect ratios</h2><div class="presets"><button data-r="1:1">1:1 Square</button><button data-r="4:3">4:3 Standard</button><button data-r="3:2">3:2 Photo</button><button data-r="16:9">16:9 Widescreen</button><button data-r="9:16">9:16 Vertical</button><button data-r="21:9">21:9 Ultrawide</button></div><p class="hint">Selecting a preset sets the source ratio. Enter your own dimensions for a custom ratio.</p></section>
<section class="panel"><h2>What is an aspect ratio?</h2><p>An aspect ratio compares width with height. A 16:9 image is sixteen units wide for every nine units high. Keeping the ratio locked while resizing prevents unwanted stretching, but cropping may still be needed to fit a different frame.</p><h3>Frequently asked questions</h3><details><summary>Does aspect ratio tell me image quality?</summary><p>No. It describes shape, not resolution, sharpness or file size.</p></details><details><summary>What happens if I change only the width?</summary><p>The height is calculated proportionally from the source ratio.</p></details><details><summary>Can two images have the same ratio but different sizes?</summary><p>Yes. For example, 1920×1080 and 1280×720 are both 16:9 but have different resolutions.</p></details></section>
"""
},
"json-formatter": {
"title":"JSON Formatter & Validator – Beautify, Minify JSON | KaamKi",
"description":"Format, validate and minify JSON online. Get readable syntax errors, copy formatted output or download JSON. Private, browser-based JSON formatter by KaamKi.",
"name":"JSON Formatter",
"html": r"""
<h1>JSON Formatter &amp; Validator</h1><p class="lead">Beautify, validate and minify JSON with helpful error details. Your text stays in this browser.</p>
<section class="panel"><div class="toolbar"><label for="input">JSON input</label><div class="actions"><button id="sample" class="secondary" type="button">Load sample</button><button id="clear" class="secondary" type="button">Clear</button></div></div><textarea id="input" spellcheck="false" aria-label="JSON input" placeholder='Paste JSON here, e.g. {"name":"KaamKi","free":true}'></textarea><div class="actions"><button id="format">Format / Beautify</button><button id="minify" class="secondary">Minify</button><button id="validate" class="secondary">Validate</button></div><p id="status" class="status" role="status">Paste JSON or load the sample to begin.</p><label for="output">Result</label><textarea id="output" spellcheck="false" aria-label="Formatted JSON output" placeholder="Your result will appear here"></textarea><div class="actions"><button id="copy" class="secondary">Copy result</button><button id="download" class="secondary">Download .json</button></div></section>
<section class="panel"><h2>JSON tools built in</h2><ul><li>Beautify compact JSON with consistent indentation.</li><li>Minify JSON by removing unnecessary whitespace.</li><li>Validate syntax using the browser's JSON parser.</li><li>Show a best-effort line and column for parsing errors.</li><li>Copy or download the processed JSON file.</li></ul><h3>Frequently asked questions</h3><details><summary>What does a JSON formatter do?</summary><p>It makes JSON easier to read by adding indentation and line breaks while preserving the data structure.</p></details><details><summary>Does minifying JSON change its data?</summary><p>It removes formatting whitespace outside strings. Always validate and review output before using it in an application.</p></details><details><summary>Is my JSON uploaded?</summary><p>This tool uses your browser's built-in JSON parser and does not send the input to a KaamKi server.</p></details></section>
"""
}
}

STYLE = """
:root{color-scheme:light;--ink:#14213d;--muted:#60708a;--line:#dce4f0;--blue:#245bdb;--bg:#f5f8fd}*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.6 system-ui,-apple-system,Segoe UI,sans-serif}header{background:#fff;border-bottom:1px solid var(--line)}.head{max-width:980px;margin:auto;padding:16px 20px;display:flex;justify-content:space-between;align-items:center}.brand{font-weight:850;font-size:1.25rem;color:var(--ink);text-decoration:none}.head a.back{color:var(--blue);font-weight:650;text-decoration:none}main{max-width:900px;margin:auto;padding:28px 18px 56px} .breadcrumb{font-size:.9rem;color:var(--muted);margin:0 0 18px}.breadcrumb a{color:var(--blue);text-decoration:none}.intro{background:#fff;border:1px solid var(--line);border-radius:18px;padding:18px 20px;margin:0 0 18px;box-shadow:0 5px 18px #13264a08}.eyebrow{font-size:.72rem;font-weight:800;letter-spacing:.09em;color:var(--blue);margin:0 0 8px}.trust{display:flex;gap:10px;flex-wrap:wrap;color:#4c5f7c;font-size:.86rem}h1{font-size:clamp(2rem,6vw,2.8rem);line-height:1.15;margin:8px 0}.lead{color:var(--muted);font-size:1.08rem;margin:10px 0 24px}.panel{background:#fff;border:1px solid var(--line);border-radius:18px;padding:20px;margin:16px 0;box-shadow:0 5px 18px #13264a08}.panel h2{font-size:1.25rem;margin:0 0 12px}.panel h3{font-size:1.05rem;margin:20px 0 6px}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(170px,1fr));gap:14px}.grid label,label{display:block;font-weight:650;font-size:.94rem}.grid input,textarea{display:block;width:100%;margin-top:6px;padding:12px;border:1px solid #cbd5e1;border-radius:10px;background:#fff;color:var(--ink);font:inherit}.hint{color:var(--muted);font-size:.9rem}.result{margin-top:16px;padding:16px;border-radius:14px;background:#eef4ff;display:flex;flex-direction:column}.result span{color:#4c5f7c;font-size:.9rem}.result strong{font-size:2rem;line-height:1.25;color:#173e9e}.result small{color:#4c5f7c}.actions,.toolbar,.presets{display:flex;gap:9px;flex-wrap:wrap;align-items:center;margin:12px 0}button{border:0;border-radius:10px;background:var(--blue);color:#fff;padding:11px 15px;font:650 .95rem system-ui;cursor:pointer}button.secondary,.presets button{background:#edf2fb;color:#203b70;border:1px solid #d7e1f1}button:hover{filter:brightness(.96)}.session{padding:12px 0;border-bottom:1px solid var(--line);align-items:end}.session button{background:#fff1f1;color:#a22;border:1px solid #f0d0d0}.week{display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:10px}.week label{font-size:.88rem}.week input{width:100%;padding:9px;border:1px solid #cbd5e1;border-radius:9px;margin-top:5px}textarea{min-height:210px;font:14px/1.5 ui-monospace,SFMono-Regular,Consolas,monospace;resize:vertical}.status{padding:10px 12px;background:#f2f5fa;border-radius:9px;color:#35445e}.status.ok{background:#eaf8ef;color:#176238}.status.error{background:#fff0f0;color:#a12626}details{border-top:1px solid var(--line);padding:12px 0}summary{font-weight:650;cursor:pointer}footer{text-align:center;color:var(--muted);font-size:.9rem;padding:24px}footer a{color:var(--blue)}@media(max-width:560px){main{padding:22px 13px 42px}.panel{padding:15px}.head{padding:13px}.result strong{font-size:1.7rem}}
/* KaamKi V11 premium responsive interface */
body{background:linear-gradient(180deg,#f3f7ff,#f8faff 55%,#f1f5fc);color:#17233d}
header{background:#fff;position:sticky;top:0;z-index:5;box-shadow:0 2px 14px #18325b0b}
.head{max-width:1100px;min-height:68px}
.brand{font-size:1.35rem;letter-spacing:-.04em}
main{max-width:1040px}
.intro{padding:26px 28px;background:linear-gradient(130deg,#172d61,#245bdb 58%,#6c8df0);color:#fff;border:0;border-radius:22px;box-shadow:0 14px 35px #1d43852b}
.intro .eyebrow{color:#dbe7ff}.trust{color:#eaf0ff}
.panel{border-radius:20px;padding:24px;border-color:#e0e7f3;box-shadow:0 9px 28px #1c335d12;margin:18px 0}
.panel h2{font-size:1.22rem;letter-spacing:-.02em}
.grid{gap:16px}.grid input,textarea,.week input{background:#fbfcff;border:1px solid #cbd7eb;border-radius:12px;padding:13px;color:#17233d;outline:none}
.grid input:focus,textarea:focus,.week input:focus{border-color:#4778e8;box-shadow:0 0 0 3px #4778e81c}
button{border-radius:12px;padding:12px 17px;box-shadow:0 3px 9px #1e4eae1a}
button.secondary,.presets button{background:#eff4ff;border-color:#dce6fa;color:#21458d}
.result{background:linear-gradient(135deg,#eef4ff,#f7f9ff);border:1px solid #dce7fb;border-radius:16px;padding:18px 20px;margin-top:18px}
.result strong{font-size:2rem;letter-spacing:-.04em;color:#1949ae}.result small{display:block;margin-top:4px}
.status{border:1px solid #e0e7f3;background:#f5f8fd;border-radius:12px;padding:12px}
.status.ok{border-color:#b9e4c8;background:#effaf2}.status.error{border-color:#f2c7c7;background:#fff3f3}
textarea{min-height:230px}.toolbar{justify-content:space-between}
footer{background:#fff;border-top:1px solid #e1e8f2;margin-top:34px}
@media(max-width:640px){.intro{padding:20px;border-radius:17px}.panel{padding:17px}.head .eyebrow{display:none}.trust{gap:7px;font-size:.8rem}.result strong{font-size:1.8rem}}
.share-panel{display:flex;align-items:center;gap:10px;flex-wrap:wrap;background:#fff;border:1px solid #e0e7f3;border-radius:16px;padding:16px 18px;margin:18px 0}.share-panel strong{margin-right:auto}.share-panel button{box-shadow:none}.share-status{width:100%;font-size:.88rem;color:#4c5f7c;margin:0}

"""

SCRIPT = {
"time-duration-calculator": r"""
const $=id=>document.getElementById(id), mins=t=>{if(!t)return null;let [h,m]=t.split(':').map(Number);return h*60+m}, duration=(a,b,br)=>{if(a===null||b===null)return 0;let d=b-a;if(d<0)d+=1440;return Math.max(0,d-Math.max(0,Number(br)||0))}, fmt=n=>{n=Math.round(n);return Math.floor(n/60)+'h '+String(n%60).padStart(2,'0')+'m'}, dec=n=>(n/60).toFixed(2)+' decimal hours';
function single(){let n=duration(mins($('start').value),mins($('end').value),$('break').value);$('single').textContent=fmt(n);$('decimal').textContent=dec(n)}
function sessions(){let total=0;document.querySelectorAll('.session').forEach(row=>{total+=duration(mins(row.querySelector('.ss').value),mins(row.querySelector('.ee').value),row.querySelector('.bb').value)});$('total').textContent=fmt(total);$('totaldec').textContent=dec(total)}
['start','end','break'].forEach(id=>$(id).addEventListener('input',single));$('sessions').addEventListener('input',sessions);$('sessions').addEventListener('click',e=>{if(e.target.classList.contains('remove')){if(document.querySelectorAll('.session').length>1)e.target.closest('.session').remove();sessions()}});$('add').onclick=()=>{let d=document.createElement('div');d.className='session grid';d.innerHTML='<label>Start<input type="time" value="09:00" class="ss"></label><label>End<input type="time" value="17:00" class="ee"></label><label>Break (min)<input type="number" min="0" value="0" class="bb"></label><button type="button" class="remove">Remove</button>';$('sessions').append(d);sessions()};
$('copy').onclick=async()=>{try{await navigator.clipboard.writeText($('total').textContent+' ('+$('totaldec').textContent+')');$('copy').textContent='Copied!'}catch(e){$('copy').textContent='Copy unavailable'}};
const days=['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];$('week').innerHTML=days.map(d=>'<label>'+d+'<div style="display:flex;gap:5px"><input aria-label="'+d+' hours" type="number" min="0" value="0" class="wh" placeholder="Hours"><input aria-label="'+d+' minutes" type="number" min="0" max="59" value="0" class="wm" placeholder="Min"></div></label>').join('');
$('week').addEventListener('input',()=>{let n=0;document.querySelectorAll('.wh').forEach((x,i)=>{n+=Math.max(0,Number(x.value)||0)*60+Math.min(59,Math.max(0,Number(document.querySelectorAll('.wm')[i].value)||0))});$('weekly').textContent=fmt(n);$('weeklydec').textContent=dec(n)});single();sessions();
""",
"aspect-ratio-calculator": r"""
const $=id=>document.getElementById(id);function gcd(a,b){while(b){[a,b]=[b,a%b]}return a}function calc(){let w=Number($('w').value),h=Number($('h').value);if(!(w>0&&h>0)){$('ratio').textContent='Enter valid dimensions';$('ratioDecimal').textContent='';$('nh').value='';return}let scale=1e6,wi=Math.round(w*scale),he=Math.round(h*scale),g=gcd(wi,he);$('ratio').textContent=(wi/g)+':'+(he/g);$('ratioDecimal').textContent=(w/h).toFixed(4)+' : 1';if(document.activeElement!==$('nh'))$('nh').value=(Number($('nw').value)*h/w).toFixed(2)}function fromWidth(){let w=Number($('w').value),h=Number($('h').value),nw=Number($('nw').value);$('nh').value=w>0&&h>0&&nw>=0?(nw*h/w).toFixed(2):''}function fromHeight(){let w=Number($('w').value),h=Number($('h').value),nh=Number($('nh').value);$('nw').value=w>0&&h>0&&nh>=0?(nh*w/h).toFixed(2):''}['w','h'].forEach(id=>$(id).addEventListener('input',()=>{calc();fromWidth()}));$('nw').addEventListener('input',fromWidth);$('nh').addEventListener('input',fromHeight);document.querySelectorAll('[data-r]').forEach(b=>b.onclick=()=>{let [a,c]=b.dataset.r.split(':').map(Number);$('w').value=a;$('h').value=c;calc();fromWidth()});$('copy').onclick=async()=>{try{await navigator.clipboard.writeText($('nw').value+' × '+$('nh').value+' px');$('copymsg').textContent='Dimensions copied.'}catch(e){$('copymsg').textContent='Clipboard unavailable in this browser.'}};calc();fromWidth();
""",
"json-formatter": r"""
const $=id=>document.getElementById(id);function parse(){let s=$('input').value;try{let v=JSON.parse(s);$('status').className='status ok';$('status').textContent='Valid JSON ✓';return {ok:true,v}}catch(e){let msg=e.message||'Invalid JSON';let m=msg.match(/position\s+(\d+)/i);if(m){let p=Number(m[1]),before=s.slice(0,p),line=before.split('\n').length,col=p-(before.lastIndexOf('\n')+1)+1;msg+=' (around line '+line+', column '+col+')'}$('status').className='status error';$('status').textContent=msg;return {ok:false}}}function run(mode){let r=parse();if(!r.ok)return;if(mode==='format')$('output').value=JSON.stringify(r.v,null,2);else if(mode==='minify')$('output').value=JSON.stringify(r.v);$('status').className='status ok';$('status').textContent='Valid JSON ✓ · '+(mode==='format'?'Formatted':'Minified')+' successfully.'} $('format').onclick=()=>run('format');$('minify').onclick=()=>run('minify');$('validate').onclick=()=>parse();$('sample').onclick=()=>{$('input').value=JSON.stringify({tool:'KaamKi',free:true,features:['format','validate','minify'],version:11},null,2);run('format')};$('clear').onclick=()=>{$('input').value='';$('output').value='';$('status').className='status';$('status').textContent='Cleared.'};$('copy').onclick=async()=>{if(!$('output').value)return;$('copy').textContent='Copying…';try{await navigator.clipboard.writeText($('output').value);$('copy').textContent='Copied!'}catch(e){$('copy').textContent='Copy unavailable'}};$('download').onclick=()=>{if(!$('output').value)return;let blob=new Blob([$('output').value],{type:'application/json'}),url=URL.createObjectURL(blob),a=document.createElement('a');a.href=url;a.download='kaamki-formatted.json';a.click();URL.revokeObjectURL(url)};
"""
}

def page_html(slug, tool):
    url=f"{BASE}/{slug}/"
    schema={"@context":"https://schema.org","@type":"WebApplication","name":tool["name"],"url":url,"description":tool["description"],"applicationCategory":"UtilitiesApplication","operatingSystem":"Any","offers":{"@type":"Offer","price":"0","priceCurrency":"INR"}}
    crumb={"@context":"https://schema.org","@type":"BreadcrumbList","itemListElement":[{"@type":"ListItem","position":1,"name":"Home","item":BASE+"/"},{"@type":"ListItem","position":2,"name":tool["name"],"item":url}]}
    return f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{tool["title"]}</title><meta name="description" content="{tool["description"]}"><meta name="robots" content="index,follow,max-image-preview:large"><link rel="canonical" href="{url}"><meta property="og:type" content="website"><meta property="og:title" content="{tool["title"]}"><meta property="og:description" content="{tool["description"]}"><meta property="og:url" content="{url}"><meta name="twitter:card" content="summary"><script type="application/ld+json">{json.dumps(schema)}</script><script type="application/ld+json">{json.dumps(crumb)}</script><link rel="icon" href="/favicon.svg"><style>{STYLE}</style></head><body><header><div class="head"><a class="brand" href="/">Kaam Ki ✦</a><span class="eyebrow">FREE TOOLS · NO SIGN-UP</span><a class="back" href="/">← All KaamKi tools</a></div></header><main><nav class="breadcrumb" aria-label="Breadcrumb"><a href="/">Home</a> › <a href="/">All tools</a> › <span>{tool["name"]}</span></nav><section class="intro"><p class="eyebrow">KAAMKI ONLINE TOOL</p><div class="trust"><span>✦ Free to use</span><span>◈ No account needed</span><span>↗ Runs in your browser</span></div></section>{tool["html"]}<p class="hint">Free to use · No sign-up · Calculations run locally in your browser.</p><section class="share-panel" aria-label="Share this tool"><strong>Found this tool useful?</strong><button id="share-tool" type="button">Share this tool ↗</button><button id="copy-tool-link" class="secondary" type="button">Copy link</button><p class="share-status" id="share-tool-status" role="status" aria-live="polite"></p></section></main><footer><a href="/">KaamKi home</a> · <a href="/guides/">Tool guides</a> · <a href="/privacy-policy/">Privacy</a> · <a href="/terms/">Terms</a><br>© 2026 KaamKi</footer><script>{SCRIPT[slug]}</script><script>
(function(){
 const shareButton=document.getElementById('share-tool');
 const copyButton=document.getElementById('copy-tool-link');
 const status=document.getElementById('share-tool-status');
 const data={title:document.title,text:'Try this free KaamKi tool: '+document.title,url:window.location.href};
 if(shareButton)shareButton.addEventListener('click',async()=>{
  try{
   if(navigator.share){await navigator.share(data);status.textContent='Thanks for sharing KaamKi!';}
   else if(navigator.clipboard&&window.isSecureContext){await navigator.clipboard.writeText(data.url);status.textContent='Link copied. Share it with others!';}
   else{status.textContent='Use Copy link to share this tool.';}
  }catch(error){if(error&&error.name!=='AbortError')status.textContent='Sharing unavailable. Try Copy link.';}
 });
 if(copyButton)copyButton.addEventListener('click',async()=>{
  try{await navigator.clipboard.writeText(data.url);status.textContent='Tool link copied!';}
  catch(error){status.textContent='Clipboard unavailable. Copy the page address from your browser.';}
 });
})();
</script></body></html>'''

dist=Path("dist")
for slug,tool in TOOLS.items():
    p=dist/slug/"index.html";p.parent.mkdir(parents=True,exist_ok=True);p.write_text(page_html(slug,tool),encoding="utf-8")


# Ensure the published sitemap contains all 13 tool pages and the main site pages.
import xml.etree.ElementTree as ET
sitemap_path = dist / "sitemap.xml"
if not sitemap_path.is_file():
    raise SystemExit("SEO build failed: dist/sitemap.xml is missing")
ET.register_namespace("", "http://www.sitemaps.org/schemas/sitemap/0.9")
sitemap_tree = ET.parse(sitemap_path)
sitemap_root = sitemap_tree.getroot()
ns = "{http://www.sitemaps.org/schemas/sitemap/0.9}"
existing_urls = {node.text for node in sitemap_root.findall(f".//{ns}loc") if node.text}
required_urls = [BASE + "/"] + [BASE + f"/{slug}/" for slug in TOOLS] + [
    BASE + "/guides/", BASE + "/privacy-policy/", BASE + "/terms/"
]
for url in required_urls:
    if url not in existing_urls:
        url_node = ET.SubElement(sitemap_root, ns + "url")
        loc_node = ET.SubElement(url_node, ns + "loc")
        loc_node.text = url
sitemap_tree.write(sitemap_path, encoding="utf-8", xml_declaration=True)

# Move the three already-generated tool links into the same primary card grid as the original tools.
# Keep links in the HTML and make search/filter work across all 13 tools.
home = dist / "index.html"
html = home.read_text(encoding="utf-8")
html = re.sub(r"\b10\s+tools\s+(available|found)\b", lambda m: "13 tools " + m.group(1), html, count=1, flags=re.I)
integration = r"""
<script id="kaamki-v14-home-integration">
document.addEventListener("DOMContentLoaded", function(){
(function(){
  const categories = {
    'age-calculator':'calculators','percentage-calculator':'calculators',
    'time-duration-calculator':'calculators',
    'image-to-pdf':'image-pdf','image-compressor':'image-pdf',
    'photo-size-reducer':'india-forms','signature-resizer':'india-forms',
    'passport-photo-crop':'india-forms','jpg-png-converter':'image-pdf',
    'aspect-ratio-calculator':'image-pdf',
    'word-counter':'everyday','qr-code-generator':'everyday','json-formatter':'everyday'
  };
  const slugs = Object.keys(categories);
  const isToolLink = a => slugs.some(s => (a.getAttribute('href') || '').replace(/\/+$/,'').endsWith('/'+s));
  const allLinks = () => Array.from(document.querySelectorAll('a[href]')).filter(a => isToolLink(a) && !a.closest('nav[aria-label="All KaamKi tools"]'));
  const links = allLinks();
  const primary = links.find(a => (a.getAttribute('href') || '').includes('/age-calculator/'));
  if (!primary) return;

  const popularSlugs = ['age-calculator','percentage-calculator','image-to-pdf','image-compressor','word-counter','qr-code-generator'];
  const isPopularCard = el => {
    const candidates = [el, ...Array.from(el.querySelectorAll ? el.querySelectorAll('a[href]') : [])];
    return candidates.some(a => a.matches && a.matches('a[href]') &&
      popularSlugs.some(s => (a.getAttribute('href') || '').replace(/\/+$/,'').endsWith('/'+s)));
  };
  let primaryGrid = null;
  let fallbackGrid = null;
  for (let node = primary.parentElement; node; node = node.parentElement) {
    const descendants = Array.from(node.querySelectorAll('a[href]')).filter(a =>
      popularSlugs.some(s => (a.getAttribute('href') || '').replace(/\/+$/,'').endsWith('/'+s))
    ).length;
    const directCards = Array.from(node.children).filter(isPopularCard).length;
    if (directCards >= 6) { primaryGrid = node; break; }
    if (!fallbackGrid && descendants >= 6) fallbackGrid = node;
  }
  if (!primaryGrid) primaryGrid = fallbackGrid;
  if (!primaryGrid) return;

  const newSlugs = ['time-duration-calculator','aspect-ratio-calculator','json-formatter'];
  const newLinks = newSlugs.map(s => links.find(a => (a.getAttribute('href') || '').replace(/\/+$/,'').endsWith('/'+s))).filter(Boolean);
  const sourceSection = newLinks.length ? newLinks[0].closest('section') : null;
  if (newLinks.length) {
    const ancestors = [];
    for (let node = newLinks[0].parentElement; node; node = node.parentElement) ancestors.push(node);
    const sourceGrid = ancestors.find(node => newLinks.every(a => node.contains(a)));
    if (sourceGrid && sourceGrid !== primaryGrid) {
      newLinks.forEach(a => {
        let shell = a;
        while (shell.parentElement && shell.parentElement !== sourceGrid) shell = shell.parentElement;
        if (shell.parentElement === sourceGrid) primaryGrid.appendChild(shell);
      });
    }
    newLinks.forEach(a => {
      const slug = newSlugs.find(s => (a.getAttribute('href') || '').replace(/\/+$/,'').endsWith('/'+s));
      a.classList.add('kaamki-v14-tool-card');
      a.dataset.kaamkiTool = slug;
      a.dataset.category = categories[slug];
      a.dataset.searchText = (a.textContent + ' ' + slug).toLowerCase();
    });
    if (sourceSection && sourceSection !== primaryGrid.closest('section') &&
        !sourceSection.querySelector('a[href]')) sourceSection.remove();
  }

  const all = allLinks();
  all.forEach(a => {
    const slug = slugs.find(s => (a.getAttribute('href') || '').replace(/\/+$/,'').endsWith('/'+s));
    a.dataset.kaamkiTool = slug;
    a.dataset.category = categories[slug];
    a.dataset.searchText = (a.textContent + ' ' + slug).toLowerCase();
  });
  const style = document.createElement('style');
  style.textContent = '.kaamki-v14-tool-card{display:flex!important;flex-direction:column;gap:9px;min-height:180px;padding:18px;border:1px solid #dce5f5;border-radius:16px;background:#fff;color:#172b52;text-decoration:none;box-shadow:0 6px 20px #183b710d}.kaamki-v14-tool-card strong{font-size:16px}.kaamki-v14-tool-card:hover{border-color:#9bb8f5;transform:translateY(-2px)}';
  document.head.appendChild(style);

  const search = document.querySelector('input[placeholder*="Search tools"],input[aria-label*="Search tools"],input[type="search"]');
  const empty = Array.from(document.querySelectorAll('body *')).find(el =>
    el.children.length === 0 && /No tools found\. Try a different search\./i.test(el.textContent || '')
  );
  let category = 'all';
  const count = Array.from(document.querySelectorAll('body *')).find(el =>
    el.children.length === 0 && /\b\d+\s+tools\s+(?:available|found)\b/i.test(el.textContent || '')
  );
  function apply(){
    const q = (search && search.value || '').trim().toLowerCase();
    let visible = 0;
    all.forEach(a => {
      const show = (category === 'all' || a.dataset.category === category) &&
        (!q || (a.dataset.searchText || '').includes(q));
      a.hidden = !show;
      if (show) visible++;
    });
    if (empty) empty.hidden = visible > 0;
    if (count) count.textContent = visible + ' tools found';
  }
  if (search) search.addEventListener('input', apply);
  document.querySelectorAll('button').forEach(b => {
    const label = (b.textContent || '').trim().toLowerCase();
    const map = {'all tools':'all','calculators':'calculators','image & pdf':'image-pdf','everyday tools':'everyday','india forms':'india-forms'};
    if (map[label]) b.addEventListener('click', () => { category = map[label]; apply(); });
  });
  apply();
})();
});
</script>
"""
if 'id="kaamki-v14-home-integration"' not in html:
    html = re.sub(r"</body\s*>", lambda _: integration + "\n</body>", html, count=1, flags=re.I)
home.write_text(html, encoding="utf-8")

# Extend the guide hub with crawlable links and useful summaries.
guides=dist/"guides"/"index.html"
if guides.exists():
    gh=guides.read_text(encoding="utf-8")
    extra=''.join(f'<li><a href="/{s}/">{t["name"]}</a><small>{t["description"]}</small></li>' for s,t in TOOLS.items())
    gh=gh.replace('</ul>',extra+'</ul>')
    guides.write_text(gh,encoding="utf-8")

# Keep XML sitemap aligned with actual published pages; preserve existing entries and add new tools.
sm=dist/"sitemap.xml"
urls=[]
if sm.exists():
    urls=re.findall(r'<loc>(.*?)</loc>',sm.read_text(encoding="utf-8"))
for slug in TOOLS:
    u=f"{BASE}/{slug}/"
    if u not in urls: urls.append(u)
xml='<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'+''.join(f'  <url><loc>{u}</loc></url>\n' for u in urls)+'</urlset>\n'
sm.write_text(xml,encoding="utf-8")
print("KaamKi V11 add-ons generated: 3 tools, homepage links, guides and sitemap.")
