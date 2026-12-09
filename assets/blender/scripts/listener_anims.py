# Authors the Listener's initial clips on Listener_Rigged.blend and saves it in place (only the actions change).
# Run: blender -b assets/blender/Listener_Rigged.blend --python assets/blender/scripts/listener_anims.py
# Clips are parameter scripts below: upper body by forward kinematics about the joint pivots (Euler degrees in
# Blender world axes, as in listener_review.py: +X on Chest/Stump bends forward, -X swings a hanging limb forward,
# arm L abducts with -Y, R with +Y, +Z yaws the creature's left side back), legs by analytic 2-bone IK so every
# foot stays planted where the clip puts it. Every frame is keyed (linear), so Blender, the review and the Roblox
# export all see exactly the same pose. Locomotion is in place: the HumanoidRootPart bone never moves.
import bpy, math, json
from mathutils import Vector as V, Matrix, Euler

FPS = 30
sc = bpy.data.scenes["Listener"]
sc.render.fps = FPS
arm = bpy.data.objects["Listener_Rig"]
B = arm.data.bones
REST = {b.name: b.matrix_local.copy() for b in B}
PIV = {b.name: b.head_local.copy() for b in B}
SEGS = [b.name for b in B if b.name != "HumanoidRootPart"]
PARENT = {b.name: b.parent.name for b in B if b.parent}
L = lambda s: "Listener_" + s
T = Matrix.Translation

def E(d):
    return Euler([math.radians(x) for x in d], "XYZ").to_matrix().to_4x4()

def about(c, rot4):
    return T(c) @ rot4 @ T(-c)

LEG = {}
for s in "LR":
    h, k, a = PIV[L("Thigh_" + s)], PIV[L("Shin_" + s)], PIV[L("Foot_" + s)]
    g = V((a.x, -0.80, 0.0))  # front toe tips: the heel-off roll pivot on the floor
    d0 = (a - h).normalized()
    p0 = ((k - h) - (k - h).dot(d0) * d0).normalized()
    LEG[s] = dict(h=h, k=k, a=a, g=g, L1=(k - h).length, L2=(a - k).length, p0=p0, n0=(k - h).cross(a - h).normalized())

def frame3(u, n):
    return Matrix((u, n, u.cross(n))).transposed()

def solve_leg(s, S_pel, foot):
    """foot = (dx, dy, dz, heel_deg): toe pivot offset from rest and heel-off roll about the toe tips."""
    lg = LEG[s]
    dx, dy, dz, th = foot
    S_foot = T(lg["g"] + V((dx, dy, dz))) @ E((th, 0, 0)) @ T(-lg["g"])
    A = S_foot @ lg["a"]
    H = S_pel @ lg["h"]
    d = A - H
    D = d.length
    reach = D / (lg["L1"] + lg["L2"])
    D = min(max(D, abs(lg["L1"] - lg["L2"]) + 1e-3), (lg["L1"] + lg["L2"]) * 0.999)
    dn = d.normalized()
    along = (lg["L1"] ** 2 - lg["L2"] ** 2 + D * D) / (2 * D)
    hgt = math.sqrt(max(lg["L1"] ** 2 - along * along, 0))
    pole = S_pel.to_3x3() @ lg["p0"]
    perp = (pole - pole.dot(dn) * dn).normalized()
    K = H + dn * along + perp * hgt
    n = (K - H).cross(A - H).normalized()
    u0, w0 = (lg["k"] - lg["h"]).normalized(), (lg["a"] - lg["k"]).normalized()
    Qt = frame3((K - H).normalized(), n) @ frame3(u0, lg["n0"]).transposed()
    Qs = frame3((A - K).normalized(), n) @ frame3(w0, lg["n0"]).transposed()
    return {L("Thigh_" + s): T(H) @ Qt.to_4x4() @ T(-lg["h"]), L("Shin_" + s): T(K) @ Qs.to_4x4() @ T(-lg["k"]),
            L("Foot_" + s): S_foot}, reach

