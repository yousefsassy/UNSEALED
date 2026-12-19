"""UNSEALED material pipeline helpers (M7-P3 #071). Runs inside Blender's Python (numpy + bpy).

Array convention: float32 (h, w, c) in 0..1, row 0 = bottom = UV v 0 (Blender's pixel order). Colour maps are
processed in linear light and stored sRGB; normal, roughness and metalness maps are raw data (Non-Color).
Normals are OpenGL tangent space (+Y = +V). Standard: docs/MATERIAL_STANDARD.md.
"""

import hashlib
import json
import math
import os
import struct
import zlib

import bpy
import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
SRC = os.path.join(ROOT, "assets", "textures", "source", "polyhaven")
LIB = os.path.join(ROOT, "assets", "textures", "library")
STUD_M = 0.28  # metres per stud: rule of thumb (fwjelaa "MaterialService and Custom Materials" 3.2); facility walls 16 studs


# ---------------------------------------------------------------- image IO


def load(path):
    """Decode any image Blender reads into raw 0..1 values (no colour conversion)."""
    img = bpy.data.images.load(path, check_existing=False)
    img.colorspace_settings.name = "Non-Color"
    w, h = img.size
    px = np.empty(w * h * img.channels, np.float32)
    img.pixels.foreach_get(px)
    c = img.channels
    bpy.data.images.remove(img)
    return px.reshape(h, w, c)


def scan(asset, kind):
    """A Poly Haven 2k map: kind in diff (returned linear RGB), nor_gl (unit vectors), rough, ao, disp (0..1)."""
    a = load(os.path.join(SRC, asset, f"{asset}_{kind}_2k.jpg"))
    if kind == "diff":
        return srgb_to_lin(a[..., :3])
    if kind == "nor_gl":
        return n_decode(a[..., :3])
    return a[..., 0]


def write_png(path, arr):
    """8-bit PNG (gray, RGB or RGBA), straight alpha: RGB under alpha 0 is kept (TintMask needs it). 'Up' filter."""
    a = arr if arr.dtype == np.uint8 else np.clip(np.round(np.asarray(arr) * 255), 0, 255).astype(np.uint8)
    if a.ndim == 2:
        a = a[..., None]
    h, w, c = a.shape
    rows = a[::-1].reshape(h, w * c)  # PNG row 0 = top
    up = np.diff(rows.astype(np.int16), axis=0, prepend=0).astype(np.uint8)  # (row - previous row) mod 256
    raw = np.concatenate([np.full((h, 1), 2, np.uint8), up], axis=1).tobytes()

    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)

    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, {1: 0, 3: 2, 4: 6}[c], 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def read_png(path):
    """Strict reader for write_png output: checks signature and every CRC; returns uint8 (h, w, c), row 0 = bottom."""
    b = open(path, "rb").read()
    assert b[:8] == b"\x89PNG\r\n\x1a\n", "signature"
    i, idat, hdr = 8, b"", None
    while i < len(b):
        n = struct.unpack(">I", b[i:i + 4])[0]
        t, d = b[i + 4:i + 8], b[i + 8:i + 8 + n]
        assert struct.unpack(">I", b[i + 8 + n:i + 12 + n])[0] == zlib.crc32(t + d) & 0xFFFFFFFF, f"crc {t}"
        hdr = struct.unpack(">IIBBBBB", d) if t == b"IHDR" else hdr
        idat += d if t == b"IDAT" else b""
        i += 12 + n
    w, h, depth, ctype = hdr[:4]
    c = {0: 1, 2: 3, 6: 4}[ctype]
    assert depth == 8
    raw = np.frombuffer(zlib.decompress(idat), np.uint8).reshape(h, w * c + 1)
    assert (raw[:, 0] == 2).all(), "only the Up filter is written"
    rows = (np.cumsum(raw[:, 1:].astype(np.int64), axis=0) % 256).astype(np.uint8)
    return rows.reshape(h, w, c)[::-1]


