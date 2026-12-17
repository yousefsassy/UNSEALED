"""UNSEALED PowerRoom pilot kit (M7-P3 #068): build, validate, export and render review views.

Run (repo root):
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup \
      --python assets/blender/scripts/kit_build.py -- [family ...] [--no-render]
Families: switchgear transformer pipe cabletray lamp pilaster junctionbox (default: all).
Writes assets/blender/kit/Kit_<Family>.blend, assets/export/kit/Kit_<Asset>.fbx,
assets/blender/kit/stats_<family>.json and review PNGs in docs/screenshots/M7_P3_kit_pilot/views/.
Asset frame: 1 unit = 1 stud, front -Y, origin = pivot (see the PIVOT note on each builder).
"""

import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_lib as K  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
BLEND_DIR = os.path.join(ROOT, "assets", "blender", "kit")
EXPORT_DIR = os.path.join(ROOT, "assets", "export", "kit")
VIEW_DIR = os.path.join(ROOT, "docs", "screenshots", "M7_P3_kit_refine", "views")  # #068B (v1 views stay in M7_P3_kit_pilot)


def arc(cx, cy, R, a0, a1, n, z=0.0):
    return [
        (cx + R * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + R * math.sin(math.radians(a0 + (a1 - a0) * i / n)), z)
        for i in range(n + 1)
    ]


def square_ring(B, key, cx, cz, outer, inner, y0, y1, bevel=0.0):
    """Square bezel in the XZ plane (front-facing), depth y0..y1."""
    t = (outer - inner) / 2
    yc, d = (y0 + y1) / 2, abs(y1 - y0)
    for sx in (-1, 1):
        B.box(key, (cx + sx * (inner / 2 + t / 2), yc, cz), (t, d, outer), bevel)
    for sz in (-1, 1):
        B.box(key, (cx, yc, cz + sz * (inner / 2 + t / 2)), (inner, d, t), bevel)


# ================================================================ switchgear family


def build_switchgear(B):
    """Kit_Switchgear: 3.2 W x 1.4 D x 7.0 H body (the graybox footprint), lifting eyes to 7.33.
    PIVOT: bottom centre of the footprint (= graybox Switchgear bottom centre). Front -Y.
    Kept clear for the place: functional SwitchgearLamp window at (x -1.0, z 6.2) and the MainBreaker
    area x 0..1.2, z 3.1..4.9 on the lower door (cabinet 1)."""
    fy = -0.7
    B.box_minmax("Trim", (-1.57, fy + 0.06, 0), (1.57, 0.7, 0.3), bevel=0.02)  # plinth
    B.box_minmax("Paint", (-1.6, fy, 0.3), (1.6, 0.7, 6.86), bevel=0.03)  # body
    B.box_minmax("Paint", (-1.65, fy - 0.08, 6.84), (1.65, 0.72, 7.0), bevel=0.025)  # canopy (drip edge)
    B.box_minmax("Trim", (-1.62, fy - 0.03, 6.8), (1.62, 0.7, 6.84))  # shadow line under the canopy
    B.box_minmax("Paint", (-1.48, fy - 0.04, 0.42), (1.42, fy + 0.01, 5.45), bevel=0.018)  # lower door
    B.box_minmax("Paint", (-1.48, fy - 0.04, 5.56), (1.42, fy + 0.01, 6.76), bevel=0.018)  # instrument panel
    for sx in (-1, 1):  # side stiffener panels
        B.box("Paint", (sx * 1.61, 0.0, 3.6), (0.03, 1.05, 5.9))
    # hinges (right edge, door hangs on the viewer's right)
    for z, h in ((1.15, 0.42), (4.75, 0.42), (6.16, 0.3)):
        B.cyl("Trim", (1.5, fy - 0.05, z), 0.045, h, seg=8, bevel=0.01)
    # door handle, escutcheon and key lock (viewer's left)
    B.box("Trim", (-1.2, fy - 0.052, 3.05), (0.17, 0.03, 0.6), bevel=0.01)
    B.cyl("Trim", (-1.2, fy - 0.1, 3.24), 0.065, 0.08, axis="Y", seg=8, bevel=0.01)
    B.box("Trim", (-1.2, fy - 0.15, 3.03), (0.09, 0.05, 0.44), bevel=0.012)
    B.cyl("Trim", (-1.2, fy - 0.06, 2.62), 0.045, 0.05, axis="Y", seg=8)
    # louvre bank: dark backing, painted frame, pressed slats
    B.box("Trim", (0.0, fy - 0.045, 1.2), (1.66, 0.02, 0.92))
    for sx in (-1, 1):
        B.box("Paint", (sx * 0.855, fy - 0.07, 1.2), (0.05, 0.06, 1.02), bevel=0.01)
    for sz in (-1, 1):
        B.box("Paint", (0.0, fy - 0.07, 1.2 + sz * 0.485), (1.76, 0.06, 0.05), bevel=0.01)
    for i in range(6):
        B.box("Paint", (0.0, fy - 0.075, 0.82 + i * 0.152), (1.66, 0.12, 0.022), rot=(40, 0, 0))
    # instrument panel: functional lamp window (open), one dead indicator, two analog meters, label strip
    square_ring(B, "Trim", -1.0, 6.2, 0.42, 0.27, fy - 0.04, fy - 0.1)
    square_ring(B, "Trim", -1.0, 5.8, 0.36, 0.24, fy - 0.04, fy - 0.09)
    B.box("Trim", (-1.0, fy - 0.06, 5.8), (0.25, 0.04, 0.25), bevel=0.01)  # dead lens (#068B: in Trim, was its own Glass mesh)
    for mx, ang in ((-0.2, 28), (0.75, -12)):
        square_ring(B, "Trim", mx, 6.18, 0.64, 0.5, fy - 0.04, fy - 0.11)
        B.box("Trim", (mx, fy - 0.05, 6.18), (0.5, 0.02, 0.5))
        B.cyl("Face", (mx, fy - 0.065, 6.18), 0.22, 0.02, axis="Y", seg=12)
        B.box("Trim", (mx, fy - 0.08, 6.18 + 0.08), (0.022, 0.01, 0.17), rot=(0, ang, 0))
        B.cyl("Trim", (mx, fy - 0.082, 6.18), 0.03, 0.02, axis="Y", seg=6)
    B.box("Face", (0.27, fy - 0.047, 5.71), (0.86, 0.015, 0.13))
    B.box("Face", (-0.55, fy - 0.047, 4.85), (0.62, 0.015, 0.26))  # rating plate
    # top: lifting eyes, cable gland box with conduit hub (conduit runs connect here)
    for sx in (-1, 1):
        B.box("Trim", (sx * 1.2, 0.0, 7.02), (0.3, 0.2, 0.04))
        B.ring("Trim", (sx * 1.2, 0.0, 7.18), 0.12, 0.032, axis="Y", seg=8, rseg=4)
    B.box("Trim", (0.55, 0.2, 7.09), (0.55, 0.42, 0.18), bevel=0.02)
    B.cyl("Trim", (0.55, 0.2, 7.21), 0.16, 0.06, seg=10)
    B.cyl("Trim", (0.55, 0.2, 7.33), 0.12, 0.2, seg=10)
    return {"Paint": "Body", "Trim": "Trim", "Face": "Face"}