FK = ["Chest", "Stump", "UpperArm_L", "Forearm_L", "Hand_L", "UpperArm_R", "Forearm_R", "Hand_R"]
ZERO = {"pel": (0, 0, 0, 0, 0, 0), "foot_L": (0, 0, 0, 0), "foot_R": (0, 0, 0, 0), **{j: (0, 0, 0) for j in FK}}

def world(P):
    """Pose parameters -> world delta S per segment (rest = identity), plus the legs' reach ratios."""
    P = {**ZERO, **P}
    dx, dy, dz, rx, ry, rz = P["pel"]
    S = {"HumanoidRootPart": Matrix.Identity(4)}
    S[L("Pelvis")] = T((dx, dy, dz)) @ about(PIV[L("Pelvis")], E((rx, ry, rz)))
    for j in FK:
        S[L(j)] = S[PARENT[L(j)]] @ about(PIV[L(j)], E(P[j]))
    reach = {}
    for s in "LR":
        legs, reach[s] = solve_leg(s, S[L("Pelvis")], P["foot_" + s])
        S.update(legs)
    return S, reach

def mix(a, b, t):
    out = {}
    for k in set(a) | set(b):
        va, vb = a.get(k, ZERO[k]), b.get(k, ZERO[k])
        out[k] = tuple(x + (y - x) * t for x, y in zip(va, vb))
    return out

def add(P, Q):
    out = dict(P)
    for k, v in Q.items():
        out[k] = tuple(x + y for x, y in zip(out.get(k, ZERO[k]), v))
    return out

EASE = {"lin": lambda t: t, "io": lambda t: t * t * (3 - 2 * t), "in": lambda t: t ** 2.2,
        "out": lambda t: 1 - (1 - t) ** 2.2, "snap": lambda t: 1 - (1 - t) ** 4}

def keyed(keys, t):
    """keys: [(time_s, pose, ease_into_this_key)]"""
    for (t0, p0, _), (t1, p1, e) in zip(keys, keys[1:]):
        if t <= t1:
            return mix(p0, p1, EASE[e]((t - t0) / (t1 - t0)))
    return keys[-1][1]

def mirror(P):
    out = {}
    for k, v in P.items():
        k2 = k.replace("_L", "_#").replace("_R", "_L").replace("_#", "_R")
        if k == "pel":
            out[k] = (-v[0], v[1], v[2], v[3], -v[4], -v[5])
        elif k.startswith("foot_"):
            out[k2] = (-v[0], v[1], v[2], v[3])
        else:
            out[k2] = (v[0], -v[1], -v[2])
    return out

TAU = 2 * math.pi
sin, cos = math.sin, math.cos

# ---------------------------------------------------------------- poses
NEUTRAL = {"Chest": (4, 0, 0), "Stump": (3, 0, 0), "UpperArm_L": (-2, -2, 0), "UpperArm_R": (-2, 2, 0),
           "Forearm_L": (-6, 0, 0), "Forearm_R": (-6, 0, 0), "Hand_L": (-4, 0, 0), "Hand_R": (-4, 0, 0)}
DORMANT = {"pel": (0, 0.15, -0.55, 6, 0, 0), "Chest": (34, 0, 3), "Stump": (32, 4, 6),
           "UpperArm_L": (-17, -3, 0), "UpperArm_R": (-21, 2, 2), "Forearm_L": (-8, 0, 0), "Forearm_R": (-4, 0, 0),
           "Hand_L": (-6, 0, 0), "Hand_R": (-12, 0, 0)}

def dormant(t):  # 4 s loop: slow shallow "breath" in the ribcage, the stump lagging, one restrained hand twitch
    b = sin(TAU * t / 4)
    P = add(DORMANT, {"Chest": (0.6 * b, 0, 0), "Stump": (0.7 * sin(TAU * t / 4 - 0.7), 0, 0.3 * b),
                      "pel": (0, 0, -0.012 * b, 0, 0, 0)})
    tw = math.exp(-((t - 2.6) / 0.06) ** 2)
    return add(P, {"Hand_R": (-1.6 * tw, 0, 0), "Forearm_R": (-0.5 * tw, 0, 0)})

