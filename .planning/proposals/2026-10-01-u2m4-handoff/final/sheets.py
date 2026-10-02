#!/usr/bin/env python3
"""U2/M4 handoff pictures for the founder: her written spec line, the board frame where one exists, then the
app captures, one page per state group; a PDF of all. The board PNGs are older than her text (her handoff of
2026-10-01 post-dates them), so each page carries her line and the board is for the frame only.
Usage: sheets.py app/ sheets/"""
import os, sys, csv, textwrap
from PIL import Image, ImageDraw, ImageFont
BOARD = os.path.expanduser("~/Tithe-staged-u2m4/design_handoff_tithe_launch/screenshots")
CAPS, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
GROUND, INK, DIM, MARK, PROPOSED = (34, 22, 12), (245, 241, 234), (176, 168, 158), (150, 190, 230), (230, 170, 120)
H, PAD, HEAD = 1100, 50, 330
meta = {}
for row in csv.reader(open(os.path.join(CAPS, "..", "manifest.tsv")), delimiter="\t"):
    if len(row) >= 4 and row[0] != "name": meta[row[0]] = row[1:4]
def font(s, b=False): return ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", s, index=1 if b else 0)
def fit(p):
    im = Image.open(p).convert("RGB"); return im.resize((int(im.width * H / im.height), H), Image.LANCZOS)

HER = "Her words: "
# (title, her written spec line, note for the founder, board frame or None, [captures], [(label, PROPOSED/held mark)])
PAGES = [
 ("U2  Shield paused, iPhone 17",
  HER + "\"paused\" (P-173) under 96px \"1h 27m\"; \"Screen Time access was turned off, so the 14 apps are open.\"; one app: \"so Instagram is open.\"; count unknown: \"so your apps are open.\" (P-172); \"Turn access back on and the shield resumes.\"; \"If you end now, nothing moves.\" (P-174); button \"Open Screen Time settings\" (P-180); \"End now\".",
  "P-173, P-174: FINAL. P-172: the count-unknown form, live. One app draws P-172 until P-175 is released (held, spike). The button reads \"Open Settings\" until P-180 is released (held).",
  "universal/U2 Active Screen Time revoked.png", ["U2 14 apps", "U2 one app", "U2 no count"]),
 ("U2  Shield paused, iPhone SE",
  HER + "the same frame at 667pt: time, \"paused\", three lines, the pill, \"End now\", all above the fold.",
  "Same strings as the iPhone 17 page.",
  None, ["SE U2 14 apps", "SE U2 one app", "SE U2 no count"]),
 ("E7  Earn back: reading, then counting, iPhone 17",
  HER + "restored before the first read: no figure, no bar; \"Reading your steps.\" at 44px Bold in the hero slot (P-176); \"Apps stay shielded until 8,000 steps, or until 12:25 PM.\" stays; \"Carry it forward instead\" stays.",
  "P-176: FINAL. Counting is the board's E7, unchanged (the figure group is its header and focus lead).",
  "session/E7 Earn back.png", ["E7 reading", "E7 counting"]),
 ("E7  Earn back: no goal, and the 60 s timeout with a goal on record, iPhone 17",
  HER + "\"Nothing is lost.\" 44px Bold; \"It just can't be shown yet.\" 19px; \"Apple Health couldn't be read.\" (P-163); \"Apps stay shielded until 5:30 PM.\"; no \"Carry it forward instead\" (no readable gap to carry); quiet action \"Open Health settings\" (P-181).",
  "P-182 \"Apps stay shielded until %@.\" is PROPOSED (addendum 57), hers to strike. P-181 is HELD: the action reads \"Open Settings\". Controller rulings, hers to reverse: with a goal on record (the 60 s timeout) the frame draws P-137 in place of P-182 and keeps the carry link.",
  None, ["E7 no goal", "E7 timeout with a goal on record"]),
 ("E7  Earn back, iPhone SE",
  HER + "the E7 frames at 667pt. The photograph gives way on a short phone so the timeout frame's \"Open Settings\" stays above the fold.",
  "Reading, counting, no goal (P-182 PROPOSED), timeout with a goal on record (P-137, carry link).",
  None, ["SE E7 reading", "SE E7 counting", "SE E7 no goal", "SE E7 timeout with a goal on record"]),
 ("E8c  Restored past the end, iPhone 17",
  HER + "hero: the delivered steps at 96px Bold with \"of 8,000 steps delivered\"; a 6px bar, cream 45% on cream 15%, never red or green; \"The time passed.\" / \"It stays on the record.\" / \"Your apps are open.\" (P-177) at 19px, 8px gap; \"Done\", a filled pill at cream 8%.",
  "P-177: FINAL (true in code). The compound page is derived (R-E8c-1), hers to confirm: a further goal still short is a line over its own bar.",
  "session/E8c Passed.png", ["E8c single goal", "E8c compound"]),
 ("E8c  Restored past the end, iPhone SE",
  HER + "the same frame at 667pt.",
  "Single goal, and the derived compound form.",
  None, ["SE E8c single goal", "SE E8c compound"]),
]
def wrap(d, text, f, width):
    words, lines, cur = text.split(), [], ""
    for w in words:
        t = (cur + " " + w).strip()
        if d.textlength(t, font=f) <= width: cur = t
        else: lines.append(cur); cur = w
    if cur: lines.append(cur)
    return lines
pages=[]; missing=[]
for t, spec, note, board, names in PAGES:
    tiles=[]
    if board and os.path.exists(os.path.join(BOARD, board)):
        tiles.append((fit(os.path.join(BOARD, board)), "Board (older than her text)", os.path.basename(board)[:-4]))
    for nm in names:
        p=os.path.join(CAPS,nm+".png")
        if not os.path.exists(p): missing.append(nm); continue
        dev,ios,route=meta.get(nm,["?","?","?"]); tiles.append((fit(p),"App: "+nm,f"{dev.split(' (')[0]} · iOS {ios} · {route}"))
    W=max(PAD+sum(x[0].width+PAD for x in tiles), 1800)
    pg=Image.new("RGB",(W,H+HEAD+120),GROUND); d=ImageDraw.Draw(pg)
    d.text((PAD,30),t,font=font(46,True),fill=INK)
    y=96
    for ln in wrap(d, spec, font(24), W-2*PAD): d.text((PAD,y),ln,font=font(24),fill=INK); y+=32
    y+=6
    for ln in wrap(d, note, font(22), W-2*PAD): d.text((PAD,y),ln,font=font(22),fill=PROPOSED if "PROPOSED" in note else DIM); y+=30
    d.text((PAD,y+4),"App captures: simulator · Debug · dark · text size 100% · fixture data",font=font(20),fill=MARK)
    x=PAD
    for im,a,c in tiles:
        pg.paste(im,(x,HEAD)); d.text((x,HEAD+H+16),a,font=font(24,True),fill=INK); d.text((x,HEAD+H+50),c,font=font(20),fill=DIM); x+=im.width+PAD
    pages.append(pg)
pages[0].save(os.path.join(OUT,"u2m4-handoff-pictures.pdf"),save_all=True,append_images=pages[1:],resolution=150)
print(len(pages),"pages; missing:",missing)
