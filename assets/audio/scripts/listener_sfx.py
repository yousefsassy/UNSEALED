"""The Listener: original procedural sound library (M5, prompt #035).

Everything is synthesised here from sine partials, filtered noise and resonators: no samples, no downloads.
Deterministic: every sound has its own fixed seed, so a re-run writes identical files.

Anatomy behind the palette: a resonating ribcage (inharmonic resonator bank), tensioned organic tendons
(stiff-string partials with pitch glides: tension and release), hollow bones (free-bar modes plus a tube
resonance), restrained industrial grit (band-limited noise, sparse metallic ticks).

Usage (repo root):  python assets/audio/scripts/listener_sfx.py
Writes assets/audio/listener/*.wav (48 kHz mono 16-bit), assets/audio/review/ (demo, spectrogram sheet)
and assets/audio/listener/report.json (measurements). Needs numpy, scipy, matplotlib.
"""

import json
import os
import sys

import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 48000
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "listener")
REVIEW = os.path.join(ROOT, "review")
TARGET_LUFS_M = -18.0  # momentary max for every file; the mix comes from Sound.Volume (see PLAYBACK)
CEILING_DBTP = -1.0
HIGHPASS_HZ = 35.0  # no sub-bass rumble: the brief rules out heavy bass drones


# ---------------------------------------------------------------- primitives
def t_axis(dur):
    return np.arange(int(round(dur * SR))) / SR


def env_points(dur, points):
    """Piecewise-linear envelope from (time, value) pairs."""
    t = t_axis(dur)
    ts, vs = zip(*points)
    return np.interp(t, ts, vs)


def place(buf, clip, at):
    i = int(round(at * SR))
    n = min(len(clip), len(buf) - i)
    if n > 0:
        buf[i : i + n] += clip[:n]
    return buf


def bandpass(x, lo, hi, order=2):
    sos = signal.butter(order, [lo, hi], btype="bandpass", fs=SR, output="sos")
    return signal.sosfilt(sos, x)


def highpass(x, f, order=4):
    return signal.sosfilt(signal.butter(order, f, btype="highpass", fs=SR, output="sos"), x)


def lowpass(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, btype="lowpass", fs=SR, output="sos"), x)


def smooth_noise(rng, dur, rate, lo=0.0, hi=1.0):
    """Slow random control curve (cubic-ish interpolation of random points at `rate` Hz)."""
    n = max(4, int(dur * rate) + 4)
    pts = rng.uniform(lo, hi, n)
    t = t_axis(dur)
    x = np.linspace(0, dur, n)
    return np.interp(t, x, signal.savgol_filter(pts, 3 if n < 7 else 5, 2))


def phase_of(freq):
    """Phase for a time-varying frequency curve (array) or a constant."""
    return 2 * np.pi * np.cumsum(freq) / SR


def tendon(dur, f0, rng, decay=1.2, inharm=0.0025, partials=10, glide=None, bright=1.0, detune_cents=7.0):
    """Tensioned organic string: stiff-string partials f_n = n*f0*sqrt(1+B n^2), higher partials decay faster.
    `glide` is an envelope multiplying f0 over time (tension rising or releasing). A detuned twin beats."""
    t = t_axis(dur)
    curve = f0 * (glide if glide is not None else np.ones_like(t))
    out = np.zeros_like(t)
    for twin, cents in ((1.0, 0.0), (0.55, detune_cents)):
        base = curve * 2 ** (cents / 1200)
        for n in range(1, partials + 1):
            ratio = n * np.sqrt(1 + inharm * n * n)
            f = base * ratio
            if f.max() > SR * 0.45:
                break
            amp = twin * (bright ** (n - 1)) / n**0.85
            k = (1.0 + 0.55 * (n - 1)) / decay
            out += amp * np.exp(-k * t) * np.sin(phase_of(f) + rng.uniform(0, 2 * np.pi))
    # pluck: a few ms of bright noise at the start (the tendon being caught)
    pick = rng.standard_normal(int(0.004 * SR)) * np.linspace(1, 0, int(0.004 * SR))
    out[: len(pick)] += 0.6 * highpass(pick, 1500)
    return out


BAR_MODES = [1.0, 2.756, 5.404, 8.933, 13.34]  # free-free bar: hollow, inharmonic bone ring


