# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md), [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Active: M8-C1a step 1, an ordinary night (#088B, #089, #090, #091)
**Built, checked and saved; perch answer 5 is built (#091). It waits for the owner's second look at the night.** Authority: #088B, then [acceptance notes](m8_c1a/ACCEPTANCE_NOTES_088B.md), then Part 1 of the [plan](M8_C1A_PLAN_088.md), then its Part 2. Results: [m8_c1a/RESULTS](m8_c1a/RESULTS.md). Code: [ARCHITECTURE](ARCHITECTURE.md) "The ordinary night".

### Next session starts here
1. **Two real clients** on the final code: `PairRun.All` and `Carrier` ([tests/README](../tests/README.md)). Not run in #091 for lack of memory: needs about 13 GB free, every other Studio window closed.
2. Then wait for the decisions below. Do not start Step 2.

| Checkpoint | State |
|---|---|
| C1a.0 to C1a.5 | Built and checked. C1a.4b (Between the Coats, refined once): **the owner's second playtest is postponed (#090)**, not finally accepted. [Playtest](m8_c1a/PLAYTEST_COATS.md) |
| C1a.6 chases, perches, windows, body | Measured, defects repaired. **Perches: answer 5, built and checked with one client (#091)** |
| C1a.7 robustness and regression | Done, the saved file included: specs 305 of 305, the whole chapter without her in 279 s. A last reading found a co-op exploit (in and out of a closet kept a hunted teammate safe for good), repaired and confirmed with two real clients. After answer 5 the affected chases and the 30 minutes ran again; the two-client scenes did not |
| C1a.8 the horror test | **Prepared, not held.** The owner's first solo try (#091): "hide and nothing else", too bright. [Guide](m8_c1a/HORROR_TEST.md), new darker file, log reader |

### The owner decides
1. **The darker night:** is `UNSEALED_M8_C1A_NIGHT_DARK.rbxl` dark enough, and does she matter more in it? If it is again only "hide", what she and the objective do has to change before anybody else tests it.
2. **Between the Coats:** verdict after the second playtest. Both comparison builds stay.
3. **The horror test:** the temporary hum (none chosen); a private upload for groups on separate computers (not authorised).
4. **Endless loops** in a chase: round the store shed and the fuel tank, and for somebody who watches her also the machines and the dining table. The approved rule "a sprint never loops forever" is not met there. Options in [RESULTS](m8_c1a/RESULTS.md). Recommended: watch for them in the horror test, close the ones indoors with Step 2's furniture.
5. **Small:** what a dead player sees while the teammate they watch hides ([ROADMAP](ROADMAP.md) open item 24).

### Rules that hold
- **Standing go-ahead (#088B, #090):** routine work, tests, verified local saves, commits and backups in this scope. **Not authorised:** Step 2, further changes to the coats, push, publish, upload, cloud save, final art or audio, Listener redesign, three or more clients.
- **She is off by default** (`Config/Mourner.Enabled`). Studio switches, all `ServerStorage` attributes: `MournerEnabled`, `CoatsTest` (a closet's name), `NightTest`, `NightRun`, `NightDark`. Remove them before every save of a checkpoint.
- **Two menus above the game picture belong to the PC, not to the place:** the network stands on "Bad Connection (3G)" (Play answers about 0.4 s late), the graphics on Auto. Set LAN before a playtest or a measurement; below about graphics level 15 the yard looks like a grey day.
- **Holds for every phase:** the owner's creative quality requirements ([ROADMAP](ROADMAP.md)). [M8_DESIGN](M8_DESIGN.md) stays the authority.
- **Open items:** [ROADMAP](ROADMAP.md) "Open after M8-B1".

## State
- **Newest state:** read-only `UNSEALED_M8_C1A7B_CHECKPOINT.rbxl`, 617,092 B, `13b71e748760ecf556b638f9be272615b911abab913ef4c4c590bfe09f990c26`, 128 scripts `5171:85a0a512` (= repo) plus `TestNamesKey`. `UNSEALED_M8_WORKING.rbxl` holds the same bytes.
- **For the owner to play:** `UNSEALED_M8_C1A_NIGHT_DARK.rbxl` (read-only), `UNSEALED_M8_COATS_FIRST.rbxl`, `UNSEALED_M8_COATS_REFINED.rbxl`. Never build on them.
- **Approved B2 checkpoint:** read-only `UNSEALED_M8_B2_APPROVED.rbxl`. All others: [places/README](../places/README.md).
- **Stale window recovery:** a Studio window opened before the last save of `UNSEALED_M8_WORKING.rbxl` holds an older state under the same name. Close it **without saving**. If one was saved, copy `UNSEALED_M8_C1A7B_CHECKPOINT.rbxl` over the working file and check the hash.
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** `2026-12-25_091_M8C1A7B_INCREMENTAL`, verified. Before it: `2026-12-25_090_M8C1A7_INCREMENTAL`; `2026-12-25_089_M8C1A5_INCREMENTAL`; `2026-12-24_087_M8B2_CLOSEOUT` holds every older place file.
- **Tests:** 305 of 305 specs, the whole chapter without her and 30 minutes with her (2026-12-25, #091, simulated); B2's full final regression in [ACCEPTANCE_087](m8_b2/ACCEPTANCE_087.md).
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Studio practice:** run place patches before connecting Rojo. Config changes from a Studio command do not reach the server: use the `ServerStorage` attributes ([ARCHITECTURE](ARCHITECTURE.md) §3). After `RoundTest` `Kill`, wait until `Agent` is no longer `Alive`. With two clients a background window runs at 5 FPS and the server sees a body about 1.5 s late (`ClientRun` `C.Pause = 2`). Graphics quality goes back to Automatic with `StudioDeviceSimulatorService:SetSimulatorControlAsync("Performance", "graphics-play-quality", "Automatic")`.
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms; a prompt that has to be held never triggers there); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile. `screen_capture` does not draw prompts.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
