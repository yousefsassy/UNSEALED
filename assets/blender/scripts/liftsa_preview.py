"""#076B review renders (Blender previews, never Roblox captures): the new meshes with the uploaded material library, alone and in
both rooms at their real size, under neutral, cold, amber and flashlight-like light.

  blender -b --factory-startup --python assets/blender/scripts/liftsa_preview.py [-- view_mode ...]
Writes docs/screenshots/M7_P3_liftsa_076B/views/*.jpg and, without arguments, assets/blender/materials/Preview_LiftSA_076.blend.
"""

import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import corridor_board as C  # noqa: E402
import kit_lib as K  # noqa: E402
import liftsa_build as L  # noqa: E402
import mat_board as MB  # noqa: E402

SHOTS = os.path.join(L.ROOT, "docs", "screenshots", "M7_P3_liftsa_076B", "views")
SRC = {}
LIB = {"UNS_L6_DarkRust": "L6_DarkRust", "UNS_L7_GalvanisedSteel": "L7_GalvanisedSteel", "UNS_L7_BareSteel": "L7_BareSteel"}


def b(p):
    """Roblox world (X, Y, Z) -> preview (floor at 0)."""
    return Vector((-p[0], p[2], p[1] + 100))


def look(finish, hx=None):
    _, var, col = L.FINISH[finish]
    hx = hx or col
    return C.plain(hx, .6) if not var else C.PAINT(hx) if var == "UNS_L7_PaintedSteel" else C.mat(LIB[var], hx)


def part(col, size, pos, name, tint="#FFFFFF", m=None, cyl=None, rot=None):
    c, s = b(pos), (size[0], size[2], size[1])
    return C.slab(col, [a - d / 2 for a, d in zip(c, s)], [a + d / 2 for a, d in zip(c, s)], name, tint, m, rot, cyl)


def place(col, name, pos, yaw=0, hx=None, scale=(1, 1, 1)):
    o = SRC["LSA_" + name].copy()
    o.matrix_world = Matrix.Translation(b(pos)) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Diagonal((scale[0], scale[2], scale[1], 1))
    o.material_slots[0].link = "OBJECT"
    o.material_slots[0].material = look(next(f for f in L.FINISH if o.data.materials[0].name.endswith("_" + f)), hx)
    col.objects.link(o)
    return o


def label(col, text, pos, rz, size, hx, emit=0):
    d = bpy.data.curves.new(text, "FONT")
    d.body, d.size, d.align_x, d.align_y = text, size, "CENTER", "CENTER"
    d.materials.append(C.plain(hx, .7, emit))
    o = bpy.data.objects.new("Text", d)
    o.matrix_world = Matrix.Translation(b(pos)) @ Matrix.Rotation(math.radians(rz), 4, "Z") @ Matrix.Rotation(math.radians(90), 4, "X")
    col.objects.link(o)


def lens(col, src, pos, hx, scale=1.0, rot=None):
    for s in ("Housing", "Lens"):
        o = SRC[f"Kit_Lamp_{src}_{s}"].copy()
        o.matrix_world = Matrix.Translation(b(pos)) @ (rot or Matrix.Identity(4)) @ Matrix.Scale(scale, 4)
        o.material_slots[0].link = "OBJECT"
        o.material_slots[0].material = C.plain(hx, .4, 5) if s == "Lens" else C.mat("L7_GalvanisedSteel", "#5E5E5C")
        col.objects.link(o)


CONC, DAMP, FLOOR, CEIL, BAND = "L1_FormworkConcrete", "L1D_DampConcrete", "L3_WornFloor", "L4_CeilingConcrete", "L2_PaintedBand"
DOWN = Matrix.Rotation(math.radians(90), 4, "X")


