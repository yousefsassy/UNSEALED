# M7-P3 PowerRoom lighting, Option D (#066B, 2026-12-15)
C (#066, accepted by the owner as an intermediate improvement) against D (built on C). True, unmodified Play pixels: no lift, grade or crop. The sheet only tiles and downscales them.

## Review first
- `SHEET_C_vs_D_play.jpg`: six rows, C left, D right: doorway flashlight off, main machinery, junction box, breaker, powered doorway, doorway flashlight on.
- Full resolution, recommended:
  1. `play/D_V1b_unpowered_noflash.jpg` against `play/C_V1b_unpowered_noflash.jpg`: the room's size read from the doorway.
  2. `play/D_V4_machinery_unpowered_noflash.jpg`: walls, ceiling line and corners behind the transformers.
  3. `play/D_V1b_powered_noflash.jpg` against `play/D_V1b_unpowered_noflash.jpg`: the power-on change in D.

## Conditions
- Source: `places/UNSEALED_M7_WORKING.rbxl` opened locally (PlaceId 0). C and D in one Play session: the three D deltas were switched on the server between captures (test only). The saved file holds D; C is the read-only `places/UNSEALED_M7_P3C_CANDIDATE.rbxl`.
- Desktop Studio window maximized; viewport 1475×764 (same as #066); graphics quality **Automatic** (Q13 still open); FOV 70; camera Scriptable, set every frame by a client RenderStep binding.
- Agent placed by the Studio `ListenerTest` hook (`MovePlayer`, HumanoidRootPart anchored while capturing); Listener parked in the VaultChamber before each capture. Flashlight toggled by the character `Flashlight` attribute.
- Power restored for real: panel prompt, five `Patch` calls through the `ElectricalTask` remote (Studio-only `ElectricalSolution`), breaker prompt held. Evidence type: simulated (hook placement, injected prompt input), not human play.
- `C_V1b_powered` shows the Listener cue twin (`ListenerCueUI` was enabled after the breaker noise); no caption is visible in the frames.
- Play captures include the HUD debug line (bottom left).

## Cameras (position → aim, Play eye height −95.4)
| View | Camera | Aim |
|---|---|---|
| V1b doorway | (−35, −95.4, −84) | (−62, −95.5, −89) |
| V4 main machinery | (−43, −94.5, −96) | (−60, −96, −80) |
| V2 junction box | (−55, −95.4, −91) | (−68.9, −95.5, −91) |
| V3 breaker | (−63.5, −95.4, −87) | (−66.6, −96, −77.5) |

## Diagnostics
`manifest.json`: near-black % (luma ≤ 10 / ≤ 20) and mean luma per file. Diagnostic only, never an acceptance criterion.
