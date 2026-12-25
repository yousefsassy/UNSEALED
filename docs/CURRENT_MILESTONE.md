# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md), [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Active: M8-C1a step 1, an ordinary night (#088B)
**Approved for implementation by the owner on 2026-12-24.** Authority: #088B, then [acceptance notes](m8_c1a/ACCEPTANCE_NOTES_088B.md), then Part 1 of the [plan](M8_C1A_PLAN_088.md), then its Part 2. Results: [m8_c1a/RESULTS](m8_c1a/RESULTS.md). Code: [ARCHITECTURE](ARCHITECTURE.md) "The ordinary night".

| Checkpoint | State |
|---|---|
| C1a.0 baseline, C1a.1 shared code | Done, committed (`49577d6`) |
| C1a.2 she walks, C1a.3 she sees, C1a.4 closets, C1a.4b Between the Coats | Built and checked with one client. Two-client checks open |
| **Now** | **Paused for the owner's verdict on Between the Coats:** keep, refine once, or drop; and which wardrobe size. [Playtest](m8_c1a/PLAYTEST_COATS.md) |
| C1a.5 she notices (door left open, photograph, tidy signs) | **Next unfinished task.** Does not need the verdict |
| C1a.6 experiments (perches, stairs, corners, windows) | Then pause: the owner chooses the perch solution |
| C1a.7 robustness (two clients, latency, phone, performance, B2 and Listener regression) | Includes the open two-client checks of C1a.4 and C1a.4b |
| C1a.8 "Another way out", log, hum, candidate | Pause: the hum; then the horror test |

- **Standing go-ahead (#088B):** routine work, tests, verified local saves and local commits in this scope. **Not authorised:** Step 2, push, publish, upload, cloud save, final art or audio, Listener redesign, three or more clients.
- **She is off by default** (`Config/Mourner.Enabled`). Studio switches, all `ServerStorage` attributes: `MournerEnabled`, `CoatsTest` (a closet's name). Remove them before every save.
- **Studio's network simulator** stood on "Bad Connection (3G)" (a setting of the PC, not of the place) and was left so: Play there answers about 0.4 s late. Check it before measuring anything.
- **To repeat in C1a.7:** the 30-minute run at 60 FPS (the one on the final code ran in the background at 6 FPS).
- **For the owner, besides the verdict:** the night is still bright outside (`Lighting` untouched); needed by C1a.8.
- **Two clients need about 12.6 GB of free commit;** 9.7 GB were free on 2026-12-25, so that test did not run.
- **Holds for every phase:** the owner's creative quality requirements ([ROADMAP](ROADMAP.md)). [M8_DESIGN](M8_DESIGN.md) stays the authority.
- **Open items:** [ROADMAP](ROADMAP.md) "Open after M8-B1".
- **Old formatting debt:** five files fail `stylua --check` only because their local copies have Windows line endings; the committed versions pass (`FlashlightController`, `ListenerAudioController`, `MovementAudioController`, `CriticalCues`, `Config/ListenerAudio`). Left alone.

## State
- **M8 working place:** `UNSEALED_M8_WORKING.rbxl`, 580,953 B, `6197c2e850e706552e4d0aa856ad7c37ce13e5e4dfdba91e202a25f6a4e64edd`. 120 scripts `4860:7f6c3e35` (= repo) plus the graybox's `TestNamesKey`. It is B2 plus `ServerStorage.M8Night` and the C1a scripts. Twin: read-only `UNSEALED_M8_C1A4_CHECKPOINT.rbxl`.
- **Approved B2 checkpoint:** read-only `UNSEALED_M8_B2_APPROVED.rbxl`, same bytes; so is `UNSEALED_M8_B2_CANDIDATE.rbxl`. All others: [places/README](../places/README.md).
- **Stale window recovery:** a Studio window opened before the last save of `UNSEALED_M8_WORKING.rbxl` holds an older state under the same name: no `ServerStorage.M8Night` means older than C1a.4b. Close it **without saving**. If one was saved, copy `UNSEALED_M8_C1A4_CHECKPOINT.rbxl` over the working file and check the hash. **Never recover it from `GRAYBOX080_APPROVED`:** that holds none of B2's code or objects.
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** the newest is `D:/UNSEALED_Backups/2026-12-25_088_M8C1A4_INCREMENTAL`. The one before, `2026-12-24_087_M8B2_CLOSEOUT`, holds every place file.
- **Tests:** 277 of 277 specs (2026-12-25, simulated); B2's full final regression in [ACCEPTANCE_087](m8_b2/ACCEPTANCE_087.md).
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Studio practice:** run place patches before connecting Rojo. Config changes from a Studio command do not reach the server: use the `ServerStorage` attributes ([ARCHITECTURE](ARCHITECTURE.md) §3). After `RoundTest` `Kill`, wait until `Agent` is no longer `Alive`. With two clients a background window runs at 5 FPS and the server sees a body about 1.5 s late (`ClientRun` `C.Pause = 2`). Graphics quality goes back to Automatic with `StudioDeviceSimulatorService:SetSimulatorControlAsync("Performance", "graphics-play-quality", "Automatic")`.
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
