# #074 handoff C: PowerRoom closeout (all steps done 2026-12-20; historical)

Written 2026-12-20, when the session stopped for context. Full record: [M7_P3_LIGHTING_074](M7_P3_LIGHTING_074.md) §8.

## Owner's instructions (2026-12-20, still in force)
- **Accepted:** the final PowerRoom artistic direction, with powered tube 2.2, flashlight F1 (1.5 / 45 / 65) and global Grade contrast 0.05. No further artistic change; do not reopen material, modelling, composition or lighting decisions.
- Finish the two technical checks when the PC is free. Do not interrupt the owner's gaming; keep the 6 GB commit-memory stop line.
- Do not start #075, push or publish without further approval.

## State on disk
- `places/UNSEALED_M7_WORKING.rbxl` = read-only `UNSEALED_M7_P3_LIGHTING074_INTEGRATED.rbxl`: 431,088 B, SHA-256 `2da570ddd137f6a5a7f601b29b252ba26e471aa35866d87417cb47729a0b90a1`, 63 scripts `2648:086e6feb` (= repo). **Opened for testing since, never saved.**
- Git: `main` at `196e8b1`, 6 ahead of origin. The integration (2 configs, patch, docs, 3 `BOARD_074_FINAL_*.jpg`) is **uncommitted**.
- Backups, verified 2026-12-20: `D:/UNSEALED_Backups/2026-12-19_074_BEFORE`, `2026-12-20_074_PRE_INTEGRATION`, `2026-12-20_074_INTEGRATED` (place, boards, uncommitted diff; the diff predates this file).

## Check 1: two real clients, F1 values: PASSED (real networked, scripted input)
| Item | Result |
|---|---|
| Memory | 9.8 GB commit free with server and 2 clients up (17 GB before) |
| Own light on request: on, 1.5 / 45 / 65, shadow | Passed |
| Teammate light seen by the other client, both directions: on, 1.5 / 45 / 65, no shadow | Passed |
| Both clients get contrast 0.05 and unpowered tube 0.65 | Passed (read on one client) |
| Toggle-off seen by the teammate | Passed: on, off, on |
| Spectator: after one player dies, the watched beam is on, has F1 values and follows the agent's pitch and yaw | Passed: pitch -35, 0 and 35 and yaw 40, 90 and -160 degrees matched within 2 degrees; own light off; camera 5.5 to 6.6 studs from the head |

No regression found.

## Check 2: focused performance: PASSED (2026-12-20, real engine, solo)
12 of 12 samples valid, no regression: final and #073 values cost the same in one session. Numbers: LIGHTING_074 §8. Place hash unchanged, quality level back to Automatic. The plan was:

Solo Play, Studio in front for about 2 minutes, **only when the owner is away or agrees**: it was in use at the last look. Load `places/recovery/M7_074_LightingHarness.luau` on the Client, then `H.measure` B_room, E_back and A_passage at Levels 8 and 21, flashlight on, powered, twice each. Discard any run whose frame median is not about 16.7 ms. Reference (§3): CPU 2.5 to 2.8 ms, GPU 1.6 to 2.6 ms. Set `settings().Rendering.QualityLevel` back to Automatic.

## Then, in order
1. ~~Report results and any genuine regression.~~ Done.
2. **Owner's human playtest.** Suggest: enter unpowered without and with the flashlight, solve JB-2, pull the breaker and watch the power-on, leave by both doors; at Level 21 and once at Level 8.
3. Copy the validated place to read-only `places/UNSEALED_M7_P3_POWERROOM_APPROVED.rbxl`; record its hash in `places/README.md`.
4. Docs: after the playtest, close #074 in CURRENT_MILESTONE, ROADMAP and DEVLOG. Already done on 2026-12-20: the DECISIONS acceptance, the test table and the two items below.
   - **Level 8 flashlight:** an observed rendering issue (4.5 studs: 34.4 → 34.6 luma; at Level 21 28.9 → 34.2). The engine cause is **inferred**, not proven. Reword "engine limit" in CURRENT_MILESTONE and §8.
   - **Spectator clipping:** its own technical repair item in ROADMAP. Confirmed on a real second client: while the watched player jumps, the camera touches BeamMain, T2 and its cables, the valve, the tunnel-door lamp and the passage lamp. Not fixed. `SpectatorView.luau` sweeps with `RespectCanCollide = true`, so non-colliding kit and composition parts are ignored.
5. Commit the integration and docs locally. Not pushed. Raw captures stay ignored (`docs/screenshots/M7_P3_lighting_074/raw/`, 1.4 GB).
6. Make a new backup on D: (Git bundle after the commit, approved place, `SHA256SUMS.txt`) and verify it.
7. Write the concise handoff for facility-wide artistic production (what to reuse: material library, kit, lighting budget, this method). Stop there.

## Method
Memories: `two-client-test-without-ui`, `rojo-connect-without-computer-use` (also how to read scripts out of a saved .rbxl), `studio-measurement-validity`, `play-captures-and-power-driving`.
