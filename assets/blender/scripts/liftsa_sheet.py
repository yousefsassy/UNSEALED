"""Contact sheets of the #076B review renders (system Python + Pillow).

  python assets/blender/scripts/liftsa_sheet.py <out.jpg> <columns> <tile width> <view> [<view> ...]
"""

import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
VIEWS = os.path.join(ROOT, "docs", "screenshots", "M7_P3_liftsa_076B", "views")


def main():
    out, cols, w, names = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4:]
    ims = [Image.open(os.path.join(VIEWS, n + ".jpg")) for n in names]
    h = round(w * ims[0].height / ims[0].width)
    rows = -(-len(ims) // cols)
    sheet = Image.new("RGB", (cols * w, 24 + rows * (h + 22)), (20, 20, 20))
    d, font = ImageDraw.Draw(sheet), ImageFont.truetype("arial.ttf", 14)
    d.text((6, 4), "UNSEALED #076B: Blender preview with the uploaded material library, not a Roblox capture", fill=(230, 200, 150), font=font)
    for i, (n, im) in enumerate(zip(names, ims)):
        x, y = i % cols * w, 24 + i // cols * (h + 22)
        d.text((x + 6, y + 3), n, fill=(220, 220, 220), font=font)
        sheet.paste(im.resize((w, h), Image.LANCZOS), (x, y + 22))
    sheet.save(out, quality=90)


if __name__ == "__main__":
    main()
