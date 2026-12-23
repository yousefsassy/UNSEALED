# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md) (M7), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Now
- **M7-P3 #069 closed (2026-12-17):** owner approved the technical integration of the PowerRoom kit, **not its final artistic quality**. Record: [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §15, [DEVLOG](DEVLOG.md) #069, DECISIONS (R1–R9, closeout).
- **#070 to #073 closed (2026-12-19):** material study, library, PowerRoom materials and composition are approved. Reports: [study](M7_P3_MATERIAL_STUDY.md), [library](M7_P3_MATERIAL_LIBRARY.md), [composition](M7_P3_COMPOSITION_073.md) §8. Detail: [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md).
- **Git:** the #075B and #076 closeouts are committed locally. Not pushed; push and publish are not authorised.
- **Backups (D:, verified):** `D:/UNSEALED_Backups/2026-12-19_074_BEFORE`, `2026-12-20_074_PRE_INTEGRATION`, `2026-12-20_074_INTEGRATED`, `2026-12-20_074_CLOSEOUT` and `2026-12-20_075A_CLOSEOUT`, `2026-12-21_075B_CLOSEOUT` and `2026-12-23_076_CLOSEOUT` (the newest: Git bundle, every place file, `SHA256SUMS.txt`).
- **Places:** `UNSEALED_M7_WORKING.rbxl` = the approved #076 place: 455,387 B, `b9db07a2e6f58532567b83a91ddcf07ac37ef830f7738525cf8b08099dccf2f4`, 65 scripts `2730:11768ad2` (= repo; same bytes as `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`). Before #076: `UNSEALED_M7_P3_CORRIDORS075B_APPROVED.rbxl` (`65b8f88fb3dff756ac35e924cb901a0e7f49411ca140f9783d6507e41216158a`, 443,319 B). Before #075B: `b1826519b13df97b4f794a08557d696d50d81fc9686943cebd9dd8c7ce384315`, 433,446 B (#074 art plus the #075A scripts; same bytes as `UNSEALED_M7_P3_CAMERA075A_APPROVED.rbxl`), 65 scripts `2730:11768ad2` (= repo; recipe [M7_HANDOFF](M7_HANDOFF.md) §2). Before #075A: the read-only `UNSEALED_M7_P3_POWERROOM_APPROVED.rbxl` (`2da570dd…90a1`, 63 scripts `2648:086e6feb`). Before #074: `UNSEALED_M7_P3_LIGHTING074_BEFORE.rbxl` (`e6474e4d…1979`). Before the composition: `UNSEALED_M7_P3_COMPOSITION_BEFORE.rbxl` (`e1e44187…a874`). Read-only checkpoints: `UNSEALED_M7_P3_MATERIALS_INTEGRATED.rbxl` (#072D, `c1145203…3845`), `UNSEALED_M7_P3_KIT_INTEGRATED.rbxl` (`9d078a9a…17e9`, the #069 room without the #072 materials) and `UNSEALED_M7_P3_LIGHTING_APPROVED.rbxl` (416,572 B, `e3286b56…16c5`, the pre-kit graybox; or run `places/recovery/M7_PowerRoomKit_Patch.luau` with `REVERT = true`). Canonical M6: `UNSEALED_M6_AFTER.rbxl` (408,337 B, `f21ee19d…0538`).
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`). A fresh `/context` measurement is pending.

## Done: #076 Freight Elevator and Security Antechamber closed (2026-12-23)
The owner accepted both rooms as built (2026-12-22, #077A). Record: [DEVLOG](DEVLOG.md) #076 closeout, DECISIONS, [M7_P3_HANDOFF_076D](M7_P3_HANDOFF_076D.md) (camera, two clients), [076C](M7_P3_HANDOFF_076C.md) (performance, prompts, departure, Listener).
- **Approved checkpoint:** `places/UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl` (read-only, 455,387 B, `b9db07a2e6f58532567b83a91ddcf07ac37ef830f7738525cf8b08099dccf2f4`, 65 scripts `2730:11768ad2`), same bytes as M7_WORKING.
- **Remaining limits:** 3 to 4 players, mobile and unit specs Untested (no code changed).
- **Uploads done, never repeat:** 25 meshes (`assets/blender/kit/upload_inventory_076B.json`).

## Done: #075B Main Corridor and Service Tunnel closed (2026-12-21)
The owner completed a human playtest and accepted both rooms as built, with no further artistic changes. Record: [DEVLOG](DEVLOG.md) #075B closeout, DECISIONS, [M7_P3_HANDOFF_075B_C](M7_P3_HANDOFF_075B_C.md) (results and evidence).
- **Approved checkpoint:** `places/UNSEALED_M7_P3_CORRIDORS075B_APPROVED.rbxl` (read-only, 443,319 B, `65b8f88fb3dff756ac35e924cb901a0e7f49411ca140f9783d6507e41216158a`, 65 scripts `2730:11768ad2`).
- **Texture memory:** GraphicsTexture 90.68 MB final (Studio only; see ROADMAP "#075B: accepted limits"); #075B about +6.1 MB of the 8 MB target.
- **Remaining limits:** [ROADMAP](ROADMAP.md) "#075B: accepted limits", for M7-P5 or the MVP.
- **Uploads done, never repeat:** 8 images, 21 meshes (`assets/blender/kit/upload_inventory_075B.json`).

## Done: #075A spectator camera repair closed (2026-12-20)
The owner's spectator playtest was satisfactory and the owner accepted the camera as built: no further tuning, pilaster meshes unchanged. Record: [DEVLOG](DEVLOG.md) #075A and its closeout, DECISIONS. Design: [ARCHITECTURE](ARCHITECTURE.md) §3. Rules for new art: ARCHITECTURE §7 "Camera convention for environment art".
- **Approved checkpoint:** `places/UNSEALED_M7_P3_CAMERA075A_APPROVED.rbxl` (read-only, 433,446 B, `b1826519b13df97b4f794a08557d696d50d81fc9686943cebd9dd8c7ce384315`, 65 scripts `2730:11768ad2`).
- **Remaining limits:** [ROADMAP](ROADMAP.md) "Spectator camera: accepted limits", for M7-P5 or later.

## Done: #074 PowerRoom pilot closed (2026-12-20)
The owner passed the human playtest and gave final artistic acceptance of the PowerRoom pilot. Record: [DEVLOG](DEVLOG.md) #074 closeout, DECISIONS, [M7_P3_LIGHTING_074](M7_P3_LIGHTING_074.md) §8.
- **Approved checkpoint:** `places/UNSEALED_M7_P3_POWERROOM_APPROVED.rbxl` (read-only, 431,088 B, `2da570ddd137f6a5a7f601b29b252ba26e471aa35866d87417cb47729a0b90a1`).
- **Open technical items** (also in [ROADMAP](ROADMAP.md), "M7 technical repairs from P3"): Level 8 close-up flashlight (observed, cause inferred); validation limits below.
- **Disk:** `docs/screenshots/M7_P3_lighting_074/raw/` (1.3 GB) is ignored by Git and not backed up.

## Art items from #069 (G2–G4 addressed by the approved #072 materials; G5, G6 and the flashlight item remain)
- **G2** band `#3B5242` dominates the room · **G3** JunctionBox body reads bright, clean and new · **G4** CorrodedMetal skids stay bright orange (R7 "selective dark rust" not achieved) · **G5** spectator camera inside the tunnel-door cage lamp at the 60° pitch limit (pre-existing, graybox lamp same place) · **G6** Conduit_Cab4 strip in spectator view over the switchgear. Also: Roblox renders flatter and brighter than the mockup; transformer paint paler at distance; Neon lenses glow while unpowered (as in the graybox). Detail: §15.3, §15.5. Sheets: `docs/screenshots/M7_P3_integration/SHEET_*.jpg`.
- **Flashlight vs quality level (observed; engine cause inferred, no change made):** flashlight-only cabinet luma 0.58 at Level 8, 7.71 at Level 10, 30.14 at Level 21. Players on low graphics settings barely see it: owner decision. Evidence: `docs/screenshots/M7_P3_integration/flashlight_diag/`.
- **Graybox observation (not kit):** ServiceTunnel floor visible beneath `WallNorth_1` from inside the N doorway.

