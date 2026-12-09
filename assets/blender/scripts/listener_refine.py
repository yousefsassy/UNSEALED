# The Listener ("The Resonant"): detailed refinement of the approved blockout (Prompt #032).
# Reads Listener_Blockout.blend (never saved) and writes Listener.blend.
# Run from the repo root:
#   blender -b assets/blender/Listener_Blockout.blend --python assets/blender/scripts/listener_refine.py -- assets/blender/Listener.blend
# Units: 1 Blender unit = 1 stud. Front -Y, up +Z, every segment origin at (0,0,0) (bottom centre).
# Kept from the blockout: spine vertebrae and core, scapulae, the whole pelvis, all pivots except elbow/wrist
# (pulled in for an idle half-width near 1.5). Rebuilt: neck termination, ribs, harp frame and tendons, limbs.
import bpy, bmesh, math, random, sys, json
from mathutils import Vector as V, Matrix, Quaternion

OUT = sys.argv[sys.argv.index("--") + 1]
sc = bpy.data.scenes["Listener"]
BONE, DARK, TEND = 0, 1, 2

# ---------------------------------------------------------------- geometry helpers
def cr(p0, p1, p2, p3, t):
    t2, t3 = t * t, t * t * t
    return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)

def lerp(a, b, t):
    return a + (b - a) * t

def sample(pts, res):
    pts = [V(p) for p in pts]
    m = len(pts) - 1
    out = []
    for i in range(m * res + 1):
        u = i / res
        k = min(int(u), m - 1)
        out.append((cr(pts[max(k - 1, 0)], pts[k], pts[k + 1], pts[min(k + 2, m)], u - k), k, u - k))
    return out

def sweep(bm, pts, radii, sides=6, res=2, cap0="round", cap1="round", mat=BONE, matfn=None,
          flat=(1.0, 1.0), up=None, jag=0.0, rng=None):
    """Tube along a Catmull-Rom curve. radii per control point. flat=(along n, along b).
    up: keep the n axis near this vector (flat bands such as ribs). matfn(i, N) -> material per interval.
    jag > 0: the end ring is broken (alternating offsets) and capped with exposed mineral."""
    S = sample(pts, res)
    N = len(S) - 1
    P = [s[0] for s in S]
    R = [lerp(radii[k], radii[min(k + 1, len(radii) - 1)], t) for (_, k, t) in S]
    FL = [(lerp(V(flat[k]), V(flat[min(k + 1, len(flat) - 1)]), t) if isinstance(flat, list) else V(flat)) for (_, k, t) in S]
    T = [(P[min(i + 1, N)] - P[max(i - 1, 0)]).normalized() for i in range(N + 1)]
    ref = V(up) if up else (V((0, 0, 1)) if abs(T[0].z) < 0.9 else V((1, 0, 0)))
    n = (ref - T[0] * ref.dot(T[0])).normalized()
    rings = []
    for i in range(N + 1):
        if i:
            if up:
                c = V(up) - T[i] * V(up).dot(T[i])
                n = c.normalized() if c.length > 1e-4 else n
            else:
                n = T[i - 1].rotation_difference(T[i]) @ n
                n = (n - T[i] * n.dot(T[i])).normalized()
        b = T[i].cross(n)
        ring = []
        for j in range(sides):
            a = 2 * math.pi * j / sides
            ring.append(bm.verts.new(P[i] + n * math.cos(a) * R[i] * FL[i][0] + b * math.sin(a) * R[i] * FL[i][1]))
        rings.append(ring)
    faces = []
    for i in range(N):
        mi = matfn(i, N) if matfn else mat
        for j in range(sides):
            f = bm.faces.new((rings[i][j], rings[i][(j + 1) % sides], rings[i + 1][(j + 1) % sides], rings[i + 1][j]))
            f.material_index = mi
            faces.append(f)
    if jag and rng:
        for j, v in enumerate(rings[-1]):
            v.co += T[-1] * R[-1] * (jag if j % 2 else -jag * 0.5) * rng.uniform(0.6, 1.3)

    def cap(ring, c, t, r, kind, mi):
        if kind == "round":
            ring2 = [bm.verts.new(c + (v.co - c) * 0.6 + t * r * 0.5) for v in ring]
            for j in range(sides):
                f = bm.faces.new((ring[j], ring[(j + 1) % sides], ring2[(j + 1) % sides], ring2[j]))
                f.material_index = mi
                faces.append(f)
            ring, pole = ring2, bm.verts.new(c + t * r * 0.82)
        elif kind == "point":
            pole = bm.verts.new(c + t * r * 1.6)
        else:  # flat ("none" too: buried ends stay closed) / broken: recessed exposed core
            pole = bm.verts.new(c - t * r * (0.25 if kind == "broken" else 0.0))
            mi = DARK if kind == "broken" else mi
        for j in range(sides):
            f = bm.faces.new((ring[j], ring[(j + 1) % sides], pole))
            f.material_index = mi
            faces.append(f)

    cap(rings[0], P[0], -T[0], R[0], cap0, matfn(0, N) if matfn else mat)
    cap(rings[-1], P[-1], T[-1], R[-1], "broken" if jag else cap1, matfn(N - 1, N) if matfn else mat)
    return faces, P

