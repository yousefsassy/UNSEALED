# M7-P3 facility lighting rollout (#067): BEFORE captures
Option D state (M7_WORKING `a302dd81…a18c`), unmodified Play pixels. Solo Play, **QualityLevel Level08** (Edit and Client), viewport 1475×764, FOV 70, focused Studio at 60 FPS (except ST_A_noflash, MC/FE re-taken focused). Camera Scriptable via a client RenderStep binding; agent placed 3 studs *behind* the camera (Studio `ListenerTest` `MovePlayer`, HRP anchored); Listener parked at (0,-100,-180), or (-50,-100,-80) for vault views. Settle 3 s after each move (unfocused Studio needs longer). Evidence: simulated.

Not comparable with the #066/#066B captures (Automatic quality, unfocused): Level 8 renders much brighter.

| View | Camera → aim |
|---|---|
| FE_spawn | (4.04,-95.4,22.8) → (2.2,-95.2,-20) |
| FE_return | (0,-95.4,-40) → (0,-95,10) |
| MC_01 | (0,-95.4,-17.5) → (0,-95,-80) |
| MC_junction | (6,-95.4,-70.5) → (-10,-95,-92) |
| ST_A | (-58.2,-95.4,-111.5) → (-54.5,-95.85,-120.8) |
| ST_bend | (-57,-95.4,-114) → (-55,-95.5,-142) |
| ST_B | (-24,-95.4,-142) → (-58,-95.5,-140) |
| SA_01 | (0,-95.4,-103.5) → (0,-95,-148) |
| SA_terminal | (4,-95.4,-122) → (15,-95.5,-129) |
| VC_01 | (0,-95.4,-152.5) → (0,-95,-195) |
| VC_cell | (0,-95.4,-185.5) → (0,-96,-207) |

Vault states driven by `VaultTest` (Authorize, Trigger from (0,-97,-191.1), Take from (0,-97,-203)); opening captures at t≈2.2 s (emergency 2.0) and t≈7.5 s (haze 5.0). Lift departure not captured (Lever needs the vault Open; 5 s window).

**Defect found (pre-existing):** `ST_A_flash_NO_BEAM_defect` — the shadowed own flashlight lights nothing in ServiceTunnel leg A at Level 8, focused, 60 FPS. `..._diag_WallEastA_CastShadowOff`: turning off only `Shell.WallEastA.CastShadow` (client-side test) restores the beam. A test shadowed SpotLight at the same CFrame did light. Not changed.
