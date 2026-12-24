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
| B2.6 Integrated validation | **Passed** (simulated, one and two real clients, phone simulator); saved and committed |
| **B2 acceptance** | **Waits for the owner's playtest:** [PLAYTEST_GUIDE](m8_b2/PLAYTEST_GUIDE.md) |

- **Stop here (#085).** B2 is a completion candidate, not accepted. C1 is not authorised; its start briefs are [M8_C1_CREATIVE_HANDOFF](M8_C1_CREATIVE_HANDOFF.md) (scope, order) and [M8_C1_HANDOFF](M8_C1_HANDOFF.md) (technical). Not authorised either: push, publish, upload, cloud save, three or more clients.
- **Creative review closed (#086C), documentation only.** [M8_CREATIVE_PROPOSAL_086](M8_CREATIVE_PROPOSAL_086.md) is the provisional production reference; [M8_DESIGN](M8_DESIGN.md) stays the authority, and the differences are listed there per phase. It does not accept B2. **Next: the owner's B2 playtest.**
- **Security Terminal (#084A):** the circuit panel is a prototype until the C2 design review ([ROADMAP](ROADMAP.md)). B2.6 only checked that it works.
- **Old formatting debt, not B2:** six files fail `stylua --check` only because their local copies have Windows line endings; the committed versions pass and Git shows no difference (`FlashlightController`, `ListenerAudioController`, `MovementAudioController`, `CriticalCues`, `Config/ListenerAudio`, `CriticalCues.spec`). Left alone.
- **Open items from B1:** all kept in [ROADMAP](ROADMAP.md) "Open after M8-B1".

Detail of B2.0 to B2.5: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md).

### B2.6 results (passed)
| Check | Result | Evidence |
|---|---|---|
| Specs | 219 of 219 | Simulated |
| Road to gate in one pass, real prompts, wiring, breaker and terminal, no skipping | Blackout 296 s, Lockdown 300 s, Venting 302 s; right objective at every step. Blackout again on the very last build: 294 s, no warnings, graphics on Automatic (after it one line changed in the return rule, checked by specs and a live failed return) | One real client, simulated input |
| Road to gate with two players, separate tasks above ground, Lockdown | Both out, 316 s | **Two real local clients**, one walking by simulated input, the other placed by hooks. The run was interrupted once at the vault by a test fault and continued |
| Place against the rules | 13 states, 171 pairs of places each, 0 differences; now also the corridor lamps | Simulated |
| Evidence on every floor | 39 of 39 floors: set down and taken back. New automated check: `SiteCheck.floors()` and `recover(player)` | One real client body, server hooks |
| Corridor lamps | The three are all working ceiling lamps of the corridor. Still provisional | Simulated, picture |
| Listener on | Ignores the surface; hears, hunts, kills below; evidence recovered after the kill; three resets; walks to the corridor, power room, antechamber, tunnel, gallery, lobby, workstation, the foot of the stair and the open vault's door. Not into the archive (too low for him, by design) or his safe zone. Not tried: silent room, inside the vault | One real client |
| Death and return | Every checkpoint, all three ways up: the way on is open | One real client |
| Interrupted rides | Death while boarding, going down, going up with the evidence; reset in three moments: nothing lost, next ride works | One real client |
| First body fails to load | Once: back after 6 s, free. Twice: waits, no third try. Hanging: late body thrown away, next expedition normal. Alone: starts over as before | **Two real local clients**, injected failures |
| Leave and come back | Gear and charge kept | Simulated rejoin in a two-client test |
| The watched player dies; evidence handed over; the carrier dies and the teammate takes it | Work | **Two real local clients** |
| Snowbank, back out | 14 attempts, none out | Two-client server, simulated input |
| Phone, 667 × 375 | Journal, light, carry buttons, terminal, lift countdown, death screen work | **Device simulator only**, simulated taps |
| Frame rate | 60 FPS in every place, also with the light on ([ARCHITECTURE](ARCHITECTURE.md) §9) | Direct measurement, focused window |
| Patch file | Rebuilds `M8Chapter` from the file: 240 instances, 0 differences | Simulated |

**Fixed here:** corridor glass kept glowing with its circuit off; the evidence could not be set down on the generator cabin's floor and the horn hall's catwalk; the Listener was audible through the rock; with the landing passage open he stood still instead of walking the long way west; on phones the objective covered the battery line and a row of the terminal.

**Not tested:** four players; the same user really rejoining; a real phone; real latency; anybody who does not know the chapter.

**Left open on purpose** ([ROADMAP](ROADMAP.md) "Open after M8-B1"): a player who refuses to board or leave (18), late arrivals (20), monster fairness (1 to 7), the Listener's snags (8), all wording, no lift sound, the terminal (C2).

**For the owner to judge:** the questions at the end of the [guide](m8_b2/PLAYTEST_GUIDE.md).

## State
- **Start of B2:** read-only `UNSEALED_M8_B2_BEFORE.rbxl`, `8a92ce14…`.
- **M8 working place:** `UNSEALED_M8_WORKING.rbxl`, 533,088 B, `b060412acec4682d56f07beb3eb2ad5af5d54b177476924109693ed711599d96` (B2.6). 101 scripts `4130:a2e450cd` (= repo) plus the graybox's `TestNamesKey`.
- **B2 completion candidate:** read-only `UNSEALED_M8_B2_CANDIDATE.rbxl`, same bytes. Not accepted yet.
- **Stale window recovery (updated #084):** any Studio window opened before the last save of `UNSEALED_M8_WORKING.rbxl` holds an older state under the same name: no `Workspace.M8Chapter.ListenerAvoid` means older than B2.6. Close it **without saving**. If one was saved, restore the working file from the newest B2 backup on D: (below) and check its hash. **Never recover it from `GRAYBOX080_APPROVED`:** #080 is the spatial baseline only and holds none of B2's code or objects.
- **#079 layout:** read-only `UNSEALED_M8_B1_GRAYBOX080_BEFORE.rbxl`. Start of M8: read-only `UNSEALED_M8_BEFORE.rbxl`. Finished-art reference: read-only `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`. History: [places/README](../places/README.md).
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** the newest is `D:/UNSEALED_Backups/2026-12-24_085_M8B2.6_INCREMENTAL` (Git from `6a47a9e`, the B2.6 working place, key documents). It builds on `2026-12-24_085_M8B2.5_INCREMENTAL`, `2026-12-24_084_M8B2.4_INCREMENTAL`, `2026-12-24_084_M8B2.2_INCREMENTAL` and the full `2026-12-24_081_M8B1_CLOSEOUT` in the same folder.
- **Tests:** 219 of 219 specs passed (B2.6, simulated).
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Studio practice:** run place patches before connecting Rojo. Config changes from a Studio command do not reach the server: use the `ServerStorage` attributes ([ARCHITECTURE](ARCHITECTURE.md) §3). After `RoundTest` `Kill`, wait until `Agent` is no longer `Alive`. With two clients a background window runs at 5 FPS and the server sees a body about 1.5 s late (`ClientRun` `C.Pause = 2`). Graphics quality goes back to Automatic with `StudioDeviceSimulatorService:SetSimulatorControlAsync("Performance", "graphics-play-quality", "Automatic")`.
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
