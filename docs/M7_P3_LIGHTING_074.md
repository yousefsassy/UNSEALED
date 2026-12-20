# #074 PowerRoom lighting: candidate and review

2026-12-19. **Approved on 2026-12-20 and integrated into M7_WORKING with changes: read §8 for the final state.** §1 to §7 describe the earlier candidate. Brief: DECISIONS "#074 authorised". Starting point and cameras: [M7_P3_HANDOFF_074](M7_P3_HANDOFF_074.md).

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

## 8. Final integration (2026-12-20), at the final PowerRoom acceptance gate

Boards: `BOARD_074_FINAL_power.jpg`, `BOARD_074_FINAL_flashlight.jpg`, `BOARD_074_FINAL_rooms.jpg`.

### What is in M7_WORKING
| Setting | #073 | Candidate (§2) | Final | Where |
|---|---|---|---|---|
| `CeilingTubeDim`, unpowered | 0.65 | 0.75 | **0.65** | patch |
| `CeilingTubeDim`, powered | 1.4 | 1.4 | **2.2** | `Config/ElectricalTask.luau` `TubeBrightness` |
| `Lighting.Grade` Contrast | 0.1 | 0.1 | **0.05** | patch |
| Flashlight | 1.8 / 45 / 50 | same | **1.5 / 45 / 65** | `Config/Flashlight.luau` |

`TubeSpillFill`, `PassageLamp` and the flush `T2MaintenanceLamp` are as in §2. Lights: room 8 of 8 and 2 of 2 shadows, facility 31 of 32 and 7 of 8. Contact shadows are deferred; their code was removed from the patch and stays at commit `196e8b1`.

### Power restoration
Lowering the tube to 0.65 was not enough: at 1.4 the jump was still only 1.31 times in view B. 1.8 gave 1.46 and 2.2 gave 1.60, with no clipping, so 2.2 was chosen. Numbers below are from the final config after a real power-on.

| View (flashlight off) | Level 21 off → on | Level 8 off → on |
|---|---|---|
| B room | 16.6 → 25.9 (×1.56) | 27.3 → 45.0 (×1.65) |
| D T2 | 23.4 → 30.3 (×1.30) | 33.5 → 48.4 (×1.45) |
| E back | 23.4 → 34.7 (×1.48) | 31.9 → 49.2 (×1.54) |
| F valve (passage) | 26.7 → 28.8 (×1.08) | 21.7 → 30.0 (×1.38) |
| H breaker | 29.5 → 41.0 (×1.39) | 40.9 → 62.5 (×1.53) |
| I ceiling | 19.6 → 23.8 (×1.21) | 31.2 → 45.2 (×1.45) |

- **Unpowered navigation kept:** at Level 21 every view is at least as bright as the candidate (B 13.5 → 16.6, D 19.7 → 23.4, F 23.0 → 26.7, I 15.8 → 19.6).
- **Limits:** the passage barely changes at Level 21, because the tube does not reach it. Level 8 gets flatter when powered.
- **Seen on the board:** after power-on, the green breaker lamp throws a soft green patch on the side wall at Level 21. It comes from `ReadyGlow`, which #074 did not change.

### Flashlight and the other rooms
- F1 is a larger, softer spot at Level 21 with no clipping. At Level 8 and 4.5 studs it still adds almost nothing (34.4 → 34.6; at Level 21 28.9 → 34.2). That is an observed rendering issue; the engine cause in §3 is inferred, not proven.
- All five other rooms keep their colours and focal points at Contrast 0.05, and at Level 21 their darkest tones stay at 0. Near-black at Level 21: MainCorridor 61 → 44 %, SecurityAntechamber 41 → 25 %.

### Tests
| Test | Result | Evidence |
|---|---|---|
| Final patch: idempotent, exact revert (including the flush lamp), other rooms unchanged, Contrast the only Lighting change | Passed | engine fingerprint of every instance |
| Unit specs with the final config | Passed, 152 of 152 | engine, solo |
| JB-2 puzzle and breaker: one dropout, tube 0.65 → 2.2, one breaker noise | Passed | real engine, scripted input |
| Own flashlight: request, server attribute, light on with 1.5 / 45 / 65 and shadow | Passed | real engine, solo |
| Round reset by death: tube 0.65, lamps red, breaker enabled, vault locked, flashlight off and usable again | Passed | real engine, solo |
| Selene; StyLua on the three changed files | Passed | terminal |
| Saved file: 63 scripts equal to the repo one by one (`2648:086e6feb`) | Passed | read from the .rbxl itself |
| Teammate light, F1 values, both directions: on, no shadow, toggle-off seen | Passed | real networked, 2 clients, scripted input |
| Spectator after a death: the watched beam has the F1 values and follows the agent's pitch and yaw within 2 degrees | Passed | real networked, 2 clients, scripted input |
| Grade contrast 0.05 and unpowered tube 0.65 reach the clients | Passed (read on one client) | real networked, 2 clients |
| Frame, CPU and GPU cost of the final config, powered, flashlight on | Passed: no measurable cost (numbers below) | real engine, solo, Studio in front throughout |
| Vault, extraction, Listener hunt; 3 to 4 players; human playtest | Not run | |

### Focused performance (2026-12-20)
Solo Play, 1475x764, room powered through the real puzzle and breaker. 4 s samples, two passes, 12 of 12 valid (frame median 16.60 to 16.66 ms, no focus loss). Ranges are the two pass medians, in ms.

| View | Level 21 CPU / GPU | Level 8 CPU / GPU |
|---|---|---|
| B room | 3.21–3.26 / 2.29–2.36 | 3.33–4.27 / 1.63–1.69 |
| E back | 3.16–4.01 / 1.81–2.26 | 3.34–4.29 / 1.68–1.76 |
| A passage | 3.43–4.26 / 2.19–3.84 | 3.37–3.50 / 1.50–1.51 |

- **CPU is above the §3 reference (2.5 to 2.8 ms), but the lighting is not the cause.** An interleaved control in the same session gave 3.30 to 3.34 ms with the final values and 3.31 to 3.35 ms with #073 values (GPU 1.80 to 2.70 against 1.76 to 2.68; B room Level 21 and E back Level 8, 10 samples). Other programs were using the CPU at the time (15 to 25 % total load), the likely reason for the offset.
- The control set the tube, Grade contrast, flashlight, `TubeSpillFill` and T2 lamp to #073 values. `PassageLamp` stayed as built.
- One GPU sample is high (A passage, Level 21, pass 1: 3.84); pass 2 gave 2.19.

### Carried forward, not fixed
- **Spectator camera clipping is confirmed and open:** while the watched player jumps, it touches BeamMain, T2 and its cables, the valve and the existing lamps (§6).
- Level 8 flashlight at close range (observed; engine cause inferred); human spectator validation.

### Files
M7_WORKING: 431,088 B, SHA-256 `2da570ddd137f6a5a7f601b29b252ba26e471aa35866d87417cb47729a0b90a1`. Read-only copy: `places/UNSEALED_M7_P3_LIGHTING074_INTEGRATED.rbxl`. To undo: run the patch with `REVERT = true`, and restore the two config values above.
