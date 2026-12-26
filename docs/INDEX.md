# UNSEALED — Knowledge index

Project home for Obsidian and Tier 1 reading for every session. It says where each answer lives and doesn't copy it. Status lives in [ROADMAP](ROADMAP.md) and [CURRENT_MILESTONE](CURRENT_MILESTONE.md).

## Authority
When sources disagree, the higher one wins. If the implementation conflicts with an approved requirement, report it. Never treat either one as correct without saying so.
1. Owner-approved requirements and explicit current instructions.
2. [CLAUDE.md](../CLAUDE.md): project rules and permission boundaries.
3. UNSEALED design, architecture and milestone docs (this folder, [assets/README](../assets/README.md), [places/README](../places/README.md)).
4. Verified source code, assets and runtime behaviour.
5. Official Roblox, Blender and tool documentation for external technical facts. Check time-sensitive facts (engine features, API behaviour, quotas, platform policies) against the current official docs (`rbx-docs-search`).
6. External fwjelaa vault notes, worked examples and skills ([EXTERNAL_REFERENCES](EXTERNAL_REFERENCES.md)).
7. General agent suggestions.

External references never override UNSEALED's architecture, creative direction, security rules or approval gates.

## Reading tiers
Tiers 1–3 are defined in [CLAUDE.md](../CLAUDE.md) "Session workflow"; this index is Tier 1. Read by heading: `grep -n '^#' <file>`, then that section's line range. Large files (words): DEVLOG (~15k), M7_P3_PROPOSAL (~13k), `places/recovery/M2_build_commands.md` (~10k), ARCHITECTURE (~9k), `assets/README.md` (~6k). Never re-analyse `references/`.

