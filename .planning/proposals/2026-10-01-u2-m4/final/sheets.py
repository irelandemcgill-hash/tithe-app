#!/usr/bin/env python3
"""U2/M4 pictures for the founder: the board frame, then the app captures, one page per state; a PDF of all."""
import os, sys, csv
from PIL import Image, ImageDraw, ImageFont
BOARD = os.path.expanduser("~/Tithe-staged-u2m4/design_handoff_tithe_launch/screenshots")
CAPS, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
GROUND, INK, DIM, MARK = (34, 22, 12), (245, 241, 234), (176, 168, 158), (150, 190, 230)
H, PAD = 1100, 50
meta = {}
for row in csv.reader(open(os.path.join(CAPS, "..", "manifest.tsv")), delimiter="\t"):
    if len(row) >= 4 and row[0] != "name": meta[row[0]] = row[1:4]
def font(s, b=False): return ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", s, index=1 if b else 0)
def fit(p):
    im = Image.open(p).convert("RGB"); return im.resize((int(im.width * H / im.height), H), Image.LANCZOS)
PAGES = [
 ("U2  Shield paused", "P-149 to P-151; Open Settings; End now ends the hour with nothing charged and no strike (addendum 51)", "universal/U2 Active Screen Time revoked.png", ["U2", "SE U2", "iOS18 U2", "iOS17 U2"]),
 ("U2  App count forms", "P-171 (one app) and P-172 (no count), PROPOSED", "universal/U2 Active Screen Time revoked.png", ["U2 one app", "U2 no count"]),
 ("E7  Earn back after iOS ends the app (M4)", "Restored through a real reconcile(); progress catches up at the next 30 s read. No goal readable: the FINAL unreadable line", "session/E7 Earn back.png", ["E7 restored", "E7 no goal readable"]),
 ("E8c  Restored past the end (M4)", "Decided once, after Health can be read; the marker is gone after launch", "session/E8c Passed.png", ["E8 restored past end"]),
 ("B4  The gift sheet (P-165)", "\"Give $25 to American Red Cross.\" with no deadline the app never enforced", "session/B4 Fulfil Philanthropy.png", ["B4 Philanthropy"]),
]
pages=[]; missing=[]
for i,(t,n,b,names) in enumerate(PAGES):
    tiles=[(fit(os.path.join(BOARD,b)),"Board",os.path.basename(b)[:-4])]
    for nm in names:
        p=os.path.join(CAPS,nm+".png")
        if not os.path.exists(p): missing.append(nm); continue
        dev,ios,route=meta.get(nm,["?","?","?"]); tiles.append((fit(p),"App: "+nm,f"{dev} · iOS {ios} · {route}"))
    W=PAD+sum(x[0].width+PAD for x in tiles)
    pg=Image.new("RGB",(max(W,1400),H+330),GROUND); d=ImageDraw.Draw(pg)
    d.text((PAD,30),t,font=font(46,True),fill=INK); d.text((PAD,92),n,font=font(26),fill=DIM)
    d.text((PAD,130),"App captures: simulator · Debug · dark · text size 100% · fixture data",font=font(22),fill=MARK)
    x=PAD
    for im,a,c in tiles:
        pg.paste(im,(x,190)); d.text((x,190+H+16),a,font=font(24,True),fill=INK); d.text((x,190+H+50),c,font=font(20),fill=DIM); x+=im.width+PAD
    pages.append(pg)
pages[0].save(os.path.join(OUT,"u2-m4-pictures.pdf"),save_all=True,append_images=pages[1:],resolution=150)
print(len(pages),"pages; missing:",missing)
