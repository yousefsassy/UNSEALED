# UNSEALED — Roadmap

One milestone at a time, in focused fresh sessions (one per substantial phase; see CLAUDE.md). Status values: Not started / In progress / Done / Blocked.

**Platform priority (owner, 2026-12-07):** the vertical slice (M0–M7) targets desktop. Mobile testing and optimization move to the MVP and do not block M1–M7. Existing mobile controls are kept. Multiplayer, security and desktop performance testing stay mandatory.

**Platform for M8 (owner, 2026-12-22):** M8 is accepted on desktop; new interactions are touch-ready and get one phone-simulator check per type. Mobile is required for release.

**Multiplayer testing (owner, 2026-12-07):** during slice development the default multiplayer check is a 2-player local Studio test with reduced graphics quality, while CPU, RAM and GPU memory are monitored. A full 4-player test is still required before the vertical slice is release-ready; it runs only in a stable test environment and with the owner's explicit approval. Expeditions stay 1–4 players: this changes how we test, not what we build.

| # | Milestone | Scope | Status |
|---|---|---|---|
| M0 | Foundation | Toolchain, Rojo sync, docs, bootstraps, first-person camera, place checkpoints | **Done** on 2026-12-07: all 13 criteria passed (DEVLOG). The initial commit waits for the owner's approval. |
| M1 | Player and interaction | Crouch/walk/sprint noise tiers (no stamina), replicated flashlight, validated remote pattern, ProximityPrompt→UI pattern, graybox test room | **Done** on 2026-12-07: all blocking criteria passed, 2-player check passed (owner), mobile sprint toggle Deferred to MVP (DEVLOG). |
| M2 | Graybox facility | About 5 handcrafted rooms (corridor, power room, vault chamber, freight elevator) and the lighting/atmosphere baseline from VISUAL_DIRECTION | **Done** on 2026-12-07: built and verified; west-door jamb snag fixed; 2-player regression passed; canonical checkpoint `UNSEALED_M2_AFTER_FIXED.rbxl`. 4-player test **Deferred to M7** (hardware limitations). Owner's visual review **pending** (DEVLOG). |
| M3 | Electrical restoration task | Server-validated wire-routing puzzle and breaker; authorizes the vault | **Done** on 2026-12-08: all 3 criteria passed (solo and 2-player); owner approved. Canonical checkpoint `UNSEALED_M3_AFTER.rbxl`. Truly simultaneous breaker activation is Untested. 4-player test Deferred to M7; mobile Deferred to MVP. Puzzle completion time (30–60 s) is a playtest target, not yet measured with new players (DEVLOG). |
| M4 | Vault and artifact roll | Vault state machine, cinematic opening, loot roll and specs, reveal, pickup | **Done** on 2026-12-08: all 4 criteria passed (solo and 2-player); owner approved, including the 5 custom artifact models. Canonical checkpoint `UNSEALED_M4_AFTER.rbxl`. Artifact effects are not implemented. Late-client sync **Untested**, deferred to M7; 4-player Deferred to M7; mobile Deferred to MVP (DEVLOG). |
| M5 | The Listener | NoiseService, Listener states (Dormant, Listening, Investigating, Hunting, Lost), warning cues, counterplay | **Done** on 2026-12-09: all 4 criteria satisfied (solo and 2-client; qualifications in the M5 acceptance list below); owner accepted the visual and general gameplay quality and passed the 5-point manual listening check. Canonical checkpoint `UNSEALED_M5_AFTER.rbxl`. Breaker and vault machinery audio deferred to M7. DEVLOG M5 entry. |
| M6 | Extraction and round loop | Freight-elevator extraction, results screen, spectate-on-death, round reset. **Vertical slice complete.** | **Done** on 2026-12-12: the owner accepted M6 REPAIR2 (61 / `2562:03d15212`, repair `2c2dadb`) after a human playtest the owner reports completing (#065). Natural duration about 1 min (owner report); the 5–8 min target is deferred to future content (DECISIONS). Canonical checkpoint `UNSEALED_M6_AFTER.rbxl` (byte copy of REPAIR2). Tests: 140/140 specs on the frozen M6 code (#049); the movement-audio repair by a solo engine check in M7 (#058) and the flashlight repair by a real 2-client retention test on REPAIR2 (#060), and both by 149/149 specs after their cherry-pick into M7 (#061); specs were not run on REPAIR2 itself (DEVLOG). |
| M7 | Slice polish and review | Audio/lighting pass, desktop performance, solo and 2-player playtests, full 4-player test (stable test environment; includes the deferred M2–M4 checks), late-join vault sync (M4), the visual backlog below, go/no-go; third-person spectator camera (approved design change, #059) | **Suspended** on 2026-12-22 by the owner; P1 to P2 done, P3 rooms accepted up to #076, vault art, P4 and P5 **not done** (list: "M7 obligations: suspended, not done" below). History: P2 implementation complete (#062, #063); third-person spectator approved (#060); P3 direction provisionally approved, PowerRoom Option D approved (#067); facility lighting approved (F1–F3, #068); Blender PowerRoom pilot (#068) approved as a foundation; refinement pass R2 (19 assets, 92 MeshParts, 23.8k tris) approved for integration (R1–R9, #069); kit uploaded privately and integrated into M7_WORKING; technical integration approved, final art not approved (#069, checkpoint `UNSEALED_M7_P3_KIT_INTEGRATED.rbxl`); material pipeline study done and approved (#070, Q1–Q8); material library v1 built and validated in Blender (#071, [M7_P3_MATERIAL_LIBRARY](M7_P3_MATERIAL_LIBRARY.md)) and approved as the production foundation; PowerRoom material integration (#072) done and saved in M7_WORKING, accepted as the production foundation (#072D); PowerRoom composition (#073, [M7_P3_COMPOSITION_073](M7_P3_COMPOSITION_073.md) §8) approved as built; final PowerRoom artistic acceptance pending #074 lighting ([M7_P3_LIGHTING_074](M7_P3_LIGHTING_074.md) §8, approved and integrated; technical checks passed; **PowerRoom pilot finally accepted by the owner after a human playtest, 2026-12-20**, checkpoint `UNSEALED_M7_P3_POWERROOM_APPROVED.rbxl`; spectator camera repair (#075A) accepted by the owner 2026-12-20, checkpoint `UNSEALED_M7_P3_CAMERA075A_APPROVED.rbxl`; #075B, MainCorridor and ServiceTunnel, **accepted by the owner as built after a human playtest, 2026-12-21**, checkpoint `UNSEALED_M7_P3_CORRIDORS075B_APPROVED.rbxl`; #076, Freight Elevator and Security Antechamber, **accepted by the owner as built, closed 2026-12-23**, checkpoint `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`). Open items: see [CURRENT_MILESTONE](CURRENT_MILESTONE.md) |
| M8 | Chapter 1 playable foundation | A complete rough Chapter 1 from arrival to escape, graybox and placeholders. Phases, criteria and checks below; design in [M8_DESIGN](M8_DESIGN.md) | **In progress:** M8-A closed on 2026-12-23. **M8-B1 accepted by the owner and closed on 2026-12-24 (#081)**, checkpoint `UNSEALED_M8_B1_GRAYBOX080_APPROVED.rbxl`. **M8-B2 technically accepted by the owner and closed on 2026-12-24 (#087)**, checkpoint `UNSEALED_M8_B2_APPROVED.rbxl`, record [ACCEPTANCE_087](m8_b2/ACCEPTANCE_087.md); it is not creative acceptance of the current gameplay. **C1a step 1 since 2026-12-24 (#088B):** closed technically on 2026-12-25 (#094, [results](m8_c1a/RESULTS.md)); the human horror test is **not passed**, perches and Between the Coats are provisional. **Next: C1a step 2, S2.0 and S2.1, then Pause 1** ([brief](m8_c1a/STEP2_BRIEF_094.md)) |
| M9 to M12+ | After M8 | Infrastructure, Chapter 1 production, release readiness, growth: see "After M8" | Not started |

**Reviews still pending:** the owner's/reviewer's visual reviews of M2 and M3.

## M8: Chapter 1 playable foundation
Approved plan: [M8_STRATEGIC_PLAN_077B](M8_STRATEGIC_PLAN_077B.md) (frozen). Working design: [M8_DESIGN](M8_DESIGN.md).

### Phases (one or more fresh sessions each)
| Phase | Content | Gate |
|---|---|---|
| **M8-A** | Documentation and #076 closeout | **Closed 2026-12-23** |
| **M8-B1** | Coarse, disposable blockout of the whole chapter, both exits; navigation checks | **Closed 2026-12-24:** the owner walked #080 and accepted layout, geometry, architectural identity and provisional navigation |
| **M8-B2** | Chapter facts, items, locks, journal, objective, checkpoints and returns, zones | **Closed 2026-12-24 (#087):** technically accepted after the owner's own expedition and a final regression ([record](m8_b2/ACCEPTANCE_087.md)) |
| **M8-C1a, step 1** (**closed technically 2026-12-25, #094; human horror validation not passed**) | An ordinary night: the Mourner, sight, patrol errands, closets, disturbances, pursuit; prototypes for perches and stairs. No scenes | **Horror test** (criterion: [proposal](M8_CREATIVE_PROPOSAL_086.md), section G): **not passed.** The owner lets step 2 begin all the same (#092, #094); its open questions move to the house playtest |
| **M8-C1a, step 2** (**S2.0 and S2.1 technically done 2026-12-25, #095; waits at Pause 1 for the owner's ear and playtest**, [guide](m8_c1a/PLAYTEST_PAUSE1.md). S2.2 not authorised) | The duet: piano repair, clues, duet, break-in, recognition | **House playtest:** friends, uncoached, solo and together. If the house does not work, stop and fix it |
| **M8-C1b** | The compound: gatehouse, **generator**, tapes, **seal**, and the events there | **Surface playtest:** the whole surface act, uncoached, solo and together |
| **M8-C2a** | The Listener's world: Gallery and horns, "He answers", Listener changes. The B2 terminal still opens the doors | Friends play it uncoached, solo and together |
| **M8-C2b** | The desk: terminal design review first (below), then terminal, Archive, vault staging | Same |
| **M8-C3a** | Three escape states, return, broadcast, her response, gate | Same; M8's mandatory content is complete |
| **M8-C3b** | The Listener on the surface, two threats, the full reunion in placeholders | Only if C1 to C3a pass; not required for M8 |
| **M8-D** | Whole chapter: solo, real 2 and 4 players, latency, softlocks, unfamiliar groups | M8 exit |

**Order approved in #086C.** The content of each phase is provisional until its own plan is approved; [M8_DESIGN](M8_DESIGN.md) stays the authority and no phase is authorised by this table. **Older entries that say only "C1" or "C2":** open items 1 to 7 and 17 belong to C1a, item 8 to C2a, the terminal review to C2b, generator and seal to C1b.

This replaces "whole graybox, then all systems, then testing". People play from C1 on. After uncoached playtests, decide whether the map needs more places, and expand only for a demonstrated purpose.

### Creative quality requirements (owner, #087)
From the owner's B2 playtest ([record](m8_b2/ACCEPTANCE_087.md)). They guide building and playtesting in every phase from C1a on. **They add no mechanic and change nothing approved in #086;** a phase that cannot meet one with its approved content reports it to the owner.

1. Players understand objectives from the environment, not only from developer notices.
2. Real variety: observation, deduction, experimentation, physical mechanisms, investigation and cooperative decisions.
3. Environmental events interrupt and transform ordinary exploration.
4. Horror encounters develop tension. They do not merely interrupt fetch quests.
5. Puzzles and story discoveries reinforce each other.
6. Temporary prompts are fine for development and are never mistaken for finished gameplay.
7. The duration targets stay hypotheses until people have played. No artificial padding.

Aim for the quality of original survival and cooperative horror games, without copying their puzzles, places or mechanics. **Monsters, atmosphere and art on top of the B2 interaction loop do not meet this.**

**At every playtest gate, ask:** could testers say what to do and why with the notices hidden? What did they work out, rather than fetch? What interrupted them, and did it change their plan?

### Technical and human validation of C1a (2026-12-25)
Kept apart on purpose: nothing in the left column says anything about fear, fairness or understanding.

| Technical (specs, simulated, two local clients) | Human |
|---|---|
| Specs 305 of 305; the chapter without her in all three endings; 30 minutes with her; the Listener's eleven one-player scenarios. Since then the duet (#095, [RESULTS](m8_c1a/RESULTS.md) "C1a step 2"). **Open: two real clients on the code after answer 5, and with the duet** (items 1 and 15 below); step S2.3 waits for it | **Not passed.** So far only the owner's own solo sessions: Between the Coats, first version (#089); the perches and one try of the horror test (#091): "Hide and nothing else"; the darker night (#092): its darkness approved |
| Provisional: Solution 5 (perches), Between the Coats | Moved to the house playtest: does she matter beyond hiding; is a death understood; does the darkness make the flashlight useful; the coats, refined version |

### C2: Security Terminal design review (owner, #084A)
Before the final terminal is built, C2b answers these and the owner decides. Direction and open ideas: [M8_DESIGN](M8_DESIGN.md) §5.1. The agent challenges the ideas independently and does not simply build every suggestion.

1. What the computer was for in the listening station.
2. Which functions are mandatory, which optional.
3. How it connects physical exploration with the investigation of the story.
4. Whether the electrical allocation stays, is simplified or is removed. If it goes, the Records and Gallery doors need another opening rule, and the softlock search and the place check run again.
5. Its relationship with the Records Archive, the Listening Gallery and the vault.
6. Cooperative play, and full access when playing alone.
7. Vulnerability and tension while somebody operates it.
8. A believable, immersive and original computer interface, with its desktop and phone checks.
9. Replayability and variation of its puzzles.

### Graybox validation list
All route results so far are paper checks and stay preliminary until these pass in the real graybox ([M8_DESIGN](M8_DESIGN.md) §7.5).

| Check | When |
|---|---|
| Navigation: both monsters and players can walk every route; no gaps, traps or unreachable floors | B1: passed, simulated; accepted as provisional (#081) |
| Every state with doors, shutters and shortcuts actually set, driven by an automated run | B2, C3a |
| Occupied rooms: a monster patrolling, searching or hunting in each room of each route | C1, C2, C3a |
| Split parties: players on both sides of every shutter; one below while others surface | C3a |
| Deaths, wipes, returns, disconnects and rejoins at every step, including the evidence carrier | B2, C3a, D |
| Lethal encounters under realistic latency: normal, +150 ms, +300 ms, with jitter. Every catch must still give its full warning on the victim's screen | C1, C2, D |
| Real people, uncoached, solo to four | C1 onward |
| Perches she cannot reach (porch roof alone, roofs as two): indefinite avoidance, separate from map escape ([list](m8_b1/REVISION_080.md)) | C1 |
| Endless pursuit over the two house stairs, also when players break line of sight | C1 |
| Parlour windows: intact, authored break-in, and any player traversal afterwards | C1 |
| Parlour exits: real warning time, reactions and crowding. Neither is safe by distance alone | C1 |

A route that fails is changed in the layout or the escape data, not excused.

### Open after M8-B1 (owner, #081: keep all of these; do not downgrade or drop them)
Accepting the graybox settled none of these. Each item is closed only by the phase named, with evidence.

| # | Item | Status now | Phase that must settle it |
|---|---|---|---|
| 1 | Mourner: rooftops and other raised places she cannot reach ([list](m8_b1/REVISION_080.md)) | **Closed in C1a.7b (owner, #091):** lower jump, three geometry edits, higher reach, players pass through one another. Left: six cracks at ground level or on the upper floor ([RESULTS](m8_c1a/RESULTS.md)). Kept **provisionally** (#094). **Two real clients still to run (test A1)** | **C1**, done but for that; before S2.3 |
| 2 | Rooftop silhouettes are solid; the #080 plan said not solid. They add perches (tower, stacks) | Accepted deviation, open | **C1**, with item 1; final shapes M10 |
| 3 | Pursuit loop over the two house stairs, possible endless kiting | Measured in C1a.6 with a scripted runner ([RESULTS](m8_c1a/RESULTS.md)). Stairs: with human delays caught in 4 of 5 runs, after 10 to 42 s. She waits once a hunt where she lost somebody after two rounds. **Endless today:** round the store shed and the fuel tank; for somebody who watches her also the machines and the dining table. Options wait for the owner | **C1** |
| 4 | Parlour escape fairness, solo and multiplayer. Neither exit is proven safe | Open | **C1**; four players in **D** |
| 5 | Piano encounter: visibility, warning cues, and the lantern post she stands in front of | Open | **C1**; final look M10 |
| 6 | Piano encounter when the players are separated | Open, no rule written | **C1**; four players in **D** |
| 7 | Parlour windows: intact, broken, and whether players may climb through | Open; both are plain openings now. Data for Step 2 from C1a.6: with both open she caught the runner in 2 of 5 runs, with only the garden window in 4 of 4 ([RESULTS](m8_c1a/RESULTS.md)) | **C1** |
| 8 | Listener snags on some door and furniture corners | Unresolved. B2.6 regression (one real client, 60 FPS): he recovers or gives up by his own rules, nothing breaks. Places: beside his workstation desk (−62, −53), the grated link (−98, −93; −94, −88; −96, −86), and the first landing of the maintenance stair (−114, −47), where he stops climbing. He reaches the other rooms tried; not the archive (his 9-stud body does not fit, by design) or his safe zone. Not tried: silent room, inside the vault | **C2**, real Listener at a normal frame rate |
| 9 | Lift car rails: a player can squeeze through | **Closed in B2.4** (simulated input, one real client): closed sides on both cars; 22 attempts, none got out | Done |
| 10 | TEST ladder and `TestCatch` blocks | **Closed in B2.4:** removed after the lift passed its tests | Done |
| 11 | One-way entrance: snowbank, raised walls, invisible `WallTopStop` | Provisional; **re-tested in B2.6** on a two-client server: 14 attempts back out, sprinting and jumping (simulated input), none got over | Real people from **C1**; final look M10 |
| 12 | Door permissions and progression rules | **Closed in B2.3 and B2.4** (simulated; two real clients for the one-way doors) | Done |
| 13 | Seal shut behind the lift: accepted in principle if it reopens reliably, stays in sync for all players and never traps anyone for good | **Built and tested in B2.4** with one and two clients: reopens for the ride up, traps nobody | Split parties in **C3a** |
| 14 | Frame rate and light count (68 lights in the place) | **First measurement passed in B2.5:** 60 FPS in all 26 places at Level 21, solo, this PC; again in B2.6 on the final build, also with the flashlight on; no zone lighting needed ([ARCHITECTURE](ARCHITECTURE.md) §9). **New in C1a.7:** below about graphics level 15 Roblox lights the yard like a grey day ([pictures](screenshots/M8_C1A/night_brightness.jpg)), so weak PCs and phones would not see the night | Again with the surface art, the night at low levels too; **D** full |
| 15 | Real multiplayer | Two local clients passed in B2.2 to B2.6 and, with the Mourner and up to 365 ms of delay, in C1a.7. **Not repeated since jump height and player collisions changed in C1a.7b (test A1, open for lack of memory)**; four players and a real rejoin of the same user are untested | Two clients in every phase from **B2**, A1 before S2.3; four real players in **D** |
| 16 | Chapter pacing: road, terrace, maintenance stair, horn hall | Untested | **C1** to **C3a**; whole chapter in **D** |
| 17 | Mourner's body size; how the Listener comes up | Body measured in C1a.6: 5 wide and 9 tall is the largest that still reaches every place in the house. Still provisional | **C1**; **C3b** |
| 18 | One player refuses to board, stays away from the gate or keeps the evidence: endless waiting (#083) | Open multiplayer risk; B2 is strictly cooperative on purpose | Policy before **C3a**; proven in **D** |
| 19 | A player whose first character load fails waits for the next expedition (#084) | **Closed in B2.6** (two real local clients, injected failures): one more try after 5 s, free; a second failure is final | Done |
| 20 | A player who arrives late waits for the next expedition, which is long in a chapter (#084) | Open by design (M6 rule) | Settle before **D** |
| 21 | Progress is hard to understand without the notices. Worst: the station map's bearing, and the clearance in the Listening Gallery (the owner's "Listening Room") (#087) | Found by the owner in the B2 playtest. The B2 stand-ins stay until replaced | Map in **C1b**; bearing and horns in **C2a**; clearances in **C2b**. Notices hidden at every playtest gate |
| 22 | The loop "collect, carry, activate, unlock" dominates; the chapter feels lifeless (#087) | Creative risk. Not a B2 defect | Every phase from **C1a**, against the requirements above; whole chapter in **D** |
| 23 | B2 leftovers that had no number: which corridor lamps fail in Blackout, no lift sound, all texts provisional | Provisional | Lamps **C3a** and lift sound **M10** (both proposed); texts with the narrative work before final texts |
| 24 | A dead player who watches a teammate sees only the inside of the shut door while that teammate hides | Found in C1a.7; fair, but nothing to see. Not a defect of the closets: the watching view was approved without them (#049) | **C1**, owner's choice |

## After M8 (order confirmed by the owner; numbering and detailed scope are recommendations)
| # | Milestone | Content |
|---|---|---|
| M9 | Game infrastructure | Plain safe lobby, parties to four, expedition selection, travel both ways, saved progress, unlocks, basic Evidence Archive, extensible reward records. Player data already has room for owned cosmetics. No shop |
| M10 | Chapter 1 production | Suspended M7 art in the new layout, entities, animation, cinematics, original music, sound, full finale. Also the first few cosmetics, if approved |
| M11 | Release readiness | Mobile, four players, latency, performance, progress integrity, accessibility, maturity rating, permissions, uncoached playtests. **Decision point: the cosmetic set for the first public release** |
| M12+ | Growth | Chapter 2 production, wider customisation, the complete economy and shop, mastery and challenge modes, further replay features |

- **Kept only during a run:** keys, batteries, music box, puzzle state, reserve, checkpoint. **Saved to the account:** chapters finished, evidence and artifacts found, documents read, unlocks, cosmetics. Rewards are granted once per run id.
- **Chapter pipeline:** concept and story, graybox, gameplay, human playtests, art, integration and release checks. Chapter 2 gets a story outline early and no map work until Chapter 1 and M9 are validated.
- Whether Chapter 1 is released before Chapter 2 is finished stays a later decision.

## M7 obligations: suspended, not done
Vault room art and the older vault polish list; machinery audio (needs real licensed recordings, synthesised ones were rejected) and soundscape; final validation with 3 to 4 players, real two-way latency and jitter, switching between two living agents while spectating, cold asset cache, client memory and a full spec rerun; hunts and vault on the final lighting; the conduit strip visible to spectators (G6); the flashlight at low graphics quality; teammates' flashlights staying level; a hunt that once failed to start; unexplained memory growth of about 7 MB over five resets; the owner's visual reviews of M2 and M3; mobile. Details stay in the M7 sections below.

## Later ideas (the old MVP track, superseded as a sequence on 2026-12-22)
Kept as ideas, no order: generator, instability, 2 more tasks, 2 more entities, 6 artifacts, 3 vault types, Director v1, downed/rescue, Remote Operator, intro. Mobile, saving, lobby and teleport moved to M8 to M11 above.

## M7 visual polish backlog (from M4; not implemented)
- The containment chamber is excessively dark.
- Excessive red lighting washes out artifact materials.
- Improve the pedestal's geometry and material quality.
- Improve the visibility of dropped artifacts.
- Reduce excessive Mirror Heart reflections.
- Improve the readability of its red seams.
- Improve the readability of the First Seal carving.
- Revisit the artifact revelation lighting.

## Acceptance criteria

### M0
1. Tools are installed and their versions recorded.
2. A verified local backup of the original place exists.
3. Rojo is connected to place `123215732655467`.
4. The managed containers and bootstraps appear in Studio.
5. A controlled source edit syncs into Studio.
6. Studio-owned objects survive the sync.
7. Both bootstraps run in a playtest.
8. The camera is locked to first person.
9. There are no project runtime errors.
10. `selene` and `stylua --check` pass.
11. The docs exist.
12. A verified post-M0 place checkpoint exists.
13. The DEVLOG and ROADMAP reflect the real results.

### M1
- Crouch, walk and sprint speeds come from config.
- The server derives the noise tier itself and ignores client claims.
- Teammates can see each player's flashlight.
- A prompt opens a UI.
- The server rejects requests that are out of range or spammed. This is shown with a client-side exploit attempt through `execute_luau` on the Client.
- ~~The UI holds up in the mobile device simulator.~~ Deferred to the MVP (platform priority). Layout was checked in M1 anyway; the touch sprint toggle is untested.

### M2
- Every room can be walked from spawn to the vault and the elevator (`character_navigation`).
- Screenshots match the VISUAL_DIRECTION lighting recipe.
- `rbx-scene-analysis` reports the place within budget.

### M3
- Solving the puzzle sets the vault to `Authorized`.
- A wrong solution sent through remotes is rejected.
- Two players can work the panel without desync (manual test).

### M4
- Over 100k rolls, the tier rates match the config within ±0.5%.
- The same seed always gives the same result.
- The opening sequence plays on every client.
- An artifact can be picked up only once, by a player in range.

### M5
- The Listener reacts to sprinting and machinery, but not to crouching or standing still. **Satisfied** (simulated noise plus real movement, solo; 2 clients).
- A warning cue plays at least 3 s before any hunt (and before the first attack on a retargeted player). **Satisfied:** 3.00 s logical lead measured live; the owner confirmed by ear that the warning is clearly audible. Qualification: the 3 s is server time; the client-perceived lead is shorter by network latency (+0.25 s latency: 0.53 s of the 0.8 s windup left; +1.0 s: Telegraphs expired, Warning still played). Tested on a local connection only; high-latency fairness is M7.
- It loses its target within the configured time. **Satisfied** (HuntEvidenceTimeout 6 s, LostSearch 12 s; solo and 2 clients).
- No death happens without a warning first. **Satisfied for the deaths observed** in tested scenarios (solo, 2 clients, retarget, respawn, safe zone). Not proven for 3–4 players, late join or high latency (M7).

### M6
Evidence: [DEVLOG](DEVLOG.md), M6 entry, and [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md) (#046–#050). **Closed (#065, 2026-12-12):** the owner accepted M6 REPAIR2 after a human playtest on private version 10. The owner supplied no per-expedition record, timings or logs, so the qualifications below separate owner acceptance from measured evidence.
- The full loop works solo and with 2 players: spawn → task → vault → artifact → extraction → results → reset. **Verified with injected input and teleported traversal.** Two people also played it online, and accepted it on the #048 build.
- A run takes about 5–8 min. **Not met, target deferred (owner, #065):** the owner reports a natural expedition of about one minute (owner report, not independently measured). The slice content is one task, the vault, the artifact and the return; it is not padded. The target returns with future content ([DECISIONS](DECISIONS.md)).
- 3 rounds in a row run without errors. **Verified on the #046 build only**, with two real clients in one server (success, wipe, success). **Outstanding on the final code:** the last #046 fixes, #047 and #049 came later. **Closure (#065):** accepted by the owner on REPAIR2; whether the owner's playtest ran three expeditions in a row is not recorded (no record supplied).

### M8
1. Unassisted people finish arrival to escape, solo and co-op, without debug tools.
2. An automated test in the real graybox finds no softlock in any allowed order or escape state, including deaths, lost carriers, split parties and disconnects.
3. The Mourner's and the Listener's rules are clearly different, and she never goes below.
4. Returns, wipes, an empty reserve, rejoin and three resets in a row behave correctly, with one charge per return.
5. The melody and every essential story fact can be completed and understood with the sound off, without chat, and after missing a scripted scene.
6. The message is broadcast, she responds recognisably, and the players escape with the evidence.
7. A real four-player run is completed.
8. Several unfamiliar groups play uncoached; time, confusion, idle time, deaths and returns are recorded as diagnosis, not targets.
9. Testers can say who the Mourner and the Listener were.
10. Lethal encounters keep their full warning at realistic latency.
11. Existing specs pass, desktop frame rate holds in the worst view, and the piano, journal, items, hiding and terminal each pass one phone-simulator check.

## M7 backlog from M5 (not implemented; owner approved deferral 2026-12-09)
- Realistic breaker and vault machinery sounds from real, owner-picked, licensed recordings (the synthesised WAVs were rejected).
- Broader facility environmental soundscape.
- High-latency audio fairness (measured: at 1.0 s of added latency both Telegraphs were discarded as expired; no client acknowledgement, by design). **Re-measured #062** at +0/100/200/300 ms server→client: telegraph presentation-to-strike about 0.96/0.88/0.77/0.47 s, warning lead 2.65–3.16 s (ARCHITECTURE "Listener audio"). Timing unchanged; any correction needs owner approval. The 300 ms result is neither confirmed fair nor unfair. **P5:** validate realistic bidirectional latency, jitter and the effective escape window.
- Accessible alternatives to essential audio cues (caption and visual twin for Warning, Retarget, Telegraph). **Implemented #062** (`Client/ListenerCueTwin`, K/V toggles); owner approved wording, colours, defaults and the placement fix (#063).
- Unexplained intermittent hunt-start failure (1 in the first full run; 0 in about 14 later starts; not reproduced, not fixed).
- Minor visual clipping (Listener arms against walls in a few spots) and animation polish.
- Facility lighting and creature visibility (the unpowered tunnel is near-invisible).
- Four-player and late-join testing.
- Real engine streaming verification of the Listener (stream-out was only simulated by removing the model on one client).
- Audio restoration during an active windup (a restore mid-windup restarts the bystander windup sound).
- Runtime animation verification of the reconstructed rig (`M5_ListenerRig_Patch.luau` step 5: clips on the rebuilt rig were not played).
- Full sequential replay of the M2 to M5 recovery patches from a clean checkpoint (only `M5_NavVolume_Patch` and `M5_ListenerRig_Patch` were run, on a copy of M4_AFTER).
- Stale boot warning `ContentId 203785492 ... Asset type does not match` (present since M0; not project-related as far as checked).

## M7 technical repairs from P3
- **Open art item** G6 (Conduit_Cab4 strip in spectator view), from #069. G5 (spectator camera inside the tunnel-door cage lamp) is covered by the #075A repair.
- **Level 8 flashlight close up:** adds almost nothing at 4.5 studs (34.4 to 34.6 luma; Level 21 28.9 to 34.2). Observed; engine cause inferred, no change made.
- **Validation limits, none run:** 3 to 4 players; vault, extraction and Listener hunt on the final lighting; cold asset cache; mobile (deferred to MVP). Teammate flashlight was tested on two clients only. The human playtest covered the PowerRoom at Levels 21 and 8 only.
- **Spectator camera clipping: done in #075A, accepted by the owner as built (2026-12-20).** Design: [ARCHITECTURE](ARCHITECTURE.md) §3 "Visual-only art"; tests: [DEVLOG](DEVLOG.md) #075A.

### #075B: accepted limits, for M7-P5 or the MVP (no work authorised)
- **Texture memory, measurement qualification:** final GraphicsTexture 90.68 MB against 89.84 MB for the previous candidate, Studio Play, Level 21, seven fixed views, a fresh Studio process per configuration. The #075B total of about +6.1 MB (target 8) adds this +0.84 MB to the session-2 measurement (+5.25 MB, 97.59 to 102.84 MB, other views): two measurements, not one A/B from the BEFORE file. Studio only; not measured on a live client or on a cold asset cache (P5).
- **Not run on the final art:** 3 to 4 players and switching between two living agents (P5); the 156 specs (no code changed; rerun in P5); realistic latency and jitter (P5); mobile (MVP).
- **Human playtest:** done by the owner (Manual, scope as the owner reports it). The two-client spectator check was real networked with scripted input, not human.
- **Noted, no change:** in a jump beside the cable tray the spectator camera briefly looks along the tray's cables (not clipped). `L1D_DampConcrete_Roughness` is uploaded but unused.

### Spectator camera: accepted limits, for M7-P5 or later (no work authorised)
- **Bounding boxes:** beside a pilaster the camera can stop short of the visible shaft and step slightly (box 1.15 deep, shaft 0.16). A finer CollisionFidelity on those meshes would remove it; the owner decided not to modify them now.
- **Rare residue in simulation:** 1 clipped frame in 166,000 replayed frames (2,391 before the repair); 0 in 16,205 live frames.
- **P5 tests:** switching between two living agents (three players), 3 to 4 players, realistic latency and jitter. Crouching beside art had 3 camera steps over 4 studs in 25 s, with no control run.
- **MVP:** mobile.
- **Memory on a live client:** 2 to 3 KB per art part is measured in Studio only.

## M7 backlog from M6 (not implemented; owner deferred 2026-12-10, #050)
- Teammate flashlight vertical orientation: another player's beam is drawn from the head along the body's heading and ignores where that player looks up or down, so teammates see it level. **Spectator part done in #059** (the watched agent's beam follows the agent's replayed view on the spectator's client); living teammates still see it level.
- **FlashlightController teammate-character retention (confirmed in frozen M6, #059; repaired #060 as `2c2dadb`, in M7 as `257317d`, #061; stream-out/re-entry Passed, #063):** `watchCharacter` connects to every teammate character and never disconnects, so each client keeps every removed teammate character (8 of 8 over 8 resets, real 2-client test; engine replica of the pattern 8/8 retained, 0/8 when disconnected). Bounded: one character per teammate per expedition per client.

- **Lift car rails (found in M8-B1, 2026-12-23; simulated, 5 of 5):** a player jumping against the side or back rails of the freight lift car can squeeze through into the 2-stud slot outside it. Confirm with a human at a normal frame rate, then close it (an invisible collider on the car sides). Hidden for now by the blockout's TEST blocks.

## M7-P1 findings carried to P2 (#054 / #055; all unconfirmed, none is a verified defect)
Priority order. No new production-adjacent test hooks are authorised: P2 first evaluates existing service interfaces, isolated specs, controlled harnesses and multiplayer scenarios; a hook needs a separate design proposal and owner approval. If the vault door proves defective in M6, it follows the separately approved M6 repair process.
1. **Real E hold at the vault door did not open it in P1** (injected key input, 1.9 s holds from about 6 and 10 studs, agent teleported; the same door opened through the `VaultTest` hook, and the 1.5 s hold has not been tried naturally). Highest P2 priority. Reproduce through natural gameplay before proposing any repair; not a confirmed defect.
2. **C1 late join at `Opening` and `Taken`**: Passed in #059 (real 2-client, door and Take by hook). Earlier: untested. `Open` passed (door, artifact, light brightness and placard equal on a late client; hook-driven). See also "Four-player and late-join testing" above.
3. **C2 non-participant refusal** at terminal, junction box and breaker: **Passed in Expedition (#063)**, real 2-client; the server received each late joiner's trigger, refused it and changed no state; the participant passed from the same spots.
4. **C3 competing breaker requests**: **Passed (#063)**, two real clients, both requests sent before either saw the result (arrivals 17 ms apart, two server frames; not the same frame): one transition, one refusal (`state`), one noise event.
5. **Lua heap growth of about 7 MB across five resets** (872.9 to 879.8 MB, Studio, solo; instance counts stayed flat at 59,607): a question, not a confirmed leak.
6. **Nine unparented instances attributed to ListenerService** by `GetUnparentedInstancesAsync`: ownership and lifecycle unverified; not a confirmed leak.
7. **Remaining performance measurements**: standalone-client FPS and frame times, GPU time, 2-player network traffic, spectating and a Listener pathfinding cost beyond the server heartbeat samples. The unfocused-Studio idle figure (about 5 FPS, 200 ms frames) is invalid for gameplay performance comparison.
8. Stale `ContentId 203785492` warning: low priority (already listed under "M7 backlog from M5").

## M6 known limitations (open; to resolve in later M6 phases or M7)
Resolved in #043: the admission slot of a departed player, the misleading non-participant refusal reason, two resets and seeds on first join, and the unsaved `CharacterAutoLoads` in M6_WORKING.
Resolved in #045 (P4): Results anchoring, audio isolation, the vault timeline revealing during Results, and the debrief presentation of extracted agents.
Resolved in #046 (P5): movement input in Results, the spectator countdown, the no-target blackout, artifact drops after Results begins, the weak-key audit (`accepted` is now strong; `departing` stays weak on purpose), late join during an expedition (streaming and camera), the dropped artifact's prompt hidden by the body, and narrow-window truncation.
Resolved in #047: a spectator's camera and hearing cutting back to the own corpse during the Results fade.
Resolved in #049: the spectator's free look (the view is now the agent's own) and the eye point ignoring the agent's crouch.
- Locked spectator view (#049): the view runs about 0.2–0.3 s behind the agent (local test). The flashlight beam does not follow the agent's pitch (see "M7 backlog from M6"; the spectator part is resolved in #059, which also replaces the first-person viewpoint with the M7 third-person camera). A modified client can send false angles for itself; only its spectators' view is affected.
- An artifact dropped by a carrier's death just before Results (a legitimate expedition drop) lies in the world under the debrief until the reset.
- The dropped artifact's prompt can show through a thin wall within its range; the server refuses the Take.
- Not runtime-tested: a same-user rejoin during an expedition (the Studio test API gives each added client a new user). The living non-participant gate was runtime-tested for the vault door, Take, the lift lever, noise and the `Interaction` remote, and for the terminal, junction-box and breaker prompt triggers in #063.
- Lift lever (P2): the physical E-hold through the engine prompt works with injected key input (#046); a hold by a human is still **Manual**. The 1 s hold is client presentation and is not timed by the server, like the breaker and vault holds. Standing pressed against `LiftControlBox` (about 1 stud away) hides the prompt, because the box blocks the engine's line of sight; one step back shows it.
- Extracted agents keep `Agent = Alive` during Results; the personnel outcome is in the replicated `Results` record, which the debrief shows.
- Spectating (P3): switching between several living targets was spec-tested only; two clients give one target at most (live multi-target check in M7). Gamepad L1/R1 and the touch buttons are **Untested** (desktop keyboard only; mobile is MVP). With no target, the camera keeps its last (possibly destroyed) subject behind the blackout, because the engine ignores a nil subject. Spectators hear from the target's position.
- Input uses `ContextActionService` like every controller; the current Roblox guidance prefers the Input Action System, which needs the `PlayerScriptsUseInputActionSystem` Workspace setting (a global change, not authorised). Candidate for M7/MVP review.
- Studio test processes that vanished in #043–#045: the development PC has no pagefile, and Windows logged memory exhaustion with Studio crash records at several of those times (#046). Matching each drop to a session is inferred. One test client also failed to load Roblox's own top bar, so the reset button could not be disabled there; a reset would count as a death. A movement cheat could reach the cage, because characters are client-owned; nothing persistent can be gained in the slice.

## MVP backlog from M5
- Mobile testing and optimization (the slice targets desktop).

## Deployment prerequisite (before any publish; owner action)
- Set `Players.MaxPlayers = 4` (the place still has the default, 60). M6 caps the roster at 4 and makes extra players wait, but a full server should not admit a fifth player at all.
- Grant the published experience access to the private audio assets (18 Listener WAVs, owner account) and verify the permissions of every other private asset: 15 Listener meshes and the albedo image, 9 animations, M4 artifact meshes.
