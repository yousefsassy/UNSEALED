"""UNSEALED L8 markings atlas (#071, v072 layout and wording): original plates, dials and IDs for SurfaceAppearance
on the kit label meshes.

Run (repo root):
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup --python assets/blender/scripts/mat_marks.py
Writes assets/textures/library/L8_Markings/L8_Markings_{Color,Normal,Roughness,Metalness}.png, atlas_layout.json
(region -> UV rectangle; mat_bake.py maps the label meshes into it) and report.json (maps, legibility).
Method: flat plates and text (Blender's bundled Inter and DejaVu Sans Mono, OFL / Bitstream Vera licences) rendered
orthographically, one pass per property (colour, roughness, metalness, height, text mask), then aged in numpy.
v072 (owner #072): every region matches the aspect of the mesh face it is mapped to; wording uses the facility's own
terms (JB-2, TERM 1-5, CIRCUIT, FEED as in the electrical task UI) and no fixed puzzle pairs; plates get light aging
that must keep text contrast (legibility check in report.json). The v071 atlas is archived in L8_Markings/_v071/.
"""

import math
import os
import sys

import bmesh
import bpy
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mat_lib as M  # noqa: E402

PX = 1024
OUT = os.path.join(M.LIB, "L8_Markings")
FONTS = os.path.join(os.path.dirname(bpy.app.binary_path), f"{bpy.app.version[0]}.{bpy.app.version[1]}", "datafiles", "fonts")
MIN_GAP_PX = 16  # between regions: mip levels 0-3 never mix neighbouring plates

# surface classes: colour hex, roughness, metalness, height (0..1, plate surface = 0.5)
ALU = ("#9A9C9B", 0.42, 1.0, 0.5)  # aluminium nameplate
INK = ("#262624", 0.55, 0.0, 0.42)  # black enamel fill in engraved text
ENAMEL_W = ("#CFCABB", 0.40, 0.0, 0.5)  # aged white enamel
ENAMEL_R = ("#8A1F1A", 0.42, 0.0, 0.5)
ENAMEL_K = ("#28282A", 0.42, 0.0, 0.5)
PHENOLIC_K = ("#252525", 0.50, 0.0, 0.5)  # engraved phenolic: black face, white core shows in cuts
PHENOLIC_CORE = ("#D8D6CE", 0.70, 0.0, 0.40)
PAPER = ("#C9BFA6", 0.88, 0.0, 0.5)
PENCIL = ("#2E2E30", 0.80, 0.0, 0.5)
CREAM = ("#D9D2BE", 0.35, 0.0, 0.5)  # dial face
RIVET = ("#5A5C5C", 0.35, 1.0, 0.65)

# Wording (owner #072: original, period-appropriate, facility terms, no new lore, no misleading puzzle clues).
# The junction box is "JB-2" and its lamps are terminals 1-5 plus the circuit lamp, as in ElectricalTaskController.
# The load schedule card is the printed form only: the puzzle's known pairs change every expedition and appear in the
# panel UI, so the card carries terminal numbers and an empty FEED column. Years are equipment build dates before 1987.
WORDING = {
    "nameplate_transformer": ["POWER TRANSFORMER", "TYPE OA   3 PH   60 HZ", "RATING      750 KVA", "HV   4160 V   DELTA",
                              "LV   480Y/277 V", "IMPEDANCE   5.75 %", "OIL 310 GAL  WT 9800 LB", "YEAR BUILT  1971"],
    "warning_plate": ["DANGER", "HIGH VOLTAGE", "KEEP OUT", "AUTHORIZED PERSONNEL ONLY"],
    "jb_header": ["JUNCTION BOX   JB-2"],
    "schedule_card": ["LOAD SCHEDULE   JB-2", "TERM", "FEED"],
    "legends": ["TERM 1", "TERM 2", "TERM 3", "TERM 4", "TERM 5", "CIRCUIT"],
    "sg_rating": ["METAL-CLAD SWITCHGEAR", "480 V   3 PH   60 HZ", "MAIN BUS   1200 A", "YEAR BUILT  1971"],
    "sg_ids": ["SG-1", "SG-2", "SG-3", "SG-4"],
    "breaker": ["MAIN BREAKER"],
    "dials": {"dial_ammeter": ("AMPERES", 400), "dial_voltmeter": ("VOLTS", 600), "dial_thermometer": ("OIL  \u00b0C", 120)},
}

