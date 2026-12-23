# M8 strategic handoff (#077A)

Status: planning in progress, nothing approved for implementation. Written 2026-12-22 at the end of the first #077 session. This file is self-contained: it holds the vision, the audit, the decisions, the proposals and the exact continuation point. The owner's own words are verbatim in the appendices; where a summary here differs from them, the appendices win.

**Authority labels used below**
| Label | Meaning |
|---|---|
| **[CONFIRMED]** | The owner stated it as a decision |
| **[DIRECTION]** | The owner's preferred creative direction; not final canon |
| **[EXPLORE]** | The owner asked for this to be explored, compared or evaluated |
| **[REC]** | Claude's recommendation or assumption. Most were **not yet shown to the owner** |
| **[OPEN]** | Unresolved; needs the owner |

---

## 1. Where things stand in one minute
- The owner reset the project's direction: gameplay first, a complete Chapter 1 before more art. M7 art production is suspended.
- #077 is the strategic planning for the new milestone M8. The audit is done and four decision areas were put to the owner. The owner's long answers added major new design work: the Mourner's melody sequence, the vault as climax, the changing escape, the possible two-monster finale. That work has **not** been turned into a finished plan.
- No code, place, GDD, ROADMAP or decision-register change has been made for M8.
- Next: finish the strategic plan in Plan Mode and present it for approval (section 12).

## 2. Decision register

### 2.1 Confirmed by the owner
1. **Strategy.** Gameplay before graphical polish; complete expeditions before perfect rooms; grayboxing before artistic production; meaningful exploration before decoration; human gameplay validation before expensive polish; reusable systems before location-specific ones. Reason: the owner's friends rightly pointed out that too much time went into the look of a small environment before the game was engaging.
2. **M7.** Suspend the remaining artistic production and vault polish. Record unfinished obligations without marking them complete. Preserve all useful work and every approved checkpoint.
3. **Identity.** An original narrative-driven cooperative survival horror game for 1 to 4 players. Not primarily an extraction shooter.
4. **Inspirations, principles only; never copy worlds, characters, maps or assets.** The Mimic: environmental riddles, exploration, locked places, co-op horror. Outlast Trials: co-op objectives, replayable expeditions, progression. Resident Evil: interconnected spaces, inventory, puzzles, corporate mystery. Silent Hill: psychological horror, atmosphere, emotionally meaningful monsters.
5. **Structure.** Safe social lobby → surface location → discovery of the seal → underground descent → expanded underground facility → chapter finale → escape → lobby → later expeditions.
6. **The surface is a substantial playable area,** not a cinematic introduction. The existing underground facility is one sector of a larger chapter.
7. **Players arrive virtually unequipped** and must search, investigate and earn their way down. Flashlights need working batteries; finding a flashlight does not guarantee power.
8. **Gameplay content wanted:** distinct keys with logical purposes, locked doors and restricted areas, riddles on walls, documents with clues, environmental investigation, mechanical and electrical puzzles, items found by exploring, several connected puzzle chains, hidden discoveries, co-op problem solving, monster encounters throughout. Difficulty comes from reasoning, exploration, resources and threat, never arbitrary solutions or repeated fetch quests.
9. **Objective overlay:** minimal; guides the next goal without revealing solutions.
10. **Protagonists** are former company employees investigating the company's wrongdoing.
11. **Monsters** each have an identity, personality, history and narrative purpose. Players should learn who they were, why they changed and what happened to them, and feel fear and understanding together. Each has distinct behaviour connected to its backstory.
12. **A distinct surface monster** that cannot follow players underground. **The Listener stays** an important underground threat.
13. **Catches are instantly lethal,** with a unique face-reveal screamer per monster when it catches someone. Otherwise avoid constant jump scares and predictable event spam.
14. **Death rule prototype: Option A, shared team reserve** (approved as the *initial prototype*; numbers provisional). See section 6.
15. **Vault.** It always holds guaranteed primary evidence. Recovering it and escaping is the primary objective. Essential story progress never depends on randomised loot. The existing random artifact system is preserved. No randomised progression gates, mandatory grinding or paid randomised rewards.
16. **Opening the vault starts a distinct final act** instead of ending the expedition. The physical map is never randomly rearranged as a whole; geography and player knowledge are preserved.
17. **Every escape scenario must be solvable, navigable and fair** for 1 to 4 players.
18. **#076 is accepted** (answer "Accepted, close it"). Closeout is authorised only *after approval of the M8 strategic plan*. Not executed (section 8.2).
19. **Never monetise recovery credits or revives.** Monetisation favours optional cosmetics, never survival advantages.
20. **No invented map size or playtime requirement.** The complete economy and lobby are later milestones. Final audio, animation, cinematics, models and music composition are later.
21. **Mythology is not final.** Company, conspiracy, incident, experiments, artifacts, later locations and the exact buildings are proposals until the owner approves them.

### 2.2 Preferred creative directions (owner)
1. **[DIRECTION] Setting:** a mountain Listening Station with an interconnected surface research compound. The owner's closing instructions name it as part of the vision. It fits the approved GDD biome (isolated, snow-covered mountains) and the 1987 analog look (a provisional aesthetic reference, not canon).
2. **[DIRECTION] Surface entity:** female, provisionally named **the Mourner**. In normal play she stays on the surface.
3. **[DIRECTION] The Mourner and the Listener were a married couple.** The Listener is the husband. A shared melody connects them.
4. **[DIRECTION] The melody is a central, interconnected surface gameplay sequence,** not merely a stun ability.
5. **[DIRECTION] The Listener may reach the surface** after the final containment breach, by a logically established route, so players face both monsters' contrasting rules.
6. **[DIRECTION] The finale is not a conventional boss fight:** survival, distraction, environmental interaction, recognition between the two, and an opportunity to escape.

## 3. The surface sequence: the Mourner and the melody

### 3.1 What the owner asked for
- **[EXPLORE] The residence.** A former home inside the research compound with an upright piano, an incomplete musical score, the married couple's belongings and a damaged mechanical music box.
- Players investigate several buildings, solve varied environmental puzzles, discover missing sections of the melody and recover components to restore musical equipment. Recordings and communications equipment belong to the same motif.
- **Her humming is audible outside the residence** while players investigate.
- **Encounter.** Attempting an incomplete or unfamiliar melody makes the humming stop. She approaches the house, appears at the window and may break through it, starting a dangerous search. Players hide in closets, escape intelligently, or distract her to protect teammates. After the search she returns to her routine and the investigation resumes.
- **The complete original melody** gets a different emotional and mechanical response: she recognises a song connected to her husband. Explore how it could temporarily interrupt or distract her, reveal an important narrative fragment, enable progress towards the seal, restore a portable musical countermeasure, and set up a motif that returns underground.
- **Not every wrong input triggers the same scripted scare.** Separate memorable authored events from reusable dynamic monster behaviour.
- **No arbitrary collecting of identical items.** Every missing component or piece of evidence has a logical location and an interesting acquisition challenge.
- **Accessible without musical knowledge or reliable hearing.**
- Evaluate solo and four players, hiding availability, puzzle state persistence, death recovery, repeated attempts and softlocks.
- The piano, music box, exact buildings and events stay proposals. Recommend the strongest feasible combination.
- **M8 priority:** prove this *entire* sequence with placeholder geometry, temporary sounds, simple interactions and a functional monster prototype.

