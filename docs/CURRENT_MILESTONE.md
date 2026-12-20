# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md) (M7), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Now
- **M7-P3 #069 closed (2026-12-17):** owner approved the technical integration of the PowerRoom kit, **not its final artistic quality**. Record: [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §15, [DEVLOG](DEVLOG.md) #069, DECISIONS (R1–R9, closeout).
- **#070 to #073 closed (2026-12-19):** material study, library, PowerRoom materials and composition are approved. Reports: [study](M7_P3_MATERIAL_STUDY.md), [library](M7_P3_MATERIAL_LIBRARY.md), [composition](M7_P3_COMPOSITION_073.md) §8. Detail: [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md).
- **Git:** `main`; #069 closed out in one local commit on top of `7b16e93` (origin/main `c84176b`). Not pushed; push and publish are not authorised.
- **Places:** `UNSEALED_M7_WORKING.rbxl` on disk: 430,444 B, `e6474e4d7a99781d1f8a809c9dd4716310b4fa01732ac29592430a4e3b041979` (#073 composition; byte copy of the read-only, approved `UNSEALED_M7_P3_COMPOSITION_APPROVED.rbxl`), 63 scripts `2648:0a806faf` (= repo; recipe [M7_HANDOFF](M7_HANDOFF.md) §2). Before the composition: `UNSEALED_M7_P3_COMPOSITION_BEFORE.rbxl` (`e1e44187…a874`). Read-only checkpoints: `UNSEALED_M7_P3_MATERIALS_INTEGRATED.rbxl` (#072D, `c1145203…3845`), `UNSEALED_M7_P3_KIT_INTEGRATED.rbxl` (`9d078a9a…17e9`, the #069 room without the #072 materials) and `UNSEALED_M7_P3_LIGHTING_APPROVED.rbxl` (416,572 B, `e3286b56…16c5`, the pre-kit graybox; or run `places/recovery/M7_PowerRoomKit_Patch.luau` with `REVERT = true`). Canonical M6: `UNSEALED_M6_AFTER.rbxl` (408,337 B, `f21ee19d…0538`).
- **Stale lock files:** `UNSEALED_M7_WORKING.rbxl.lock` (Studio has the file open) and `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` (dead PID).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`). A fresh `/context` measurement is pending.

## Active: #074 PowerRoom lighting, at the owner's artistic gate (2026-12-19)
Report, boards, tests and critique: [M7_P3_LIGHTING_074](M7_P3_LIGHTING_074.md). The candidate is built and saved as `places/UNSEALED_M7_P3_LIGHTING074_CANDIDATE.rbxl` (`d93013c5…0701`, read-only). **M7_WORKING is unchanged.** Nothing is committed, uploaded or pushed.
- **Owner decisions open:** 1. approve the candidate for M7_WORKING; 2. flashlight F1 (1.5 / 45 / 65); 3. Grade Contrast 0.05, which changes all six rooms; 4. upload two contact-shadow textures; 5. whether the smaller power-on jump needs a fix.
- **Next task after approval:** run `places/recovery/M7_PowerRoomLighting_Patch.luau` on M7_WORKING, save, fingerprint, checkpoint, then any approved extras one at a time.
- **Disk:** `docs/screenshots/M7_P3_lighting_074/raw/` is 1.2 GB of PNG. Keep it out of Git; commit the boards only.
- **Final PowerRoom artistic acceptance is pending #074.** Geometry, materials, detailing and storytelling are approved; no more modelling or composition work unless a genuine defect is found.
- **Still open from #073:** spectator camera contact with ceiling-level pieces while the watched player jumps (confirmed on a real second client); human spectator validation; weak flashlight at Level 8. Waypoint timeouts are explained (report §6).

## Art items from #069 (G2–G4 addressed by the approved #072 materials; G5, G6 and the flashlight item remain)
- **G2** band `#3B5242` dominates the room · **G3** JunctionBox body reads bright, clean and new · **G4** CorrodedMetal skids stay bright orange (R7 "selective dark rust" not achieved) · **G5** spectator camera inside the tunnel-door cage lamp at the 60° pitch limit (pre-existing, graybox lamp same place) · **G6** Conduit_Cab4 strip in spectator view over the switchgear. Also: Roblox renders flatter and brighter than the mockup; transformer paint paler at distance; Neon lenses glow while unpowered (as in the graybox). Detail: §15.3, §15.5. Sheets: `docs/screenshots/M7_P3_integration/SHEET_*.jpg`.
- **Flashlight vs quality level (engine limitation, no change made):** flashlight-only cabinet luma 0.58 at Level 8, 7.71 at Level 10, 30.14 at Level 21. Players on low graphics settings barely see it: owner decision. Evidence: `docs/screenshots/M7_P3_integration/flashlight_diag/`.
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