# Region rectangles in atlas pixels (x0, y0, x1, y1), origin bottom-left. Aspect = the mesh face it maps to (mat_bake).
REGIONS = {
    "nameplate_transformer": (16, 688, 528, 1008),  # Transformer_Face rating plate 0.8 x 0.5
    "warning_plate": (544, 748, 908, 1008),  # JunctionBox_Warning 0.7 x 0.5
    "dial_thermometer": (544, 588, 688, 732),  # Transformer_Face thermometer disc r 0.15
    "sg_rating": (704, 612, 990, 732),  # Switchgear_Face rating plate 0.62 x 0.26
    "schedule_card": (16, 392, 492, 672),  # JunctionBox_Labels card 1.7 x 1.0
    "dial_ammeter": (508, 396, 684, 572),  # Switchgear_Face left meter r 0.22 (needle is geometry)
    "dial_voltmeter": (700, 396, 876, 572),  # Switchgear_Face right meter r 0.22 (needle is geometry)
    "jb_header": (16, 328, 592, 376),  # JunctionBox_Labels header 2.4 x 0.2
    "sg_id_1": (608, 340, 872, 380), "sg_id_2": (608, 284, 872, 324),  # Switchgear_Face ID strip 0.86 x 0.13
    "sg_id_3": (608, 228, 872, 268), "sg_id_4": (608, 172, 872, 212),
    "label_main_breaker": (16, 144, 376, 208),  # BreakerSurround_Label 0.9 x 0.16
    "edge": (392, 176, 424, 208),  # plate sides: padding colour
}
for _i in range(6):  # JunctionBox_Labels legend plates 0.5 x 0.12 under TerminalLamp1-5 and CircuitLamp
    _x, _y = 16 + (_i % 3) * 166, 276 - (_i // 3) * 52
    REGIONS[f"legend_{_i + 1}"] = (_x, _y, _x + 150, _y + 36)


def rect(x0, y0, x1, y1, cls, z, col, name):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    vs = [bm.verts.new((x / PX, y / PX, z)) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))]
    bm.faces.new(vs)
    bm.to_mesh(me)
    bm.free()
    return place(me, cls, col, name)


def ellipse(cx, cy, rx, ry, cls, z, col, name, seg=64):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    vs = [bm.verts.new(((cx + rx * math.cos(2 * math.pi * i / seg)) / PX, (cy + ry * math.sin(2 * math.pi * i / seg)) / PX, z))
          for i in range(seg)]
    bm.faces.new(vs)
    bm.to_mesh(me)
    bm.free()
    return place(me, cls, col, name)


def bar(cx, cy, length, width, ang, cls, z, col, name, text_mask=False):
    """Thin rectangle centred at (cx, cy) along angle ang (radians): dial ticks and needle."""
    ob = rect(-length / 2, -width / 2, length / 2, width / 2, cls, z, col, name)
    ob.location = (cx / PX, cy / PX, 0)
    ob.rotation_euler = (0, 0, ang)
    if text_mask:
        TEXT.add(ob.active_material.name)
    return ob


def text(s, x, y, size, cls, z, col, name, font="mono", align="LEFT", bold=0.0):
    td = bpy.data.curves.new(name, "FONT")
    td.body = s
    td.font = FONT[font]
    td.size = size / PX
    td.align_x = align
    td.offset = bold / PX  # thickens strokes (fake bold)
    ob = bpy.data.objects.new(name, td)
    ob.location = (x / PX, y / PX, z)
    place(None, cls, col, name, ob)
    TEXT.add(ob.active_material.name)
    return ob


def place(me, cls, col, name, ob=None):
    ob = ob or bpy.data.objects.new(name, me)
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    e = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(e.outputs[0], nt.nodes.new("ShaderNodeOutputMaterial").inputs["Surface"])
    CLS[m.name] = cls  # surface class per material (ID properties cannot hold mixed tuples)
    ob.data.materials.append(m)
    col.objects.link(ob)
    return ob