## Where to find it
| Question | Source (section) |
|---|---|
| **M8 working design** (Chapter 1: story, world, puzzles, monsters, vault, finale, death, systems); every entry labelled | [M8_DESIGN](M8_DESIGN.md) |
| **M8-B2 acceptance (#087):** the owner's feedback, final regression, checkpoint | [m8_b2/ACCEPTANCE_087](m8_b2/ACCEPTANCE_087.md) |
| **Creative quality requirements** (#087) for every phase from C1a | [ROADMAP](ROADMAP.md) ("Creative quality requirements") |
| **M8-B2 approved plan and owner decisions** (#083): architecture, sequence, tests | [M8_B2_PLAN_083](M8_B2_PLAN_083.md) |
| M8-B2 playtest guide (played by the owner, #087) | [m8_b2/PLAYTEST_GUIDE](m8_b2/PLAYTEST_GUIDE.md) |
| **M8-C1 technical handoff** (C1a and C1b): what stays, what is replaced and in which phase | [M8_C1_HANDOFF](M8_C1_HANDOFF.md) |
| **Chapter 1 creative proposal** (#086): direction approved, details provisional, story not canon; M8_DESIGN wins | [M8_CREATIVE_PROPOSAL_086](M8_CREATIVE_PROPOSAL_086.md) |
| **M8-C1a step 2, Pause 1: the owner's playtest guide** | [m8_c1a/PLAYTEST_PAUSE1](m8_c1a/PLAYTEST_PAUSE1.md); sounds to choose: [m8_c1a/SOUNDS_S20](m8_c1a/SOUNDS_S20.md); her spoken lines (built, how to play them): [m8_c1a/HER_VOICE_098](m8_c1a/HER_VOICE_098.md); numbers: [m8_c1a/RESULTS](m8_c1a/RESULTS.md) "C1a step 2" |
| **M8-C1a step 2, The Duet: the mandate** (S2.0 and S2.1 authorised, #094): mandate, safeguards, contracts, order of work | [m8_c1a/STEP2_BRIEF_094](m8_c1a/STEP2_BRIEF_094.md) |
| M8-C1a step 2 approved plan (Part 1 wins over Part 2; frozen) | [M8_C1A2_PLAN_093](M8_C1A2_PLAN_093.md) |
| **Permanent creative references and identity** (#092, every chapter) | [GDD](GDD.md) (§1 "Permanent creative references") |
| **Lighting vision: darkness interrupted by light** (#092, every chapter) | [VISUAL_DIRECTION](VISUAL_DIRECTION.md) (§1) |
| **M8-C1a step 1, the ordinary night (closed technically, #088B to #094):** what counts as done; results so far | [m8_c1a/ACCEPTANCE_NOTES_088B](m8_c1a/ACCEPTANCE_NOTES_088B.md); [m8_c1a/RESULTS](m8_c1a/RESULTS.md) |
| M8-C1a step 1 approved plan (Part 1 wins over Part 2; frozen) | [M8_C1A_PLAN_088](M8_C1A_PLAN_088.md) |
| M8-C1a: the owner's playtest of Between the Coats, first against refined version | [m8_c1a/PLAYTEST_COATS](m8_c1a/PLAYTEST_COATS.md) |
| M8-C1a: somebody on a tank or a roof, five answers (decided: 5, #091) | [m8_c1a/PLAYTEST_PERCHES](m8_c1a/PLAYTEST_PERCHES.md); map of every place she cannot reach: `m8_c1a/safe_spots.luau` |
| **M8-C1a: the horror test** (guide, form, questions; not yet held) | [m8_c1a/HORROR_TEST](m8_c1a/HORROR_TEST.md); numbers from its log: `m8_c1a/night_log.py` |
| The Mourner, closets, warnings in code | [ARCHITECTURE](ARCHITECTURE.md) ("The ordinary night"); reference runs of the Listener: [m8_c1a/LISTENER_BASELINE_088](m8_c1a/LISTENER_BASELINE_088.md) |
| M8-C1a start brief (background; the plan wins) | [M8_C1_CREATIVE_HANDOFF](M8_C1_CREATIVE_HANDOFF.md) |
| M8-B2 start brief (background; the plan wins): state, scope, constraints, questions to settle first | [M8_B2_HANDOFF_081](M8_B2_HANDOFF_081.md) |
| **M8-B1 acceptance (#081):** the owner's words, checkpoint, closeout checks | [m8_b1/ACCEPTANCE_081](m8_b1/ACCEPTANCE_081.md) |
| Open items after M8-B1 and the phase that settles each | [ROADMAP](ROADMAP.md) ("Open after M8-B1") |
| M8-B1 walk guide | [m8_b1/WALK_GUIDE](m8_b1/WALK_GUIDE.md) |
| **M8-B1 house and readability correction (#080):** changes, checks, perches, C1 questions, captures | [m8_b1/REVISION_080](m8_b1/REVISION_080.md); plan and approvals [m8_b1/PLAN_080](m8_b1/PLAN_080.md); `docs/screenshots/M8_B1/revision_080/` |
| M8-B1 spatial review for the owner (#079), labelled captures | [m8_b1/REVIEW_079](m8_b1/REVIEW_079.md); `docs/screenshots/M8_B1/review_079/` |
| M8-B1 validation results of the #079 layout, walking times, geometry changes | [m8_b1/RESULTS](m8_b1/RESULTS.md); checks in `docs/m8_b1/route_check.luau`; captures in `docs/screenshots/M8_B1/` |
| M8-B1 blockout: state before validation (history) | [M8_B1_HANDOFF_2](M8_B1_HANDOFF_2.md) |
| M8-B1 blockout: start brief, gates, technical findings | [M8_B1_HANDOFF](M8_B1_HANDOFF.md) |
| M8-B1 layout, door table, diagrams, validation (#078B) | [M8_B1_PLAN_078B](M8_B1_PLAN_078B.md); `docs/m8_b1/` |
| M8 strategic plan as approved (frozen record, with the owner's #077B answers and revision 1) | [M8_STRATEGIC_PLAN_077B](M8_STRATEGIC_PLAN_077B.md) |
| M8 audit, reuse map and the owner's #077 direction, brief and answers (frozen record) | [M8_STRATEGIC_HANDOFF_077A](M8_STRATEGIC_HANDOFF_077A.md) |
| M8 phases, acceptance criteria, graybox checks; M9 to M12+ | [ROADMAP](ROADMAP.md) ("M8", "After M8", "Acceptance criteria › M8") |
| What we are building; slice vs M8 vs Later | [GDD](GDD.md) (§1 Vision, §3 Core loop, §11 Multiplayer and progression) |
| Milestone status and acceptance criteria | [ROADMAP](ROADMAP.md) (table; "Acceptance criteria") |
| Bugs, deferred work, M7 and MVP backlog, publish prerequisites | [ROADMAP](ROADMAP.md) ("M7 obligations: suspended, not done", "Later ideas", "M7 visual polish backlog", "M7 backlog from M5", "M7 backlog from M6", "M6 known limitations", "MVP backlog from M5", "Deployment prerequisite") |
| Current phase, next task, open tests | [CURRENT_MILESTONE](CURRENT_MILESTONE.md) |
| Ownership, Rojo mapping, boot order, module list | [ARCHITECTURE](ARCHITECTURE.md) §1–3 ("Current module list") |
| Remotes and their validation | [ARCHITECTURE](ARCHITECTURE.md) §5 ("Remote registry") |
| Noise, flashlight, interaction, electrical task, vault | [ARCHITECTURE](ARCHITECTURE.md) §3 subsections |
| Listener rules, warning guarantees, `Reset` | [ARCHITECTURE](ARCHITECTURE.md) §3 "Listener (M5)"; [ROADMAP](ROADMAP.md) "Acceptance criteria › M5" |
| Listener animation and audio contract | [ARCHITECTURE](ARCHITECTURE.md) §3 "Listener presentation", "Listener audio" |
| Round lifecycle, extraction, results, spectating | [ARCHITECTURE](ARCHITECTURE.md) §3 "Round lifecycle (M6)" |
| Planned systems (M8, then the older MVP target) | [ARCHITECTURE](ARCHITECTURE.md) §4 |
| Facility rooms and names (incl. `FreightElevator`) | [ARCHITECTURE](ARCHITECTURE.md) §7 "Facility" |
| Seeds and randomness | [ARCHITECTURE](ARCHITECTURE.md) §6 |
| Tests, harnesses, Studio hooks | [ARCHITECTURE](ARCHITECTURE.md) §8; [tests/README](../tests/README.md) |
| Performance budgets | [ARCHITECTURE](ARCHITECTURE.md) §9 |
| Art direction, palette, lighting values | [VISUAL_DIRECTION](VISUAL_DIRECTION.md) |
| Onboarding the 3D artist: setup, art and model rules, handover | [ARTIST_GUIDE](ARTIST_GUIDE.md) |
| Blender → Roblox model, rig and clip pipeline | [assets/README](../assets/README.md) ("Conventions", "FBX export settings", "The Listener" › "Rig assembly procedure") |
| Uploaded asset IDs, ownership, permissions | [assets/README](../assets/README.md) ("Roblox import and asset registry", "Listener audio registry"); [ROADMAP](ROADMAP.md) "Deployment prerequisite" |
| **Where sounds come from** (order of sources, licences, credits, workflow, voice session) | [AUDIO_SOURCING](AUDIO_SOURCING.md); every external recording: [INVENTORY](../assets/audio/external/INVENTORY.md) |
| Listener audio design; rejected machinery sounds | [assets/audio/README](../assets/audio/README.md) |
| Checkpoints, canonical place file, hashes, recovery scripts | [places/README](../places/README.md) ("Checkpoints", "Recovery scripts") |
| Which skills to load | [SKILLS](SKILLS.md) ("Per-milestone map") |
| Owner decisions | [DECISIONS](DECISIONS.md) |
| Why and when something happened | [DEVLOG](DEVLOG.md) (milestone entries newest first; M7 per-prompt entries, #058 on, appended at the end, oldest first); `docs/archive/` |
| External Roblox knowledge (fwjelaa vault) | [EXTERNAL_REFERENCES](EXTERNAL_REFERENCES.md) |
| M7-P3 direction, lighting values, Blender pilot reports | [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) (§12 facility lighting, §14 kit R2) |
| Material pipeline, PBR in Roblox, lighting study, Fanix reference analysis (#070) | [M7_P3_MATERIAL_STUDY](M7_P3_MATERIAL_STUDY.md); third-party packs: [EXTERNAL_REFERENCES](EXTERNAL_REFERENCES.md) "Third-party asset packs" |
| How materials are made, checked and delivered (maps, sizes, weathering, bakes, commands) | [MATERIAL_STANDARD](MATERIAL_STANDARD.md) |
| Material library results, inventory, measured budget, in-engine results (#071, #072D) | [M7_P3_MATERIAL_LIBRARY](M7_P3_MATERIAL_LIBRARY.md) |
| PowerRoom room critique, composition as built, lighting inputs (#073) | [M7_P3_COMPOSITION_073](M7_P3_COMPOSITION_073.md) |
| #074 lighting start brief: baseline, light list, cameras, open items | [M7_P3_HANDOFF_074](M7_P3_HANDOFF_074.md) |
| #074 lighting: final integrated state (§8), candidate, results, tests | [M7_P3_LIGHTING_074](M7_P3_LIGHTING_074.md) |
| #074 session 1 findings (historical) | [M7_P3_HANDOFF_074B](M7_P3_HANDOFF_074B.md) |
| Facility-wide artistic production handoff (what to reuse, budget, method, open items) | [M7_P3_PRODUCTION_HANDOFF](M7_P3_PRODUCTION_HANDOFF.md) |
| #076D final state (accepted by the owner, closed 2026-12-23): camera fix, two clients | [M7_P3_HANDOFF_076D](M7_P3_HANDOFF_076D.md) |
| #076C results: performance, prompts, departure, Listener | [M7_P3_HANDOFF_076C](M7_P3_HANDOFF_076C.md) |
| #076B production meshes: inventory and offline validation | [M7_P3_HANDOFF_076B](M7_P3_HANDOFF_076B.md) |
| #076 composition proposal (approved for production 2026-12-22) | [M7_P3_PROPOSAL_076](M7_P3_PROPOSAL_076.md) |
| #076A session 1 working notes (history) | [M7_P3_HANDOFF_076A](M7_P3_HANDOFF_076A.md) |
| #076 Freight Elevator and Security Antechamber start brief (room facts, protected items) | [M7_P3_HANDOFF_076](M7_P3_HANDOFF_076.md) |
| #075B final state, results and evidence (closed) | [M7_P3_HANDOFF_075B_C](M7_P3_HANDOFF_075B_C.md) |
| #075B MainCorridor and ServiceTunnel start brief | [M7_P3_HANDOFF_075B](M7_P3_HANDOFF_075B.md) |
| #075B proposal (composition, new assets, budgets, Phase B assets) | [M7_P3_PROPOSAL_075B](M7_P3_PROPOSAL_075B.md) |
| Camera convention for all environment art (#075A) | [ARCHITECTURE](ARCHITECTURE.md) §7 |
| #075A spectator camera repair: test recipe (results in DEVLOG) | [M7_075A_HANDOFF](M7_075A_HANDOFF.md) |
| #074 closeout checklist (historical) | [M7_P3_HANDOFF_074C](M7_P3_HANDOFF_074C.md) |
| Finished M8 phase notes (B1, B2) | [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md) |
| Finished M7 phase notes (#054–#076) | [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md) |
| Build identity recipe (`<count>` / `<bytes>:<adler32>`) | [M7_HANDOFF](M7_HANDOFF.md) §2 |
| M6/M7 start briefs and M6 playtest sheet (historical) | [M6_HANDOFF](M6_HANDOFF.md), [M7_HANDOFF](M7_HANDOFF.md), [M6_ACCEPTANCE_PLAYTEST](M6_ACCEPTANCE_PLAYTEST.md) |

## Note conventions
- **One fact, one home.** Write a fact in the doc that owns it (table above) and link to it from everywhere else.
- **Status words:** Proposed, Approved (by the owner), Implemented, Verified, Deferred (give the target milestone). **Test results:** Passed, Failed, Untested or Manual, and label the evidence as simulated, real networked or manual.
- **New notes or sections** start with a one-line summary. Add milestone, status, sources and code or asset paths only where the location doesn't already make them obvious.
- **Links:** use relative Markdown links (`[ROADMAP](ROADMAP.md)`). They work in Obsidian, GitHub, text editors and Claude Code. Name sections in the text rather than as `#anchors`, because Obsidian and GitHub build anchors differently.
- **Bugs and deferred work:** ROADMAP is the only backlog. Each item goes under the target milestone's backlog heading, with the milestone it came from. CURRENT_MILESTONE lists only the active milestone's open items. The DEVLOG records them at closure.
- **Decisions:** follow the convention in [DECISIONS](DECISIONS.md).
- **CURRENT_MILESTONE** stays short: decisions, completed work, test results, modified files, checkpoint and next task. At closure, move phase detail to `docs/archive/`.