WAKE = [(0.00, DORMANT, "lin"),
        (0.30, add(DORMANT, {"Stump": (4, 0, 5), "Hand_R": (-6, 0, 0)}), "snap"),
        (0.55, add(DORMANT, {"Stump": (3, 0, 4), "Hand_R": (-3, 0, 0)}), "io"),
        (1.20, {**DORMANT, "pel": (0, 0.08, -0.12, 12, 0, 0), "Chest": (40, 0, 2), "Stump": (38, 4, 8)}, "io"),
        (1.75, {**NEUTRAL, "pel": (0, 0, 0.03, 2, 0, 0), "Chest": (-8, 2, -3), "Stump": (40, 0, 8),
                "UpperArm_L": (8, -7, 0), "UpperArm_R": (10, 8, 0), "Forearm_L": (-2, 0, 0), "Forearm_R": (0, 0, 0)}, "io"),
        (2.15, {**NEUTRAL, "Chest": (6, 0, 0), "Stump": (-7, -4, -7), "UpperArm_L": (-5, -4, 0), "UpperArm_R": (-4, 5, 0)}, "io"),
        (2.50, NEUTRAL, "io")]

LISTEN = {"pel": (0, 0, -0.1, 2, 0, 0), "Chest": (2, 0, 10), "Stump": (-2, -6, -6),
          "UpperArm_L": (-4, -3, 0), "UpperArm_R": (-2, 4, 0), "Forearm_L": (-14, 0, 0), "Forearm_R": (-10, 0, 0),
          "Hand_L": (-10, 0, 0), "Hand_R": (-6, 0, 0)}

def listen(t):  # 3 s loop: rigid stillness; the ribcage scans and resonates (6 Hz tremor in pulses), nothing else moves
    pulse = 0.35 + 0.65 * sin(TAU * t / 1.5) ** 2
    trem = pulse * sin(TAU * 6 * t)
    return add(LISTEN, {"Chest": (0.6 * sin(TAU * 2 * t / 3) + 0.30 * trem, 0.20 * trem, 3 * sin(TAU * t / 3)),
                        "Stump": (0, 0, -1.2 * sin(TAU * t / 3 - 0.4))})

def gait(phi, beta, front, rng, lift, heel):
    """One foot over a cycle: stance slides the toe back at constant speed, swing returns it with a lifted Hermite arc
    whose end tangents match the stance speed (no touchdown or lift-off slip)."""
    phi %= 1.0
    if phi < beta:
        return (0, front + rng * phi / beta, 0, 0), True
    u = (phi - beta) / (1 - beta)
    m = rng / beta * (1 - beta)  # stance dy/dphi expressed per unit of u
    h00, h10, h01, h11 = 2 * u**3 - 3 * u**2 + 1, u**3 - 2 * u**2 + u, -2 * u**3 + 3 * u**2, u**3 - u**2
    y = h00 * (front + rng) + h10 * m + h01 * front + h11 * m
    z = lift * sin(math.pi * u) ** 1.5 * (1 - 0.35 * u)
    th = heel * sin(math.pi * min(u / 0.55, 1.0))
    return (0, y, z, th), False

WALK = dict(frames=21, beta=0.60, speed=7.0, front=-1.45, lift=0.30, heel=30, drop=0.35)
HUNT = dict(frames=12, beta=0.36, speed=18.0, front=-1.29, lift=0.55, heel=42, drop=0.50)
INVESTIGATE = dict(frames=17, beta=0.50, speed=10.0, front=-1.40, lift=0.40, heel=36, drop=0.42)
for g in (WALK, HUNT, INVESTIGATE):
    g["T"] = g["frames"] / FPS
    g["range"] = g["beta"] * g["speed"] * g["T"]  # toe travel during stance = speed x stance time

