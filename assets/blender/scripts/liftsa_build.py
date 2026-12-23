"""UNSEALED #076B Freight Elevator and Security Antechamber meshes.

  blender -b --factory-startup --python assets/blender/scripts/liftsa_build.py

Writes assets/blender/kit/Kit_LiftSA_076.blend, assets/export/kit_v076/*.fbx and assets/blender/kit/stats_liftsa_076.json.
Conventions: kit_lib.py (1 unit = 1 stud, front -Y, Roblox offset (X, Y, Z) = (-x, z, y) from the pivot, world-scale UVs at 4 studs per
unit). One mesh = one material = one part. LAYOUT holds every placement for the preview and for the later integration patch.
"""

import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_lib as K  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
OUT, KIT = os.path.join(ROOT, "assets", "export", "kit_v076"), os.path.join(ROOT, "assets", "blender", "kit")

# finish -> (Roblox Material, MaterialVariant already uploaded, Color)
FINISH = {
    "Rust": ("CorrodedMetal", "UNS_L6_DarkRust", "#FFE6D2"),  # what travels
    "Lift": ("Metal", "UNS_L7_PaintedSteel", "#5B5A4E"),  # what stays: old machine grey
    "Station": ("Metal", "UNS_L7_PaintedSteel", "#5C6152"),
    "Relay": ("Metal", "UNS_L7_PaintedSteel", "#5F6A62"),
    "Gate": ("Metal", "UNS_L7_PaintedSteel", "#4A4C44"),
    "CaseA": ("Metal", "UNS_L7_PaintedSteel", "#4A4C3C"),
    "Sec": ("Metal", "UNS_L7_PaintedSteel", "#66727C"),  # cold institutional grey-blue
    "Locker": ("Metal", "UNS_L7_PaintedSteel", "#5D6B70"),
    "Desk": ("Metal", "UNS_L7_PaintedSteel", "#59645F"),
    "Console": ("Metal", "UNS_L7_PaintedSteel", "#6B7168"),
    "Galv": ("Metal", "UNS_L7_GalvanisedSteel", "#7A7A7A"),
    "Mesh": ("Metal", "UNS_L7_GalvanisedSteel", "#5E5E5C"),
    "Bare": ("Metal", "UNS_L7_BareSteel", "#484848"),
    "Worn": ("Metal", "UNS_L7_BareSteel", "#8C8C8C"),  # where hands polish it
    "Rope": ("Metal", "UNS_L7_BareSteel", "#303030"),
    "Dark": ("SmoothPlastic", "", "#0B0C0D"),
    "Keys": ("SmoothPlastic", "", "#26292A"),
}
K.PALETTE.update({k: (m, c, 0, 0.6, 0) for k, (m, _, c) in FINISH.items()})


def bolts(B, key, pts, axis="Y", r=0.045, d=0.05):
    for p in pts:
        B.cyl(key, p, r, d, axis=axis, seg=6)


def prism(B, key, x0, x1, profile):
    """Closed (y, z) profile extruded along x."""
    B.sweep(key, [(x0, 0, 0), (x1, 0, 0)], profile)


def louvres(B, key, x, y, z, w, n, step=0.15):
    for i in range(n):
        B.box(key, (x, y, z - i * step), (w, 0.05, 0.085), rot=(-32, 0, 0))


# ---------------------------------------------------------------- Freight Elevator


def car_column(B, k="Rust"):
    """H section over the hidden 0.8 post. Pivot: post centre (16 high). Splices and stiffeners say it was assembled on site."""
    for s in (-1, 1):
        B.box(k, (0, s * 0.35, 0.03), (0.84, 0.14, 15.8))
    B.box(k, (0, 0, 0.03), (0.14, 0.6, 15.8))
    B.box(k, (0, 0, -7.9), (1.16, 1.16, 0.18), 0.03)
    for s in (-1, 1):
        bolts(B, k, [(s * 0.49, t * 0.49, -7.77) for t in (-1, 1)], "Z", 0.06, 0.09)
        for z in (-1.0, 3.0):  # splice plates where the rails land
            B.box(k, (0, s * 0.435, z), (0.62, 0.05, 0.95))
            bolts(B, k, [(x, s * 0.47, z - x * 1.6) for x in (-0.2, 0.2)], "Y", 0.055, 0.05)
    for z in (-6.9, 1.0, 5.2):
        for s in (-1, 1):
            B.box(k, (s * 0.235, 0, z), (0.33, 0.56, 0.07))


def crosshead(B, k="Rust"):
    """Two channels back to back with the rope hitch, end blocks and roller guide shoes. Pivot: beam centre; spans x."""
    for s in (-1, 1):
        B.box(k, (0, s * 0.56, 0), (20, 0.10, 1.0))
        for z in (-0.45, 0.45):
            B.box(k, (0, s * 0.70, z), (20, 0.18, 0.10))
        for x in (-7.5, -5, -2.5, 2.5, 5, 7.5):
            B.box(k, (x, s * 0.69, 0), (0.08, 0.16, 0.8))
    B.box(k, (0, 0, 0.05), (2.6, 1.02, 1.3), 0.05)
    B.box(k, (0, 0, 0.78), (1.7, 0.9, 0.16), 0.03)
    for x in (-0.5, -0.17, 0.17, 0.5):  # rope sockets
        B.cyl(k, (x, 0, 1.12), 0.10, 0.55, seg=8, r2=0.06)
        B.cyl(k, (x, 0, 0.9), 0.13, 0.10, seg=6)
    for s in (-1, 1):
        B.box(k, (s * 10.35, 0, 0), (0.7, 1.24, 0.9), 0.04)
        for t in (-1, 1):  # guide rollers on the rail
            B.cyl(k, (s * 10.95, t * 0.36, 0), 0.28, 0.16, axis="Z", seg=10)
            B.box(k, (s * 10.85, t * 0.36, 0), (0.5, 0.14, 0.30))
        bolts(B, k, [(s * 9.4, -0.64, z) for z in (-0.22, 0.22)], "Y", 0.07, 0.08)


