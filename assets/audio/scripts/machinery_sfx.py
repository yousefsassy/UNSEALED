"""Original procedural machinery sounds (M5 Phase 5B, revision 2): breaker activation and vault opening.
Revision 1 (a thin 1.6 s clack + hum and a 3.2 s bolt/scrape/boom) was REJECTED by the owner after listening (quality).
This revision models heavy Cold War underground plant: steel plate-mode impacts, a contactor with contact bounce, a
magnetostrictive 60 Hz transformer hum with inrush, motors and fans spooling up, hydraulic hiss, stick-slip friction,
and a concrete-hall reverb. No samples, downloads or external generators: the owner holds all rights.
Prepared locally only. NOT uploaded and NOT wired until the owner approves them by ear.
Reuses the primitives of listener_sfx.py. Run from the repo root:
    python assets/audio/scripts/machinery_sfx.py     (deterministic; writes assets/audio/machinery/*.wav, sha256, report)

Vault_Open is laid out on the VAULT OPENING TIMELINE (src/shared/Config/Vault.luau), so it can start on the
Opening state with no offset and stay aligned with the mechanism:
    0.0        authorization relay, hydraulic pump starts
    0.8-2.6    handwheel half turn: pawl ratchet and gear grind follow the wheel's angular velocity
    2.55       the lock releases (the deep unlock thunk)
    2.6-4.4    four pistons retract, 0.2 s apart (sliding in the sleeves, hydraulic hiss, a stop clunk at the end of each)
    4.4-6.0    the door unseats: seal air release, groan, settles onto its rail at 6.0
    6.0-11.0   the door rolls east: rumble, scrape and rail-joint clacks follow its speed (quad ease)
    11.0       Open: the final stop boom, then the hall's reverb tail
"""
import hashlib
import json
import os

import numpy as np
from scipy import signal

import listener_sfx as L

SR = L.SR
OUT = os.path.join(L.ROOT, "machinery")
TWO_PI = 2 * np.pi


def T(dur):
    return L.t_axis(dur)


def ph(rng):
    return rng.uniform(0, TWO_PI)


# ---------------------------------------------------------------- building blocks
def impact(dur, f_body, rng, size=1.0, ring=None, ring_decay=0.3, click=1.0, thump=1.0):
    """Heavy steel strike: a pitch-dropping body thump, a dull damped metal body, a slap and a contact click."""
    t = T(dur)
    out = np.zeros_like(t)
    body = L.phase_of(f_body * (1 + 0.5 * np.exp(-t / 0.02)))
    # the 2nd harmonic lets the weight read on small speakers as well as full-range ones
    out += thump * np.exp(-t / (0.10 * size)) * (np.sin(body) + 0.5 * np.sin(2 * body + 0.6))
    # Metal body: broad, short, noise-driven resonances (low Q). Never sine partials at plate-mode ratios: those ring
    # like a bell, which is wrong for heavy plant.
    fm = ring or f_body * 6
    burst = rng.standard_normal(len(t)) * np.exp(-t / 0.004)
    for i, r in enumerate([1.0, 1.9, 3.1, 4.7]):
        f = fm * r * (1 + rng.uniform(-0.05, 0.05))
        if f > 7000:
            break
        bq, aq = signal.iirpeak(f, 5.0, fs=SR)
        out += (0.7**i) * 1.5 * np.exp(-t / (ring_decay * 0.35 * np.sqrt(size) / (1 + 0.5 * i))) * signal.lfilter(bq, aq, burst)
    for i, r in enumerate([1.0, 1.43, 2.17]):  # a short clank: three damped modes (about 60 ms), never a sustained ring
        f = fm * r * (1 + rng.uniform(-0.06, 0.06))
        out += (0.6**i) * 0.6 * np.exp(-t / (0.06 * np.sqrt(size) / (1 + 0.5 * i))) * np.sin(TWO_PI * f * t + ph(rng))
    out += 0.45 * L.bandpass(rng.standard_normal(len(t)), 250, 2500) * np.exp(-t / 0.012)
    n = int(0.002 * SR)
    out[:n] += 0.4 * click * L.bandpass(rng.standard_normal(n), 1500, 4500) * np.linspace(1, 0, n)
    return out


def relay_bank(x, rng, start, count, span, gain):
    """An old electromechanical relay rack: many small steel clacks in a loose cascade (telephone-exchange character)."""
    for at in np.sort(rng.uniform(start, start + span, count)):
        f = rng.uniform(700.0, 1400.0)
        d = L.lowpass(impact(0.18, f, rng, 0.2, ring=f * 2.4, ring_decay=0.05, thump=0.0, click=0.6), 3800)
        add(x, d, at, gain * rng.uniform(0.5, 1.0))


