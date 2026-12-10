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
- **Tier 1, every session:** CLAUDE.md, the task, CURRENT_MILESTONE and this index.
- **Tier 2, only what the task touches:** the active milestone's ROADMAP criteria and SKILLS row (before implementing), the relevant GDD or ARCHITECTURE section, the code and asset files, and relevant [DECISIONS](DECISIONS.md).
- **Tier 3, on demand:** DEVLOG, `docs/archive/`, `places/recovery/`, the fwjelaa vault and official docs.

Read by heading: run `grep -n '^#' <file>`, then read that section's line range. Large files: DEVLOG (~9k words), `places/recovery/M2_build_commands.md` (~10k), `assets/README.md` (~5k), ARCHITECTURE (~5k). Never re-analyse `references/`.

## Where to find it
| Question | Source (section) |
|---|---|
| What we are building; slice vs MVP vs Later | [GDD](GDD.md) (§1 Vision, §3 Core loop, §11 Multiplayer and progression) |
| Milestone status and acceptance criteria | [ROADMAP](ROADMAP.md) (table; "Acceptance criteria") |
| Bugs, deferred work, M7 and MVP backlog, publish prerequisites | [ROADMAP](ROADMAP.md) ("M7 visual polish backlog", "M7 backlog from M5", "M7 backlog from M6", "M6 known limitations", "MVP backlog from M5", "Deployment prerequisite") |
| Current phase, next task, open tests | [CURRENT_MILESTONE](CURRENT_MILESTONE.md) |
| Ownership, Rojo mapping, boot order, module list | [ARCHITECTURE](ARCHITECTURE.md) §1–3 ("Current module list") |
| Remotes and their validation | [ARCHITECTURE](ARCHITECTURE.md) §5 ("Remote registry") |
| Noise, flashlight, interaction, electrical task, vault | [ARCHITECTURE](ARCHITECTURE.md) §3 subsections |
| Listener rules, warning guarantees, `Reset` | [ARCHITECTURE](ARCHITECTURE.md) §3 "Listener (M5)"; [ROADMAP](ROADMAP.md) "Acceptance criteria › M5" |
| Listener animation and audio contract | [ARCHITECTURE](ARCHITECTURE.md) §3 "Listener presentation", "Listener audio" |
| Round lifecycle, extraction, results, spectating | [ARCHITECTURE](ARCHITECTURE.md) §3 "Round lifecycle (M6)" |
| Planned services (MVP) | [ARCHITECTURE](ARCHITECTURE.md) §4 (target, not designed) |
| Facility rooms and names (incl. `FreightElevator`) | [ARCHITECTURE](ARCHITECTURE.md) §7 "Facility" |
| Seeds and randomness | [ARCHITECTURE](ARCHITECTURE.md) §6 |
| Tests, harnesses, Studio hooks | [ARCHITECTURE](ARCHITECTURE.md) §8; [tests/README](../tests/README.md) |
| Performance budgets | [ARCHITECTURE](ARCHITECTURE.md) §9 |
| Art direction, palette, lighting values | [VISUAL_DIRECTION](VISUAL_DIRECTION.md) |
| Blender → Roblox model, rig and clip pipeline | [assets/README](../assets/README.md) ("Conventions", "FBX export settings", "The Listener" › "Rig assembly procedure") |
| Uploaded asset IDs, ownership, permissions | [assets/README](../assets/README.md) ("Roblox import and asset registry", "Listener audio registry"); [ROADMAP](ROADMAP.md) "Deployment prerequisite" |
| Listener audio design; rejected machinery sounds | [assets/audio/README](../assets/audio/README.md) |
| Checkpoints, canonical place file, hashes, recovery scripts | [places/README](../places/README.md) ("Checkpoints", "Recovery scripts") |
| Which skills to load | [SKILLS](SKILLS.md) ("Per-milestone map") |
| Owner decisions | [DECISIONS](DECISIONS.md) |
| Why and when something happened | [DEVLOG](DEVLOG.md) (newest first, one entry per milestone); `docs/archive/` |
| External Roblox knowledge (fwjelaa vault) | [EXTERNAL_REFERENCES](EXTERNAL_REFERENCES.md) |
| M7 start brief and open M6 conditions | [M7_HANDOFF](M7_HANDOFF.md) |
| M6 start brief (historical) | [M6_HANDOFF](M6_HANDOFF.md) |

## Note conventions
- **One fact, one home.** Write a fact in the doc that owns it (table above) and link to it from everywhere else.
- **Status words:** Proposed, Approved (by the owner), Implemented, Verified, Deferred (give the target milestone). **Test results:** Passed, Failed, Untested or Manual, and label the evidence as simulated, real networked or manual.
- **New notes or sections** start with a one-line summary. Add milestone, status, sources and code or asset paths only where the location doesn't already make them obvious.
- **Links:** use relative Markdown links (`[ROADMAP](ROADMAP.md)`). They work in Obsidian, GitHub, text editors and Claude Code. Name sections in the text rather than as `#anchors`, because Obsidian and GitHub build anchors differently.
- **Bugs and deferred work:** ROADMAP is the only backlog. Each item goes under the target milestone's backlog heading, with the milestone it came from. CURRENT_MILESTONE lists only the active milestone's open items. The DEVLOG records them at closure.
- **Decisions:** follow the convention in [DECISIONS](DECISIONS.md).
- **CURRENT_MILESTONE** stays short: decisions, completed work, test results, modified files, checkpoint and next task. At closure, move phase detail to `docs/archive/`.