def gate_header(B, k="Rust"):
    """I beam over the car opening with the sliding gate's track under it. Pivot: centre, sign side -Y."""
    B.box(k, (0, 0, 0), (11.8, 0.12, 1.0))
    for z in (-0.5, 0.5):
        B.box(k, (0, 0, z), (11.8, 0.62, 0.12))
    for x in (-5.6, -3.2, 3.2, 5.6):
        for s in (-1, 1):
            B.box(k, (x, s * 0.18, 0), (0.09, 0.24, 0.9))
    B.box(k, (0, 0.42, -0.70), (11.8, 0.08, 0.26))  # hanging track, car side
    B.box(k, (0, 0.34, -0.81), (11.8, 0.2, 0.05))
    for x in (-4.8, -1.6, 1.6, 4.8):
        B.box(k, (x, 0.31, -0.6), (0.24, 0.3, 0.12))
    for s in (-1, 1):
        B.box(k, (s * 5.84, -0.02, 0), (0.12, 0.7, 1.16))


def folded_gate(B, k="Gate"):
    """Scissor gate pushed open: seven channels, crossed lattice links, pull handle, top rollers. Pivot: stack centre."""
    xs = [-0.75 + 0.25 * i for i in range(7)]
    for i, x in enumerate(xs):
        y = 0.07 if i % 2 else -0.07
        B.box(k, (x, y, 0), (0.09, 0.14, 9.3))
    for n, z in enumerate((-3.6, -1.8, 0, 1.8, 3.6)):  # steep links: a scissor gate folded to a quarter of its width
        for i in range(6):
            up = 1 if (i + n) % 2 else -1
            B.box(k, ((xs[i] + xs[i + 1]) / 2, -0.17 if up > 0 else 0.17, z), (0.07, 0.035, 1.45), rot=(0, up * 10, 0))
    for i in (0, 3, 6):
        B.cyl(k, (xs[i], 0, 4.68), 0.10, 0.12, axis="Y", seg=8)
    B.box(k, (0, 0, -4.66), (1.62, 0.12, 0.07))
    B.box(k, (xs[-1] + 0.02, -0.25, -0.2), (0.06, 0.06, 0.9))
    for z in (-0.6, 0.2):
        B.box(k, (xs[-1] + 0.02, -0.18, z), (0.06, 0.12, 0.06))


def mesh_panel(B, k="Mesh", w=8.8, h=7.3, step=0.78):
    """Woven diamond mesh in a clamped angle frame, at most 600 triangles. Wires are three-sided and lie on two planes."""
    r = 0.038
    for s in (-1, 1):
        n = int((w + h) / 2 / step)
        for i in range(-n, n + 1):
            o = i * step
            x0, x1 = max(-w / 2, o - h / 2), min(w / 2, o + h / 2)
            if x1 - x0 > 0.35:
                B.tube(k, [(x0, s * 0.022, s * (x0 - o)), (x1, s * 0.022, s * (x1 - o))], r, seg=3)
    for s in (-1, 1):
        B.box(k, (s * (w / 2 - 0.05), 0, 0), (0.12, 0.13, h))
        B.box(k, (0, 0, s * (h / 2 - 0.05)), (w - 0.22, 0.13, 0.12))
        for z in (-2.4, 2.4):
            B.box(k, (s * (w / 2 - 0.02), -0.075, z), (0.30, 0.04, 0.34))  # clamp plates onto the columns


def control_station(B, k="Station"):
    """The way home. Cast lever housing on a pedestal over the 1.2 x 1.8 x 0.8 collider. Pivot: collider centre, operator at -Y.
    The game's lever (unchanged) swings about (y 0.75, z 0.56), between the quadrant cheeks of the hardware mesh."""
    B.box(k, (0, 0, -0.02), (1.22, 0.82, 1.62), 0.07)
    B.box(k, (0, 0, 0.84), (1.34, 0.94, 0.13), 0.04)  # lid
    B.box(k, (0, 0, -0.86), (1.34, 0.94, 0.13), 0.04)
    B.box(k, (0, -0.43, -0.03), (0.98, 0.07, 1.30), 0.025)  # inspection cover
    B.box(k, (0, 0.62, 0.42), (0.66, 0.50, 0.66), 0.05)  # lever bearing block behind the box
    prism(B, k, -0.09, 0.09, [(0.38, -0.8), (0.38, 0.12), (0.86, 0.12)])  # web under the block
    B.box(k, (0, 0.02, -2.55), (0.44, 0.40, 3.35), 0.03)  # pedestal
    for s in (-1, 1):
        prism(B, k, s * 0.12 - 0.03, s * 0.12 + 0.03, [(-0.16, -4.28), (-0.44, -4.28), (-0.16, -3.6)])
    B.box(k, (0, 0.02, -4.32), (1.0, 0.94, 0.12), 0.03)
    B.box(k, (-0.45, 0.38, 1.0), (0.28, 0.28, 0.24), 0.03)  # entry of the conduit at world x -8.65