def walk(t):
    g = WALK
    phi = t / g["T"]
    fl, cl = gait(phi, g["beta"], g["front"], g["range"], g["lift"], g["heel"])
    fr, cr = gait(phi + 0.5, g["beta"], g["front"], g["range"], g["lift"], g["heel"])
    c = cos(TAU * phi)
    bob = 0.05 * cos(2 * TAU * (phi - g["beta"] / 2))
    return {**NEUTRAL, "pel": (0, 0, -g["drop"] + bob, 0, 0, 1.5 * c), "foot_L": fl, "foot_R": fr,
            "Chest": (8, 1.2 * sin(TAU * phi), -2.5 * c), "Stump": (4 + 1.0 * cos(2 * TAU * phi - 0.8), 0, 1.5 * c),
            "UpperArm_L": (5 * c, -2, 0), "UpperArm_R": (-5 * c, 2, 0),
            "Forearm_L": (-8 + 3 * cos(TAU * phi - 0.7), 0, 0), "Forearm_R": (-8 - 3 * cos(TAU * phi - 0.7), 0, 0),
            "Hand_L": (-5, 0, 0), "Hand_R": (-5, 0, 0)}

def hunt(t):
    g = HUNT
    phi = t / g["T"]
    fl, _ = gait(phi, g["beta"], g["front"], g["range"], g["lift"], g["heel"])
    fr, _ = gait(phi + 0.5, g["beta"], g["front"], g["range"], g["lift"], g["heel"])
    c = cos(TAU * phi)
    bob = -0.08 * cos(2 * TAU * (phi - g["beta"] / 2))
    jerk = sin(2 * TAU * phi) ** 3  # sharp, uneven lurch each step
    return {"pel": (0, 0.05, -g["drop"] + bob, 12, 3.0 * c, 4.0 * c), "foot_L": fl, "foot_R": fr,
            "Chest": (24 + 2 * jerk, 3.0 * c, -4.0 * c), "Stump": (14 + 4 * jerk, 0, 3 * sin(4 * TAU * phi)),
            "UpperArm_L": (16 + 4 * c, -3, 0), "UpperArm_R": (16 - 4 * c, 3, 0),
            "Forearm_L": (-38, 0, 0), "Forearm_R": (-38, 0, 0), "Hand_L": (-14, 0, 0), "Hand_R": (-14, 0, 0)}

WIND = {**NEUTRAL, "pel": (0, 0.10, -0.22, -2, 0, -6), "Chest": (-6, 0, -18), "Stump": (-10, 0, -8),
        "UpperArm_R": (55, 24, 0), "Forearm_R": (-70, 0, 0), "Hand_R": (-20, 0, 0), "UpperArm_L": (-10, -6, 0)}
WIND_PEAK = add(WIND, {"Chest": (-2, 0, -6), "UpperArm_R": (12, 6, 0), "Forearm_R": (-10, 0, 0), "Stump": (-3, 0, -2)})
STRIKE = {**NEUTRAL, "pel": (0, -0.15, -0.30, 6, 0, 8), "Chest": (20, 0, 16), "Stump": (14, 0, 6),
          "UpperArm_R": (-55, 4, 0), "Forearm_R": (-6, 0, 0), "Hand_R": (-8, 0, 0), "UpperArm_L": (18, -4, 0),
          "Forearm_L": (-12, 0, 0)}
ATTACK = [(0.00, NEUTRAL, "lin"), (0.30, WIND, "io"), (0.80, WIND_PEAK, "out"), (0.93, STRIKE, "snap"),
          (1.10, add(STRIKE, {"Chest": (3, 0, 2), "UpperArm_R": (-4, 0, 0)}), "out"), (1.50, NEUTRAL, "io")]