def sha256(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def write_json(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        json.dump(data, f, indent=1)


# ---------------------------------------------------------------- colour and resampling


def srgb_to_lin(x):
    return np.where(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055) ** 2.4).astype(np.float32)


def lin_to_srgb(x):
    x = np.clip(x, 0, 1)
    return np.where(x <= 0.0031308, x * 12.92, 1.055 * x ** (1 / 2.4) - 0.055).astype(np.float32)


def lum(rgb):
    return rgb[..., 0] * 0.2126 + rgb[..., 1] * 0.7152 + rgb[..., 2] * 0.0722


def hex_lin(h):
    return srgb_to_lin(np.array([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)], np.float32))


def half(a):
    """2x box downsample (wraps nothing; callers keep data in the right space: linear colour, unit normals)."""
    h, w = a.shape[:2]
    return a.reshape(h // 2, 2, w // 2, 2, *a.shape[2:]).mean((1, 3))


def resize(a, n):
    while a.shape[0] > n:
        a = half(a)
    return a


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


def highpass(x, feature_px):
    """Remove variation larger than feature_px (periodic): keeps scan micro detail, drops its stains and tiling cues."""
    return x - blur(x, feature_px)


def blur(x, sigma_px):
    n0, n1 = x.shape[:2]
    g = np.exp(-2 * (math.pi * sigma_px) ** 2 * (np.fft.fftfreq(n0)[:, None] ** 2 + np.fft.fftfreq(n1)[None, :] ** 2))
    return np.real(np.fft.ifft2(np.fft.fft2(x, axes=(0, 1)) * (g[..., None] if x.ndim == 3 else g), axes=(0, 1))).astype(np.float32)


def pnoise(n, feature_px, seed, aspect=1.0):
    """Periodic (tileable) gaussian noise, z-scored. aspect > 1 stretches features along V (streaks)."""
    rng = np.random.default_rng(seed)
    fy, fx = np.fft.fftfreq(n)[:, None], np.fft.fftfreq(n)[None, :]
    g = np.exp(-2 * (math.pi * feature_px) ** 2 * (fx ** 2 + (fy * aspect) ** 2))
    x = np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal((n, n))) * g))
    return ((x - x.mean()) / x.std()).astype(np.float32)


# ---------------------------------------------------------------- normals (OpenGL tangent space)


def n_decode(rgb):
    n = rgb * 2 - 1
    return (n / np.linalg.norm(n, axis=-1, keepdims=True)).astype(np.float32)


def n_encode(n):
    return (n / np.linalg.norm(n, axis=-1, keepdims=True)) * 0.5 + 0.5


def n_strength(n, s):
    out = np.concatenate([n[..., :2] * s, n[..., 2:3]], axis=-1)
    return out / np.linalg.norm(out, axis=-1, keepdims=True)


def n_blend(a, b):
    """Whiteout blend of two tangent normals (detail b over base a)."""
    out = np.concatenate([a[..., :2] + b[..., :2], a[..., 2:3] * b[..., 2:3]], axis=-1)
    return out / np.linalg.norm(out, axis=-1, keepdims=True)


def n_from_height(h, px_per_unit_height):
    """Height (0..1, periodic) -> OpenGL normal; n = (-dh/du, -dh/dv, 1). Rows grow with V."""
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5 * px_per_unit_height
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5 * px_per_unit_height
    n = np.stack([-gx, -gy, np.ones_like(h)], -1)
    return n / np.linalg.norm(n, axis=-1, keepdims=True)


def n_mean_xy(n):
    return n[..., :2].mean((0, 1))


# ---------------------------------------------------------------- validation


def opengl_check(normal, height):
    """Correlate a normal map with a height field: OpenGL gives positive x and y correlations, DirectX flips y."""
    gx = (np.roll(height, -1, 1) - np.roll(height, 1, 1))
    gy = (np.roll(height, -1, 0) - np.roll(height, 1, 0))
    cx = float(np.corrcoef(normal[..., 0].ravel(), -gx.ravel())[0, 1])
    cy = float(np.corrcoef(normal[..., 1].ravel(), -gy.ravel())[0, 1])
    return {"corr_x": round(cx, 3), "corr_y": round(cy, 3), "opengl": cx > 0.05 and cy > 0.05}