def bone_hit(dur, f0, rng, decay=0.09, tube=520.0, click=1.0):
    t = t_axis(dur)
    out = np.zeros_like(t)
    for i, r in enumerate(BAR_MODES):
        f = f0 * r * (1 + rng.uniform(-0.01, 0.01))
        if f > SR * 0.45:
            break
        out += (0.8**i) * np.exp(-t / (decay / (1 + 0.6 * i))) * np.sin(2 * np.pi * f * t)
    # hollow tube body: a short noise burst through a resonant peak
    burst = rng.standard_normal(len(t)) * np.exp(-t / 0.012)
    b, a = signal.iirpeak(tube, 6.0, fs=SR)
    out += 1.6 * signal.lfilter(b, a, burst)
    # contact click
    n = int(0.003 * SR)
    out[:n] += click * highpass(rng.standard_normal(n), 2500) * np.linspace(1, 0, n)
    return out


RIB_PARTIALS = [1.0, 1.47, 2.09, 2.56, 3.31, 4.18, 5.07]  # ribcage: inharmonic, metallic-organic


def ribcage(dur, base, rng, q=40.0, drive=None, shimmer=0.0):
    """Noise-excited resonator bank tuned to the ribcage partials. `drive` shapes the excitation."""
    t = t_axis(dur)
    exc = rng.standard_normal(len(t)) * (drive if drive is not None else 1.0)
    out = np.zeros_like(t)
    for i, r in enumerate(RIB_PARTIALS):
        f = base * r
        if f > SR * 0.45:
            break
        b, a = signal.iirpeak(f, q, fs=SR)
        lane = signal.lfilter(b, a, exc)
        if shimmer:
            lane *= 1 + shimmer * np.sin(2 * np.pi * (0.13 + 0.07 * i) * t + i)
        out += lane / (1 + 0.35 * i)
    return out


def low_vibration(dur, rng, freqs=(62.0, 71.5, 88.0), rate=1.7):
    """Low, irregular vibration (not a drone): beating low-mid partials under a jittery random gate."""
    t = t_axis(dur)
    gate = smooth_noise(rng, dur, rate, 0.0, 1.0) ** 2
    out = sum(np.sin(2 * np.pi * f * t + rng.uniform(0, 6.28)) for f in freqs)
    return out * gate


def grit(dur, rng, lo=1200, hi=4200, ticks=0.0):
    """Restrained industrial texture: band noise plus sparse metallic ticks (ticks per second)."""
    t = t_axis(dur)
    out = bandpass(rng.standard_normal(len(t)), lo, hi) * 0.4
    for at in rng.uniform(0, dur, int(ticks * dur)):
        tick = bone_hit(0.05, rng.uniform(1800, 3200), rng, decay=0.008, tube=3000, click=0.4)
        place(out, 0.5 * tick, at)
    return out


def creak(dur, rng, f_from, f_to, rate=38.0):
    """Bone/tendon creak: a train of tiny clicks whose pitch glides (stick-slip friction)."""
    t = t_axis(dur)
    out = np.zeros_like(t)
    pos = 0.0
    while pos < dur:
        k = pos / dur
        f = f_from + (f_to - f_from) * k
        click = bone_hit(0.02, f, rng, decay=0.004, tube=f * 1.3, click=0.2)
        place(out, click * (0.6 + 0.4 * np.sin(np.pi * k)), pos)
        pos += 1.0 / (rate * rng.uniform(0.7, 1.3))
    return out


def loopify(x, xfade):
    """Seamless loop: the last `xfade` seconds of the render cross-fade (equal power) into the head."""
    n = int(xfade * SR)
    body = x[:-n].copy()
    w = np.linspace(0, np.pi / 2, n)
    body[:n] = x[:n] * np.sin(w) + x[-n:] * np.cos(w)
    return body


def fades(x, fin=0.001, fout=0.02):
    a, b = int(fin * SR), int(fout * SR)
    if a:
        x[:a] *= np.linspace(0, 1, a)
    if b:
        x[-b:] *= np.linspace(1, 0, b) ** 2
    return x


# ---------------------------------------------------------------- measurement (ITU-R BS.1770 K-weighting)
def k_weight(x):
    # 48 kHz coefficients from BS.1770-4 (pre-filter shelf, then RLB high-pass)
    b1, a1 = [1.53512485958697, -2.69169618940638, 1.19839281085285], [1.0, -1.69065929318241, 0.73248077421585]
    b2, a2 = [1.0, -2.0, 1.0], [1.0, -1.99004745483398, 0.99007225036621]
    return signal.lfilter(b2, a2, signal.lfilter(b1, a1, x))