def ease_quad(alpha):
    a = np.clip(alpha, 0, 1)
    return np.where(a < 0.5, 2 * a * a, 1 - 2 * (1 - a) ** 2)


def ease_sine(alpha):
    return 0.5 - 0.5 * np.cos(np.pi * np.clip(alpha, 0, 1))


def speed_curve(dur, start, length, ease):
    """Normalised speed (0..1 peak) of a motion that runs from `start` for `length` seconds with the given easing."""
    t = T(dur)
    pos = ease((t - start) / length)
    v = np.gradient(pos) * SR * length
    return v / max(v.max(), 1e-9)


def scrape(vel, rng, lo, hi, grain=35.0):
    """Stick-slip friction: band noise whose level follows `vel`, broken into random grains."""
    noise = L.bandpass(rng.standard_normal(len(vel)), lo, hi)
    g = L.lowpass(np.abs(rng.standard_normal(len(vel))), grain, 1)
    g = np.clip(0.6 + 0.4 * (g - g.mean()) / g.std(), 0, None)
    return noise * g * vel


def hum(dur, env, rng, base=60.0, drive=2.0):
    """Magnetostrictive transformer: mostly 2x, 4x mains, driven a little so it buzzes."""
    t = T(dur)
    ph0 = TWO_PI * base * np.cumsum(1 + 0.0015 * np.sin(TWO_PI * 0.37 * t)) / SR
    h = sum(a * np.sin(k * ph0 + ph(rng)) for k, a in ((1, 0.35), (2, 1.0), (3, 0.35), (4, 0.55), (5, 0.22), (6, 0.28), (8, 0.12), (10, 0.07)))
    h = np.tanh(drive * h / np.abs(h).max())
    return h * env * (1 + 0.04 * np.sin(TWO_PI * 0.9 * t))


def motor(dur, t0, f_end, tau, rng, level):
    """A motor or fan spooling up: a harmonic stack on a rising rotation frequency plus air and winding noise."""
    t = T(dur)
    u = np.clip(t - t0, 0, None)
    f = f_end * (1 - np.exp(-u / tau))
    p = L.phase_of(f)
    x = sum((0.6**k) * np.sin((k + 1) * p + ph(rng)) for k in range(6))
    sp = f / f_end
    x = x + 0.5 * sp * L.bandpass(rng.standard_normal(len(t)), 120, 900)
    return level * x * np.minimum(1, u / 0.15) * np.sqrt(sp)


def room_ir(rng, rt60, pre=0.015):
    """Concrete hall: band-wise exponential decays (low end lingers, highs die first), unit energy."""
    n = int(rt60 * 1.1 * SR)
    t = np.arange(n) / SR
    noise = rng.standard_normal(n)
    ir = np.zeros(n)
    for lo, hi, k, g in ((30, 150, 1.15, 1.0), (150, 600, 1.0, 1.0), (600, 2500, 0.7, 0.8), (2500, 8000, 0.4, 0.5)):
        ir += g * L.bandpass(noise, lo, hi) * 10 ** (-3 * t / (rt60 * k))
    p = int(pre * SR)
    ir[:p] = 0
    ir[p : p + int(0.005 * SR)] *= np.linspace(0, 1, int(0.005 * SR))
    return ir / np.sqrt((ir**2).sum())


def reverb(x, ir, wet, tail):
    xp = np.concatenate([x, np.zeros(int(tail * SR))])
    w = signal.fftconvolve(xp, ir)[: len(xp)]
    return xp + w * wet * np.sqrt((xp**2).mean() / (w**2).mean())


def add(buf, clip, at, gain=1.0):
    L.place(buf, gain * clip, at)


