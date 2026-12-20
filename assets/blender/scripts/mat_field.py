"""UNSEALED L10 field atlas (#075B): water stains, contact darkening, stencils, gauge faces and the blank pressure log.

Run (repo root), same options as mat_marks.py:
  blender -b --factory-startup --python assets/blender/scripts/mat_field.py
Writes assets/textures/library/L10_FieldAtlas/L10_FieldAtlas_{Color(RGBA),Roughness}.png, atlas_layout.json, report.json,
and the GUI crops below. `-- --crops-only` rebuilds only the crops from the existing atlas (no render).
Delivery: SurfaceAppearance on the flat detail meshes (AlphaMode Transparency) and on the gauge faces (Overlay, alpha 1).
No normal or metalness map: every region is flat and non-metal. Text and dials are drawn with mat_marks.py's helpers.
"""

import math
import os
import sys

import bpy
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mat_lib as M  # noqa: E402
import mat_marks as K  # noqa: E402

PX, NAME = 1024, "L10_FieldAtlas"
OUT = os.path.join(M.LIB, NAME)
DARK, BROWN, SALT = (M.hex_lin(h) for h in ("#1F1F1C", "#33271E", "#6E6C64"))
# region: pixel rectangle (x0, y0, x1, y1), origin bottom-left; size in studs; edges that may stay visible because they
# butt against geometry or the next strip (l r b t)
REGIONS = {
    "leak_joint": ((16, 496, 272, 1008), (4, 8), ""), "leak_run": ((288, 496, 416, 1008), (2, 8), ""),
    "rust_run": ((432, 624, 528, 1008), (1, 4), ""), "arrow": ((432, 496, 528, 576), (1.0, 0.8333), ""),
    "gauge_psi": ((544, 800, 752, 1008), (0.54, 0.54), "lrbt"), "gauge_temp": ((768, 800, 976, 1008), (0.54, 0.54), "lrbt"),
    "log_sheet": ((544, 544, 720, 784), (0.66, 0.9), "lrbt"), "needle": ((736, 752, 768, 784), (0.05, 0.05), "lrbt"),
    "floor_spot": ((736, 496, 976, 736), (3, 3), ""),
    "sign_power_room": ((16, 328, 304, 480), (3, 1.5833), ""), "sign_vault_chamber": ((320, 328, 608, 480), (3, 1.5833), ""),
    "sign_freight_elevator": ((624, 328, 944, 480), (3.3333, 1.5833), ""),
    "sign_security_antechamber": ((16, 160, 400, 312), (4, 1.5833), ""),
    "damp_base": ((416, 160, 1008, 312), (8, 2.4), "lrb"), "contact_strip": ((16, 16, 528, 144), (8, 1.6), "lrb"),
    "floor_tracks": ((544, 16, 1008, 144), (8, 2.2069), ""),
}
SIGNS = {"sign_power_room": ("POWER", "ROOM"), "sign_vault_chamber": ("VAULT", "CHAMBER"),
         "sign_freight_elevator": ("FREIGHT", "ELEVATOR"), "sign_security_antechamber": ("SECURITY", "ANTECHAMBER")}
OPAQUE = ("gauge_psi", "gauge_temp", "log_sheet", "needle")
# Regions shown through a SurfaceGui ImageLabel. A GUI image is held uncompressed and whole (the full 1024 atlas cost
# +5.1 MB measured), so each gets a small copy of its own: same pixels, each region keeps the atlas's 8 px border.
GUI_CROPS = {"ColumnSigns": ("sign_power_room", "sign_vault_chamber", "arrow")}
GUI_PAD, GUI_MAX_W = 8, 512


def noise(w, h, feature, seed, aspect=1.0):
    """Noise window, periodic along U over the region's width."""
    n = M.pnoise(max(w, h), feature, seed, aspect)
    return n[:h, :w] if w >= h else n[:, :w]


