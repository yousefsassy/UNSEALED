"""UNSEALED material library validation (#072): self-tests, every map of every set, atlas layout, memory, reproducibility,
plus the v072 hero FBX checks: transformer fin stacks (the one whitelisted UV overlap) and label UVs inside L8 regions.

Run (repo root):
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup \
      --python assets/blender/scripts/mat_validate.py [-- --repro]
--repro rebuilds the tiling sets and the markings atlas and requires byte-identical files; --repro-bakes also reruns
mat_bake.py for every hero asset and requires byte-identical maps and identical FBX content (about 8 minutes).
Writes assets/textures/library/validation_v072.json (v071: assets/blender/archive/mat_v071/).
"""

import glob
import hashlib
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mat_lib as M  # noqa: E402

BAKES = os.path.join(M.ROOT, "assets", "textures", "bakes")
POWERROOM = ["L1_FormworkConcrete", "L2_PaintedBand", "L3_WornFloor", "L4_CeilingConcrete", "L6_DarkRust", "L7_GalvanisedSteel",
             "L7_BareSteel", "L8_Markings", "JunctionBox_v072", "Transformer_v072", "Switchgear_v072"]
ATLASES = ("L8_Markings", "L10_FieldAtlas")  # not tiling
VER = "v072"
EXPORT = os.path.join(M.ROOT, "assets", "export", f"kit_{VER}")
BUDGET_MB = {"powerroom": 25, "facility": 60}  # study §9, approved provisionally (Q4)


def selftest():
    tmp = os.path.join(M.ROOT, "assets", "textures", "library", "_selftest.png")
    a = np.random.default_rng(1).integers(0, 256, (64, 64, 4)).astype(np.uint8)
    a[..., 3][:32] = 0
    M.write_png(tmp, a)
    b = M.read_png(tmp)
    assert (a == b).all(), "PNG round trip (RGB under alpha 0 must survive)"
    os.remove(tmp)
    h = M.blur(np.random.default_rng(2).standard_normal((128, 128)).astype(np.float32), 4)
    n = M.n_from_height(h, 20.0)
    assert M.opengl_check(n, h)["opengl"], "OpenGL normal must pass"
    assert not M.opengl_check(n * np.array([1, -1, 1], np.float32), h)["opengl"], "DirectX (flipped Y) must fail"
    assert abs(M.seam_ratio(M.pnoise(128, 6, 3)) - 1) < 0.5, "periodic noise must tile"
    tint, F, al = M.hex_lin("#989488"), np.array([0.05, 0.06, 0.07], np.float32), 0.6
    rgb = F / (1 + (tint - 1) * al)
    assert np.allclose(rgb * (1 + (tint - 1) * al), F), "TintMask encoding round trip"
    return "passed"


def sets():
    out = {}
    for d in sorted(glob.glob(os.path.join(M.LIB, "L*"))) + sorted(glob.glob(os.path.join(BAKES, f"*_{VER}"))):
        out[os.path.basename(d)] = d
    return out


def check_set(name, d):
    tiling = name.startswith("L") and name not in ATLASES
    files = sorted(glob.glob(os.path.join(d, "*.png")))
    rep = os.path.join(d, "report.json")
    reused = set(json.load(open(rep)).get("reuses", {})) if os.path.exists(rep) else set()  # #075B: maps taken from another set
    groups = {}
    for p in files:
        stem, role = os.path.basename(p)[:-4].rsplit("_", 1)
        groups.setdefault(stem, {})[role] = p
    res = {"maps": [], "fails": []}
    for stem, maps in groups.items():
        sizes = set()
        for role, p in maps.items():
            r = M.check_map(p, role, tiling=tiling)
            sizes.add(tuple(r["size"]))
            res["maps"].append({k: r[k] for k in ("file", "size", "channels", "bytes", "sha256", "gpu_bytes_est", "fails")})
            res["fails"] += [f"{os.path.basename(p)}: {f}" for f in r["fails"]]
        if len(sizes) != 1:
            res["fails"].append(f"{stem}: map sizes differ {sorted(sizes)}")
        missing = {"Color", "Normal", "Roughness"} - set(maps) - reused
        if missing:
            res["fails"].append(f"{stem}: missing {sorted(missing)}")
    if os.path.exists(rep):
        res["fails"] += [f"report: {f}" for f in json.load(open(rep)).get("fails", [])]
    res["gpu_bytes_est"] = {k: sum(m["gpu_bytes_est"][k] for m in res["maps"]) for k in ("compressed", "uncompressed_rgba8")}
    return res