def control_hardware(B, k="Worn"):
    """Bare steel that hands have polished: notched quadrant, pivot, cover screws, latch, blank rating plate, anchor bolts."""
    cy, cz, n = 0.75, 0.56, 8
    for s in (-1, 1):
        x = s * 0.20
        arc = [math.radians(-50 + 100 * i / n) for i in range(n + 1)]  # 0 = up, positive towards the operator (-y)
        prism(B, k, x - 0.03, x + 0.03, [(cy - 0.86 * math.sin(a), cz + 0.86 * math.cos(a)) for a in arc] + [(cy + 0.14, cz - 0.1), (cy - 0.14, cz - 0.1)])
        for a in (-44, -25, 25, 44):  # detent teeth: up and down stops
            t = math.radians(a)
            B.box(k, (x, cy - 0.88 * math.sin(t), cz + 0.88 * math.cos(t)), (0.09, 0.09, 0.09), rot=(a, 0, 0))
    B.cyl(k, (0, cy, cz), 0.11, 0.62, axis="X", seg=10)
    bolts(B, k, [(x, -0.48, z) for x in (-0.41, 0.41) for z in (-0.58, 0.52)], "Y", 0.045, 0.05)
    B.box(k, (0, -0.475, 0.22), (0.62, 0.03, 0.34))  # rating plate, blank
    B.box(k, (0, -0.49, -0.42), (0.10, 0.06, 0.26), 0.015)  # cover latch
    bolts(B, k, [(x, y, -4.23) for x in (-0.38, 0.38) for y in (-0.33,)], "Z", 0.06, 0.08)


def relay_cabinet(B, k="Relay"):
    """Lift controller: two-door relay cabinet over the 2.6 x 4 x 3 collider. Pivot: collider centre."""
    B.box_minmax(k, (-1.22, -1.30, -2.0), (1.22, 1.4, -1.72))  # recessed plinth
    B.box_minmax(k, (-1.3, -1.42, -1.72), (1.3, 1.48, 1.90), 0.03)
    B.box_minmax(k, (-1.36, -1.56, 1.88), (1.36, 1.5, 2.02), 0.03)  # drip roof
    for s in (-1, 1):
        x = s * 0.635
        B.box(k, (x, -1.47, 0.07), (1.21, 0.10, 3.42), 0.035)
        louvres(B, k, x, -1.53, 1.42, 0.78, 4)
        louvres(B, k, x, -1.53, -0.98, 0.78, 4)
        for z in (-1.2, 0.07, 1.34):
            B.cyl(k, (s * 1.27, -1.50, z), 0.045, 0.34, seg=6)
        B.cyl(k, (s * 0.85, 0.2, 2.05), 0.16, 0.12, seg=8)  # cable glands
    B.box(k, (0.18, -1.55, 0.15), (0.16, 0.05, 0.62), 0.015)  # espagnolette handle
    B.box(k, (0.18, -1.60, 0.02), (0.08, 0.07, 0.42), 0.02)
    B.box(k, (-0.63, -1.53, 0.35), (0.62, 0.03, 0.30), 0.01)  # blank label holder


def shaft_steel(B, k="Lift"):
    """One shaft wall's frame, flush on its wall: four channel beams every 9 studs, two stanchions, clip angles. Pivot: wall
    plane, mid height (y -64.5); used on all four walls, so nothing is merged across the open shaft."""
    for z in (-13.5, -4.5, 4.5, 13.5):
        B.box(k, (0, -0.06, z), (24, 0.12, 0.80))
        for s in (-1, 1):
            B.box(k, (0, -0.31, z + s * 0.35), (24, 0.38, 0.10))
        for x in (-11.2, -6.0, 6.0, 11.2):
            B.box(k, (x, -0.28, z), (0.10, 0.32, 0.60))
    for s in (-1, 1):
        for a, b in ((-13.1, -4.9), (-4.1, 4.1), (4.9, 13.1)):
            B.box_minmax(k, (s * 6.0 - 0.2, -0.24, a), (s * 6.0 + 0.2, 0, b))


def upper_door(B, k="Sec"):
    """Closed landing door of the level above: two leaves, frame, sill, toe guard. Pivot: wall plane, door centre."""
    for s in (-1, 1):
        B.box(k, (s * 1.9, -0.09, 0), (3.72, 0.12, 9.0), 0.02)
        B.box(k, (s * 4.05, -0.19, 0), (0.5, 0.38, 9.6))
        for z in (-3.0, -0.2, 2.6):
            B.box(k, (s * 1.9, -0.18, z), (3.3, 0.08, 0.28))
        B.box(k, (s * 0.3, -0.18, 0), (0.18, 0.08, 9.0))
    B.box(k, (0, -0.19, 4.8), (8.6, 0.38, 0.6))
    B.box(k, (0, -0.35, -4.75), (9.0, 0.70, 0.28))
    B.box(k, (0, -0.06, -5.5), (8.2, 0.12, 1.3))


