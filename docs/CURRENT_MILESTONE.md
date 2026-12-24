# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md), [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Active: M8-B2, functional Chapter 1 progression (#083)
**Approved plan, owner decisions and stop conditions: [M8_B2_PLAN_083](M8_B2_PLAN_083.md).** It wins over [M8_B2_HANDOFF_081](M8_B2_HANDOFF_081.md). Design: [M8_DESIGN](M8_DESIGN.md).

| Checkpoint | Status |
|---|---|
| B2.0 Baseline and lift prototype | **Passed** (simulated + two real local clients) |
| B2.1 Chapter rules | **Passed** (simulated); saved and committed |
| B2.2 Death, returns, checkpoints, rejoin | **Passed** (simulated + two real local clients); saved and committed. Then report and handoff; new session |
| B2.3 Doors, circuits, stand-ins | **Passed** (simulated, one and two real clients); saved and committed |
| B2.4 Evidence, lift, broadcast, gate | **Passed** (simulated, one and two real clients); saved and committed. **Stopped for the owner's review** |
| B2.5 Flashlight, journal, zones | Not started |
| B2.6 Regression, two clients | Not started; final acceptance is the owner's |

- **Authorised (#083):** code, disposable prototypes, up to two Studio clients, one verified save and one local commit per passed checkpoint. **Not:** push, publish, upload, cloud save, three or more clients, C1 to C3 content.
- **Security Terminal (#084A):** the circuit panel is a prototype until the C2 design review ([ROADMAP](ROADMAP.md)). No more work on its interface in B2; B2.6 only checks that it works.
- **Old formatting debt, not B2:** six files fail `stylua --check` only because their local copies have Windows line endings; the committed versions pass and Git shows no difference (`FlashlightController`, `ListenerAudioController`, `MovementAudioController`, `CriticalCues`, `Config/ListenerAudio`, `CriticalCues.spec`). Left alone.
- **Open items from B1:** all kept in [ROADMAP](ROADMAP.md) "Open after M8-B1".

Detail of B2.0 to B2.3: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md).

### B2.4 results (passed)
**Built:** see [ARCHITECTURE](ARCHITECTURE.md) "Evidence, transport and the way out". Tools: [ChapterRun](../tests/ChapterRun.luau) walks the whole chapter, [SiteCheck](../tests/SiteCheck.luau) compares the place with the rules.

| Check | Result | Evidence |
|---|---|---|
| Specs | 204 of 204; every reachable chapter state has a way out | Simulated |
| Road to gate, walked, no teleport | Blackout 648 s, Lockdown 653 s, Venting 689 s; no server correction | One real client body, simulated input; breaker set by hook |
| Place against the rules | 13 columns, 171 pairs of places each, 0 differences | Simulated |
| Lift: refusals, cancel, death while boarding, before and after the change of level | 0 failures | One real client |
| Client that refuses to move | Server moved it 5.9 s into the ride, gave the body back; one correction | One and two real clients |
| Case: two takes in one frame, death, 90 s, stair, void, lost in a ride | 0 failures; always exactly one case | One real client |
| Broadcast after its player died; gate countdown cancelled three ways | 0 failures | One real client |
| Resets during boarding, both ride halves, carrying, broadcast | 0 failures | One real client |
| Squeezing out of both cars | 22 attempts, none out | One real client, simulated input |
| Real prompts and keys: case, both levers, transmitter, G, H; malformed remote calls | Work; bad calls ignored | One real client |
| Two players: same ticket, missing name, hand-over, carrier dies mid-ride, spectator, both escape | 0 failures. Teammate or camera on the wrong level: **0 frames** (about 210 per ride on the 60 FPS client, also while walking) | **Two real local clients** |
| Real disconnect of the carrier during a ride | Case came up with the car; the other escaped alone | **Two real local clients** |
| Return defects of B2.2: same pad, second return, hanging load; a return due during a ride | Still fixed; the return waits and appears on the new level | **Two real local clients** |
| One-way door and terminal used by two at once | Correct | **Two real local clients** |

- **Not tested:** `DropSpot` on the graybox floors has no unit spec (checked on a grid in the place instead); the same user really rejoining (simulated only), four players, phones, frame rate, the Listener together with the new route, the junction box again (unchanged since B2.3).
- **Rule made stricter:** the broadcast also needs `surfaced`, as in the plan's diagram, so nobody can get ahead of the lift.
- **For the owner to judge:** wording, timing (5 s boarding, 8 s ride, 10 s broadcast, 5 s gate), looks of the cars and the case.
- **Placeholders:** station power is one held prompt; 13 stand-in prompts; the lift is silent (synthesised machinery was rejected, a real recording is needed); the corridor lamps of the `lights` circuit are my reading (`Tube1`, `Tube3`, `JunctionCageLamp`).

### Handoff for B2.5 and B2.6 (new session, after the owner's review)
1. **Read:** [M8_B2_PLAN_083](M8_B2_PLAN_083.md) §4.8 and §6, ARCHITECTURE sections of B2.2 to B2.4.
2. **B2.5:** flashlight charge (`EquipmentService`), journal and objective, Listener hears only the underground, light measurement at a normal frame rate, spectators' streaming.
3. **B2.6:** whole matrix; two clients; Listener on; abuse tests; snowbank backwards with two clients; one phone-simulator check of the carry buttons and the terminal; consider **one bounded automatic retry of a failed first character load** ([ROADMAP](ROADMAP.md) items 19 and 20 are separate problems).
4. **Kept open on purpose:** a player who refuses to board or to leave blocks the team (item 18); four real players (D); monster fairness (C1, C2).
5. **Studio practice:** run place patches before connecting Rojo. Config changes from a Studio command do not reach the server: use the `RoundAdmitTime`, `RoundReturnDelay`, `EscapeState` and `ListenerEnabled` attributes. After `RoundTest` `Kill`, wait until `Agent` is no longer `Alive` before checking a return, or you measure the dead body. For a disconnect at an exact moment use `Player:Kick()`; `LeaveTest` takes many seconds.

## State
- **Start of B2:** read-only `UNSEALED_M8_B2_BEFORE.rbxl`, `8a92ce14…`.
- **M8 working place:** `UNSEALED_M8_WORKING.rbxl`, 514,962 B, `61db76543f1cdea921834e1da5fa5fc979e1c0cb366406b652e9c21ae4b4e20e` (B2.4). 90 scripts `3702:c603c87f` (= repo) plus the graybox's `TestNamesKey`.
- **Stale window recovery (updated #084):** any Studio window opened before the last save of `UNSEALED_M8_WORKING.rbxl` holds an older state under the same name: no `Workspace.M8Chapter.Lift` means older than B2.4. Close it **without saving**. If one was saved, restore the working file from the newest B2 backup on D: (below) and check its hash. **Never recover it from `GRAYBOX080_APPROVED`:** #080 is the spatial baseline only and holds none of B2's code or objects.
- **#079 layout:** read-only `UNSEALED_M8_B1_GRAYBOX080_BEFORE.rbxl`. Start of M8: read-only `UNSEALED_M8_BEFORE.rbxl`. Finished-art reference: read-only `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`. History: [places/README](../places/README.md).
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** the newest is `D:/UNSEALED_Backups/2026-12-24_084_M8B2.4_INCREMENTAL` (Git from `c6a0e4a`, the B2.4 working place, key documents). It builds on `2026-12-24_084_M8B2.2_INCREMENTAL` and the full `2026-12-24_081_M8B1_CLOSEOUT` in the same folder.
- **Tests:** 204 of 204 specs passed (B2.4, simulated).
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