def lufs_momentary_max(x):
    y = k_weight(x) ** 2
    w, hop = int(0.4 * SR), int(0.1 * SR)
    if len(y) < w:
        y = np.concatenate([y, np.zeros(w - len(y))])
    blocks = [y[i : i + w].mean() for i in range(0, len(y) - w + 1, hop)]
    return -0.691 + 10 * np.log10(max(blocks) + 1e-12)


def lufs_integrated(x):
    y = k_weight(x) ** 2
    w, hop = int(0.4 * SR), int(0.1 * SR)
    if len(y) < w:
        return None
    blocks = np.array([y[i : i + w].mean() for i in range(0, len(y) - w + 1, hop)])
    loud = -0.691 + 10 * np.log10(blocks + 1e-12)
    g = blocks[loud > -70]
    if not len(g):
        return None
    rel = -0.691 + 10 * np.log10(g.mean()) - 10
    g2 = blocks[(loud > -70) & (loud > rel)]
    return -0.691 + 10 * np.log10(g2.mean())


def true_peak_db(x):
    up = signal.resample_poly(x, 4, 1)
    return 20 * np.log10(np.abs(up).max() + 1e-12)


def band_fractions(x):
    f, p = signal.welch(x, SR, nperseg=8192)
    tot = p.sum() + 1e-20
    bands = {"<60": (0, 60), "60-250": (60, 250), "250-1k": (250, 1000), "1k-4k": (1000, 4000), ">4k": (4000, SR)}
    return {k: round(float(p[(f >= lo) & (f < hi)].sum() / tot), 3) for k, (lo, hi) in bands.items()}


def onset_ms(x):
    """First sample above -30 dB of the file peak (leading silence)."""
    th = np.abs(x).max() * 10 ** (-30 / 20)
    return round(float(np.argmax(np.abs(x) > th) / SR * 1000), 2)


def rise_ms(x):
    """Time from the onset to the first point within 6 dB of the file's peak envelope (how fast it reads)."""
    e = np.abs(signal.hilbert(x))
    e = np.convolve(e, np.ones(96) / 96, mode="same")
    on = np.argmax(e > e.max() * 10 ** (-30 / 20))
    hit = np.argmax(e > e.max() * 0.5)
    return round(float((hit - on) / SR * 1000), 1)


def seam(x):
    """Loop seam: sample jump at the wrap vs typical step, and RMS of the last vs first 50 ms (dB)."""
    steps = np.abs(np.diff(x))
    n = int(0.05 * SR)
    ratio = 20 * np.log10((np.sqrt((x[-n:] ** 2).mean()) + 1e-12) / (np.sqrt((x[:n] ** 2).mean()) + 1e-12))
    return {"wrap_step_vs_p99": round(float(abs(x[0] - x[-1]) / (np.percentile(steps, 99) + 1e-12)), 3),
            "edge_rms_db": round(float(ratio), 2)}


MEL = None


def mel_profile(x, dur=0.8):
    """Mean log-mel spectrum of the first `dur` seconds: a compact timbre fingerprint for distinctiveness."""
    global MEL
    seg = x[: int(dur * SR)]
    f, _, s = signal.stft(seg, SR, nperseg=2048, noverlap=1536)
    p = np.abs(s) ** 2
    if MEL is None:
        mel = lambda h: 2595 * np.log10(1 + h / 700)
        edges = np.linspace(mel(40), mel(16000), 42)
        hz = 700 * (10 ** (edges / 2595) - 1)
        MEL = np.array([((f >= hz[i]) & (f < hz[i + 2])).astype(float) for i in range(40)])
    m = np.log10(MEL @ p + 1e-10).mean(axis=1)
    return m - m.mean()


def env_profile(x, dur=0.8):
    """Amplitude envelope of the first `dur` seconds in 20 ms frames (rhythm fingerprint)."""
    seg = np.abs(x[: int(dur * SR)])
    seg = np.pad(seg, (0, int(dur * SR) - len(seg)))  # shorter sounds end in silence
    n = int(0.02 * SR)
    e = np.array([seg[i : i + n].mean() for i in range(0, len(seg) - n + 1, n)])
    return e / (e.max() + 1e-12)


