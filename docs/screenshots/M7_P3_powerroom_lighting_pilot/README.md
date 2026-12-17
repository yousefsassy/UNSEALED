# M7-P3 PowerRoom lighting pilot captures (#066, 2026-12-12)
Baseline (A) and candidate (B, C) captures of the PowerRoom lighting pilot. True, unmodified pixels: no lift, grade or crop. Original UNSEALED captures only; no external reference images are stored here.

## Review first
- `SHEET_1_edit_A_B_C.jpg`: Edit mode, columns A / B / C, rows V1b doorway, V2 junction box, V3 breaker, V4 main machinery, V1 corridor entry (P1 `PR_01` camera). B was not captured at V2 and V1.
- `SHEET_2_play_A_vs_C.jpg`: Play mode, A against C: doorway flashlight off/on, doorway powered, breaker unpowered and powered.
- Full resolution, recommended for creative review:
  1. `play/C_V1b_unpowered_noflash.jpg` against `play/A_V1b_unpowered_noflash.jpg`: the first read of the room as a player enters it.
  2. `play/C_V1b_powered_noflash.jpg` against `play/A_V1b_powered_noflash.jpg`: the power-on change.
  3. `play/C_V3_unpowered_noflash.jpg` against `play/A_V3_unpowered_noflash.jpg`: the breaker at prompt distance.
  4. `play/C_V1b_unpowered_flash.jpg`: the flashlight still matters.
  5. `edit/C_V4_machinery.jpg`: the warm wash behind transformer 1, and the junction box pool.
  6. `edit/C_V5_tunnel_door.jpg`: the tunnel-door lamp's floor pool (exit cue).

## Conditions
- Source: `places/UNSEALED_M7_WORKING.rbxl` (local, PlaceId 0). A = the pre-pilot state (byte copy `UNSEALED_M7_P3A_BEFORE.rbxl`, `49e7d7d8…dc88`); C = the saved result (`c735213e…2f0b`).
- Desktop Studio, graphics quality **Automatic** (Edit and Play), viewport 1475×764, FOV 70. Edit captures use Studio's camera; small grid or gizmo lines in some corners are Studio artefacts.
- **Edit** (`edit/`): no player light, Studio values, unpowered. B and C were applied in the Edit session in turn; `pre-tune` and `rejected` files are intermediate states, kept for the record.
- **Play** (`play/`): one solo agent teleported by the Studio `ListenerTest` hook, camera set Scriptable by a client script (eye height y −95.4; the engine shifted the camera about 0.5 stud). Flashlight toggled by the character `Flashlight` attribute. Power restored for real: the panel prompt held, the circuit wired through the `ElectricalTask` remote using the Studio-only `ElectricalSolution` attribute, the breaker prompt held. Evidence type: simulated (hook placement, injected prompt input), not human play.
- A in Play was produced inside the same Play session by reverting the PowerRoom colours, the tube values and hiding the two new lamps on the server (test only, not saved). Live `TerminalLamp` colours differ from Edit because the runtime puzzle resets them.
- `C_V3_powered_noflash.jpg`: the Listener was hunting after the breaker noise, so its caption and edge glow are on screen. `C_V3_ready_panelUI.jpg` shows the junction panel UI still open after wiring (test driver).
- `play/*rejected*`: ReadyGlow tried at 1.2 / 8 and 1.0 / 6.5 (green wash on the west wall); the original 0.8 / 5 was kept.

## Cameras (position → aim)
| View | Camera | Aim |
|---|---|---|
| V1 corridor entry (P1 `PR_01`) | (−18, −95, −88) | (−60, −95, −85) |
| V1b doorway | (−35, −95, −84); Play −95.4 | (−62, −95.5, −89) |
| V2 junction box (P1 `PR_02`) | (−55, −95, −91) | (−68.9, −95.5, −91) |
| V3 breaker (new) | (−63.5, −95, −87); Play −95.4 | (−66.6, −96, −77.5) |
| V4 main machinery (new) | (−43, −94.5, −96) | (−60, −96, −80) |
| V5 tunnel door (new) | (−44, −95, −80) | (−57, −95.5, −106) |

## Diagnostics
`manifest.json`: near-black % (luma ≤ 10 / ≤ 20) and mean luma per file. Diagnostic only, never a pass/fail threshold (DECISIONS #054). Play files include the HUD debug line; `C_V3_powered` includes the Listener edge glow, which inflates its luma.
