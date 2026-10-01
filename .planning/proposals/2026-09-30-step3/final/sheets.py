#!/usr/bin/env python3
"""Step 3 pictures for the founder: the board frame, then the app captures, one page per state; a PDF of all.
Usage: sheets.py <app captures dir with manifest.tsv> <out dir>
manifest.tsv columns: name<TAB>device<TAB>ios<TAB>route (live cover | fixture route)
"""
import os, sys, csv
from PIL import Image, ImageDraw, ImageFont

BOARD = os.path.expanduser("~/Tithe-staged-step3a/design_handoff_tithe_launch/screenshots")
CAPS, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
GROUND, INK, DIM, MARK = (34, 22, 12), (245, 241, 234), (176, 168, 158), (150, 190, 230)
H, PAD = 1100, 50
COMMON = "Debug · dark · text size 100% · fixture data"

meta = {}
with open(os.path.join(CAPS, "manifest.tsv")) as f:
    for row in csv.reader(f, delimiter="\t"):
        if len(row) >= 4 and row[0] != "name":
            meta[row[0]] = row[1:4]


def font(size, bold=False):
    return ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", size, index=1 if bold else 0)


def fit(path):
    im = Image.open(path).convert("RGB")
    r = H / im.height
    return im.resize((int(im.width * r), H), Image.LANCZOS)


# (title, note, board file relative to screenshots/ or None, [capture names])
PAGES = [
    ("S1  Terms", "Board layout; Starts Now; tappable Ends; the destination line Medium 16 (R1)", "session/S1 Terms.png", ["S1 Future", "S1 Fitness", "S1 last selection"]),
    ("S1h  Health", "The session variant of the permissions screen; P-119, P-120", "session/S1h Health.png", ["S1h Health"]),
    ("S2  Where it redirects", "P-121; select and return; savings off opens S2 first (to confirm)", "session/S2 Where it redirects.png", ["S2", "S2 savings off"]),
    ("S3  Review", "The refusal line at 16 without \"due\": P-124a PROPOSED (addendum 48)", "session/S3 Review.png", ["S3 Future", "S3 Fitness", "S3 refused"]),
    ("S5  Shield", "End early on every phone: the photo gives way on short phones; text capped at 100% on every cover (T1, T11)", "session/S5 Shield.png", ["S5 Future", "S5 Fitness", "S5 12h 30m", "S5 iPhone SE", "S5 iPhone SE AX5"]),
    ("U3  Offline on the shield", "P-152 at the foot of the column, above End early (kept)", "universal/U3 Active offline.png", ["U3 S5 offline"]),
    ("S6  Reclaimed", "Photo; the mark above the headline; quiet Done", "session/S6 Reclaimed.png", ["S6"]),
    ("E1  Gate 1", "The tiles project the figure shown (addendum 48); hidden under 2 minutes (R2)", "session/E1 Gate 1.png", ["E1"]),
    ("E2  Gate 2", "", "session/E2 Gate 2.png", ["E2"]),
    ("E3  Gate 3", "The destination by the resolver; P-126, P-127", "session/E3 Gate 3 Future.png", ["E3 Future", "E3 Philanthropy"]),
    ("E4  The claim", "Calls the existing settle; P-128, P-129; no back chevron", "session/E4 Future.png", ["E4 Future", "E4 Philanthropy"]),
    ("U7  Offline on the claim", "No queue: one line; \"I've made the transfer\" hidden while offline (her ruling)", "universal/U7 Transfer pending offline.png", ["U7 E4 offline"]),
    ("E5  Gift not completed", "Replaces the shipped fallback; started after the cover closes", "session/E5 Gift not completed.png", ["E5"]),
    ("E6  Fitness decision", "Per day carries its unit: \"750 steps a day\" (her ruling 5)", "session/E6 Fitness decision.png", ["E6", "E6 compound", "E6 discharged"]),
    ("E7  Earn back", "Each goal's track under its own line (addendum 48)", "session/E7 Earn back.png", ["E7", "E7 compound"]),
    ("E8  Carried", "", "session/E8 Carried.png", ["E8", "E8 compound"]),
    ("E8b  Settled", "Nothing carried: discharged, no goal, Health unverified (to confirm)", "session/E8b Settled.png", ["E8b", "E8b no figure"]),
    ("E8c  Passed", "", "session/E8c Passed.png", ["E8c"]),
    ("E9  Shield alert", "P-140; and the Health form for an unreadable Health reading (P-163, P-164 PROPOSED; her ruling 2)", "session/E9 Shield alert.png", ["E9", "E9 Health"]),
    ("B4  The transfer sheet", "Secondary lines at 16 (R1). Philanthropy's \"within 7 days\" waits on her word (FD-129(c))", "session/B4 Fulfil linked.png", ["B4 linked", "B4 not linked", "B4 Philanthropy", "B4 Checking"]),
    ("B7  Ledger", "Bare rows; opacity tiers; the unreadable arm with Try again; P-145, P-146", "session/B7 Ledger.png", ["B7", "B7 empty", "B7 unreadable"]),
    ("Covers on iOS 18.6", "The shield, exit chain, claim and earn-back covers and the transfer sheet", None, ["iOS18 S5", "iOS18 E1", "iOS18 E4", "iOS18 E7", "iOS18 B4 (linked)"]),
    ("Covers on iOS 17.5", "The same five surfaces", None, ["iOS17 S5", "iOS17 E1", "iOS17 E4", "iOS17 E7", "iOS17 B4 (linked)"]),
]

pages, missing = [], []
for i, (title, note, board, names) in enumerate(PAGES):
    tiles = []
    if board:
        tiles.append((fit(os.path.join(BOARD, board)), "Board", os.path.basename(board)[:-4]))
    for n in names:
        p = os.path.join(CAPS, n + ".png")
        if not os.path.exists(p):
            missing.append(n); continue
        dev, ios, route = meta.get(n, ["?", "?", "?"])
        tiles.append((fit(p), f"App: {n}", f"{dev} · iOS {ios} · {route}"))
    W = PAD + sum(t[0].width + PAD for t in tiles)
    page = Image.new("RGB", (max(W, 1400), H + 330), GROUND)
    d = ImageDraw.Draw(page)
    d.text((PAD, 30), title, font=font(46, True), fill=INK)
    d.text((PAD, 92), note, font=font(26), fill=DIM)
    d.text((PAD, 130), "App captures: simulator · " + COMMON, font=font(22), fill=MARK)
    x = PAD
    for im, a, b in tiles:
        page.paste(im, (x, 190))
        d.text((x, 190 + H + 16), a, font=font(24, True), fill=INK)
        d.text((x, 190 + H + 50), b, font=font(20), fill=DIM)
        x += im.width + PAD
    fn = os.path.join(OUT, f"{i:02d} {title.split('  ')[0]}.png")
    page.save(fn)
    pages.append(page)
pages[0].save(os.path.join(OUT, "step3-pictures.pdf"), save_all=True, append_images=pages[1:], resolution=150)
print(f"{len(pages)} pages; missing: {missing}")