# ---------------------------------------------------------------- the library
def s_presence(rng):  # 1. Dormant presence, loop 8.0 s
    d = 8.0 + 0.6
    breath = 0.55 + 0.45 * np.sin(2 * np.pi * t_axis(d) / 4.0 - np.pi / 2) ** 2  # 4 s cycle like DormantIdle
    x = 0.9 * ribcage(d, 118, rng, q=60, drive=breath) + 0.5 * low_vibration(d, rng, rate=0.9) * 0.08
    x += 0.08 * grit(d, rng, 900, 2600, ticks=0.3)
    for at in (2.6, 6.6):  # restrained hand twitch, as in DormantIdle
        place(x, 0.35 * creak(0.35, rng, 900, 700), at)
    return loopify(lowpass(x, 3500), 0.6)  # a bed, not a hiss: leaves the cue band clear


def s_wake(rng):  # 2. Wake, 2.5 s one-shot (matches the Wake clip beats)
    d = 2.5
    x = np.zeros(int(d * SR))
    place(x, 0.7 * bone_hit(0.25, 410, rng, decay=0.05, tube=900), 0.0)  # stump twitch
    place(x, 0.5 * creak(0.7, rng, 500, 1100), 0.45)  # hips rise
    rise = env_points(1.3, [(0, 0.85), (1.3, 1.25)])
    place(x, 0.55 * tendon(1.3, 196, rng, decay=1.6, glide=rise, bright=0.8), 0.9)  # tendons tighten
    place(x, 0.8 * bone_hit(0.3, 230, rng, decay=0.08), 1.32)  # chest overshoots
    place(x, 0.55 * bone_hit(0.3, 255, rng, decay=0.07), 1.52)
    bloom = env_points(1.1, [(0, 0), (0.25, 1), (1.1, 0)])
    place(x, 0.5 * ribcage(1.1, 150, rng, q=35, drive=bloom), 1.35)
    place(x, 0.9 * bone_hit(0.2, 620, rng, decay=0.03, tube=1500, click=1.4), 2.28)  # stump snaps last
    return fades(x, 0.0, 0.05)


def s_listen(rng):  # 3. Listening resonance, loop 6.0 s (6 Hz tremor in 1.5 s pulses, like Listen)
    d = 6.0 + 0.5
    t = t_axis(d)
    pulse = ((t % 3.0) < 1.5) * np.sin(np.pi * (t % 3.0) / 1.5) ** 2
    trem = 1 + 0.6 * pulse * np.sin(2 * np.pi * 6.0 * t)
    x = ribcage(d, 205, rng, q=90, drive=0.6 + 0.4 * pulse, shimmer=0.3) * trem
    sym = tendon(d, 311, rng, decay=40.0, partials=6, bright=0.7) * 0.05 * (0.6 + 0.4 * pulse)  # sympathetic ring
    x = x + sym
    return loopify(lowpass(x, 5000), 0.5)


def warning_voice(rng, plucks, sustain_at, sustain_len, root):
    """Shared voice for the two critical cues: dissonant tendon plucks (a minor second) and a tremolo swell."""
    total = sustain_at + sustain_len
    x = np.zeros(int(total * SR))
    for at, mult, gain in plucks:
        for f, g in ((root * mult, 1.0), (root * mult * 2 ** (1 / 12), 0.8), (root * mult * 2 ** (6 / 12), 0.45)):
            place(x, gain * g * tendon(0.6, f, rng, decay=0.35, inharm=0.004, bright=0.9), at)
        place(x, 0.4 * gain * bone_hit(0.1, 900 * mult, rng, decay=0.02, tube=2200, click=1.2), at)
    d = sustain_len
    t = t_axis(d)
    swell = env_points(d, [(0, 0.0), (0.06, 0.7), (d * 0.55, 1.0), (d, 0.0)])
    trem = 0.55 + 0.45 * np.sign(np.sin(2 * np.pi * 13.0 * t)) * 0.8  # hard tremolo: a buzzing, taut string
    trem = lowpass(trem, 120)
    sus = tendon(d, root * 2 ** (1 / 12), rng, decay=6.0, inharm=0.004, bright=0.85) * trem * swell
    sus += 0.6 * tendon(d, root, rng, decay=6.0, inharm=0.004, bright=0.85) * trem * swell
    sus += 0.35 * ribcage(d, root / 2, rng, q=30, drive=swell)
    place(x, 0.9 * sus, sustain_at)
    return x


