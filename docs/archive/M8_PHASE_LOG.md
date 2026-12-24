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

## M8-B2: finished steps (2026-12-24, #083 and #084)
Moved from CURRENT_MILESTONE at the end of B2.4.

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
