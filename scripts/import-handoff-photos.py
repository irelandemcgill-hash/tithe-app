#!/usr/bin/env python3
"""Import the handoff's member photographs into the asset catalog (plan 2026-09-28-step2).

user-map.json is keyed by slot; each entry is {"p": "assets/photos/user-<slot>.webp", "view": {...}}.
"p" is a path relative to the boards folder, so only its file name is used against the photos folder.
"view" is the board editor's pan/zoom for its own frame and is not applied here.

Step 3 (plan 2026-09-30-step3-session-loop, Task 1): the Session Loop board's slots import as
`sessionPhoto-<slot>`. Name slots on the command line to import only those
(`python3 scripts/import-handoff-photos.py s2a s5`); with no arguments every slot is imported.
"""
import json, pathlib, sys
from PIL import Image
ROOT = pathlib.Path(__file__).resolve().parents[1]
SRC = ROOT / "design_handoff_tithe_launch/boards/assets/photos"
MAP = json.loads((SRC / "user-map.json").read_text())
SLOTS = ["h2", "h2b", "h3", "h4", "h5", "h6", "h7", "h8", "h9", "h10", "h11c", "h11f", "h12"]
SESSION_SLOTS = ["s2a", "s2b", "s2c", "s5", "s6"]
PREFIX = {**{slot: "homePhoto" for slot in SLOTS}, **{slot: "sessionPhoto" for slot in SESSION_SLOTS}}
wanted = sys.argv[1:] or list(PREFIX)
for slot in wanted:
    name = f"{PREFIX[slot]}-{slot}"
    src = SRC / pathlib.Path(MAP[slot]["p"]).name
    im = Image.open(src).convert("RGB")
    out = ROOT / f"Tithe/Assets.xcassets/{name}.imageset"
    out.mkdir(exist_ok=True)
    im.save(out / f"{name}.png", optimize=True)
    (out / "Contents.json").write_text(json.dumps({
        "images": [
            {"filename": f"{name}.png", "idiom": "universal", "scale": "1x"},
            {"idiom": "universal", "scale": "2x"},
            {"idiom": "universal", "scale": "3x"},
        ],
        "info": {"author": "xcode", "version": 1},
    }, indent=2) + "\n")
    (out / "SOURCE.md").write_text(
        f"{src.relative_to(ROOT)} {im.size[0]}x{im.size[1]} (board resolution; originals awaited from the founder)\n")
    print(slot, im.size)
