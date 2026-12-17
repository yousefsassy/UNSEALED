# M7 phase log (moved from CURRENT_MILESTONE, #HC01, 2026-12-17)

M7 phase notes #054 to #068B, then the short M4 to M6 closure notes, moved verbatim (only relative link paths adjusted). History, not instructions: "Next", "Open" and "STOPPED" lines describe their own date. Current state: [CURRENT_MILESTONE](../CURRENT_MILESTONE.md).

## M7-P3 Blender pilot — #068B refinement (2026-12-16, history; approved for integration in #069 as R1–R9)
Owner (#068B): direction and modular kit approved as a foundation; one bounded refinement pass authorised. Record: [DEVLOG](../DEVLOG.md) #068B; full report: [M7_P3_PROPOSAL](../M7_P3_PROPOSAL.md) §14 (decisions §14.8). #068 history: §13.
- **Preserved:** #068 kit, exports, scripts and mockup in `assets/blender/archive/kit_v1_068/` (45 files, `MANIFEST.sha256` verified). #068's open `PowerRoom_Mockup.blend` / `Kit_Pilot_Overview.blend` untouched; R2 files are new (`*_R2.blend`).
- **Done:** new `Kit_JunctionBox` housing (1,348 tris; place lamps, ammeter, Panel prompt and colliders unchanged); transformer repainted (`#68725F`) with selective CorrodedMetal wear (`#2F2A24`, skid and hardware); per-cabinet tints, lighter pier concrete, band proposal `#3B5242`; flange 752 → 236; pilaster → 0.16-deep pier with corbel (224); bracket 0.95 stand-off (184); `Kit_CableTray_Straight8`; plain pipe/conduit runs as native Cylinder Parts; NW pipe drop removed. Kit now 19 assets (14 used in the PowerRoom; pipe straight and elbow, conduit straight, elbow and box unused here).
- **Results (Blender, programmatic):** 131 → 92 MeshParts, 31,272 → 23,816 tris, 45 instances + 16 native Parts; all 19 asset gates and FBX re-imports Passed; camera clearance Passed for pilasters and junction box (≤ 0.196 from colliders); interpenetration 0 unintended; doorways clear; prompt sight lines 360/366 panel, 176/180 breaker; objective visibility no loss. Calibration reused (1.00 / 0.19). Untested: anything in Roblox.
- **Evidence:** `docs/screenshots/M7_P3_kit_refine/` (SHEET_previous_vs_refined, SHEET_conditions, OVERVIEW_neutral, HERO_* ×3); `PowerRoom_Mockup_R2.blend` open in a new Blender window (PID 16888).
- **Checkpoints:** all 27 `places/*.rbxl` hashes unchanged. No upload, place, `src/` or test change; nothing committed.
- **Next:** owner artistic approval and R1–R9 (§14.8); integration only with R9 authorisation.
- **Standing rules (owner, #068):** Blender only; no upload, Studio integration, gameplay code, commit or push without separate authorisation. Headless Blender is the production path. After each meaningful batch, open the .blend in a visible Blender window. The two UNSEALED concept images (`references/robloxgameimgref/Artistic direction/UNSEALED_concept_{asset_families,powerroom_environment}.webp`) are shape and material targets, never exposure targets.
- **Place safety:** `places/UNSEALED_M7_P3_LIGHTING_APPROVED.rbxl` (read-only) and `UNSEALED_M7_WORKING.rbxl` are both 416,572 B, `e3286b56…16c5`. Studio has no place open. The measurement dump came from the read-only checkpoint, which was not changed.

**Asset inventory** (17 FBX, 32 meshes; all gates passed: watertight, normals, 1 material and 1 UV map per mesh, transforms applied, bounds, FBX re-import ±0.02)
| Family (.blend) | Asset: tris (§6 budget / build gate) | Mockup instances |
|---|---|---|
| Switchgear | Switchgear 1,576 (1,200 / 1,800); BreakerSurround 164 (– / 300) | 4; 1 |
| Transformer | Transformer 2,432 (2,000 / 2,600), 6 × 3.54 × 7.1, one mesh for T1 and T2 (yaw −90) | 2 |
| Pipe | Straight 60 (48 / 100), Elbow90 284 (200 / 320), FlangeJoint 752 (150 / 760), Bracket 400 (150 / 400) | 10, 1, 5, 3 |
| Cabletray | Tray Straight 280 (150 / 600), Bend90 1,096 (– / 1,100), Hanger 212, WallBracket 140; Conduit Straight 112, Elbow90 136, Box 320 | 15, 1, 5, 3; 13, 0, 0 |
| Lamp | Cage 580 (440 / 600), Fluorescent 296 (212 / 500) | 4, 2 |
| Pilaster | Pilaster_16 492 (60 / 700) | 6 |
Mockup totals: 75 instances, **131 MeshParts, 31,272 tris**, 30 unique meshes, 6 Part-level band parts, 28 graybox parts hidden (kept as colliders). §6 pilot targets: 60–90 MeshParts, ≤ 15k tris.

**Files and scripts** (run from the repo root; `blender` = `"C:/Program Files/Blender Foundation/Blender 5.3/blender.exe"`; commands also in assets/README "Environment kit")
- `assets/blender/scripts/kit_lib.py` (PALETTE, Builder, UVs at 4 studs per UV unit, validation, FBX, render helpers) · `kit_build.py -- <family> [--no-render]` (build, gate, export, views; FAMILIES holds the build gates) · `kit_sheet.py` · `kit_overview.py` · `kit_mockup.py` (graybox from the dump, kit placement, light conversion, calibration fit, checks, saves the mockup, about 40 s) · `kit_mockup_post.py` (labels, sheet; deletes the raw `frames/*.npy`).
- Sources: `assets/blender/kit/Kit_{Switchgear,Transformer,Pipe,Cabletray,Lamp,Pilaster}.blend`, `Kit_Pilot_Overview.blend`, `PowerRoom_Mockup.blend`. Data: `powerroom_measured.json` (79 parts, 8 lights, 2 prompts, Lighting), `stats_<family>.json`, `mockup_report.json`. Exports: `assets/export/kit/Kit_<Asset>.fbx`. Images: `docs/screenshots/M7_P3_kit_pilot/` (`SHEET_*.jpg`, `views/`, `mockup/SHEET_mockup_D_graybox_kit.jpg`, `mockup/MOCKUP_<view>_<state>.jpg`).
- Open windows: `PowerRoom_Mockup.blend` (PID 2232) and `Kit_Pilot_Overview.blend` (PID 9344). The owner's own unsaved Blender session is untouched.

**Mockup calibration** (kit_mockup.py; Blender (x, y, z) = Roblox (−X, Z, Y), yaw = rot_z)
- Lights converted from Roblox: energy 2·B·R² W, spot size = Angle, cutoff = Range, shadows as in Roblox, the tube as a 0.4 × 8 area light, world = Ambient `#4C525E`. Unpowered, no flashlight. Fitted to the Option D captures (means plus ten lit regions, after sRGB and the Grade): **light scale 1.00, ambient 0.19**. Graybox CorrodedMetal uses a mottled rust albedo (`CORRODED`, not fitted).
- Mean luma D / graybox / kit: V1b 6.2 / 6.8 / 6.8 · V2 19.1 / 21.1 / 18.9 · V3 26.6 / 30.7 / 16.0 · V4 11.9 / 13.1 / 13.1. Residuals: TaskLamp cone shape (V2 wall above the panel 11.3 vs 24.6; floor pool 44.5 vs 33.4). Not modelled: Roblox tone mapper, Atmosphere, Bloom, material textures. Cameras V1b (−35,−95.4,−84)→(−62,−95.5,−89), V2 (−55,−95.4,−91)→(−68.9,−95.5,−91), V3 (−63.5,−95.4,−87)→(−66.6,−96,−77.5), V4 (−43,−94.5,−96)→(−60,−96,−80); vertical FOV 70; 1475×764.

**Placement issues (open)**
1. The 6 pilasters (1.15 deep) sit in walkable space without colliders (about 20 cells each); players and the spectator boom would pass through them (R2).
2. The NW pipe drop and floor flange at (−69.1, −100..−88.9, −104.4) sit in the walkable corner, 0.96 deep (R3).
3. The kept Ø0.6 graybox wall pipe (z −105.4, y −86.4) runs through both N pilasters (R4).
4. Collider against visual: T1's collider is 0.23 larger on each long side and 0.9 taller than the kit; T2's kit is 1.1 above its 6-tall collider; switchgear canopies and eyes 0.43 above theirs (R8).
5. Accepted workarounds to confirm: 5 stretched tray segments (×1.0375 ×3, ×0.7125), cabinet conduits ×1.755, pipes ×0.9 / ×0.775; no tray T-piece (the branch butts into the main tray's side); the TaskLamp cage hangs 0.3 below its light; the tunnel-door lamp hangs above the door head as in the graybox.
6. Passed: doorways clear; prompt sight lines 362/366 and 174/180 (lost cells inside pilasters); no loss of objective visibility in any view.

**Outstanding decisions (§13.9):** R1 artistic approval or revisions · R2 pilasters: colliders, shallow (~0.3) or removed · R3 NW pipe drop: collider, move or remove · R4 Ø0.6 pipe vs N pilasters: Ø0.6 kit variant, notch or no N pilasters · R5 over-budget assets: keep switchgear, transformer and cage lamp (recommended); lighter flange (~150–250, saves ~2.5–3k, recommended); restate or rebuild to the §6 budgets for pilaster, tray and bracket · R6 totals of 131 MeshParts and 31k tris: accept or reduce instances · R7 transformer Body material, painted Metal or CorrodedMetal, and the band colour and visibility · R8 colliders at integration (shrink T1, raise T2, or keep) · R9 separate authorisation for upload, integration and in-engine measurement.

**Remaining artistic refinements (only as the owner directs in R1)**
- The transformers lose the graybox's rust accent (V3 30.7 → 16.0) and the room reads uniformly olive. The concept's transformers are pale grey-green with red-brown bushings.
- The painted band `#3E4A41` is nearly invisible at gameplay exposure; the concept shows a clear dark green band.
- Kit materials are Blender previews (noise); the Roblox built-in material look and the UV scale are unconfirmed until Studio.
- No powered-state or flashlight mockup frames yet; the concept's wall-mounted lamps-on-conduit read is only partly matched (cage lamps on rods, trays and walls).

**Next (#068B, after the owner answers R1–R9):** apply the chosen revisions in `kit_build.py` / `kit_mockup.py`, rebuild only the affected families, rerun `kit_mockup.py` + `kit_mockup_post.py`, rerun only the checks the changes touch, reopen the mockup in a visible Blender window, then stop at the next review gate.

## M7-P3 facility lighting rollout (#067, 2026-12-16) — approved by the owner in #068 (F1–F3)
- **Owner (#067):** D1 Option D approved; D2 TubeSpillFill static; P2 concrete palette is the facility base; P3 keep work-lamp shadow; P4 keep tunnel-door lamp; P5 document only; Q6 flashlight unchanged; Q13 Level 8 captures plus low-quality spot checks; WallEastA CastShadow workaround authorised if clean (DECISIONS 2026-12-16).
- **Done:** five rooms relit, shells to the P2 palette, three new non-shadow lamps (ST LampBend, SA TerminalLamp, FE CageLamp), `ServiceTunnel.Shell.WallEastA.CastShadow` false (restores the flashlight, no measurable leakage). Exact values: [M7_P3_PROPOSAL](../M7_P3_PROPOSAL.md) §12.2. PowerRoom unchanged. Budget 30 lights / 7 shadows (limit 32 / 8).
- **Saved:** `places/UNSEALED_M7_WORKING.rbxl` 416,572 B, `e3286b56…16c5`; 63 scripts `2648:0a806faf` (= repo); quality Automatic. Option D kept read-only as `UNSEALED_M7_P3D_CANDIDATE.rbxl` (`a302dd81…a18c`, now in places/README). All protected hashes re-verified unchanged.
- **Tests (simulated, solo Play, Level 8):** vault Locked/Authorized/Opening/Open/Taken and lift departure amber + restore Passed; fingerprint vs P3D: geometry, props, global Lighting, PowerRoom identical; perf GPU 1.9–2.4 ms / CPU 1.9–2.2 ms per frame, new lights within noise. Not run: specs/Selene/StyLua (no source change), 2-client, Listener regression, human look. `MC_01_flash` AFTER not captured.
- **Evidence:** `docs/screenshots/M7_P3_facility_lighting/` (`after/`, `SHEET_*.jpg`).
- **State left:** Studio has `UNSEALED_M7_P3D_CANDIDATE.rbxl` open (read-only; its save-on-close was refused by the read-only flag, hash unchanged). Close it with Don't Save. Studio reports the Assistant plugin changed version (restart advised).
- **Next:** owner visual approval (proposal §12.6: F1–F3). Nothing committed.

## M7-P3 PowerRoom lighting, Option D (#066B, 2026-12-15) — approved by the owner in #067
- **Owner (#066B):** C accepted as an intermediate improvement only, not the facility-wide standard; build D on C for architectural readability (DECISIONS 2026-12-15). Q1–Q5, Q11, Q12 as in #066.
- **Baseline verified:** M7_WORKING was 415,514 B `c735213e…2f0b` (= #066). C preserved as read-only `places/UNSEALED_M7_P3C_CANDIDATE.rbxl` (byte copy). M6_AFTER, M7_BEFORE, M7_P3A_BEFORE unchanged.
- **Done:** cause found (no light faced a wall; walls lit only by Ambient; `#40464A` ≈ 5 % linear reflectance; Atmosphere not a factor; global settings tested in Edit, restored, not changed); D implemented: tube Angle 180 / Range 36, TaskLamp Angle 110, new non-shadow `Lights.TubeSpillFill` 0.35 / 20 `#9FB3BF`. Exact list: proposal §11.2.
- **Tests:** power transition and prompts Passed (simulated, real prompts and remote); saved file fingerprint-equal to C minus the three deltas (`fa56832a`, 748 entries); budgets 27 / 7 (room 7 / 2); FPS D 59.8 / C 60.0 (frame cap). Not run: specs, Selene, StyLua (no source change), multiplayer, Listener regression.
- **Files:** M7_WORKING saved 415,637 B `a302dd81…a18c`; captures and sheet `docs/screenshots/M7_P3_powerroom_lighting_D/`; docs M7_P3_PROPOSAL §11, DECISIONS, ROADMAP, DEVLOG #066B, places/README, this file. Nothing committed.
- **Next:** owner visual approval of D and decisions D1, D2, Q6, Q13 (proposal §11.6) and P2–P5 (§10.9); other rooms only on separate approval.

## M7-P3 PowerRoom lighting pilot (#066, 2026-12-12, history)
Record: [DEVLOG](../DEVLOG.md) #066; proposal §10. C implemented and saved (415,514 B `c735213e…2f0b`, now also `UNSEALED_M7_P3C_CANDIDATE.rbxl`); pre-pilot copy `UNSEALED_M7_P3A_BEFORE.rbxl` (`49e7d7d8…dc88`). Superseded by the #066B section above.

## M7 P2 closed (#063, 2026-12-12, history)
Record: [DEVLOG](../DEVLOG.md) #062, #063. P2 **implementation** is complete; this is not M6 or M7 acceptance. The M7 sections below are history; where their "Open" lines differ, this section wins.
- **Implemented:** correctness repairs (movement audio, teammate flashlight connections), third-person spectator camera (owner approved, #060), Listener caption and edge-glow cues with K/V toggles, including the caption moving above the open junction-box panel (planning director and owner approved).
- **Passed:** 152/152 specs (re-run after the placement fix); caption clear of the junction panel at 1280×720; C2 non-participant refusal in Expedition; C3 two-player breaker competition; teammate engine stream-out and re-entry (flashlight and footsteps).
- **Outstanding:** reduced motion seen on screen (code only); human E hold at the vault door; live multi-target spectator switching (3 players); 4-player test; realistic bidirectional latency and jitter (P5).
- **Documented limitations:** 300 ms telegraph margin neither confirmed fair nor unfair; viewports under 720 px high are untested.
- **M7_WORKING:** 415,081 B, `49e7d7d8…dc88`, 63 / `2648:0a806faf`. Protected checkpoints unchanged.
- **Owner decisions pending:** none from P2 (M6 accepted in #065).
- **Next:** superseded by the P3 section above.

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
Record: [DEVLOG](../DEVLOG.md) #059. Owner-approved M7 design change (DECISIONS "Third-person spectator camera"); living first person unchanged; no new replication channel.
- **Baseline multiplayer (real 2-client, unmodified M7_WORKING):** C1 Opening and Taken Passed; teammate and spectator movement audio Passed; **FlashlightController teammate retention confirmed** (8/8; M6 repair process, not repaired); C2 in Expedition and two-player C3 Blocked (prompts not drivable on unfocused clients).
- **Implemented:** third-person `SpectatorView` (sphere-swept boom, eased follow, body visibility, spectator beam pitch), `Spectate.Ease/EaseAngle/Boom`, `Config/SpectatorView.Camera` (Distance 6, Height 2, PitchLimit 60°, Radius 0.4, HideDistance 1.2, rates 12/10/3; FOV default 70), +3 specs. Identity **62 / `2607:9c3a6157`** (uncommitted).
- **Tests:** 149/149 specs Passed (simulated, solo Play); Selene 0 warnings; StyLua clean. Real 2-client camera validation Passed for: framing, walk/sprint/crouch, wall backing, corridor and ServiceTunnel (0 clip frames), beam pitch, spectator audio, target death, departure, Results, reset and first-person restore, late Waiting joiner. Smoothness not judged (test windows ran at about 5 FPS).
- **M7_WORKING saved:** 411,829 B, `f87c3d07…0ef3`. Protected checkpoints unchanged.
- **Open:** owner eye review of the camera feel and tuning at full frame rate; switching between two live survivors (needs 3 players); C2/C3; FlashlightController repair decision; commit of the #059 source changes (not authorised in #059).
**#060 (2026-12-12):** owner reviewed the camera in a real 2-client session and approved it unchanged (distance, height, FOV, follow speed); committed as "feat: add third-person survivor spectating". Pre-commit checks: 149/149 specs (2-client server), Selene and StyLua clean; after death → Results → respawn both clients were back in standard first person with one camera writer per frame (no leftover spectator writes; window focus not controlled, about 20 FPS). The flicker the owner saw was attributed to the scripted test driver (two camera writers), an inference not separately confirmed by eye.
## #061 — Flashlight repair acceptance and M7 reconciliation (2026-12-12) — STOPPED at the reconciliation gate
Record: [DEVLOG](../DEVLOG.md) #060, #061.
- **Provisional M6 acceptance candidate:** `places/UNSEALED_M6_REPAIR2_WORKING.rbxl` (read-only, `f21ee19d…0538`, 61 / `2562:03d15212`), accepted by the planning director as the repair candidate; **M6 is not formally accepted**, no M6_AFTER. Lineage: M6_WORKING (`b1a72034…`) → REPAIR (`bc6ab50`, movement audio) → REPAIR2 (`2c2dadb`, teammate flashlight). Earlier candidates and both repair branches/worktrees preserved.
- **M7 main:** `e7d6b04` (cherry-pick of `bc6ab50`), `257317d` (cherry-pick of `2c2dadb`). M7_WORKING saved: 411,961 B, `122f6128e3d10efb43945d42d85b7ac07a5a261f0ecc25bbd436cbe8d8e9daef`, 62 / `2607:88c16103`.
- **Checks:** 149/149 specs (real 2-client server), Selene 0, StyLua clean. Regression: teammate light on/off (living and spectating), spectator beam pitch 30° = survivor's, one light per head, respawn to standard first person, departing teammate not retained (1 departure, weak reference), server 0 errors.
- **Third-person spectator camera** approved by the owner unchanged (M6 keeps its historical first-person view). The first-person flicker explanation (two camera writers from the test driver) is plausible; not confirmed by eye.
- **Open validation:** teammate stream-out and re-entry (light not re-watched after stream-in; not tested); player departure with the fix checked once, in M7 only (not on REPAIR2); 3-4 players; C2 in Expedition and two-player C3.
- **M6 acceptance still open (owner, four conditions, listed above):** online view judged by eye, natural duration, three expeditions in a row on the final code, final acceptance. The online build is still the original M6: testing REPAIR2 online needs an upload authorisation.
**Next:** owner decides on the accessibility implementation phase (needs separate approval).

## #062 — M7-P2B Listener cue accessibility and latency fairness (2026-12-12) — STOPPED at the P2B review gate
Record: [DEVLOG](../DEVLOG.md) #062; contract: [ARCHITECTURE](../ARCHITECTURE.md) §3 "Listener audio" (Accessibility twin, Reaction windows). Sound-based detection is the Listener's mechanic, not a game-wide principle (DECISIONS).
- **Implemented (uncommitted):** `src/client/ListenerCueTwin.luau` (caption + non-directional edge glow, K/V toggles, both on by default, not saved), driven by new `CriticalCues.Showing`; `ListenerAudioController`, `Config/ListenerAudio.Twin`, +3 specs. No server, remote or timing change.
- **Tests:** 152/152 specs (solo), Selene 0, StyLua clean; twin behaviour, toggles, reset, death, Results clearing Passed (simulated, solo); teammate and spectator boundaries Passed (real 2-client, real Listener path). Latency at +0/100/200/300 ms server→client: telegraph window about 0.96/0.88/0.77/0.47 s, warning lead ≥ 2.6 s.
- **M7_WORKING saved:** 414,960 B, `fbf6b146…a31d`, 63 / `2648:5d6b6ff7`. Protected checkpoints unchanged.
- **Open:** owner review of wording, glow, defaults and the latency findings (a timing correction needs approval); symmetric-latency effect on escape not simulated; C2 in Expedition, two-player C3, streaming re-entry.
**Next:** owner P2B review.

## M5 The Listener: Done (2026-12-09, owner accepted)
Consolidated record: `docs/DEVLOG.md`, M5 entry. Contract: `docs/ARCHITECTURE.md` §3 "Listener" and "Listener audio". Per-phase working notes: `docs/archive/M5_PHASE_LOG.md`.
- Acceptance: all four ROADMAP M5 criteria satisfied (qualifications in `docs/ROADMAP.md`). Owner passed the five-point manual listening check and accepted the visual and general gameplay quality.
- Checkpoint: `places/UNSEALED_M5_AFTER.rbxl` (canonical, read-only; see `places/README.md`). Next milestone starts from a copy of it.
- Tests at closure: 100/100 specs Passed (simulated, #037; no `src/` change since), Selene, StyLua and `rojo build` re-run in #038.
- Deferred, not started: M7 backlog, MVP backlog and the deployment prerequisite (`docs/ROADMAP.md`, "M7 backlog from M5").

## M4 Vault and artifacts: Done (2026-12-08, owner approved)
Details: `docs/DEVLOG.md`, M4 entry. Open from M4: late-join sync (Untested, M7), 4-player (M7), mobile (MVP), M4 recovery patch never run from a clean checkpoint, M7 visual backlog (ROADMAP), M2/M3 owner visual reviews. Artifact effects unimplemented.

## M6 Extraction and round loop: Done (2026-12-12, owner accepted REPAIR2, #065)
Consolidated record: [DEVLOG](../DEVLOG.md), M6 entry (closure) and #065. Decisions: the M6 entries in [DECISIONS](../DECISIONS.md). Per-phase notes: [archive/M6_PHASE_LOG](M6_PHASE_LOG.md).
- **Accepted build:** REPAIR2, 61 / `2562:03d15212` (frozen M6 + `bc6ab50` + `2c2dadb`), private test place version 10 (#064). Owner reports a completed human playtest; no record, timings or logs supplied, so none are claimed.
- **Duration:** about one minute at a natural pace (owner report). The 5–8 min target is deferred to future content; the expedition is not padded.
- **Checkpoint:** `places/UNSEALED_M6_AFTER.rbxl` (canonical, read-only), byte copy of `UNSEALED_M6_REPAIR2_WORKING.rbxl`, 408,337 B, `f21ee19d…0538`. Earlier candidates, both repair branches and worktrees kept. M6 keeps first-person spectating; third person is M7.
