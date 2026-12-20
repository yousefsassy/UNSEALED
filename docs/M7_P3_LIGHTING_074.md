# #074 PowerRoom lighting: candidate and review

2026-12-19. **At the artistic gate: not approved, not in M7_WORKING.** Brief: DECISIONS "#074 authorised". Starting point and cameras: [M7_P3_HANDOFF_074](M7_P3_HANDOFF_074.md).

## 1. What to look at
- Boards in `docs/screenshots/M7_P3_lighting_074/`: `BOARD_074_unpowered.jpg`, `BOARD_074_powered.jpg`, `BOARD_074_flashlight.jpg`, `BOARD_074_global.jpg`.
- Place: `places/UNSEALED_M7_P3_LIGHTING074_CANDIDATE.rbxl`. Patch: `places/recovery/M7_PowerRoomLighting_Patch.luau` (`REVERT = true` restores #073 exactly).

## 2. The candidate (PowerRoom only)
| Light | #073 | Candidate |
|---|---|---|
| `CeilingTubeDim` | 0.65 | 0.75 (code still raises it to 1.4 at power-on) |
| `TubeSpillFill` | 0.35 / 20, y -87 | 0.7 / 22, y -90.5 |
| `PassageLamp` | Point 0.8 / 12 | Spot 1.9 / 16 / 150° aimed at the valve |
| `T2MaintenanceLamp` (new) | none | Spot 2.4 / 15 / 110°, no shadow, on pilaster N-51 |

Room 8 of 8 lights, 2 of 2 shadows; facility 31 of 32 and 7 of 8. TaskLamp, SwitchgearWorkLamp, TunnelDoorLamp and ReadyGlow are unchanged.

**Contact shadows are not in the candidate.** They need two small alpha textures uploaded. The boards show them as runtime images in the "+ contact" column.

**Defect fixed while building:** experiment S6 hung the new lamp about 1 stud off its pilaster (the bounding box is deeper than the real face) and left out the mounting stub. The candidate sits flush, checked by a ray cast on the mesh. Light change at most 0.6 luma.

## 3. Results
Solo Play, 1475x764. Luma is 0 to 255.

| Level 21, unpowered, flashlight off | Mean luma #073 → candidate | Near-black % |
|---|---|---|
| B room | 6.5 → 13.5 | 76 → 49 |
| D T2 | 8.1 → 19.7 | 66 → 28 |
| E back | 9.5 → 20.0 | 58 → 31 |
| F valve | 7.8 → 23.0 | 62 → 30 |
| I ceiling | 8.2 → 15.8 | 76 → 50 |

- **Nothing clips** to white in any view, level or power state.
- **Cost:** none measurable. 16.7 ms frames; CPU 2.5 to 2.8 ms and GPU 1.6 to 2.6 ms medians for #073, candidate and full set alike (3 views, 2 levels, flashlight on, interleaved). Texture memory not measured: the candidate adds no texture.

### Flashlight
- **The shadow is not why it fails up close at Level 8.** At 4.5 studs the beam adds 0.0 luma with shadows on, off, or with the light at the eye; wider cones add at most 1.0. At Level 21 the same beam adds 34.
- **Cause (inferred):** at low levels light is too coarse to show near its own origin. Moving the light 2 to 4 studs behind the eye helps, but a wall behind the player would block it.
- **F1 (1.5 / 45 / 65) is the recommended config change:** larger, softer spot, no clipping. F2 (1.4 / 60 / 80) is brighter and flattens more.
- A dim point fill (0.4 / 10) does fix Level 8 at close range (29 → 47), but it doubles the whole frame at Level 21 (17 → 32). Not recommended: it removes the dark around the beam.
- `Config/Flashlight.luau` is unchanged.

### Global Lighting (all six rooms, experiment only)
- **Grade Contrast is the only setting that helps.** 0.1 → 0.05 cuts near-black at Level 21 (MainCorridor 61 → 44 %, antechamber 42 → 25 %) while the darkest tones stay at 0 to 4.
- Contrast 0 lifts every black to 4 to 10 and starts to look milky.
- Lower Ambient or Exposure makes the crushing worse. EnvironmentSpecular 0.5 moves the mean by at most 0.4; ShadowSoftness 0.5 does nothing visible.

## 4. Critique
- **Better:** the room reads as a room at Level 21 (ceiling, walls, T2 story, valve) and JB-2 still leads.
- **Power-on feels smaller.** Powered is 1.31 times the unpowered brightness in view B, against 1.78 before (T2 view 1.16 against 1.47). A stronger power-on was an owner goal in #066B. Fix if wanted: tube back to 0.65, or a brighter tube after power-on (code config).
- **Passage:** the amber wall is a large plain plane and competes with the valve; the lamp side stays black.
- **Level 8** gets flatter (E mean 29, 37 powered).
- **Contact shadows** are subtle: they barely change the numbers. Judge them on the board.

## 5. Tests
| Test | Result | Evidence |
|---|---|---|
| Patch: idempotent, exact revert, other five rooms unchanged | Passed (run before the lamp was moved flush; the final lamp was rebuilt with the same code and new numbers) | engine fingerprint |
| Scripts in the candidate = repo | Passed, 63 `2648:0a806faf` | engine |
| Unit specs | Passed, 152 of 152 | engine, 2-client server |
| JB-2 puzzle, breaker, tube to 1.4 | Passed, twice | real engine, scripted input |
| Teammate flashlight seen by a second client | Passed at Levels 8 and 21 | real networked, 2 clients |
| Spectator camera and the new lamp, standing and jumping | Passed, never closer than 0.25 studs (lamp then 1 stud further out; the flush position is re-checked offline only) | real networked, 2 clients |
| Round end, vault, extraction, Listener hunt | Not run (no source change) | |
| 3 to 4 players, human playtest | Not run | |

## 6. Carried-forward items
1. **Waypoint timeouts: explained, not a defect.** The character stops 0.70 to 0.91 studs short of a target and `MoveToFinished` is true, so a script waiting for a tighter distance times out. It stops at (-66.3, -82.8), the spot #073 reported. With a 1-stud tolerance every walk passed, with and without the composition and the panel. The #073 script itself is gone, so this is inferred.
2. **Spectator camera while jumping: confirmed on a real second client.** It touches BeamMain, T2 and its cables, the tunnel-door lamp and the valve.
3. **New: it also touches pilaster N-51 while standing** (bounding box; the real face is about 1 stud further back, so real contact is unproven) and the passage cage lamp. Both existed before #074.
4. Level 8 against 21: the beam limit above. Human spectator validation: still open.

## 7. Method notes
- **Focus is not needed for stills.** At 6 FPS unfocused, captures match a 6 s settle to 0.03 luma. It is still needed for timings and prompts.
- The game's controller rewrites the flashlight rig after every render step: an offset test must move an attachment (the harness now does). `raw/fl2` is invalid; use `raw/fl3` and `raw/fl4`.
- Streaming cannot skew these captures: the client holds every part of all six rooms.
