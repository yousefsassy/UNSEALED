# UNSEALED — Game Design Document

Tags: **[Slice]** means the first internal vertical slice, **[MVP]** means the first playable MVP, **[Later]** means after the MVP.
Owner decisions are marked ✅. Anything marked TBD needs the owner. Do not invent it.

## 1. Vision
- **Tagline:** *Some things were never meant to be opened.*
- **Genre:** cinematic survival horror, co-op extraction, roguelike exploration, psychological and supernatural horror, randomized artifact discovery.
- **Platform:** Roblox. Written in Luau, played in first person, for 1–4 players per expedition.
- **Session length:** 15–25 min for the full game, 10–15 min for the MVP, about 5–8 min for the slice. *The slice target is deferred (owner, 2026-12-12, #065): the current slice runs about one minute at a natural pace, and duration should follow from meaningful content, never from padding ([DECISIONS](DECISIONS.md)).*
- **Players:** accessible to new Roblox players, with enough depth, mastery and progression for veterans.
- **Core emotion:** fear against curiosity. Players should be terrified *and* excited to open the next vault.
- **Not:** a generic SCP clone, a string of jumpscares, or simulator aesthetics.
- ✅ **Tone:** suspense-led psychological horror with minimal blood.

### Pillars
1. **Earned randomness.** Players earn vault contents through play. There is no paid gambling, no paid rerolls and no paid luck. The server decides every roll.
2. **Fair, learnable horror.** Every entity has rules, warning signs and counterplay. The game never causes arbitrary or unavoidable deaths.
3. **Grounded realism broken by the impossible.** Cold-War industrial architecture against impossible phenomena.
4. **Tasks are about observation, communication and vulnerability,** not holding a button.
5. **Solo works and co-op is richer.**

## 2. Story and world
- In 1987, an organization discovered a substance that can store fragments of reality. It used the substance to contain artifacts, creatures, memories and impossible environments inside underground vaults.
- Communication with the facility stopped, and the facility was sealed.
- Decades later, a corporation hires expedition teams of recovery agents: **Enter. Recover. Survive. Return.**
- Every opened vault weakens the boundaries between realities.
- The story is told through cinematics, environmental storytelling, research documents, transmissions, artifacts and live events.
- ✅ **Exterior biome:** isolated, snow-covered mountains.

## 3. Core loop
1. Prepare equipment at HQ.
2. Deploy into the facility.
3. Explore modular environments.
4. Complete tasks and investigate anomalies.
5. Unlock a restricted vault.
6. Reveal its randomized contents.
7. Survive the consequences.
8. **Decide whether to extract or go deeper.** This is the key recurring decision.
9. Extract with the recovered artifacts.
10. Progress, collect, upgrade, and redeploy.

The slice covers steps 2–7 and 9 with a single vault, so the extract-or-continue decision starts in the MVP.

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

ProximityPrompt is only the *entry point*. The task itself is a real interaction.

## 5. Vaults and artifacts
- Players earn vault access through gameplay. Opening a vault is cinematic, suspenseful and rewarding: alarms, red emergency light, the radial locking pistons of the reference vault door, then the reveal.
- Contents can be supplies, artifacts, dangerous anomalies or extraordinary encounters.
- Each artifact has a **benefit and a supernatural consequence**.
- The slice has 1 vault. The MVP has 3 vault types (TBD).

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

## 6. Reality instability [MVP]
Instability is a shared level that rises when vaults open and anomalies are released. Its stages are **Stable → Disturbed → Unstable → Critical → Collapse**.
- **Effects:** lighting failures, unexplained sounds, false doors, shifting corridors, extra entities, unreliable equipment, distortions, emergency extraction.
- **Fairness:** it must raise tension while staying fair, and players must control how much risk they accept.
- **[Slice]:** opening the vault directly alerts the Listener. No instability meter yet.

## 7. Entities
Each entity needs distinct behaviour, recognisable warning signs, consistent rules, learnable countermeasures, and its own audio and visual identity. Sound detection is the Listener's rule, not a game-wide one ([DECISIONS](DECISIONS.md), 2026-12-12). It must not rely mainly on jumpscares. Silhouette rule: show entities against light, never in close detail.

| Entity | Behaviour | Tag |
|---|---|---|
| **The Listener** | Hunts by gameplay sound: footsteps (sprint > walk > crouch), machinery, tasks, vault mechanisms. Counterplay: crouch, stay still, avoid noisy actions while it listens. A warning cue always comes before a hunt. | **[Slice]** |
| The Mimetic | Disguises itself as a teammate, with subtle behavioural inconsistencies | [MVP] |
| The Broadcaster | Manipulates announcements, objective text and security screens | [MVP], or Reflection |
| The Reflection | Travels through reflective surfaces | [MVP], or Broadcaster |
| The Origin | Rare major anomaly. Rewrites the architecture and triggers a special escape. | [Later] |

✅ The Listener and The Origin need **original silhouettes**; the reference images resemble third-party designs. The owner approves final creature designs.

## 8. Horror Director [MVP v1]
- **Inputs:** time since the last encounter, team health and survivors, resources, player separation, instability, past encounters, and progress.
- **Aim:** cycle through anticipation, tension, adrenaline, relief and uncertainty.
- **Constraint:** it never causes an arbitrary or unavoidable death.

## 9. World structure
- Surface HQ, Sector A (Administration), Sector B (Research labs), Sector C (Central containment), Sector D (Impossible architecture), Sector X (Forbidden vaults).
- Maps are built from handcrafted modular room templates plus controlled procedural generation. Generation guarantees valid navigation, reachable objectives, accessible vaults and extraction routes.
- **[Slice]:** a handcrafted graybox of about 5 rooms.
- **[MVP]:** one sector of 10–15 generated rooms.

## 10. Cinematic introduction [MVP, late]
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
| ✅ Death means spectating until the round ends | [Slice] | — |
| ✅ Downed/rescue and Remote Operator after death | [MVP] | — |
| ✅ No sprint stamina; noise is the cost of sprinting | [Slice] | — |
| Equipment-based specializations, clearance levels, artifact collections, research journals, equipment progression, personal containment room, achievements, rotating challenges | [Later] | — |

Progression adds options and knowledge. It should never remove the horror through excess power.

## 12. Live events [Later]
The Blackout, Vault 000, The Signal, The Inversion. They change the world and advance the story. Community milestones and cross-server events come later. No LiveOps infrastructure before then.
