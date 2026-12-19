"""UNSEALED material library v1 (#071): tiling MaterialVariant sets from CC0 scans plus periodic masks.

Run (repo root):
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup \
      --python assets/blender/scripts/mat_tile.py -- [L1 L2 ...]   (default: all tiling sets)
Writes assets/textures/library/<Set>/<Set>_{Color,Normal,Roughness[,Metalness]}.png and <Set>/report.json.
Every set is seamless: scans are periodic and every mask is periodic FFT noise (mat_lib.pnoise).
Colour maps carry the final albedo at part Color = white (#FFFFFF); see docs/MATERIAL_STANDARD.md.
"""

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mat_lib as M  # noqa: E402

N = 2048  # work resolution (source scans); outputs are downsampled per set


def remap(x, lo, hi):
    """Percentile-normalise x (p2..p98 -> 0..1) and map to lo..hi: keeps the scan's variation, sets the range."""
    a, b = np.percentile(x, 2), np.percentile(x, 98)
    return lo + (hi - lo) * np.clip((x - a) / (b - a), 0, 1)


def albedo(scan_lin, target_hex, contrast, sat, ao=None, ao_amt=0.0):
    """Recolour a scan: keep its luminance structure (contrast exponent), move its mean to target, low saturation."""
    L = M.lum(scan_lin)
    rel = (L / np.median(L)) ** contrast
    if ao is not None:
        rel = rel * (1 - ao_amt + ao_amt * ao)  # subtle cavity AO from the scan, no directional light
    tgt = M.hex_lin(target_hex)
    chroma = scan_lin / np.maximum(L, 1e-4)[..., None]
    hue = tgt / M.lum(tgt)
    tint = hue * (1 - sat) + chroma * sat
    return (M.lum(tgt) * rel)[..., None] * tint


def formwork(seed=11, target="#40464A", streaks=True, shift=0):
    """L1 (and L4 with other arguments): formwork wall concrete from concrete_wall_008 (2.71 m: board joints, tie holes)."""
    d = np.roll(M.scan("concrete_wall_008", "diff"), shift, (0, 1))
    ao = np.roll(M.scan("concrete_wall_008", "ao"), shift, (0, 1))
    r = np.roll(M.scan("concrete_wall_008", "rough"), shift, (0, 1))
    n = np.roll(M.scan("concrete_wall_008", "nor_gl"), shift, (0, 1))
    h = np.roll(M.scan("concrete_wall_008", "disp"), shift, (0, 1))
    col = albedo(d, target, 0.85, 0.15, ao, 0.35)
    med = M.pnoise(N, 90, seed)  # medium: pour and cure variation, about 1/20 tile
    col *= (1 + 0.06 * np.clip(med, -2.5, 2.5))[..., None]
    if streaks:  # medium: vertical water staining from tie holes and the ceiling joint, sparse
        s = M.smoothstep(1.2, 2.6, M.pnoise(N, 14, seed + 1, aspect=10.0)) * M.smoothstep(0.0, 1.5, M.pnoise(N, 200, seed + 2))
        col *= (1 - 0.22 * s)[..., None]
    else:  # ceiling: broad soot blotches instead
        col *= (1 - 0.18 * M.smoothstep(0.5, 2.2, M.pnoise(N, 160, seed + 3)))[..., None]
    rough = remap(r, 0.80, 0.96)
    return {"Color": col, "Normal": n, "Roughness": rough}, h


