# #075B Phase C handoff (2026-12-21, session 3): closed

**Closed 2026-12-21:** the owner completed the human playtest and accepted both rooms as built. Approved checkpoint `places/UNSEALED_M7_P3_CORRIDORS075B_APPROVED.rbxl` (same bytes as below). Remaining limits: [ROADMAP](ROADMAP.md) "#075B: accepted limits". Next: [M7_P3_HANDOFF_076](M7_P3_HANDOFF_076.md).

## State
- **M7_WORKING = final candidate** (`places/UNSEALED_M7_P3_CORRIDORS075B_CANDIDATE.rbxl`, read-only): 443,319 B, SHA-256 `65b8f88fb3dff756ac35e924cb901a0e7f49411ca140f9783d6507e41216158a`, 65 scripts `2730:11768ad2` (= repo, read from both files). Opened in Studio for the owner's playtest.
- **Owner (2026-12-21):** art direction approved as built, including the signs. **Waiting:** human playtest acceptance, then formal closure, an approved checkpoint and a local commit (no push, publish, upload or #076).
- Restore point: `UNSEALED_M7_P3_CORRIDORS075B_BEFORE.rbxl` (`b1826519`), or the patch with `REVERT = true`. Patch: `places/recovery/M7_Corridors075B_Patch.luau` (`34da45b2`).
- All read-only approved checkpoints match their recorded hashes (checked 2026-12-21).

## Column signs (session 3)
- **Readability fix:** grey atlas ink tinted darker on a shaded column. Now one invisible `ColumnSign` part per column with a `SurfaceGui` (LightInfluence 0.7, tint `fff2d9`), replacing four meshes. At Level 21 without flashlight POWER ROOM ink reads 54 against the graybox text's 52 (atlas meshes: nearly black); no glow at Level 8. Board: `BOARD_C_signs.jpg`.
- **Texture-memory defect found in closeout and fixed:** a GUI image is held uncompressed and whole, so pointing the ImageLabels at the 1024 atlas cost +5.1 MB. Fix (owner-authorised single upload): `L10_FieldAtlas_ColumnSigns.png`, 416x336, crops with 8 px borders, pixel-identical to the atlas, built by `mat_field.py -- --crops-only` (`gui_crops.json`), image `92869386357802` (private, owner, not for sale; uploaded pixels equal the file). Convention: [MATERIAL_STANDARD](MATERIAL_STANDARD.md) §1.

| GraphicsTexture, fresh Studio each, Play, Level 21, 7 views | MB |
|---|---|
| Previous candidate (atlas meshes on the columns) | 89.84 |
| Final candidate without the two signs | 90.08 |
| Signs on the full atlas | 95.20 |
| **Final (signs on the crop)** | **90.68** |

#075B total: the session-2 measurement (+5.25 MB, different views) plus 0.84 = **about +6.1 MB, within the 8 MB target**. Visual equivalence: column view at Levels 8 and 21, flashlight off and on, sign pixels within 1/255 of the atlas version. Revert, reapply and revert again identical (property fingerprint); only the four ImageLabels changed. Draw calls unchanged by the crop (session 3: 51 at MC_01, Listener away, target 65).

## Next
1. Owner's human playtest (checklist in the session reply and below).
2. On acceptance: DECISIONS line, read-only `UNSEALED_M7_P3_CORRIDORS075B_APPROVED.rbxl` (byte copy, hash), ROADMAP, CURRENT_MILESTONE to summary, DEVLOG closeout, local commit. No push, publish, upload or #076.

## Playtest checklist
1. Lift arrival: corridor reads as one facility (steam main, cable tray, cabinets, floor wear); no floating or flickering decals.
2. Corridor signs: FREIGHT ELEVATOR, POWER ROOM and VAULT CHAMBER stencils readable without the flashlight.
3. Junction: POWER ROOM column (left) and VAULT CHAMBER column (right) readable with flashlight off and on; arrows point the right way; no glow in the dark.
4. Junction details: open door leaf, cage lamp, cable tray turn, steam main elbow into the wall.
5. Lighting: tube 1 bright, tube 2 dead and hanging, tube 3 dimmer, cold far-end source; nothing pitch-black where you must walk.
6. Flashlight: walls, cabinets and signs respond; no hot spots; try the lowest graphics setting too.
7. Transitions: lift threshold, PowerRoom west door and the tunnel doorway: floors flush, no gaps or light leaks.
8. Tunnel: ribs, damp base, steam main and flanges, bend station gauges and valve, POWER ROOM and SECURITY ANTECHAMBER signs.
9. Navigation: walk and crouch both rooms end to end; no snagging on pipes, ribs or door leaf; jump beside the cable tray.
10. Listener: let it hunt you in the corridor and the tunnel; silhouette readable, nothing hides it unfairly.
11. Spectator camera (if a second player): no clipping into the new art.
12. Anything that looks broken, too bright or too dark: note the place and the graphics level.

## Passed in session 2 (do not repeat)
| Check | Result | Evidence |
|---|---|---|
| Reversible and idempotent | Revert equals the #075A state in nine services | Real engine, property fingerprint |
| Captures | Levels 8 and 21, flashlight off and on, 22 views | `raw/*_cand.png`, Play |
| Streaks, floor, corridor and tunnel signs, vault arrow, door leaf | Corrected, see `BOARD_C_corrections.jpg` | Play |
| Transitions | Lift, PowerRoom west door, tunnel doorway: floors flush, no gap | Play, brightened |
| Draw calls, Level 21 (before the sign fix) | MC_01 52, or 68 with the Listener in view (before: 13 and 29). Phase A's 23 plus the measured 39 = 62, target 65. ST_bend 38, target 50 | Interleaved A/B, focused |
| Triangles | ST_bend 5,548 (target 9,000); MC_01 +12,228, so 33.7k on the Phase A basis (37k) | Same run |
| Frame time | 16.7 ms both, CPU and GPU within noise | Same run |
| Texture memory | +5.25 MB facility-wide (97.59 to 102.84), new maps alone 3.5 MB; budget 8 | Fresh Studio process each |
| Player and Listener paths | 7 scripted walks without a stop; 6 paths identical with and without the art | Solo Play |
| Hunts | 2 corridor, 2 tunnel; silhouette readable with and without flashlight | Real Listener, scripted noise; `BOARD_C_hunt_silhouette.jpg` |
| Two clients, spectator | 0 clipped of 12,522 frames at 60 FPS, walking and jumping, both rooms | Real networked, scripted input; commit stayed above 6 GB (low 6.89) |

**Not done:** human walk or look, 3 to 4 players, mobile, the 156 specs (no code changed). **Note:** in a jump beside the cable tray the spectator briefly looks along the tray's cables (not clipped). `L1D_DampConcrete_Roughness` is uploaded but no longer used.

## Traps
- Two clients need about 7.4 GB of commit: start with 13.5 GB free. The owner approved closing M7_WORKING Studio and both Blender windows once, for this session.
- A Listener placed in the vault is visible from MC_01 and adds 16 draws and 29k triangles.
- After scripts set the quality level, close Studio and set `QualityLevel` and `SavedQualityLevel` to 0 in the two Roblox settings files (done).