def dial(name, col, nz, label, full, needle_at=None):
    """Round dial face filling its square region; scale arc +-55 degrees about vertical, centred on the dial centre
    (the switchgear needles are geometry pivoting there, so their dials get no painted needle)."""
    x0, y0, x1, y1 = REGIONS[name]
    cx, cy, r = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2
    ellipse(cx, cy, r, r, CREAM, nz(), col, f"{name}_face")
    s = r / 88  # artwork designed at r = 88 px
    for k in range(41):
        a = math.radians(90 + 55 - 110 * k / 40)
        ln = (16 if k % 10 == 0 else 10 if k % 5 == 0 else 6) * s
        rr = 72 * s - ln / 2
        bar(cx + rr * math.cos(a), cy - 8 * s + rr * math.sin(a), ln, (2.4 if k % 5 == 0 else 1.6) * s, a, INK, nz(), col,
            f"{name}_tick", text_mask=True)
        if k % 20 == 0:
            text(str(full * k // 40), cx + 50 * s * math.cos(a), cy - 8 * s + 50 * s * math.sin(a) - 6 * s, 14 * s, INK, nz(),
                 col, f"{name}_num", font="sans", align="CENTER", bold=0.4 * s)
    text(label, cx, cy - 46 * s, 13 * s, INK, nz(), col, f"{name}_unit", font="sans", align="CENTER", bold=0.5 * s)
    if needle_at is not None:  # thermometer: painted needle and hub (no geometry needle on the transformer)
        a = math.radians(90 + 55 - 110 * needle_at / full)
        bar(cx + 30 * s * math.cos(a), cy - 8 * s + 30 * s * math.sin(a), 64 * s, 2.6 * s, a, ENAMEL_K, nz(), col,
            f"{name}_needle", text_mask=True)
        ellipse(cx, cy - 8 * s, 7 * s, 7 * s, ENAMEL_K, nz(), col, f"{name}_hub")


def build(col):
    z = [0.0]

    def nz():
        z[0] += 0.001
        return z[0]

    # transformer nameplate: aluminium with black-filled engraving and rivets
    x0, y0, x1, y1 = REGIONS["nameplate_transformer"]
    rect(x0, y0, x1, y1, ALU, nz(), col, "A_plate")
    for rx, ry in ((x0 + 16, y0 + 16), (x1 - 16, y0 + 16), (x0 + 16, y1 - 16), (x1 - 16, y1 - 16)):
        ellipse(rx, ry, 7, 7, RIVET, nz(), col, "A_rivet")
    rect(x0 + 34, y1 - 60, x1 - 34, y1 - 57, INK, nz(), col, "A_rule")
    for i, s in enumerate(WORDING["nameplate_transformer"]):
        if i == 0:
            text(s, (x0 + x1) / 2, y1 - 48, 30, INK, nz(), col, "A_t0", align="CENTER", bold=1.2)
        else:
            text(s, x0 + 40, y1 - 64 - 31 * i, 24, INK, nz(), col, f"A_t{i}", bold=0.4)
    # warning plate: black header with red oval, white body
    x0, y0, x1, y1 = REGIONS["warning_plate"]
    rect(x0, y0, x1, y1, ENAMEL_W, nz(), col, "B_plate")
    rect(x0, y1 - 92, x1, y1, ENAMEL_K, nz(), col, "B_head")
    ellipse((x0 + x1) / 2, y1 - 46, 150, 38, ENAMEL_R, nz(), col, "B_oval")
    w = WORDING["warning_plate"]
    text(w[0], (x0 + x1) / 2, y1 - 64, 50, ENAMEL_W, nz(), col, "B_t0", font="sans", align="CENTER", bold=2.0)
    text(w[1], (x0 + x1) / 2, y0 + 92, 44, ENAMEL_R, nz(), col, "B_t1", font="sans", align="CENTER", bold=1.8)
    text(w[2], (x0 + x1) / 2, y0 + 48, 38, ENAMEL_K, nz(), col, "B_t2", font="sans", align="CENTER", bold=1.6)
    text(w[3], (x0 + x1) / 2, y0 + 16, 21, ENAMEL_K, nz(), col, "B_t3", font="sans", align="CENTER", bold=0.6)
    # dials
    for name, (label, full) in WORDING["dials"].items():
        dial(name, col, nz, label, full, needle_at=20 if name == "dial_thermometer" else None)
    # switchgear rating plate (aluminium, engraved)
    x0, y0, x1, y1 = REGIONS["sg_rating"]
    rect(x0, y0, x1, y1, ALU, nz(), col, "S_plate")
    for rx, ry in ((x0 + 9, y0 + 9), (x1 - 9, y0 + 9), (x0 + 9, y1 - 9), (x1 - 9, y1 - 9)):
        ellipse(rx, ry, 4, 4, RIVET, nz(), col, "S_rivet")
    for i, s in enumerate(WORDING["sg_rating"]):
        text(s, (x0 + x1) / 2, y1 - 30 - 26 * i, 19 if i == 0 else 17, INK, nz(), col, f"S_t{i}", align="CENTER",
             bold=0.8 if i == 0 else 0.3)
    # load schedule card: typed form behind the card holder, terminals listed, FEED column left empty
    x0, y0, x1, y1 = REGIONS["schedule_card"]
    rect(x0, y0, x1, y1, PAPER, nz(), col, "E_card")
    t = WORDING["schedule_card"]
    text(t[0], x0 + 24, y1 - 42, 24, PENCIL, nz(), col, "E_t0", bold=0.9)
    rect(x0 + 18, y1 - 54, x1 - 18, y1 - 51, PENCIL, nz(), col, "E_rule0")
    text(t[1], x0 + 30, y1 - 84, 20, PENCIL, nz(), col, "E_h1", bold=0.5)
    text(t[2], x0 + 150, y1 - 84, 20, PENCIL, nz(), col, "E_h2", bold=0.5)
    rect(x0 + 18, y1 - 94, x1 - 18, y1 - 92, PENCIL, nz(), col, "E_rule1")
    rect(x0 + 126, y0 + 18, x0 + 128, y1 - 66, PENCIL, nz(), col, "E_col")
    for i in range(5):
        yy = y1 - 126 - 32 * i
        text(str(i + 1), x0 + 54, yy, 20, PENCIL, nz(), col, f"E_n{i}", align="CENTER", bold=0.3)
        rect(x0 + 18, yy - 9, x1 - 18, yy - 8, PENCIL, nz(), col, f"E_row{i}")
    # engraved phenolic plates: JB-2 header, switchgear IDs, main breaker (black face, white core in the cuts)
    for name, s, size in [("jb_header", WORDING["jb_header"][0], 30), ("label_main_breaker", WORDING["breaker"][0], 34)] + [
            (f"sg_id_{i + 1}", sid, 28) for i, sid in enumerate(WORDING["sg_ids"])]:
        x0, y0, x1, y1 = REGIONS[name]
        rect(x0, y0, x1, y1, PHENOLIC_K, nz(), col, f"G_{name}")
        text(s, (x0 + x1) / 2, (y0 + y1) / 2 - size * 0.36, size, PHENOLIC_CORE, nz(), col, f"G_t_{name}", align="CENTER",
             bold=1.2)
    # lamp legends: white phenolic, black cuts
    for i, s in enumerate(WORDING["legends"]):
        x0, y0, x1, y1 = REGIONS[f"legend_{i + 1}"]
        rect(x0, y0, x1, y1, PHENOLIC_CORE, nz(), col, f"H_{i}")
        text(s, (x0 + x1) / 2, (y0 + y1) / 2 - 8, 22, PHENOLIC_K, nz(), col, f"H_t{i}", align="CENTER", bold=0.6)


def render_pass(scene, prop):
    for m in bpy.data.materials:
        if m.name not in CLS:
            continue
        hx, rough, metal, h = CLS[m.name]
        e = next(n for n in m.node_tree.nodes if n.type == "EMISSION")
        if prop == "color":
            v = M.hex_lin(hx)
        elif prop == "text":
            v = np.full(3, 1.0 if m.name in TEXT else 0.0, np.float32)
        else:  # data written so that the saved 8-bit value equals the property (Standard view = sRGB encode)
            v = M.srgb_to_lin(np.full(3, {"rough": rough, "metal": metal, "height": h}[prop], np.float32))
        e.inputs["Color"].default_value = (*v, 1)
    bg = {"color": M.hex_lin("#3A3A38"), "rough": M.srgb_to_lin(np.full(3, 0.6, np.float32))}.get(prop, np.zeros(3, np.float32))
    next(n for n in scene.world.node_tree.nodes if n.type == "BACKGROUND").inputs["Color"].default_value = (*bg, 1)
    scene.render.filepath = os.path.join(OUT, "_render", prop)
    bpy.ops.render.render(write_still=True)
    return M.load(scene.render.filepath + ".png")[..., :3]


def region_masks():
    """Per region: boolean mask, and a 0..1 vertical coordinate inside the region (0 = bottom edge)."""
    out = {}
    for name, (x0, y0, x1, y1) in REGIONS.items():
        if name == "edge":
            continue
        m = np.zeros((PX, PX), bool)
        m[y0:y1, x0:x1] = True
        v = np.zeros((PX, PX), np.float32)
        v[y0:y1, x0:x1] = ((np.arange(y0, y1) - y0 + 0.5) / (y1 - y0))[:, None]
        out[name] = (m, v)
    return out


def age(col_lin, rough, metal, plate, txt, regions):
    """Light aging that keeps text readable: sparse stains, darker borders, bottom-up grime, dust on top edges, yellowed
    whites, faded red enamel, small corner chips off the text, fine scratches. All amounts stay small (#071 review:
    plates read clean and new; #072: add age without compromising legibility)."""
    g = M.smoothstep(0.5, 2.5, M.pnoise(PX, 40, 81)) * 0.07
    border = np.clip(1 - M.blur(plate.astype(np.float32), 5.0) * 1.15, 0, 1) * plate
    vpos = np.zeros((PX, PX), np.float32)
    for m, v in regions.values():
        vpos[m] = v[m]
    bottom = (1 - M.smoothstep(0.0, 0.35, vpos)) * plate * (0.10 + 0.08 * M.smoothstep(-1, 1.5, M.pnoise(PX, 18, 84)))
    grime = np.clip(g + 0.45 * border + bottom, 0, 0.6)
    col = col_lin * (1 - grime[..., None]) + M.hex_lin("#2E2A24") * grime[..., None]
    dust = M.smoothstep(0.86, 1.0, vpos) * plate * (1 - txt) * 0.05
    col = col * (1 - dust[..., None]) + M.hex_lin("#6B665E") * dust[..., None]
    light = M.lum(col_lin) > 0.35
    col[light] *= np.array([1.0, 0.97, 0.88], np.float32)  # yellowed whites and paper
    red = (col_lin[..., 0] > 2.5 * col_lin[..., 1]) & plate
    col[red] = col[red] * 0.88 + M.lum(col[red])[..., None] * 0.12 + np.array([0.004, 0.002, 0.0], np.float32)  # faded red
    # corner chips: dark substrate shows at plate borders, never on text, about 1 % of the plate texels
    near_txt = M.blur(txt, 2.0) > 0.02
    corner = np.zeros((PX, PX), bool)  # enamel chips where plates get knocked: corners and fixing points
    for name, (x0, y0, x1, y1) in REGIONS.items():
        c = int(0.2 * min(x1 - x0, y1 - y0))
        for cx, cy in ((x0, y0), (x1 - c, y0), (x0, y1 - c), (x1 - c, y1 - c)):
            corner[cy:cy + c, cx:cx + c] = True
    chip = ((M.pnoise(PX, 2.0, 85) > 1.2) & (border > 0.25) & corner & ~near_txt & (metal < 0.5) & plate).astype(np.float32)
    col = col * (1 - chip[..., None]) + M.hex_lin("#3A3836") * chip[..., None]
    scratch = M.smoothstep(2.2, 3.2, M.pnoise(PX, 3, 82, aspect=0.08)) * plate
    col = col * (1 + np.where(metal > 0.5, 0.25, 0.06)[..., None] * scratch[..., None])
    rough = np.clip(rough + 0.25 * grime + 0.3 * dust - 0.10 * scratch * (metal > 0.5) + 0.12 * chip
                    + 0.03 * M.pnoise(PX, 1.5, 83), 0.05, 1)
    return col, rough, {"chip_frac_of_plate": round(float(chip[plate].mean()), 4)}


def legibility(clean, aged, txt, regions):
    """Text vs plate luminance contrast per region (Weber-like on linear luma), before and after aging."""
    out, fails = {}, []
    for name, (m, _) in regions.items():
        t, p = m & (txt > 0.5), m & (txt < 0.05)
        if t.sum() < 20 or p.sum() < 20:
            continue
        c0 = [float(M.lum(a)[t].mean()) for a in (clean, aged)]
        p0 = [float(M.lum(a)[p].mean()) for a in (clean, aged)]
        con = [abs(c - q) / max(c, q) for c, q in zip(c0, p0)]
        out[name] = {"contrast_clean": round(con[0], 3), "contrast_aged": round(con[1], 3),
                     "kept": round(con[1] / max(con[0], 1e-6), 3)}
        if con[1] < 0.85 * con[0]:  # mixed-colour plates (warning, dials) have low mean contrast by design: relative rule only
            fails.append(f"{name}: text contrast {con[1]:.2f} (clean {con[0]:.2f})")
    return out, fails


def layout_check():
    r = REGIONS
    gaps = []
    for a in r:
        for b in r:
            if a < b:
                ax0, ay0, ax1, ay1 = r[a]
                bx0, by0, bx1, by1 = r[b]
                gx = max(bx0 - ax1, ax0 - bx1)
                gy = max(by0 - ay1, ay0 - by1)
                if max(gx, gy) < MIN_GAP_PX:
                    gaps.append(f"{a}/{b} gap {max(gx, gy)} px")
    oob = [k for k, (x0, y0, x1, y1) in r.items() if min(x0, y0) < 0 or max(x1, y1) > PX]
    return gaps + [f"{k} outside atlas" for k in oob]


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    global FONT
    FONT = {"mono": bpy.data.fonts.load(os.path.join(FONTS, "DejaVuSansMono.woff2")),
            "sans": bpy.data.fonts.load(os.path.join(FONTS, "Inter.woff2"))}
    lay_fails = layout_check()
    sc = bpy.context.scene
    col = bpy.data.collections.new("Markings")
    sc.collection.children.link(col)
    build(col)
    cd = bpy.data.cameras.new("Ortho")
    cd.type = "ORTHO"
    cd.ortho_scale = 1.0
    cam = bpy.data.objects.new("Ortho", cd)
    cam.location = (0.5, 0.5, 5)
    col.objects.link(cam)
    sc.camera = cam
    ids = [i.identifier for i in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    sc.render.engine = next(i for i in ids if "EEVEE" in i)
    sc.render.resolution_x = sc.render.resolution_y = PX
    sc.render.filter_size = 1.0
    sc.eevee.taa_render_samples = 16
    sc.view_settings.view_transform = "Standard"
    sc.world = bpy.data.worlds.new("Padding")
    sc.world.use_nodes = True
    next(n for n in sc.world.node_tree.nodes if n.type == "BACKGROUND").inputs["Strength"].default_value = 1
    col_raw = M.srgb_to_lin(render_pass(sc, "color"))
    rough = render_pass(sc, "rough")[..., 0]
    metal = render_pass(sc, "metal")[..., 0]
    height = render_pass(sc, "height")[..., 0]
    txt = render_pass(sc, "text")[..., 0]
    plate = height > 0.2
    regions = region_masks()
    col_lin, rough, age_stats = age(col_raw, rough, metal, plate, txt, regions)
    rough[~plate], metal[~plate] = 0.6, 0.0
    col_lin[~plate] = M.hex_lin("#3A3A38")  # padding and the plate-side "edge" region: neutral dark, never black
    leg, leg_fails = legibility(col_raw, col_lin, txt, regions)
    nrm = M.n_from_height(M.blur(np.where(plate, height, 0.5), 0.6), 6.0)
    files = {"Color": M.lin_to_srgb(col_lin), "Normal": M.n_encode(nrm), "Roughness": rough,
             "Metalness": (metal > 0.5).astype(np.float32)}
    checks = []
    for role, a in files.items():
        p = os.path.join(OUT, f"L8_Markings_{role}.png")
        M.write_png(p, a)
        checks.append(M.check_map(p, role, tiling=False, height=np.where(plate, height, 0.5) if role == "Normal" else None))
    lay = {k: [round(v[0] / PX, 5), round(v[1] / PX, 5), round(v[2] / PX, 5), round(v[3] / PX, 5)] for k, v in REGIONS.items()}
    M.write_json(os.path.join(OUT, "atlas_layout.json"), {"uv_origin": "bottom-left (Blender and FBX UV space)", "version": "v072",
                                                          "regions": lay, "wording": WORDING})
    rep = {"set": "L8_Markings", "version": "v072",
           "delivery": "SurfaceAppearance (RGB colour map, AlphaMode Overlay: Opaque is a beta feature) on label meshes",
           "base_material": "unchanged per mesh (SmoothPlastic or Metal)", "px": PX, "maps": checks, "aging": age_stats,
           "legibility": leg, "fonts": {"Inter": "SIL OFL 1.1 (Blender bundled)",
                                        "DejaVu Sans Mono": "Bitstream Vera licence (Blender bundled)"},
           "gpu_bytes_est": {k: sum(c["gpu_bytes_est"][k] for c in checks) for k in ("compressed", "uncompressed_rgba8")},
           "fails": lay_fails + leg_fails + [f"{c['role']}: {f}" for c in checks for f in c["fails"]]}
    M.write_json(os.path.join(OUT, "report.json"), rep)
    print("MARKS", rep["fails"], len(lay), "regions", "legibility kept min",
          min(v["kept"] for v in leg.values()), "chips", age_stats)


FONT, CLS, TEXT = {}, {}, set()
if __name__ == "__main__":
    main()