# #034 additions, local only (not uploaded): Investigating's 10 st/s walk, Lost's stationary search, the post-kill pause.
def investigate(t):  # purposeful stalk toward a noise: forward-leaning, chest leading, stump craned toward the goal
    g = INVESTIGATE
    phi = t / g["T"]
    fl, _ = gait(phi, g["beta"], g["front"], g["range"], g["lift"], g["heel"])
    fr, _ = gait(phi + 0.5, g["beta"], g["front"], g["range"], g["lift"], g["heel"])
    c = cos(TAU * phi)
    bob = -0.06 * cos(2 * TAU * (phi - g["beta"] / 2))
    return {"pel": (0, 0.03, -g["drop"] + bob, 6, 1.5 * c, 2.5 * c), "foot_L": fl, "foot_R": fr,
            "Chest": (15, 1.5 * c, -3.0 * c), "Stump": (-4 + 1.5 * cos(2 * TAU * phi - 0.8), 0, 2.0 * c),
            "UpperArm_L": (8 + 4 * c, -3, 0), "UpperArm_R": (8 - 4 * c, 3, 0),
            "Forearm_L": (-22 + 3 * cos(TAU * phi - 0.7), 0, 0), "Forearm_R": (-22 - 3 * cos(TAU * phi - 0.7), 0, 0),
            "Hand_L": (-9, 0, 0), "Hand_R": (-9, 0, 0)}

SEARCH = {**LISTEN, "pel": (0, 0, -0.18, 5, 0, 0), "Chest": (10, 0, 0), "Stump": (4, 0, 0),
          "Forearm_L": (-18, 0, 0), "Forearm_R": (-18, 0, 0)}
LOST = [(0.00, SEARCH, "lin"),  # 3 s loop: abrupt ribcage turns between held scans, the stump lagging each turn
        (0.25, add(SEARCH, {"pel": (0, 0, 0, 0, 0, 6), "Chest": (0, 0, 18), "Stump": (0, -3, 4)}), "snap"),
        (0.95, add(SEARCH, {"pel": (0, 0, 0, 0, 0, 6), "Chest": (2, 0, 20), "Stump": (-3, -5, 10)}), "io"),
        (1.20, add(SEARCH, {"pel": (0, 0, 0, 0, 0, -6), "Chest": (0, 0, -18), "Stump": (0, 3, -4)}), "snap"),
        (1.90, add(SEARCH, {"pel": (0, 0, 0, 0, 0, -6), "Chest": (2, 0, -20), "Stump": (-3, 5, -10),
                            "Hand_L": (-6, 0, 0)}), "io"),
        (2.30, add(SEARCH, {"Chest": (6, 0, 0), "Stump": (8, 0, 0)}), "io"),
        (3.00, SEARCH, "io")]

def lost(t):
    return add(keyed(LOST, t), {"Chest": (0.25 * sin(TAU * 6 * t), 0, 0)})  # the Listen resonance, faint

LOOM = {**NEUTRAL, "pel": (0, 0.20, -0.50, 14, 0, 0), "Chest": (38, 0, 4), "Stump": (30, 4, 10),
        "UpperArm_L": (-16, -4, 0), "UpperArm_R": (-22, 4, 0), "Forearm_L": (-10, 0, 0), "Forearm_R": (-6, 0, 0),
        "Hand_L": (-8, 0, 0), "Hand_R": (-12, 0, 0)}
POSTKILL = [(0.00, NEUTRAL, "lin"),  # 3 s = PostKillPause: stoop over the body, listen down at it, straighten
            (0.70, LOOM, "io"),
            (1.40, add(LOOM, {"Stump": (4, 6, 12)}), "io"),
            (1.55, add(LOOM, {"Stump": (6, 6, 13), "Hand_R": (-6, 0, 0)}), "snap"),
            (2.20, add(LOOM, {"Stump": (2, -3, -4)}), "io"),
            (3.00, NEUTRAL, "io")]

