"""Horror test (M8-C1a.8): turns the "[Night] {json}" lines of a playtest into plain numbers.

    python docs/m8_c1a/night_log.py                 newest Studio log on this PC
    python docs/m8_c1a/night_log.py FILE [FILE...]  these logs
    python docs/m8_c1a/night_log.py --test          checks itself

It says what happened, never whether it was frightening. "Reactions" are changes of behaviour within 5 s of a sign from
her: a hint where to ask, no proof that she was the reason. Moments inside closets are counted apart from ordinary ones.
"""
import glob, json, math, os, sys

NEAR, STOREY, GAP, REACT, LAST = 30, 8, 10, 5, 15


def read(lines):
    """Entries by run, in order. Studio writes everything of every Play session of one window into the same file."""
    runs = []
    for line in lines:
        at = line.find("[Night] {")
        if at < 0:
            continue
        entry = json.loads(line[at + 8:])
        if entry["what"] == "run":
            runs.append([])
        if runs:
            runs[-1].append(entry)
    return runs


def track(run):
    """second -> {P1: (x, y, z), her: (x, y, z)}"""
    where = {}
    for e in run:
        if e["what"] == "track":
            for i, spot in enumerate(e["at"]):
                if isinstance(spot, dict):
                    where[e["from"] + i * e["every"]] = spot
    return where


def encounters(where):
    """Stretches in which she is within NEAR studs of somebody on the same storey. [player, from, to]"""
    open_, done = {}, []
    for t in sorted(where):
        her = where[t].get("her")
        for player, at in where[t].items():
            if player == "her" or not her:
                continue
            if math.dist(at, her) <= NEAR and abs(at[1] - her[1]) < STOREY:
                last = open_.get(player)
                if last and t - last[2] <= GAP:
                    last[2] = t
                else:
                    open_[player] = [player, t, t]
                    done.append(open_[player])
    return done


def heading(where, player, a, b):
    if a not in where or b not in where or player not in where[a] or player not in where[b]:
        return None
    p, q = where[a][player], where[b][player]
    dx, dz = q[0] - p[0], q[2] - p[2]
    return math.atan2(dx, dz) if math.hypot(dx, dz) > 4 else None


def reactions(run, where):
    out = []
    for sign in run:
        if not (sign["what"] in ("Silent",) or sign["what"] == "cue" and sign["kind"] == "Warning"):
            continue
        t0 = sign["t"]
        for e in run:
            if 0 < e["t"] - t0 <= REACT and "player" in e and not e.get("her"):
                kind = {"light": "light out", "closet": "into a closet", "stance": "crouched"}.get(e["what"])
                value = e.get("value")
                if kind and (value is False or e["what"] == "closet" and value != "none" or value == "Crouch"):
                    out.append((round(t0), sign["what"] if sign["what"] == "Silent" else "warning", e["player"], kind))
        s = round(t0)
        for player in {p for spot in where.values() for p in spot if p != "her"}:
            before, after = heading(where, player, s - 3, s), heading(where, player, s + 1, s + 4)
            if before is not None and after is not None:
                turn = abs((after - before + math.pi) % (2 * math.pi) - math.pi)
                if turn > math.radians(100):
                    out.append((s, "Silent" if sign["what"] == "Silent" else "warning", player, "turned back"))
    return out