def runs(w, h, seed, n, sigma, reach):
    """Gravity runs: n trails entering near the top edge, meandering, thinning and drying downward. Returns core, halo."""
    rng = np.random.default_rng(seed)
    x, v = np.arange(w)[None, :] + 0.5, 1 - (np.arange(h)[:, None] + 0.5) / h  # v: 0 at the top
    core, halo = np.zeros((h, w), np.float32), np.zeros((h, w), np.float32)
    for _ in range(n):
        off = rng.normal(0, 0.17)
        if abs(off) > 0.33:
            off *= 0.5
        ln = rng.uniform(*reach) * (1 - 1.1 * abs(off))
        path = np.cumsum(rng.standard_normal(h + 60))
        path = np.convolve(path, np.ones(61) / 61, "valid")[:h][::-1]
        cx = w * (0.5 + off) + (path - path[-1])[:, None] * 0.10
        s = sigma * rng.uniform(0.5, 1.5) * (1 - 0.45 * v / ln).clip(0.35)
        along = M.smoothstep(0.0, 0.09, v) * (1 - M.smoothstep(0.35 * ln, ln, v)) * rng.uniform(0.45, 1)
        core = 1 - (1 - core) * (1 - along * np.exp(-((x - cx) / s) ** 2))
        halo = 1 - (1 - halo) * (1 - 0.34 * along * np.exp(-((x - cx) / (s * 4 + 9)) ** 2))
    return core, halo


def stain(w, h, seed, n, sigma, reach, rust):
    core, halo = runs(w, h, seed, n, sigma, reach)
    mott = 1 + 0.16 * np.clip(noise(w, h, 4, seed + 1, 14), -2, 2) + 0.14 * np.clip(noise(w, h, 24, seed + 4, 2), -2, 2)
    a = np.clip((0.66 * halo + 0.26 * core) * mott, 0, 0.72)
    iron = np.clip(rust * core * M.smoothstep(-0.6, 1.2, noise(w, h, 18, seed + 2)), 0, 1)
    edge = 0.10 * M.smoothstep(0.04, 0.14, halo) * (1 - M.smoothstep(0.14, 0.3, halo)) * M.smoothstep(0.4, 1.8, noise(w, h, 14, seed + 3))
    rgb = DARK * (1 - iron[..., None]) + BROWN * iron[..., None]
    rgb = rgb * (1 - edge[..., None]) + SALT * edge[..., None]
    return rgb, a, 0.80 - 0.27 * np.clip(core * 1.2, 0, 1) * (1 - 0.6 * iron)


def fade_edges(a, keep, px=10):
    """Alpha reaches exactly 0 at every border that is not declared as butting (no visible rectangles)."""
    h, w = a.shape
    for side, t in (("l", np.arange(w)[None, :]), ("r", np.arange(w)[::-1][None, :]), ("b", np.arange(h)[:, None]), ("t", np.arange(h)[::-1][:, None])):
        if side not in keep:
            a = a * M.smoothstep(0.5, px, t)
    return a