### 3.2 Claude's preliminary recommendations [REC], not yet shown to the owner
- **The song opens the seal.** The husband set the seal's acoustic release to their song. The melody then *is* the third seal requirement and the sequence leads somewhere, instead of being a side puzzle.
- **Keep the two monsters' rules distinct.** The Listener reacts to *noise level*. The Mourner hunts by *sight* (light, movement, silhouette) and ignores ordinary noise; the one sound she answers is *the song*. This avoids two sound-hunters and gives the hook "Above, don't be seen. Below, don't be heard." It agrees with the existing decision that sound detection belongs to the Listener, not to the whole game.
- **Sprinting needs a cost on the surface.** The game has no stamina; noise is the only cost of sprinting. Against a sight-hunter that cost vanishes, so sprinting and a lit flashlight should make players visible from further away.
- **The humming stopping is the warning cue.** It is diegetic and learnable, the equivalent of the Listener's 3 s warning. It needs a caption and visual twin, as the Listener's cues already have.
- **Authored versus dynamic.** Authored, once per expedition: the first wrong attempt, silence, the figure at the window. Dynamic afterwards, seeded and dependent on her distance and recent events: she only stops humming; listens at the wall; circles the house; tries another entrance; breaks in and searches. A cooldown prevents spam.
- **Behaviour states to prototype:** Routine (humming patrol) → Alerted (silence) → Approach → Window → Search → Return, plus Recognition for the full song.
- **Four different acquisition challenges** instead of four pickups:

| Part of the melody | Logical place | Kind of challenge |
|---|---|---|
| The incomplete score | On the residence piano | Reading: shows which bars are missing |
| Her line | Signals hut: a test-tone log of the couple singing over the station line | Power and tuning |
| His line | Scratched on a giant concrete sound mirror | Spatial investigation, a wall inscription |
| Music box mechanism | Workshop or generator house, on a repair ticket | Deduction from documents, then mechanical repair |

- **Order comes from the story** (dates, dedications, repair tickets), not from music theory.
- **Accessible notation:** each note is a shape plus a number, shown the same way on the score, the piano keys, the recordings' display and the inscriptions. No rhythm, timing or pitch recognition is required. Wrong attempts give readable feedback. Humming and played notes are captioned.
- **Portable countermeasure:** the repaired music box, wound by hand, reusable with a rewind time, never consumed (no softlock). On the surface it buys a pause from the Mourner. Underground it makes the Listener hesitate but also tells him where it is.
- **Hiding:** closets hold one player each; the residence needs at least four hiding places or enough alternative exits for four players; every room has two ways out; entering a closet in her sight does not hide you; no player can lock or block another's closet.
- **The piano can reuse the junction-box pattern** (one operator, server-checked state, one replicated snapshot), so progress survives an operator's death or disconnect.
- **The melody must be an original motif** (about 5 to 7 notes, temporary in M8). Never an existing song.
- **Windows and doors:** the break-in uses one authored window. She never paths through arbitrary geometry.