def lift(col):
    P = lambda *a, **k: part(col, *a, **k)  # noqa: E731
    P((28, 2, 16), (0, -101, -8), FLOOR)
    P((24, 2, 24), (0, -101, 12), "L7_GalvanisedSteel", "#4A4C4C")
    for s in (-1, 1):
        P((2, 14, 14), (s * 13, -93, -7), CONC)
        P((2, 60, 26), (s * 13, -70, 11), DAMP)
        P((9, 14, 2), (s * 9.5, -93, -15), CONC)
        P((.06, 4, 14), (s * 11.97, -98, -7), BAND, "#C9D9EA")
        P((.3, 3.5, 19.2), (s * 9.6, -98.25, 12), "L7_GalvanisedSteel", "#40423F")
        P((3.3, 3.5, .3), (s * 7.95, -98.25, 2.4), "L7_GalvanisedSteel", "#40423F")
        P((.8, .8, 19.2), (s * 9.6, -84.4, 12), "L6_DarkRust")
        for y in (-93, -89):
            P((.3, .3, 19.2), (s * 9.6, y, 12), "L6_DarkRust")
            P((3.3, .3, .3), (s * 7.95, y, 2.4), "L6_DarkRust")
        P((.5, 59, .3), (s * 11.5, -70.5, 12), "L7_BareSteel", "#8C8C8C")
        lens(col, "Cage", (s * 11.95, -89, 1.5), "#E0201C", 1, Matrix.Rotation(math.radians(90 * s), 4, "Z"))
    P((28, 60, 2), (0, -70, 25), DAMP)
    P((28, 44, 2), (0, -62, -1), DAMP)
    P((10, 4, 2), (0, -88, -15), CONC)
    P((28, 2, 16), (0, -85, -8), CEIL)
    P((19.2, 3.5, .3), (0, -98.25, 21.6), "L7_GalvanisedSteel", "#40423F")
    for y in (-93, -89):
        P((19.2, .3, .3), (0, y, 21.6), "L6_DarkRust")
    for z in (2.4, 21.6):
        P((20, .8, .8), (0, -84.4, z), "L6_DarkRust")
    P((5.2, .72, .05), (0, -88.32, 2.0), None, m=C.PAINT("#A8793A"))
    label(col, "FREIGHT LIFT B-2", (0, -88.32, 1.95), 0, .5, "#14140F")
    P((.2, 1.2, .2), (-8.2, -94.4, 2.6), None, m=C.PAINT("#781E1A"), rot=(-25, 0, 0))
    P((.36, .36, .36), (-8.2, -93.78, 2.89), None, m=C.plain("#1A1A1A", .4))
    P((.18, 9.4, .18), (-8.65, -89.8, 2.72), "L7_GalvanisedSteel", "#7A7A7A", cyl="Z")
    for i in range(-3, 4):
        P((1.1, .04, .8), (2.2 * i, -99.98, -.6), None, m=C.plain("#7D6236" if i % 2 == 0 else "#141416", .8))
    lens(col, "Cage", (0, -87, 12), "#D8DCD8", 1.3, DOWN)
    lens(col, "Cage", (0, -86.15, -6), "#BE762C", 1.9, DOWN)
    P((.16, 3, .16), (0, -85.5, 12), "L7_GalvanisedSteel", "#7A7A7A", cyl="Z")
    P((.8, 46, .8), (-4.6, -63.5, 1), "L9_AgedSteamPipe", cyl="Z")
    P((10, 10, .1), (0, -95, -16), None, m=C.plain("#030405", 1))
    P((28, .1, 26), (0, -39, 12), None, m=C.plain("#030405", 1))
    for e in L.LAYOUT["FreightElevator"]:
        place(col, *e)