def seam_ratio(a):
    """Tiling seam metric: wrap-edge step / median interior step (both axes). About 1 means seamless."""
    a = a.astype(np.float32).reshape(a.shape[0], a.shape[1], -1)
    dx = np.abs(np.diff(a, axis=1)).mean((0, 2))
    dy = np.abs(np.diff(a, axis=0)).mean((1, 2))
    wx = np.abs(a[:, 0] - a[:, -1]).mean()
    wy = np.abs(a[0] - a[-1]).mean()
    if wx + wy == 0:
        return 1.0  # constant map: no seam possible
    return round(float(max(wx / max(np.median(dx), 1e-6), wy / max(np.median(dy), 1e-6))), 3)


def mem_estimate(w, h, kind):
    """GPU bytes with mips (x4/3): provisional, Roblox formats are undocumented. BC1/BC4 0.5 B/px, BC3/BC5 1 B/px; raw RGBA8 4 B/px."""
    bpp = {"rgb": 0.5, "rgba": 1.0, "normal": 1.0, "gray": 0.5}[kind]
    return {"compressed": int(w * h * bpp * 4 / 3), "uncompressed_rgba8": int(w * h * 4 * 4 / 3)}


def check_map(path, role, tiling, height=None):
    """Validate one exported map: integrity, size, channels, value sanity, colour/normal conventions, tiling seams."""
    a = read_png(path)
    h, w, c = a.shape
    f = a.astype(np.float32) / 255
    blender = load(path)  # independent decoder (Blender) must agree on dimensions
    r = {"file": os.path.relpath(path, ROOT).replace("\\", "/"), "role": role, "size": [w, h], "channels": c,
         "bytes": os.path.getsize(path), "sha256": sha256(path), "fails": []}
    if blender.shape[:2] != (h, w):
        r["fails"].append("blender decode size differs")
    if w != h or w & (w - 1) or w > 1024:
        r["fails"].append("size must be square power of two <= 1024")
    want = {"Color": (3, 4), "Normal": (3,), "Roughness": (1,), "Metalness": (1,)}[role]
    if c not in want:
        r["fails"].append(f"channels {c} not in {want}")
    if role == "Color":
        lin = srgb_to_lin(f[..., :3])
        L = lum(lin)
        r["albedo_lin_p5_p50_p95"] = [round(float(np.percentile(L, q)), 4) for q in (5, 50, 95)]
        if np.percentile(L, 1) < 0.008:
            r["fails"].append("albedo below 0.008 linear (too black for PBR)")
        if c == 4:
            al = f[..., 3]
            r["tint_alpha_mean"] = round(float(al.mean()), 3)
            r["rgb_kept_under_alpha0"] = bool((al < 0.01).sum() == 0 or f[..., :3][al < 0.01].max() > 0.02)
            if not r["rgb_kept_under_alpha0"]:
                r["fails"].append("RGB cleared under alpha 0")
    elif role == "Normal":
        n = f * 2 - 1
        ln = np.linalg.norm(n, axis=-1)
        r["len_mean_abs_err"] = round(float(np.abs(ln - 1).mean()), 4)
        r["z_positive_frac"] = round(float((n[..., 2] > 0).mean()), 4)
        r["mean_xy"] = [round(float(v), 4) for v in n[..., :2].mean((0, 1))]
        if r["len_mean_abs_err"] > 0.03 or r["z_positive_frac"] < 0.995:
            r["fails"].append("not a unit tangent normal map")
        if height is not None:
            r["orientation"] = opengl_check(n, height)
            if not r["orientation"]["opengl"]:
                r["fails"].append("orientation is not OpenGL")
    else:
        v = f[..., 0]
        r["p5_p50_p95"] = [round(float(np.percentile(v, q)), 3) for q in (5, 50, 95)]
        if role == "Metalness":
            r["binary_frac"] = round(float(((v < 0.1) | (v > 0.9)).mean()), 3)
    if tiling:
        r["seam_ratio"] = seam_ratio(f)
        if r["seam_ratio"] > 1.5:
            r["fails"].append("visible tiling seam")
    kind = {"Color": "rgba" if c == 4 else "rgb", "Normal": "normal"}.get(role, "gray")
    r["gpu_bytes_est"] = mem_estimate(w, h, kind)
    return r