def ball(bm, c, r, mat=DARK, seg=8, rings=5, scale=(1, 1, 1), rot=None):
    M = Matrix.Translation(V(c))
    if rot:
        M = M @ rot.to_matrix().to_4x4()
    M = M @ Matrix.Diagonal((scale[0], scale[1], scale[2], 1.0))
    res = bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=r, matrix=M)
    faces = list({f for v in res["verts"] for f in v.link_faces})
    for f in faces:
        f.material_index = mat
    return faces

def ends_dark(first=1, last=1):
    return lambda i, N: DARK if (i < first or i >= N - last) else BONE

def islands(bm):
    bm.faces.ensure_lookup_table()
    seen, out = set(), []
    for f in bm.faces:
        if f.index in seen:
            continue
        stack, comp = [f], []
        seen.add(f.index)
        while stack:
            g = stack.pop()
            comp.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h.index not in seen:
                        seen.add(h.index)
                        stack.append(h)
        vs = {v for g in comp for v in g.verts}
        mn = V([min(v.co[i] for v in vs) for i in range(3)])
        mx = V([max(v.co[i] for v in vs) for i in range(3)])
        out.append(dict(faces=comp, tris=sum(len(g.verts) - 2 for g in comp),
                        mats={g.material_index for g in comp}, mn=mn, mx=mx))
    return out

def edit(name, keep, build, sharp_kept=0):
    """keep(island)->bool for blockout islands; build(bm) adds new geometry."""
    ob = bpy.data.objects[name]
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    kept, drop = [], []
    for isl in islands(bm):
        (kept if keep(isl) else drop).append(isl)
    bmesh.ops.delete(bm, geom=[f for isl in drop for f in isl["faces"]], context="FACES")
    kept_faces = {f for isl in kept for f in isl["faces"] if f.is_valid}
    new_faces = build(bm) or []
    bmesh.ops.recalc_face_normals(bm, faces=[f for f in new_faces if f.is_valid])
    for f in bm.faces:
        f.smooth = True
    # kept blockout pieces keep hard creases only where sharp_kept asks; everything new is fully smooth
    for e in bm.edges:
        e.smooth = True
        if sharp_kept and len(e.link_faces) == 2 and all(f in kept_faces for f in e.link_faces):
            if e.calc_face_angle(0.0) > math.radians(sharp_kept):
                e.smooth = False
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.update()

# ---------------------------------------------------------------- pivots (blockout, elbow/wrist pulled in)
J = {o.name: o.location.copy() for o in bpy.data.collections["Listener_Joints_NotExported"].objects}
for s, sfx in ((1, "L"), (-1, "R")):
    J["Joint_Elbow_" + sfx] = V((1.38 * s, 0.34, 5.594))
    J["Joint_Wrist_" + sfx] = V((1.34 * s, -0.22, 3.274))
    bpy.data.objects["Joint_Elbow_" + sfx].location = J["Joint_Elbow_" + sfx]
    bpy.data.objects["Joint_Wrist_" + sfx].location = J["Joint_Wrist_" + sfx]

# ---------------------------------------------------------------- neck: broken, incomplete vertebral termination
def vertebra(bm, c, axis, r, rng, spine=0.04, trans=0.0, lean=0.0):
    """Organic vertebra: barrel body, dorsal spinous process, two unequal transverse processes."""
    axis = axis.normalized()
    dors = V((0, axis.z, -axis.y)).normalized()  # dorsal: axis turned back/up in the YZ plane
    lat = axis.cross(dors).normalized()
    h = r * 1.15
    f, _ = sweep(bm, [c - axis * h / 2, c, c + axis * h / 2], [r * 0.82, r, r * 0.86], sides=6, res=1, cap0="flat", cap1="flat")
    sp = spine * rng.uniform(0.8, 1.15)
    g, _ = sweep(bm, [c + dors * r * 0.5, c + dors * (r + sp) - axis * sp * 0.9 + lat * lean], [r * 0.5, r * 0.22], sides=4,
                 res=1, cap0="flat", cap1="point")
    f += g
    for sgn in ((1, -1) if trans else ()):
        t = trans * rng.uniform(0.75, 1.2)
        g, _ = sweep(bm, [c + lat * sgn * r * 0.6 + dors * r * 0.25, c + lat * sgn * (r + t) + dors * r * 0.35 - axis * t * 0.4],
                     [r * 0.3, r * 0.12], sides=4, res=1, cap0="flat", cap1="point")
        f += g
    return f

