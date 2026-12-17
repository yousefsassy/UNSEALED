"""Label the refined PowerRoom mockup frames and build the #068B review sheets (system Python: numpy + PIL).
  python assets/blender/scripts/kit_mockup_post.py [<out_dir>]
Sheets (run after kit_mockup.py; consumes <out>/frames/*.npy and deletes them):
  SHEET_previous_vs_refined.jpg  rows V1b, V2, V3, V4 (unpowered, no flashlight): #068 kit mockup | #068B refined kit mockup
  SHEET_conditions.jpg           powered and flashlight frames, next to the Roblox Option D capture where one exists
The #068 sheet builder (Roblox D | graybox | kit) is archived in assets/blender/archive/kit_v1_068/scripts/.
"""

import json
import os
import shutil
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
OUT = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "docs", "screenshots", "M7_P3_kit_refine", "mockup"))
PREV = os.path.join(ROOT, "docs", "screenshots", "M7_P3_kit_pilot", "mockup")
D = os.path.join(ROOT, "docs", "screenshots", "M7_P3_powerroom_lighting_D", "play")
REP = json.load(open(os.path.join(ROOT, "assets", "blender", "kit", "mockup_report_R2.json"), encoding="utf-8"))
FONT = ImageFont.load_default(size=22)
SMALL = ImageFont.load_default(size=18)
COND = {"unpowered": "unpowered, no flashlight", "powered": "powered, no flashlight", "flash": "unpowered, own flashlight"}
D_CAP = {("V1b", "powered"): "D_V1b_powered_noflash.jpg", ("V1b", "flash"): "D_V1b_unpowered_flash.jpg"}


def label(img, text, sub=""):
    d = ImageDraw.Draw(img)
    d.rectangle((0, 0, img.width, 34 if not sub else 58), fill=(0, 0, 0))
    d.text((10, 6), text, fill=(255, 210, 90), font=FONT)
    if sub:
        d.text((10, 34), sub, fill=(200, 200, 200), font=SMALL)
    return img


frames = {}
for f in sorted(os.listdir(os.path.join(OUT, "frames"))):
    if not f.endswith(".npy"):
        continue
    v, cond = f[:-4].split("_", 1)
    st = REP["views"][v][cond]
    img = label(Image.fromarray(np.load(os.path.join(OUT, "frames", f))),
                f"{v}  BLENDER MOCKUP - not Roblox gameplay (refined kit #068B, {COND[cond]})",
                f"mean luma {st['mean_luma']}  (#068 calibration reused: light scale 1.00, ambient 0.19)")
    img.save(os.path.join(OUT, f"MOCKUP_R2_{v}_{cond}.jpg"), quality=92)
    frames[(v, cond)] = img

W, H = 900, round(900 * 764 / 1475)


def sheet(rows, name):
    out = Image.new("RGB", (2 * W + 4, len(rows) * (H + 2)), (18, 18, 18))
    for r, (left, right) in enumerate(rows):
        for c, img in enumerate((left, right)):
            if img is not None:
                out.paste(img.resize((W, H), Image.LANCZOS), (c * (W + 4), r * (H + 2)))
    out.save(os.path.join(OUT, name), quality=90)


sheet([(Image.open(os.path.join(PREV, f"MOCKUP_{v}_kit.jpg")).convert("RGB"), frames[(v, "unpowered")]) for v in ("V1b", "V2", "V3", "V4")],
      "SHEET_previous_vs_refined.jpg")
rows = []
for v, cond in (("V1b", "powered"), ("V1b", "flash"), ("V2", "flash"), ("V3", "powered"), ("V3", "flash")):
    cap = D_CAP.get((v, cond))
    left = (label(Image.open(os.path.join(D, cap)).convert("RGB"), f"{v}  ROBLOX capture, Option D graybox ({COND[cond]})")
            if cap else None)
    rows.append((left, frames[(v, cond)]))
sheet(rows, "SHEET_conditions.jpg")
shutil.rmtree(os.path.join(OUT, "frames"))
print("[post] wrote", len(frames), "frames and 2 sheets to", OUT)