def build_breaker_surround(B):
    """Kit_BreakerSurround: safety-yellow backplate + label for the MainBreaker plate (1.2 x 1.8).
    PIVOT: centre of the plate footprint on the mounting surface (y = 0), front -Y.
    Place at the MainBreaker Plate centre, on the cabinet door surface."""
    B.box("Safety", (0, -0.015, 0), (1.5, 0.03, 2.1), bevel=0.012)
    B.box("Face", (0, -0.035, -1.2), (0.9, 0.015, 0.16))
    # lockout hasp: bracket and hinged loop beside the plate (viewer's left)
    B.box("Trim", (-0.86, -0.05, 0.25), (0.1, 0.07, 0.3), bevel=0.01)
    B.ring("Trim", (-0.86, -0.1, 0.05), 0.09, 0.022, axis="Y", seg=8, rseg=4)
    return {"Safety": "Surround", "Face": "Label", "Trim": "Hasp"}


# ================================================================ transformer


def build_transformer(B, top=5.3):
    """Kit_Transformer: oil-cooled, finned; footprint 6.0 W x 4.0 D (fits both graybox transformers), tank top
    at `top` (5.3), bushings to about 7.1. PIVOT: bottom centre. Front -Y; cable box on the -X end.
    #068B: geometry unchanged; Body paler aged grey-green, Trim became Wear (CorrodedMetal: skid, bolts, hardware)."""
    for sy in (-1, 1):  # base skid: two I-beams, end cross channels
        y = sy * 1.3
        B.box("Wear", (0, y, 0.025), (6.0, 0.38, 0.05))
        B.box("Wear", (0, y, 0.425), (6.0, 0.38, 0.05))
        B.box("Wear", (0, y, 0.225), (6.0, 0.05, 0.35))
    for sx in (-1, 1):
        B.box("Wear", (sx * 2.82, 0, 0.25), (0.28, 2.2, 0.3), bevel=0.015)
    # tank, cover, bottom flange band, end stiffeners
    B.box_minmax("TxPaint", (-2.2, -1.2, 0.45), (2.2, 1.2, top), bevel=0.04)
    B.box_minmax("TxPaint", (-2.36, -1.36, top), (2.36, 1.36, top + 0.2), bevel=0.03)
    B.box_minmax("TxPaint", (-2.26, -1.26, 0.45), (2.26, 1.26, 0.62), bevel=0.02)
    for sx in (-1, 1):
        for y in (-0.7, 0.7):
            B.box_minmax("TxPaint", (sx * 2.24 - 0.05, y - 0.06, 0.62), (sx * 2.24 + 0.05, y + 0.06, top))
    for x in [-1.9 + i * 0.76 for i in range(6)]:  # cover bolts
        for sy in (-1, 1):
            B.cyl("Wear", (x, sy * 1.27, top + 0.23), 0.045, 0.06, seg=6)
    for sx in (-1, 1):
        for y in (-0.5, 0.5):
            B.cyl("Wear", (sx * 2.27, y, top + 0.23), 0.045, 0.06, seg=6)
        for sy in (-1, 1):  # lifting lugs
            B.box("TxPaint", (sx * 2.05, sy * 1.18, top + 0.36), (0.34, 0.08, 0.32))
    # radiator banks on both long faces: pressed fins between top and bottom headers
    f0, f1 = 0.95, top - 0.45
    for sy in (-1, 1):
        for i in range(13):
            B.box_minmax("TxPaint", (-1.8 + i * 0.3 - 0.028, sy * 1.47 - 0.3, f0), (-1.8 + i * 0.3 + 0.028, sy * 1.47 + 0.3, f1))
        for z in (f0 - 0.07, f1 + 0.07):
            B.cyl("TxPaint", (0, sy * 1.5, z), 0.09, 3.95, axis="X", seg=8)
            B.box("TxPaint", (0, sy * 1.28, z), (0.32, 0.18, 0.28))
    # -X end: cable termination box with bolted lid, three cable conduits down to the skid
    c0, c1 = top - 2.9, top - 1.3
    B.box_minmax("TxPaint", (-2.58, -0.76, c0), (-2.2, 0.76, c1), bevel=0.03)
    B.box_minmax("TxPaint", (-2.63, -0.69, c0 + 0.07), (-2.56, 0.69, c1 - 0.07), bevel=0.015)
    for y in (-0.55, 0.55):
        for z in (c0 + 0.2, c1 - 0.2):
            B.cyl("Wear", (-2.645, y, z), 0.035, 0.04, axis="X", seg=6)
    for y in (-0.45, 0.0, 0.45):
        B.cyl("Wear", (-2.4, y, (0.5 + c0) / 2), 0.09, c0 - 0.5, seg=8)
        B.cyl("Wear", (-2.4, y, c0 - 0.05), 0.13, 0.1, seg=8)
    # +X end: rating plate, thermometer, tap-changer crank, drain valve
    B.box("Face", (2.23, 0.0, top - 1.75), (0.03, 0.8, 0.5))
    B.cyl("Wear", (2.25, -0.55, top - 0.75), 0.19, 0.05, axis="X", seg=12)
    B.cyl("Face", (2.28, -0.55, top - 0.75), 0.15, 0.03, axis="X", seg=12)
    B.box("Wear", (2.29, 0.55, top - 0.7), (0.16, 0.36, 0.36), bevel=0.015)
    B.cyl("Wear", (2.42, 0.55, top - 0.7), 0.04, 0.14, axis="X", seg=6)
    B.box("Wear", (2.5, 0.55, top - 0.79), (0.04, 0.05, 0.22))
    B.cyl("Wear", (2.32, 0.6, 0.85), 0.08, 0.2, axis="X", seg=8)
    B.ring("Wear", (2.44, 0.6, 0.85), 0.15, 0.022, axis="X", seg=8, rseg=4)
    # three HV bushings: steel turret flange, glazed porcelain sheds, terminal cap and stud
    b = top + 0.26
    for x in (-1.2, 0.0, 1.2):
        y = -0.3
        B.cyl("Wear", (x, y, b), 0.25, 0.12, seg=8)
        B.cyl("Porcelain", (x, y, b + 0.66), 0.12, 1.2, seg=8)
        for k in range(4):
            B.cyl("Porcelain", (x, y, b + 0.22 + k * 0.26), 0.26 - k * 0.015, 0.07, seg=8)
        B.cyl("Wear", (x, y, b + 1.32), 0.09, 0.12, seg=8)
        B.cyl("Wear", (x, y, b + 1.46), 0.04, 0.16, seg=6)
    return {"TxPaint": "Body", "Wear": "Wear", "Porcelain": "Porcelain", "Face": "Face"}