def paint_region(name, w, h, art, txt):
    """-> linear rgb, alpha, roughness for one region; art and txt are the rendered colour and text passes of the region."""
    v = (np.arange(h)[:, None] + 0.5) / h  # 0 at the bottom
    one = np.ones((h, w), np.float32)
    if name == "leak_joint":
        return stain(w, h, 101, 11, 4.5, (0.45, 1.35), 0.22)
    if name == "leak_run":
        return stain(w, h, 111, 4, 5.0, (0.6, 1.35), 0.30)
    if name == "rust_run":
        return stain(w, h, 121, 4, 5.5, (0.6, 1.3), 0.90)
    if name == "damp_base":  # rising damp: wet below an uneven tide line, faint salt on the line
        line = 0.60 + 0.08 * noise(w, h, 60, 131)[:1] + 0.05 * noise(w, h, 9, 132)[:1]
        d = line - v + 0.035 * noise(w, h, 5, 133)
        wet = M.smoothstep(-0.10, 0.34, d)
        a = wet * (0.60 + 0.07 * np.clip(noise(w, h, 14, 134), -2, 2))
        salt = np.exp(-((d + 0.01) / 0.05) ** 2) * M.smoothstep(0.1, 1.6, noise(w, h, 18, 135)) * 0.35
        return DARK * (1 - salt[..., None]) + SALT * salt[..., None], np.clip(np.maximum(a, salt * 0.6), 0, 0.75), 0.80 - 0.20 * wet
    if name == "contact_strip":  # grime and occlusion where two surfaces meet
        a = (0.60 * np.exp(-v / 0.16) + 0.22 * (1 - M.smoothstep(0.1, 0.95, v))) * (1 + 0.16 * np.clip(noise(w, h, 20, 141), -2, 2))
        return DARK * one[..., None], np.clip(a, 0, 0.75) * (1 - M.smoothstep(0.75, 1, v)), 0.90 * one
    if name == "floor_spot":  # drip spot under a leak: damp, not a mirror
        yy, xx = np.mgrid[0:h, 0:w]
        r = np.hypot((xx + 0.5) / w - 0.5, (yy + 0.5) / h - 0.5) * 2 + 0.13 * noise(w, h, 24, 151) + 0.04 * noise(w, h, 6, 152)
        wet = 1 - M.smoothstep(0.35, 0.80, r)
        return DARK * one[..., None], 0.58 * wet, 0.82 - 0.34 * (1 - M.smoothstep(0.2, 0.6, r))
    if name == "floor_tracks":  # two faint trolley lines plus boot scuffs along U
        y = np.arange(h)[:, None]
        u = (np.arange(w)[None, :] + 0.5) / w
        a = sum(np.exp(-((y - c - 1.6 * noise(w, h, 90, 161 + i)[:1]) / 4.0) ** 2) * M.smoothstep(-0.9, 1.1, noise(w, h, 20, 163 + i, 0.2))
                for i, c in enumerate((36, 92)))
        a = 0.40 * a + 0.16 * M.smoothstep(1.0, 2.4, noise(w, h, 5, 165, 0.14)) + 0.07 * M.smoothstep(-0.5, 1.5, noise(w, h, 26, 166, 0.4))
        return DARK * one[..., None], a * M.smoothstep(0, 0.16, u) * M.smoothstep(0, 0.16, 1 - u) * M.smoothstep(0, 0.2, v) * M.smoothstep(0, 0.2, 1 - v), 0.62 * one
    if name in SIGNS or name == "arrow":  # sprayed stencil: soft wear, some overspray, never a plate behind it
        seed = 171 + sorted([*SIGNS, "arrow"]).index(name)
        wear = M.smoothstep(-2.3, -0.2, noise(w, h, 9, seed) + 0.6 * noise(w, h, 2, seed + 20))
        a = txt * (0.30 + 0.58 * wear) + 0.05 * M.blur(txt, 3)
        return M.hex_lin("#959B9C") * one[..., None], np.clip(a, 0, 1), 0.82 * one
    # opaque: dials, needle, log sheet
    smudge = M.smoothstep(0.2, 2.2, noise(w, h, 22, 181)) * 0.35 + 0.30 * (1 - M.smoothstep(0, 0.4, v))
    col = art * (1 - smudge[..., None]) + M.hex_lin("#2C2822") * smudge[..., None]
    rough = 0.45 + 0.35 * smudge if name.startswith("gauge") else 0.88 * one
    return col, one, np.clip(rough, 0, 1) * one


