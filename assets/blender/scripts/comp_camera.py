"""#073 composition: which places can a camera reach in the PowerRoom and its passage?

Replays SpectatorView.luau offline (pivot = root + 2, boom 6, pitch limit 60 deg, 0.4 sphere sweeps against the same
colliders) for every standing place, yaw and pitch, at every boom length the easing passes through, and the living
first-person eye from the floor to the top of a jump. Marks every 0.1-stud cell the near plane (70 deg, 21:9) touches.
Usage: python comp_camera.py surface.json  ({name: [[x, y, z], ...]} Roblox coordinates) -> clearance per mesh.
shortcut: colliders are axis-aligned boxes typed from the 2026-12-19 dump; redo them if the shell changes. Results are
good to about 0.1 stud (grid).
"""
import json
import math
import sys

import numpy as np

BOX = [(-27, -101, -84, 22, 2, 14), (-27, -94, -90, 22, 12, 2), (-27, -94, -78, 22, 12, 2), (-27, -87, -84, 22, 2, 14),
       (-55, -101, -91, 34, 2, 34), (-39, -92, -97.5, 2, 16, 17), (-39, -87, -84, 2, 6, 10), (-39, -92, -77.5, 2, 16, 3),
       (-71, -92, -91, 2, 16, 30), (-66.5, -92, -107, 11, 16, 2), (-57, -87, -107, 8, 6, 2), (-45.5, -92, -107, 15, 16, 2),
       (-55, -92, -75, 34, 16, 2), (-55, -83, -91, 34, 2, 34), (-69.5, -95.5, -91, 1, 7, 8), (-69.3, -91.8, -91, 1.6, 0.4, 8.6),
       (-60, -96, -80, 6, 8, 4), (-48, -97, -100, 4, 6, 6), (-66, -96.5, -76.7, 3.2, 7, 1.4), (-62.6, -96.5, -76.7, 3.2, 7, 1.4),
       (-52, -96.5, -76.7, 3.2, 7, 1.4), (-48.6, -96.5, -76.7, 3.2, 7, 1.4), (-57, -101, -128, 12, 2, 40),
       (-62, -94.5, -127, 2, 11, 38), (-52, -94.5, -122, 2, 11, 28), (-57, -88, -122, 12, 2, 28), (0, -101, -84, 32, 2, 32),
       (-15, -92, -93.5, 2, 16, 9), (-15, -87, -84, 2, 6, 10), (-15, -92, -74.5, 2, 16, 9)]
RADIUS, BOOM, HEIGHT, ROOT, EYE, JUMP = 0.4, 6.0, 2.0, -97.0, -95.4, 7.2
G, LO, HI = 0.1, np.array([-72.0, -102, -114]), np.array([-12.0, -82, -74])
SHAPE = tuple(((HI - LO) / G).round().astype(int) + 1)
AX = [(LO[i] + np.arange(SHAPE[i]) * G).astype(np.float32) for i in range(3)]
D = np.full(SHAPE, 99.0, np.float32)
for b in np.array(BOX, np.float64):
    e = [np.maximum(np.abs(AX[i] - b[i]) - b[3 + i] / 2, 0) ** 2 for i in range(3)]
    D = np.minimum(D, e[0][:, None, None] + e[1][None, :, None] + e[2][None, None, :])
D = np.sqrt(D)


def cell(p):
    return tuple(np.clip(((p[:, i] - LO[i]) / G).round().astype(int), 0, SHAPE[i] - 1) for i in range(3))


def dist(p):
    return D[cell(p)]


def standing(step):
    """floor places where a body fits (half depth 0.5: the narrowest a body can be)"""
    x, z = np.meshgrid(np.arange(-69.75, -16.2, step), np.arange(-110, -76, step), indexing="ij")
    p = np.stack([x.ravel(), np.full(x.size, ROOT), z.ravel()], 1)
    ok = (p[:, 0] < -38) | ((p[:, 2] > -89) & (p[:, 2] < -79))
    for dy in (-2.4, -1, 0, 1, 2):
        ok &= dist(p + [0, dy, 0]) >= 0.45
    return p[ok]