# ================================================================ pipe set (unit diameter 1.0, scale uniformly)


def build_pipe_straight(B):
    """Kit_Pipe_Straight: Ø1.0 x 4.0 along +X. PIVOT: on the axis at the segment start."""
    B.cyl("Galv", (2.0, 0, 0), 0.5, 4.0, axis="X", seg=16)
    return {"Galv": "Pipe"}


def build_pipe_elbow(B):
    """Kit_Pipe_Elbow90: Ø1.0, centreline bend radius 1.5; enters along +X at the origin, leaves along +Y.
    PIVOT: on the axis at the inlet."""
    B.tube("Galv", arc(0, 1.5, 1.5, -90, 0, 8), 0.5, seg=16, t0=(1, 0, 0), t1=(0, 1, 0))
    return {"Galv": "Pipe"}


def build_pipe_flange(B):
    """Kit_Pipe_FlangeJoint: bolted flange pair for Ø1.0 pipe, 8 bolts. PIVOT: centre of the joint plane,
    pipe axis along X. #068B lighter variant (was 752 tris): one 12-sided revolved body (both weld necks and both
    flange discs, same silhouette) and 8 square-head through-bolts instead of 16 hex heads."""
    B.lathe("Galv", (0, 0, 0), [(-0.28, 0.54), (-0.125, 0.6), (-0.125, 0.86), (0.125, 0.86), (0.125, 0.6), (0.28, 0.54)], seg=12)
    for i in range(8):
        a = math.radians(22.5 + 45 * i)
        B.cyl("Galv", (0, 0.69 * math.cos(a), 0.69 * math.sin(a)), 0.085, 0.31, axis="X", seg=4, rot=(22.5 + 45 * i, 0, 0))
    return {"Galv": "Flange"}


