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
- Git (corrected in #054): M6 implementation committed in #051 (`f592f6c`). The private remote `https://github.com/yousefsassy/UNSEALED.git` exists and HEAD == origin/main (verified #054). The earlier "no remote, push blocked" statement is obsolete.

**Outstanding acceptance conditions (M6 stays open until the owner settles them)**
1. Locked spectator view online, judged by eye (version 7). Deferred by the owner (#051).
2. Natural expedition duration: unmeasured (goal 5–8 min).
3. Three expeditions in a row on the final code: the three-expedition run was on the #046 build, before its last fixes, #047 and #049.
4. The owner's final M6 acceptance.

One two-person session can settle 1–3: three expeditions in a row in **Team Test** (the Play button is expected to start the published version 4, which is the old #043 code), one of them timed at a natural pace and one with a death, so that a player spectates.

**Next:** that session, then closure with separate authorisation (M6_AFTER, ROADMAP status, DEVLOG result).

## Active: M7 P2 closed (#063, 2026-12-12) — STOPPED at the P2 closure gate
Record: [DEVLOG](DEVLOG.md) #062, #063. P2 **implementation** is complete; this is not M6 or M7 acceptance. The M7 sections below are history; where their "Open" lines differ, this section wins.
- **Implemented:** correctness repairs (movement audio, teammate flashlight connections), third-person spectator camera (owner approved, #060), Listener caption and edge-glow cues with K/V toggles, including the caption moving above the open junction-box panel (planning director and owner approved).
- **Passed:** 152/152 specs (re-run after the placement fix); caption clear of the junction panel at 1280×720; C2 non-participant refusal in Expedition; C3 two-player breaker competition; teammate engine stream-out and re-entry (flashlight and footsteps).
- **Outstanding:** reduced motion seen on screen (code only); human E hold at the vault door; live multi-target spectator switching (3 players); 4-player test; realistic bidirectional latency and jitter (P5).
- **Documented limitations:** 300 ms telegraph margin neither confirmed fair nor unfair; viewports under 720 px high are untested.
- **M7_WORKING:** 415,081 B, `49e7d7d8…dc88`, 63 / `2648:0a806faf`. Protected checkpoints unchanged.
- **Owner decisions pending:** M6 acceptance (separate gate, above).
- **Next:** M6 acceptance preparation; P3 (lighting before Blender) when authorised.

## M7-P1 setup and baseline (#054, 2026-12-10, history)
**Authorisation (owner, #054):** M7 development starts from the *provisional* frozen M6 candidate. M6 is **not accepted**; no M6_AFTER exists and the four outstanding M6 conditions above stand. The M6 human playtest must happen before an M7 upload replaces the frozen online build. P1 only; P2+ need separate approval.
**M7 phases (planning guidance, approved):** P1 setup and baseline; P2 correctness, fairness, cue accessibility; P3 environment art, Blender production, lighting (lighting before Blender; duration investigated before substantial art); P4 audio; P5 final validation and closure. The nine-piece Blender kit is the initial scope, expandable only after the PowerRoom pilot and with separate approval. Built-in materials by default. Near-black % is diagnostic, never an acceptance gate.
**Checkpoints (all verified #054):** `UNSEALED_M6_WORKING.rbxl` now read-only and unchanged; `UNSEALED_M7_BEFORE.rbxl` (read-only) and `UNSEALED_M7_WORKING.rbxl` (writable) are byte copies, 408,026 B, SHA-256 `b1a72034…a247f7`. M5_AFTER, M6_BEFORE unchanged. No M6_AFTER / M7_AFTER.
**Evidence:** `docs/screenshots/M7_P1_baseline/` (Edit and Play captures plus `manifest.json`); results and the exit report are in the #054 hand-over. #055 closeout: build identity recipe recovered (suffix rule, see M7_HANDOFF §2), full Selene/StyLua clean, P2 carry-forward list in ROADMAP "M7-P1 findings carried to P2". P1 exit conditionally approved; P2 not started.

## M7-P2A correctness investigation (#056, 2026-12-10, history)
P1 accepted by the owner with carried-forward investigations. M6 is still not accepted. P2A changed tests and this note only; nothing was saved to a place, committed or pushed.
- **Vault E hold (P1):** reproduced, not a vault defect. Attempt 1 was out of range (10.6 studs, limit 8). Attempt 2 was too short: in unfocused Studio (about 5 FPS) the 1.5 s hold took 4.4 s of real time. A long enough E hold opened the door after real progression (injected input; Listener kept away by hook). A human hold is still **Manual**.
- **C1 late join at Opening / Taken:** **Blocked** (memory). Only simulated: a client controller started in each state drew the right text.
- **C2 non-participant:** terminal, junction box and breaker refused a living foreign body, no state change (real client triggers, solo Play, phase Results). The same refusal during Expedition is covered by spec only.
- **C3 breaker:** 3 triggers from one client in one server frame gave 1 transition, 1 noise, 2 `state` refusals. One run; two players at once **not run**.
- **Confirmed defect (in frozen M6, low to moderate):** `MovementAudioController` keeps one removed character per finished expedition on the client (connections at lines 101–108 never disconnected). Not repaired. `FlashlightController.watchCharacter` has the same pattern for teammates (hypothesis).
- **Listener:** the nine unparented instances are the cached AnimationTracks. Server script memory was flat over 10 resets. Noise position after Reset is already fixed and has a spec. The windup audio restart is confirmed by code reading only. The hunt-start failure is inconclusive (not reproduced in the brain at the real noise cadence).
- **Tests:** 146/146 specs Passed in solo Play (140 + 6 new: `tests/InteractionService.spec.luau`, one case in `tests/ListenerBrain.spec.luau`). Selene and StyLua clean. Repo identity with the new tests: 62 scripts, `2606:2cec6144`; `src/` is unchanged and the frozen M6 identity stays `2562:efef5245`. M7_WORKING does not contain the new specs.
- **Two-client limit:** 13.0 GB commit free at rest, about 4.9 GB for server + one client, about 2.5 GB for the next, so about 5.6 GB would be left, under the 6 GB stop line. Restarting the Studio editor or closing other apps first should make room.

**Next:** owner decides on the leak repair (M6 repair process) and P2B scope; then run C1, two-player C3 and the teammate flashlight check with enough memory.

## M7 reconciliation gate (#058, 2026-12-11) — STOPPED here
Main: `33041fe` P2A tests, `e7d6b04` repair cherry-pick of `bc6ab50` (movement audio connections released). M7 identity `2606:4b206165`, 62 scripts; 146/146 specs, Selene and StyLua clean. `UNSEALED_M7_WORKING.rbxl`: 409,537 B, `a4f26cc3…a4ea0e3`, 62 scripts. Repaired M6 candidate `UNSEALED_M6_REPAIR_WORKING.rbxl` (`a6a6fee1…b8b020`) read-only, provisional, not accepted; frozen M6_WORKING untouched; online build still original M6. M6 not accepted, P2 not complete.
**Remaining P2B / multiplayer validation (each needs separate owner authorisation):** FlashlightController teammate-character retention (suspected); movement audio for teammates and spectators; C1 late join at Opening and Taken; C2 non-participant refusal during Expedition; C3 two players competing; genuine human vault interaction; Warning, Retarget and Telegraph captions; non-directional visual warning cues; spectator flashlight vertical orientation; latency fairness measurements; repaired-M6 online acceptance.

## #059 — M7 multiplayer correctness and third-person spectator camera (2026-12-11/12) — STOPPED, report delivered
Record: [DEVLOG](DEVLOG.md) #059. Owner-approved M7 design change (DECISIONS "Third-person spectator camera"); living first person unchanged; no new replication channel.
- **Baseline multiplayer (real 2-client, unmodified M7_WORKING):** C1 Opening and Taken Passed; teammate and spectator movement audio Passed; **FlashlightController teammate retention confirmed** (8/8; M6 repair process, not repaired); C2 in Expedition and two-player C3 Blocked (prompts not drivable on unfocused clients).
- **Implemented:** third-person `SpectatorView` (sphere-swept boom, eased follow, body visibility, spectator beam pitch), `Spectate.Ease/EaseAngle/Boom`, `Config/SpectatorView.Camera` (Distance 6, Height 2, PitchLimit 60°, Radius 0.4, HideDistance 1.2, rates 12/10/3; FOV default 70), +3 specs. Identity **62 / `2607:9c3a6157`** (uncommitted).
- **Tests:** 149/149 specs Passed (simulated, solo Play); Selene 0 warnings; StyLua clean. Real 2-client camera validation Passed for: framing, walk/sprint/crouch, wall backing, corridor and ServiceTunnel (0 clip frames), beam pitch, spectator audio, target death, departure, Results, reset and first-person restore, late Waiting joiner. Smoothness not judged (test windows ran at about 5 FPS).
- **M7_WORKING saved:** 411,829 B, `f87c3d07…0ef3`. Protected checkpoints unchanged.
- **Open:** owner eye review of the camera feel and tuning at full frame rate; switching between two live survivors (needs 3 players); C2/C3; FlashlightController repair decision; commit of the #059 source changes (not authorised in #059).
**#060 (2026-12-12):** owner reviewed the camera in a real 2-client session and approved it unchanged (distance, height, FOV, follow speed); committed as "feat: add third-person survivor spectating". Pre-commit checks: 149/149 specs (2-client server), Selene and StyLua clean; after death → Results → respawn both clients were back in standard first person with one camera writer per frame (no leftover spectator writes; window focus not controlled, about 20 FPS). The flicker the owner saw was attributed to the scripted test driver (two camera writers), an inference not separately confirmed by eye.
## #061 — Flashlight repair acceptance and M7 reconciliation (2026-12-12) — STOPPED at the reconciliation gate
Record: [DEVLOG](DEVLOG.md) #060, #061.
- **Provisional M6 acceptance candidate:** `places/UNSEALED_M6_REPAIR2_WORKING.rbxl` (read-only, `f21ee19d…0538`, 61 / `2562:03d15212`), accepted by the planning director as the repair candidate; **M6 is not formally accepted**, no M6_AFTER. Lineage: M6_WORKING (`b1a72034…`) → REPAIR (`bc6ab50`, movement audio) → REPAIR2 (`2c2dadb`, teammate flashlight). Earlier candidates and both repair branches/worktrees preserved.
- **M7 main:** `e7d6b04` (cherry-pick of `bc6ab50`), `257317d` (cherry-pick of `2c2dadb`). M7_WORKING saved: 411,961 B, `122f6128e3d10efb43945d42d85b7ac07a5a261f0ecc25bbd436cbe8d8e9daef`, 62 / `2607:88c16103`.
- **Checks:** 149/149 specs (real 2-client server), Selene 0, StyLua clean. Regression: teammate light on/off (living and spectating), spectator beam pitch 30° = survivor's, one light per head, respawn to standard first person, departing teammate not retained (1 departure, weak reference), server 0 errors.
- **Third-person spectator camera** approved by the owner unchanged (M6 keeps its historical first-person view). The first-person flicker explanation (two camera writers from the test driver) is plausible; not confirmed by eye.
- **Open validation:** teammate stream-out and re-entry (light not re-watched after stream-in; not tested); player departure with the fix checked once, in M7 only (not on REPAIR2); 3-4 players; C2 in Expedition and two-player C3.
- **M6 acceptance still open (owner, four conditions, listed above):** online view judged by eye, natural duration, three expeditions in a row on the final code, final acceptance. The online build is still the original M6: testing REPAIR2 online needs an upload authorisation.
**Next:** owner decides on the accessibility implementation phase (needs separate approval).

## #062 — M7-P2B Listener cue accessibility and latency fairness (2026-12-12) — STOPPED at the P2B review gate
Record: [DEVLOG](DEVLOG.md) #062; contract: [ARCHITECTURE](ARCHITECTURE.md) §3 "Listener audio" (Accessibility twin, Reaction windows). Sound-based detection is the Listener's mechanic, not a game-wide principle (DECISIONS).
- **Implemented (uncommitted):** `src/client/ListenerCueTwin.luau` (caption + non-directional edge glow, K/V toggles, both on by default, not saved), driven by new `CriticalCues.Showing`; `ListenerAudioController`, `Config/ListenerAudio.Twin`, +3 specs. No server, remote or timing change.
- **Tests:** 152/152 specs (solo), Selene 0, StyLua clean; twin behaviour, toggles, reset, death, Results clearing Passed (simulated, solo); teammate and spectator boundaries Passed (real 2-client, real Listener path). Latency at +0/100/200/300 ms server→client: telegraph window about 0.96/0.88/0.77/0.47 s, warning lead ≥ 2.6 s.
- **M7_WORKING saved:** 414,960 B, `fbf6b146…a31d`, 63 / `2648:5d6b6ff7`. Protected checkpoints unchanged.
- **Open:** owner review of wording, glow, defaults and the latency findings (a timing correction needs approval); symmetric-latency effect on escape not simulated; C2 in Expedition, two-player C3, streaming re-entry.
**Next:** owner P2B review.