def s_warning(rng):  # 4. Detection warning, 1.8 s: "da-da-DAAA" (two plucks, then a taut tremolo swell)
    x = warning_voice(rng, [(0.0, 1.0, 1.0), (0.11, 1.0, 0.9)], 0.24, 1.56, 660.0)
    return fades(x, 0.0, 0.06)


def s_retarget(rng):  # 4b. Retarget warning (critical, same family): three falling plucks, shorter swell
    x = warning_voice(rng, [(0.0, 1.335, 1.0), (0.09, 1.19, 0.95), (0.18, 1.0, 0.9)], 0.3, 1.1, 660.0)
    return fades(x, 0.0, 0.06)


def s_hunt(rng):  # 5. Hunting, loop 3.2 s: 3+3+2 pulse on a 0.2 s grid (HuntRun steps every 0.2 s)
    d = 3.2 + 0.4
    x = np.zeros(int(d * SR))
    pattern = [0, 3, 6]  # 3+3+2 over 8 steps (1.6 s), twice
    for rep in range(3):
        for i, s in enumerate(pattern):
            at = rep * 1.6 + s * 0.2
            accent = 1.0 if i == 0 else 0.7
            place(x, 0.9 * accent * ribcage(0.35, 96, rng, q=25, drive=np.exp(-t_axis(0.35) / 0.06)), at)
            place(x, 0.7 * accent * tendon(0.3, 165 if i else 147, rng, decay=0.15, inharm=0.006, bright=0.7), at)
            place(x, 0.5 * accent * bone_hit(0.12, 330, rng, decay=0.03, tube=800), at)
    t = t_axis(d)
    agit = tendon(d, 330, rng, decay=40.0, partials=5, bright=0.75) * (0.6 + 0.4 * np.sin(2 * np.pi * 9.0 * t))
    x += 0.08 * agit + 0.08 * grit(d, rng, 1500, 4500, ticks=1.5) + 0.12 * low_vibration(d, rng, rate=5.0)
    return np.roll(loopify(x, 0.4), int(0.15 * SR))  # rotation keeps it seamless; the wrap falls in a decay


def s_footstep(rng, k):  # 6. Footsteps: hock spur, cannon and toes on concrete (6 takes)
    d = 0.32
    x = np.zeros(int(d * SR))
    heel = rng.uniform(0.9, 1.15)
    place(x, 0.9 * bone_hit(0.25, 170 * heel, rng, decay=0.035, tube=420 * heel, click=0.7), 0.0)
    gap = rng.uniform(0.012, 0.024)
    for i in range(3):  # three knuckled toes, then the rear toe
        place(x, 0.45 * bone_hit(0.06, rng.uniform(1900, 2700), rng, decay=0.006, tube=3200, click=0.8), 0.01 + gap * i)
    place(x, 0.3 * bone_hit(0.06, rng.uniform(1300, 1700), rng, decay=0.008, tube=2400, click=0.6), 0.075 + gap)
    place(x, 0.15 * grit(0.12, rng, 2000, 6000) * np.exp(-t_axis(0.12) / 0.03), 0.005)  # grit scuff
    return fades(x, 0.0, 0.04)


def s_windup(rng):  # 7. Attack windup, exactly 0.8 s = AttackWindup: tension rising to the release
    d = 0.8
    t = t_axis(d)
    glide = np.exp(np.log(2.0) * (t / d) ** 1.6)  # tendon pulled up an octave, accelerating
    rate = 8 + 22 * (t / d) ** 1.5  # tremolo speeds up 8 -> 30 Hz
    trem = 0.55 + 0.45 * np.sin(2 * np.pi * np.cumsum(rate) / SR)
    cres = env_points(d, [(0, 0.45), (0.5, 0.75), (0.79, 1.0), (0.8, 0.0)])
    x = 0.6 * tendon(d, 370, rng, decay=8.0, inharm=0.005, glide=glide, bright=0.9) * trem * cres
    x += 0.3 * tendon(d, 370 * 2 ** (1 / 12), rng, decay=8.0, inharm=0.005, glide=glide, bright=0.9) * trem * cres
    inhale = env_points(d, [(0, 0), (0.75, 1), (0.8, 0)])
    x += 0.25 * bandpass(rng.standard_normal(len(t)), 2200, 5500) * inhale  # air drawn through the ribs
    pos = 0.0
    while pos < d - 0.02:  # ratchet: 14 -> 45 clicks per second, each a little higher, louder near the release
        k = pos / d
        place(x, (0.5 + 0.7 * k) * bone_hit(0.03, 1500 + 1600 * k, rng, decay=0.004, tube=2600 + 2000 * k), pos)
        pos += 1.0 / (14 + 31 * k**1.3)
    return fades(x, 0.0, 0.008)


