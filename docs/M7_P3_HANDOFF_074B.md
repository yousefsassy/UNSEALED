# #074 handoff B: lighting candidate S6 found, not yet built or approved

**Done and superseded by [M7_P3_LIGHTING_074](M7_P3_LIGHTING_074.md) (same day): all five steps were run.**

Written 2026-12-19 when session 1 of #074 stopped for context. The #074 brief and its five decisions still apply (DECISIONS, "#074 authorised").

## Done
- **Preservation:** local commits `d4ebb17`, `9a3428b`, `26e74b2` (#070 to #073). Verified backup outside the repo on another disk: `D:/UNSEALED_Backups/2026-12-19_074_BEFORE` (Git bundle, every .rbxl, non-Git assets, `SHA256SUMS.txt`; restore tested). Read-only `places/UNSEALED_M7_P3_LIGHTING074_BEFORE.rbxl` = `e6474e4d…1979`. Not pushed.
- **M7_WORKING was not changed.** `UNSEALED_M7_P3_LIGHTING074_EXPERIMENT.rbxl` on disk still equals BEFORE: S6 lives only in scripts.
- **Baselines:** unpowered (`raw/off`) and powered (`raw/on`, `base`), 9 views, Levels 8 and 21, flashlight off and on.

## Findings (measured, solo Play, 1475x764, about 60 FPS)
1. **Three lighting tiers:** Levels 1-9 look alike, 10-12 are transitional, 13-21 match Level 21. Level 8 vs 21 is the real comparison; 12 is the only useful extra.
2. **Level 21 is crushed by `Lighting.Grade` Contrast 0.1**, which cuts about 12/255 from every dark pixel. Ambient alone renders black. Contrast 0 takes near-black in view B from 64 % to 2 %. Global, so test it first in the global phase.
3. **Third shadow light:** S3 against S1 shows almost no difference. Recommend against it.
4. **N tunnel at Level 8:** 16.7-16.8 luma in eight repeats. The bright #073 image used another camera. Streaming was not tested.
5. **Flashlight at Level 8 adds nothing at close range** (77 luma for all six settings). No setting clips to white at any level. `fl` had green (powered) lamps with the tube at 0.75.
6. The breaker noise brings the Listener, which kills a parked agent and resets the round: park it first.

## Candidate S6 (`places/recovery/M7_074_Variants.luau` has the exact values)
Tube 0.65 to 0.75; TubeSpillFill 0.35/20 to 0.7/22 and down 3.5 studs; new unshadowed T2 maintenance lamp 2.4/15/110 (cables read as silhouettes); PassageLamp becomes a spot 1.9/16/150; soft contact shadows. 8 of 8 lights, 2 of 2 shadows; facility 31 of 32.
- **Better:** ceiling, walls, T2 story, valve; JB-2 still leads. **Weak:** Level 8 gets flatter (view E 37 luma powered); the passage wall is a large amber plane; black wall on the passage's lamp side.
- **S6 was captured powered only.** Unpowered captures exist for S5, its near twin (`raw/r3`).

## Next, in order
1. **Rerun the flashlight shadow test.** `raw/fl2` was interrupted (60 of 96 shots, later ones unfocused): don't use it. Question: does the own light's shadow stop it working up close at Level 8? Compare brightness 0, current, shadow off, a light offset nearer the camera, and 1.5/52/66; judge by numbers. Leading options from `raw/fl`: F1 1.5/45/65 and F2 1.4/60/80. No config change made.
2. Global A/B, all six rooms (cameras: `M7_P3_facility_lighting/before/README.md`): Grade Contrast first, then Ambient, Exposure, EnvironmentSpecular, ShadowSoftness. Restore after.
3. Write S6 as a reversible Edit-mode patch and save it as a separate candidate place. Contact textures need the owner's approval to upload.
4. GPU/CPU and texture-memory samples (`H.measure`), waypoint timeouts, 2-client spectator and teammate flashlight, regression. **None of these has been run.**
5. Comparison boards, critique, then stop at the artistic gate.

## Working method
Harness `M7_074_LightingHarness.luau` plus `M7_074_grab.ps1` (viewport at X 11, Y 204): one batch, no image in the chat. **Context rule: judge by numbers first, at most one contact sheet of 1,000 px or less per decision, and check context before each batch.**