# ---------------------------------------------------------------- breaker (6 s)
def s_breaker(rng):
    dur = 3.4
    t = T(dur)
    x = np.zeros_like(t)
    # The lever detent, then the contactor slamming shut with contact bounce.
    add(x, impact(0.7, 85.0, rng, 1.2, ring=380, ring_decay=0.25), 0.0, 0.9)
    add(x, impact(0.9, 62.0, rng, 1.5, ring=620, ring_decay=0.35, thump=1.5), 0.11, 1.3)
    for at, g in ((0.116, 0.35), (0.123, 0.2), (0.128, 0.1)):
        add(x, impact(0.05, 900.0, rng, 0.1, ring=2400, ring_decay=0.01, thump=0.0, click=1.2), at, g)
    # The surge: a buzzing 120 Hz harmonic stack and sparse arc crackle, over in under a second.
    surge = sum((1.0 / k) * np.sin(TWO_PI * 120.0 * k * t + ph(rng)) for k in range(1, 22))
    x += 0.35 * np.tanh(1.2 * surge) * L.env_points(dur, [(0.11, 0), (0.15, 1), (0.4, 0.55), (0.7, 0), (3.4, 0)])
    arc = np.zeros_like(t)
    for at in np.sort(rng.uniform(0.11, 0.9, 70) ** 1.0):
        n = int(rng.uniform(0.001, 0.004) * SR)
        i = int(at * SR)
        arc[i : i + n] += (1 - (at - 0.11) / 0.8) * rng.uniform(0.3, 1.0) * L.bandpass(rng.standard_normal(n), 1800, 4500)[:n]
    x += 0.3 * arc
    relay_bank(x, rng, 0.3, 7, 1.0, 0.22)
    # Transformers energise: inrush overshoot, then a long hum that fades with the file.
    x += 0.34 * hum(dur, L.env_points(dur, [(0.1, 0), (0.2, 1.3), (0.8, 0.8), (2.2, 0.4), (3.2, 0)]), rng)
    bed = L.env_points(dur, [(0, 1), (1.8, 1), (3.1, 0), (3.4, 0)])  # motors and ducts wind down with the hum
    # The plant comes to life: motors and a fan spool up in turn, with air through the ducts.
    x += bed * motor(dur, 0.45, 29.0, 0.9, rng, 0.22)
    x += bed * motor(dur, 0.80, 24.0, 1.0, rng, 0.16)
    # Distant relays and contactors thunk in turn across the facility (darker, quieter).
    for at, f in ((0.70, 120.0), (1.25, 95.0), (1.9, 110.0)):
        d = impact(0.6, f, rng, 0.9, ring=f * 5.5, ring_decay=0.2)
        add(x, L.lowpass(d, 2200), at, 0.28)
    y = reverb(x, room_ir(np.random.default_rng(77), 1.5), 0.28, 0.8)
    return y


# ---------------------------------------------------------------- vault (14 s, on the opening timeline)
def s_vault(rng):
    dur = 12.6
    t = T(dur)
    x = np.zeros_like(t)

    # 0.0: the authorization relay, and the hydraulic pump starting.
    add(x, impact(0.6, 110.0, rng, 1.0, ring=420, ring_decay=0.25), 0.0, 0.8)
    x += motor(dur, 0.2, 26.0, 1.1, rng, 0.14) * L.env_points(dur, [(0, 1), (3.5, 1), (5.5, 0.0), (12.6, 0)])

    # 0.8-2.6: the handwheel. Pawl clicks and gear grind follow its angular velocity.
    wheel_v = speed_curve(dur, 0.8, 1.8, ease_quad)
    x += 0.25 * scrape(wheel_v, rng, 80, 420, 28.0)
    wheel_angle = ease_quad((t - 0.8) / 1.8)
    for k in range(1, 19):  # a pawl click per 1/19 of the half turn: dense at peak speed
        i = int(np.searchsorted(wheel_angle, k / 19.0))
        add(x, impact(0.08, 600.0, rng, 0.15, ring=1800 + 300 * rng.uniform(-1, 1), ring_decay=0.02, thump=0.2), i / SR, 0.35)
    add(x, impact(0.9, 70.0, rng, 1.4, ring=300, ring_decay=0.35, thump=1.2), 0.8, 0.9)  # the wheel disengages

    x += 0.2 * scrape(speed_curve(dur, 0.8, 1.8, ease_quad), rng, 90, 700, 14.0)  # worn gear teeth
    relay_bank(x, rng, 0.05, 6, 0.5, 0.25)

    # 2.55: the lock releases.
    add(x, impact(1.8, 46.0, rng, 2.4, ring=250, ring_decay=0.5, thump=1.8), 2.55, 1.6)

    # 2.6-4.4: four pistons retract 0.2 s apart: sliding in the sleeves, hydraulic hiss, a stop clunk at each end.
    for k in range(4):
        s = 2.6 + 0.2 * k
        v = speed_curve(dur, s, 1.0, ease_quad)
        x += 0.35 * scrape(v, rng, 250, 1400, 40.0)
        add(x, impact(1.4, 58.0 + 6 * k, rng, 1.8, ring=240 + 25 * k, ring_decay=0.4, thump=1.4), s + 1.0, 1.2)

    # 4.4-6.0: the door unseats. The seal breaks (air release), the door groans, then it settles onto its rail.
    add(x, impact(0.8, 72.0, rng, 1.0, ring=310, ring_decay=0.3), 4.42, 0.9)
    hiss = L.bandpass(rng.standard_normal(len(t)), 1500, 8000) * np.exp(-np.clip(t - 4.4, 0, None) / 0.7) * (t >= 4.4)
    x += 0.1 * hiss * np.minimum(1, (t - 4.4) / 0.03).clip(0, 1)
    unseat_v = speed_curve(dur, 4.4, 1.6, ease_sine)
    x += 0.5 * scrape(unseat_v, rng, 55, 300, 22.0)
    x += 0.25 * scrape(unseat_v, rng, 200, 900, 11.0)  # rusted door and rail groaning
    add(x, impact(1.8, 55.0, rng, 2.0, ring=450, ring_decay=0.45, thump=1.5), 6.0, 1.4)

    # 6.0-11.0: the door rolls east. Rumble, concrete scrape and rail-joint clacks follow its speed.
    slide_v = speed_curve(dur, 6.0, 5.0, ease_quad)
    x += 1.0 * L.lowpass(rng.standard_normal(len(t)), 150, 2) * slide_v**0.8
    x += 0.35 * scrape(slide_v, rng, 150, 1100, 25.0)
    alpha = np.clip((t - 6.0) / 5.0, 0, 1)
    travel = ease_quad(alpha)
    for joint in range(1, 5):  # one rail joint every 2.5 of the 12.5 studs
        i = int(np.searchsorted(travel, joint / 5.0))
        add(x, impact(0.5, 75.0, rng, 1.0, ring=650, ring_decay=0.2), i / SR, 0.8 + 0.8 * slide_v[min(i, len(t) - 1)])

    # 11.0: Open. The final stop and a smaller rebound.
    add(x, impact(2.4, 44.0, rng, 2.6, ring=210, ring_decay=0.6, thump=1.9), 11.0, 1.9)
    add(x, impact(1.2, 62.0, rng, 1.2, ring=330, ring_decay=0.3), 11.38, 0.5)

    y = reverb(x, room_ir(np.random.default_rng(78), 2.4), 0.35, 1.6)
    return y[: int(12.6 * SR)]


