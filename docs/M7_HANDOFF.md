# M6 → M7 handoff

A start brief for a fresh M7 conversation, prepared on 2026-12-10 (#051). It links to the sources and does not design M7. If this file and a source disagree, the source wins ([INDEX](INDEX.md), "Authority").

## 1. Gate: M6 is not accepted yet
M6 is feature-complete and frozen, but the owner deferred the final playtest. Four conditions are open; [CURRENT_MILESTONE](CURRENT_MILESTONE.md) "Outstanding acceptance conditions" is their home:
1. The locked spectator view online, judged by eye (private version 7).
2. Natural expedition duration (goal 5–8 min), never measured.
3. Three expeditions in a row on the final code.
4. The owner's final M6 acceptance.

Until then there is no `UNSEALED_M6_AFTER.rbxl`, so M7 has no canonical base. **Do not start M7 work, change M6_WORKING or create M7 checkpoints** unless the owner closes M6 or explicitly decides to start anyway. If the playtest finds a defect, fix it as M6 work first.

## 2. Baseline
- **Code:** branch `main`, the commit "feat: complete M6 extraction, round lifecycle and spectating". Build identity: 61 scripts, `2562:efef5245`. Method: one line per script in `src/` and `tests/`, `<path without extension> <bytes>:<adler32>` with LF line endings, sorted and joined with LF; the identity is the `<bytes>:<adler32>` of that text.
- **Places:** hashes and roles in [places/README](../places/README.md) "Checkpoints". M6_WORKING is the candidate; M5_AFTER is still the canonical checkpoint.
- **Tests:** 140/140 specs. Evidence and its limits: [DEVLOG](DEVLOG.md), M6 entry.
- **Private test place:** version 7, and version 8 with identical content ([CURRENT_MILESTONE](CURRENT_MILESTONE.md) "Frozen candidate"). Use Team Test, not the Play button. Upload steps: [places/README](../places/README.md) "Before uploading a test build". Each update needs the owner's go-ahead.

## 3. M7 scope and backlog
[ROADMAP](ROADMAP.md) is the only backlog:
- The M7 row: audio and lighting pass, desktop performance, solo and 2-player playtests, the full 4-player test, late-join vault sync, go/no-go.
- "M7 visual polish backlog" (from M4).
- "M7 backlog from M5": machinery recordings, soundscape, latency fairness, accessible cue alternatives and more.
- "M7 backlog from M6": teammate flashlight vertical orientation.
- "M6 known limitations": includes live switching between several spectator targets, same-user rejoin and the Input Action System review.
- Reviews still pending: the owner's visual reviews of M2 and M3.

Not M7: mobile (MVP) and the "Deployment prerequisite" (owner action before any publish).

## 4. Starting M7, once M6 is closed
1. With authorisation, create M6_AFTER as a read-only byte copy of M6_WORKING. Copy it to `UNSEALED_M7_BEFORE.rbxl` (read-only) and `UNSEALED_M7_WORKING.rbxl`.
2. Load only the M7 skills in [SKILLS](SKILLS.md) "Per-milestone map".
3. Plan with the owner which backlog items enter the slice.

## 5. Needs the owner
- 3 or 4 clients. The development PC has no pagefile, and Windows logged memory exhaustion around earlier test crashes ([ROADMAP](ROADMAP.md) "M6 known limitations").
- Real, licensed machinery recordings; the synthesised sounds were rejected.
- A private Git remote; none exists, so the history is only on this PC. Place files are not in Git either.
- Standing approval boundaries: [CLAUDE.md](../CLAUDE.md) "Rules".
