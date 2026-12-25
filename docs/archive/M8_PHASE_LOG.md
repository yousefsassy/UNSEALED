# M8 phase log (archive)

Detail of closed M8 phases, moved out of [CURRENT_MILESTONE](../CURRENT_MILESTONE.md). Status lives in [ROADMAP](../ROADMAP.md).

## M8-B1: Chapter 1 graybox (2026-12-23 to 2026-12-24, accepted in #081)
| Step | What happened | Record |
|---|---|---|
| #078B | Layout plan, approved with two clarifications | [M8_B1_PLAN_078B](../M8_B1_PLAN_078B.md), [OWNER_BRIEF_078B](../m8_b1/OWNER_BRIEF_078B.md) |
| Build and validation | 564 parts; routes, choke points, climbing and both returns checked in simulation; saved as a prototype | [M8_B1_HANDOFF](../M8_B1_HANDOFF.md), [M8_B1_HANDOFF_2](../M8_B1_HANDOFF_2.md), [RESULTS](../m8_b1/RESULTS.md) |
| #079 | The owner's first walk: likes the direction, confusing to read, house feels small. Review with options | [REVIEW_079](../m8_b1/REVIEW_079.md) |
| #080 | Bounded correction: upper floor, second stair, deeper garden, piano and window swapped, recognisable buildings; 706 parts | [PLAN_080](../m8_b1/PLAN_080.md), [REVISION_080](../m8_b1/REVISION_080.md) |
| #081 | The owner walked #080 and accepted it. Saved, checkpointed, committed locally | [ACCEPTANCE_081](../m8_b1/ACCEPTANCE_081.md) |

Open items were not closed by the acceptance: [ROADMAP](../ROADMAP.md) "Open after M8-B1".

## M8-B2: finished steps (2026-12-24, #083 to #085)
Moved from CURRENT_MILESTONE at the end of B2.4 (B2.0 to B2.3), B2.5 (B2.4) and B2.6 (B2.5).

### B2.0 results (passed)
- **Baseline:** 156 of 156 specs, `selene` clean, checkpoint hashes as documented.
- **Lift prototype:** works. Method, numbers and rules for B2.4: [M8_B2_PLAN_083](../M8_B2_PLAN_083.md) §4.5 "Prototype result". Scripts and pictures: [m8_b2/lift_prototype](../m8_b2/lift_prototype/). The throwaway place is deleted.

### B2.1 results (passed, simulated only)
- **Built:** `Config/Chapter` (facts, doors, circuits, escape states, checkpoints), `Chapter` (pure rules), `ChapterService` (only writer, one replicated snapshot), `Config/Listener.Enabled = false`.
- **Specs:** 175 of 175, 19 of them new, 2.4 s. The search covers about 110,000 states (alone from the road; two players from the landing; all three escape states; death, dropped case and circuit switches anywhere): **none without a way out**. A deliberately broken chapter is detected.
- **Live service, solo:** refusals, double completion, three escape states, four clean resets, Listener off, on and off again.
- **Limits:** the search runs on a paper map. The place is checked by comparing every door part with the table; walking it comes with B2.3 and B2.4.
- **Moved to B2.2:** `places/recovery/M8_B2_Patch.luau`; it would have been empty here.

### B2.2 results (passed)
- **Built:** `Returns` (pure), returns, rejoin and checkpoints in `RoundService`, the run record in the results, return text on the dead player's screen, `M8_B2_Patch.luau` (six checkpoint pads, two zones in `Workspace.M8Chapter`).
- **Specs:** 191 of 191 (simulated).
- **Solo, live (simulated input), 0 failures:** real 10 s wait; every checkpoint in all three escape states; empty reserve then failure; three clean resets; failed and late loads cost no second charge; reset during a return; a return waits or falls back while the Listener is near; a real hunt and kill; leaving safely against leaving hunted; carrier dies during the lift countdown; the old extraction still succeeds.
- **Two real local clients, 0 failures at the end:** real 40 s wait with two deaths 15 s apart (one charge, 40.8 s); deaths in the same frame; checkpoint needs both; rejoin alive, dead and on the way back; per-player limit; empty reserve; a real disconnect; positions agree on server and both clients. Rejoin itself is simulated: a local test cannot bring the same user back.
- **Defects found and fixed here:** two players returned on the same spot on small pads (now one corner each); a player's second return never started; one hanging load would have blocked everybody's returns.
- **Memory:** lowest free 8.5 GB with two clients.