def build_pipe_bracket(B):
    """Kit_Pipe_Bracket: wall stand-off support for Ø1.0 pipe, axis 0.95 from the wall (#068B: was 1.6, to clear the
    1-deep pilasters; the pilasters are now 0.18 deep, so the pipe returns to the graybox WallPipe line).
    PIVOT: centre of the wall mounting face (y = 0); pipe axis at (0, -0.95, 0) along X."""
    A = -0.95
    B.box("Trim", (0, -0.04, -0.7), (0.5, 0.08, 0.7))  # wall plate below the pipe
    for z in (-0.92, -0.5):
        B.cyl("Trim", (0, -0.1, z), 0.05, 0.06, axis="Y", seg=6)
    B.box_minmax("Trim", (-0.09, A - 0.66, -0.62), (0.09, -0.08, -0.5))  # arm / saddle under the pipe
    B.sweep("Trim", [(0, -0.1, -1.0), (0, A + 0.3, -0.64)], [(-0.04, -0.04), (0.04, -0.04), (0.04, 0.04), (-0.04, 0.04)])
    # U-bolt over the pipe, legs through the arm, nuts underneath
    u = [(0, A + 0.56, -0.66), (0, A + 0.56, 0.0)]
    u += [(0, A + 0.56 * math.cos(math.radians(a)), 0.56 * math.sin(math.radians(a))) for a in range(30, 151, 30)]
    u += [(0, A - 0.56, 0.0), (0, A - 0.56, -0.66)]
    B.tube("Trim", u, 0.03, seg=4)
    for y in (A + 0.56, A - 0.56):
        B.cyl("Trim", (0, y, -0.64), 0.06, 0.05, seg=6)
    return {"Trim": "Bracket"}


# ================================================================ cable tray and conduit

RAIL = 0.6  # tray half width (1.2 wide), rails 0.3 high, top of rails at z = 0


def _tray_rails(B, path, t0=None, t1=None):
    web = [(-0.015, -0.3), (0.015, -0.3), (0.015, 0.0), (-0.015, 0.0)]
    for side in (-1, 1):
        off = side * (RAIL - 0.015)
        B.sweep("Galv", path, [(a + off, b) for a, b in web], t0=t0, t1=t1)
        lip_in = -side * 0.05
        for zc in (-0.015, -0.285):
            B.sweep("Galv", path, [(off + lip_in - 0.05, zc - 0.015), (off + lip_in + 0.05, zc - 0.015),
                                   (off + lip_in + 0.05, zc + 0.015), (off + lip_in - 0.05, zc + 0.015)], t0=t0, t1=t1)


def build_tray_straight(B, length=4):
    """Kit_CableTray_Straight (4.0) / Kit_CableTray_Straight8 (8.0, #068B: halves the instances on long runs):
    ladder tray along +X, 1.2 wide, 0.3 high, rungs every 1.0, with a cable bundle.
    PIVOT: start of the run, centreline, top of the side rails (z = 0)."""
    _tray_rails(B, [(0, 0, 0), (length, 0, 0)])
    for k in range(length):
        B.box("Galv", (k + 0.5, 0, -0.265), (0.12, 1.14, 0.05))
    for i, (y, z) in enumerate([(-0.38, -0.18), (-0.22, -0.18), (-0.06, -0.18), (0.1, -0.18), (0.26, -0.18), (-0.3, -0.06), (-0.14, -0.06), (0.18, -0.06)]):
        B.cyl("Cable", (length / 2, y, z), 0.07 if i % 3 else 0.055, length, axis="X", seg=6)
    return {"Galv": "Tray", "Cable": "Cables"}


def build_tray_bend(B):
    """Kit_CableTray_Bend90: flat 90° bend, centreline radius 1.2; enters along +X at the origin, leaves along +Y.
    PIVOT: inlet, centreline, top of the side rails."""
    path = arc(0, 1.2, 1.2, -90, 0, 8)
    _tray_rails(B, path, (1, 0, 0), (0, 1, 0))
    for a in (-80, -60, -40, -20):
        r = math.radians(a)
        c = (1.2 * math.cos(r), 1.2 + 1.2 * math.sin(r), -0.265)
        B.box("Galv", c, (0.12, 1.14, 0.05), rot=(0, 0, a + 90))
    for i, off in enumerate([-0.38, -0.22, -0.06, 0.1, 0.26]):
        B.tube("Cable", [(x, y, -0.18) for x, y, _ in arc(0, 1.2, 1.2 - off, -90, 0, 6)], 0.07 if i % 3 else 0.055, seg=6, t0=(1, 0, 0), t1=(0, 1, 0))
    for i, off in enumerate((-0.3, -0.14, 0.18), start=5):
        B.tube("Cable", [(x, y, -0.06) for x, y, _ in arc(0, 1.2, 1.2 - off, -90, 0, 6)], 0.07 if i % 3 else 0.055, seg=6, t0=(1, 0, 0), t1=(0, 1, 0))
    return {"Galv": "Tray", "Cable": "Cables"}


def build_tray_hanger(B):
    """Kit_CableTray_Hanger: trapeze hanger, ceiling to the underside of a tray whose rail tops sit 1.25 below
    the ceiling (PowerRoom: ceiling -84, rail top -85.25). PIVOT: top centre (ceiling contact), rods along Y."""
    for sy in (-1, 1):
        y = sy * 0.72
        B.box("Galv", (0, y, -0.02), (0.3, 0.3, 0.04), bevel=0.008)
        B.cyl("Galv", (0, y, -0.92), 0.035, 1.8, seg=6)
        B.cyl("Galv", (0, y, -1.795), 0.07, 0.06, seg=6)
    B.box_minmax("Galv", (-0.08, -0.86, -1.77), (0.08, 0.86, -1.6), bevel=0.01)
    return {"Galv": "Hanger"}