## #069 validation limits
- No human look or playtest of the integrated room; no 3–4 player test; first load on a cold asset cache not measured; mobile deferred.
- Gameplay checks were real engine with hook-driven input (Listener noise, pathfinding walk, round reset; power-on, vault and artifact from the interrupted session's log), not human play.
- Full-size spectator captures are reproduced on a solo client at camera positions validated on a real 2-player client; the real 2-player capture is small (954×305). Camera clearance in engine uses bounding boxes (Box fidelity); per-triangle clearance comes from the Blender check (§14.5).
- Flashlight captures at Level 21 only. Performance A/B at 1475×764 (the original baseline was 2115×1124; same-session A/B used instead).
- Specs, Selene and StyLua not run (no source change).

## Standing rules and references
- **Standing rules (owner, #068):** no upload, Studio integration, gameplay code, commit or push without separate authorisation. Headless Blender is the production path; after each meaningful batch, open the .blend in a visible Blender window.
- **Concept images** (`references/robloxgameimgref/Artistic direction/UNSEALED_concept_{asset_families,powerroom_environment}.webp`): shape and material targets, never exposure targets.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is ~16.7 ms); playtest clients lock the mouse; `open_application("Roblox Studio")` starts a second, empty Studio. Capture helpers: `places/recovery/M7_KitCaptureHelpers.luau`.
- **Detail:** [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md) "#068B"; [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §14–15; [assets/README](../assets/README.md) "Environment kit".

## Other open M7 items
- **Untested or Manual:** 3–4 players (needs approval), live spectator switching between two survivors (3 players), human E hold at the vault door, reduced motion seen on screen, realistic two-way latency and jitter (P5), viewports under 720 px high.
- **Owner reviews pending:** M2 and M3 visuals. The 300 ms telegraph margin is neither confirmed fair nor unfair.
- **Never run:** the M4 recovery patch from a clean checkpoint.
- **Phases (approved guidance, #054):** P1 baseline, P2 correctness and accessibility (implemented), P3 environment art and lighting, P4 audio, P5 final validation. Blender kit scope grows only with approval after the PowerRoom pilot; built-in materials by default; near-black % is diagnostic, never a gate.
- **Backlog:** [ROADMAP](ROADMAP.md).