def antechamber(col):
    P = lambda *a, **k: part(col, *a, **k)  # noqa: E731
    P((40, 2, 30), (0, -101, -135), FLOOR, "#A4ACB4")
    P((14, 2, 20), (0, -101, -110), FLOOR, "#A4ACB4")
    P((14, 2, 20), (0, -87, -110), CEIL)
    P((40, 2, 30), (0, -85, -135), CEIL)
    T = "#F0F6FF"
    for s in (-1, 1):
        P((2, 12, 20), (s * 6, -94, -110), CONC, T)
        P((15, 14, 2), (s * 12.5, -93, -121), CONC, T)
        P((12, 14, 2), (s * 13.2, -93, -151), CONC, T)
        P((.06, 4, 20), (s * 4.97, -98, -110), BAND, "#BFD0E4")
        P((13, 4, .06), (s * 11.5, -98, -122.03), BAND, "#BFD0E4")
        P((1.2, 12.5, .8), (s * 6.6, -93.75, -149.6), None, m=C.PAINT("#7E2C24"))
        P((.8, 10, 1), (s * 4.6, -95, -110), None, m=C.PAINT("#55616B"))
        P((.2, 3, .2), (s * 4.1, -98.5, -109.4), None, m=C.plain("#8A6C38", .7))
    P((10, 4, 2), (0, -88, -121), CONC, T)
    P((2, 14, 28), (19, -93, -136), CONC, T)
    P((.06, 4, 28), (17.97, -98, -136), BAND, "#BFD0E4")
    P((2, 14, 16), (-19, -93, -130), CONC, T)
    P((.06, 4, 16), (-17.97, -98, -130), BAND, "#BFD0E4")
    P((2, 14, 4), (-19, -93, -148), CONC, T)
    P((2, 4, 8), (-19, -88, -142), CONC, T)
    P((14.4, 1.2, .8), (0, -87.4, -149.6), None, m=C.PAINT("#7E2C24"))
    P((10, .8, 1), (0, -89.6, -110), None, m=C.PAINT("#55616B"))
    P((7.6, .74, .05), (0, -89.6, -109.47), None, m=C.PAINT("#27313A"))
    label(col, "SECURITY ANTECHAMBER", (0, -89.6, -109.43), 180, .52, "#C8CCCC")
    P((8, 3.5, .6), (14, -98.25, -133.7), BAND, "#BFD0E4")
    P((.6, 3.5, 4), (10.3, -98.25, -131.7), BAND, "#BFD0E4")
    P((8.3, .12, .94), (14, -96.46, -133.7), "L7_BareSteel", "#8C8C8C")
    P((.94, .12, 3.5), (10.3, -96.46, -131.45), "L7_BareSteel", "#8C8C8C")
    P((.1, 1.4, 2.2), (15.6, -97.2, -128), None, m=C.plain("#0F3D1C", .3, .12))
    label(col, "SECURITY ANTECHAMBER", (15.54, -96.72, -128), 90, .165, "#5BE36B", .5)
    P((.04, .02, 1.8), (15.54, -96.9, -128), None, m=C.plain("#5BE36B", .5, .5))
    P((.1, .3, .3), (15.6, -98.4, -129.1), None, m=C.plain("#E8A64A", .5, 4))
    P((1.0, .05, 1.5), (16.55, -96.95, -132.1), None, m=C.plain("#8F8A78", .8))
    P((.3, .34, .3), (17.4, -96.8, -131.2), None, m=C.plain("#9A9C98", .5), cyl="Z")
    P((.6, .3, .8), (17.5, -94.4, -128.15), "L7_GalvanisedSteel", "#3A3C3E")
    P((.4, .08, .6), (17.45, -94.58, -128.15), None, m=C.plain("#FFCF96", .5, 6))
    P((6, .3, .4), (0, -86.25, -136), None, m=C.plain("#98B6C6", .4, 6))
    P((.4, .3, 6), (0, -88.25, -105), None, m=C.plain("#98B6C6", .4, 6))
    lens(col, "Cage", (0, -87.45, -149.2), "#E0201C", 1.3, Matrix.Rotation(math.pi, 4, "Z"))
    for x in (-4.2, 4.2):
        P((.16, .02, 28), (x, -99.99, -136), None, m=C.plain("#3E4447", .8))
    P((14, 14, .1), (0, -93, -152), None, m=C.plain("#060303", 1))
    P((.1, 10, 8), (-20, -95, -142), None, m=C.plain("#030405", 1))
    for e in L.LAYOUT["SecurityAntechamber"]:
        place(col, *e)