def counterweight(B, k="Bare"):
    """Frame of stacked cast slabs between its own rails. Pivot: rail mid height, wall side +Y."""
    for s in (-1, 1):
        B.box(k, (s * 1.9, 0, 0), (0.10, 0.36, 59))
        B.box(k, (s * 2.0, 0.13, 0), (0.24, 0.08, 59))
        B.box(k, (s * 1.62, 0, 12), (0.18, 0.62, 7.6))
    for i in range(11):
        B.box(k, (0, 0, 8.72 + 0.58 * i), (3.05, 0.60, 0.53))
    for z in (8.25, 15.65):
        B.box(k, (0, 0, z), (3.5, 0.66, 0.26))
    for x in (-0.3, 0.3):
        B.cyl(k, (x, 0, 22.6), 0.06, 13.7, seg=5)
        B.cyl(k, (x, 0, 15.9), 0.11, 0.35, seg=6)


def ropes(B, k="Rope"):
    for x in (-0.5, -0.17, 0.17, 0.5):
        B.cyl(k, (x, 0, 0), 0.065, 41, seg=6)


def pit_cover(B, k="Dark"):
    """Dark floor strips that read as the gap around the car. Flat on the floor."""
    B.box(k, (10.95, 12.8, 0), (2.1, 22.4, 0.03))
    B.box(k, (-10.95, 12.8, 0), (2.1, 22.4, 0.03))
    B.box(k, (0, 23, 0), (19.8, 2, 0.03))


def crate(B, k="CaseA"):
    """Steel transit case over a 4 x 3 x 3 collider: lid seam, corner castings, straps with catches, bail handles, skids."""
    B.box(k, (0, 0, -0.32), (3.80, 2.80, 1.90))
    B.box(k, (0, 0, 1.06), (3.80, 2.80, 0.72), 0.05)
    B.box(k, (0, 0, 0.665), (3.66, 2.66, 0.08))  # seam
    for z in (0.58, 0.75, -1.22):
        B.box(k, (0, 0, z), (3.94, 2.94, 0.09))
    for s in (-1, 1):
        B.box(k, (s * 1.35, 0, -1.39), (0.38, 2.9, 0.22))
        for t in (-1, 1):
            B.box(k, (s * 1.85, t * 1.35, -0.32), (0.26, 0.26, 1.8))
            B.box(k, (s * 1.84, t * 1.34, 1.31), (0.30, 0.30, 0.28), 0.04)
        B.box(k, (s * 1.1, -1.44, 0.66), (0.34, 0.08, 0.50), 0.02)  # catches
        B.box(k, (s * 1.1, -1.49, 0.55), (0.16, 0.05, 0.26))
        B.box(k, (s * 1.94, 0, 0.05), (0.06, 0.95, 0.40))  # handle plate and bail
        B.box(k, (s * 1.98, 0, -0.06), (0.05, 0.70, 0.07))
    B.box(k, (0, -1.43, -0.15), (0.95, 0.04, 0.50), 0.01)  # blank label holder


# ---------------------------------------------------------------- Security Antechamber


def locker_top(B, k):
    prism(B, k, -0.89, 0.89, [(-0.69, 3.2), (0.70, 3.2), (0.70, 3.72), (-0.69, 3.30)])  # sloped, so nothing is stored on it


def locker(B, k="Locker"):
    """Closed locker over the 1.8 x 6.5 x 1.4 collider: frame, recessed gap, pressed door. Front stays 0.12 off the collider."""
    B.box_minmax(k, (-0.82, -0.56, -3.25), (0.82, 0.68, -2.95))  # plinth
    B.box_minmax(k, (-0.89, -0.63, -2.95), (0.89, 0.70, 3.2))
    for s in (-1, 1):
        B.box_minmax(k, (s * 0.89, -0.72, -2.95), (s * 0.82, -0.63, 3.2))
    B.box_minmax(k, (-0.82, -0.72, 3.10), (0.82, -0.63, 3.2))
    B.box_minmax(k, (-0.82, -0.72, -2.95), (0.82, -0.63, -2.84))
    B.box(k, (0, -0.70, 0.13), (1.55, 0.09, 5.82), 0.025)
    for s in (-1, 1):
        B.box(k, (s * 0.52, -0.75, 0.15), (0.10, 0.035, 2.9), 0.015)  # pressed stiffening ribs
    louvres(B, k, 0, -0.752, 2.72, 0.95, 5)
    louvres(B, k, 0, -0.752, -1.85, 0.95, 5)
    locker_top(B, k)


