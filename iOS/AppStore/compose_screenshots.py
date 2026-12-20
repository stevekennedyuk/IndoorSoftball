#!/usr/bin/env python3
"""App Store screenshots from real simulator captures.

1. AppStore/capture_screenshots.sh   -> AppStore/captures/*.png (real app screens)
2. python3 AppStore/compose_screenshots.py
   -> AppStore/screenshots/ : headline + device frame at every App Store size,
      raw Apple Watch screens, the 1024 icon, and a labelled zip.

Layout, colours and fonts come from make_screenshots.py (marketing / device_frame).
"""
import glob
import os
import zipfile

from PIL import Image

import make_screenshots as ms

HERE = ms.HERE
CAP = os.path.join(HERE, "captures")
OUT = ms.OUT

IPHONE = [
    ("1_scoring", "live", "Big buttons. Every point.",
     "+1  ·  −1  ·  Home Run  ·  Out by Catcher  –  live tallies"),
    ("2_timeup", "timeup", "Timed half innings.",
     "Clock stops at 0:00 – finish scoring, then start the next half"),
    ("3_result", "final", "Every inning, tallied.",
     "Plus and minus per half · end-of-inning scores · winner"),
    ("4_outdoor", "outdoor", "Indoor or outdoor.",
     "Outdoor scoring: +1 per run, home runs with 1–3 on base"),
    ("5_newgame", "newgame", "Set up in seconds.",
     "Team names, venue, innings and time per half"),
    ("6_history", "history", "Every game kept.",
     "Results history · share the score sheet"),
]
IPAD = [
    ("1_scoring", "live", "Built for the scorer's table.", "Big clock · big buttons · live line score"),
    ("2_result", "final", "Every inning, tallied.", "Plus and minus per half · end-of-inning scores · winner"),
    ("3_history", "history", "Every game kept.", "Results history · share the score sheet"),
]
DUO = IPHONE[:3]
WATCH = [("1_scoring", "live"), ("2_timeup", "timeup"), ("3_result", "final")]

IPHONE_SIZES = [(1320, 2868, "iphone69"), (1242, 2688, "iphone65"), (1206, 2622, "iphone63"),
                (1179, 2556, "iphone61"), (886, 1920, "iphone_preview")]


def capture(name):
    path = os.path.join(CAP, name + ".png")
    if not os.path.exists(path):
        raise SystemExit(f"missing capture {path} – run capture_screenshots.sh first")
    return Image.open(path).convert("RGB")


def drawer(im):
    def draw(s):
        s.img.paste(im.resize(s.img.size, Image.LANCZOS), (0, 0))
    return draw


def logical(im, scale):
    return (im.width / scale, im.height / scale)


def main():
    os.makedirs(OUT, exist_ok=True)
    for pat in ("iphone*", "ipad*", "duo_*", "watch_*", "appstore_icon*", "*.zip"):
        for f in glob.glob(os.path.join(OUT, pat)):
            os.remove(f)
    made = []
    for W, H, tag in IPHONE_SIZES:
        for key, cap, hl, sub in IPHONE:
            im = capture("iphone_" + cap)
            made.append(ms.marketing(W, H, hl, sub, drawer(im), logical(im, 3), f"{tag}_{key}_{W}x{H}.png"))
    for key, cap, hl, sub in IPAD:
        im = capture("ipad_" + cap)
        made.append(ms.marketing(2064, 2752, hl, sub, drawer(im), logical(im, 2),
                                 f"ipad13_{key}_2064x2752.png", kind="pad"))
    for tag, W, H, kind in (("duo_inner", 2007, 2853, "duo_inner"), ("duo_outer", 1398, 2034, "duo_outer")):
        for key, cap, hl, sub in DUO:
            im = capture(f"{tag}_{cap}")
            made.append(ms.marketing(W, H, hl, sub, drawer(im), logical(im, 3),
                                     f"{tag}_{key}_{W}x{H}.png", kind=kind))
    for key, cap in WATCH:  # watch screenshots are the bare screen
        im = capture("watch_" + cap).resize((422, 514), Image.LANCZOS)
        n = f"watch_{key}_422x514.png"
        im.save(os.path.join(OUT, n))
        made.append(n)
    made.append(ms.make_icon())

    groups = {
        "iphone69": "iPhone 6.9in (1320x2868)", "iphone65": "iPhone 6.5in (1242x2688)",
        "iphone63": "iPhone 6.3in (1206x2622)", "iphone61": "iPhone 6.1in (1179x2556)",
        "iphone_preview": "iPhone preview poster (886x1920)", "ipad13": "iPad 13in (2064x2752)",
        "duo_inner": "iPhone Duo inner (2007x2853)", "duo_outer": "iPhone Duo outer (1398x2034)",
        "watch": "Apple Watch Ultra (422x514)", "appstore_icon": "App icon (1024x1024)",
    }
    zpath = os.path.join(OUT, "IndoorSoftball-AppStore-Screenshots.zip")
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
        for n in made:
            prefix = max((p for p in groups if n.startswith(p)), key=len)
            z.write(os.path.join(OUT, n), f"{groups[prefix]}/{n}")
    for n in made:
        im = Image.open(os.path.join(OUT, n))
        assert im.mode == "RGB", n
        print(f"{n:45s} {im.size[0]}x{im.size[1]}")
    print(f"{len(made)} images -> {zpath}")


if __name__ == "__main__":
    main()