### B2.3 results (passed)
- **Built:** `SiteService`, `StandInService`, `Step`, `Tell`, `Within`; terminal circuit panel; `ChapterController` notices; the vault follows the facts; the patch adds four inner sides, five steps and 13 stand-ins to `Workspace.M8Chapter`.
- **Specs:** 194 of 194 (simulated).
- **Real place against the rules** ([SiteCheck](../../tests/SiteCheck.luau), simulated): 13 chapter columns, each with 12 doors and 171 pairs of places. **0 differences.** This includes the terminal and both ways out of the Records Archive with its circuit off.
- **Walking, one real client, 0 failures:** the four one-way doors let people out and nobody in; a door switched shut over a player stays open and shuts once they are clear.
- **Steps, solo, 0 failures:** every refusal in order, seal without key or map, duet clue rule, bolts from the wrong side, dead player, vault with only A or only B, three vault triggers in one frame.
- **Real input:** junction box, breaker (refused before the descent, accepted after), terminal. Seven bad terminal requests refused, two circuits at most.
- **My reading, please check:** "the corridor lamps" of the `lights` circuit are `Tube1`, `Tube3` and `JunctionCageLamp`.
- **Placeholder:** station power is one held breaker prompt; its gauge and valve puzzle has no approved spec.

### B2.4 results (passed)
**Built:** see [ARCHITECTURE](../ARCHITECTURE.md) "Evidence, transport and the way out". Tools: [ChapterRun](../../tests/ChapterRun.luau) walks the whole chapter, [SiteCheck](../../tests/SiteCheck.luau) compares the place with the rules.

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

### B2.5 results (passed)
**Built:** own flashlight, battery and spares; objective line, stall hints and shared journal; the Listener ignores surface noise; spectators stream around their teammates; frame cost per place. Detail: [ARCHITECTURE](../ARCHITECTURE.md) "Equipment, objective and journal, spectators' streaming". Tool: [ClientRun](../../tests/ClientRun.luau) plays the chapter on the client.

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

- **All texts are provisional** (`Config/Journal`), taken from [M8_DESIGN](../M8_DESIGN.md).
- **For the owner to judge:** battery life (5 min of light, first battery 2 min), 240 s before a hint, wording, place and size of the objective line.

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
| Frame rate | 60 FPS in every place, also with the light on ([ARCHITECTURE](../ARCHITECTURE.md) §9) | Direct measurement, focused window |
| Patch file | Rebuilds `M8Chapter` from the file: 240 instances, 0 differences | Simulated |

**Fixed here:** corridor glass kept glowing with its circuit off; the evidence could not be set down on the generator cabin's floor and the horn hall's catwalk; the Listener was audible through the rock; with the landing passage open he stood still instead of walking the long way west; on phones the objective covered the battery line and a row of the terminal.

**Not tested:** four players; the same user really rejoining; a real phone; real latency; anybody who does not know the chapter.

**Left open on purpose** ([ROADMAP](../ROADMAP.md) "Open after M8-B1"): a player who refuses to board or leave (18), late arrivals (20), monster fairness (1 to 7), the Listener's snags (8), all wording, no lift sound, the terminal (C2).

**For the owner to judge:** the questions at the end of the [guide](../m8_b2/PLAYTEST_GUIDE.md).

### B2 closeout (#087)
Technically accepted and closed on 2026-12-24 after the owner's own expedition and a final regression: [ACCEPTANCE_087](../m8_b2/ACCEPTANCE_087.md).

## M8-C1a step 1: an ordinary night (2026-12-24 to 2026-12-25, #088B to #094)
Closed technically by #094. Horror validation by people: **not passed**. Results: [m8_c1a/RESULTS](../m8_c1a/RESULTS.md). State of the table when the phase closed (written in #091; "answer 5" and the coats are provisional since):

| Checkpoint | State |
|---|---|
| C1a.0 to C1a.5 | Built and checked. C1a.4b (Between the Coats, refined once): **the owner's second playtest is postponed (#090)**, not finally accepted. [Playtest](../m8_c1a/PLAYTEST_COATS.md) |
| C1a.6 chases, perches, windows, body | Measured, defects repaired. **Perches: answer 5, built and checked with one client (#091)** |
| C1a.7 robustness and regression | Done, the saved file included: specs 305 of 305, the whole chapter without her in 279 s. A last reading found a co-op exploit (in and out of a closet kept a hunted teammate safe for good), repaired and confirmed with two real clients. After answer 5 the affected chases and the 30 minutes ran again; the two-client scenes did not |
| C1a.8 the horror test | **Prepared, not held.** The owner's first solo try (#091): "hide and nothing else", too bright. [Guide](../m8_c1a/HORROR_TEST.md), new darker file, log reader |