# view -> (room, Roblox eye, Roblox target, lens mm)
CAMS = {
    "FE_car": ("lift", (0, -94.8, 20.5), (0, -93.6, 0), 19), "FE_spawn": ("lift", (4.5, -95, 14), (-2, -95.5, 0), 21),
    "FE_landing": ("lift", (0, -95, -13.4), (0, -93, 6), 19), "FE_control": ("lift", (-5.9, -93.6, 7.0), (-8.1, -95.0, 2.8), 32),
    "FE_shaft": ("lift", (2, -95, 17), (-1, -74, 6), 18), "FE_landingE": ("lift", (-4, -95, -10), (11, -96, -7), 24),
    "SA_entry": ("sa", (0, -95, -100.5), (0, -93.2, -115), 22), "SA_booth": ("sa", (3.5, -95, -141.5), (14, -96, -132), 24),
    "SA_lockers": ("sa", (-9.5, -95, -125.8), (-17.5, -96.6, -130), 21), "SA_terminal": ("sa", (12.2, -95.2, -128.9), (16, -97.4, -128.6), 24),
    "SA_axis": ("sa", (0, -95, -123.5), (0, -94.5, -150), 21), "SA_guide": ("sa", (0.5, -95, -103), (-4.6, -95.4, -110), 26)}


def lights(col, view, mode):
    room, eye, tgt, _ = CAMS[view]
    A = lambda kind, pos, e, hx, to=None, **k: C.light(col, kind, b(pos), e, hx, b(to) if to else None, **k)  # noqa: E731
    if mode == "neutral":
        A("AREA", (0, -87, 14) if room == "lift" else (0, -87, -132), 1500, "#FFFFFF", (0, -100, 13) if room == "lift" else (0, -100, -132), size=9)
        A("AREA", (0, -87.5, -7) if room == "lift" else (0, -88.8, -104), 700, "#FFFFFF", (0, -100, -7) if room == "lift" else (0, -100, -104), size=6)
        A("AREA", eye, 160, "#FFFFFF", tgt, size=3)
        return
    k = .3 if mode == "flash" else 1
    if room == "lift":  # approximates the proposal's five lamps; amber = the departure tint on all of them
        t = lambda c: "#E8A64A" if mode == "amber" else c  # noqa: E731
        A("POINT", (0, -87.7, 12), 520 * k, t("#C8CCC8"), size=.3)
        A("SPOT", (0, -41, 12), 26000 * k, t("#7FB8D9"), (0, -100, 12), angle=110)
        A("POINT", (0, -87.2, -6), 420 * k, t("#BE762C"), size=.4)
        for s in (-1, 1):
            A("POINT", (s * 11.2, -89, 1.5), 40 * k, t("#E0201C"))
    else:
        h = "#E8A64A" if mode == "amber" else "#98B6C6"
        A("AREA", (0, -86.6, -136), 1500 * k, h, (0, -100, -136), size=5)
        A("AREA", (0, -88.7, -105), 420 * k, h, (0, -100, -105), size=4)
        A("SPOT", (17.2, -94.7, -128.4), 160 * k, "#FFBF7A", (15.4, -99, -128.6), angle=110)
        A("POINT", (0, -88, -148.3), 260 * k, "#E0201C")
        A("POINT", (14.9, -96.6, -128), 5 * k, "#5BE36B")
    if mode == "flash":
        A("SPOT", (eye[0] + .4, eye[1] - .4, eye[2]), 3000, "#F2F0E6", tgt, angle=60)


HERO = ["CarColumn", "Crosshead", "FoldedGate", "MeshPanel", ("ControlStation", "ControlHardware"), "RelayCabinet", "Crate", "GateHeader",
        "Locker", ("LockerOpen",), "BoothFrame", "BoothPanel", "Desk", ("Console", "ConsoleKeys"), "ShutterBox", "ShutterGuide"]


