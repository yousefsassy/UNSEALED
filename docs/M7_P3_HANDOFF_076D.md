# #076D: camera regression solved, two-client test done (2026-12-22)

> **Closed 2026-12-23:** accepted by the owner as built; this candidate is `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl` and M7_WORKING. The text below describes the state before that.

**State:** the 85 camera poses are explained and the one real clip is fixed in the art. Candidate saved, open in the experiment place. M7_WORKING untouched; no script change, upload, commit, push or publish. Earlier results: [076C](M7_P3_HANDOFF_076C.md).

## 1. Candidate
| Item | Value |
|---|---|
| Place | `places/UNSEALED_M7_P3_LIFTSA076_EXPERIMENT.rbxl`, 455,387 B, `b9db07a2e6f58532567b83a91ddcf07ac37ef830f7738525cf8b08099dccf2f4` (before: `e255385d…`) |
| Patch | `places/recovery/M7_LiftSA076_Patch.luau`, 24911 B, `d3d75db98e93c81e…` |
| Counts (engine) | 160 of 165 parts (lift 86, antechamber 74), none collidable, touchable or queryable; 31 lights, 7 shadow casters; 0 test modules |
| Revert | 1,453 instances, every readable property, attributes and sources equal to the BEFORE bytes, except `TextBounds` on the vault placard (computed by Studio, not saved). Applying again gives the same hash. Nothing outside the two rooms differs |
| Scripts | 65, all equal to the repo (`2730:11768ad2`), read offline from the saved file |

## 2. The 85 camera poses
Reproduced exactly (85 of 61,200). `GetPartBoundsInRadius`, used by the old check and by `CameraOccluders.Settle`, tests **bounding boxes**, not shapes.
| Group | Poses | Verdict |
|---|---|---|
| Round pipe, conduit, mug: sphere in the empty corner of the box | 76 | Measurement artifact: the near plane touches nothing. The accepted Main Corridor pipe does the same (74 to 386 of 4,800 poses) |
| Steam elbow at the landing doorway, jump apex, body inside the elbow | 9 | Genuine clip (22 on a dense grid). In the replayed jumps it never occurred: the eased pivot peaks about 1.4 studs lower than the static check assumed |
Side effect found: when the pivot touched the old pipe's box, the camera was lowered abruptly (130 of 39,168 replayed frames, 30 without the pipe).

**Correction (art only):** the landing riser is sunk into the wall, 0.19 studs proud (the camera-safe depth), and its ceiling run raised 0.6 studs. Two parts fewer, same silhouette: `BOARD_steam_riser`.
| Check (simulated, real `CameraOccluders`) | BEFORE | Old | Corrected |
|---|---|---|---|
| Real clips, 61,200 poses | 0 | 9 | 0 |
| Pipe jumps, 39,168 frames: lowered / body hidden / steps over 1.2 / over 3 studs | 30 / 251 / 64 / 31 | 130 / 237 / 105 / 29 | 38 / 237 / 67 / 29 |
| Both rooms, 75,264 frames: real clips / steps over 1.2 / over 3 studs | 0 / 45 / 12 | not run with this version of the replay | 0 / 58 / 12 |
| Standing or jumping on lockers, crates, desk, booth walls: 12,096 poses, real clips | 0 | not run | 0 |

**Remaining, small:** 13 more steps of 1.2 to 1.8 studs, where the camera settles in front of the gate header, cable tray, shutter curtain or an elbow. That is the #075A rule working. At the static jump apex by the pipe more poses hide the body (936 against 385 of 13,440); the replayed jumps do not show it. The antechamber corner pipe adds a few steps and no clip; left as built.

## 3. Real client (solo Play)
- **Cage mesh:** real Shift+W sprint, 20 studs/s, 60 FPS, camera sweeping 22 degrees each way, Levels 21 and 8. Wires stay continuous, no crawling or dropout in the frames inspected (30 FPS video): `BOARD_cage_mesh_sprint`.
- **Lockers:** the real body stops at x -15.6; only their tops can be reached.

## 4. Two real clients: Passed (real networked, scripted input, Level 8)
Player1 alive, Player2 a late joiner spectating. Route: car, lever, gate, landing, riser (-4.6, -12.4), cabinet, both doorways, corridor, shutter, terminal, booth, lockers (and on top), tunnel door, corner pipe (-16, -146), return into the lift. Standing turns, walk, sprint, jumps, pitch to 35 degrees.
| Spectator focused, 60 FPS | BEFORE | Final |
|---|---|---|
| Frames / agent jumps | 7,344 / 54 | 7,022 / 54 |
| Camera in art | 0 | **0** |
| Camera steps over 1 / 2 / 4 studs, lift and antechamber | 41 / 13 / 2 | 41 / 11 / 5 |
| Same, whole route | 68 / 22 / 4 | 81 / 21 / 10 |
- All 8 final steps over 2.5 studs in the two rooms and their doorways were traced: 7 stop at existing walls, lintels or ceilings (colliders), one at the shutter threshold has no surface to name and BEFORE has it too. None comes from new art. Five of the ten over 4 studs are in the unchanged corridor or its junction doorway.
- An earlier final pass: 6,402 frames, 0 in art. Agent window focused instead (true 60 FPS movement, 38 jumps, every target reached): 449 spectator frames, 0 in art; that window was throttled, so its steps are not usable.
- Pictures: `BOARD_two_clients_spectator`. No new console error. Free commit never below 8.86 GB.
- **Limits:** the unfocused agent window runs at 5.5 FPS and adds steps to both columns, and some corridor legs ended early in both. A first BEFORE pass was discarded: the driver's jumps did not register.
- Memory: two starts from 13.1 GB were stopped by the guard; the first sample below the floor read 5.90 GB (guard then at 6.0, raised to 6.2). It passed from 16.3 GB after the owner closed two apps. The full test costs about 7.4 GB.

## 5. Environment
- M7_WORKING Studio and Blender are closed. M7_WORKING was compared with its checkpoint first (identical). Blender exited by itself before it was closed; its `quit.blend` matched the saved file. `UNSEALED_M7_WORKING.rbxl.lock` is stale (process ended).
- Playtest quality is Level 21.

## 6. Next
Owner's playtest at Level 21 and verdict. Promotion, commit and #077 need the owner's go-ahead.