def band(seed=21, paint_hex="#3A423D", chip_cover=0.02):  # #071 reviews: fewer, darker chips, lower chroma
    """L2: restrained worn painted band from painted_concrete (2 m). Chips keep only the scan's larger losses."""
    d = M.scan("painted_concrete", "diff")
    r = M.scan("painted_concrete", "rough")
    n = M.scan("painted_concrete", "nor_gl")
    h = M.scan("painted_concrete", "disp")
    s = M.lin_to_srgb(d)
    loss = np.clip(1 - (s[..., 1] - 0.5 * (s[..., 0] + s[..., 2])) * 8, 0, 1)  # 1 where the green paint is gone
    soft = M.blur(loss, 3.0)
    chip = M.smoothstep(np.percentile(soft, 100 * (1 - chip_cover)), np.percentile(soft, 100 * (1 - chip_cover * 0.6)), soft)
    paint = albedo(d, paint_hex, 0.22, 0.0)
    paint *= (1 + 0.05 * np.clip(M.pnoise(N, 110, seed), -2.5, 2.5))[..., None]
    scuff = M.smoothstep(1.5, 2.8, M.pnoise(N, 10, seed + 1, aspect=0.12))  # horizontal scuffs (trolleys, boots)
    paint *= (1 + 0.10 * scuff)[..., None]
    bare = albedo(d, "#4C4F51", 0.6, 0.05)
    col = paint * (1 - chip[..., None]) + bare * chip[..., None]
    rough = np.where(chip > 0.5, remap(r, 0.86, 0.95), remap(r, 0.58, 0.72)) + 0.08 * scuff
    nrm = M.n_blend(M.n_strength(n, 0.7), M.n_from_height(chip * 0.5, 6.0))
    return {"Color": col, "Normal": nrm, "Roughness": np.clip(rough, 0, 1)}, h


def floor(seed=31, target="#36393A"):
    """L3: worn floor slab from concrete_floor_worn_001 (3 m): scan scratches and chips, mottled wear."""
    d = M.scan("concrete_floor_worn_001", "diff")
    ao = M.scan("concrete_floor_worn_001", "ao")
    r = M.scan("concrete_floor_worn_001", "rough")
    n = M.scan("concrete_floor_worn_001", "nor_gl")
    n[..., 0] *= -1  # source defect (#071): this scan's red channel is inverted against its own height map (x corr -0.75)
    h = M.scan("concrete_floor_worn_001", "disp")
    col = albedo(d, target, 0.9, 0.1, ao, 0.3)
    med = M.pnoise(N, 140, seed)
    col *= (1 + 0.07 * np.clip(med, -2.5, 2.5))[..., None]
    worn = M.smoothstep(0.3, 1.8, M.pnoise(N, 220, seed + 1))  # traffic-polished patches: smoother, slightly lighter
    col *= (1 + 0.05 * worn)[..., None]
    rough = remap(r, 0.74, 0.92) - 0.08 * worn
    return {"Color": col, "Normal": n, "Roughness": rough}, h


def rust(seed=41):
    """L6: controlled dark rust from rust_coarse_01 (2.2 m): value and grain from the scan, brown-black, low chroma."""
    d = M.scan("rust_coarse_01", "diff")
    r = M.scan("rust_coarse_01", "rough")
    n = M.scan("rust_coarse_01", "nor_gl")
    h = M.scan("rust_coarse_01", "disp")
    L = M.lum(d)
    t = np.clip((L - np.percentile(L, 2)) / (np.percentile(L, 98) - np.percentile(L, 2)), 0, 1)
    dark, mid = M.hex_lin("#241D18"), M.hex_lin("#3D2E24")  # #071 review: darker, less orange (G4)
    col = dark * (1 - t[..., None]) + mid * t[..., None]
    scale = M.smoothstep(0.8, 2.2, M.pnoise(N, 60, seed))  # flaking scale: near-black oxide plates
    col *= (1 - 0.25 * scale)[..., None]
    return {"Color": col, "Normal": M.n_strength(n, 1.2), "Roughness": remap(r, 0.82, 0.97)}, h