def build_tray_bracket(B):
    """Kit_CableTray_WallBracket: cantilever arm with brace, carries a 1.2 tray 0.1 off the wall.
    PIVOT: centre of the wall plate face (y = 0); tray rail tops at z = +0.36 above the pivot, tray centre y = -0.75."""
    B.box("Galv", (0, -0.03, -0.2), (0.3, 0.06, 1.1), bevel=0.01)
    B.box_minmax("Galv", (-0.08, -1.45, -0.0), (0.08, -0.06, 0.06), bevel=0.008)  # arm (tray sits on it)
    B.sweep("Galv", [(0, -0.08, -0.65), (0, -1.0, -0.02)], [(-0.05, -0.03), (0.05, -0.03), (0.05, 0.03), (-0.05, 0.03)])
    for z in (-0.55, 0.15):
        B.cyl("Galv", (0, -0.075, z), 0.05, 0.05, axis="Y", seg=6)
    return {"Galv": "Bracket"}


def build_conduit_straight(B):
    """Kit_Conduit_Straight: Ø0.3 rigid conduit, 4.0 long (+X), coupling at the start. PIVOT: axis at the start."""
    B.cyl("Galv", (2.0, 0, 0), 0.15, 4.0, axis="X", seg=10)
    B.cyl("Galv", (0.11, 0, 0), 0.19, 0.22, axis="X", seg=10, bevel=0.015)
    return {"Galv": "Conduit"}


def build_conduit_elbow(B):
    """Kit_Conduit_Elbow90: Ø0.3, bend radius 0.75, enters +X at the origin and leaves +Z. PIVOT: axis at the inlet."""
    pts = [(0.75 * math.sin(math.radians(a)), 0, 0.75 - 0.75 * math.cos(math.radians(a))) for a in range(0, 91, 15)]
    B.tube("Galv", pts, 0.15, seg=10, t0=(1, 0, 0), t1=(0, 0, 1))
    return {"Galv": "Conduit"}


def build_conduit_box(B):
    """Kit_Conduit_Box: wall pull box with screwed cover, hubs top and bottom. PIVOT: centre of the wall face."""
    B.box("Galv", (0, -0.17, 0), (0.6, 0.34, 0.66), bevel=0.025)
    B.box("Galv", (0, -0.355, 0), (0.56, 0.03, 0.62), bevel=0.012)
    for x in (-0.22, 0.22):
        for z in (-0.25, 0.25):
            B.cyl("Galv", (x, -0.375, z), 0.03, 0.02, axis="Y", seg=6)
    for sz in (-1, 1):
        B.cyl("Galv", (0, -0.17, sz * 0.4), 0.19, 0.14, seg=10, bevel=0.015)
    return {"Galv": "Box"}


# ================================================================ lamps


def build_lamp_cage(B):
    """Kit_Lamp_Cage: caged bulkhead lamp. PIVOT: centre of the mounting face (y = 0), light axis -Y.
    Housing (Trim) + Lens (Neon when lit, Glass when dead in Studio)."""
    B.cyl("Trim", (0, -0.04, 0), 0.42, 0.08, axis="Y", seg=12)
    B.cyl("Trim", (0, -0.15, 0), 0.36, 0.14, axis="Y", seg=12)
    B.cyl("Diffuser", (0, -0.33, 0), 0.29, 0.22, axis="Y", seg=12)
    B.cyl("Diffuser", (0, -0.49, 0), 0.29, 0.1, axis="Y", seg=12, r2=0.17)
    for y in (-0.3, -0.48):
        B.ring("Trim", (0, y, 0), 0.32, 0.022, axis="Y", seg=12, rseg=4)
    for k in range(4):
        a = math.radians(45 + 90 * k)
        pts = []
        for t in range(0, 91, 22):
            r = math.radians(t)
            rad = 0.33 * math.cos(r)
            pts.append((rad * math.cos(a), -0.22 - 0.38 * math.sin(r), rad * math.sin(a)))
        B.tube("Trim", pts[:-1] + [(0.0, -0.6, 0.0)], 0.02, seg=4)
    B.cyl("Trim", (0, -0.61, 0), 0.05, 0.04, axis="Y", seg=8)
    B.box("Trim", (0, -0.13, 0.5), (0.3, 0.22, 0.26))  # junction box on top
    B.cyl("Trim", (0, -0.13, 0.7), 0.08, 0.14, seg=8)
    return {"Trim": "Housing", "Diffuser": "Lens"}


def build_lamp_fluorescent(B):
    """Kit_Lamp_Fluorescent: vapour-tight 4.0-stud batten (two in a row = one 8-stud fixture).
    PIVOT: top centre (ceiling contact), length along X. Housing (Paint) + Lens (Neon / Glass in Studio)."""
    B.box_minmax("Paint", (-1.96, -0.32, -0.32), (1.96, 0.32, -0.1), bevel=0.035)
    for sx in (-1, 1):
        B.box_minmax("Paint", (sx * 1.96 - 0.06, -0.34, -0.34), (sx * 1.96 + 0.06, 0.34, -0.09), bevel=0.02)
    B.box_minmax("Diffuser", (-1.9, -0.25, -0.43), (1.9, 0.25, -0.3), bevel=0.05)
    for x in (-1.4, -0.45, 0.45, 1.4):
        for sy in (-1, 1):
            B.box("Paint", (x, sy * 0.33, -0.3), (0.1, 0.04, 0.16))
    for sx in (-1, 1):
        B.box("Paint", (sx * 1.3, 0, -0.05), (0.28, 0.2, 0.1))
    return {"Paint": "Housing", "Diffuser": "Lens"}  # #068B: clips folded into Housing (was a 3rd Trim mesh)