def s_strike(rng, k):  # 8. Strike: the tendon snaps free (release) into a hollow bone impact (3 takes)
    d = 0.6
    x = np.zeros(int(d * SR))
    snap = np.exp(np.log(0.33) * np.minimum(t_axis(d) / 0.06, 1.0))  # pitch drops 1 : 0.33 in 60 ms
    place(x, 0.8 * tendon(d, rng.uniform(880, 960), rng, decay=0.25, inharm=0.006, glide=snap, bright=0.95), 0.0)
    place(x, 1.1 * bone_hit(0.5, rng.uniform(200, 240), rng, decay=0.12, tube=rng.uniform(480, 560), click=1.5), 0.012)
    thump = np.sin(2 * np.pi * 92 * t_axis(0.12)) * np.exp(-t_axis(0.12) / 0.03)
    place(x, 0.5 * thump, 0.012)
    place(x, 0.4 * grit(0.3, rng, 1800, 5000, ticks=12) * np.exp(-t_axis(0.3) / 0.08), 0.03)
    return fades(x, 0.0, 0.05)


def s_lost(rng):  # 9. Lost / searching, loop 6.0 s: sparse rising "questioning" plucks over a faint bed
    d = 6.0 + 0.5
    x = 0.35 * ribcage(d, 205, rng, q=80, drive=0.5)
    for at, f in ((0.4, 392), (1.9, 349), (2.35, 415), (4.1, 370), (5.3, 440)):  # irregular, never on a grid
        rise = env_points(0.9, [(0, 1.0), (0.35, 1.06), (0.9, 1.06)])
        place(x, 0.5 * tendon(0.9, f, rng, decay=0.5, inharm=0.004, glide=rise, bright=0.8), at)
    for at in (1.2, 3.3, 3.45):  # stump clicks between scans
        place(x, 0.3 * bone_hit(0.08, 700, rng, decay=0.015, tube=1600), at)
    return loopify(x, 0.5)


def s_postkill(rng):  # 10. PostKill resonance, 3.0 s: the ribcage blooms low, the tendons slacken and detune
    d = 3.0
    t = t_axis(d)
    bloom = env_points(d, [(0, 0), (0.15, 1.0), (3.0, 0.0)]) ** 1.5
    x = 0.8 * ribcage(d, 110, rng, q=70, drive=bloom, shimmer=0.4)
    slack = env_points(d, [(0, 1.0), (3.0, 0.94)])  # release: pitch sags a semitone
    x += 0.35 * tendon(d, 220, rng, decay=1.4, inharm=0.004, glide=slack, bright=0.8)
    x += 0.25 * tendon(d, 233, rng, decay=1.2, inharm=0.004, glide=slack * 0.985, bright=0.8)
    place(x, 0.4 * bone_hit(0.2, 380, rng, decay=0.04, tube=1000), 1.05)  # stump twitch, listening down
    x += 0.04 * low_vibration(d, rng, rate=2.5) * np.exp(-t / 1.2)
    return fades(x, 0.0, 0.3)


# name, builder, seed, kind, function
LIBRARY = [
    ("Listener_Presence_Loop", s_presence, 101, "loop", "1 Dormant presence"),
    ("Listener_Wake", s_wake, 202, "one-shot", "2 Wake"),
    ("Listener_Listen_Loop", s_listen, 303, "loop", "3 Listening resonance (Listening pauses, Investigating arrival)"),
    ("Listener_Warning", s_warning, 404, "one-shot", "4 Detection warning (critical)"),
    ("Listener_Retarget", s_retarget, 414, "one-shot", "4b Retarget warning (critical)"),
    ("Listener_Hunt_Loop", s_hunt, 505, "loop", "5 Hunting"),
    *[(f"Listener_Footstep_{k + 1:02d}", (lambda r, k=k: s_footstep(r, k)), 600 + k, "variation", "6 Footsteps")
      for k in range(6)],
    ("Listener_Windup", s_windup, 707, "one-shot", "7 Attack windup (critical, 0.8 s)"),
    *[(f"Listener_Strike_{k + 1:02d}", (lambda r, k=k: s_strike(r, k)), 800 + k, "variation", "8 Strike")
      for k in range(3)],
    ("Listener_Lost_Loop", s_lost, 909, "loop", "9 Lost / searching"),
    ("Listener_PostKill", s_postkill, 1010, "one-shot", "10 PostKill resonance"),
]

