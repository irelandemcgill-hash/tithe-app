#!/usr/bin/env python3
"""Import the handoff's member photographs into the asset catalog (plan 2026-09-28-step2).

user-map.json is keyed by slot; each entry is {"p": "assets/photos/user-<slot>.webp", "view": {...}}.
"p" is a path relative to the boards folder, so only its file name is used against the photos folder.
"view" is the board editor's pan/zoom for its own frame and is not applied here.
"""
import json, pathlib
from PIL import Image
ROOT = pathlib.Path(__file__).resolve().parents[1]
SRC = ROOT / "design_handoff_tithe_launch/boards/assets/photos"
MAP = json.loads((SRC / "user-map.json").read_text())
SLOTS = ["h2", "h2b", "h3", "h4", "h5", "h6", "h7", "h8", "h9", "h10", "h11c", "h11f", "h12"]
for slot in SLOTS:
    src = SRC / pathlib.Path(MAP[slot]["p"]).name
    im = Image.open(src).convert("RGB")
    out = ROOT / f"Tithe/Assets.xcassets/homePhoto-{slot}.imageset"
    out.mkdir(exist_ok=True)
    im.save(out / f"homePhoto-{slot}.png", optimize=True)
    (out / "Contents.json").write_text(json.dumps({
        "images": [
            {"filename": f"homePhoto-{slot}.png", "idiom": "universal", "scale": "1x"},
            {"idiom": "universal", "scale": "2x"},
            {"idiom": "universal", "scale": "3x"},
        ],
        "info": {"author": "xcode", "version": 1},
    }, indent=2) + "\n")
    (out / "SOURCE.md").write_text(
        f"{src.relative_to(ROOT)} {im.size[0]}x{im.size[1]} (board resolution; originals awaited from the founder)\n")
    print(slot, im.size)