# ================================================================ architecture


def build_pilaster(B, height=16.0):
    """Kit_Pilaster_16 (#068B shallow pier): 2.0 W, shaft 0.16 deep, steel shoe 0.18 (bolts 0.19) deep, painted band to 4.0, two
    concrete lifts, and a 1.15-deep corbel haunch in the top 1.3 (above every player and camera position).
    The shaft and shoe stay inside the 0.21 that no camera can reach (spectator boom radius 0.4 minus the near plane's
    0.19 reach), so the pier needs no collider. PIVOT: bottom centre of the back (wall) face; body toward -Y."""
    D, S = 0.16, 0.18
    B.box_minmax("Trim", (-1.06, -S, 0), (1.06, 0, 0.45))  # steel angle shoe
    for x in (-0.7, 0.7):
        B.cyl("Trim", (x, -S + 0.005, 0.24), 0.05, 0.03, axis="Y", seg=4, rot=(0, 45, 0))  # bolt heads, 0.01 proud
    B.box_minmax("Band", (-1.0, -D, 0.45), (1.0, 0, 4.0), bevel=0.015)
    top = height - 1.3
    mid = 4.0 + (top - 4.0) / 2
    B.box_minmax("Pier", (-1.0, -D, 4.0), (1.0, 0, mid), bevel=0.015)
    B.box_minmax("Pier", (-1.0, -D, mid), (1.0, 0, top), bevel=0.015)  # second lift (pour joint at mid)
    B.sweep("Pier", [(-1.0, 0, 0), (1.0, 0, 0)], [(0, top), (0, height - 0.6), (-1.15, height - 0.6), (-D, top)])  # corbel
    B.box_minmax("Pier", (-1.15, -1.15, height - 0.6), (1.15, 0, height), bevel=0.03)  # haunch block under the slab
    return {"Trim": "Shoe", "Band": "Band", "Pier": "Shaft"}


# ================================================================ junction box housing (#068B)


def build_junction_box(B):
    """Kit_JunctionBox: wall distribution board housing for JunctionBoxWall (the Panel block 1 x 7 x 8, its hood and its
    indicators stay in the place: Panel keeps the prompt and collision, Neon lamps and Ammeter keep their positions).
    PIVOT: centre of the Panel's wall face (Roblox (-70, -95.5, -91)); width along X, front -Y, up +Z.
    Kept clear: six indicator windows at x = 2.5 .. -2.5 (step 1), z 2.7 (lamp fronts at y -1.09 stay 0.06 proud),
    Ammeter face at (-2.6, z 1.1, r 0.7). Canopy = the PanelHood collider (x +-4.3, y -1.5..0, z 3.5..3.9)."""
    # enclosure body inside the Panel collider footprint, dark backing so door seams read
    B.box_minmax("BoxPaint", (-4.0, -0.96, -3.5), (4.0, 0, 3.5), bevel=0.03)
    B.box_minmax("Trim", (-3.94, -0.975, -3.42), (3.94, -0.95, 3.42))
    # fixed upper instrument plate, lower double doors (proud, bevelled; seams 0.08)
    B.box_minmax("BoxPaint", (-3.9, -1.0, 0.24), (3.9, -0.96, 3.38), bevel=0.012)
    for sx in (-1, 1):
        x0, x1 = sorted((sx * 0.04, sx * 3.9))
        B.box_minmax("BoxPaint", (x0, -1.02, -3.38), (x1, -0.96, 0.16), bevel=0.015)
        for z in (-2.7, -0.55):  # hinges on the outer edges
            B.cyl("Trim", (sx * 3.93, -1.04, z), 0.05, 0.42, seg=8)
            B.box("Trim", (sx * 3.8, -1.025, z), (0.24, 0.015, 0.3))
        B.cyl("Trim", (sx * 0.42, -1.04, -1.45), 0.09, 0.04, axis="Y", seg=8)  # quarter-turn latch
        B.box("Trim", (sx * 0.42, -1.08, -1.5), (0.07, 0.05, 0.36))
        for i in range(4):  # pressed louvres at the foot of each door
            B.box("BoxPaint", (sx * 1.95, -1.04, -3.0 + i * 0.16), (1.5, 0.08, 0.02), rot=(40, 0, 0))
    B.box("Trim", (0.0, -1.05, -1.0), (0.34, 0.05, 0.12))  # padlock hasp across the door seam
    # indicator rail behind the six lamps, blank legend plates below them, header plate above
    B.box_minmax("Trim", (-3.0, -1.03, 2.42), (3.0, -1.0, 2.98), bevel=0.01)
    for k in range(6):
        B.box("Face", (2.5 - k, -1.01, 2.22), (0.5, 0.012, 0.12))
    B.box("Face", (0.0, -1.008, 3.18), (2.4, 0.012, 0.2))
    for x in (-3.65, 3.65):  # instrument plate screws
        for z in (0.45, 3.15):
            B.cyl("Trim", (x, -1.01, z), 0.05, 0.03, axis="Y", seg=6)
    # ammeter bezel, load-schedule card holder (the puzzle's printed known pairs), warning plate
    B.ring("Trim", (-2.6, -1.0, 1.1), 0.73, 0.05, axis="Y", seg=16, rseg=4)
    B.box_minmax("Trim", (0.35, -1.03, 0.55), (2.25, -1.0, 1.75), bevel=0.01)
    B.box_minmax("Face", (0.45, -1.04, 0.65), (2.15, -1.03, 1.65))
    B.box("Safety", (2.0, -1.025, -0.6), (0.7, 0.012, 0.5))
    # side mounting lugs bolted to the wall
    for sx in (-1, 1):
        for z in (-2.8, 2.8):
            B.box_minmax("Trim", (sx * 4.0 - (0.0 if sx > 0 else 0.32), -0.1, z - 0.14), (sx * 4.0 + (0.32 if sx > 0 else 0.0), 0, z + 0.14))
            B.cyl("Trim", (sx * 4.18, -0.13, z), 0.06, 0.06, axis="Y", seg=6)
    # canopy (the PanelHood collider volume) with drip edge, four conduit hubs on top
    B.box_minmax("BoxPaint", (-4.3, -1.5, 3.5), (4.3, 0, 3.9), bevel=0.03)
    B.box_minmax("Trim", (-4.26, -1.46, 3.47), (4.26, -0.02, 3.5))
    for x in (2.0, 0.7, -0.6, -1.9):
        B.cyl("Trim", (x, -0.4, 3.95), 0.21, 0.1, seg=8)  # hubs end 0.16 above the hood collider (camera-safe)
        B.cyl("Trim", (x, -0.4, 4.03), 0.17, 0.06, seg=8)
    return {"BoxPaint": "Body", "Trim": "Trim", "Face": "Labels", "Safety": "Warning"}