# Proposed Sound.Volume (the mix): files share one loudness, so these numbers are the whole hierarchy.
PLAYBACK = {
    "Listener_Presence_Loop": 0.18, "Listener_Wake": 0.55, "Listener_Listen_Loop": 0.28,
    "Listener_Warning": 0.9, "Listener_Retarget": 0.9, "Listener_Hunt_Loop": 0.4,
    "Listener_Footstep": 0.45, "Listener_Windup": 0.85, "Listener_Strike": 0.75,
    "Listener_Lost_Loop": 0.28, "Listener_PostKill": 0.45,
}


def volume_for(name):
    return PLAYBACK.get(name, PLAYBACK.get(name.rsplit("_", 1)[0]))


def finish(x, kind):
    x = x - x.mean()
    if kind == "loop":  # filter the loop as it repeats, so the filter's start-up never lands on the seam
        x = highpass(np.concatenate([x, x]), HIGHPASS_HZ)[len(x) :]
    else:
        x = fades(highpass(x, HIGHPASS_HZ), 0.0005, 0.0)
    gain = 10 ** ((TARGET_LUFS_M - lufs_momentary_max(x)) / 20)
    x = x * gain
    tp = true_peak_db(x)
    limited = tp > CEILING_DBTP
    if limited:  # never clip: lower the whole file instead (reported)
        x *= 10 ** ((CEILING_DBTP - 0.1 - tp) / 20)
    return x, limited