def neck_build(bm):
    rng = random.Random(32)
    f = []
    # same centres as the blockout chain, drifting to the creature's left (+X) so the front view is not mirrored
    cents = [V((0.0, 0.395, 7.73)), V((0.025, 0.295, 7.905)), V((0.055, 0.17, 8.07)), V((0.085, 0.02, 8.21))]
    frag_a, frag_b = V((0.10, -0.08, 8.275)), V((0.11, -0.18, 8.21))
    chain = [V((0, 0.42, 7.62))] + cents + [frag_a]
    for k, c in enumerate(cents):
        axis = chain[k + 2] - chain[k]
        f += vertebra(bm, c, axis, (0.075, 0.072, 0.068, 0.066)[k], rng, lean=0.03 * k)
    # mineral core rod through the chain, protruding past the break
    g, _ = sweep(bm, chain + [V((0.115, -0.21, 8.13))], [0.04, 0.038, 0.036, 0.034, 0.032, 0.03, 0.026],
                 sides=5, res=1, cap0="flat", cap1="flat", mat=DARK)
    f += g
    # last vertebral body, snapped across: the jagged face shows the mineral interior
    g, _ = sweep(bm, [V((0.09, 0.0, 8.245)), frag_a, frag_b], [0.07, 0.076, 0.072], sides=7, res=1,
                 cap0="flat", mat=BONE, jag=0.45, rng=rng)
    f += g
    # incomplete neural arch: one side only, broken off above the canal
    g, _ = sweep(bm, [V((0.15, -0.04, 8.30)), V((0.165, -0.09, 8.335)), V((0.13, -0.13, 8.345))],
                 [0.028, 0.024, 0.02], sides=5, res=1, cap0="flat", mat=BONE, jag=0.4, rng=rng)
    f += g
    # two unequal broken processes, angled down and back (never upward: no horns)
    g, _ = sweep(bm, [V((0.05, -0.1, 8.27)), V((-0.04, -0.06, 8.21)), V((-0.09, 0.0, 8.12))], [0.032, 0.024, 0.016],
                 sides=5, res=1, cap0="flat", mat=BONE, jag=0.5, rng=rng)
    f += g
    g, _ = sweep(bm, [V((0.16, -0.14, 8.26)), V((0.22, -0.13, 8.2))], [0.028, 0.018], sides=5, res=1, cap0="flat",
                 mat=BONE, jag=0.6, rng=rng)
    f += g
    # frayed fibres hanging from the exposed core
    tip = V((0.115, -0.21, 8.13))
    for dx, dy, L, r in ((-0.03, 0.0, 0.56, 0.022), (0.025, -0.01, 0.37, 0.02), (0.0, 0.02, 0.24, 0.018), (0.05, 0.01, 0.46, 0.016)):
        p0 = tip + V((dx * 0.4, dy, -0.01))
        p1 = p0 + V((dx, -0.02, -0.06))
        p2 = p1 + V((dx * 0.4, -0.01, -L * 0.45))
        p3 = p2 + V((dx * 0.2, 0.03, -L * 0.55))
        g, _ = sweep(bm, [p0, p1, p2, p3], [r, r * 0.85, r * 0.6, r * 0.35], sides=4, res=1, cap0="flat",
                     cap1="point", mat=TEND)
        f += g
    # one fibre pulled taut back down the chain: tension where none should be
    g, _ = sweep(bm, [V((0.04, -0.16, 8.23)), V((-0.04, 0.03, 8.15)), V((-0.06, 0.2, 8.06))], [0.014, 0.012, 0.014],
                 sides=4, res=1, cap0="flat", cap1="flat", mat=TEND)
    f += g
    return f

edit("Listener_Stump", lambda i: 1 in i["mats"] and i["tris"] == 56, neck_build)

# ---------------------------------------------------------------- chest: ribs, harp frame and tendons
chest = bpy.data.objects["Listener_Chest"]
_bm = bmesh.new(); _bm.from_mesh(chest.data)
_spine = sorted(((isl["mn"] + isl["mx"]) / 2 for isl in islands(_bm)
                 if isl["tris"] == 36 and isl["mats"] == {0} and isl["mn"].y > 0.2), key=lambda c: c.z)
_bm.free()

def spine_y(z):
    for a, b in zip(_spine, _spine[1:]):
        if a.z <= z <= b.z:
            return lerp(a.y, b.y, (z - a.z) / (b.z - a.z))
    return _spine[0].y if z < _spine[0].z else _spine[-1].y

