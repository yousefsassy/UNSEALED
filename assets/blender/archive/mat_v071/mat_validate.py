"""UNSEALED material library validation (#071): self-tests, every map of every set, atlas layout, memory, reproducibility.

Run (repo root):
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup \
      --python assets/blender/scripts/mat_validate.py [-- --repro]
--repro rebuilds the tiling sets and the markings atlas and requires byte-identical files (hero bakes: rerun mat_bake.py
and compare report hashes; it takes about 5 minutes per asset).
Writes assets/textures/library/validation_v071.json.
"""

import glob
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mat_lib as M  # noqa: E402

BAKES = os.path.join(M.ROOT, "assets", "textures", "bakes")
POWERROOM = ["L1_FormworkConcrete", "L2_PaintedBand", "L3_WornFloor", "L4_CeilingConcrete", "L6_DarkRust", "L7_GalvanisedSteel",
             "L7_BareSteel", "L8_Markings", "JunctionBox_v071", "Transformer_v071", "Switchgear_v071"]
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
    for d in sorted(glob.glob(os.path.join(M.LIB, "L*"))) + sorted(glob.glob(os.path.join(BAKES, "*_v071"))):
        out[os.path.basename(d)] = d
    return out


def check_set(name, d):
    tiling = name.startswith("L") and name != "L8_Markings"
    files = sorted(glob.glob(os.path.join(d, "*.png")))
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
        missing = {"Color", "Normal", "Roughness"} - set(maps)
        if missing:
            res["fails"].append(f"{stem}: missing {sorted(missing)}")
    rep = os.path.join(d, "report.json")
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


def main():
    out = {"selftest": selftest(), "sets": {}, "fails": []}
    for name, d in sets().items():
        out["sets"][name] = check_set(name, d)
        out["fails"] += [f"{name}: {f}" for f in out["sets"][name]["fails"]]
    out["atlas"] = atlas_check()
    out["fails"] += out["atlas"]["fails"]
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
    M.write_json(os.path.join(M.LIB, "validation_v071.json"), out)
    print("VALIDATE selftest", out["selftest"], "sets", len(out["sets"]), "atlas", out["atlas"]["regions"], "memory",
          out["memory_MB_est"], "repro", out.get("reproducibility", {}).get("changed"), "warnings", out["warnings"], "fails", out["fails"])


if __name__ == "__main__":
    main()
