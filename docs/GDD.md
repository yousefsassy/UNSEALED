# UNSEALED — Game Design Document

Tags: **[Slice]** means the first internal vertical slice (built, M0 to M7), **[M8]** means the playable Chapter 1 (planned, not implemented), **[Later]** means after M8. Items still tagged **[MVP]** come from the older MVP track, which M8 to M12 replaced on 2026-12-22; they are later ideas ([ROADMAP](ROADMAP.md) "Later ideas").
Chapter 1 in detail, with every entry labelled confirmed, direction, proposal, default or open: [M8_DESIGN](M8_DESIGN.md).
Owner decisions are marked ✅. Anything marked TBD needs the owner. Do not invent it.

## 1. Vision
- **Tagline:** *Some things were never meant to be opened.*
- ✅ **Genre:** Narrative-driven cooperative survival horror for 1–4 players: investigate, solve, survive, uncover the truth, escape. Optional randomized artifact recovery. Not primarily an extraction shooter.
- **Platform:** Roblox. Written in Luau, played in first person, for 1–4 players per expedition.
- ✅ **Session length:** No target. Duration follows from content.
- **Players:** accessible to new Roblox players, with enough depth, mastery and progression for veterans.
- **Core emotion:** fear against curiosity. Players should be terrified *and* excited to open the next vault.
- **Not:** a generic SCP clone, a string of jumpscares, or simulator aesthetics.
- ✅ **Tone:** suspense-led psychological horror with minimal blood.
- ✅ **Intended identity:** sophisticated, disturbing, mysterious, immersive and psychologically unsettling.

### Permanent creative references ✅ (owner, #092, 2026-12-25)
Enduring design references for **all** chapters. Take inspiration from their general design principles; mechanics, environments, characters, narrative and encounters stay original.