# ---------------------------------------------------------------- finishing and report
def compress(x, thr_db=-26.0, ratio=3.0):
    """Peak-hold compressor (6 ms look-ahead hold, 120 ms release): tames the impacts so nothing pops."""
    from scipy.ndimage import maximum_filter1d, uniform_filter1d

    env = uniform_filter1d(maximum_filter1d(np.abs(x), 288), 480) + 1e-9
    a = np.exp(-1.0 / (0.12 * SR))
    env = np.maximum(env, signal.lfilter([1 - a], [1, -a], env))
    over = np.maximum(0.0, 20 * np.log10(env) - thr_db)
    return x * 10 ** (-(1 - 1 / ratio) * over / 20)


def finish(x):
    """High-pass 50 Hz, mid emphasis, compress, warm (low-pass 5.5 kHz: old plant, nothing sharp), then peak at -10 dBFS (quiet by design:
    the mix is Sound.Volume and the Gameplay group)."""
    x = x - x.mean()
    x = L.highpass(x, 50.0, 4)  # no sub-bass: it only adds pressure and rattles small speakers
    x = x + 0.7 * L.bandpass(x, 250.0, 1200.0)  # old cast-iron and steel: weight in the mids
    x = compress(x)
    x = L.lowpass(x, 5500.0, 2)
    x = x * 10 ** ((-10.0 - 20 * np.log10(np.abs(x).max())) / 20)
    n = int(0.05 * SR)
    x[-n:] *= np.linspace(1, 0, n) ** 2
    x[: int(0.0005 * SR)] *= np.linspace(0, 1, int(0.0005 * SR))
    return x


def main():
    os.makedirs(OUT, exist_ok=True)
    sums, report = [], {}
    for name, build, seed in (("Breaker_Activate", s_breaker, 21), ("Vault_Open", s_vault, 22)):
        x = finish(build(np.random.default_rng(seed)))
        path = os.path.join(OUT, name + ".wav")
        L.write_wav(path, x)
        q = np.round(x * 32767) / 32767
        digest = hashlib.sha256(open(path, "rb").read()).hexdigest()
        sums.append(f"{digest}  {name}.wav")
        report[name] = {
            "duration_s": round(len(q) / SR, 3),
            "lufs_momentary_max": round(float(L.lufs_momentary_max(q)), 1),
            "lufs_integrated": round(float(L.lufs_integrated(q)), 1),
            "true_peak_dbtp": round(float(L.true_peak_db(q)), 2),
            "clipped_samples": int((np.abs(q) >= 32767 / 32767).sum()),
            "bands": {k: round(float(v), 2) for k, v in L.band_fractions(q).items()},
            "sha256": digest,
        }
        print(name, report[name])
    open(os.path.join(OUT, "machinery_sha256.txt"), "w").write("\n".join(sums) + "\n")
    json.dump(report, open(os.path.join(OUT, "report.json"), "w"), indent=2)


if __name__ == "__main__":
    main()
