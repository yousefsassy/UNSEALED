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


def drain(src, length_px):
    """Water from src runs down (-V) and dries out over length_px (per column); two passes make it periodic."""
    k = np.exp(-1 / length_px)
    w = src.copy()
    for i in range(2 * N - 1, -1, -1):
        y, up = i % N, w[(i + 1) % N]
        if i % 6 == 0:  # slow sideways creep
            up = 0.5 * up + 0.25 * (np.roll(up, 1) + np.roll(up, -1))
        w[y] = np.maximum(src[y], up * k)
    return w


def damp(seed=71):
    """L1D (#075B): L1 with localised moisture. Same scan, same dry base and same tile as L1, so the uploaded L1 normal is
    reused and dry and damp parts meet without a break. Water enters at board joints and tie holes, runs down, dries."""
    maps, h = formwork()
    col, rough = maps["Color"], maps["Roughness"]
    low = -M.highpass(h, 40)
    rows = M.blur(low, 1.5).mean(1)
    joint = M.smoothstep(np.percentile(rows, 99.3), np.percentile(rows, 99.85), rows)[:, None]  # horizontal board joints
    holes = M.smoothstep(np.percentile(low, 99.0), np.percentile(low, 99.9), low) * M.smoothstep(1.2, 2.2, M.pnoise(N, 150, seed + 5))
    leak = M.smoothstep(-0.1, 2.2, M.pnoise(N, 150, seed) + 0.35 * M.pnoise(N, 26, seed + 6)) * (0.35 + 0.65 * M.smoothstep(-0.8, 1.6, M.pnoise(N, 7, seed + 8)))
    run = drain(np.maximum(joint * leak, 0.7 * holes), 230 + 330 * M.smoothstep(-1, 1.5, M.pnoise(N, 34, seed + 1)[0]))
    core = M.smoothstep(0.12, 0.75, M.blur(run, 2.5))
    halo = M.blur(run, 22)
    halo = np.clip(halo / np.percentile(halo, 98.5), 0, 1) * (1 + 0.15 * np.clip(M.pnoise(N, 12, seed + 2), -2, 2))
    seep = M.blur(run, 110)  # wide, faint dampness around the leaks
    wet = np.clip(0.62 * M.smoothstep(0.08, 0.95, halo) + 0.40 * core + 0.22 * seep / seep.max(), 0, 1)
    col = col * (1 - 0.46 * wet)[..., None]
    iron = core * M.smoothstep(0.2, 1.6, M.pnoise(N, 60, seed + 3))
    col = col * (1 - 0.30 * iron[..., None]) + M.hex_lin("#38281E") * 0.30 * iron[..., None]
    salt = M.smoothstep(0.05, 0.16, halo) * (1 - M.smoothstep(0.16, 0.34, halo)) * M.smoothstep(0.4, 2.0, M.pnoise(N, 22, seed + 4) + 0.5 * M.pnoise(N, 3, seed + 7))
    col = col * (1 - 0.16 * salt[..., None]) + M.hex_lin("#6B6A64") * 0.16 * salt[..., None]
    rough = np.clip(rough - 0.13 * wet - 0.19 * core * wet, 0.50, 1)
    return {"Color": col, "Roughness": rough}, h


def steam(seed=61, oxide_cover=0.17):
    """L9 (#075B): dark heat-dulled mill scale with restrained brown oxide. Dielectric on purpose (oxide and scale): a metal
    pipe reflects the skybox at Level 8 (standard 3), and the tinted galvanised pipe read as orange there."""
    d, n, r = M.scan("rust_coarse_01", "diff"), M.scan("rust_coarse_01", "nor_gl"), M.scan("rust_coarse_01", "rough")
    h = M.scan("rust_coarse_01", "disp")
    L = M.lum(d)
    t = np.clip((L - np.percentile(L, 2)) / (np.percentile(L, 98) - np.percentile(L, 2)), 0, 1)
    f = 0.62 * M.pnoise(N, 110, seed) + 0.30 * M.pnoise(N, 22, seed + 1) + 0.16 * M.pnoise(N, 6, seed + 4) + 1.5 * (t - 0.5)
    ox = M.smoothstep(np.percentile(f, 100 * (1 - 2.3 * oxide_cover)), np.percentile(f, 100 * (1 - 0.25 * oxide_cover)), f)
    v = 1 + 0.10 * np.clip(M.pnoise(N, 70, seed + 2), -2.2, 2.2) + 0.30 * (t - 0.5)
    col = M.hex_lin("#262828") * v[..., None]
    col = col * (1 - ox[..., None]) + M.hex_lin("#312822") * (0.65 + 0.7 * t)[..., None] * ox[..., None]
    ash = M.smoothstep(0.9, 2.6, M.pnoise(N, 45, seed + 3) + 0.4 * M.pnoise(N, 4, seed + 5)) * (1 - ox)  # lime and ash bloom
    col = col * (1 - 0.16 * ash[..., None]) + M.hex_lin("#4A4945") * 0.16 * ash[..., None]
    rough = remap(r, 0.60, 0.74) * (1 - ox) + remap(r, 0.84, 0.96) * ox + 0.06 * ash
    s = (0.30 + 0.75 * ox)[..., None]
    nrm = np.concatenate([n[..., :2] * s, n[..., 2:3]], -1)
    return {"Color": col, "Normal": nrm / np.linalg.norm(nrm, axis=-1, keepdims=True), "Roughness": np.clip(rough, 0, 1)}, h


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
    "L1D_DampConcrete": (damp, {}, 1024, "Concrete", 8, "Regular", "damp tunnel walls and ribs (#075B); later lift shaft, vault"),
    "L9_AgedSteamPipe": (steam, {}, 512, "CorrodedMetal", 4, "Organic", "steam main, elbows, flanges (#075B)"),
}
REUSES = {"L1D_DampConcrete": {"Normal": "L1_FormworkConcrete"}}  # role -> set whose uploaded map is used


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
           "purpose": purpose, **({"reuses": REUSES[name]} if name in REUSES else {}), "params": {k: v for k, v in kw.items()}, "maps": checks,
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