def mark(grid, eye, yaw, pitch):
    look = np.array([-math.sin(yaw) * math.cos(pitch), math.sin(pitch), -math.cos(yaw) * math.cos(pitch)])
    right = np.array([math.cos(yaw), 0, -math.sin(yaw)])
    up, h = np.cross(right, look), 0.1 * math.tan(math.radians(35))
    for sx in (-1, 0, 1):
        for sy in (-1, 0, 1):
            grid[cell(eye + 0.1 * look + sx * h * 21 / 9 * right + sy * h * up)] = True


def spectator(lift=0.0, yaws=24, pitches=range(-60, 61, 15), step=0.5):
    """lift: extra root height at the top of a jump, the pivot eased fully up (worst case)"""
    grid, pivot = np.zeros(SHAPE, bool), standing(step) + [0, HEIGHT, 0]
    live = np.ones(len(pivot), bool)
    for _ in range(int(lift / G)):
        live &= dist(pivot + [0, G, 0]) >= RADIUS
        pivot[live] += [0, G, 0]
    for yi in range(yaws):
        for pd in pitches:
            yaw, pitch = 2 * math.pi * yi / yaws, math.radians(pd)
            look = np.array([-math.sin(yaw) * math.cos(pitch), math.sin(pitch), -math.cos(yaw) * math.cos(pitch)])
            cam = pivot.copy()
            for _ in range(int(BOOM / (2 * G)) + 1):  # every shorter boom is visited while it eases back
                cam = cam[dist(cam) >= RADIUS - 0.02]
                mark(grid, cam, yaw, pitch)
                cam = cam - look * 2 * G
    return grid


def living(lift, step=0.25, yaws=8):
    grid, s = np.zeros(SHAPE, bool), standing(step)
    for up in np.arange(0, lift + 0.01, 0.4):
        eye = s + [0, EYE - ROOT + up, 0]
        eye = eye[dist(eye + [0, 0.6, 0]) >= 0.35]  # the head stays below the ceiling
        for yi in range(yaws):
            for pd in (-60, 0, 60):
                mark(grid, eye, 2 * math.pi * yi / yaws, math.radians(pd))
    return grid


def clearance(grid, surface):
    """smallest distance (studs) from the reachable cells to the surface, capped at 1, and the nearest surface point"""
    s = np.array(surface, np.float64)
    lo, hi = cell((s.min(0) - 1)[None]), cell((s.max(0) + 1)[None])
    sub = np.argwhere(grid[lo[0][0] : hi[0][0] + 1, lo[1][0] : hi[1][0] + 1, lo[2][0] : hi[2][0] + 1])
    if not len(sub):
        return 1.0, None
    c = LO + (sub + [lo[0][0], lo[1][0], lo[2][0]]) * G
    best, at = 1.0, None
    for q in np.array_split(s, len(s) // 200 + 1):
        for d in np.array_split(c, len(c) // 20000 + 1):
            m = ((q[:, None] - d[None]) ** 2).sum(-1)
            i = int(m.argmin())
            if m.flat[i] < best * best:
                best, at = math.sqrt(m.flat[i]), [round(float(v), 2) for v in q[i // m.shape[1]]]
    return round(best, 2), at


if __name__ == "__main__":
    clouds = {"spectator": spectator(), "living": living(0), "living_jump": living(JUMP), "spectator_jump": spectator(JUMP)}
    top = {k: round(float(AX[1][np.argwhere(g.any((0, 2))).max()]), 2) for k, g in clouds.items()}
    assert abs(top["spectator"] + 89.8) < 0.3 and dist(np.array([[-60.0, -96, -80]]))[0] == 0, top
    print("highest reach", top)
    if len(sys.argv) > 1:
        for name, pts in json.load(open(sys.argv[1])).items():
            print(name, {k: clearance(g, pts) for k, g in clouds.items()})
