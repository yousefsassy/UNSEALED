"""Label the PowerRoom mockup frames and build the comparison sheet (system Python: numpy + PIL).
  python assets/blender/scripts/kit_mockup_post.py [<out_dir>]
Rows V1b, V2, V3, V4; columns: Roblox Option D capture | Blender graybox mockup | Blender kit mockup.
Run after kit_mockup.py; it consumes <out>/frames/*.npy and deletes them.
"""

import json
import os
import shutil
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
OUT = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "docs", "screenshots", "M7_P3_kit_pilot", "mockup"))
D = os.path.join(ROOT, "docs", "screenshots", "M7_P3_powerroom_lighting_D", "play")
CAPS = {"V1b": "D_V1b_unpowered_noflash.jpg", "V2": "D_V2_junction_unpowered_noflash.jpg",
        "V3": "D_V3_breaker_unpowered_noflash.jpg", "V4": "D_V4_machinery_unpowered_noflash.jpg"}
REP = json.load(open(os.path.join(ROOT, "assets", "blender", "kit", "mockup_report.json"), encoding="utf-8"))
FONT = ImageFont.load_default(size=22)
SMALL = ImageFont.load_default(size=18)


def label(img, text, sub=""):
    d = ImageDraw.Draw(img)
    d.rectangle((0, 0, img.width, 34 if not sub else 58), fill=(0, 0, 0))
    d.text((10, 6), text, fill=(255, 210, 90), font=FONT)
    if sub:
        d.text((10, 34), sub, fill=(200, 200, 200), font=SMALL)
    return img


tiles = {}
for v, cap in CAPS.items():
    m = REP["views"][v]
    tiles[(v, "D")] = label(Image.open(os.path.join(D, cap)).convert("RGB"), f"{v}  ROBLOX capture, Option D (unpowered, no flashlight)",
                            f"mean luma {m['D_capture_mean_luma']}")
    for st in ("graybox", "kit"):
        img = Image.fromarray(np.load(os.path.join(OUT, "frames", f"{v}_{st}.npy")))
        img = label(img, f"{v}  BLENDER MOCKUP - not Roblox gameplay ({st})", f"mean luma {m[st]['mean_luma']}  (calibrated to the D capture)")
        img.save(os.path.join(OUT, f"MOCKUP_{v}_{st}.jpg"), quality=92)
        tiles[(v, st)] = img

W, H = 640, round(640 * 764 / 1475)
sheet = Image.new("RGB", (3 * W + 8, 4 * H + 6), (18, 18, 18))
for r, v in enumerate(CAPS):
    for c, k in enumerate(("D", "graybox", "kit")):
        sheet.paste(tiles[(v, k)].resize((W, H), Image.LANCZOS), (c * (W + 4), r * (H + 2)))
sheet.save(os.path.join(OUT, "SHEET_mockup_D_graybox_kit.jpg"), quality=90)
shutil.rmtree(os.path.join(OUT, "frames"))  # raw 8-bit buffers (about 27 MB); rerun kit_mockup.py to regenerate
print("[post] wrote", len(tiles) - 4, "frames and the sheet to", OUT)
