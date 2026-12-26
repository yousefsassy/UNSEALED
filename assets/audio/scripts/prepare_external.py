"""Prepares external recordings (#096): cuts, fades, levels and measures them, and builds the offline audition page.

Run from anywhere:  python assets/audio/scripts/prepare_external.py
Needs numpy, scipy and ffmpeg on the PATH. Reads assets/audio/external/sounds.json (sources, licences, cuts); originals stay
untouched. Writes prepared/<id>.wav (48 kHz, 16 bit), prepared/AUDITION.html (both git-ignored: the licences forbid passing the
sounds on), report.json and INVENTORY.md (tracked). Ends with an error if a check fails.

One file holds all takes of a sound, 0.15 s of silence between them: one upload, and Takes.Play picks a take by From and To.
"""
import base64
import hashlib
import json
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from scipy import signal
from scipy.io import wavfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from listener_sfx import SR, lufs_momentary_max, true_peak_db  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "external")
GAP = 0.15
CEILING = -1.0


def path(*parts):
    return os.path.join(ROOT, *parts)


def decode(file, a, b):
    """The part a..b of a file as float, channels first. No resampling of what is 48 kHz already."""
    out = subprocess.run(
        ["ffmpeg", "-v", "error", "-ss", str(a), "-t", str(b - a), "-i", path("originals", file),
         "-ar", str(SR), "-f", "f32le", "-c:a", "pcm_f32le", "-"], capture_output=True, check=True).stdout
    info = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=channels", "-of", "csv=p=0",
                           path("originals", file)], capture_output=True, check=True, text=True).stdout
    n = int(info.split()[0].strip(","))
    return np.frombuffer(out, np.float32).astype(float).reshape(-1, n).T


def to_mono(x):
    """Mean of the channels, or the left one alone where they would cancel each other out."""
    if len(x) == 1:
        return x
    mid = x.mean(0)
    return (x[:1] if (mid**2).mean() < 0.3 * (x**2).mean() else mid[None])


def pitch(x):
    """Hz of a held note: autocorrelation over 0.4 s, from 0.15 s after its loudest moment's start."""
    s = x[int(0.15 * SR):int(0.55 * SR)] * np.hanning(int(0.4 * SR))
    n = 1 << 17
    r = np.fft.irfft(np.abs(np.fft.rfft(s, n)) ** 2)
    w = np.fft.irfft(np.abs(np.fft.rfft(np.hanning(len(s)), n)) ** 2)
    r = r / r[0] / np.maximum(w / w[0], 1e-3)
    lo, hi = SR // 1000, SR // 100
    peaks = [i for i in range(lo, hi) if r[i - 1] < r[i] >= r[i + 1]]
    top = max(r[i] for i in peaks)
    i = next(i for i in peaks if r[i] > 0.92 * top)
    y0, y1, y2 = r[i - 1:i + 2]
    return SR / (i + 0.5 * (y0 - y2) / (y0 - 2 * y1 + y2))


def cut(item, c):
    file, a, b = c.get("file", item.get("file")), c["a"], c["b"]
    cross = item.get("loop", 0)
    x = decode(file, a, b + cross)
    if not item.get("stereo"):
        x = to_mono(x)
    x = signal.sosfiltfilt(signal.butter(2, item.get("hp", 40), "hp", fs=SR, output="sos"), x, axis=1)
    if cross:  # equal power: the seconds after the end fade into the beginning
        n, m = int((b - a) * SR), int(cross * SR)
        ramp = np.sin(np.linspace(0, np.pi / 2, m)) ** 2
        head = x[:, :m] * np.sqrt(ramp) + x[:, n:n + m] * np.sqrt(1 - ramp)
        return np.concatenate([head, x[:, m:n]], 1)
    fin, fout = int(item.get("fin", 0.002) * SR), int(item.get("fout", 0.06) * SR)
    x = x.copy()
    x[:, :fin] *= np.linspace(0, 1, fin)
    x[:, -fout:] *= np.cos(np.linspace(0, np.pi / 2, fout)) ** 2
    return x


def bend(x, semitones, tempo=1):
    out = subprocess.run(["ffmpeg", "-v", "error", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-",
                          "-af", f"rubberband=pitch={2 ** (semitones / 12)}:tempo={tempo}:pitchq=quality", "-f", "f32le", "-"],
                         input=x[0].astype(np.float32).tobytes(), capture_output=True, check=True).stdout
    return np.frombuffer(out, np.float32).astype(float)[None]