def locker_open(B, k="Locker"):
    """The forced locker, empty, with its door folded back over the neighbour at -X. Real interior: shelf, hook rail, back."""
    B.box_minmax(k, (-0.82, -0.56, -3.25), (0.82, 0.68, -2.95))
    B.box_minmax(k, (-0.84, 0.62, -2.95), (0.84, 0.70, 3.2))
    B.box_minmax(k, (-0.84, -0.70, -2.95), (0.84, 0.62, -2.85))
    B.box_minmax(k, (-0.84, -0.66, 1.72), (0.84, 0.62, 1.78))
    for s in (-1, 1):
        B.box_minmax(k, (s * 0.89, -0.70, -2.95), (s * 0.84, 0.70, 3.2))
        B.box_minmax(k, (s * 0.84, -0.72, -2.85), (s * 0.77, -0.66, 3.10))
    B.box_minmax(k, (-0.84, -0.72, 3.10), (0.84, -0.66, 3.2))
    B.box(k, (0, 0.56, 1.45), (1.5, 0.08, 0.14))
    B.box(k, (0.79, -0.77, 0.32), (0.13, 0.04, 0.42), rot=(18, 0, -24))  # strike lip peeled outwards
    locker_top(B, k)
    lean = 1.4  # the door sags on its hinges
    a = math.radians(lean)

    def d(x, y, z, size, bevel=0.0):
        cx, cz = -1.72, 0.10
        B.box(k, (cx + x * math.cos(a) + z * math.sin(a), y, cz - x * math.sin(a) + z * math.cos(a)), size, bevel, rot=(0, lean, 0))

    d(0, -0.815, 0, (1.52, 0.035, 5.78))
    for s in (-1, 1):
        d(s * 0.735, -0.848, 0, (0.05, 0.065, 5.78))
        d(0, -0.848, s * 2.865, (1.42, 0.065, 0.05))
    d(0.05, -0.848, 0, (0.24, 0.05, 5.6))  # inner stiffener
    d(-0.55, -0.85, 0.1, (0.05, 0.05, 5.2))  # lock rod
    for z in (-2.3, 0.15, 2.3):
        d(-0.55, -0.85, z, (0.16, 0.06, 0.12))
    for i in range(4):
        for z in (2.5, -1.95):
            d(0.42, -0.838, z - 0.14 * i, (0.42, 0.03, 0.05))
            d(-0.23, -0.838, z - 0.14 * i, (0.26, 0.03, 0.05))


def locker_trim(B, k="Worn"):
    """Bare-metal fittings of the whole bank in one flush mesh: handles, hinges, card frames (blank), hooks. Pivot: middle locker."""
    for x in (-3.8, -1.9, 0.0):
        B.box(k, (x + 0.60, -0.765, 0.30), (0.17, 0.05, 0.74), 0.015)
        B.box(k, (x + 0.60, -0.82, 0.22), (0.08, 0.07, 0.44), 0.02)
        B.cyl(k, (x + 0.60, -0.80, 0.56), 0.05, 0.04, axis="Y", seg=8)
        for z, h in ((1.62, 0.03), (1.36, 0.03)):
            B.box(k, (x, -0.76, z), (0.56, 0.035, h))
        for s in (-1, 1):
            B.box(k, (x + s * 0.265, -0.76, 1.49), (0.03, 0.035, 0.24))
        for z in (-2.2, 0.13, 2.5):
            B.cyl(k, (x - 0.80, -0.745, z), 0.032, 0.36, seg=6)
    x = 3.8
    for z in (-2.2, 0.13, 2.5):
        B.cyl(k, (x - 0.84, -0.79, z), 0.035, 0.36, seg=6)
    for dx in (-0.45, 0.0, 0.45):
        B.box(k, (x + dx, 0.45, 1.42), (0.05, 0.16, 0.05))
        B.box(k, (x + dx, 0.38, 1.47), (0.05, 0.04, 0.14))


def booth_frame(B, k="Sec"):
    """Guard window over the 8 x 5 x 0.2 glass: posts, transom, glazing beads, speech grille, document tray. Pivot: sill, centre."""
    for x, w in ((3.78, 0.44), (0.0, 0.20), (-3.88, 0.24)):
        B.box_minmax(k, (x - w / 2, -0.24, 0.14), (x + w / 2, 0.24, 4.80), 0.02)
    B.box_minmax(k, (-4, -0.27, 4.80), (4, 0.27, 5.18), 0.03)
    B.box_minmax(k, (-4, -0.27, 0.0), (4, 0.27, 0.16), 0.02)
    for s in (-1, 1):
        for x0, x1 in ((-3.76, -0.1), (0.1, 3.56)):
            B.box_minmax(k, (x0, s * 0.10, 0.16), (x1, s * 0.17, 0.30))
            B.box_minmax(k, (x0, s * 0.10, 4.66), (x1, s * 0.17, 4.80))
            B.box_minmax(k, (x0, s * 0.10, 1.42), (x1, s * 0.18, 1.58))
            for x in (x0 + 0.05, x1 - 0.05):
                B.box_minmax(k, (x - 0.05, s * 0.10, 0.30), (x + 0.05, s * 0.17, 4.66))
        B.cyl(k, (1.83, s * 0.13, 2.65), 0.46, 0.08, axis="Y", seg=14)  # speech plate
        for i in range(3):
            B.box(k, (1.83, s * 0.18, 2.45 + 0.2 * i), (0.60 if i == 1 else 0.5, 0.03, 0.07))
    B.box(k, (1.83, 0, 0.36), (1.70, 0.44, 0.10), 0.02)  # tray hood
    for s in (-1, 1):
        B.box(k, (1.83 + s * 0.8, 0, 0.24), (0.10, 0.44, 0.2))


