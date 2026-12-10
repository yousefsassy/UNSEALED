# M7-P1 baseline screenshots (#054, 2026-12-10)
Source: `UNSEALED_M7_WORKING.rbxl` (unchanged M6 candidate, SHA-256 `b1a72034…a247f7`), desktop Studio, Automatic quality, viewport 1920x1020 (Play) / Edit viewport.
- `M7P1_<ID>_<Room>_edit_unpowered_noflash.jpg` (15): Edit mode, fixed camera/look in `manifest.json`, with near-black % (luma <=10/<=20) and mean luma. Diagnostic only. PR_03, PR_03b and ST_01 are poor framings (pillar / outside the tunnel).
- `M7P1_play_*` (20; 35 images in total): Play mode, one solo test agent, **teleported** to the stated spot (server placement hook), camera aimed by a client render-step. Unpowered pairs `_noflash` / `_flash` (flashlight toggled by attribute). Camera transforms are the actual CurrentCamera values, listed in the #054 report (e.g. FE_01b (4.04,-95.41,22.81); MC_01 (0,-95.41,-17.5); PR_01 (-17.5,-95.41,-88.04); ST_02b (-58.18,-95.38,-111.54); SA_01 (0,-95.41,-103.5); VC_01 (0,-95.41,-152.5)).
- `FE_01_blockedByPost` frames are obstructed by Cage.Post; `FE_01b` is the usable view.
- Powered/vault states: `PR_junction_panel_ready`, `PR_01_powered`, `VC_02_door_authorized`, `VC_02_door_opening_hook` (door opened with the VaultTest hook; a real E hold did not open it), `VC_03_open_artifact`.
Evidence type: simulated/injected (hooks, teleport, injected key input), not natural play.

## Play capture transforms (CurrentCamera at capture; look = aim target)
| Capture | Camera | Aim |
|---|---|---|
| FE_01_blockedByPost (poor framing: Cage.Post) | (0.02,-95.41,23.01) | towards -Z |
| FE_01b | (4.04,-95.41,22.81) | look (-0.094,0.010,-0.996) |
| MC_01 | (0,-95.41,-17.5) | (0,-95,-80) |
| PR_01 (unpowered, powered) | (-17.50,-95.41,-88.04) | (-60,-95,-85) |
| PR_junction_panel_ready | (-66.6,-95.37,-84.5) | breaker; panel UI covers the centre |
| ST_02b | (-58.18,-95.38,-111.54) | look (0.366,-0.045,-0.929) |
| SA_01 | (0,-95.41,-103.5) | (0,-95,-148) |
| SA_terminal_panel | (10,-95.27,-127.5) | terminal; panel open |
| VC_01 | (0,-95.41,-152.5) | (0,-95,-195) |
| VC_02_door_authorized / _opening / VC_03_open | about (0,-95.5,-185.5) | (0,-93,-196) / (0,-96,-207) |
Caveats: `PR_01_powered...listener_visible` shows the Listener in the PowerRoom after the breaker noise. The Edit-mode shots show small gizmo/grid artefacts in a corner. Play captures have no near-black figures; the manifest covers the Edit set only.