def deepen(x, low, under=2):
    """The same voice again, "low" semitones down, "under" dB softer and exactly under the first: one mouth, two throats."""
    y = np.zeros(x.shape[1])
    got = bend(x, low)[0, :len(y)]
    y[:len(got)] = got
    # Pitch shifting may move the voice by some milliseconds: laid back by the two envelopes.
    env = [signal.sosfiltfilt(signal.butter(2, 30, fs=SR, output="sos"), np.abs(v))[::48] for v in (x[0], y)]
    y = np.roll(y, 48 * (int(np.argmax(signal.correlate(*(e - e.mean() for e in env)))) - len(env[0]) + 1))
    return x + y * 10 ** ((level(x) - level(y[None]) - under) / 20)


def lay(takes, bed, hp):
    """Takes with their pauses (bed["rest"], seconds after each) on one bed without a seam, bed["db"] under the voice."""
    x = np.concatenate([v for t, rest in zip(takes, bed["rest"]) for v in (t, np.zeros((1, int(rest * SR))))], 1)
    air = cut({"loop": 2.0, "hp": hp}, {"file": bed["file"], "a": bed["a"], "b": bed["a"] + x.shape[1] / SR})
    n = min(x.shape[1], air.shape[1])
    return [x[:, :n] + air[:, :n] * 10 ** ((level(x) - level(air) + bed["db"]) / 20)]


def level(x):
    return lufs_momentary_max(x.mean(0))


def words(p, hp):
    """One piece of her voice. A wide recording would hollow out in mono: then its left side alone."""
    x = decode(p["file"], p["a"], p["b"])
    x = x[:1] if len(x) > 1 and np.corrcoef(x)[0, 1] < 0.3 else to_mono(x)
    x = signal.sosfiltfilt(signal.butter(2, hp, "hp", fs=SR, output="sos"), x, axis=1)
    if "shift" in p or "tempo" in p:
        x = bend(x, p.get("shift", 0), p.get("tempo", 1))
    x = deepen(x, p["low"], p.get("under", 2)) if "low" in p else x
    return fade(x, p.get("fin", 0.005), p.get("fout", 0.15))


def fade(x, fin, fout):
    n, m = int(fin * SR), int(fout * SR)
    x = x.copy()
    x[:, :n] *= np.sin(np.linspace(0, np.pi / 2, n)) ** 2
    x[:, -m:] *= np.cos(np.linspace(0, np.pi / 2, m)) ** 2
    return x


def put(line, x, at, db, gain):
    """Lays x into the line at that second, db against her voice."""
    i = int(at * SR)
    x = x[:, :line.shape[1] - i] * 10 ** ((db - level(x)) / 20) * gain
    line[:, i:i + x.shape[1]] += x


def mix(item):
    """A spoken line: her words, and ghosts ("ghosts") that sink under each word by "duck" dB and rise in the pauses.
    Second value: how far the words stand above the ghosts where speech is understood (500 to 4000 Hz), in dB."""
    m, hp = item["mix"], item.get("hp", 60)
    her, ghosts = np.zeros((1, int(m["long"] * SR))), np.zeros((1, int(m["long"] * SR)))
    for p in m["words"]:
        put(her, words(p, hp), p["at"], p.get("db", 0) - 18, 1)
    env = np.sqrt(signal.sosfiltfilt(signal.butter(2, 3, fs=SR, output="sos"), her[0] ** 2).clip(0))
    env = (env / np.percentile(env[env > 0.05 * env.max()], 80)).clip(0, 1)
    for g in m.get("ghosts", []):
        x = cut({"hp": g.get("lo", 40), "fin": g["fin"], "fout": g["fout"]}, g)
        if "hi" in g:
            x = signal.sosfiltfilt(signal.butter(2, g["hi"], fs=SR, output="sos"), x, axis=1)
        i = int(g["at"] * SR)
        put(ghosts, x, g["at"], g["db"] - 18 + m.get("ghosts_db", 0), 10 ** (-m.get("duck", 8) * env[i:i + x.shape[1]] / 20))
    if not m.get("ghosts"):
        return her, None
    band = signal.butter(4, [500, 4000], "bp", fs=SR, output="sos")
    a, b = ((signal.sosfiltfilt(band, v[0])[env > 0.5] ** 2).mean() for v in (her, ghosts))
    return her + ghosts, float(10 * np.log10(a / b))


def scene(steps):
    """Sounds that are prepared already, laid one after another: [id, second, dB]."""
    got = [(wavfile.read(path("prepared", i + ".wav"))[1] / 32767, at, db) for i, at, db in steps]
    x = np.zeros((1, max(int(at * SR) + len(y) for y, at, _ in got)))
    for y, at, db in got:
        x[0, int(at * SR):int(at * SR) + len(y)] += y * 10 ** (db / 20)
    return x