| Reference | What the owner values in it |
|---|---|
| **Silent Hill** | Disturbing psychological horror; symbolism and environmental storytelling; uncomfortable, mysterious environments; emotionally significant puzzles and encounters |
| **Resident Evil** | Sophisticated environmental puzzles; interconnected level design; meaningful exploration and backtracking; tension between investigation and survival |
| **The Outlast Trials** | Interactive and varied objectives; cooperative pressure and coordination; environmental interruptions during tasks; unpredictable enemy encounters |
| **[We Escaped a Twisted Game](https://store.steampowered.com/app/2524930/We_Escaped_a_Twisted_Game/)** (Deluded Games, Steam) | Atmospheric darkness and localized lighting; disturbing interiors; environmental puzzle-solving; cooperative discovery and communication; horror integrated into the investigation itself |
| **The Mimic** (Roblox) | Oppressive atmosphere; lighting contrasts; immersive horror environments within Roblox |

*How to read the fourth one:* it is made for exactly two players who talk to each other. UNSEALED also works alone and without chat (pillar 5), so sharing what each player sees is always a choice, never a requirement.
Light: [VISUAL_DIRECTION](VISUAL_DIRECTION.md) §1. What each phase has to deliver: [ROADMAP](ROADMAP.md) "Creative quality requirements".

### Pillars
1. **Earned randomness.** Players earn vault contents through play. There is no paid gambling, no paid rerolls and no paid luck. The server decides every roll.
2. **Fair, learnable horror.** Every entity has rules, warning signs and counterplay. The game never causes arbitrary or unavoidable deaths.
3. **Grounded realism broken by the impossible.** Cold-War industrial architecture against impossible phenomena.
4. **Tasks are about observation, communication and vulnerability,** not holding a button.
5. **Solo works and co-op is richer.**
6. ✅ **Monsters are people.** Each has a history that explains how it hunts.

## 2. Story and world
- In 1987, an organization discovered a substance that can store fragments of reality. It used the substance to contain artifacts, creatures, memories and impossible environments inside underground vaults.
- Communication with the facility stopped, and the facility was sealed.
- ✅ Players are **former employees investigating the company's wrongdoing**.
- Every opened vault weakens the boundaries between realities.
- The story is told through cinematics, environmental storytelling, research documents, transmissions, artifacts and live events.
- ✅ **Exterior biome:** isolated, snow-covered mountains.
- The mythology is not final.

### Chapter 1: The Undelivered Message
✅ The premise is the approved foundation. **The rest of this summary is Proposed, not canon.** Detail: [M8_DESIGN](M8_DESIGN.md) §3.
- *He listens for her, she watches for him, and the company kept from each of them what the other had said.*
- The station's senior listener objected to the experiments below. The company continued. He sealed the facility from inside, locked a full account in the vault and sent one last message up the line. The company erased it and told his wife he had deserted.
- She became **the Mourner**, waiting on the surface where he would come home. He became **the Listener**, who treats every sound that is not hers as an intruder.
- Players rebuild the couple's duet, open the seal, recover his recording from the vault and broadcast it to her while they escape. The evidence points to a second facility.

## 3. Core loop
✅ Three loops support each other (owner, 2026-12-22):
1. **Moment:** explore, solve, survive, discover.
2. **Expedition:** prepare, investigate, recover evidence and artifacts, escape, be rewarded.
3. **Long-term:** collect, progress, master, customise, play with friends, open new chapters.

✅ **Chapter flow [M8]:** lobby → surface → seal → descent → facility → vault → altered escape → lobby. The lobby itself is M9. Opening the vault starts a distinct final act; it does not end the expedition.

**[Slice], as built:** deploy, restore power, open the vault, take the artifact, leave by the freight lift.

## 4. Tasks
Tasks gate vault access. Each needs a meaningful decision, vulnerability, observation, communication or interaction with the environment. Hold-to-interact must not be the main mechanic. Tasks must support solo and co-op, and their placement and requirements vary between expeditions.

| Task | Concept | Tag |
|---|---|---|
| Electrical restoration / power routing | Junction box with colour-coded crossed wires to route onto numbered terminals, an ammeter and breaker lamps. Restoring power makes machinery noise. | **[Slice]** |
| Frequency calibration | Match an oscilloscope waveform with analog knobs | [MVP] |
| Security surveillance | A CRT camera wall: observe, spot changes, relay information | [MVP] |
| Pressure regulation | Gauge cluster and valve wheels; balance against a log | [Later] |
| Anomaly identification | Observe a contained anomaly and classify it correctly | [Later] |
| Evidence reconstruction / authorization codes | Link documents and photos into a code | [Later] |

### Chapter 1 puzzles [M8]
Untested defaults. Dependency graph and rules: [M8_DESIGN](M8_DESIGN.md) §5 and §6. ✅ Difficulty comes from reasoning, never from arbitrary answers or fetch quests.

| Puzzle | Concept |
|---|---|
| Station power | Read the gauge plate, set the valves, then the breaker |
| His call | Compare the altered log with the punched tape, then set the line to the residence |
| Her answer | Complete the score from clues around the compound and find the piano's missing hammers |
| The duet | Perform both halves. Only the order of notes counts, never rhythm or speed |
| The seal | Station power, the keeper's key and the lever order on his release card |
| Security terminal | **Under review (#084A), decided in C2.** B2 prototype: two circuits for three uses (Records door, Gallery door, corridor lights) |
| Records Archive | Staff number → index card → case file |
| Listening Gallery | Match the station map's bearing to the right horn |

ProximityPrompt is only the *entry point*. The task itself is a real interaction.

## 5. Vaults and artifacts
- Players earn vault access through gameplay. Opening a vault is cinematic, suspenseful and rewarding: alarms, red emergency light, the radial locking pistons of the reference vault door, then the reveal.
- ✅ **The vault always holds the guaranteed primary evidence; the artifact is optional and never gates the story.** [M8]
- ✅ **No artifact reaches a public release without narrative, collection or gameplay value.**
- Contents can also be supplies, artifacts, dangerous anomalies or extraordinary encounters.
- Each artifact has a **benefit and a supernatural consequence**.
- The slice and Chapter 1 have 1 vault. More vault types are [Later].

### Rarity table (provisional, configurable in `src/shared/Config`)
| Tier | Weight % |
|---|---|
| Common | 45 |
| Uncommon | 28 |
| Rare | 17 |
| Epic | 7 |
| Legendary | 2.7 |
| Forbidden | 0.3 |

### Artifacts (established)
✅ The owner sets canonical rarities. Any rarity marked TBD waits for balancing. Do not guess it.

| Artifact | Benefit | Consequence | Rarity |
|---|---|---|---|
| Emergency Supplies | Supplies | — | **Common** |
| Whispering Radio | Detects entities | Produces false transmissions | **Uncommon** |
| Blind Eye | Reveals hidden rooms | Disrupts light sources | **Rare** |
| Broken Clock | Temporarily freezes entities | Temporal distortions | **Epic** |
| Mirror Heart | Creates a decoy | Releases a hostile reflection | **Legendary** |
| Black Lantern | Reveals invisible creatures | Attracts certain entities | TBD |
| Dead Compass | Locates hidden vaults | May point toward danger | TBD |
| Hollow Key | Bypasses certain doors | Awakens a dormant entity | TBD |
| Living Map | Reveals rooms | Occasionally changes | TBD |
| The First Seal | Triggers an extraordinary forbidden encounter | — | **Forbidden** ✅ |

- **[Slice]** has one randomized outcome per vault opening among six canonical outcomes, one per tier, at the table's weights (owner, 2026-12-08; replaces the earlier three-artifact, re-normalized pool): Emergency Supplies, Whispering Radio, Blind Eye, Broken Clock, Mirror Heart, The First Seal. Artifacts are identified, revealed and carried; **no benefit or consequence is implemented yet**, and the First Seal encounter is [Later]. One carrier at a time.
- **[MVP]** has 6 artifacts (which ones is TBD).
- ✅ Extraction rewards are **team-shared** by preference. Exact distribution rules are set at the extraction and progression milestone.

## 6. Reality instability [Later]
Instability is a shared level that rises when vaults open and anomalies are released. Its stages are **Stable → Disturbed → Unstable → Critical → Collapse**.
- **Effects:** lighting failures, unexplained sounds, false doors, shifting corridors, extra entities, unreliable equipment, distortions, emergency extraction.
- **Fairness:** it must raise tension while staying fair, and players must control how much risk they accept.
- **[Slice]:** opening the vault directly alerts the Listener. There is no instability meter, and none in M8.

## 7. Entities
Each entity needs distinct behaviour, recognisable warning signs, consistent rules, learnable countermeasures, and its own audio and visual identity. Sound detection is the Listener's rule, not a game-wide one ([DECISIONS](DECISIONS.md), 2026-12-12). It must not rely mainly on jumpscares. ✅ [M8] A catch is instantly lethal, and each monster's face reveal appears only on a catch; lethal never means unavoidable. Silhouette rule: show entities against light, never in close detail.

| Entity | Behaviour | Tag |
|---|---|---|
| **The Listener** | Hunts by gameplay sound: footsteps (sprint > walk > crouch), machinery, tasks, vault mechanisms. Counterplay: crouch, stay still, avoid noisy actions while it listens. A warning cue always comes before a hunt. [M8] A catch is lethal; the 3 s warning stays guaranteed. (In the slice code two strikes kill.) | **[Slice]** |
| **The Mourner** | Hunts by **sight and disturbed things**, on the surface only. Counterplay: closets are the primary reliable survival tool, darkness and crouching avoid notice, putting things back prevents a disturbance, and the couple's melody interrupts her. Her humming tells players where she is; silence is the warning. She cannot be permanently defeated. Rules: [M8_DESIGN](M8_DESIGN.md) §6. | **[M8]** |
| The Mimetic | Disguises itself as a teammate, with subtle behavioural inconsistencies | [MVP] |
| The Broadcaster | Manipulates announcements, objective text and security screens | [MVP], or Reflection |
| The Reflection | Travels through reflective surfaces | [MVP], or Broadcaster |
| The Origin | Rare major anomaly. Rewrites the architecture and triggers a special escape. | [Later] |

✅ The Listener and The Origin need **original silhouettes**; the reference images resemble third-party designs. The owner approves final creature designs.

## 8. Horror Director [Later]
M8 has no general director. Its three curated escape states ([M8_DESIGN](M8_DESIGN.md) §7.4) are plain data and the foundation for one.
- **Inputs:** time since the last encounter, team health and survivors, resources, player separation, instability, past encounters, and progress.
- **Aim:** cycle through anticipation, tension, adrenaline, relief and uncertainty.
- **Constraint:** it never causes an arbitrary or unavoidable death.

## 9. World structure
- **[M8] Chapter 1:** full graph with connections and shortcuts: [M8_DESIGN](M8_DESIGN.md) §4. ✅ The places are confirmed; the layout is a default until the graybox.
  - **Surface (the Mourner):** road and gate, gatehouse, yard, residence, generator house, signals hut, sound mirrors, lift headworks with the seal.
  - **Underground (the Listener):** the six existing rooms (landing, corridor, Power Room, service tunnel, antechamber, vault) plus the Records Archive and the Listening Gallery.
  - ✅ The map is never randomly rearranged as a whole.
- **[Later]** Surface HQ, Sector A (Administration), Sector B (Research labs), Sector C (Central containment), Sector D (Impossible architecture), Sector X (Forbidden vaults).
- **[Later]** Maps are built from handcrafted modular room templates plus controlled procedural generation. Generation guarantees valid navigation, reachable objectives, accessible vaults and extraction routes.
- **[Slice]:** a handcrafted graybox of about 5 rooms.
- **[Later]:** one sector of 10–15 generated rooms.

## 10. Cinematic introduction [Later]
The intro runs 25–35 s, can be skipped, and is shorter for returning players. Sequence:
1. A transport truck at night, in snow and mountains.
2. The facility in the cliff.
3. The freight elevator.
4. The descent.
5. The doors open.

It must not come before a working prototype.

## 11. Multiplayer and progression
| Feature | Tag | Owner decision |
|---|---|---|
| Solo and 1–4 player co-op | [Slice] (solo + 2-player test) | — |
| ✅ Shared team reserve: a catch is lethal, the player spectates, then returns at the last secured checkpoint while the reserve lasts. An empty reserve makes death final | [M8] prototype | Numbers are playtest parameters ([M8_DESIGN](M8_DESIGN.md) §8). In the slice code death still means spectating until the round ends |
| Rejoin the same expedition after a disconnect | [M8] | Default rules: leaving safely gives a free rejoin at the checkpoint, leaving while hunted counts as a death |
| ✅ No sprint stamina; noise is the cost of sprinting | [Slice] | — |
| Equipment-based specializations, clearance levels, artifact collections, research journals, equipment progression, personal containment room, achievements, rotating challenges | [Later] | — |

Progression adds options and knowledge. It should never remove the horror through excess power.

### Long-term game (vision ✅, contents Proposed)
✅ **UNSEALED is not a one-time story.** Players return with different friends, learn the map, complete collections and open new chapters.

| Area | Vision | When |
|---|---|---|
| Replay | New clue paths, encounters, events, discoveries and escape states on a map players learn to master | Foundations in M8, more in M12+ |
| Collection | Artifact sets, documents and employee histories in the Evidence Archive | Basic in M9, grows with content |
| Earned rewards | Titles, archive displays, flashlight skins for finishing, exploring and mastering | First few in M10 |
| Optional premium cosmetics | Flashlight and equipment skins, outfits, emotes, inspection animations, archive decoration | A small set may come before the first public release, decided in M11 |
| Complete economy and extensive shop | Wider catalogue, seasonal items | M12+ |

- ✅ **Never sold:** revives, reserve charges, survival advantages, random rewards, story.
- **Cosmetics never change play or mood:** a flashlight skin changes the object, never the beam, because the beam decides what the Mourner sees.

## 12. Live events [Later]
The Blackout, Vault 000, The Signal, The Inversion. They change the world and advance the story. Community milestones and cross-server events come later. No LiveOps infrastructure before then.