def steel(seed=51, kind="galv"):
    """L7: galvanised (spangle mottling) or bare worn steel. Procedural albedo; micro scratches from green_metal_rust."""
    sn = M.scan("green_metal_rust", "nor_gl")
    sr = M.scan("green_metal_rust", "rough")
    h = M.scan("green_metal_rust", "disp")
    spangle = M.pnoise(N, 7, seed)
    patches = M.pnoise(N, 180, seed + 1)
    if kind == "galv":
        base, var, r0, r1 = 0.50, 0.05, 0.44, 0.60
    else:
        base, var, r0, r1 = 0.40, 0.04, 0.32, 0.52
    v = base * (1 + var * np.sign(spangle) * np.abs(spangle) ** 0.5 + 0.05 * np.clip(patches, -2.5, 2.5))
    col = np.repeat(v[..., None], 3, -1) * np.array([0.97, 0.99, 1.02], np.float32)
    rough = remap(sr, r0, r1) + 0.04 * np.tanh(spangle)
    xy = sn[..., :2] - M.blur(sn[..., :2], 24)  # micro scratches only: drop the scan's dents and fastener bumps
    detail = np.concatenate([xy, np.ones_like(xy[..., :1])], -1)
    return {"Color": col, "Normal": M.n_strength(detail, 0.5), "Roughness": np.clip(rough, 0, 1),
            "Metalness": np.ones((N, N), np.float32)}, h


# Set name -> (builder, kwargs, output px, Roblox base material, StudsPerTile, pattern, purpose)
SETS = {
    "L1_FormworkConcrete": (formwork, {}, 1024, "Concrete", 8, "Regular", "walls, pilaster shafts"),
    "L2_PaintedBand": (band, {}, 1024, "Concrete", 8, "Regular", "painted lower wall band, pilaster band lifts"),
    "L3_WornFloor": (floor, {}, 1024, "Slate", 10, "Organic", "floors (base Slate kept: footsteps and noise unchanged)"),
    "L4_CeilingConcrete": (formwork, {"seed": 13, "target": "#282C30", "streaks": False, "shift": 1024}, 1024, "Concrete", 8,
                           "Regular", "ceilings (same scan as L1, shifted half a tile, soot instead of streaks)"),
    "L6_DarkRust": (rust, {}, 512, "CorrodedMetal", 4, "Organic", "skids, hardware; also the rust layer of hero bakes"),
    "L7_GalvanisedSteel": (steel, {}, 512, "Metal", 4, "Organic", "cable trays, conduits, hangers, WallPipe"),
    "L7_BareSteel": (steel, {"seed": 53, "kind": "bare"}, 512, "Metal", 4, "Organic", "brackets, bolts, handles"),
}


def build(name):
    fn, kw, px, base, spt, pattern, purpose = SETS[name]
    maps, height = fn(**kw)
    out = os.path.join(M.LIB, name)
    files = {}
    for role, a in maps.items():
        if role == "Normal":
            a = M.resize(a, px)
            a = M.n_encode(a / np.linalg.norm(a, axis=-1, keepdims=True))
        elif role == "Color":
            a = M.lin_to_srgb(M.resize(a, px))  # average in linear light, then encode
        else:
            a = M.resize(a, px)
        p = os.path.join(out, f"{name}_{role}.png")
        M.write_png(p, a)
        files[role] = p
    h = M.resize(height, px)
    checks = [M.check_map(p, role, tiling=True, height=h if role == "Normal" else None) for role, p in files.items()]
    rep = {"set": name, "delivery": "MaterialVariant", "base_material": base, "studs_per_tile": spt, "pattern": pattern,
           "px_per_stud": round(px / spt, 1), "part_color": "#FFFFFF (provisional: verify Color x ColorMap in #072)",
           "purpose": purpose, "params": {k: v for k, v in kw.items()}, "maps": checks,
           "gpu_bytes_est": {k: sum(c["gpu_bytes_est"][k] for c in checks) for k in ("compressed", "uncompressed_rgba8")},
           "fails": [f"{c['role']}: {f}" for c in checks for f in c["fails"]]}
    M.write_json(os.path.join(out, "report.json"), rep)
    print(f"SET {name} px={px} fails={rep['fails']} albedo={checks[0].get('albedo_lin_p5_p50_p95')} "
          f"seams={[c['seam_ratio'] for c in checks]} gpu~{rep['gpu_bytes_est']['compressed'] // 1024} KiB")
    return rep


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for name in [s for s in SETS if not args or any(s.startswith(a) for a in args)]:
        build(name)
