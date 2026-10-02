#!/usr/bin/env python3
"""Philanthropy coming soon pictures for the founder: BEFORE and AFTER side by side, one page per surface; a PDF of all.
Usage: sheets.py <final/app dir> <output dir>   (reads ../manifest.tsv beside the captures)"""
import os, sys, csv
from PIL import Image, ImageDraw, ImageFont
CAPS, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
GROUND, INK, DIM, MARK, WARN = (34, 22, 12), (245, 241, 234), (176, 168, 158), (150, 190, 230), (230, 190, 120)
H, PAD = 1100, 50
def font(s, b=False): return ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", s, index=1 if b else 0)
def fit(p):
    im = Image.open(p).convert("RGB"); return im.resize((int(im.width * H / im.height), H), Image.LANCZOS)
meta = {}
for row in csv.reader(open(os.path.join(CAPS, "..", "manifest.tsv")), delimiter="\t"):
    if len(row) >= 4 and row[0] != "name": meta[(row[0], row[1])] = row[2:4]
NOTES = {
 "Settings switcher": "no route in the pre-change code: -titheSeedMethodSwitcher is a T9 addition (the lane build draws Home)",
 "Settings switcher holding cause": "no route in the pre-change code: -titheSeedMethodSwitcher is a T9 addition (the lane build draws Home)",
 "S2 holding cause": "no route in the pre-change code: -titheSeedMethod after -titheSeedSession is a T9 addition (the lane build draws S2 as for Future)",
}
# name, title, what to look for
PAGES = [
 ("10 fork", "10  What do you value (Fork), savings on", "Future and Fitness live. Philanthropy: \"Coming soon\" (P-183, PROPOSED), name dimmed, not a button"),
 ("10 fork Fitness chosen", "10  Fork, Fitness chosen", "A selected live cell beside the Coming soon cell; Continue live"),
 ("10 fork holding cause", "10  Fork, a device that holds Philanthropy", "BEFORE: Philanthropy marked and Continue live. AFTER: nothing marked, Continue dead"),
 ("10 fork savings off", "10  Fork, savings off", "Fitness alone live; Philanthropy \"Coming soon\" (P-183, PROPOSED)"),
 ("S2", "S2  Where it redirects, savings on", "Future current; Philanthropy panel dimmed, \"Coming soon\" (P-183, PROPOSED)"),
 ("S2 holding cause", "S2  Where it redirects, a device that holds Philanthropy", "AFTER: nothing current, no live Philanthropy"),
 ("S2 savings off", "S2  Where it redirects, savings off", "Fitness live; Philanthropy panel dimmed, \"Coming soon\" (P-183, PROPOSED)"),
 ("Settings switcher", "Settings  Your method, Future stored, savings on", "Future preselected (CHOSEN), Save enabled; Philanthropy \"Coming soon\" is hidden behind the Save pill (unscrolled)"),
 ("Settings switcher holding cause", "Settings  Your method, cause stored", "Nothing preselected, Save disabled; Philanthropy \"Coming soon\" shows through the dimmed Save pill"),
]
def placeholder(text):
    w = int(H * 1206 / 2622)
    im = Image.new("RGB", (w, H), (52, 38, 28)); d = ImageDraw.Draw(im)
    d.text((24, 40), "NOT CAPTURED", font=font(30, True), fill=WARN)
    words, line, y = text.split(), "", 100
    for wd in words:
        if d.textlength(line + " " + wd, font=font(22)) > w - 48: d.text((24, y), line, font=font(22), fill=INK); y += 34; line = wd
        else: line = (line + " " + wd).strip()
    d.text((24, y), line, font=font(22), fill=INK)
    return im
pages = []
for name, title, note in PAGES:
    tiles = []
    for label in ("before", "after"):
        p = os.path.join(CAPS, f"{name} ({label}).png")
        tag = label.upper()
        if label == "after" and "P-183" in note or label == "after" and name.startswith("Settings"): tag = "AFTER  (P-183 PROPOSED)"
        if os.path.exists(p):
            dev, route = meta.get((name, label), ["?", "?"])
            tiles.append((fit(p), tag, "iPhone 17 sim | iOS 26.2 | " + ("lane build, base" if label == "before" else "branch head 54d4846b")))
        else:
            tiles.append((placeholder(NOTES.get(name, "not captured")), tag, "not captured"))
    W = PAD + sum(t[0].width + PAD for t in tiles)
    pg = Image.new("RGB", (max(W, 1400), H + 330), GROUND); d = ImageDraw.Draw(pg)
    d.text((PAD, 30), title, font=font(46, True), fill=INK); d.text((PAD, 92), note, font=font(24), fill=DIM)
    d.text((PAD, 130), "Simulator | Debug | dark | text size 100% | fixture data | P-183 \"Coming soon\" is PROPOSED, not yet approved", font=font(22), fill=MARK)
    x = PAD
    for im, a, c in tiles:
        pg.paste(im, (x, 190)); d.text((x, 190 + H + 16), a, font=font(26, True), fill=INK); d.text((x, 190 + H + 52), c[:70], font=font(20), fill=DIM); x += im.width + PAD
    pages.append(pg)
pages[0].save(os.path.join(OUT, "philanthropy-coming-soon-pictures.pdf"), save_all=True, append_images=pages[1:], resolution=150)
print(len(pages), "pages")
