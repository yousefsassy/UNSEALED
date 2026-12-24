# M8-B2: functional Chapter 1 progression. Architecture and implementation plan (#082, approved with corrections in #083)

> **Status (2026-12-24): approved by the owner, with the corrections in "Owner decisions (#083)". They are already worked into the sections below.** Progress and test results: [CURRENT_MILESTONE](CURRENT_MILESTONE.md).

## Owner decisions (#083)
| # | Decision | Result |
|---|---|---|
| 1 | Paired lift cars | **Approved for prototyping only.** Permanent approval depends on B2.0 in a disposable copy: passenger position and orientation, camera continuity, streaming at the destination, carried and dropped items, collisions, interrupted rides, two clients in sync. If it fails materially: stop and present the alternatives |
| 2 | "Final call" after 60 s | **Rejected.** It contradicts the no-early-ascent rule: a player left above cannot reliably call the lift back. B2 stays strictly cooperative: every living, connected member is aboard for the descent and present for the extraction. Nobody is moved against their will, and the evidence is never taken from a carrier because others start a countdown |
| 3 | Return delay | 10 s alone, 40 s in a group. Provisional, in `Config`; revisit in human playtests |
| 4 | Clues | The B2 stand-in may ask for them; the permanent duet never refuses a correct performance over an unread clue. The **station map joins the seal's requirements** |
| 5 | Saves and commits | Approved in advance: the read-only BEFORE copy, then one verified save of the working place and one scoped local commit after each passed checkpoint B2.1 to B2.6. No push, publish, upload, unrelated change or overwritten checkpoint. Final B2 acceptance stays with the owner |