### 3.3 Superseded premise, kept for reference
Before the owner's answer, Claude proposed "the Watchman": a guard who welded the seal shut on orders with staff still below, and who hunts by light. The owner's Mourner replaces him as the surface monster. Parts worth keeping as options **[REC]**: hunting by light; a guard who obeyed the order to seal, as a character found in documents only; concrete sound mirrors as a landmark; the duality hook. If a creature is ever designed around light, avoid a lamp-for-a-head silhouette, which resembles existing third-party designs.
The other settings offered were a company mining town (most human, but most buildings and a familiar trope) and a hydroelectric dam (best machinery puzzles, but hard geometry and an overlap with the Listener's rule). The owner did not choose them.

## 4. World and progression

### 4.1 Conceptual world graph [REC], names provisional
```
SURFACE: Listening Station (snow, night). The Mourner's territory
  Arrival road / blocked gate      start, no equipment
        |
  Gatehouse                        first safe room; flashlight without power, first battery, station map
        |
  Yard  (hub, dangerous)
   |-- Residence                   piano, score, couple's belongings, music box; hum heard outside
   |-- Bunkhouse                   lockers, roster, batteries, the keeper's key
   |-- Generator house / workshop  power, repair of the music box mechanism
   |-- Signals hut                 recordings, tone log, station line
   |-- Sound mirrors (outdoors)    inscription, landmark
   '-- Lift headworks: THE SEAL    three requirements; checkpoint
        |        shortcuts: culvert Gatehouse<->Generator, back door Residence<->Bunkhouse
  DESCENT (freight lift shaft)
        |
UNDERGROUND: the Listener's territory
  Lift landing        [exists: FreightElevator]
        |
  Main Corridor (hub) [exists] --- Power Room [exists] --- Service Tunnel [exists] --.
        |                                                                            |
        |-- Records / Archive        [new] documents, clearance                      |
        |-- Pump / ventilation plant [new] machinery puzzle, opens a shortcut        |
        |-- Listening Gallery        [new] the Listener's workplace, story beat      |
        |                                                                            |
  Security Antechamber [exists], terminal ------------------------------------------'
        |
  Vault Chamber [exists]             evidence + optional artifact
        |
  ESCAPE through the altered facility -> freight lift or exhaust shaft -> Yard -> Gate
```
The players cross the surface twice. The return uses knowledge and shortcuts earned earlier, so the map is reused with a purpose.

### 4.2 Preliminary puzzle dependency graph [REC]
```
Arrival
  -> Gatehouse: flashlight + first battery + map            (teaches items and power)
  -> key cabinet (roster + wall inscription)                -> Yard and Bunkhouse access
  -> three seal requirements, any order, can be split between players:
       KEY    Bunkhouse: which locker belonged to the keeper (roster + photo + tags)
       POWER  Generator house: valve and breaker sequence   -> also powers the Signals hut
       SONG   Residence score + Signals recording (needs POWER) + sound-mirror inscription
              + repaired mechanism -> complete melody -> Mourner recognition, music box
  -> SEAL opens -> CHECKPOINT -> descent
Underground
  -> Power Room wiring (existing puzzle; its known pairs become documents found elsewhere)
       loud -> wakes the Listener
  -> Security terminal: limited power, choose which door group is live (Records | Pump | Vault shutter)
  -> Records: clearance half A        Pump plant: opens the Gallery and a shortcut
  -> Listening Gallery: clearance half B + the Listener's story beat
  -> VAULT (power + A + B) -> CHECKPOINT -> evidence, optional artifact
Final act
  -> breach: seeded escape state -> altered facility -> surface -> recognition beat -> gate
```
Checkpoints **[REC]**: Gatehouse, Seal, and just before or at the vault. One underground checkpoint may still be missing between the landing and the vault **[OPEN]**.
If M8 needs cutting, the first merge is Pump plant + Listening Gallery.
Randomise *answers* (codes, which locker, item spots) from the expedition seed. Do not randomise layout.

## 5. The vault and the final act

### 5.1 Vault: what the owner asked for
- **[CONFIRMED]** Guaranteed evidence revealing a significant truth about the experiments, the incident and potentially the Mourner–Listener connection. Escape with the evidence is the primary objective.
- **[EXPLORE] Optional randomised discoveries:** employee histories, classified records, experimental objects, extra narrative fragments, equipment blueprints and other meaningful rewards. They could fill an **Evidence Archive** in the future social lobby and give a reason to replay finished expeditions.
- **[EXPLORE] Risk and reward:** optional artifacts bring distinctive recovery complications when removed from containment, such as sound disturbances, resource demands, environmental changes or extra carrying responsibilities. Players may leave with the evidence alone or accept more risk. Must work solo and with four.
- **[EXPLORE] Vault access** is the culmination of several connected underground objectives, reusing the Power Room, Security Terminal, vault mechanics, artifact carrying, Listener behaviour and lift extraction where it makes sense.
- **[EXPLORE] Future chapters:** the evidence reveals another company location and a natural reason to continue.
- The owner wants **several coherent vault designs compared** and the smallest compelling one recommended for M8. **Not done yet.** No vault art; graybox functions only.

### 5.2 Vault candidates to compare next [REC], first sketch only
| Design | Idea | Strength | Cost or risk |
|---|---|---|---|
| V1 Clearance vault | Power + two clearance halves open the existing door; evidence pedestal plus one optional artifact pedestal | Smallest; reuses almost everything | Least surprising |
| V2 Quarantine cells | One guaranteed evidence cell; optional cells cost time or limited power and raise the alarm | Clear risk and reward for groups | More cells, more balancing |
| V3 Listening cell | The evidence is a recording that must be played or copied, and the sound draws the Listener | Strongest link to story and monster | Waiting under threat can feel like a hold-the-button task |

First leaning: V1 for M8, one optional artifact with one complication (sound disturbance suits the Listener), V2 as the later expansion.

### 5.3 The escape: what the owner asked for
- **[CONFIRMED]** After taking the evidence, players return through a dynamically altered facility and ultimately escape from the surface.
- **[EXPLORE] An Expedition Event Director** changes the state of the *authored* map after the vault opens: emergency lighting, power failures, security lockdowns, blocked passages, new shortcuts, altered monster behaviour, environmental incidents. Curated and unpredictable; no simple backtracking.
- **[EXPLORE] A climax with both monsters** and a final use of the reconstructed melody or the communications system: a meaningful moment of recognition between them (a possible reunion) that gives players the chance to escape.
- Avoid unnecessary backtracking, arbitrary death traps, unsolvable random routes, repetitive chores and overwhelming simultaneous threats.
- **For M8:** a minimal graybox version with a limited number of validated escape states. Advanced procedural events, polished cinematics and the complete two-monster finale may be phased according to gameplay results.

### 5.4 Claude's preliminary recommendations [REC], not yet shown
- **Three authored escape states, chosen by seed,** each pure data: door states, lights, blocked passages, opened shortcuts, Listener patrol weights. A unit test proves for each that every room still reaches an exit. No general "director" service in M8.
- **Lockdowns never strand anyone:** a door closes only if both sides keep a route out; the state is chosen once, when the evidence is taken.
- **Foreshadow the Listener's route:** an exhaust shaft from the Listening Gallery to a sound mirror on the surface. The humming can be heard faintly through it underground, long before the breach opens it.
- **Implement his arrival by removing him below and placing him at the shaft exit,** not by pathfinding up a shaft.
- **Two monsters, one active hunter:** both are present and both rules apply, but only one may hunt at a time. Contradictory demands (lights off *and* silent *and* chased twice) would be unfair, above all solo.
- **Recognition beat:** the song goes out over the station's loudspeakers or sound mirror; both stop; the way to the gate opens. No health bars, no kill.
- **Phase it:** M8 first proves the altered facility and the surface return with one monster per zone. The two-monster beat follows as a small prototype only if playtests of the earlier acts pass.

## 6. Death and recovery
**[CONFIRMED prototype]** Instant lethal catch with that monster's screamer → short spectate → return at the last secured checkpoint. Each return and each full wipe spends from a small shared reserve. At zero, death is final and a wipe fails the expedition. The same rule covers solo.
**Owner's constraints:** recovery never happens immediately beside the monster; no loss of critical items; no softlock; no duplicate charge during a team wipe; death keeps meaningful consequences; investigate party-size scaling, solo balance, checkpoint placement and griefing by deliberate repeated deaths; consider no recovery credits in a Nightmare difficulty; never monetise recovery.

**Claude's preliminary design [REC], not yet shown**
- **Charge at the moment of return, not of death.** A wipe cancels all pending returns and charges once. This removes the double-charge problem by construction.
- Return after a delay (first guess about 45 s, configurable). If a monster is near the checkpoint, wait or use another secured one.
- **Griefing:** a player's repeated deaths lengthen their *own* delay; consider a per-player cap on the shared reserve.
- **Item classes:** key items belong to the team as soon as anyone finds them, so they cannot be lost; one-carrier objects (evidence, artifact, music box, machine parts) drop at the last valid floor or return to their origin; flashlight and batteries are personal.
- Difficulty is just different numbers in the same rule.
- Rejoin: the same user may return within the expedition with their previous status.
- This replaces GDD "death means spectating until the round ends" and "downed/rescue"; "Remote Operator" stays a later idea.

## 7. Accessibility, multiplayer, fairness and replay
- **Chat cannot be assumed.** Since January 2026 Roblox chat depends on age checks and age groups, and players may silently not see each other's messages. Co-op puzzles need in-game signals (ping, visible shared state, a shared journal), never "tell your friend the code" as the only path. *(Source: fwjelaa vault note, October 2026; the current official Kids and Select page confirms chat is off for self-declared accounts.)*
- **Solo is always possible.** Two or more players gain parallel branches and distraction, never a mandatory second pair of hands. Use latches, not hold-together switches.
- **Clues** avoid wordplay, idioms and outside knowledge; players are young and international. Clue text should be real text, not baked into textures, so it can be translated.
- **Hints:** the objective overlay reads the same dependency graph as the puzzles, so it can never point to the wrong step.
- **Flashbacks must not freeze or blind a player** while teammates are being hunted: in-world, skippable, no locked camera in M8.
- **Darkness and batteries:** an empty flashlight must never make progress impossible. Known limit: at low graphics quality (Level 8) the flashlight adds almost nothing close up, which a battery economy makes worse.
- **Latency:** at +300 ms, the time from telegraph to strike falls to about 0.47 s. Lethal single catches make that margin more important; it was never confirmed fair.
- **Maturity rating (official docs, checked 2026-12-22):** jump scares, sustained tension and psychological horror are listed as "horrifying elements". Expect a Moderate rating: available to Select accounts (9 to 15) and 16+, not to Kids (5 to 8). Reaching under-16s also needs account verification, 2-step verification, a fee or subscription, and an evaluation of 100 plays. Keep realistic wounds and blood out of the face reveals.
- **Replay:** seeded answers, escape states and optional discoveries; never essential story behind randomness.

## 8. Verified project state (read-only checks, 2026-12-22)

### 8.1 Files and Git
| Item | Verified |
|---|---|
| Branch, HEAD | `main`, `0cd8f51` (#075B closeout), 9 commits ahead of `origin/main` as last fetched. Not pushed |
| Working tree | 33 changed or new entries, all #076 docs, assets, screenshots and recovery scripts. No change in `src/` or `tests/`. **Uncommitted** |
| `UNSEALED_M7_WORKING.rbxl` | `65b8f88f…`, identical to `UNSEALED_M7_P3_CORRIDORS075B_APPROVED.rbxl` and `UNSEALED_M7_P3_LIFTSA076_BEFORE.rbxl` |
| #076 candidate | `UNSEALED_M7_P3_LIFTSA076_EXPERIMENT.rbxl`, 455,387 B, `b9db07a2e6f58532567b83a91ddcf07ac37ef830f7738525cf8b08099dccf2f4` |
| `UNSEALED_M6_AFTER.rbxl`, `…POWERROOM_APPROVED`, `…CAMERA075A_APPROVED` | Match their recorded hashes |
| D: backups | Newest is `2026-12-21_075B_CLOSEOUT`. **#076 exists on one disk only** (its 25 meshes are uploaded) |
| Open in Studio | A cloud place named "test m7", placeId 115803313443195. It contains the #076 art folders. Not compared byte for byte with the candidate |
| Size | `src/` 8,601 lines; `docs/screenshots` 2.4 GB on disk |

Not run in this session: any playtest, unit spec, lint, performance or multiplayer check.

### 8.2 #076 status and closeout sequence (not executed)
The owner **accepted #076 as built**. The older docs still say "candidate ready for the owner's playtest"; that is outdated. After the owner approves the M8 strategic plan, in this order:
1. Verify the candidate hash above and that its 65 scripts equal the repo (`2730:11768ad2`; recipe [M7_HANDOFF](M7_HANDOFF.md) §2).
2. Copy it to a read-only approved checkpoint (suggested `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`) and promote the same bytes to `UNSEALED_M7_WORKING.rbxl`.
3. Record it in [places/README](../places/README.md), [DECISIONS](DECISIONS.md), [ROADMAP](ROADMAP.md), [DEVLOG](DEVLOG.md), [CURRENT_MILESTONE](CURRENT_MILESTONE.md).
4. Local commit of all #076 files, then a verified D: backup (Git bundle, places, hashes).
5. Create `UNSEALED_M8_BEFORE.rbxl` (read-only) and `UNSEALED_M8_WORKING.rbxl` from it.
Push, publish and upload stay unauthorised.

### 8.3 Deferred M7 obligations (suspended, not done)
Vault room art and the older vault polish list; P4 machinery audio (needs real licensed recordings, synthesised ones were rejected) and soundscape; P5 validation: 3 to 4 players, realistic two-way latency and jitter, live switching between two living agents, cold asset cache, live-client memory, a full spec rerun; hunts and vault on the final lighting; art item G6; the Level 8 flashlight; teammates' flashlights stay level; intermittent hunt-start failure seen once; unexplained heap growth of about 7 MB over five resets; owner's visual reviews of M2 and M3; mobile. Full lists: [ROADMAP](ROADMAP.md).

## 9. Honest assessment: current game versus the new vision
- **What exists is a strong technical slice, not yet a game.** A natural expedition lasts about one minute (owner report). Lift to vault is about 180 studs centre to centre, some 15 s of walking. Six rooms, one puzzle, one monster, one objective.
- **The one puzzle is thin.** Five wires with two already given leaves only 6 possible arrangements, and the ammeter reports how many are right.
- **The security terminal is a stub.** Its only action counts a click and makes noise.
- **Artifacts are labels.** Their benefits and curses are data only.
- **The effort imbalance is real.** Since the M6 closeout, code changed by 130 added lines in 5 files, while docs, assets and places changed in 730 files.
- **Missing entirely:** surface, items, inventory, batteries, keys, clues, objective guidance, checkpoints, hiding, a catch sequence, story delivery, a second monster, lobby, saving.
- **What is genuinely valuable:** the server-authoritative design, reset discipline, seeded randomness, the Listener's brain and warnings, reach and permission checks, spectating, the test habit and the checkpoint discipline.

## 10. Architecture findings

### 10.1 Reuse map
| System (source) | Verdict | Why and what changes |
|---|---|---|
| `Boot`, `Remote`, `RateLimit`, `RoundState.CanAct`, `CharacterService`, seeds (`Expedition.Derive`) | Reuse as is | General already |
| `InteractionService` ([source](../src/server/Services/InteractionService.luau)) | Reuse, extend | Tagged prompts and `CanReach` (alive, distance, line of sight) fit doors, items, clues, hiding places. Replace the stub `Activate` action |
| `ElectricalPuzzle` + `TaskService` ([source](../src/server/Services/TaskService.luau)) | Reuse the pattern | One operator, session id, revision, one atomic snapshot: right for the piano, terminal and valves. Bound to one hard-coded box; pull out a shared helper when the second panel puzzle is built, not before |
| `VaultService` ([source](../src/server/Services/VaultService.luau)) | Extend | Opening, roll, carrying and dropping work. Needs guaranteed evidence separate from the optional roll, and no longer ends the expedition's purpose |
| `ArtifactRoll`, `Config/Artifacts` | Keep, make optional | Weights and tests stay |
| `DropSpot` | Extend | Only accepts floors in a room's `Shell` folder; the surface needs the same convention or a second rule |
| `ListenerBrain` ([source](../src/server/ListenerBrain.luau)) | Reuse | Pure and tested; add lethal catch, recognition of the song, zone awareness |
| `ListenerService` ([source](../src/server/Services/ListenerService.luau)) | Split when the Mourner is built | One global body, brain and seed; patrol points are room centres; the safe zone is hard-coded to the lift. Navigation, stuck recovery, line of sight and strike checks are worth sharing |
| `NoiseService` | Reuse, add zones | "Structural" noise is heard at any distance, so a surface generator would wake the Listener below |
| `RoundService`, `Expedition` ([source](../src/server/Services/RoundService.luau)) | Extend carefully; highest risk | Hard-coded lift lever and extraction volume; success = vault open + carrier + everyone aboard; death final; a wipe resets everything; rejoin refused; players spawn only at the start |
| `Spectate`, `SpectatorView`, `CameraOccluders` | Reuse, fix streaming | A dead player streams around their own corpse. In a larger world the watched teammate may not be loaded: point `ReplicationFocus` at the target |
| `ListenerCueTwin`, `CriticalCues`, `AudioBus` | Reuse the pattern | Captions and visual twins for the Mourner |
| `RoundController`, `Debrief`, Results | Extend | Return screen, checkpoint line, evidence and optional finds |
| Flashlight | Extend | Today only on/off. Add ownership and server-owned charge |

### 10.2 Conflicts with existing decisions and docs
| Existing | New direction |
|---|---|
| GDD genre "co-op extraction, roguelike"; loop "extract or go deeper" | Narrative survival horror; the vault starts an escape act |
| GDD: recovery agents hired by a corporation | Former employees investigating the company |
| GDD: death = spectate to the end; downed and rescue later | Shared reserve with checkpoints |
| Listener damage 60, so two hits kill | One lethal catch. Keep the guaranteed 3 s warning and learnable rules; lethal must not mean unavoidable |
| GDD: must not rely mainly on jump scares | Compatible if the face reveal happens only on a catch |
| Budgets sized for one small facility (32 lights, 8 shadow casters, 1,200 parts) | 31 lights and 7 shadow casters are already used. M8 needs budgets per zone, with only the current zone active |
| Lighting is global | A night exterior and a sealed interior need per-zone lighting on each client |
| MVP track order in ROADMAP (generator, instability, Mimetic, Broadcaster…) | Superseded by the M8 sequence; keep them as later ideas |
| "M0 to M7 target desktop; mobile in the MVP" | Does not cover M8; needs a new decision |

### 10.3 Technical risks
- **Round lifecycle change** (returns, checkpoints, rejoin, long expeditions) touches the most delicate tested code. Do it early, not after the content.
- **Outdoor navigation:** a path search has a budget of 20,000 nodes and a 3,000-stud limit. Keep the compound bounded with clear lanes.
- **This PC** cannot run four clients: two cost about 7.4 GB of memory with no pagefile. The four-player test must be the owner and friends in a private uploaded place, each upload authorised, with the scripts checked first (a WORKING file can hold old scripts).
- **Newer Roblox systems** (Input Action System, new Audio API, Server Authority, Character Controller Library) are recommended by Roblox. Do not migrate in M8. For the lobby later: party teleports with a reserved server, `Player.Presence`; teleports can now be tested in Studio.

## 11. Proposed scope, systems and milestones [REC], for the owner's approval

### 11.1 Minimum reusable systems for M8
| # | System | Smallest useful form |
|---|---|---|
| 1 | Chapter state | One server-owned table of facts, one data file of nodes (needs → gives). Doors, objectives, checkpoints and the softlock test all read it |
| 2 | Items | Three classes (team key items, one-carrier objects, personal flashlight and batteries). No grid inventory |
| 3 | Locks | A tagged door names the fact or key it needs |
| 4 | Clues and journal | Readable objects; what one player finds, the team can read |
| 5 | Objective line | Derived from the open nodes of the graph |
| 6 | Puzzle panels | The electrical pattern reused for the piano, terminal and valves |
| 7 | Zones | Surface or underground: which monster, which lights, which noises, which spawn |
| 8 | Second monster | The Mourner, sharing navigation and strike checks with the Listener |
| 9 | Hiding | Server-owned occupancy and rules |
| 10 | Catch, reserve, checkpoint, rejoin | Section 6 |
| 11 | Escape states | Section 5.4 |
| 12 | Playtest log | Time of each fact, deaths, idle time, printed at the end |

**Out of M8:** lobby, saving, archive, parties, cosmetics, upgrades, shop, difficulty modes beyond config, procedural maps, instability meter, general director, final audio, animation, cinematics and models, mobile optimisation.

### 11.2 Challenge to the proposed M8-A to M8-D order
Building the whole graybox first (B), then all systems (C), then testing with people (D) repeats the mistake just criticised: a long build before anyone plays. Locks, items and monsters also decide how big spaces must be. Suggested instead, keeping the letters:

| Phase | Content | Gate |
|---|---|---|
| M8-A | Design, architecture, roadmap rebaseline; #076 closeout | Owner approval |
| M8-B | Coarse walkable blockout of the whole chapter (quick, disposable), then core state, items, locks, return and checkpoint | Owner walks the full route |
| M8-C1 | Surface act, led by the full melody sequence and the Mourner | Friends play it uncoached |
| M8-C2 | Underground act, Listener refit, vault with evidence | Friends play it uncoached |
| M8-C3 | Escape act: three validated states, surface return; two-monster beat only if C1 and C2 pass | Owner decision on the finale |
| M8-D | Whole chapter: solo, real 2 and 4 players, softlocks, latency, unfamiliar players, iteration | M8 exit |

### 11.3 Milestones after M8 (preliminary)
M9 lobby, party, saving and Evidence Archive basics → M10 Chapter 1 production (resume M7 art and audio in the new layout, final entities, flashbacks, catches) → M11 release readiness (mobile, 4 players, latency, performance, maturity questionnaire, permissions) → M12+ Chapter 2, cosmetics, difficulty modes, replay features. **[OPEN]** whether lobby and saving come before art.

### 11.4 Draft exit criteria for M8
1. Arrival to escape completed by people without debug help, solo and co-op.
2. An automated test finds no softlock in any allowed order, including lost carriers, deaths and disconnects, and in every escape state.
3. Two monsters with clearly different rules; the Mourner never goes below.
4. Return, wipe, zero reserve, rejoin and three consecutive resets behave correctly; one charge per wipe.
5. The melody can be solved with the sound off.
6. A real four-player run.
7. Several unfamiliar groups play uncoached; durations, confusion, idle time and deaths are recorded. Numbers diagnose problems; they are not targets.
8. Testers can say in their own words who the Mourner and the Listener were.
9. Existing specs still pass; desktop frame rate holds in the worst view.

### 11.5 Assumptions worth questioning (honest pushback)
- The full wish list for M8 is large. The melody sequence, the vault act, the changing escape and a two-monster finale are each a feature set. Phasing is essential.
- Each inspiration should give one lesson, not one system.
- Battery hunting can become a chore. It should create pressure, not errands.
- An open surface is the hardest space to make scary, fast and navigable. Keep it compact and dense.
- Flashbacks and the reunion can be tested as text and simple figures first; if they do not move players then, animation will not save them.

## 12. Planning progress and continuation point

| #077 deliverable | State |
|---|---|
| 1. Honest assessment | Done, section 9; not yet presented |
| 2. Decision register | Done to date, section 2; extend with new answers |
| 3. Revised milestone sequence | Drafted, 11.2 and 11.3 |
| 4. World graph | Drafted, 4.1; must be checked against the residence sequence |
| 5. Puzzle dependency graph | Drafted, 4.2; the underground part and vault access need detail |
| 6. Architecture assessment | Done, section 10 |
| 7. Minimum systems | Drafted, 11.1 |
| 8. Risks (multiplayer, narrative, technical, softlock) | Partly, sections 7 and 10.3; the narrative risk and the full softlock list are missing |
| 9. Scope and acceptance criteria | Drafted, 11.1 and 11.4 |
| 10. Exact documentation changes after approval | Listed below, 12.3; needs exact wording |

### 12.1 Still to design before approval
1. The melody sequence end to end: building order, each challenge, the wrong-attempt table, hiding rules, solo and four-player walkthroughs, persistence after death, what happens on repeated attempts.
2. The Mourner's rule set, warning, search, return and recognition.
3. The vault comparison (5.2) with a recommendation and its access chain.
4. The three escape states, the solvability proof, the surface return.
5. The Listener's route to the surface and what the M8 version of the finale contains.
6. The reserve: scaling by party size, solo balance, checkpoint positions, griefing limits.
7. Two or three coherent narrative proposals for the couple, the incident and the evidence, clearly marked as proposals.

### 12.2 Outstanding questions for the owner [OPEN]
1. The Mourner was described as having had a "stun ability" in a discussion this session never saw. What else was decided about her: appearance, senses, why she mourns, why she cannot go below?
2. Does she hunt by sight and light, as recommended, or otherwise?
3. What separated the couple, and who sealed the facility?
4. What does the seal mean, and may the song be its key?
5. What truth does the evidence reveal, and what does it say about the couple?
6. How does the reunion end for them: released, still trapped, or left ambiguous?
7. Do players leave by the freight lift, another shaft, or a route that depends on the escape state?
8. Is one optional artifact with one complication enough for M8?
9. Must M8 include the two-monster beat to be accepted, or may it follow after the gates?
10. Is M8 accepted on desktop only, with one cheap phone check?
11. May a disconnected friend rejoin the same expedition?
12. Lobby and saving before or after Chapter 1 art?
13. Company name: keep "the Company" during M8? (recommended)

### 12.3 Documentation changes after the strategic plan is approved
- **GDD:** §1 genre and vision, §2 story (former employees), §3 loop, §4 tasks, §5 vault and artifacts, §7 entities (the Mourner, lethal catches), §9 world structure, §11 death and progression; move superseded MVP items to later ideas.
- **ROADMAP:** M7 suspended with its obligations listed; M8 phases and criteria; the new order after M8.
- **DECISIONS:** new entries for section 2.1; mark superseded ones.
- **ARCHITECTURE:** zones, chapter state, items, return and checkpoint, entity sharing, budgets per zone.
- **CLAUDE.md:** project description, platform priority, canonical place, skills row; keep it short.
- **SKILLS:** an M8 row. **places/README:** #076 approved and M8 checkpoints. **INDEX, CURRENT_MILESTONE, DEVLOG:** pointers and the #077 entry.
- Consider moving finished M7 handoffs to `docs/archive/`.

### 12.4 Precise continuation point
Resume in Plan Mode at 12.1. Start by asking the owner questions 1 to 4 of 12.2, because the melody sequence and the Mourner depend on them. Do not repeat the audit; only confirm that HEAD and the hashes in 8.1 are unchanged. Then complete the ten deliverables in one strategic plan and stop for approval. Only that approval unlocks the #076 closeout and the documentation changes.

## 13. References
- Project: [CURRENT_MILESTONE](CURRENT_MILESTONE.md), [INDEX](INDEX.md), [GDD](GDD.md), [ROADMAP](ROADMAP.md), [ARCHITECTURE](ARCHITECTURE.md), [DECISIONS](DECISIONS.md), [DEVLOG](DEVLOG.md), [SKILLS](SKILLS.md), [places/README](../places/README.md); #076: [076D](M7_P3_HANDOFF_076D.md), [076C](M7_P3_HANDOFF_076C.md), [076B](M7_P3_HANDOFF_076B.md).
- Tuning data: `src/shared/Config/` (Listener, Noise, Movement, Round, Flashlight, ElectricalTask, Vault, Artifacts).
- Room bounds in studs, width × height × depth: lift 24×14×38, corridor 28×16×82, Power Room 30×16×30, Service Tunnel 41×11×38 (L-shaped), antechamber 36×14×50, vault 40×24×46. The corridor also has a "Recess" doorway marker that could become an expansion point.
- Official Roblox docs read: [content maturity](https://create.roblox.com/docs/production/promotion/content-maturity), [Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select), [streaming](https://create.roblox.com/docs/workspace/streaming), [pathfinding](https://create.roblox.com/docs/characters/pathfinding), [teleport](https://create.roblox.com/docs/projects/teleport).
- fwjelaa vault notes worth reading next (search method: [EXTERNAL_REFERENCES](EXTERNAL_REFERENCES.md)): "Puzzle Dependency Charts and Hint Systems", "Genre Playbook - Horror and Story", "Genre Playbook - Puzzle and Escape Rooms", "Teardown - Pressure", "Age Checks and Safety Features".

## 14. Continuation prompt
```
UNSEALED — #077B: continue M8 strategic planning (Plan Mode)

Read CLAUDE.md, docs/CURRENT_MILESTONE.md, docs/INDEX.md, then docs/M8_STRATEGIC_HANDOFF_077A.md in full, including its appendices (my own words; they win over any summary).

Continue the existing strategic planning from section 12.4. Do not restart it and do not repeat the audit: only confirm that Git HEAD and the place hashes in section 8.1 are unchanged.

First ask me questions 1 to 4 of section 12.2. Then complete section 12.1: the full melody sequence and the Mourner, the vault comparison, the validated escape states, the finale scope, the shared reserve, and two or three narrative proposals clearly marked as proposals. Finish all ten #077 deliverables in one strategic plan, separating confirmed decisions, preferred directions, proposals and open questions. Challenge my assumptions and scope.

Remain in Plan Mode. Do not change code, places, the GDD, ROADMAP or checkpoints. No #076 promotion, commit, push, publish or upload before I approve the strategic plan. Prepare a handoff at 65 to 70% context and stop before 80%.

Present the complete plan and the most important decisions, then stop and wait for my approval.
```

---

<!-- END OF HANDOFF. Everything above is the #077A text, word for word (LF line endings, SHA-256 f42939f7249b1a1377492f886cdaddfea36bc5bd26e955c4f4746792a3f4037e). Saved 2026-12-23, after the strategic plan was approved. -->

> **Historical record.** The planning described above was finished in #077B: [M8_STRATEGIC_PLAN_077B](M8_STRATEGIC_PLAN_077B.md). The working design is [M8_DESIGN](M8_DESIGN.md). The appendices are the owner's own words, unedited, inside text blocks.

## Appendix 1: the owner's direction file (`UNSEALED_M8_DIRECTION.md`, 2026-12-22)
~~~~~~markdown
# UNSEALED — Creative direction reset and M8
Owner discussion: 22 December 2026 | Status: direction agreed; implementation and detailed designs pending.

## North star
An original 1–4 player cooperative survival-horror expedition game: investigate, solve, survive, uncover the truth, escape and return to a safe social lobby. Draw inspiration from the puzzle exploration, cooperative pressure, atmosphere and storytelling strengths of The Mimic, Outlast Trials, Resident Evil and Silent Hill without copying their worlds, characters, levels or assets.

## Owner's directions
- Gameplay and interconnected world foundations before graphics. Do not perfect isolated rooms before the complete expedition is fun. Preserve prior work and approved checkpoints; expand rather than discard the existing facility.
- Chapter 1 starts above ground, with former company employee(s) investigating the company's wrongdoing. Players arrive virtually empty-handed and must acquire useful equipment. Finding a flashlight does not guarantee power: find batteries too.
- The surface is a playable, challenging area. Search documents, environmental riddles and physical clues, acquire distinct keys/tools, open locked locations, find the seal and earn access to the descent. A distinct surface monster hunts players but cannot follow them underground.
- The existing underground facility is one sector, not the entire chapter. Expand it with meaningful locked areas, branching investigations, shortcuts and puzzles. Multiple large locations make up each expedition; later expeditions reveal further company secrets and increasingly sophisticated sites.
- Tasks must reward reasoning and exploration. Use wall inscriptions, notes and documents, physical objects, locks, machinery and environmental clues; avoid repeated fetch quests. Keep difficulty fair but demanding. An objective overlay guides the next goal without giving away solutions.
- Monsters are characters, not merely chase obstacles. Each needs a distinct identity, history and behavior. Players discover who they were and why they transformed, through environmental evidence and animated story fragments during gameplay. Aim for fear, understanding and empathy together. Maintain lethal catches.
- Use environmental events (metal creaks, distant sounds, unexplained changes and context-driven incidents) to create uncertainty without constant jump scares.
- A cozy lobby supports parties of up to four, completed expeditions, story progression, unlocks/upgrades and cosmetic customization. Favor optional fair cosmetics over paid survival advantages.

## New milestone — M8: Chapter 1 playable foundation
Proposed numbering: verify against the actual roadmap before making it canonical. Pause M7's remaining decorative vault/facility polish; explicitly record deferred work and unresolved validation. Do not erase or overwrite approved M7 checkpoints.

1. M8-A — Design and rebaseline: audit the actual #076 closeout, existing scripts, layout and roadmap. Update the GDD and decision log, define a small original lore premise, surface-to-underground sector graph, puzzle dependencies and reusable systems. Identify what can be reused. Owner approval before implementation.
2. M8-B — Graybox: build a connected surface, descent, expanded underground and finale in an isolated candidate. Include navigable alternate routes and meaningful locked spaces, not filler. Use existing art where useful; no new production assets.
3. M8-C — Gameplay: implement the minimum reusable item, inventory, clue, objective, lock and progression mechanics; make the chapter completable without debug shortcuts. Integrate distinct threat behavior, protected co-op progression and placeholder narrative beats. Reuse the existing Listener, spectating, extraction and round lifecycle where appropriate.
4. M8-D — Validate and iterate: solo and real 2/4-player runs, puzzle solvability and softlock checks, death/reset/rejoin handling, navigation, pacing, threat fairness, and performance. Have unfamiliar humans play without coaching. Record actual durations, confusion and idle time. Fix gameplay before scheduling artistic production.

Exit gate: a complete rough but playable Chapter 1 expedition from arrival to escape, with meaningful interconnected locations, distinct threats, coherent puzzles, story hooks and verified multiplayer progression. Not a final art or cinematic milestone. No map size or playtime quota until tested.

## Still undecided (not canon)
Company name, exact surface setting, meaning of the seal and recovered evidence, monster origins/relationship, exact puzzles and routes, death/checkpoint/respawn economy, shared vs individual items, run variation, upgrades, later chapters and final narrative. Instant death is the intended threat; checkpoint recovery is a proposal to test, not an approved rule. Define the story hooks early; final animation, sound, lobby economy, polished assets and later expeditions come after the foundation proves itself.

## Standing engineering rules
Keep historical checkpoints read-only, reversible changes, local commits and verified backups. No upload, push, publish or working-place promotion without authorization. Verify baseline from local files rather than assuming the remote is up to date. Preserve earlier accepted art, gameplay and safety constraints unless a specific redesign is approved. Use short fresh sessions; reserve strong reasoning for architecture and multiplayer. Avoid out-of-scope testing or art polishing; retain unresolved M7 obligations.

## Claude Code — suggested #077 / M8-A kickoff
Fresh session: Opus 5.6, Extra reasoning, Auto mode, 400K context; Caveman/Ponytail off, worktree off. Roblox MCP available, no Blender needed. Handoff at 65–70%, no new large work after 75%, stop before 80%.

Read CLAUDE.md, CURRENT_MILESTONE.md, INDEX, the current GDD, ROADMAP, DECISIONS, ARCHITECTURE and #076 closure records, then this owner direction. Verify the actual #076 checkpoint, working tree and local identity; do not assume it from the conversation. Treat this as a gameplay-first strategic rebaseline, not an artistic pass. Preserve M7 and propose the revised milestone sequence, chapter sector graph, puzzle dependency flow, minimum reusable systems and test gates. Separate confirmed decisions, proposals and open questions. Keep scope tight and flag conflicts with current game systems or budget. Draft the revised docs without changing scripts, places, uploading or pushing. Stop for my approval of the M8-A design and roadmap before any graybox work.
~~~~~~

## Appendix 2: the owner's #077 brief (2026-12-22)
~~~~~~text
@"C:\Users\ALPHA\Desktop\UNSEALED_M8_DIRECTION.md"
UNSEALED — #077: Strategic Rebaseline & M8 Planning
We have completed #076. Before continuing development, I held a substantial creative direction meeting with ChatGPT and discussed the game with my friends.
You were not present during these discussions. This prompt transfers the new vision to you. It supersedes the previous development priorities where they conflict.
1. Audit the existing project
Read CLAUDE.md, CURRENT_MILESTONE.md, INDEX.md, GDD, ROADMAP, ARCHITECTURE, DECISIONS, DEVLOG and the relevant #076 closeout documentation.
Verify the actual local project state, checkpoints, Git state, implemented systems and unresolved obligations.
Read the accompanying UNSEALED_M8_DIRECTION.md.
Do not assume that the previous roadmap is still the correct direction.
2. Fundamental development strategy change
My friends correctly challenged our approach: we have spent too much time perfecting the graphics of a small environment before establishing the foundations of a sufficiently engaging game.
From now on:

* Gameplay before graphical polish.
* Complete expeditions before perfecting individual rooms.
* Grayboxing before artistic production.
* Meaningful exploration before environmental decoration.
* Human gameplay validation before expensive polish.
* Reusable systems rather than unnecessarily location-specific implementations.

Preserve everything we have already built that remains useful.
Suspend the remaining M7 artistic production and vault polish. Record unfinished obligations without incorrectly marking them complete.
3. New game identity
UNSEALED is an original narrative-driven cooperative survival horror game for 1–4 players.
Our creative inspirations are:

* The Mimic: environmental riddles, exploration, locked locations and cooperative horror.
* Outlast Trials: cooperative objectives, replayability, expeditions and progression.
* Resident Evil: interconnected environments, inventory, puzzles and corporate mysteries.
* Silent Hill: psychological horror, atmosphere and emotionally meaningful monsters.

Learn from their design principles without copying their intellectual property, maps, characters or assets.
UNSEALED is not primarily an extraction shooter.
4. World structure
The existing underground facility is too small to represent an entire expedition.
Treat it as an existing sector within a much larger first chapter.
The intended structure is:
Safe social lobby → surface location → discovery of the seal → underground descent → expanded underground facility → chapter finale → escape → lobby → subsequent expeditions.
The surface must be a substantial playable environment, not merely a cinematic introduction.
Its exact setting is undecided. Propose an original location that logically connects to the underground facility.
Players should initially arrive virtually unequipped. They must search, investigate and earn their way underground.
Introduce a distinct surface monster that cannot follow players into the underground facility.
Preserve the Listener as an important underground threat.
Design interconnected locations with meaningful locked areas, branching routes, shortcuts, environmental clues and progressive access.
Future expeditions should gradually uncover increasingly sophisticated facilities and deeper company secrets.
5. Gameplay foundations
I want challenging and varied gameplay, including:

* Flashlights that require working batteries.
* Distinct keys with logical purposes.
* Locked doors and restricted areas.
* Riddles written on walls.
* Documents containing clues.
* Environmental investigation.
* Mechanical and electrical puzzles.
* Items found through exploration.
* Multiple connected puzzle chains.
* Hidden discoveries.
* Cooperative problem-solving.
* Monster encounters throughout exploration.

Difficulty must come from reasoning, exploration, resource management and threat pressure, not arbitrary solutions or repetitive fetch quests.
Design a minimal objective overlay that guides players without revealing puzzle solutions.
Evaluate how the existing power restoration, security terminal, vault and extraction mechanics can be reused meaningfully.
6. Storytelling and monsters
The protagonists are former company employees investigating the company's wrongdoing.
The exact company, conspiracy, incident and overall mythology are not yet finalized.
Every major monster must have an identity, personality, history and narrative purpose.
I want players to understand who the monsters were, why they became monsters and what happened to them.
The monsters should inspire fear but also emotional understanding.
Plan for:

* Environmental storytelling.
* Discoverable documents and records.
* Animated flashbacks during gameplay.
* Distinct entity behaviors.
* Connections between entity behavior and backstory.
* Gradual narrative revelations across expeditions.

Do not finalize the mythology independently. Present strong original proposals for owner approval.
7. Multiplayer and death
The game must support 1–4 players from its architectural foundations.
Monster catches should feel lethal and consequential.
Instant death is the intended direction. However, permanent elimination, checkpoint respawning, team recovery and difficulty modes still require a design decision.
Investigate systems that preserve horror and difficulty without leaving dead players unnecessarily excluded for excessively long periods.
Consider shared puzzle progress, critical item protection, disconnects, spectators, multiplayer synchronization and prevention of softlocks.
Do not assume that mechanics validated for the current small facility will automatically scale to a larger expedition.
8. Atmosphere and environmental events
The world should feel alive and unpredictable.
Plan extensible environmental events such as:

* Metal creaking.
* Distant footsteps.
* Unexplained sounds.
* Lights behaving unexpectedly.
* Doors or objects changing state.
* Rare supernatural events.
* Events connected to monster behavior or story.

Avoid constant jump scares and predictable event spam.( we want the monster when it catches someone to show its face like a screamer (like the mimic like all horror game)
Production-quality audio and cinematics are not immediate implementation priorities.
9. Lobby, progression and replayability
The lobby should be cozy, safe and social.
Players form parties of up to four and select expeditions.
Completing expeditions should provide progression, rewards, new discoveries and access to future locations.
We eventually want cosmetics, flashlight customization and appropriate upgrades.
Monetization should prioritize optional cosmetics rather than selling survival advantages.
Build the game around satisfying progression, discovery, mastery and social experiences.
The complete economy and lobby are later milestones.
10. Proposed new milestone
M8 — Chapter 1 Gameplay Foundation
Proposed phases:

* M8-A: Design, architecture and roadmap rebaseline.
* M8-B: Interconnected chapter graybox.
* M8-C: Core gameplay systems and playable expedition.
* M8-D: Human playtesting, multiplayer validation and iteration.

Challenge this milestone structure if a better dependency ordering exists.
M8 must establish a rough but complete Chapter 1 experience before further large-scale artistic production.
Do not invent arbitrary map-size or playtime requirements.
11. Your task for this session
Remain in Plan Mode.
Produce:

1. An honest assessment of the current game versus the new vision.
2. A register of confirmed owner decisions, proposed designs and unresolved questions.
3. A proposed revised milestone sequence.
4. A conceptual surface-to-underground world graph.
5. A preliminary chapter progression and puzzle dependency graph.
6. An architectural assessment of which existing systems can be reused, extended or replaced.
7. A minimum set of reusable gameplay systems.
8. Multiplayer, narrative, technical and softlock risks.
9. Clear scope boundaries and acceptance criteria for M8.
10. The exact documentation changes required after approval.

Question assumptions, including mine. Identify overengineering, unnecessary features and scope creep.
Do not simply agree with this prompt if existing evidence or sound game-design reasoning suggests improvements.
Do not build the graybox or implement gameplay during this session.
Do not modify place files, source code, project documentation, checkpoints or Git history while preparing the plan.
No uploads, pushes, publishing or promotion.
Begin preparing a handoff at 65–70% context, avoid new major operations after 75%, and stop before 80%.
Present your complete strategic plan and the most important creative decisions requiring my approval.
Stop and wait for approval.
~~~~~~

## Appendix 3: the owner's #077A answers (2026-12-22)
Claude's questions and the owner's answers.

### Question 1
~~~~~~text
You said #076 (Freight Elevator and Security Antechamber art) is complete, but the project files still list it as a candidate waiting for your playtest verdict: not promoted to the working place, not committed, and not in the D: backup. What is its real status?
~~~~~~

**Answer**
~~~~~~text
Accepted, close it
~~~~~~

### Question 2
~~~~~~text
Which premise should Chapter 1's surface location use? It must explain the freight lift and underground facility already built, and give the surface monster its own rule. All names and backstory stay proposals until you approve them.
~~~~~~

**Answer**
~~~~~~text
I want to develop the Mourner's melody into a central, interconnected surface gameplay sequence rather than merely a stun ability.

Explore a former residence within the research compound containing an upright piano, an incomplete musical score, personal belongings belonging to the married couple and a damaged mechanical music box.

Players must investigate multiple buildings, solve varied environmental puzzles, discover missing sections of the melody and recover components required to restore musical equipment.

I want the Mourner's humming to be audible outside the residence while players investigate.

Explore an encounter in which attempting an incomplete or unfamiliar melody causes her humming to stop. She approaches the house, appears at the window and potentially breaks through it, triggering a dangerous search sequence.

Players must hide in closets, escape intelligently or distract her to protect teammates. After the search, she returns to her routine and players resume their investigation.

Completing the original melody should produce a different emotional and mechanical response, reflecting her recognition of a song connected to her husband, the Listener.

Explore how this could:

- Temporarily interrupt or distract her.
- Reveal an important narrative fragment.
- Enable progression towards the underground seal.
- Restore a portable musical countermeasure.
- Establish a recurring musical motif that reappears underground.

Avoid making every incorrect input trigger an identical scripted jumpscare. Distinguish memorable authored events from reusable dynamic monster behavior.

Do not reduce the puzzle to collecting several arbitrarily placed identical items. Each missing component or piece of evidence should have a logical location and an interesting acquisition challenge.

Ensure the complete musical puzzle is accessible to players without musical knowledge or reliable audio perception.

Evaluate solo and four-player gameplay, hiding availability, puzzle state persistence, death recovery, repeated attempts and potential softlocks.

The piano, music box, exact buildings and narrative events remain design proposals. Recommend the strongest feasible combination before implementation.

For M8, prioritize proving this entire sequence with placeholder geometry, temporary sounds, simple interactions and a functional monster prototype. Leave polished models, animation, cinematic production and final music composition for later.

Remain in Plan Mode.
~~~~~~

### Question 3
~~~~~~text
A monster catch is instantly lethal. In a long expedition, what should happen to the caught player?
~~~~~~

**Answer**
~~~~~~text
Approve Option A, shared team reserve, as the initial death-system prototype.

Preserve instant lethal catches and unique monster screamers. Players briefly spectate before returning at the last secured checkpoint.

Recovery must never occur immediately beside the monster. Prevent critical-item loss, progression softlocks and duplicate recovery-credit charges during a team wipe.

Investigate party-size scaling, solo balance, checkpoint placement and protection against griefing through deliberate repeated deaths.

Recovery numbers remain provisional until gameplay testing. Consider permanent death without recovery credits for Nightmare difficulty.

Do not monetize recovery credits or revives. Death must retain meaningful consequences.
~~~~~~

### Question 4
~~~~~~text
Today the vault gives a random artifact (common to forbidden) and carrying it out is the win condition. The new story needs evidence of the company's wrongdoing. What should the vault hold?
~~~~~~

**Answer**
~~~~~~text
I want to preserve the existing randomized artifact system, but fundamentally redefine the vault's role in UNSEALED.

The vault must become the narrative and gameplay climax of Chapter 1, not merely a randomized item container or a location containing one confidential document.

## Mandatory evidence

The vault must contain guaranteed primary evidence that reveals a significant truth about the company's experiments, the underground incident and potentially the connection between the Mourner and the Listener.

Recovering this evidence and escaping should be the primary expedition objective.

Essential story progression must never depend on randomized loot.

## Optional randomized discoveries

Preserve and evaluate the existing artifact randomization, rarity and recovery systems.

Explore using randomized discoveries for optional employee histories, classified records, experimental objects, additional narrative fragments, equipment blueprints and other meaningful rewards.

These discoveries could populate a future Evidence Archive in the social lobby and encourage replaying completed expeditions.

Do not create randomized progression gates, mandatory grinding or paid randomized rewards.

## Risk and reward

Explore optional artifacts that introduce distinctive recovery complications when removed from containment, such as sound disturbances, resource demands, environmental changes or additional carrying responsibilities.

Players should be able to escape with the mandatory evidence alone or voluntarily accept additional risk to recover valuable secondary discoveries.

These mechanics must support solo and four-player expeditions.

## Vault progression

Design the process of accessing the vault as the culmination of multiple interconnected underground objectives.

Evaluate meaningful reuse of the existing PowerRoom, Security Terminal, vault mechanics, artifact carrying, Listener behavior and elevator extraction.

Opening the vault should reveal important evidence and alter the expedition's state, creating a tense final escape rather than simple backtracking.

## Future chapter connection

Explore using the recovered primary evidence to reveal another company location and establish a natural reason for the protagonists to continue investigating.

The exact mythology, experiments, artifacts and future locations remain proposals requiring approval.

## Planning scope

Compare several coherent vault designs and recommend the smallest compelling implementation for M8.

Identify existing systems that can be reused, necessary changes, multiplayer implications, anti-softlock requirements and opportunities for future expansion.

Do not resume artistic vault production. Prototype the narrative and gameplay functions through graybox mechanics first.

Remain in Plan Mode.

I want opening the vault to initiate a distinct final act of Chapter 1 rather than immediately ending the expedition.

After obtaining the mandatory evidence and optional artifacts, players must return through a dynamically altered facility and ultimately escape from the surface.

Explore an Expedition Event Director that changes the state of the authored map after the vault is opened, including emergency lighting, power failures, security lockdowns, blocked passages, newly accessible shortcuts, altered monster behavior and environmental incidents.

Do not randomly rearrange the entire physical map. Preserve geography and player knowledge while introducing curated, unpredictable changes.

Every generated escape scenario must remain solvable, navigable and fair for 1–4 players.

I also want to explore a climactic encounter involving both the Mourner and the Listener simultaneously.

The preferred narrative direction is that the Mourner remains restricted to the surface throughout normal gameplay, but the Listener may reach the surface after the final containment breach through a logically established route.

Players would then face both monsters' contrasting survival mechanics.

Explore a final use of the reconstructed melody or communications system that creates an emotionally meaningful moment of recognition between the entities and provides an opportunity to escape.

Do not automatically turn this into a conventional boss fight. Consider survival, distraction, environmental interaction and narrative-driven escape.

Evaluate how the existing freight elevator, extraction lifecycle, spectating and Results systems can be reused.

Avoid unnecessary backtracking, arbitrary death traps, unsolvable randomized routes, repetitive chores and overwhelming combinations of simultaneous threats.

For M8, propose a minimal graybox version with a limited number of validated escape-state variations. Advanced procedural events, polished cinematics and the complete dual-monster finale can be phased according to gameplay results.

These are creative directions and proposals, not finalized lore or approved technical implementations.

Remain in Plan Mode.
~~~~~~