CLIPS = {  # name: (sampler, length s, loop, Roblox priority, authored ground speed, markers {name: seconds})
    "DormantIdle": (dormant, 4.0, True, "Idle", 0.0, {}),
    "Wake": (lambda t: keyed(WAKE, t), 2.5, False, "Action", 0.0, {"Awake": 2.5}),
    "Listen": (listen, 3.0, True, "Action", 0.0, {}),
    "PatrolWalk": (walk, WALK["T"], True, "Movement", WALK["speed"], {"Footstep": 0.0, "Footstep2": WALK["T"] / 2}),
    "HuntRun": (hunt, HUNT["T"], True, "Movement", HUNT["speed"], {"Footstep": 0.0, "Footstep2": HUNT["T"] / 2}),
    "AttackStrike": (lambda t: keyed(ATTACK, t), 1.5, False, "Action2", 0.0, {"Strike": 0.8, "Extended": 0.93}),
    "InvestigateWalk": (investigate, INVESTIGATE["T"], True, "Movement", INVESTIGATE["speed"],
                        {"Footstep": 0.0, "Footstep2": INVESTIGATE["T"] / 2}),
    "LostSearch": (lost, 3.0, True, "Action", 0.0, {}),
    "PostKill": (lambda t: keyed(POSTKILL, t), 3.0, False, "Action", 0.0, {}),
}

# ---------------------------------------------------------------- key every frame
bpy.context.preferences.edit.keyframe_new_interpolation_type = "LINEAR"
arm.animation_data_create()
for pb in arm.pose.bones:
    pb.rotation_mode = "QUATERNION"
report = {}
for name, (fn, length, loop, prio, speed, markers) in CLIPS.items():
    old = bpy.data.actions.get(name)
    if old:
        bpy.data.actions.remove(old)
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    arm.animation_data.action = act
    n = round(length * FPS)
    prev = {}
    maxreach = 0.0
    for f in range(n + 1):
        S, reach = world(fn(f / FPS if not loop else (f % n) / FPS))
        maxreach = max(maxreach, *reach.values())
        for seg in SEGS:
            D = S[PARENT[seg]].inverted() @ S[seg]  # child relative to parent, world-rest axes
            basis = REST[seg].inverted() @ D @ REST[seg]
            loc, q, _ = basis.decompose()
            if seg in prev and prev[seg].dot(q) < 0:
                q.negate()
            prev[seg] = q
            pb = arm.pose.bones[seg]
            pb.rotation_quaternion = q
            pb.keyframe_insert("rotation_quaternion", frame=f, group=seg)
            if seg == L("Pelvis"):
                pb.location = loc
                pb.keyframe_insert("location", frame=f, group=seg)
    act.use_frame_range = True
    act.frame_start, act.frame_end = 0, n
    act.use_cyclic = loop
    for mk, ts in markers.items():
        act.pose_markers.new(mk).frame = round(ts * FPS)
    act["roblox"] = json.dumps(dict(loop=loop, priority=prio, authored_speed=speed, length=length, fps=FPS))
    # proof: evaluated bone-parented meshes match the authored world deltas
    err = 0.0
    for f in range(0, n + 1, max(1, n // 6)):
        sc.frame_set(f)
        S, _ = world(fn(f / FPS if not loop else (f % n) / FPS))
        for seg in SEGS:
            M = bpy.data.objects[seg].matrix_world
            err = max(err, max(abs(x) for r in (M - S[seg]) for x in r))
    report[name] = dict(frames=n, seconds=round(n / FPS, 3), loop=loop, priority=prio, speed=speed,
                        leg_reach_max=round(maxreach, 3), eval_err=round(err, 6), markers=markers)
for g, nm in ((WALK, "PatrolWalk"), (HUNT, "HuntRun"), (INVESTIGATE, "InvestigateWalk")):
    report[nm].update(stride_cycle=round(g["speed"] * g["T"], 3), stance_travel=round(g["range"], 3),
                      toe_front=g["front"], toe_back=round(g["front"] + g["range"], 3), duty=g["beta"])
arm.animation_data.action = bpy.data.actions["DormantIdle"]
sc.frame_set(0)
bpy.ops.wm.save_mainfile(compress=True)
print("ANIM_REPORT " + json.dumps(report))