def atlas_check():
    lay = json.load(open(os.path.join(M.LIB, "L8_Markings", "atlas_layout.json")))["regions"]
    ov = [(a, b) for a in lay for b in lay if a < b and not (
        lay[a][2] <= lay[b][0] or lay[b][2] <= lay[a][0] or lay[a][3] <= lay[b][1] or lay[b][3] <= lay[a][1])]
    oob = [k for k, r in lay.items() if min(r) < 0 or max(r) > 1]
    return {"regions": len(lay), "overlaps": ov, "out_of_bounds": oob, "fails": (["region overlap"] if ov else []) + (
        ["region outside 0..1"] if oob else [])}


def repro():
    import mat_marks
    import mat_tile
    before = {p: M.sha256(p) for p in glob.glob(os.path.join(M.LIB, "L*", "*.png"))}
    for name in mat_tile.SETS:
        mat_tile.build(name)
    mat_marks.main()
    after = {p: M.sha256(p) for p in before}
    diff = [os.path.relpath(p, M.ROOT) for p in before if before[p] != after[p]]
    return {"files": len(before), "changed": diff, "fails": ["not reproducible"] if diff else []}


def fbx_meshes(path):
    """Re-import an FBX; return {mesh name: [(face loops [(world position, uv)], ...)]}, then remove the objects."""
    import bpy
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=path, axis_forward="Z", axis_up="Y")
    out = {}
    for o in [o for o in bpy.data.objects if o not in before]:
        if o.type == "MESH":
            me, mw = o.data, o.matrix_world
            uv = me.uv_layers.active.data
            out[o.name.split(".")[0]] = [[(tuple(mw @ me.vertices[me.loops[li].vertex_index].co), tuple(uv[li].uv))
                                          for li in p.loop_indices] for p in me.polygons]
        bpy.data.objects.remove(o, do_unlink=True)
    return out


def content_hash(faces):
    h = hashlib.sha256()
    for f in faces:
        for p, uv in f:
            h.update(("%.5f %.5f %.5f %.6f %.6f;" % (*p, *uv)).encode())
        h.update(b"|")
    return h.hexdigest()


def components(faces):
    """Faces grouped into connected parts by shared (rounded) positions."""
    key = lambda p: tuple(round(c, 4) for c in p)  # noqa: E731
    parent = list(range(len(faces)))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    owner = {}
    for i, f in enumerate(faces):
        for p, _ in f:
            j = owner.setdefault(key(p), i)
            parent[find(i)] = find(j)
    groups = {}
    for i in range(len(faces)):
        groups.setdefault(find(i), []).append(faces[i])
    return list(groups.values())


def uv_tris(faces):
    return [(f[0][1], f[k][1], f[k + 1][1]) for f in faces for k in range(1, len(f) - 1)]


def overlap_texels(tris, px=1024):
    import mat_bake
    return int((mat_bake.raster(tris, px)[0] > 1).sum())


def stack_check(faces):
    """Transformer body: every UV overlap must come from a declared fin stack (interior fins, translation-congruent,
    identical UVs); everything else stays unique."""
    import mat_bake
    groups = {}
    for comp in components(faces):
        ps = [p for f in comp for p, _ in f]
        c = [sum(p[i] for p in ps) / len(ps) for i in range(3)]
        sig = tuple(sorted((tuple(round(p[i] - c[i], 4) for i in range(3)), tuple(round(u, 5) for u in uv)) for f in comp
                           for p, uv in f))
        groups.setdefault(sig, []).append((c, comp))
    stacks = [g for g in groups.values() if len(g) > 1]
    interior = mat_bake.FINS["count"] - 2
    shape_ok = all(len(g) == interior and len({round(c[1], 3) for c, _ in g}) == 1 for g in stacks)
    unique = [comp for g in groups.values() for _, comp in g[:1]]  # one member per stack group, all other parts
    ov = overlap_texels(uv_tris([f for comp in unique for f in comp]))
    res = {"stack_groups": len(stacks), "members": [len(g) for g in stacks], "overlap_outside_stacks": ov}
    res["fails"] = (["stack groups"] if len(stacks) != 2 or not shape_ok else []) + (["overlap outside stacks"] if ov else [])
    return res


