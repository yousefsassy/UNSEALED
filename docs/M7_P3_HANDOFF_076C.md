# #076C: final candidate at the owner's review gate, one real-client test open (2026-12-22)

**State:** art finished and validated in the isolated experiment place, ready for the owner's human playtest. **Open: the real two-client spectator test** (not enough free memory, section 4). M7_WORKING untouched; no commit, push or publish.

## 1. Candidate
| Item | Value |
|---|---|
| Place | `places/UNSEALED_M7_P3_LIFTSA076_EXPERIMENT.rbxl`, 455,476 B, `e255385def2a1312a059c6ae361f6201fbfd80b166fe744baee826823a667d62` |
| Test modules | Both removed (`M076_Patch`, `M076_Harness`); no Rojo session lock |
| Scripts | 65 embedded = repo (`2730:11768ad2`), checked offline in the saved file |
| Patch | `places/recovery/M7_LiftSA076_Patch.luau`, 24,802 B. Run its text in Edit, or as a ModuleScript clone (attribute `Revert` = true reverts) |
| Counts (engine) | 162 of 165 parts (lift 88, antechamber 74), none collidable, touchable or queryable; facility 1,057 parts, 31 lights, 7 shadow casters |
| Revert | Fingerprint equals M7_WORKING exactly (1,460 items, 65 scripts). Outside the two rooms the applied candidate equals M7_WORKING too (1,283 items). Applying twice gives the same result |
| Checkpoints | M7_WORKING, 076_BEFORE, M6_AFTER and the five APPROVED places: hashes unchanged |
| Meshes | 25 uploaded (`assets/blender/kit/upload_inventory_076B.json`), nothing uploaded in this session |

## 2. Changed in this session (antechamber only)
Cause of the Level 8 defect: at Level 8 painted steel is lit far harder than at Level 21. With 25 % less room light the booth was still the brightest object, so the paint was corrected and **the room tube stays at 6**.
- Booth `#74818B` to `#465159`; lockers `#66766F` family to `#46524C` family; door frame, shutter box and guides `#66727C` to `#4C5761`.
- Console `#6B7168` to `#50564E`, desk `#59645F` to `#48524D`, terminal lamp 2.4 to 3: warm lamp and green CRT hold.
- Checkpoint tube 2 to 1.2: the shutter passage walls were hot at Level 8 (mean luma 59 against 26 BEFORE).

## 3. Results
| Check | Result | Evidence |
|---|---|---|
| Spectator camera | 61,200 camera positions: mean boom within 0.03 studs of BEFORE in all six room and stance cases. Camera in art: 85 (0.14 %; BEFORE 0), 73 of them jumping, mostly at the apex beside the steam pipes (y -89.7, as in the accepted corridors), a few at the terminal conduit | Simulated, static positions, using the real `CameraOccluders` |
| Prompts | Lever 8 and terminal 5 positions: `PromptShown` identical to BEFORE. The 96 to 98 % figure is ordinary occlusion | Solo Play, real prompts |
| Departure | All five lift lights and the lenses to amber, brightness exactly x1.25; Results; every value back to the original before the next expedition | Solo Play, real vault, artifact and server checks; lever through `RoundTest` |
| Listener | Five antechamber goals reached, 0 path failures. Hunt from 29 studs, two strikes, agent dead, Results. Safe zone true in the car and at the sill, false in the antechamber | Solo Play, injected noise |
| Silhouette | Clearer than BEFORE in five of six matched pairs; about equal head-on against the dark vault door at Level 21 without a flashlight | Captures |
| Cage mesh | Lines continuous at about 6, 17 and 30 studs, steady frame-to-frame change | Camera path of a real (slow, 4 studs/s) walk replayed at 60 Hz spacing, Level 21 |
| Performance | Level 21, focused, interleaved: CPU median +0.04 / +0.01 ms, GPU +0.19 / -0.08 ms (lift / antechamber). 61 FPS (capped) at Levels 21 and 8. Draw calls 53 to 81 and 23 to 39 | Same Play session |
| Texture memory | GraphicsTexture 90.75 MB, BEFORE 91.01 MB; mesh memory +0.08 MB | Fresh Studio each, seven views, Level 21 |
| Console | No new error. `rbxassetid://203785492` also fails in BEFORE | |

## 4. Open and limits
- **Two real clients: not run.** Rule: about 13.5 GB of free commit at the start, 6 GB floor. Free was 9.1 GB with both Studios open, 12.7 GB with only M7_WORKING open. Needs the owner to close the M7_WORKING Studio and Blender, or to approve closing them. Test sprint, jump at the lift doorway (-4.6, -13) and tunnel door (-17, -145), booth, lockers, cage.
- Not run: sprint-speed mesh shimmer, 3 to 4 players (P5), mobile (MVP), the unit specs (no code changed).
- **Studio quality:** the playtest quality now stands at Level 21, set by script; Studio does not go back to Automatic that way. For Level 8, change it in Studio settings.
- Level 8 has no real shadows, so the antechamber is flatter and brighter there than at Level 21 (booth view 47 against 28 luma).

## 5. Boards (`docs/screenshots/M7_P3_liftsa_076C/`)
`BOARD_level21`, `BOARD_level8`, `BOARD_level8_fix` (BEFORE, previous, final), `BOARD_departure`, `BOARD_listener`, `BOARD_cage_mesh_motion` ("base" = BEFORE, "mock" = final). The Listener board predates the checkpoint tube, console and desk changes. Raw captures are in `raw/`, ignored by Git, not deleted.
Capture trap: at Level 8 never alternate BEFORE and final; shoot each variant as one group, or the light grid mixes them.

## 6. Next
Owner playtest and verdict, then the two-client test. Promotion into M7_WORKING, commit and #077 each need the owner's go-ahead.
