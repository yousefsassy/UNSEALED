# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md), [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Active: M8-C1a step 1, an ordinary night (#088B, #089, #090)
**Built, checked and saved; the session was closed at the owner's word before the last two checks on the finished file.** After those it waits for the owner. Authority: #088B, then [acceptance notes](m8_c1a/ACCEPTANCE_NOTES_088B.md), then Part 1 of the [plan](M8_C1A_PLAN_088.md), then its Part 2. Results: [m8_c1a/RESULTS](m8_c1a/RESULTS.md). Code: [ARCHITECTURE](ARCHITECTURE.md) "The ordinary night".

### Next session starts here
1. Open `places/UNSEALED_M8_WORKING.rbxl` (graphics 21, network LAN), Play, on the server `require(game.ServerStorage.Tests.Run)()`: 305 passed expected. They passed with this code in the build session, not yet in the saved file itself.
2. In the same file, she is off: the whole chapter once with `tests/ClientRun.luau` (its header says how; about 5 minutes, window in front). Reason: `Carry`, `EvidenceService`, `EquipmentService` changed after the last walk. Do not save the place afterwards.
3. Then wait for the owner's decisions below. Do not start Step 2.

| Checkpoint | State |
|---|---|
| C1a.0 to C1a.5 | Built and checked. C1a.4b (Between the Coats, refined once): **the owner's second playtest is postponed (#090)**, not finally accepted. [Playtest](m8_c1a/PLAYTEST_COATS.md) |
| C1a.6 chases, perches, windows, body | Measured, defects repaired. **Perches: the owner chooses** after playing five answers. [Playtest](m8_c1a/PLAYTEST_PERCHES.md) |
| C1a.7 robustness and regression | Done except the two checks above. A last reading found a co-op exploit (in and out of a closet kept a hunted teammate safe for good), repaired and confirmed with two real clients. Chases, soak and two-client scenes run again after the perch or geometry decision |
| C1a.8 the horror test | **Prepared, not held.** [Guide](m8_c1a/HORROR_TEST.md), candidate file, log reader |

### The owner decides
1. **Perches.** Recommended: answer 5 (lower jump, three small geometry edits, higher reach, players pass through each other). It changes how everybody moves.
2. **Between the Coats:** verdict after the second playtest. Both comparison builds stay.
3. **The horror test:** night as built or darker; the temporary hum (none chosen); a private upload for groups on separate computers (not authorised).
4. **Endless loops** in a chase: round the store shed and the fuel tank, and for somebody who watches her also the machines and the dining table. The approved rule "a sprint never loops forever" is not met there. Options in [RESULTS](m8_c1a/RESULTS.md). Recommended: watch for them in the horror test, close the ones indoors with Step 2's furniture.
5. **Small:** what a dead player sees while the teammate they watch hides ([ROADMAP](ROADMAP.md) open item 24).

### Rules that hold
- **Standing go-ahead (#088B, #090):** routine work, tests, verified local saves, commits and backups in this scope. **Not authorised:** Step 2, further changes to the coats, push, publish, upload, cloud save, final art or audio, Listener redesign, three or more clients.
- **She is off by default** (`Config/Mourner.Enabled`). Studio switches, all `ServerStorage` attributes: `MournerEnabled`, `CoatsTest` (a closet's name), `NightTest`, `NightRun`, `NightDark`. Remove them before every save of a checkpoint.
- **Two menus above the game picture belong to the PC, not to the place:** the network stands on "Bad Connection (3G)" (Play answers about 0.4 s late), the graphics on Auto. Set LAN before a playtest or a measurement; below about graphics level 15 the yard looks like a grey day.
- **Holds for every phase:** the owner's creative quality requirements ([ROADMAP](ROADMAP.md)). [M8_DESIGN](M8_DESIGN.md) stays the authority.
- **Open items:** [ROADMAP](ROADMAP.md) "Open after M8-B1".

## State
- **Newest state:** read-only `UNSEALED_M8_C1A7_CHECKPOINT.rbxl`, 616,402 B, `dc0252d6459c8ccc11b0f496cd2a2013eabd7c772e86014ca69c2548bbbe5447`, 128 scripts `5171:c3e4a5b1` (= repo) plus `TestNamesKey`. `UNSEALED_M8_WORKING.rbxl` holds the same bytes.
- **For the owner to play:** `UNSEALED_M8_PERCHES.rbxl`, `UNSEALED_M8_COATS_FIRST.rbxl`, `UNSEALED_M8_COATS_REFINED.rbxl`, `UNSEALED_M8_C1A_NIGHT_CANDIDATE.rbxl` (read-only). Never build on them.
- **Approved B2 checkpoint:** read-only `UNSEALED_M8_B2_APPROVED.rbxl`. All others: [places/README](../places/README.md).
- **Stale window recovery:** a Studio window opened before the last save of `UNSEALED_M8_WORKING.rbxl` holds an older state under the same name. Close it **without saving**. If one was saved, copy `UNSEALED_M8_C1A7_CHECKPOINT.rbxl` over the working file and check the hash.
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** `2026-12-25_090_M8C1A7_INCREMENTAL`, verified. Before it: `2026-12-25_089_M8C1A5_INCREMENTAL`; `2026-12-24_087_M8B2_CLOSEOUT` holds every older place file.
- **Tests:** 305 of 305 specs (2026-12-25, simulated, in the build session); B2's full final regression in [ACCEPTANCE_087](m8_b2/ACCEPTANCE_087.md).
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Studio practice:** run place patches before connecting Rojo. Config changes from a Studio command do not reach the server: use the `ServerStorage` attributes ([ARCHITECTURE](ARCHITECTURE.md) §3). After `RoundTest` `Kill`, wait until `Agent` is no longer `Alive`. With two clients a background window runs at 5 FPS and the server sees a body about 1.5 s late (`ClientRun` `C.Pause = 2`). Graphics quality goes back to Automatic with `StudioDeviceSimulatorService:SetSimulatorControlAsync("Performance", "graphics-play-quality", "Automatic")`.
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms; a prompt that has to be held never triggers there); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile. `screen_capture` does not draw prompts.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