def write_wav(path, x):
    wavfile.write(path, SR, np.clip(np.round(x * 32767), -32768, 32767).astype(np.int16))


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(REVIEW, exist_ok=True)
    report, rendered = {}, {}
    for name, build, seed, kind, func in LIBRARY:
        x = build(np.random.default_rng(seed)).astype(np.float64)
        x, limited = finish(x, kind)
        q = np.round(x * 32767) / 32767  # measure what is written
        write_wav(os.path.join(OUT, name + ".wav"), x)
        rendered[name] = q
        r = {
            "function": func, "kind": kind, "seed": seed, "duration_s": round(len(q) / SR, 3),
            "sample_peak_dbfs": round(float(20 * np.log10(np.abs(q).max())), 2),
            "true_peak_dbtp": round(float(true_peak_db(q)), 2), "limited_to_ceiling": bool(limited),
            "lufs_momentary_max": round(float(lufs_momentary_max(q)), 2),
            "lufs_integrated": (lambda v: None if v is None else round(float(v), 2))(lufs_integrated(q)),
            "clipped_samples": int((np.abs(q) >= 0.9999).sum()), "dc_offset": float(round(q.mean(), 6)),
            "leading_silence_ms": onset_ms(q), "rise_to_half_peak_ms": rise_ms(q),
            "bands_energy": band_fractions(q), "proposed_volume": volume_for(name),
        }
        if kind == "loop":
            r["seam"] = seam(q)
        report[name] = r
        print(f"{name:26s} {r['duration_s']:5.2f}s  TP {r['true_peak_dbtp']:6.2f}  M {r['lufs_momentary_max']:6.2f}"
              f"  onset {r['leading_silence_ms']:5.1f} ms  {r['bands_energy']}")

    # Distinctiveness: timbre (mel) and rhythm (envelope) distance of the first 0.8 s between cues.
    keys = ["Listener_Warning", "Listener_Retarget", "Listener_Windup", "Listener_Presence_Loop",
            "Listener_Listen_Loop", "Listener_Hunt_Loop", "Listener_Lost_Loop", "Listener_Wake", "Listener_Strike_01"]
    mel = {k: mel_profile(rendered[k]) for k in keys}
    env = {k: env_profile(rendered[k]) for k in keys}

    def dist(a, b):
        cm = 1 - np.dot(mel[a], mel[b]) / (np.linalg.norm(mel[a]) * np.linalg.norm(mel[b]))
        ce = 1 - np.dot(env[a], env[b]) / (np.linalg.norm(env[a]) * np.linalg.norm(env[b]))
        return {"timbre": round(float(cm), 3), "rhythm": round(float(ce), 3)}

    for fam in ("Listener_Footstep", "Listener_Strike"):
        takes = [n for n in rendered if n.startswith(fam)]
        floor = min(lufs_momentary_max(rendered[n]) for n in takes)
        for n in takes:
            x = rendered[n] * 10 ** ((floor - lufs_momentary_max(rendered[n])) / 20)
            write_wav(os.path.join(OUT, n + ".wav"), x)
            rendered[n] = np.round(x * 32767) / 32767
            report[n].update(lufs_momentary_max=round(float(lufs_momentary_max(rendered[n])), 2),
                             true_peak_dbtp=round(float(true_peak_db(rendered[n])), 2),
                             sample_peak_dbfs=round(float(20 * np.log10(np.abs(rendered[n]).max())), 2),
                             lufs_integrated=round(float(lufs_integrated(rendered[n]) or -99), 2), family_matched=True)

    report["_distinctiveness_first_0.8s"] = {f"{a} vs {b}": dist(a, b) for i, a in enumerate(keys[:3]) for b in keys[i + 1 :]}

    # Review package: every sound once at its proposed volume, loops twice (to hear the seam), 0.8 s gaps.
    gap = np.zeros(int(0.8 * SR))
    parts, cues = [], []
    pos = 0.0
    for name, *_ in LIBRARY:
        x = rendered[name] * volume_for(name)
        if report[name]["kind"] == "loop":
            x = np.concatenate([x, x])
        cues.append({"at_s": round(pos, 2), "sound": name, "volume": volume_for(name)})
        parts += [x, gap]
        pos += (len(x) + len(gap)) / SR
    # In-context sequence (the order a player meets them): presence, warning, hunt with steps, windup -> strike, PostKill.
    seq = np.zeros(int(12.0 * SR))
    v = lambda n: rendered[n] * volume_for(n)
    place(seq, v("Listener_Presence_Loop")[: int(4.0 * SR)], 0.0)
    events = [("Listener_Warning", 1.0), ("Listener_Hunt_Loop", 4.2), ("Listener_Windup", 6.0), ("Listener_Strike_01", 6.8),
              ("Listener_PostKill", 7.5)]
    events += [(f"Listener_Footstep_{1 + i % 6:02d}", 4.2 + 0.2 * i) for i in range(9)]  # HuntRun: a step every 0.2 s
    for n, at in events:
        clip = v(n)[: int((6.0 - 4.2) * SR)] if n == "Listener_Hunt_Loop" else v(n)
        place(seq, clip, at)
        cues.append({"at_s": round(pos + at, 2), "sound": n, "volume": volume_for(n), "sequence": True})
    parts.append(seq)
    demo = np.concatenate(parts)
    demo *= min(1.0, 0.89 / np.abs(demo).max())  # the sum of layers must not clip either
    write_wav(os.path.join(REVIEW, "Listener_Audio_Demo.wav"), demo)
    with open(os.path.join(REVIEW, "Listener_Audio_Demo_cues.json"), "w") as fh:
        json.dump(cues, fh, indent=1)
    with open(os.path.join(OUT, "report.json"), "w") as fh:
        json.dump(report, fh, indent=1)

    if "--no-sheet" not in sys.argv:
        import matplotlib

        matplotlib.use("Agg")
        import matplotlib.pyplot as plt

        names = [n for n, *_ in LIBRARY if not n[-2:].isdigit() or n.endswith("_01")]
        fig, axes = plt.subplots(len(names), 1, figsize=(11, 1.35 * len(names)), constrained_layout=True)
        for ax, n in zip(axes, names):
            x = rendered[n][: int(4.0 * SR)]
            ax.specgram(x, NFFT=1024, Fs=SR, noverlap=768, cmap="magma", vmin=-130, vmax=-30)
            ax.set_ylim(0, 8000)
            ax.set_xlim(0, 4.0)
            ax.set_ylabel("Hz", fontsize=7)
            ax.tick_params(labelsize=7)
            ax.set_title(f"{n}  ({report[n]['duration_s']} s, {report[n]['kind']})", fontsize=8, loc="left")
        fig.savefig(os.path.join(REVIEW, "Listener_Audio_Spectrograms.png"), dpi=90)
    print("done")


if __name__ == "__main__":
    main()