def label_check(name, faces, regions):
    """Every non-degenerate UV triangle of a label mesh lies inside one L8 region; no overlap."""
    tris = [t for t in uv_tris(faces) if abs((t[1][0] - t[0][0]) * (t[2][1] - t[0][1])
                                            - (t[2][0] - t[0][0]) * (t[1][1] - t[0][1])) > 1e-10]
    eps = 1e-5
    used, outside = set(), 0
    for t in tris:
        hit = [k for k, r in regions.items() if all(r[0] - eps <= u <= r[2] + eps and r[1] - eps <= v <= r[3] + eps
                                                    for u, v in t)]
        outside += not hit
        used.update(hit)
    ov = overlap_texels(tris)
    return {"tris": len(tris), "regions": sorted(used), "outside": outside, "overlap": ov,
            "fails": [f"{name}: {f}" for f, bad in (("uv outside regions", outside), ("uv overlap", ov)) if bad]}


def fbx_checks():
    regions = json.load(open(os.path.join(M.LIB, "L8_Markings", "atlas_layout.json")))["regions"]
    res = {"files": {}, "fails": []}
    for path in sorted(glob.glob(os.path.join(EXPORT, "*.fbx"))):
        meshes = fbx_meshes(path)
        r = {"content_sha256": {n: content_hash(f) for n, f in sorted(meshes.items())}}
        if "Kit_Transformer_Body" in meshes:
            r["stacks"] = stack_check(meshes["Kit_Transformer_Body"])
            res["fails"] += r["stacks"]["fails"]
        r["labels"] = {n: label_check(n, f, regions) for n, f in meshes.items()
                       if any(k in n for k in ("Labels", "Warning", "Face", "Label"))}
        res["fails"] += [x for v in r["labels"].values() for x in v["fails"]]
        res["files"][os.path.basename(path)] = r
    return res


def repro_bakes(before):
    """Rerun every hero bake; maps must be byte-identical and FBX content (positions, UVs, topology) identical."""
    import mat_bake
    maps = {p: M.sha256(p) for p in glob.glob(os.path.join(BAKES, f"*_{VER}", "*.png"))}
    for a in mat_bake.RECIPES:
        mat_bake.run(a)
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True)
    diff = [os.path.relpath(p, M.ROOT) for p in maps if maps[p] != M.sha256(p)]
    after = fbx_checks()
    fbx = [f for f in before["files"] if before["files"][f]["content_sha256"] != after["files"][f]["content_sha256"]]
    return {"maps": len(maps), "changed_maps": diff, "changed_fbx": fbx,
            "fails": ["bakes not reproducible"] if diff or fbx else []}


def main():
    out = {"selftest": selftest(), "sets": {}, "fails": []}
    for name, d in sets().items():
        out["sets"][name] = check_set(name, d)
        out["fails"] += [f"{name}: {f}" for f in out["sets"][name]["fails"]]
    out["atlas"] = atlas_check()
    out["fails"] += out["atlas"]["fails"]
    out["fbx"] = fbx_checks()
    out["fails"] += out["fbx"]["fails"]
    mb = lambda names, k: round(sum(out["sets"][n]["gpu_bytes_est"][k] for n in names if n in out["sets"]) / 2 ** 20, 1)  # noqa: E731
    out["memory_MB_est"] = {
        "powerroom_compressed": mb(POWERROOM, "compressed"), "powerroom_uncompressed_upper": mb(POWERROOM, "uncompressed_rgba8"),
        "budget_powerroom": BUDGET_MB["powerroom"], "budget_facility": BUDGET_MB["facility"],
        "note": "provisional: block compression assumed, Roblox formats undocumented; measure with Stats in #072"}
    # Budget is provisional (Q4), so an overrun is an owner decision, reported loudly rather than failed.
    over = out["memory_MB_est"]["powerroom_compressed"] - BUDGET_MB["powerroom"]
    out["warnings"] = [f"PowerRoom texture estimate over provisional budget by {over:.1f} MB"] if over > 0 else []
    if "--repro" in sys.argv:
        out["reproducibility"] = repro()
        out["fails"] += out["reproducibility"]["fails"]
    if "--repro-bakes" in sys.argv:
        out["bake_reproducibility"] = repro_bakes(out["fbx"])
        out["fails"] += out["bake_reproducibility"]["fails"]
    M.write_json(os.path.join(M.LIB, f"validation_{VER}.json"), out)
    print("VALIDATE selftest", out["selftest"], "sets", len(out["sets"]), "atlas", out["atlas"]["regions"], "memory",
          out["memory_MB_est"], "repro", out.get("reproducibility", {}).get("changed"), "warnings", out["warnings"], "fails", out["fails"])


if __name__ == "__main__":
    main()