# ================================================================ driver

FAMILIES = {
    "switchgear": [
        ("Kit_Switchgear", build_switchgear, 1800, [(-1.66, 1.66), (-0.88, 0.73), (0, 7.45)]),
        ("Kit_BreakerSurround", build_breaker_surround, 300, [(-1.0, 0.8), (-0.2, 0.01), (-1.3, 1.1)]),
    ],
    "transformer": [("Kit_Transformer", build_transformer, 2600, [(-3.0, 3.0), (-2.0, 2.0), (0, 7.2)])],
    "pipe": [
        ("Kit_Pipe_Straight", build_pipe_straight, 100, [(0, 4), (-0.5, 0.5), (-0.5, 0.5)]),
        ("Kit_Pipe_Elbow90", build_pipe_elbow, 320, [(0, 2.0), (-0.5, 1.5), (-0.5, 0.5)]),
        ("Kit_Pipe_FlangeJoint", build_pipe_flange, 260, [(-0.3, 0.3), (-0.87, 0.87), (-0.87, 0.87)]),
        ("Kit_Pipe_Bracket", build_pipe_bracket, 220, [(-0.3, 0.3), (-1.65, 0.0), (-1.1, 0.6)]),
    ],
    "cabletray": [
        ("Kit_CableTray_Straight", build_tray_straight, 600, [(0, 4), (-0.61, 0.61), (-0.31, 0.01)]),
        ("Kit_CableTray_Straight8", lambda B: build_tray_straight(B, 8), 620, [(0, 8), (-0.61, 0.61), (-0.31, 0.01)]),
        ("Kit_CableTray_Bend90", build_tray_bend, 1100, [(0, 1.8), (-0.6, 1.8), (-0.31, 0.01)]),
        ("Kit_CableTray_Hanger", build_tray_hanger, 220, [(-0.2, 0.2), (-0.9, 0.9), (-1.85, 0.0)]),
        ("Kit_CableTray_WallBracket", build_tray_bracket, 200, [(-0.2, 0.2), (-1.5, 0.0), (-0.8, 0.4)]),
        ("Kit_Conduit_Straight", build_conduit_straight, 120, [(0, 4), (-0.2, 0.2), (-0.2, 0.2)]),
        ("Kit_Conduit_Elbow90", build_conduit_elbow, 200, [(0, 0.9), (-0.15, 0.15), (-0.15, 0.9)]),
        ("Kit_Conduit_Box", build_conduit_box, 330, [(-0.35, 0.35), (-0.4, 0.02), (-0.5, 0.5)]),
    ],
    "lamp": [
        ("Kit_Lamp_Cage", build_lamp_cage, 600, [(-0.45, 0.45), (-0.65, 0.0), (-0.45, 0.8)]),
        ("Kit_Lamp_Fluorescent", build_lamp_fluorescent, 500, [(-2.05, 2.05), (-0.36, 0.36), (-0.45, 0.0)]),
    ],
    "pilaster": [("Kit_Pilaster_16", build_pilaster, 260, [(-1.16, 1.16), (-1.16, 0.0), (0, 16.0)])],
    "junctionbox": [("Kit_JunctionBox", build_junction_box, 1500, [(-4.35, 4.35), (-1.55, 0.01), (-3.55, 4.15)])],
}