def files_of(item):
    m = item.get("mix", {})
    return ({c.get("file", item.get("file")) for c in item.get("cuts", [])} | {b["file"] for b in [item.get("bed")] if b}
            | {p["file"] for p in m.get("words", []) + m.get("ghosts", [])})


def prepare(item):
    clear = None
    if "mix" in item:
        x, clear = mix(item)
        takes = [x]
    elif "scene" in item:
        takes = [scene(item["scene"])]
    else:
        takes = [cut(item, c) for c in item["cuts"]]
    goal, even = np.median([level(t) for t in takes]), item.get("even", 0.7)
    takes = [t * 10 ** (even * (goal - level(t)) / 20) for t in takes]
    if item.get("low"):
        takes = [deepen(t, item["low"]) for t in takes]
    if item.get("bed"):
        takes = lay(takes, item["bed"], item.get("hp", 40))
    gap = np.zeros((takes[0].shape[0], int(GAP * SR)))
    parts, regions, at = [], [], 0.0
    for t in takes:
        if parts:
            parts.append(gap)
            at += GAP
        long = t.shape[1] / SR
        regions.append({"From": round(at, 3), "To": round(at + long, 3)})
        if item.get("tuned"):
            regions[-1]["Hz"] = round(pitch(t.mean(0)), 1)
        parts.append(t)
        at += long
    x = np.concatenate(parts, 1)
    gain = min(item.get("lufs", -18) - level(x), CEILING - 0.1 - max(true_peak_db(ch) for ch in x))
    q = np.round(x * 10 ** (gain / 20) * 32767).astype(np.int16)
    wavfile.write(path("prepared", item["id"] + ".wav"), SR, q.T if len(q) > 1 else q[0])

    y = q / 32767
    step = np.abs(np.diff(y, axis=1))
    first = y[:, :int(regions[0]["To"] * SR)]
    loud = np.abs(first).max(0)
    row = {
        "seconds": round(y.shape[1] / SR, 2), "channels": len(y), "lufs_m": round(float(level(y)), 1),
        "peak_dbtp": round(float(max(true_peak_db(ch) for ch in y)), 1),
        "clipped": int((np.abs(q) >= 32767).sum()),
        "onset_ms": round(float(np.argmax(loud > loud.max() * 10 ** (-30 / 20)) / SR * 1000), 1),
        "takes": regions,
    }
    if clear is not None:
        row["words_over_ghosts_db"] = round(clear, 1)
    if item.get("loop"):
        row["seam"] = round(float(np.abs(y[:, 0] - y[:, -1]).max() / (np.percentile(step, 99) + 1e-9)), 2)
    ends = np.abs(np.concatenate([y[:, :1], y[:, -1:]], 1)).max()
    row["ok"] = bool(row["clipped"] == 0 and row["peak_dbtp"] <= CEILING + 0.05
                     and (row["seam"] <= 1 if item.get("loop") else ends < 0.01) and row["seconds"] < 420
                     and (clear is None or clear >= 6))
    return row


def sha(file):
    with open(file, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def page(data, report):
    sounds = []
    for item in data["sounds"]:
        ogg = subprocess.run(["ffmpeg", "-v", "error", "-i", path("prepared", item["id"] + ".wav"), "-c:a", "libvorbis",
                              "-q:a", "6", "-f", "ogg", "-"], capture_output=True, check=True).stdout
        source = data["sources"][item["source"]]
        under = data["sources"].get(item.get("bed", {}).get("source"))
        sounds.append({**{k: item.get(k) for k in ("id", "group", "letter", "name", "watch", "loop")},
                       "takes": report[item["id"]]["takes"], "lufs": report[item["id"]]["lufs_m"], "preview": bool(source.get("preview")),
                       "credit": f'{source["author"]}, {source["site"]}, {source["licence"]}' + (f'; wind: {under["author"]}, {under["site"]}' if under else ""),
                       "ogg": base64.b64encode(ogg).decode()})
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "audition.html"), encoding="utf-8") as f:
        html = f.read()
    text = json.dumps({"groups": data["groups"], "sounds": sounds}).replace("</", "<\\/")
    with open(path("prepared", "AUDITION.html"), "w", encoding="utf-8") as f:
        f.write(html.replace("/*DATA*/null", text))


