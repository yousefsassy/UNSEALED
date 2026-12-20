"""#075B Phase B review boards from the Blender views of corridor_board.py. Run: python <this file> (repo root)."""
import os
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__))
R = os.path.join(H, "..", "..", "..", "assets", "textures", "library")
def sheet(out, names, w=800):
    h = w * 5 // 8
    s = Image.new("RGB", (w * 2, (h + 22) * ((len(names) + 1) // 2)), (18, 18, 18))
    d = ImageDraw.Draw(s)
    for i, n in enumerate(names):
        x, y = i % 2 * w, i // 2 * (h + 22)
        s.paste(Image.open(os.path.join(H, "views", n + ".jpg")).resize((w, h), Image.LANCZOS), (x, y + 22))
        d.text((x + 6, y + 5), n.replace("_", ", ") + "  (Blender preview, not Roblox)", fill=(200, 200, 200))
    s.save(os.path.join(H, out), quality=90)
M = ("neutral", "cyan", "amber", "flash")
sheet("PHASE_B_BOARD_tunnel.jpg", [f"tunnel_{m}" for m in M] + ["elbow_neutral", "elbow_amber", "gauge_neutral", "gauge_amber"])
sheet("PHASE_B_BOARD_corridor.jpg", [f"corridor_{m}" for m in M] + ["cabinet_neutral", "cabinet_flash", "dampwall_neutral", "dampwall_amber"])
p = lambda s, k: Image.open(os.path.join(R, s, f"{s}_{k}.png"))
W, d = Image.new("RGB", (1600, 1044), (18, 18, 18)), None
d = ImageDraw.Draw(W)
at = p("L10_FieldAtlas", "Color"); bg = Image.new("RGBA", at.size, (84, 90, 92, 255)); bg.alpha_composite(at)
br = lambda a: a.convert("RGB").point(lambda v: min(255, int(v * 1.6)))
cells = [(br(bg), 0, 22, 1022, "L10 field atlas over mid grey (colour x1.6 for viewing)")]
for i, (s, k) in enumerate((("L1D_DampConcrete", "Color"), ("L1D_DampConcrete", "Roughness"), ("L9_AgedSteamPipe", "Color"), ("L9_AgedSteamPipe", "Roughness"), ("L9_AgedSteamPipe", "Normal"), ("L1_FormworkConcrete", "Color"))):
    a = p(s, k); cells.append((br(a) if k == "Color" else a.convert("RGB"), 1030 + i % 2 * 285, 22 + i // 2 * 300, 278, f"{s} {k}"))
for a, x, y, n, t in cells:
    W.paste(a.resize((n, n), Image.LANCZOS), (x, y)); d.text((x + 4, y - 16), t, fill=(200, 200, 200))
W.save(os.path.join(H, "PHASE_B_BOARD_textures.jpg"), quality=90)