def preview_switchgear(scene):
    """Cabinet 1 as it will sit in the place: kit cabinet + surround + stand-ins for MainBreaker and SwitchgearLamp."""
    col = bpy.data.collections.new("Preview_NotExported_InSitu")
    scene.collection.children.link(col)
    for o in bpy.data.collections["Kit_Switchgear"].objects:
        col.objects.link(o.copy())
    for o in bpy.data.collections["Kit_BreakerSurround"].objects:
        c = o.copy()
        c.location = (0.6, -0.74, 4.0)
        col.objects.link(c)
    B = K.Builder("Preview")
    B.box("Trim", (0.6, -0.8, 4.0), (1.2, 0.2, 1.8))  # MainBreaker.Plate (place)
    B.box("Lens", (0.6, -1.12, 3.47), (0.25, 0.25, 1.2), rot=(-28.65, 0, 0))  # Handle (place)
    lit = B.finalize(col, {"Trim": "Plate", "Lens": "Handle"})
    lit[1].data.materials[0] = _neon("#781814", 0.0)
    for name, c, sz, hx in (("ReadyLamp", (0.6, -0.95, 5.15), (0.25, 0.1, 0.25), "#E0201C"),
                            ("SwitchgearLamp", (-1.0, -0.72, 6.2), (0.25, 0.06, 0.25), "#C81E1A")):
        B.box("Diffuser", c, sz)
        o = B.finalize(col, {"Diffuser": name})[0]
        o.data.materials[0] = _neon(hx, 8.0)
    return "Kit_Switchgear_InSitu", col


def _neon(hx, strength):
    m = bpy.data.materials.new(f"Preview_Neon_{hx}")
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = K.hex_rgb(hx) + [1]
    b.inputs["Emission Color"].default_value = K.hex_rgb(hx) + [1]
    b.inputs["Emission Strength"].default_value = strength
    return m


PREVIEWS = {"switchgear": preview_switchgear}

VIEWS = [("front", 0, 6), ("threequarter", -38, 18), ("side", 90, 6), ("back", 150, 24), ("top", 0, 82), ("wire", -38, 18)]


def save_inspection_blend(scene, fam, shots):
    """Save Kit_<Family>.blend for inspection: export collections stay at the origin (hidden in the viewport);
    a Preview_NotExported_Layout collection shows linked duplicates side by side (same mesh data)."""
    from mathutils import Vector

    lay = bpy.data.collections.new("Preview_NotExported_Layout")
    scene.collection.children.link(lay)
    x = 0.0
    for name, col in shots:
        objs = list(col.objects)
        mn, mx = K.bounds(objs)
        for o in objs:
            c = o.copy()
            c.location = o.location + Vector((x - mn.x, 0, 0))
            lay.objects.link(c)
        x += (mx.x - mn.x) + 1.5
    for name, col in shots:
        col.hide_render = False
        lc = scene.view_layers[0].layer_collection.children[col.name]
        lc.hide_viewport = True
    mn, mx = K.bounds(list(lay.objects))
    centre, size = (mn + mx) / 2, (mx - mn).length
    d = Vector((-0.55, -1.0, 0.45)).normalized()
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                sp = area.spaces.active
                sp.shading.type = "MATERIAL"
                sp.region_3d.view_location = centre
                sp.region_3d.view_distance = size * 0.9
                sp.region_3d.view_rotation = (-d).to_track_quat("-Z", "Y")
    os.makedirs(BLEND_DIR, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(BLEND_DIR, f"Kit_{fam.capitalize()}.blend"), compress=True)


def run_family(fam, render=True):
    scene = K.reset()
    reports = []
    for asset, fn, budget, footprint in FAMILIES[fam]:
        col = bpy.data.collections.new(asset)
        scene.collection.children.link(col)
        B = K.Builder(asset)
        names = fn(B)
        objs = B.finalize(col, names)
        rep = K.asset_report(asset, objs, budget, footprint)
        fbx = os.path.join(EXPORT_DIR, f"{asset}.fbx")
        rep["fbx_bytes"] = K.export_fbx(objs, fbx)
        rep["fbx"] = os.path.relpath(fbx, ROOT).replace("\\", "/")
        expect = {o.name: (K.validate(o)["tris"], K.validate(o)["min"], K.validate(o)["max"]) for o in objs}
        rep["fbx_check"] = K.check_fbx(fbx, expect)
        if rep["fbx_check"]["problems"]:
            rep["fails"] += rep["fbx_check"]["problems"]
        reports.append(rep)
    K.studio(scene)
    shots = [(asset, bpy.data.collections[asset]) for asset, *_ in FAMILIES[fam]]
    if fam in PREVIEWS:
        shots.append(PREVIEWS[fam](scene))
    if render:
        for name, col in shots:
            for _, other in shots:
                other.hide_render = other is not col
            K.render_views(scene, list(col.objects), VIEW_DIR, name, VIEWS, res=400)
    save_inspection_blend(scene, fam, shots)
    K.write_json(os.path.join(BLEND_DIR, f"stats_{fam}.json"), reports)
    for r in reports:
        print(f"[kit] {r['asset']}: meshes {r['meshes']} tris {r['tris']}/{r['budget']} size {r['size']} "
              f"fbx {r['fbx_bytes']} B reimport {r['fbx_check']['meshes']} fails {r['fails']}")


if __name__ == "__main__":
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    render = "--no-render" not in argv
    fams = [a for a in argv if not a.startswith("--")] or list(FAMILIES)
    for fam in fams:
        run_family(fam, render)