def inventory(data, report):
    out = ["# External audio: inventory (#096)", "",
           "Written by `assets/audio/scripts/prepare_external.py` from [sounds.json](sounds.json); do not edit by hand. Rules: "
           "[AUDIO_SOURCING](../../../docs/AUDIO_SOURCING.md). **\"Chosen\": the owner's choice and yes to one private upload; every other row is open. Uploaded: her spoken lines only, [registry](../../README.md).**", "",
           "**Original:** `master` is the file as published; `preview` is the site's lossy listening copy: for audition only, "
           "fetch the original (sign-in) before any upload.", ""]
    for key, group in data["groups"].items():
        out += [f'## {group["title"]}', "", group["use"], "",
                "| | Sound (file) | Author, source | Licence, credit | Original | What was done | Measured |", "|---|---|---|---|---|---|---|"]
        for item in (s for s in data["sounds"] if s["group"] == key):
            s, r = data["sources"][item["source"]], report[item["id"]]
            cuts = len(item.get("cuts", [0]))
            done = f'{cuts} take{"s" if cuts > 1 else ""} cut, ' if not item.get("loop") else \
                f'{r["seconds"]:.0f} s made into a loop ({item["loop"]} s cross-fade), '
            done += f'high-pass {item.get("hp", 40)} Hz, fades, levelled, {"stereo" if item.get("stereo") else "mono"}'
            if item.get("low"):
                done += f', the same voice {-item["low"]} semitones lower under it'
            if item.get("bed"):
                b = data["sources"][item["bed"]["source"]]
                done = (f'{len(item["cuts"])} breaths with pauses laid on wind, {-item["bed"]["db"]} dB under the voice, one loop. '
                        f'Wind: {b["author"]}: [{b["title"]}]({b["url"]}), {b["site"]}; {b["credit"]}')
            if "mix" in item:
                low = [w["low"] for w in item["mix"]["words"] if "low" in w]
                done = f'words cut out, high-pass {item.get("hp", 60)} Hz, mono, levelled'
                done += f', the same voice {-low[0]} semitones lower under it' if low else ""
                done += (f', {len(item["mix"]["ghosts"])} ghost voices behind it, the words {r["words_over_ghosts_db"]} dB above them'
                         if item["mix"].get("ghosts") else ", otherwise as recorded")
            if "scene" in item:
                done = "put together from " + ", ".join(f"`{i}`" for i, _, _ in item["scene"])
            more = f', seam {r["seam"]}' if "seam" in r else ""
            chosen = f' chosen {item["chosen"]}' if "chosen" in item else ""
            out.append(f'| {item["letter"]}{chosen} | {item["name"]} (`{item["id"]}.wav`) | {s["author"]}: [{s["title"]}]({s["url"]}), '
                       f'{s["site"]} | {s["licence"]}; {s["credit"]} | {"preview" if s.get("preview") else "master"}, {s["format"]} | '
                       f'{done} | {r["seconds"]} s, {r["lufs_m"]} LUFS-M, {r["peak_dbtp"]} dBTP{more} |')
        out.append("")
    out += ["## Looked at and not used", "", "| Recording | Why not |", "|---|---|"]
    out += [f"| {a} | {b} |" for a, b in data["rejected"]]
    with open(path("INVENTORY.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")


def main():
    with open(path("sounds.json"), encoding="utf-8") as f:
        data = json.load(f)
    with ThreadPoolExecutor(4) as pool:  # the work is numpy and ffmpeg; a scene is put together from what is ready by then
        done = {}
        for group in ([i for i in data["sounds"] if "scene" not in i], [i for i in data["sounds"] if "scene" in i]):
            done.update(zip([i["id"] for i in group], pool.map(prepare, group)))
    report = {}
    for item in data["sounds"]:
        row = report[item["id"]] = done[item["id"]]
        files = files_of(item)
        row["sha256"] = sha(path("prepared", item["id"] + ".wav"))
        row["originals"] = {f: sha(path("originals", f)) for f in sorted(files)}
        hz = " ".join(str(t["Hz"]) for t in row["takes"] if "Hz" in t)
        print(f'{"ok  " if row["ok"] else "FAIL"} {item["id"]:26} {row["seconds"]:6.2f} s ch{row["channels"]} {row["lufs_m"]:6} LUFS-M '
              f'{row["peak_dbtp"]:5} dBTP onset {row["onset_ms"]:6} ms seam {row.get("seam", "-")} {hz}')
    with open(path("report.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(report, f, indent=1)
        f.write("\n")
    inventory(data, report)
    page(data, report)
    bad = [k for k, r in report.items() if not r["ok"]]
    print(len(report), "sounds,", len(bad), "failed", *bad)
    sys.exit(bool(bad))


if __name__ == "__main__":
    main()
