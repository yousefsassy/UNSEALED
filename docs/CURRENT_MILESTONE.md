# Current milestone

Kept short and current during each milestone, so work survives context compaction (CLAUDE.md, Session workflow).
At the end of a milestone, reduce it to a summary that points to the DEVLOG entry.

---

## M5 The Listener: Done (2026-12-09, owner accepted)
Consolidated record: `docs/DEVLOG.md`, M5 entry. Contract: `docs/ARCHITECTURE.md` §3 "Listener" and "Listener audio". Per-phase working notes: `docs/archive/M5_PHASE_LOG.md`.
- Acceptance: all four ROADMAP M5 criteria satisfied (qualifications in `docs/ROADMAP.md`). Owner passed the five-point manual listening check and accepted the visual and general gameplay quality.
- Checkpoint: `places/UNSEALED_M5_AFTER.rbxl` (canonical, read-only; see `places/README.md`). Next milestone starts from a copy of it.
- Tests at closure: 100/100 specs Passed (simulated, #037; no `src/` change since), Selene, StyLua and `rojo build` re-run in #038.
- Deferred, not started: M7 backlog, MVP backlog and the deployment prerequisite (`docs/ROADMAP.md`, "M7 backlog from M5").

## M4 Vault and artifacts: Done (2026-12-08, owner approved)
Details: `docs/DEVLOG.md`, M4 entry. Open from M4: late-join sync (Untested, M7), 4-player (M7), mobile (MVP), M4 recovery patch never run from a clean checkpoint, M7 visual backlog (ROADMAP), M2/M3 owner visual reviews. Artifact effects unimplemented.

## Active: M6 Extraction and round loop: ready for the planning phase
Not started. No `UNSEALED_M6_BEFORE` / `UNSEALED_M6_WORKING` yet. Carry into M6 planning: noise in the first 0.1 s after `Reset` is judged from the world origin (check at round reset); the Listener `Reset` and the audio `Reset` path are covered by M5 tests; knowledge infrastructure (#039) added `docs/INDEX.md`, `docs/DECISIONS.md`, `docs/EXTERNAL_REFERENCES.md` and the start brief `docs/M6_HANDOFF.md` (awaiting owner review, uncommitted).