def shoot(sc, path, loc, tgt, mm, res):
    cam = sc.camera
    cam.location, cam.data.lens = loc, mm
    cam.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    sc = K.reset()
    for f in ("Kit_LiftSA_076", "Kit_Lamp"):
        with bpy.data.libraries.load(os.path.join(L.KIT, f + ".blend")) as (s, d):
            d.objects = [o for o in s.objects if o.startswith(("LSA_", "Kit_Lamp_")) and "." not in o]
        SRC.update({o.name: o for o in d.objects if o})
    rooms = {}
    for n, fn in (("lift", lift), ("sa", antechamber), ("hero", None)):
        rooms[n] = bpy.data.collections.new(n)
        sc.collection.children.link(rooms[n])
        if fn:
            fn(rooms[n])
    sc.render.engine = K.engine_eevee()
    sc.eevee.taa_render_samples = 48
    sc.eevee.use_raytracing = True
    sc.view_settings.view_transform = "Standard"
    sc.render.image_settings.file_format, sc.render.image_settings.quality = "JPEG", 92
    sc.world = bpy.data.worlds.new("W")
    sc.world.use_nodes = True
    bg = next(n for n in sc.world.node_tree.nodes if n.type == "BACKGROUND")
    sc.camera = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(sc.camera)
    os.makedirs(SHOTS, exist_ok=True)

    def lit(fn):
        tmp = bpy.data.collections.new("Lights")
        sc.collection.children.link(tmp)
        fn(tmp)
        return tmp

    def drop(tmp):
        for o in list(tmp.objects):
            bpy.data.objects.remove(o)
        bpy.data.collections.remove(tmp)

    for view in CAMS:
        for mode in ("neutral", "cold", "amber", "flash"):
            if argv and f"{view}_{mode}" not in argv:
                continue
            for n, c in rooms.items():
                c.hide_render = n != CAMS[view][0]
            tmp = lit(lambda t: lights(t, view, mode))  # noqa: B023
            bg.inputs["Color"].default_value, bg.inputs["Strength"].default_value = (.45, .5, .58, 1), .45 if mode == "neutral" else .06
            _, eye, tgt, mm = CAMS[view]
            sc.view_settings.exposure = 0 if mode == "neutral" else 2.0 if CAMS[view][0] == "lift" else 1.6  # to the brightness of the approved L21 boards
            shoot(sc, os.path.join(SHOTS, f"{view}_{mode}.jpg"), b(eye), b(tgt), mm, (960, 540))
            drop(tmp)
    sc.view_settings.exposure = 0.7
    for i, h in enumerate(HERO):  # each hero asset alone, three-quarter front, neutral key and fill
        names = (h,) if isinstance(h, str) else h
        if argv and "hero" not in argv and names[0] not in argv:
            continue
        for n, c in rooms.items():
            c.hide_render = n != "hero"
        objs = [place(rooms["hero"], n, (0, -100, 0)) for n in names]
        bpy.context.view_layer.update()
        mn, mx = K.bounds(objs)
        c, rad = (mn + mx) / 2, (mx - mn).length / 2
        a = math.radians(-32 if names[0] not in ("LockerOpen", "ShutterGuide") else 32)
        d = Vector((math.sin(a) * .95, -math.cos(a) * .95, .3))
        tmp = lit(lambda t: [C.light(t, "AREA", c + Vector(v) * rad * 2, e * rad * rad, "#FFFFFF", c, size=rad * s)  # noqa: B023
                             for v, e, s in (((-.8, -1, 1.2), 95, .8), ((1.3, -.8, .2), 26, 1.5), ((.3, 1.2, 1), 60, 1))])
        bg.inputs["Color"].default_value, bg.inputs["Strength"].default_value = (.2, .21, .23, 1), .5
        shoot(sc, os.path.join(SHOTS, f"hero_{names[0]}.jpg"), c + d * rad * 3.1, c, 50, (640, 640))
        drop(tmp)
        for o in objs:
            bpy.data.objects.remove(o)
    sc.view_settings.exposure = 0
    if not argv or argv == ["save"]:  # an openable scene: both rooms side by side, neutral light, one camera per view
        for v, (room, eye, tgt, mm) in CAMS.items():
            o = bpy.data.objects.new("CAM_" + v, bpy.data.cameras.new(v))
            o.location, o.data.lens = b(eye), mm
            o.rotation_euler = (b(tgt) - b(eye)).to_track_quat("-Z", "Y").to_euler()
            rooms[room].objects.link(o)
        for c in rooms.values():
            c.hide_render = False
        lit(lambda t: (lights(t, "FE_car", "neutral"), lights(t, "SA_axis", "neutral")))
        bg.inputs["Strength"].default_value = .45
        sc.camera = bpy.data.objects["CAM_SA_booth"]
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(MB.MAT_DIR, "Preview_LiftSA_076.blend"))
    print("PREVIEW done")


if __name__ == "__main__":
    main()
