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

## Active: M6 Extraction and round loop: implementation complete and frozen (#051), final owner acceptance pending
Consolidated record: [DEVLOG](DEVLOG.md), M6 entry. Contract: [ARCHITECTURE](ARCHITECTURE.md) §3 "Round lifecycle (M6)". Decisions: the M6 entries in [DECISIONS](DECISIONS.md). Per-phase notes: [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md). Next milestone brief: [M7_HANDOFF](M7_HANDOFF.md).

**Frozen candidate**
- Build identity: 61 scripts, combined content checksum `2562:efef5245`, equal in the repo, M6_WORKING and private version 7. No gameplay change without a new owner decision.
- Place: `places/UNSEALED_M6_WORKING.rbxl`, 408,026 B, SHA-256 `b1a72034e7bc89e848f240c724e433fa94880e220fae1781d47d3dd6b1a247f7`. It is the current verified candidate: keep it unchanged until acceptance. **No M6_AFTER yet.** M5_AFTER and M6_BEFORE unchanged (`6826bb9d…718adf`, read-only).
- Private test place `93935497467699` (universe `10783181175`): version 7 verified in #050. In #051 the place was at version 8, saved about 6 minutes after version 7 with the same scripts and non-code fingerprint. Probably a Team Create autosave when the #050 check window closed (inferred), so the number can rise again without a change: **identify the build by its checksum, not the version**. Version 6 (#048 build) is the rollback.
- Tests: 140/140 specs Passed (#049; no `src/` or `tests/` change since). Selene, StyLua and `rojo build` re-run in #051.
- Git: M6 implementation committed in #051. Push authorised but **blocked: the repo has no remote**, and no repository for this project was found on the signed-in GitHub account.

**Outstanding acceptance conditions (M6 stays open until the owner settles them)**
1. Locked spectator view online, judged by eye (version 7). Deferred by the owner (#051).
2. Natural expedition duration: unmeasured (goal 5–8 min).
3. Three expeditions in a row on the final code: the three-expedition run was on the #046 build, before its last fixes, #047 and #049.
4. The owner's final M6 acceptance.

One two-person session can settle 1–3: three expeditions in a row in **Team Test** (the Play button is expected to start the published version 4, which is the old #043 code), one of them timed at a natural pace and one with a death, so that a player spectates.

**Next:** that session, then closure with separate authorisation (M6_AFTER, ROADMAP status, DEVLOG result). To push: the owner provides a private remote.
