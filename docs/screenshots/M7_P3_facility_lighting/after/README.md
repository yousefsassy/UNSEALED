# M7-P3 facility lighting rollout (#067): AFTER captures
Final #067 lighting (saved M7_WORKING `e3286b56…16c5`), unmodified Play pixels except the crop. Solo Play, **QualityLevel Level08** (Client; Edit restored to Automatic before the save), FOV 70, focused Studio at 60 FPS, 3 s settle after each move. Same cameras and agent placement as `../before/README.md`. Evidence: simulated.

**Viewport:** Studio's viewport became 1914×764 after the Studio update. Each frame is the centre 1475×764 crop: same height and vertical FOV, so the crop reproduces the BEFORE framing exactly.

Not comparable with the #066/#066B captures (Automatic quality, unfocused).

| File | Notes |
|---|---|
| FE_spawn, FE_return, MC_01, MC_junction, ST_A, ST_bend, ST_B, SA_01, SA_terminal, VC_01_locked (all `_noflash`) | one-to-one with BEFORE |
| ST_A_flash, SA_01_flash, VC_01_locked_flash | own flashlight on |
| VC_01_authorized, VC_01_opening_t2, VC_01_opening_t9, VC_cell_open, VC_cell_taken | vault states via `VaultTest`; the second opening frame landed at t≈8.5 s (BEFORE: t≈7.5 s) |
| FE_depart_pre, FE_depart_amber | camera (2,-95.4,20.5) → (-1,-92,-2), agent at the lever (hidden locally), `RoundTest Lever`; amber frame at the end of the 5 s countdown |
| diag_ST_A_{flash,noflash}_WallEastA_shadow{On,Off} | WallEastA A/B, taken with the first bend-lamp value (0.7 / 14) |
| LOWQ_L01_MC_junction, LOWQ_L01_ST_bend | Level 1 spot checks (the Listener is in the tunnel in the second) |

Missing vs BEFORE: `MC_01_flash`. Sheets: `../SHEET_*.jpg`.
