# M8-B2 handoff: functional Chapter 1 progression (#081, 2026-12-24)

For a fresh, standalone Claude session. **B2 makes the accepted graybox work as a chapter: facts, items, locks, doors, lift, checkpoints, returns, journal, objective and zones, from the road to the gate, without monsters.** Nothing of B2 exists yet.

## 1. Gate: stop here first
1. Read section 3, then ask the owner the five questions in section 9. They are real contradictions or gaps, and each changes what gets built.
2. Present a short plan. **Implementation starts only after the owner approves it.** This handoff is not that approval.

| Action | Status |
|---|---|
| Read, plan, ask | Allowed |
| Code, place changes | Needs the owner's go-ahead for B2 |
| Save the place; commit | Ask separately, each time |
| Three or more Studio clients | Ask |
| Push, publish, upload, cloud save, paid generation, final art, narrative canon | Not authorised |

## 2. Identities (recheck before touching anything)
| Item | Value |
|---|---|
| Repository | `C:\Projects\The Unsealed`, branch `main`, local only. This file is in the #081 closeout commit; its parent is `00ad438` |
| Working place | `places/UNSEALED_M8_WORKING.rbxl`, 477,694 B, SHA-256 `8a92ce14e4ce6a3f3a7acac496f1b9e24f9dbc737f4bf809a8bdea1543d71ef5` |
| Approved M8-B1 checkpoint | `places/UNSEALED_M8_B1_GRAYBOX080_APPROVED.rbxl`, same bytes, read-only |
| Earlier layout (#079) | `places/UNSEALED_M8_B1_GRAYBOX080_BEFORE.rbxl`, `1198295f…`, read-only |
| Start of M8; finished-art reference | `UNSEALED_M8_BEFORE.rbxl`; `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`. Both `b9db07a2…`, read-only |
| Code | 65 scripts, `2730:11768ad2`, equal in repo and place. The place has one more: `TestNamesKey` (key N), part of the graybox |
| Graybox script | `places/recovery/M8_Blockout.luau`, 47,026 B, adler32 `707dba8c`, builds fingerprint `2416 3c57133a`. The saved file reads `2416 adec0935` when loaded, because saving rounds numbers |

- **Before the first change:** take a read-only `UNSEALED_M8_B2_BEFORE.rbxl` (copy of the working file) and record it in [places/README](../places/README.md).
- **Stale window (superseded by B2, #084):** the rule for the current working file, and where to recover it from, is in [CURRENT_MILESTONE](CURRENT_MILESTONE.md) "State". `GRAYBOX080_APPROVED` is the spatial baseline, not the latest B2 state.

## 3. Read in this order
1. [CLAUDE.md](../CLAUDE.md), [CURRENT_MILESTONE](CURRENT_MILESTONE.md), [INDEX](INDEX.md).
2. This file.
3. [ROADMAP](ROADMAP.md): "M8" (phases, graybox checks, **"Open after M8-B1"**) and "Acceptance criteria › M8".
4. [M8_DESIGN](M8_DESIGN.md): §4, §5, §7.2, §7.4, §7.5, §8, §9. It wins over the plan. §6 and §7.6 only for what B2 must leave room for.
5. [M8_B1_PLAN_078B](M8_B1_PLAN_078B.md): **§8, the door table**, and §1.
6. [ARCHITECTURE](ARCHITECTURE.md): §3 "Interaction pattern", "Vault", "Round lifecycle", §4 "Planned for M8", §5, §7.
7. When needed: [REVISION_080](m8_b1/REVISION_080.md) (house), [RESULTS](m8_b1/RESULTS.md) (underground, walking times), [M8_B1_HANDOFF](M8_B1_HANDOFF.md) §4 (technical findings).

Skills: `fwjelaa-system-builder`, `fwjelaa-secure-remotes`, `rbx-unit-test`; for panels `fwjelaa-ui-builder` and `rbx-device-simulator-lua`. Read Roblox best practices through Studio MCP before choosing engine APIs.

## 4. Accepted spatial baseline
- **Accepted (#081):** layout, geometry, architectural identity, provisional navigation. No further graybox redesign is requested. A route that fails a B2 test is reported, not quietly rebuilt.
- **Not certified:** fairness, multiplayer, performance, final look, pacing.
- **Where it is:** `Workspace.M8Blockout`, 706 parts in 32 folders. The 21 parts in its `Doors` folder carry one attribute per state (`Exploration`, `Recognition`, `Underground`, `Blackout`, `Lockdown`, `Venting`, `Broadcast`, `Test`) with `shut`, `open` or `rule`. 58 markers show where each step belongs.
- **Axes:** −Z north, +X east. Floors: surface −36, terrace −28, upper floor −24, cellar −48, facility −100.
- **Rebuilding deletes everything in `M8Blockout`** and puts the original walls back first. B2 objects therefore need their own folder outside it and their own repeatable patch script in `places/recovery/`.

## 5. Approved progression and dependencies
Source: [M8_DESIGN](M8_DESIGN.md) §5. The step order is a default; the duet, the two territories, the guaranteed evidence, the shared reserve and the final act are confirmed.

| # | Step | Needs | Gives |
|---|---|---|---|
| 1 | Gatehouse lockers | none | Flashlight, first battery, map, keeper's key |
| 2 | Generator house | none | **Station power** (hut and headworks); culvert bolt |
| 3 | His call, at the hut | Station power | First half of the duet |
| 4 | Piano hammers, her answer | Repair ticket; two of three clue places | Second half |
| 5 | Duet, recognition | 3 and 4 | Workroom opens: release card, music box |
| 6 | Seal | Station power, keeper's key, card | Descent by lift. Checkpoint |
| 7 | Power Room wiring (exists) | none | **Facility power** |
| 8 | Terminal: two circuits, three uses | Facility power | Records door, Gallery door or corridor lights |
| 9 | Records Archive | Records circuit | Clearance A. Checkpoint |
| 10 | Listening Gallery | Gallery circuit, map bearing | Clearance B |
| 11 | Vault | Facility power, A and B | Evidence (guaranteed), one optional artifact; the final act starts |
| 12 | Return | Escape state | Lift, or maintenance stair in Venting. Checkpoint at the surfacing point |
| 13 | Broadcast at the hut | Evidence | The outer gate opens |
| 14 | Gate | Evidence with a living carrier, every living player there | Escape, results |

- **Two different powers:** the generator house feeds the surface; the existing breaker feeds the facility. Keep them as two facts.
- **When the final act starts,** every powered door fails open and every shortcut is forced open. The fair routes on paper depend on it.
- **Never required:** flashlight, batteries, music box, artifact. Losing them cannot end a run.

## 6. Scope of B2
**Build**
- Chapter facts in one data file that doors, objective, checkpoints and the softlock test all read.
- Items in three classes (team; one carrier with safe return; personal), locks, bolts, one-way doors, the two circuits.
- The door table as real rules; the seal; the lift as transport; the gate as the exit.
- Evidence case with protected carrying ([M8_DESIGN](M8_DESIGN.md) §7.2, option C).
- Checkpoints, shared reserve, returns, wipe, safe rejoin, unique run id. Numbers only in `Config`.
- Shared journal and an objective line that never gives the answer.
- Zones: noise, lights, valid drop floors and spectating on the surface.
- Flashlight ownership and charge ([M8_DESIGN](M8_DESIGN.md) §8.3 sets battery values in B2).

**Leave room for, do not build**

| Later phase | Its work |
|---|---|
| **C1** | The Mourner, hiding, the real melody sequence and piano panel, recognition scene, break-in, window states, perches, stair loop, parlour fairness, separated players, music box effects |
| **C2** | Archive, gallery and terminal puzzles in full, vault staging, artifact complication, Listener changes (lethal catch, longer warning, room data, corner snag) |
| **C3a** | Seeded escape states under threat, her silence and response, the broadcast scene, split parties under threat |
| **C3b** | The Listener on the surface, two threats, the reunion |
| **D** | Whole chapter: solo, real two and four players, latency, unfamiliar groups, frame rate |
| **M10** | Final art, animation, cinematics, music, sound |

## 7. Existing systems and constraints
156 specs pass today. Server boot order: Character, Noise, Interaction, Vault, Task, Listener, Round, Spectator. Conventions: [CLAUDE.md](../CLAUDE.md).

**Reuse:** `Boot`, `Remote`, `RateLimit`, `RoundState.CanAct`, `InteractionService.CanReach`, seeds through `Expedition.Derive`, attributes for replication.

**The code says something else today.** The design already decided these; change them on purpose, with their specs, and update ARCHITECTURE:

| Code today | Design | Where |
|---|---|---|
| Dead is final | Dead to Alive, only through a return | `Expedition.luau` `NEXT`, `Outcome`; spec "death and failure are final" |
| A rejoin waits for the next expedition | Free rejoin at the checkpoint after leaving safely | `Expedition.Admit`; its spec |
| One character load per player per expedition | A new character for each return | `RoundService` spawn path |
| The lift ends the expedition | The lift is transport; the gate ends it. Same eligibility rule | `RoundService`, `Expedition.Eligibility` |
| What must leave is the random artifact | The evidence case; the artifact is optional | `Eligibility`, `VaultService.Secure`, results |
| The breaker alone authorises the vault | Facility power, A and B | `TaskService` line 211 |
| The terminal's `Activate` only counts and makes noise | Two real circuits | `InteractionService` |
| Breaker and vault noise is heard everywhere | Zones: surface noise must not wake him below | `Config/Noise` `Structural` |

**Traps**
- `Workspace.Facility` is hard-coded for the Listener's rooms, dropped items (`Shell` floors only) and the spectator camera's art check. None of them knows the surface.
- Waiting players stream around the lift cage underground, whatever the team is doing.
- `VaultService` owns the vault door. Do not move it from a second place.
- Exactly one `SpawnLocation` may be enabled (now the road). A return must place players at a checkpoint and call `NoiseService.Reset` first.
- Phases stay as they are: acts are facts, not new round phases.
- Rojo: connect only to the M8 working file, review the diff, disconnect before saving. Never edit managed scripts in Studio.

**Suggested order** (a proposal): pure chapter rules and the softlock spec; returns and rejoin; doors, locks and stand-in steps; items and evidence; lift, seal and gate; journal, objective and zones; two-client regression.

## 8. Known defects, temporary parts and open conditions
Full list with phases: [ROADMAP](ROADMAP.md) "Open after M8-B1". For B2:

| Item | What B2 must do |
|---|---|
| TEST ladder and three `TestCatch` blocks | Replace with the working lift. They come from `M8_Blockout.luau`, so a rebuild brings them back: handle that in the B2 patch |
| Lift car rails: a player can squeeze through | The catch blocks hide it. **Removing them exposes it again.** Close it in the same step (question 4) |
| Door permissions | Implement the table; today the parts only show a fixed state |
| Seal | Accepted in principle, if it **reopens reliably, stays in sync for every player and never traps anyone for good**. Test each condition |
| Archive's second door | Exit only. Opened alone, it lets the corridor in |
| One-way entrance and invisible `WallTopStop` | Keep. Re-test with two real clients |
| Lights | 67 in the place (31 facility, 36 graybox) against 32 planned for the underground. Measure, then light only the current zone |
| Everything about the Mourner, windows, perches, stair loop, corner snag | **Not B2.** Keep it listed |

## 9. Questions to settle before implementation
| # | Contradiction or gap | Recommendation |
|---|---|---|
| 1 | The B2 gate says "completable without monsters", but steps 3 to 5 belong to C1, 8 to 11 to C2, and 12 to 14 to C3a. The owner wants no complete finale in B2 | Every step exists in B2 as a **plain stand-in** that sets its fact, for example "play the duet". Real puzzles and scenes replace the stand-ins later |
| 2 | The door table and automated state tests are B2; "three escape states" are C3a | B2 stores and tests all three as data. Normal play uses Blackout, a Studio setting picks another. The seeded choice comes in C3a |
| 3 | "Without monsters", but the Listener is live in this place and can kill | One config setting keeps him asleep for B2 play. His code and specs stay as they are |
| 4 | Closing the lift car's sides changes a room the owner accepted as finished in #076 | Allow an invisible collider on the car sides only, in the B2 patch script |
| 5 | The table shuts the seal behind the lift until the evidence is taken. It does not say whether players may ride back up before that | No. Nothing required is left above, everyone living goes down together, and returns and rejoins land at the landing. The softlock test must prove it |

## 10. Verification
| Check | Evidence |
|---|---|
| All 156 existing specs, updated only where section 7 changes a rule | Simulated |
| New specs: chapter graph (every allowed order, every escape state, no softlock), returns and reserve (group charge, wipe charged once, empty reserve), evidence case, rejoin, run id | Simulated |
| Automated run of every door-table column in the real place, with `docs/m8_b1/route_check.luau` as a base | Simulated |
| Death, wipe, disconnect and rejoin at every step, the evidence carrier included. Deaths come from a Studio-only hook | Simulated, then two clients |
| Seal and lift: reopen after an interrupted ride, a player dying or leaving aboard, one client lagging | Simulated, then two clients |
| Each new remote: wrong arguments, spam, distance, wrong state, called from a client | Simulated |
| Regression: wiring, vault, artifact pick-up and drop, spectating, results, three resets in a row | Simulated, then two clients |
| Whole chapter, road to gate, solo and with two clients | Real networked (two clients) |
| One phone-simulator check per new kind of interaction | Simulated |
| Frame rate per zone, focused window | Direct |

- **Two clients** need about 7.4 GB; this PC has no pagefile. Have 13.7 GB free, watch it, and stop if it runs low.
- **Exit gate:** the chapter can be completed without monsters; graph, return and evidence specs pass. Then stop for the owner.
- **Report each result** as simulated, real networked or manual, and name what stays untested.