def report(run):
    head = run[0]
    end = max(e["t"] for e in run)
    where = track(run)
    of = lambda what, **more: [e for e in run if e["what"] == what and all(e.get(k) == v for k, v in more.items())]
    warnings, hunts = of("cue", kind="Warning"), of("state", to="Hunt")
    silences = of("Silent")
    led = [s for s in silences if any(0 <= e["t"] - s["t"] <= 15 for e in warnings + hunts)]
    why = {}
    for s in silences:
        key = f"{s['state']}{' at the ' + s['errand'] if s.get('errand') and s['state'] in ('Routine', 'Return') else ''}"
        why[key] = why.get(key, 0) + 1
    met = encounters(where)
    hits = [e for e in of("strike") if e["result"] == "hit"]
    said = of("report")
    lines = [
        f"RUN {head['run']}: {end / 60:.1f} min; developer notices {'on' if head['notices'] else 'HIDDEN'}; "
        f"silent errands (A5) {'on' if head['errands'] else 'OFF'}",
        f"  encounters {len(met)} ({', '.join(f'{p} {a}-{b} s' for p, a, b in met) or 'none'})",
        f"  silences {len(silences)}, followed by a warning or a hunt within 15 s: {len(led)}; "
        + ", ".join(f"{k} {n}" for k, n in sorted(why.items())),
        f"  warnings {len(warnings)}, hunts {len(hunts)}, blows {len(of('strike'))}, out of her reach {len(of('unreachable', state='Hunt'))}",
        f"  closets: entered {sum(1 for e in of('closet') if e['value'] != 'none')}, she came to look {len(of('visit'))}, "
        f"found nobody {len(of('empty'))}, caught inside {sum(1 for e in hits if e['where'] == 'closet')}",
        f"  things looked at {len(of('look', new=True))}: {', '.join(e['place'] for e in of('look', new=True))}",
    ]
    for e in said:
        kind = "a guess" if e["guess"] else "known from the notes" if e["known"] else "partly guessed"
        lines.append(f"  reported by {e['player']}: {'right' if e['right'] else 'wrong'}, {e['settled']} ways settled, {kind}")
    if not said:
        lines.append("  no report")
    for at, sign, player, what in sorted(set(reactions(run, where))):
        lines.append(f"  {at} s, {sign}: {player} {what}")
    for e in hits:
        lines.append(f"  DEATH of {e['player']} at {e['t']:.0f} s, {e['where']}, warning {'confirmed' if e['confirmed'] else 'NOT CONFIRMED'}; before it:")
        for x in run:
            if 0 <= e["t"] - x["t"] <= LAST and x["what"] not in ("track", "phase"):
                rest = " ".join(f"{k}={v}" for k, v in x.items() if k not in ("t", "run", "what", "her", "id"))
                lines.append(f"      {x['t'] - e['t']:+.1f} s {x['what']} {rest}")
        lines.append("      way: " + " ".join(
            f"{tuple(where[t][e['player']])}" for t in sorted(where) if 0 <= e["t"] - t <= LAST and e["player"] in where[t]))
    return "\n".join(lines)


def test():
    say = lambda **e: "2026,1,2,6,Info [FLog::CreatorOutput] [Night] " + json.dumps(e)
    spots = [{"P1": [t * 3, 0, 0], "her": [40, 0, 0]} for t in range(5)] + [{"P1": [12 - t * 3, 0, 0], "her": [40, 0, 0]} for t in range(5)]
    log = ["noise", say(what="run", run=1, t=0, notices=True, errands=True, good=2, seed=1), say(what="track", run=1, t=9, **{"from": 0}, every=1, at=spots),
           say(what="Silent", run=1, t=4.2, state="Routine", errand="gate", her=True), say(what="cue", kind="Warning", run=1, t=5, player="P1", her=True),
           say(what="light", run=1, t=6, player="P1", value=False), say(what="look", run=1, t=7, player="P1", way=2, place="KEY TAGS", new=True),
           say(what="strike", run=1, t=9, player="P1", result="hit", where="open", confirmed=True, her=True),
           say(what="report", run=1, t=9.5, player="P1", right=True, settled=1, known=True, guess=False)]
    runs = read(log)
    assert len(runs) == 1 and len(runs[0]) == 8
    assert encounters(track(runs[0])) == [["P1", 4, 5]]  # 28 studs at both ends of the turn, more before and after
    found = {(who, what) for _, _, who, what in reactions(runs[0], track(runs[0]))}
    assert ("P1", "light out") in found and ("P1", "turned back") in found, found
    text = report(runs[0])
    assert "followed by a warning or a hunt within 15 s: 1" in text and "Routine at the gate 1" in text
    assert "DEATH of P1 at 9 s, open, warning confirmed" in text and "known from the notes" in text
    print("ok")


def main(args):
    if args == ["--test"]:
        return test()
    files = args or sorted(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\logs\*_Studio_*_last.log")), key=os.path.getmtime)[-1:]
    for name in files:
        runs = read(open(name, encoding="utf-8", errors="replace"))
        print(f"{os.path.basename(name)}: {len(runs)} runs")
        for run in runs:
            print(report(run))


main(sys.argv[1:])