def booth_panel(B, k="Sec"):
    """4 x 3.5 pressed steel cladding for the booth half walls, 0.13 deep. Pivot: wall plane, floor, centre."""
    B.box_minmax(k, (-2, -0.05, 0.0), (2, 0, 3.48))
    B.box(k, (0, -0.07, 1.98), (3.44, 0.06, 2.30), 0.03)  # raised field
    B.box(k, (0, -0.105, 1.98), (2.96, 0.03, 1.86), 0.012)
    B.box_minmax(k, (-2, -0.12, 0.0), (2, -0.05, 0.56), 0.02)  # kick plate
    B.box_minmax(k, (-2, -0.12, 3.30), (2, -0.05, 3.48), 0.02)
    for s in (-1, 1):
        B.box_minmax(k, (s * 2, -0.09, 0.56), (s * 1.88, -0.05, 3.30))
    bolts(B, k, [(x, -0.125, 0.28) for x in (-1.8, -0.6, 0.6, 1.8)] + [(s * 1.61, -0.105, z) for s in (-1, 1) for z in (0.95, 3.02)], "Y", 0.04, 0.03)


def desk(B, k="Desk"):
    """Steel pedestal desk over the 2.6 x 3 x 2 collider; user side -Y. Pivot: collider centre."""
    B.box(k, (0, 0, 1.44), (2.68, 2.10, 0.15), 0.045)
    B.box(k, (0, 0.02, 1.32), (2.50, 1.92, 0.10))
    B.box_minmax(k, (0.14, -0.88, -1.32), (1.24, 0.92, 1.28))
    B.box_minmax(k, (0.20, -0.80, -1.5), (1.18, 0.86, -1.32))
    for z, h in ((0.98, 0.44), (0.40, 0.62), (-0.60, 1.26)):
        B.box(k, (0.69, -0.90, z), (1.00, 0.07, h), 0.025)
        B.box(k, (0.69, -0.955, z + h / 2 - 0.13), (0.42, 0.05, 0.06), 0.01)
        B.box(k, (0.69, -0.94, z + h / 2 - 0.24), (0.34, 0.02, 0.10))
    for y in (-0.80, 0.84):  # leg frame on the open side
        B.box(k, (-1.18, y, -0.08), (0.12, 0.14, 2.7))
    B.box(k, (-1.18, 0.02, -1.36), (0.12, 1.5, 0.12))
    B.box_minmax(k, (-1.2, 0.80, -0.55), (0.14, 0.86, 1.28))  # modesty panel
    B.box(k, (-0.52, -0.84, 1.18), (1.20, 0.06, 0.20), 0.015)  # pencil drawer


def console(B, k="Console"):
    """Security terminal cabinet over the 3 x 4 x 1.5 collider. Pivot: collider centre. The game's Screen (x +-1.1, z 0.1 to 1.5,
    front y -0.85) and Lamp (x -1.1, z -0.4) stay visible; the bezel reaches y -0.935, 0.185 in front of the collider."""
    B.box_minmax(k, (-1.36, -0.60, -2.0), (1.36, 0.66, -1.74))  # recessed plinth
    B.box_minmax(k, (-1.5, -0.745, -1.74), (1.5, 0.75, 1.90), 0.05)
    B.box(k, (0, 0.10, 1.94), (2.7, 1.1, 0.10))  # top hood
    F = -0.935
    prism(B, k, -1.46, 1.46, [(-0.74, 1.88), (-0.74, 1.50), (-0.86, 1.50), (F, 1.60), (F, 1.88)])  # bezel, chamfered to the tube
    prism(B, k, -1.46, 1.46, [(-0.74, 0.10), (-0.74, -0.14), (F, -0.14), (F, 0.0), (-0.86, 0.10)])
    for s in (-1, 1):
        B.sweep(k, [(0, 0, 0.10), (0, 0, 1.50)], [(s * 1.10, -0.74), (s * 1.10, -0.86), (s * 1.20, F), (s * 1.46, F), (s * 1.46, -0.74)], up=(0, 1, 0))
    B.box_minmax(k, (-0.76, -0.84, -0.98), (1.42, -0.74, -0.24), 0.025)  # keyboard frame
    B.box_minmax(k, (-1.42, -0.80, -0.68), (-0.82, -0.74, -0.24))  # lamp plate behind the game's Lamp
    B.box(k, (0, -0.775, -1.36), (2.76, 0.07, 0.60), 0.025)  # service panel
    louvres(B, k, -0.45, -0.815, -1.19, 1.5, 4, 0.115)
    B.box_minmax(k, (-0.95, 0.70, 0.10), (0.95, 1.28, 1.70), 0.08)  # tube neck housing towards the wall
    for s in (-1, 1):
        for i in range(3):
            B.box(k, (s * 1.51, 0.18, 1.45 - 0.16 * i), (0.05, 0.85, 0.07), rot=(0, s * 28, 0))
        B.box(k, (s * 1.52, -0.45, 0.2), (0.05, 0.10, 2.6))  # case seam strap
    bolts(B, k, [(x, -0.82, -1.36) for x in (0.62, 1.24)], "Y", 0.05, 0.04)


