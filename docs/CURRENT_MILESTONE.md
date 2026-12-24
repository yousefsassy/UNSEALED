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
| B2.4 Evidence, lift, broadcast, gate | **Passed** (simulated, one and two real clients); saved and committed; reviewed by the owner (#085) |
| B2.5 Flashlight, journal, zones | **Passed** (simulated, one and two real clients); saved and committed |
| B2.6 Regression, two clients | **Next** (authorised, #085); final acceptance is the owner's |

- **Authorised (#083, #085 for B2.5 and B2.6):** code, disposable prototypes, up to two Studio clients, one verified save and one local commit per passed checkpoint. **Not:** push, publish, upload, cloud save, three or more clients, C1 to C3 content.
- **Security Terminal (#084A):** the circuit panel is a prototype until the C2 design review ([ROADMAP](ROADMAP.md)). No more work on its interface in B2; B2.6 only checks that it works.
- **Old formatting debt, not B2:** six files fail `stylua --check` only because their local copies have Windows line endings; the committed versions pass and Git shows no difference (`FlashlightController`, `ListenerAudioController`, `MovementAudioController`, `CriticalCues`, `Config/ListenerAudio`, `CriticalCues.spec`). Left alone.
- **Open items from B1:** all kept in [ROADMAP](ROADMAP.md) "Open after M8-B1".

Detail of B2.0 to B2.4: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md).

### B2.5 results (passed)
**Built:** own flashlight, battery and spares; objective line, stall hints and shared journal; the Listener ignores surface noise; spectators stream around their teammates; frame cost per place. Detail: [ARCHITECTURE](ARCHITECTURE.md) "Equipment, objective and journal, spectators' streaming". Tool: [ClientRun](../tests/ClientRun.luau) plays the chapter on the client.

| Check | Result | Evidence |
|---|---|---|
| Specs | 218 of 218 (14 new); every reachable state has an objective and no lead the chapter would refuse | Simulated |
| Road to gate in one pass, Venting, through real prompts, wiring and terminal requests | 296 s, right objective at every step | One real client, simulated input |
| Light and battery: F, drain, low, dead, spare loaded, none left; five malformed requests | Work; bad requests ignored | One real client, real key |
| Supplies: twice, out of reach, two players at one spot | One thing each, refused otherwise | One and two real clients |
| Death: spares in a pile, light kept, pile taken by its owner or by a teammate | Works | One and two real clients |
| Hint after 240 s; journal by key, scrolls, closes for the terminal, for a spectator | Works | One and two real clients |
| Separated in Venting | "Wait above" for one, "climb the stair" for the other | **Two real local clients** |
| Spectator 9,000 studs away from the watched teammate | World around the teammate stays loaded; without the new focus it is gone in 4 s | **Two real local clients** |
| Frame rate per place, Level 21 | 60 FPS in all 26 places, worst GPU frame 10.3 ms: no zone lighting needed | Direct measurement, focused window |

- **All texts are provisional** (`Config/Journal`), taken from [M8_DESIGN](M8_DESIGN.md).
- **For the owner to judge:** battery life (5 min of light, first battery 2 min), 240 s before a hint, wording, place and size of the objective line.

### Handoff for B2.6
1. Whole matrix of [M8_B2_PLAN_083](M8_B2_PLAN_083.md) §6 plus the points of #085: three full runs on real interactions, evidence on every floor, corridor lights, Listener on, bounded load retry (ROADMAP item 19), two clients, phone simulator.
2. **Kept open on purpose:** a player who refuses to board or to leave blocks the team (item 18); four real players (D); monster fairness (C1, C2).
3. **Studio practice:** run place patches before connecting Rojo. Config changes from a Studio command do not reach the server: use the `RoundAdmitTime`, `RoundReturnDelay`, `EscapeState` and `ListenerEnabled` attributes. After `RoundTest` `Kill`, wait until `Agent` is no longer `Alive`. For a disconnect at an exact moment use `Player:Kick()`.

## State
- **Start of B2:** read-only `UNSEALED_M8_B2_BEFORE.rbxl`, `8a92ce14…`.
- **M8 working place:** `UNSEALED_M8_WORKING.rbxl`, 530,189 B, `5effa60f04bdbf9a3532ae0f91ae6cbc065894ac84389a447b2c11b7e37b6dc6` (B2.5). 101 scripts `4128:9e625143` (= repo) plus the graybox's `TestNamesKey`.
- **Stale window recovery (updated #084):** any Studio window opened before the last save of `UNSEALED_M8_WORKING.rbxl` holds an older state under the same name: no `Workspace.M8Chapter.Gear` means older than B2.5. Close it **without saving**. If one was saved, restore the working file from the newest B2 backup on D: (below) and check its hash. **Never recover it from `GRAYBOX080_APPROVED`:** #080 is the spatial baseline only and holds none of B2's code or objects.
- **#079 layout:** read-only `UNSEALED_M8_B1_GRAYBOX080_BEFORE.rbxl`. Start of M8: read-only `UNSEALED_M8_BEFORE.rbxl`. Finished-art reference: read-only `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`. History: [places/README](../places/README.md).
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** the newest is `D:/UNSEALED_Backups/2026-12-24_085_M8B2.5_INCREMENTAL` (Git from `a5b6b45`, the B2.5 working place, key documents). It builds on `2026-12-24_084_M8B2.4_INCREMENTAL`, `2026-12-24_084_M8B2.2_INCREMENTAL` and the full `2026-12-24_081_M8B1_CLOSEOUT` in the same folder.
- **Tests:** 218 of 218 specs passed (B2.5, simulated).
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
