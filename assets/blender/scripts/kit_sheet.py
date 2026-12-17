"""Compose kit review contact sheets from kit_build.py view renders (system Python + Pillow).

  python assets/blender/scripts/kit_sheet.py <sheet_name> <asset> [<asset> ...] [--tile 300]
Rows = assets, columns = front, threequarter, side, back, top, wire. Output: docs/screenshots/M7_P3_kit_pilot/.
"""

import json
import os
import sys

from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
OUT = os.path.join(ROOT, "docs", "screenshots", "M7_P3_kit_pilot")
VIEWS = ["front", "threequarter", "side", "back", "top", "wire"]


def stats_for(asset):
    kit = os.path.join(ROOT, "assets", "blender", "kit")
    for f in os.listdir(kit):
        if f.startswith("stats_"):
            for a in json.load(open(os.path.join(kit, f))):
                if a["asset"] == asset:
                    return a
    return None


def main():
    args = sys.argv[1:]
    tile = 300
    if "--tile" in args:
        i = args.index("--tile")
        tile = int(args[i + 1])
        del args[i : i + 2]
    name, assets = args[0], args[1:]
    label_h = 22
    sheet = Image.new("RGB", (tile * len(VIEWS), (tile + label_h) * len(assets) + 26), (24, 22, 20))
    d = ImageDraw.Draw(sheet)
    d.text((6, 6), f"UNSEALED kit pilot - {name} - Blender review renders (EEVEE preview materials, not Roblox)", fill=(230, 220, 200))
    for r, asset in enumerate(assets):
        y = 26 + r * (tile + label_h)
        st = stats_for(asset)
        info = f"{asset}  tris {st['tris']}  size {st['size']}  meshes {st['meshes']}" if st else asset
        d.text((6, y + 5), info, fill=(210, 200, 180))
        for c, v in enumerate(VIEWS):
            p = os.path.join(OUT, "views", f"{asset}_{v}.png")
            if os.path.exists(p):
                sheet.paste(Image.open(p).convert("RGB").resize((tile, tile), Image.LANCZOS), (c * tile, y + label_h))
            d.text((c * tile + 6, y + label_h + 4), v, fill=(235, 225, 205))
    path = os.path.join(OUT, f"SHEET_{name}.jpg")
    sheet.save(path, quality=88)
    print(path, sheet.size)


if __name__ == "__main__":
    main()