def console_keys(B, k="Keys"):
    """Dark plastic of the terminal: tube gasket, key caps, space bar, key switch, badge."""
    for s in (-1, 1):
        B.box(k, (0, -0.862, 0.80 + s * 0.675), (2.2, 0.03, 0.05))
        B.box(k, (s * 1.075, -0.862, 0.80), (0.05, 0.03, 1.3))
    for r in range(3):
        for c in range(8):
            B.cyl(k, (-0.52 + 0.215 * c + 0.05 * r, -0.875, -0.38 - 0.155 * r), 0.092, 0.07, axis="Y", seg=4, r2=0.092, rot=(0, 45, 0))
    B.box(k, (0.33, -0.875, -0.855), (1.05, 0.06, 0.09))
    B.box(k, (1.27, -0.87, -0.60), (0.08, 0.05, 0.42))
    B.cyl(k, (0.93, -0.83, -1.36), 0.10, 0.06, axis="Y", seg=10)
    B.box(k, (1.10, -0.93, -0.07), (0.46, 0.02, 0.08))


def shutter_box(B, k="Sec"):
    """Roller shutter housing: folded octagonal hood, joint straps, bearing plates, gear motor. Pivot: drum axis; same both sides."""
    p = [(-0.75, -0.6), (-0.75, 0.30), (-0.45, 0.6), (0.45, 0.6), (0.75, 0.30), (0.75, -0.6)]
    prism(B, k, -4.72, 4.72, p)
    big = [(y * 1.055, z * 1.055) for y, z in p]
    for x in (-3.0, 0.0, 3.0):
        prism(B, k, x - 0.13, x + 0.13, big)
    for s in (-1, 1):
        prism(B, k, s * 4.72, s * 4.98, [(y * 1.10, z * 1.10) for y, z in p])
        bolts(B, k, [(s * 4.85, t * 0.84, z) for t in (-1, 1) for z in (-0.45, 0.0)], "Y", 0.06, 0.08)
        B.box(k, (-1.5, s * 0.765, -0.12), (1.9, 0.05, 0.62), 0.015)  # inspection hatches
        bolts(B, k, [(-1.5 + dx, s * 0.80, -0.12 + dz) for dx in (-0.82, 0.82) for dz in (-0.2, 0.2)], "Y", 0.04, 0.04)
        B.box(k, (0, s * 0.80, -0.62), (9.44, 0.12, 0.07))  # drip edge


def shutter_curtain(B, k="Galv"):
    """The visible end of the raised curtain: interlocking curved slats and the bottom bar. Pivot as the mockup."""
    for i in range(4):
        z = 0.22 - 0.155 * i
        prism(B, k, -4.3, 4.3, [(0.05, z + 0.078), (-0.03, z + 0.078), (-0.10, z), (-0.03, z - 0.066), (0.05, z - 0.066), (-0.02, z)])
    B.box(k, (0, 0, -0.40), (8.6, 0.30, 0.09), 0.02)
    B.box(k, (0, 0, -0.47), (8.6, 0.09, 0.10))
    for x in (-3.0, 3.0):
        B.box(k, (x, 0, -0.32), (0.5, 0.36, 0.08), 0.02)


def shutter_guide(B, k="Sec"):
    """Guide channel wrapped around a 0.8 x 10 x 1 jamb. Pivot: jamb centre; the slot faces +X, 0.17 into the doorway."""
    for s in (-1, 1):
        B.box_minmax(k, (-0.42, s * 0.50, -5), (0.52, s * 0.56, 5))
        B.box_minmax(k, (0.40, s * 0.18, -5), (0.57, s * 0.56, 5), 0.02)
        bolts(B, k, [(-0.1, s * 0.58, z) for z in (-3.6, -1.2, 1.2, 3.6)], "Y", 0.07, 0.06)
        B.box_minmax(k, (-0.42, s * 0.56, -5), (0.55, s * 0.62, -4.1), 0.02)  # shoe, where trolleys hit it
    B.box_minmax(k, (0.40, -0.18, -5), (0.43, 0.18, 5))
    for z in (-2.4, 0.0, 2.4):
        B.box_minmax(k, (-0.44, -0.59, z - 0.12), (0.45, -0.56, z + 0.12))
        B.box_minmax(k, (-0.44, 0.56, z - 0.12), (0.45, 0.59, z + 0.12))


# name -> (builder, budget, triangle budget)
ASSETS = {
    "CarColumn": (car_column, 520), "Crosshead": (crosshead, 860), "GateHeader": (gate_header, 300), "FoldedGate": (folded_gate, 600),
    "MeshPanel": (mesh_panel, 600), "ControlStation": (control_station, 500), "ControlHardware": (control_hardware, 600),
    "RelayCabinet": (relay_cabinet, 700), "ShaftSteel": (shaft_steel, 450), "UpperDoor": (upper_door, 300), "Counterweight": (counterweight, 400),
    "Ropes": (ropes, 100), "PitCover": (pit_cover, 36), "Crate": (crate, 700),
    "Locker": (locker, 600), "LockerOpen": (locker_open, 600), "LockerTrim": (locker_trim, 860), "BoothFrame": (booth_frame, 900),
    "BoothPanel": (booth_panel, 450), "Desk": (desk, 600), "Console": (console, 800), "ConsoleKeys": (console_keys, 600),
    "ShutterBox": (shutter_box, 700), "ShutterCurtain": (shutter_curtain, 300), "ShutterGuide": (shutter_guide, 600),
}
PAIR_BUDGET = {("ControlStation", "ControlHardware"): 900, ("Console", "ConsoleKeys"): 900}