def draw(col):
    """Stencil letters (text pass) and the dials, needle colour and log form (colour pass)."""
    z = [0.0]

    def nz():
        z[0] += 0.001
        return z[0]

    paint, cut = ("#FFFFFF", 0.8, 0, 0.5), ("#000000", 0.8, 0, 0.4)
    for name, lines in SIGNS.items():
        x0, y0, x1, y1 = REGIONS[name][0]
        adv, size = 33, 66  # fixed pitch, like loose brass stencils
        for i, line in enumerate(lines):
            by = y1 - 66 - 66 * i
            for j, ch in enumerate(line):
                cx = x0 + 10 + adv * (j + 0.5)
                o = K.text(ch, cx, by, size, paint, nz(), col, name, font="sans", align="CENTER", bold=1.6)
                bpy.context.view_layer.update()
                if o.dimensions.x * PX > adv - 4:
                    o.scale.x = (adv - 4) / (o.dimensions.x * PX)
                if ch in "ABDOPQR":  # stencil bridge
                    K.rect(cx - 1.6, by - 4, cx + 1.6, by + 54, cut, nz(), col, name + "_bridge")
    x0, y0, x1, y1 = REGIONS["arrow"][0]
    cy = (y0 + y1) / 2
    shaft = K.rect(x0 + 10, cy - 8, x0 + 54, cy + 8, paint, nz(), col, "arrow")
    K.TEXT.add(shaft.active_material.name)
    import bmesh
    me, bm = bpy.data.meshes.new("arrow_head"), bmesh.new()
    bm.faces.new([bm.verts.new((x / PX, y / PX, nz())) for x, y in ((x0 + 58, cy - 28), (x1 - 8, cy), (x0 + 58, cy + 28))])
    bm.to_mesh(me)
    bm.free()
    K.TEXT.add(K.place(me, paint, col, "arrow_head").active_material.name)
    face, ink, red = ("#1D1F1E", 0.4, 0, 0.5), ("#8C8873", 0.5, 0, 0.5), ("#5E2A22", 0.5, 0, 0.5)
    for name, unit, full in (("gauge_psi", "PSI", 300), ("gauge_temp", "\u00b0F", 600)):
        x0, y0, x1, y1 = REGIONS[name][0]
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        K.rect(x0, y0, x1, y1, face, nz(), col, name)
        for k in range(31):
            a = math.radians(225 - 9 * k)
            ln = 18 if k % 5 == 0 else 10
            K.bar(cx + (86 - ln / 2) * math.cos(a), cy + (86 - ln / 2) * math.sin(a), ln, 3.4 if k % 5 == 0 else 2, a, red if k > 26 else ink, nz(), col, name)
            if k % 10 == 0:
                K.text(str(full * k // 30), cx + 52 * math.cos(a), cy + 52 * math.sin(a) - 7, 21, ink, nz(), col, name, font="sans", align="CENTER", bold=0.6)
        K.text(unit, cx, cy - 62, 22, ink, nz(), col, name, font="sans", align="CENTER", bold=0.6)
    K.rect(*REGIONS["needle"][0], ("#9A947C", 0.5, 0, 0.5), nz(), col, "needle")
    x0, y0, x1, y1 = REGIONS["log_sheet"][0]
    pen = ("#2C2B28", 0.8, 0, 0.5)
    K.rect(x0, y0, x1, y1, ("#5C5645", 0.9, 0, 0.5), nz(), col, "log")
    K.text("PRESSURE LOG", (x0 + x1) / 2, y1 - 36, 19, pen, nz(), col, "log", align="CENTER", bold=0.6)
    for i, s in enumerate(("TIME", "PSI", "INIT")):
        K.text(s, x0 + 40 + 50 * i, y1 - 62, 13, pen, nz(), col, "log", align="CENTER", bold=0.3)
    for i in range(9):
        K.rect(x0 + 14, y1 - 70 - 18 * i, x1 - 14, y1 - 69 - 18 * i, pen, nz(), col, "log")
    for x in (x0 + 14, x0 + 64, x0 + 114, x1 - 15):
        K.rect(x, y1 - 214, x + 1, y1 - 70, pen, nz(), col, "log")


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    K.OUT, K.REGIONS = OUT, {k: r[0] for k, r in REGIONS.items()}
    K.FONT = {k: bpy.data.fonts.load(os.path.join(K.FONTS, f)) for k, f in (("mono", "DejaVuSansMono.woff2"), ("sans", "Inter.woff2"))}
    fails = K.layout_check()
    sc = bpy.context.scene
    col = bpy.data.collections.new("Field")
    sc.collection.children.link(col)
    draw(col)
    cam = bpy.data.objects.new("Ortho", bpy.data.cameras.new("Ortho"))
    cam.data.type, cam.data.ortho_scale, cam.location = "ORTHO", 1.0, (0.5, 0.5, 5)
    col.objects.link(cam)
    sc.camera = cam
    sc.render.engine = next(i.identifier for i in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items if "EEVEE" in i.identifier)
    sc.render.resolution_x = sc.render.resolution_y = PX
    sc.render.filter_size, sc.eevee.taa_render_samples = 1.0, 16
    sc.view_settings.view_transform = "Standard"
    sc.world = bpy.data.worlds.new("W")
    sc.world.use_nodes = True
    art, txt = M.srgb_to_lin(K.render_pass(sc, "color")), K.render_pass(sc, "text")[..., 0]
    rgb = np.tile(M.hex_lin("#2A2A28"), (PX, PX, 1)).astype(np.float32)
    alpha, rough = np.zeros((PX, PX), np.float32), np.full((PX, PX), 0.8, np.float32)
    cover = {}
    for name, ((x0, y0, x1, y1), studs, keep) in REGIONS.items():
        sl = (slice(y0, y1), slice(x0, x1))
        c, a, r = paint_region(name, x1 - x0, y1 - y0, art[sl], txt[sl])
        a = fade_edges(a, keep, 4 if name in SIGNS or name == "arrow" else 10)
        p = 7  # extend colour into the gap so filtering never pulls in a foreign colour
        rgb[y0 - p:y1 + p, x0 - p:x1 + p] = np.pad(np.broadcast_to(c, (*a.shape, 3)), ((p, p), (p, p), (0, 0)), "edge")
        rough[y0 - p:y1 + p, x0 - p:x1 + p] = np.pad(np.broadcast_to(r, a.shape), p, "edge")
        if name in OPAQUE:
            alpha[y0 - p:y1 + p, x0 - p:x1 + p] = 1
        else:
            alpha[sl] = a
        border = {"l": a[:, 0], "r": a[:, -1], "b": a[0], "t": a[-1]}
        bad = [s for s, e in border.items() if s not in keep and e.max() > 1 / 255]
        fails += [f"{name}: visible edge {s}" for s in bad]
        if "l" in keep and name not in OPAQUE and np.abs(a[:, 0] - a[:, -1]).mean() > 2.5 * np.abs(np.diff(a, axis=1)).mean() + 0.004:
            fails.append(f"{name}: strip does not tile along U")
        cover[name] = {"studs": studs, "px_per_stud": round((x1 - x0) / studs[0], 1), "alpha_max": round(float(a.max()), 3),
                       "used_area": round(float((a > 0.03).mean()), 3), "butting_edges": keep}
    files = {"Color": np.concatenate([M.lin_to_srgb(rgb), alpha[..., None]], -1), "Roughness": rough}
    checks = []
    for role, a in files.items():
        p = os.path.join(OUT, f"{NAME}_{role}.png")
        M.write_png(p, a)
        checks.append(M.check_map(p, role, tiling=False))
    M.write_json(os.path.join(OUT, "atlas_layout.json"), {"uv_origin": "bottom-left", "regions": {
        k: [round(q / PX, 5) for q in r[0]] for k, r in REGIONS.items()}, "studs": {k: r[1] for k, r in REGIONS.items()}})
    rep = {"set": NAME, "delivery": "SurfaceAppearance: Transparency on Kit_FieldDetails, Overlay on GaugeBoard_Face", "px": PX,
           "reuses": {"Normal": "none: flat regions"}, "regions": cover, "maps": checks,
           "gpu_bytes_est": {k: sum(c["gpu_bytes_est"][k] for c in checks) for k in ("compressed", "uncompressed_rgba8")},
           "fails": fails + [f"{c['role']}: {f}" for c in checks for f in c["fails"]]}
    M.write_json(os.path.join(OUT, "report.json"), rep)
    print("FIELD fails", rep["fails"], "gpu KiB", rep["gpu_bytes_est"]["compressed"] // 1024, {k: v["used_area"] for k, v in cover.items()})


def gui_crops():
    """Copy GUI_CROPS regions out of the atlas, shelf-packed; writes <NAME>_<crop>.png and gui_crops.json (rects top-left)."""
    src = M.read_png(os.path.join(OUT, f"{NAME}_Color.png"))  # row 0 = bottom, like REGIONS
    layout = {}
    for crop, names in GUI_CROPS.items():
        boxes = sorted(names, key=lambda n: -(REGIONS[n][0][3] - REGIONS[n][0][1]))
        place, x, y, row_h, w_used = {}, 0, 0, 0, 0
        for n in boxes:  # top-down shelves
            x0, y0, x1, y1 = REGIONS[n][0]
            w, h = x1 - x0 + 2 * GUI_PAD, y1 - y0 + 2 * GUI_PAD
            if x + w > GUI_MAX_W:
                x, y, row_h = 0, y + row_h, 0
            place[n] = (x, y, w, h)
            x, row_h, w_used = x + w, max(row_h, h), max(w_used, x + w)
        H = y + row_h
        out = np.zeros((H, w_used, src.shape[2]), src.dtype)
        rects = {}
        for n, (px, py, w, h) in place.items():
            x0, y0, x1, y1 = REGIONS[n][0]
            block = src[y0 - GUI_PAD:y1 + GUI_PAD, x0 - GUI_PAD:x1 + GUI_PAD]
            out[H - py - h:H - py, px:px + w] = block
            assert np.array_equal(out[H - py - h:H - py, px:px + w], block), n  # same pixels as the atlas
            rects[n] = {"offset": [px + GUI_PAD, py + GUI_PAD], "size": [x1 - x0, y1 - y0]}
        p = os.path.join(OUT, f"{NAME}_{crop}.png")
        M.write_png(p, out)
        assert np.array_equal(M.read_png(p), out), p
        layout[crop] = {"file": os.path.basename(p), "px": [w_used, H], "sha256": M.sha256(p), "rects_top_left": rects,
                        "uncompressed_rgba8_bytes_with_mips": w_used * H * 4 * 4 // 3}
    M.write_json(os.path.join(OUT, "gui_crops.json"), layout)
    print("GUI crops", {k: v["px"] for k, v in layout.items()})


if __name__ == "__main__":
    if "--crops-only" not in sys.argv:
        main()
    gui_crops()