#        z0    xm    xt    yt     d    r
RIBS = [(7.24, 0.80, 0.52, -0.42, 0.50, 0.060),   # six pairs (blockout: seven); tips stay lateral so the
        (6.86, 0.93, 0.62, -0.55, 0.66, 0.066),   # strings, not the ribs, own the front
        (6.47, 0.99, 0.70, -0.62, 0.80, 0.070),
        (6.08, 1.00, 0.74, -0.66, 0.88, 0.071),
        (5.70, 0.96, 0.70, -0.70, 0.82, 0.068),   # meets the costal arch
        (5.38, 0.85, 0.84, -0.22, 0.48, 0.058)]   # floating rib, shortened for waist/thigh clearance

def chest_build(bm):
    f = []
    tips = {}
    for s, seed in ((1, 11), (-1, 12)):
        rng = random.Random(seed)
        for k, (z0, xm, xt, yt, d, r) in enumerate(RIBS):
            z0 += rng.uniform(-0.035, 0.035)
            xm += rng.uniform(-0.025, 0.015)
            d += rng.uniform(-0.04, 0.04)
            yt += rng.uniform(-0.035, 0.035)
            ys = spine_y(z0)
            # head at the vertebra, angled back, widest at the flank, then a steep forward-down sweep
            pts = [V((0.07, ys + 0.02, z0 + 0.02)), V((0.36, ys + 0.12, z0 - 0.04)), V((xm, 0.12, z0 - 0.33 * d)),
                   V(((xm + xt) / 2 + 0.08, yt * 0.62, z0 - 0.72 * d)), V((xt, yt, z0 - d))]
            rad = [r * 0.8, r * 0.95, r * 0.9, r * 0.82, r * 0.68]
            fl = [(1.1, 0.8), (1.5, 0.62), (1.85, 0.48), (1.6, 0.55), (1.2, 0.75)]
            broken = (s == -1 and k == 3)
            if broken:  # one rib snapped short, splintered end
                pts, rad, fl = pts[:4], rad[:4], fl[:4]
            pts = [V((p.x * s, p.y, p.z)) for p in pts]
            g, P = sweep(bm, pts, rad, sides=6, res=2, cap0="flat", cap1="round", matfn=ends_dark(1, 0),
                         flat=fl, up=(0, 0, 1), jag=0.8 if broken else 0.0, rng=rng)
            f += g
            tips[(s, k)] = P[-1]
            if s == 1 and k == 1:  # old healed fracture: mineral callus mid-rib
                c = P[len(P) // 2 + 1]
                f += ball(bm, c, 0.075, DARK, seg=6, rings=4, scale=(1.0, 0.8, 1.15))
    # costal arch: the lower anchor of the strings, grown from the fifth rib tips
    tl, tr = tips[(1, 4)], tips[(-1, 4)]
    arch_pts = [tl + V((0.03, 0.03, 0.02)), V((0.40, -0.80, 4.99)), V((0.07, -0.87, 4.84)), V((-0.24, -0.85, 4.88)),
                V((-0.50, -0.77, 5.04)), tr + V((-0.03, 0.03, 0.02))]
    g, AP = sweep(bm, arch_pts, [0.06, 0.066, 0.078, 0.07, 0.064, 0.06], sides=6, res=2, cap0="flat", cap1="flat", mat=BONE,
                  flat=(1.25, 0.85), up=(0, 0, 1))
    f += g
    f += ball(bm, V((0.07, -0.9, 4.79)), 0.085, BONE, seg=6, rings=4, scale=(1.3, 0.9, 1.0))  # xiphoid keel
    # yoke: two clavicular bones fused at an off-centre knot
    knot = V((0.07, -0.74, 7.10))
    YP = []
    for s, lift in ((1, 0.0), (-1, 0.06)):
        pts = [V((1.30 * s, 0.06, 7.50)), V((1.05 * s, -0.12, 7.58 + lift)), V((0.72 * s, -0.40, 7.47 + lift)),
               V((0.38 * s, -0.62, 7.26 + lift * 0.5)), V((0.14 * s + 0.07, -0.72, 7.13)), knot]
        g, P = sweep(bm, pts, [0.11, 0.095, 0.085, 0.08, 0.09, 0.1], sides=6, res=2, cap0="flat", cap1="none", mat=BONE,
                     flat=(1.1, 0.9), up=(0, 0, 1))
        f += g
        YP += P
    f += ball(bm, knot, 0.13, BONE, seg=8, rings=5, scale=(1.0, 0.8, 0.95))
    f += ball(bm, knot + V((-0.07, -0.02, -0.1)), 0.075, BONE, seg=6, rings=4, scale=(1.1, 0.9, 0.9))
    f += ball(bm, knot + V((0.1, 0.02, -0.06)), 0.06, DARK, seg=6, rings=4, scale=(1.4, 0.7, 0.6))  # mineral crust, underside

    def on_curve(P, x, below):
        p = min(P, key=lambda q: abs(q.x - x) + (0 if (q.x >= 0) == (x >= 0) or abs(x) < 0.05 else 9))
        return p + V((0, 0, -below))

    # resonating strings: a fan, tight at the yoke knot, spread over the arch; uneven spacing
    tops = [-0.30, -0.17, -0.05, 0.10, 0.24, 0.37]
    bots = [-0.56, -0.34, -0.13, 0.09, 0.32, 0.53]
    scale = [0.9, 0.85, 1.0, 1.05, 1.0, 0.9]
    bows = [V((0.0, 0.03, 0)), None, V((0.015, 0.02, 0)), V((-0.01, 0.035, 0)), V((0.02, 0.015, 0)), V((0, 0.03, 0))]
    for i, (xt_, xb_) in enumerate(zip(tops, bots)):
        a = on_curve(YP, xt_, 0.035)
        b = on_curve(AP, xb_, -0.06)
        f += ball(bm, b - V((0, 0, 0.02)), 0.062, BONE, seg=6, rings=3, scale=(1.05, 1.0, 0.8))
        r = 0.05 * scale[i]
        if bows[i] is None:  # the snapped string: upper end hangs and curls, a short stub stays below
            g, _ = sweep(bm, [a, a + V((0, 0, -0.16)), a + V((-0.02, -0.04, -0.42)), a + V((-0.07, -0.1, -0.64)),
                              a + V((-0.06, -0.17, -0.74))], [0.07, 0.048, 0.04, 0.03, 0.014], sides=5, res=1,
                         cap0="flat", cap1="point", mat=TEND)
            f += g
            g, _ = sweep(bm, [b, b + V((0, 0, 0.13)), b + V((0.03, -0.06, 0.24))], [0.07, 0.045, 0.016], sides=5, res=1,
                         cap0="flat", cap1="point", mat=TEND)
            f += g
            continue
        D = b - a
        mid = a + D * 0.5 + bows[i]
        pts = [a, a + D * 0.06, a + D * 0.25 + bows[i] * 0.6, mid, b - D * 0.25 + bows[i] * 0.6, b - D * 0.06, b]
        g, _ = sweep(bm, pts, [r * 1.5, r * 1.2, r * 1.0, r * 0.95, r * 1.0, r * 1.2, r * 1.5], sides=6, res=1,
                     cap0="flat", cap1="flat", mat=TEND)
        f += g
    # two deep strings inside the cage (was eight): spine to arch, asymmetric
    for zs, xs, xb_ in ((7.02, 0.12, 0.30), (6.55, -0.12, -0.20)):
        a = V((xs, spine_y(zs) - 0.06, zs))
        b = on_curve(AP, xb_, -0.03)
        D = b - a
        g, _ = sweep(bm, [a, a + D * 0.08, a + D * 0.5, b - D * 0.08, b], [0.05, 0.036, 0.034, 0.036, 0.05], sides=4, res=1,
                     cap0="flat", cap1="flat", mat=TEND)
        f += g
    return f

edit("Listener_Chest",
     lambda i: (i["mats"] == {1} and i["tris"] in (108, 56)) or
               (i["mats"] == {0} and i["tris"] in (36, 16, 84) and i["mn"].y > 0.0),
     chest_build)

# pelvis: kept, minus the lumbar transverse stubs (visual clutter that read as extra ribs); smoothed like the rest
edit("Listener_Pelvis", lambda i: not (i["mats"] == {0} and i["tris"] == 12), lambda bm: [])

# ---------------------------------------------------------------- limbs (left authored at s=+1, right mirrored with variation)
def finger(bm, base, knuckle, length, d0, curl, s, radii, sides=6):
    """Hanging finger: phalanges 44/33/23 %, each joint curls toward the palm (medial) and slightly forward."""
    target = V((-0.85 * s, -0.5, 0.0)).normalized()
    pts, d, p = [base, knuckle], d0.normalized(), V(knuckle)
    for k, (frac, ang) in enumerate(zip((0.44, 0.33, 0.23), curl)):
        axis = d.cross(target)
        if axis.length > 1e-6:
            d = Quaternion(axis.normalized(), math.radians(ang)) @ d
        q = p + d * length * frac
        pts += [lerp(p, q, 0.5), q] if k == 0 else ([lerp(p, q, 0.6), q] if k == 2 else [q])
        p = q
    # rings: base, knuckle, shaft, joint, joint, nail start, tip. Only the small nail is dark (no claws).
    g, _ = sweep(bm, pts, radii, sides=sides, res=1, cap0="flat", cap1="point", matfn=lambda i, N: DARK if i >= N - 1 else BONE)
    return g

def arm(s, seed):
    rng = random.Random(seed)
    sfx = "L" if s > 0 else "R"
    S, E, W = J["Joint_Shoulder_" + sfx], J["Joint_Elbow_" + sfx], J["Joint_Wrist_" + sfx]
    X = lambda x, y, z: V((x * s, y, z))

    def upper(bm):
        f = ball(bm, S, 0.125, DARK, seg=8, rings=4)
        g, _ = sweep(bm, [S + V((0, 0, -0.03)), lerp(S, E, 0.15) + X(0.03, 0.0, 0), lerp(S, E, 0.48) + X(0.035, 0.035, 0),
                          lerp(S, E, 0.82) + X(0.01, 0.02, 0), E + V((0, 0, 0.07))],
                     [0.11, 0.085, 0.068 + rng.uniform(-0.004, 0.004), 0.074, 0.088], sides=6, res=2, cap0="none", cap1="none")
        f += g
        f += ball(bm, E + V((0, 0.0, 0.085)), 0.1, BONE, seg=6, rings=4, scale=(1.1, 0.82, 0.8))  # condyles
        f += ball(bm, lerp(S, E, 0.3) + X(0.065, 0.02, 0), 0.04 + rng.uniform(0, 0.012), BONE, seg=6, rings=4, scale=(0.8, 1, 1.9))
        return f

    def fore(bm):
        f = ball(bm, E, 0.095, DARK, seg=8, rings=4)
        bow = rng.uniform(0.0, 0.025)
        g, _ = sweep(bm, [E + V((0, 0.12, 0.11)), E + V((0, 0.06, -0.08)), lerp(E, W, 0.4) + X(0.02, 0.06 + bow, 0),
                          lerp(E, W, 0.75) + X(0, 0.045, 0), W + X(-0.02, 0.05, 0.06)],
                     [0.05, 0.072, 0.054, 0.044, 0.048], sides=6, res=2, cap0="round", cap1="round")
        f += g  # ulna, olecranon behind the elbow
        g, _ = sweep(bm, [E + X(0.04, -0.06, -0.06), lerp(E, W, 0.3) + X(0.05, -0.05, 0), lerp(E, W, 0.7) + X(0.04, -0.06, 0),
                          W + X(0.02, -0.06, 0.07)], [0.044, 0.038, 0.048, 0.062], sides=6, res=2, cap0="flat", cap1="round")
        f += g  # radius
        if s > 0:  # left: mineral bridge fusing the two bones mid-shaft
            f += ball(bm, lerp(E, W, 0.56) + X(0.025, 0.0, 0), 0.05, DARK, seg=6, rings=4, scale=(0.8, 1.4, 1.9))
        return f

    def hand(bm):
        f = ball(bm, W, 0.07, DARK, seg=6, rings=4)
        f += ball(bm, W + V((0, 0, -0.1)), 0.1, BONE, seg=6, rings=4, scale=(0.65, 1.1, 0.85))  # carpus
        for i, (dy, L, spread) in enumerate(((-0.19, 0.98, -0.14), (-0.075, 1.10, -0.05), (0.04, 1.02, 0.04), (0.145, 0.82, 0.12))):
            base = W + V((0, dy * 0.35, -0.13))
            kn = V((W.x + 0.015 * s, W.y + dy, 2.75 + abs(dy) * 0.12))
            curl = [10 + rng.uniform(-2, 3), 24 + rng.uniform(-3, 4) + (6 if (s < 0 and i == 2) else 0), 18 + rng.uniform(-2, 3)]
            f += finger(bm, base, kn, L, V((0, spread, -1)), curl, s, [0.034, 0.048, 0.032, 0.041, 0.034, 0.022, 0.008])
        tb = W + X(-0.035, -0.13, -0.12)
        f += finger(bm, tb, tb + V((-0.03 * s, -0.05, -0.12)), 0.4, V((-0.15 * s, -0.3, -0.95)), [6, 16, 12], s,
                    [0.04, 0.046, 0.034, 0.04, 0.032, 0.021, 0.008])
        return f

    edit("Listener_UpperArm_" + sfx, lambda i: False, upper)
    edit("Listener_Forearm_" + sfx, lambda i: False, fore)
    edit("Listener_Hand_" + sfx, lambda i: False, hand)

def leg(s, seed):
    rng = random.Random(seed)
    sfx = "L" if s > 0 else "R"
    H, K, A = J["Joint_Hip_" + sfx], J["Joint_Knee_" + sfx], J["Joint_Ankle_" + sfx]
    X = lambda x, y, z: V((x * s, y, z))

    def thigh(bm):
        f = ball(bm, H, 0.12, DARK, seg=8, rings=4)
        g, _ = sweep(bm, [H + X(0.02, 0, -0.05), lerp(H, K, 0.15) + X(0.04, 0.01, 0), lerp(H, K, 0.5) + X(0.03, 0.035, 0),
                          lerp(H, K, 0.85) + X(0, 0.02, 0), K + V((0, 0.03, 0.08))],
                     [0.1, 0.085, 0.07 + rng.uniform(-0.004, 0.004), 0.078, 0.09], sides=6, res=2, cap0="none", cap1="none")
        f += g
        f += ball(bm, K + V((0, 0.03, 0.09)), 0.1, BONE, seg=6, rings=4, scale=(1.0, 0.9, 0.78))  # condyles
        f += ball(bm, H + X(0.11, 0.03, -0.1), 0.055, BONE, seg=6, rings=5, scale=(0.9, 1.0, 1.4))  # trochanter
        return f

    def shin(bm):
        f = ball(bm, K, 0.1, DARK, seg=8, rings=4)
        g, _ = sweep(bm, [K + V((0, -0.03, -0.02)), lerp(K, A, 0.12) + V((0, -0.055, 0)), lerp(K, A, 0.5) + X(-0.01, -0.03, 0),
                          lerp(K, A, 0.85), A + V((0, -0.02, 0.07))], [0.08, 0.08, 0.06, 0.058, 0.074], sides=6, res=2,
                     cap0="round", cap1="none")
        f += g  # tibia with a tuberosity under the knee
        g, _ = sweep(bm, [K + X(0.08, 0.04, -0.06), lerp(K, A, 0.5) + X(0.085 + rng.uniform(0, 0.015), 0.02, 0),
                          A + X(0.07, -0.02, 0.09)], [0.042, 0.03, 0.04], sides=5, res=2, cap0="round", cap1="round")
        f += g  # fibula
        return f

    def foot(bm):
        f = ball(bm, A, 0.085, DARK, seg=8, rings=4)
        M = V((A.x, -0.10, 0.17))
        g, _ = sweep(bm, [A + V((0, 0.02, 0)), A + V((0, 0.16, 0.08)), A + X(0.01, 0.25, 0.17)], [0.07, 0.05, 0.022], sides=5,
                     res=2, cap0="none", cap1="point", matfn=ends_dark(0, 1))
        f += g  # hock spur
        g, _ = sweep(bm, [A + V((0, -0.02, -0.03)), lerp(A, M, 0.3) + V((0, 0.03, 0)), lerp(A, M, 0.7), M + V((0, 0.03, 0.03))],
                     [0.08, 0.06, 0.056, 0.07], sides=6, res=2, cap0="none", cap1="round")
        f += g  # cannon
        f += ball(bm, V((M.x, M.y - 0.02, 0.036)), 0.06, DARK, seg=6, rings=4, scale=(1.6, 2.0, 0.6))  # ground pad
        for ang, L in ((-22 + rng.uniform(-4, 4), 0.55), (rng.uniform(-3, 3), 0.68), (21 + rng.uniform(-4, 4), 0.52)):
            dv = V((math.sin(math.radians(ang)) * s, -math.cos(math.radians(ang)), 0))
            st = M + dv * 0.05 + V((0, 0, 0.0))
            pts = [st, st + dv * 0.12 * L + V((0, 0, -0.03)), st + dv * 0.42 * L + V((0, 0, -0.1)),
                   st + dv * 0.6 * L + V((0, 0, -0.105)), st + dv * 0.78 * L + V((0, 0, -0.11)),
                   st + dv * 0.91 * L + V((0, 0, -0.135)), st + dv * L + V((0, 0, -0.158))]
            g, _ = sweep(bm, pts, [0.06, 0.046, 0.052, 0.04, 0.043, 0.028, 0.01], sides=5, res=1, cap0="flat", cap1="point",
                         matfn=lambda i, N: DARK if i >= N - 1 else BONE)
            f += g
        g, _ = sweep(bm, [M + X(-0.05, 0.06, 0.02), M + X(-0.07, 0.17, -0.05), M + X(-0.09, 0.27, -0.09)],
                     [0.045, 0.034, 0.012], sides=5, res=1, cap0="flat", cap1="point", matfn=ends_dark(0, 1))
        f += g  # rear toe
        for v in bm.verts:  # floor contact convention: nothing below z = 0
            if v.co.z < 0:
                v.co.z = 0.0
        return f

    edit("Listener_Thigh_" + sfx, lambda i: False, thigh)
    edit("Listener_Shin_" + sfx, lambda i: False, shin)
    edit("Listener_Foot_" + sfx, lambda i: False, foot)

arm(1, 21); arm(-1, 22); leg(1, 31); leg(-1, 32)

# ---------------------------------------------------------------- preview materials (flat: what Roblox Material + Color can show)
def srgb(c):
    c = c / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

MATS = [("Listener_Limestone_BoneGrey", "Listener_Limestone_BoneGrey", (102, 99, 92), 0.9),
        ("Listener_Slate_DarkTissue", "Listener_Slate_MineralDark", (40, 39, 38), 0.65),
        ("Listener_SmoothPlastic_Tendon", "Listener_Leather_Tendon", (88, 77, 73), 0.6)]
for old, new, rgb, rough in MATS:
    m = bpy.data.materials[old]
    m.name = new
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bs = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bs.inputs["Base Color"].default_value = (*[srgb(c) for c in rgb], 1)
    bs.inputs["Roughness"].default_value = rough
    nt.links.new(bs.outputs[0], out.inputs[0])
    m.diffuse_color = (*[srgb(c) for c in rgb], 1)
    m["roblox_material"] = new.split("_")[1]
    m["roblox_color_rgb"] = list(rgb)

# ---------------------------------------------------------------- collections, default scene, joint metadata
bpy.data.collections["Listener_Joints_NotExported"].name = "Articulation_Reference_NotExported"
pres = bpy.data.collections.new("Presentation_NotExported")
sc.collection.children.link(pres)
for cname in ("Preview_NotExported", "Scale_Reference_NotExported"):
    c = bpy.data.collections[cname]
    sc.collection.children.unlink(c)
    pres.children.link(c)
pres.hide_render = False

JOINTS = {  # empty: (Motor6D name, Part0, Part1)
    "Joint_Waist": ("Waist", "Pelvis", "Chest"), "Joint_Neck": ("Neck", "Chest", "Stump")}
for sfx, side in (("L", "Left"), ("R", "Right")):
    JOINTS.update({f"Joint_Shoulder_{sfx}": (f"{side}Shoulder", "Chest", f"UpperArm_{sfx}"),
                   f"Joint_Elbow_{sfx}": (f"{side}Elbow", f"UpperArm_{sfx}", f"Forearm_{sfx}"),
                   f"Joint_Wrist_{sfx}": (f"{side}Wrist", f"Forearm_{sfx}", f"Hand_{sfx}"),
                   f"Joint_Hip_{sfx}": (f"{side}Hip", "Pelvis", f"Thigh_{sfx}"),
                   f"Joint_Knee_{sfx}": (f"{side}Knee", f"Thigh_{sfx}", f"Shin_{sfx}"),
                   f"Joint_Ankle_{sfx}": (f"{side}Ankle", f"Shin_{sfx}", f"Foot_{sfx}")})
for name, (motor, p0, p1) in JOINTS.items():
    e = bpy.data.objects[name]
    e["motor6d"], e["part0"], e["part1"] = motor, "Listener_" + p0, "Listener_" + p1

if "Scene" in bpy.data.scenes:  # the unrelated default scene saved with the blockout session copy
    junk = [o for o in bpy.data.scenes["Scene"].objects]
    bpy.data.scenes.remove(bpy.data.scenes["Scene"])
    for o in junk:
        if not o.users_scene:
            bpy.data.objects.remove(o)
for w in bpy.context.window_manager.windows:
    w.scene = sc

# ---------------------------------------------------------------- shared UV atlas (export prep for a baked ColorMap)
creature = [o for o in bpy.data.collections["Listener_Creature"].objects]
uv_status = "skipped"
try:
    vl = sc.view_layers[0]
    for o in sc.objects:
        o.select_set(False, view_layer=vl)
    for o in creature:
        o.select_set(True, view_layer=vl)
        if not o.data.uv_layers:
            o.data.uv_layers.new(name="UVMap")
    vl.objects.active = creature[0]
    with bpy.context.temp_override(scene=sc, view_layer=vl, active_object=creature[0], object=creature[0],
                                   selected_objects=creature, selected_editable_objects=creature):
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.004, scale_to_bounds=False)
        bpy.ops.uv.pack_islands(margin=0.004, rotate=True)
        bpy.ops.object.mode_set(mode="OBJECT")
    uv_status = "packed"
except Exception as ex:  # noqa
    uv_status = "failed: %s" % ex
    try:
        bpy.ops.object.mode_set(mode="OBJECT")
    except Exception:
        pass

# ---------------------------------------------------------------- report + save
rep = {"uv": uv_status, "objects": {}}
tot = 0
for o in creature:
    me = o.data
    t = sum(len(p.vertices) - 2 for p in me.polygons)
    tot += t
    me.calc_loop_triangles()
    degen = sum(1 for lt in me.loop_triangles if lt.area < 1e-7)
    used = sorted({p.material_index for p in me.polygons})
    rep["objects"][o.name] = dict(tris=t, degenerate=degen, mats=[o.material_slots[i].material.name for i in used],
                                  identity=o.matrix_world == Matrix.Identity(4))
rep["total_tris"] = tot
print("REFINE_REPORT " + json.dumps(rep))
bpy.data.orphans_purge(do_recursive=True)
bpy.ops.wm.save_as_mainfile(filepath=OUT, compress=True)