# mesh, Roblox position, yaw (deg), finish override, size factor (Roblox X, Y, Z)
# Reused uploads placed at integration, not listed: Kit_CableTray_Hanger x5, tray, lamps, flanges, elbow, atlas details.
LAYOUT = {
    "FreightElevator": [("CarColumn", (x, -92, z), 90 if abs(x) > 9 and 3 < z < 21 else 0) for x, z in (
        (-9.6, 2.4), (9.6, 2.4), (-9.6, 21.6), (9.6, 21.6), (-6.3, 2.4), (6.3, 2.4), (-9.6, 12), (9.6, 12), (0, 21.6))]
    + [("MeshPanel", (s * 9.6, -92.8, z), 90 * -s) for s in (-1, 1) for z in (7.2, 16.8)]
    + [("MeshPanel", (x, -92.8, 21.6), 180) for x in (-4.8, 4.8)]
    + [("Crosshead", (0, -83.4, 12), 0), ("GateHeader", (0, -88.3, 2.4), 0), ("FoldedGate", (7.7, -95.2, 2.95), 180),
       ("ControlStation", (-8.2, -95.5, 3.1), 180), ("ControlHardware", (-8.2, -95.5, 3.1), 180), ("RelayCabinet", (9.6, -98, -10.5), 90),
       ("ShaftSteel", (-12, -64.5, 12), -90), ("ShaftSteel", (12, -64.5, 12), 90), ("ShaftSteel", (0, -64.5, 24), 0),
       ("ShaftSteel", (0, -64.5, 0), 180, None, (1, 1, 0.6)), ("UpperDoor", (0, -64.4, 0), 180), ("Counterweight", (0, -70.5, 23.4), 0),
       ("Ropes", (0, -61.8, 12), 0), ("PitCover", (0, -99.985, 0), 0), ("Crate", (-9.5, -98.5, -11), 181.5),
       ("Crate", (-9.5, -95.8, -11), 181.5, "#56523F", (0.75, 0.8, 0.8667)), ("Crate", (9.8, -98.8, -6), 91.6, "#56523F", (0.6, 0.8, 0.8)),
       ],
    "SecurityAntechamber": [("Locker", (-17.3, -96.75, z), -90, c) for z, c in ((-125, None), (-126.9, "#59666A"), (-128.8, None), (-130.7, "#606E72"))]
    + [("LockerOpen", (-17.3, -96.75, -132.6), -90), ("LockerTrim", (-17.3, -96.75, -128.8), -90),
       ("BoothFrame", (14, -96.5, -133.7), 0), ("BoothPanel", (12, -100, -134), 0), ("BoothPanel", (16, -100, -134), 0),
       ("BoothPanel", (10, -100, -131.7), 90), ("Desk", (16.9, -98.5, -132), 90), ("Console", (16.4, -98, -128), 90),
       ("ConsoleKeys", (16.4, -98, -128), 90), ("ShutterBox", (0, -88.6, -110), 0), ("ShutterCurtain", (0, -90.2, -110), 0),
       ("ShutterGuide", (-4.6, -95, -110), 180), ("ShutterGuide", (4.6, -95, -110), 0)],
}


def main():
    scene = K.reset()
    stats, fails = [], []
    for name, (fn, budget) in ASSETS.items():
        c = bpy.data.collections.new(f"Kit_{name}_v076")
        scene.collection.children.link(c)
        B = K.Builder("LSA")
        fn(B)
        key = next(iter(B.parts))
        objs = B.finalize(c, {key: name})
        rep = K.asset_report(f"Kit_{name}_v076", objs, budget)
        o = objs[0]
        mn, mx = K.bounds(objs)
        rep |= {"mesh": o.name, "finish": key, "variant": FINISH[key][1], "color": FINISH[key][2], "placed": sum(p[0] == name for r in LAYOUT.values() for p in r),
                "size_rbx": [round(mx.x - mn.x, 4), round(mx.z - mn.z, 4), round(mx.y - mn.y, 4)],
                "centre_rbx": [round(-(mn.x + mx.x) / 2, 4), round((mn.z + mx.z) / 2, 4), round((mn.y + mx.y) / 2, 4)]}
        path = os.path.join(OUT, f"Kit_{name}_v076.fbx")
        K.export_fbx(objs, path)
        o.data.calc_loop_triangles()
        rep["fbx"] = os.path.relpath(path, ROOT).replace("\\", "/")
        rep["fails"] += K.check_fbx(path, {o.name: (len(o.data.loop_triangles), list(mn), list(mx))})["problems"]
        fails += rep["fails"]
        stats.append(rep)
    tris = {s["mesh"][4:]: s["tris"] for s in stats}
    for pair, lim in PAIR_BUDGET.items():
        if sum(tris[p] for p in pair) > lim:
            fails.append(f"{pair}: {sum(tris[p] for p in pair)} > {lim}")
    total = {r: sum(tris[p[0]] for p in v) for r, v in LAYOUT.items()}
    K.write_json(os.path.join(KIT, "stats_liftsa_076.json"), {"assets": stats, "tris_placed": total, "meshes_placed": {r: len(v) for r, v in LAYOUT.items()}, "fails": fails})
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(KIT, "Kit_LiftSA_076.blend"))
    print("[076]", len(stats), "meshes", tris, "placed", total, "FAILS", fails)


if __name__ == "__main__":
    main()