**Open multiplayer risk (owner, #083):** one player who refuses to board, stays away from the gate or keeps the evidence can hold the others indefinitely. B2 shows who is missing and offers no way around it. A coherent anti-griefing policy must be settled **before C3a and before final multiplayer acceptance**.

**Stop for the owner only if** the lift prototype fails materially, a contradiction needs a new gameplay decision, something outside the scope is needed, a checkpoint cannot be fixed within scope, or an unauthorised operation (three or more clients, for example) is required. Tests and design requirements are never weakened to get a pass.

**Sessions:** B2.0 to B2.2, then a report and handoff; B2.3 and B2.4, the same; B2.5 and B2.6.

## Context
M8-B1 gave Chapter 1 its space: a graybox you can walk from the road to the gate. Nothing in it works as a chapter. The code still plays the M7 round: restore power, open the vault, carry an artifact to the lift, end. Death is final, the lift is the exit, and most doors are parts showing a fixed state.

B2 turns that space into a chapter a group can finish: road, surface, descent, facility, vault, return, broadcast, gate. No active monsters and no final presentation. C1, C2 and C3a then replace plain stand-ins without touching the progression underneath.

---

## 1. Repository and checkpoint verification (2026-12-24)

| Check | Result |
|---|---|
| HEAD | `3f1cb6b` on `main`, 12 commits ahead of origin, not pushed |
| Working tree | One uncommitted line in `docs/CURRENT_MILESTONE.md` (backup location). It was there before this session; I left it |
| Working place | `8a92ce14…71ef5`, identical to `M8_B1_GRAYBOX080_APPROVED` |
| Other checkpoints | `GRAYBOX080_BEFORE` `1198295f…`; `M8_BEFORE` and `LIFTSA076_APPROVED` `b9db07a2…`. All as documented |
| Scripts inside the place | 65 repo scripts match (`2730:11768ad2`), plus the known `TestNamesKey` |
| `M8_Blockout.luau` | 47,026 B, adler32 `707dba8c`, matches |
| Backup `2026-12-24_081_M8B1_CLOSEOUT` on D: | Git bundle valid with full history; 50 place files; M8 hashes match |
| Stale Studio state | None. No Studio or Rojo running; only old lock files for M6_REPAIR and M7 |
| `selene` | 0 errors, 0 warnings |
| `stylua --check` | **Already failed** at HEAD, before B2. Cause and files: see CURRENT_MILESTONE |

**Not verified:** the 156 specs were counted, not rerun (needs Studio). Roblox's current best-practice list could not be read (needs an open Studio); reading it is the first step of B2.0. Public docs did not confirm how `RespawnLocation` behaves, so the design does not use it.

---

## 2. Assessment of your five decisions

| # | Decision | Verdict |
|---|---|---|
| 1 | Functional stand-ins | **Agree, one correction.** The handoff makes the repair ticket and two clue places *required* for the duet. M8_DESIGN §6.2 says a correct duet is never refused because a clue was not read. So the permanent requirement is only the physical work: his call and the hammers. The clues are required by the B2 stand-in alone, in a separate field that C1 deletes |
| 2 | Three escape states | **Agree.** The state is fixed once, when the evidence is taken. Blackout by default; a Studio-only attribute picks another. Each is proven by complete runs, return route included |
| 3 | Listener off | **Agree.** `Config/Listener.Enabled = false` with a Studio override; he is not spawned. His brain and specs stay untouched. One regression run has him on |
| 4 | Lift side colliders | **Agree.** Invisible, in B2's own folder, never inside `Workspace.Facility`. The TEST ladder and catch blocks go only after the lift passes its tests |
| 5 | No early ascent | **Agree, and it holds only with four conditions** (below) |

**Conditions for decision 5**
1. **Nothing required is left above.** The seal needs station power, keeper's key, card **and the station map**. The map is missing from the documented list, yet the gallery needs its bearing. Harmless today, but a softlock if C1 moves the map to another locker. A spec proves that every surface fact used below is covered by the seal's requirements.
2. **Returns and rejoins wait while the lift moves.** Otherwise a player can appear on the level the team is leaving.
3. **A ride with no living passenger left goes back.** If everyone aboard dies or leaves on the way down, the lift returns to the top and the descent does not count.
4. **Players are told.** The lever, countdown and objective all say that the lift will not come back up without the evidence.

Batteries and a flashlight can be left above. Neither is ever required.

---

## 3. Contradictions, gaps and risks found

| # | Finding | Handling |
|---|---|---|
| 1 | **The accepted lift car opens north; the headworks railing opens south.** The car has no floor of its own, and its crosshead would touch the headworks roof (both at y −18). The real car cannot simply rise | Paired car (4.5), if the B2.0 prototype passes |
| 2 | **The seal is a floor hatch over a 62-stud shaft.** Opening it with no car there is a fatal drop | The hatch opens only as the upper car takes its place. The table's wording is already "opens **for lift**" |
| 3 | **"Use an older checkpoint if a monster is near" can split the party** once the seal is shut: the one before the landing is on the surface | Fall back only to a checkpoint on the team's own level, otherwise wait |
| 4 | **Venting has no surfacing checkpoint.** The only marker is at the headworks; the stair comes out on the terrace | Add one at the stair house |
| 5 | **One AFK or refusing player blocks the lift and the gate for good**, and a refusing carrier holds the case hostage | Strict rule kept (#083); clear feedback on who is missing; open risk above |
| 6 | **The trigger limit can softlock.** If every dead player has used up their triggers, nobody starts the timer | When nobody is alive, the timer always starts |
| 7 | **A dead player could leave and rejoin for a free return** | Leaving while dead means rejoining dead, in the same queue |
| 8 | One old body could be accepted as the new one after a failed load | Each load has its own token; the previous body is never accepted |
| 9 | Broadcast "started" and "finished" are one step in the docs, but the case is in the machine only between them | Two facts |
| 10 | The three corridor lamps on the "lights" circuit **are already lit** before power is restored | The lights circuit starts *on*, so the accepted look only changes when players choose |
| 11 | The story says the dampers open with the vault; the door table says with the evidence | Follow the table. Reported, no change needed in B2 |
| 12 | The breaker shows "VAULT ACCESS AUTHORIZED", which becomes false (`ElectricalTaskController.luau:224`, `:516`) | Change the text |
| 13 | The spectator camera only knows `Workspace.Facility`; dropped items only accept facility floors; waiting players stream around the lift cage | Extend each to the graybox |
| 14 | ARCHITECTURE says the vault noise is High; the code uses Structural | Correct the document |
| 15 | Same-user rejoin cannot be tested locally: every added test client is a new user | Simulated only. Real test in phase D |

---

## 4. Architecture

Round phases do not change. Acts are chapter facts.

### 4.1 Where each kind of state lives

| State | Single owner | Replicated as |
|---|---|---|
| **Static definitions**: steps and requirements, doors, checkpoints, circuits, escape states, objectives | `src/shared/Config/Chapter.luau` (pure data) | Shared module |
| **Expedition state**: facts, circuits, escape state, secured checkpoint | `ChapterService` | One snapshot attribute (JSON, as `JunctionBoxWall.Snapshot` does today) |
| **Player state**: alive, dead, returning, left | `RoundService` through `Expedition` | `Agent` attribute, as today |
| **Reserve, returns, run id** | `RoundService` through `Returns` | Workspace attributes |
| **Item ownership**: evidence case | `EvidenceService` | Attributes on the case |
| **Personal gear**: flashlight, charge, spare batteries | `EquipmentService`, keyed by user id | Player attributes |
| **Lift and gate** | `TransportService` | Attributes on the lift |
| **Door panels and light groups** | `SiteService` (vault door stays with `VaultService`) | The parts themselves |

Key, card, map, hammers, music box and clearances are **facts, not objects**. Nobody holds them, so they cannot be lost or duplicated.

### 4.2 Modules

**Pure rules** (`src/server/`, tested without a place)

| Module | Job |
|---|---|
| `Chapter.luau` | `CanComplete`, `Complete`, `Door(state, id)`, `Objective`, `SetCircuit`, checkpoint order |
| `Returns.luau` | Reserve, timer, batches, trigger counts, who is already paid for |
| `Carry.luau` | One-carrier logic taken out of `VaultService`; used by the artifact and the case |
| `src/shared/Zones.luau` | Surface or underground **from a position**. Never a team-wide value |

**Services**

| Service | Job | Does not |
|---|---|---|
| `ChapterService` | Only writer of facts. `Complete(step, player)`, `SetCircuit`, `OnChanged` | Touch parts, players or phases |
| `SiteService` | Applies `Chapter.Door` to panels, bolts and light groups. Never closes on a body (pattern: `VaultService.restoreCollision`) | Decide anything |
| `EvidenceService` | Where the case is, take, hand over, set down, safe return | Decide eligibility |
| `EquipmentService` | Flashlight ownership and charge. Takes over the existing `SetFlashlight` remote | |
| `TransportService` | Lift, countdown, passengers, gate boundary. Takes about 120 lines of lift code out of `RoundService` | End the round: it reports to `RoundService` |
| `StandInService` | Temporary prompts for the C1, C2 and C3a steps | Hold state |
| `RoundService` (reduced) | Phases, epoch, roster, every spawn, returns, reset, results | Know about doors or items |

**Boot order:** Character, Noise, Interaction, Chapter, Site, Vault, Task, Evidence, Equipment, Transport, StandIn, Listener, Round, Spectator.

### 4.3 Replacement boundary for C1, C2, C3a
The whole contract is `ChapterService.Complete(step, player)`. The step's **permanent requirements** are checked there, whoever calls. A stand-in is one row (step, position, text, extra clue requirements) and a prompt, going through the usual checks: rate limit, `CanAct`, reach, line of sight, requirements.

| Phase | Replaces |
|---|---|
| C1 | Lockers, his call, hammers, clue places, duet, workroom |
| C2 | Archive, gallery, terminal presentation, vault staging |
| C3a | Broadcast scene, seeded choice of escape state |

Generator, seal levers, bolts, circuits, lift, gate, evidence and returns are real in B2, not stand-ins.

### 4.4 Death, returns and rejoin

```
Alive --dies--> Dead (waiting) --batch starts--> Returning --body ready--> Alive
                     ^                               |
                     '------- load fails (stays paid) '
Alive --leaves safely--> Left --rejoins--> Returning (free, about 5 s, current checkpoint)
Dead, or hunted --leaves--> Left as dead --rejoins--> Dead (waiting)
```

| Risk | What prevents it |
|---|---|
| Double charge | The reserve drops in one place, when a batch is created, inside the single 0.2 s tick with no yield. One batch at a time |
| Wipe charged twice | A wipe is not a separate path. It is the same batch with everyone in it |
| Charged for a failed load | The player goes back to Dead marked *paid*. A batch of only paid players costs nothing |
| Early failure | `Outcome` reports failure only when nobody is alive, no batch is loading, nobody is paid, and the reserve is empty |
| Stale callbacks | Epoch plus a token per load. Anything late is discarded, as today |
| Duplicate characters | `RoundService.load()` stays the only spawn path |
| Duplicate results | One run id (GUID) per reset, frozen into the results record |
| Dirty reset | Every service exposes `Reset`, called from today's one reset routine, which must not yield |

`Expedition.Mark` still never revives. Reviving is a separate, explicit function that only the return path calls.

**Spawning:** exactly one `SpawnLocation` is enabled, the current checkpoint's. **Spectators** stream around a living player instead of the lift cage.

**Checkpoints:** road, gatehouse, landing, archive, surfacing (headworks, or stair house in Venting). They only move forward, and are secured only when every living player is there. Landing and surfacing are secured by the lift's arrival.

### 4.5 Transport

| Question | Owner |
|---|---|
| Movement, countdown, who is aboard | `TransportService` |
| Hatch and car gates | `TransportService` publishes the lift state; `SiteService` moves the panels |
| May we leave? | `Expedition.Eligibility` (extended), fed by Chapter, Evidence and roster |
| Is the chapter complete? | Gate only: `TransportService` reports, `RoundService` ends the expedition |

```
AtTop --lever, all living aboard--> Boarding 5 s --> Moving ~8 s --> AtBottom
  ^                                    |                                 |
  |                      someone steps out: cancelled      evidence taken, not Venting,
  '------------------- Moving <-- Boarding 5 s <-- case + all living aboard

Venting: lift dead, maintenance stair open.      Hatch open  <=>  released AND car AtTop
```

- **Prototype result (B2.0, 2026-12-24): feasible.** Two real local clients, simulated 3G included, ten trips, refusals, deaths and disconnects.
  - **Method:** each passenger's own client shifts its own body by the exact offset at an agreed server time; the server checks 1.7 s later and moves whoever did not. A server-side move alone snapped moving players back by up to 14.9 studs.
  - **Measured:** error at most 0.7 studs (the player's own step in that frame), no late camera frame, no turn, no frame without a floor, nobody outside the car in 40 s of sprinting and jumping. One 1.2 s reading of a teammate on the wrong level came from overlapping test windows (inferred): measure it again in B2.4.
  - **Rules for B2.4:** items change level only on arrival (a dropped item stayed on the wrong level after a wipe in the prototype); noise ignores passengers during the ride; the hatch is open only while the upper car stands there.
  - **Looks to fix in B2.4:** no floor plating in the upper car, a slightly transparent gate, red light on the lower shroud.
- **Recommended: a paired car.** The accepted car stays where it is. B2 adds a matching upper car, exactly 64 studs higher. At the end of a visible countdown both close, sound and shake cover the ride, and passengers are moved by that exact offset, keeping their place in the car.
- **This is not forced teleportation.** Only players standing in the car when the countdown ends move, and they can step out until then. Nobody outside is ever moved.
- **At departure:** no return batch may be loading, everyone living is aboard, and the case has a living carrier (going up). `NoiseService.Reset` runs before the move.
- **Mid-ride:** a dead or disconnected player leaves the passenger list. A case without a carrier goes to the arrival checkpoint. No living passenger left: the car goes back.
- **Gate:** opens when the broadcast ends. All living players on the road with the case, then 5 s, then Success.
- **Who counts:** every living, connected member. A dead player does not hold the lift and returns at the next checkpoint. A disconnect or a voluntary withdrawal (leaving the game) stops counting at once and never cancels a ride; coming back follows 4.4.
- **Readiness:** the lever, the countdown and the objective name who is missing and why (not aboard, no case, a return in progress). Anyone can cancel by stepping out.

### 4.6 Evidence case
One value says where it is: `InVault`, `Held`, `Dropped`, `AtCheckpoint`, `InMachine`, `Gone`. One value cannot be in two places, so duplication is impossible by construction.

| Event | Result |
|---|---|
| Carrier dies or disconnects | Drops at their last valid floor; otherwise goes to the checkpoint |
| Untouched for about 90 s | Checkpoint |
| Wipe | Checkpoint |
| Broadcast | In the machine; afterwards beside it, at a stand on the surface |
| **Broadcast interrupted** (carrier dead or gone, everyone dead) | It is not interrupted. Once started it runs to a server deadline that the round tick checks, with nobody needed near it. Then the case is beside the machine, as above |
| Expedition reset during the broadcast | The epoch ends; case, machine and deadline are cleared together |
| Two players take it in the same moment | The first wins; check and write happen without a yield |

The `evidence` fact is permanent from the first pickup, so losing the case never undoes the final act.

**One value does not by itself prove there is one case (#083).** Tests also check the place after every transition: exactly one visible case, matching the value; no leftover weld or prompt; late timers and callbacks from an earlier epoch, drop or carrier do nothing (each drop has its own token).

**Recovery never strands anything (#083).** A checkpoint may receive players or the case only if a route from it to the next goal is open in the current state:

| Checkpoint | Why it stays usable |
|---|---|
| Landing | No door between it and the corridor |
| **Records Archive** | Both doors always open from inside, whatever the circuits do. The case can only arrive there after the evidence was taken, when every powered door is already open in all three states |
| Surfacing | Used only once every living player and the case are up |

The spec proves this for every reachable state; the route check proves it in the real place, including the archive with its circuit off and each exit-only door from both sides.

### 4.7 Terminal circuits: why they cannot block the run
At most two of {records, gallery, lights} are on, and players change them freely at the terminal.

1. The terminal needs only facility power and stands in a room that no circuit controls. It is always reachable.
2. Records and Gallery always open from inside, so a switch never traps anyone or keeps them from the terminal.
3. Clearances are permanent facts. Switching a door off does not remove one.
4. So {records, gallery} is reachable from every state, both clearances follow, and the vault opens. ∎

Requests say "set records **on**", not "toggle", so two players pressing together cannot undo each other. A third circuit is refused with a message. When the final act starts, every powered door fails open.

### 4.8 Zones, lights, equipment, journal
- **Noise:** the Listener ignores anything outside the underground, including Structural noise, which today ignores distance.
- **Lights:** measure first (67 in the place). Per-client zone lighting is built only if a zone misses 60 FPS.
- **Flashlight:** needed to light it, never to progress. First values: 300 s per battery, 2 spares at most. Spares stay where you die.
- **Journal and objective:** a new `JournalController` reads the snapshot. The objective grows more specific after a long stall but never gives an answer. Entries use only text already in the design; no new canon.

---

## 5. Progression dependency diagram

```
ROAD > GATEHOUSE lockers ---------> flashlight*, map, keeper's key     [CP gatehouse]
   |
   +-- GENERATOR ------------> station power ----------+----------------------.
   |                                |                  |                      |
   |                        HIS CALL (hut)             |                      |
   +-- HAMMERS (house) ---------.   |                  |                      |
   +-- clue places (stand-in    |   |                  |                      |
       requirement only) - - >  DUET > WORKROOM > release card, music box*    |
                                                       |                      |
          SEAL = station power + keeper's key + card + map                    |
                                 |                                            |
========================= LIFT DOWN (all living) ==================== [CP landing]
                                 |                                            |
          WIRING + BREAKER > facility power                                   |
                 |                      |                                     |
          TERMINAL: 2 of 3 circuits     |                                     |
           |            |      '- lights*                                     |
       RECORDS       GALLERY (+ map)    |                                     |
     clearance A    clearance B         |                                     |
     [CP archive]       |               |                                     |
           '------------+--- VAULT -----'                                     |
                               |                                              |
              EVIDENCE CASE  +  one artifact*                                 |
                               |  escape state fixed; powered doors fail open |
          .--------------------+--------------------.                         |
       BLACKOUT             LOCKDOWN             VENTING                      |
       lift up         lift up, shutter shut   maintenance stair              |
          '---------------- [CP surfacing] ---------'                         |
                               |                                              |
              BROADCAST at the hut (case in the machine) <--------------------'
                               |  finished
                OUTER GATE opens > all living + case on the road > ESCAPE

* never required        CP = checkpoint
```

---

## 6. Implementation sequence

I changed your suggested order in one place: **evidence moves from checkpoint 3 to checkpoint 4.** Boarding, custody and the surfacing checkpoint depend on each other, and testing the case without the lift would mean testing it twice.

| Step | Content | Done when |
|---|---|---|
| **B2.0** | Read-only `UNSEALED_M8_B2_BEFORE.rbxl`. Read best practices. Rerun the 156 specs. **On a throwaway copy, two clients: prove the paired-car move** | Baseline recorded; ride works for both clients |
| **B2.1** Rules | `Config/Chapter`, `Chapter`, softlock spec, `ChapterService`, Listener switch, test hooks, patch script skeleton | Graph spec green for all three states |
| **B2.2** Lifecycle | `Returns`, reserve, checkpoints, rejoin, run id, results | Every death and wipe case green; three clean resets |
| *New session* | | |
| **B2.3** Doors | `SiteService`, bolts, one-way doors, circuits, stand-ins, vault needing power + A + B | Every door column checked in the real place |
| **B2.4** Journey | `Carry`, `EvidenceService`, `TransportService`, seal, stair, broadcast, gate. Then remove the ladder and catch blocks | Solo road to gate in all three states |
| *New session* | | |
| **B2.5** Player layer | Flashlight charge, journal, objective, zones, spectating, light measurement | FPS recorded per zone |
| **B2.6** Regression | Whole matrix, two clients, Listener on, abuse tests | Exit gate; stop for you |

**If the B2.0 ride test fails,** I stop and bring you the result. Nothing later is built on it.

**B2 geometry** goes in its own folder `Workspace.M8Chapter`, built by `places/recovery/M8_B2_Patch.luau`: repeatable, reversible, and run after `M8_Blockout.luau`. A B1 rebuild brings the TEST parts back, and the B2 patch removes them again. It never touches `Workspace.Facility` or `ServerStorage.M8Originals`.

### Geometry adjustments, reported separately
The accepted #080 layout is not redesigned.

| Adjustment | Reason |
|---|---|
| Upper lift car, opening south, no crosshead | Matches the accepted gap in the pit railing; fits under the roof |
| Invisible colliders on both sides and the back of the lower car | Closes the squeeze between the rails (your decision 4) |
| Checkpoint pad at the stair house | Venting has no surfacing point |
| Small stand for the case inside the vault | The accepted pedestal keeps the artifact |
| Remove TEST ladder, plank and catch blocks | Replaced by the lift, after its tests pass |

---

## 7. Existing files that change

| File | Change |
|---|---|
| `src/server/Expedition.luau` | Return and rejoin functions, `Returning`, `Outcome` with reserve, `Eligibility` for case and lift |
| `src/server/Services/RoundService.luau` | Loses lift code; gains returns, checkpoint spawns, run id |
| `src/server/Services/VaultService.luau` | Authorised by power + A + B from the chapter; carrying moves to `Carry` |
| `src/server/Services/TaskService.luau` | Line 211: reports `facilityPower` instead of authorising the vault |
| `src/server/Services/InteractionService.luau` + `InteractionController` | The terminal's `Activate` stub becomes the circuit panel |
| `src/server/Services/CharacterService.luau` | `SetFlashlight` moves to `EquipmentService` |
| `src/server/Services/ListenerService.luau`, `Config/Listener` | `Enabled`; underground-only hearing. **Brain untouched** |
| `src/server/DropSpot.luau` | Accepts named graybox floors |
| `src/client/Controllers/RoundController`, `FlashlightController`, `ElectricalTaskController`, `src/client/SpectatorView.luau`, `src/shared/Debrief.luau` | Returns and reserve text, charge, power text, graybox occluders, new results |
| `Config/Round`, `Config/Flashlight`, both `Main` files | Values and boot lists |
| `docs/` | ARCHITECTURE, ROADMAP, DECISIONS, DEVLOG, CURRENT_MILESTONE |

**Reused as is:** `Boot`, `Remote`, `RateLimit`, `RoundState.CanAct`, `InteractionService.CanReach`, `Expedition.Derive`, `ArtifactRoll`, `TouchButton`, `tests/Run.luau`, `docs/m8_b1/route_check.luau`.

**New client requests:** set a circuit, and set down or hand over the case. Everything else is a proximity prompt.

---

## 8. Verification and regression

### Specs whose rule changes on purpose

| Spec | Old rule | New rule |
|---|---|---|
| Expedition: extraction eligibility | Vault open, artifact carried | Ready, case carried, all living aboard |
| Expedition: a wipe wins | A wipe always fails the run | Only with an empty reserve; new recoverable-wipe case |
| Expedition: success snapshot | Freezes the artifact | Freezes evidence, optional artifact, facts, run id |
| Debrief: success; failure | Artifact is the result | Evidence is the result, artifact optional |

**Stay exactly as they are:** no double admission, `Mark` never revives, and every Listener, noise, puzzle, roll and spectator spec. If any other spec needs changing, I report it before touching it.

### Test matrix

| Area | Test | Evidence |
|---|---|---|
| Progression | Every reachable state, all three escapes: the end is always still reachable; no surface fact missing below | Simulated |
| Escape states | Each door column in the real place, **then a full run road to gate in each** | Simulated |
| Solo | Complete traversal × 3 states | Simulated input |
| Two clients | Complete traversal; both levels; one client lagging | **Real networked** |
| Lifecycle | Death, carrier death, disconnect, wipe and rejoin at: boarding, mid-ride, arrival, circuit switch, evidence pickup, stair, broadcast, gate countdown | Simulated; key cases networked |
| Reserve | Simultaneous deaths, death on the batch tick, failed load, empty reserve, trigger limit | Simulated |
| Evidence | Simultaneous take, drop with no valid floor, timeout, wipe, never two cases | Simulated |
| Lift | Jumping, two occupants, stepping out at 0 s, death and disconnect aboard, ten trips in a row, lever from the wrong level, squeezing the rails | Simulated, then networked |
| Remotes | Wrong count, wrong type, NaN, spam, distance, wrong state, dead player | Simulated |
| Regression | Wiring, vault, artifact, spectating, results, three resets; **once with the Listener on** | Simulated, then networked |
| One-way entrance | Re-test with two bodies | Networked |
| Mobile | One phone-simulator check per new interaction type | Simulated |
| Performance | FPS per zone, focused window, fresh Studio | Direct measurement |

- Every result is labelled **simulated**, **real networked** or **manual**. Feel, clarity and pacing are your judgement, not mine.
- Two clients is the ceiling. Three or four need your approval.
- Two clients need about 13.7 GB free. There were 19.6 GB free today; I watch it and stop if it runs low.

### M8-B1 open items: all 17 kept

| Phase | Items |
|---|---|
| **Closed in B2 if tests pass** | 9 lift rails, 10 TEST parts, 12 door rules |
| **Part in B2** | 11 one-way entrance (two clients), 13 seal (then C3a), 14 frame rate (then D), 15 multiplayer (then D) |
| **C1** | 1 raised places, 2 solid rooftops, 3 stair loop, 4 parlour fairness, 5 and 6 piano encounter, 7 windows, 17 Mourner's body (Listener's ascent: C3b) |
| **C2** | 8 Listener corner snag |
| **C1 to C3a, D** | 16 pacing |

---

## 9. Alternatives considered

| Decision | Chosen | Alternative | Why not |
|---|---|---|---|
| Lift | Paired car, exact offset | One car that really moves | Players on moving parts risk jitter and crushing. Also needs a new floor and changes to the accepted car, ropes, lamp beam and roof. It can replace the paired car in M10 behind the same service |
| | | Fade and respawn below | Loses position and continuity |
| State | One fact set, doors computed from it | Each door stores its state | Doors, objective and tests could disagree |
| Structure | Six small services | One `ChapterManager` | Would mix parts, players, items and rules in one file |
| | | Everything in `RoundService` | Already 601 lines and the most delicate file |
| Phases | Unchanged | A phase per act | Rewrites tested code and gains nothing |
| Key items | Facts | Carried objects | Every carried key item is a softlock to defend |
| Returns | One batch, one charge | Per person | Rewards deliberate wipes (design §8.2). Your planned group test can still compare them |
| Evidence | Protected carrier | Automatic team ownership | Design option A; stays the fallback if carrying is a chore |
| Zone lights | Measure, then decide | Build now | You asked for measurement first |

---

## 10. Starting values and exclusions
**Starting values** (all in `Config`, not design decisions): reserve 3, return delay 10 s alone and 40 s in a group, two triggered returns per player in a group, rejoin 5 s, broadcast 10 s in B2.

**Not in B2:** the Mourner, hiding, real melody, archive or gallery puzzles, music box and artifact effects, seeded escape choice, broadcast scene, Listener behaviour changes, final art or audio.
