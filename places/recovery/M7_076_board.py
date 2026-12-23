# #076A: build a labelled board from captures. usage: board.py out.jpg cellwidth cols label=file.png [...]
# A label of "-" leaves an empty cell. Mean luma (0-255) is printed per image: diagnostic only, never a gate.
import sys
from PIL import Image, ImageDraw, ImageFont, ImageStat

out, w, cols, items = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4:]
font = ImageFont.truetype("arial.ttf", 18)
cells = []
for it in items:
    label, path = it.split("=", 1)
    if label == "-":
        cells.append(None)
        continue
    im = Image.open(path).convert("RGB")
    print(f"{label:44s} luma {ImageStat.Stat(im.convert('L')).mean[0]:6.2f}")
    cells.append((label, im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)))
h = max(c[1].height for c in cells if c)
rows = -(-len(cells) // cols)
sheet = Image.new("RGB", (cols * w + (cols - 1) * 6, rows * (h + 30)), (18, 18, 18))
draw = ImageDraw.Draw(sheet)
for i, c in enumerate(cells):
    if c:
        x, y = (i % cols) * (w + 6), (i // cols) * (h + 30)
        sheet.paste(c[1], (x, y + 26))
        draw.text((x + 6, y + 3), c[0], font=font, fill=(225, 225, 225))
sheet.save(out, quality=90)
print(out, sheet.size)
