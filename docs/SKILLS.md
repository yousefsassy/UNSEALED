# UNSEALED — Skills, plugins and tools

**Rule:** load only the skills listed for the current milestone or task, plus what "Installed tools" below calls for. CLAUDE.md overrides any skill's defaults (style, UI kit, layout, scope).
Added 2026-12-25: superpowers 7.0.2, pstack 0.15.51, context7 and ElevenLabs MCP, Rokit tools (see "Installed tools").
Inventory taken 2026-12-07:
- user skills in `~/.claude/skills`
- plugins: **fwjelaa 0.1.0**, **ponytail 5.3.3**, **frontend-design**
- Roblox Studio MCP and its `rbx-*` skills
- Blender MCP

## Relevant skills
| Area | Skill / tool | Purpose here |
|---|---|---|
| Roblox facts | `fwjelaa-lookup` agent (router: `fwjelaa:fwjelaa`) | Quick facts and gotchas without loading the 1,400-note vault. Location and reviewed search commands: `docs/EXTERNAL_REFERENCES.md` |
| API docs | `rbx-docs-search` | Confirm any engine API before using it |
| Gameplay systems | `fwjelaa:fwjelaa-system-builder` + `fwjelaa:quality-score` | Custom services: task, vault, Listener, extraction, instability, director |
| Module library | `fwjelaa:fwjelaa-systems` | *Candidate* modules (Net, RateLimit, Signal, Odds, PlayerData, test Runner). Policy below. |
| Security | `fwjelaa:fwjelaa-secure-remotes`, `fwjelaa:fwjelaa-anti-exploit-review`, `/fwjelaa:audit` | Every remote; review gate before M6 and the MVP |
| Data | `fwjelaa:fwjelaa-datastore-safety` | DataService milestone |
| Tests / debug | `rbx-unit-test`, `rbx-debug`, `fwjelaa:fwjelaa-debugging` | Spec runs, breakpoints, races and desync |
| Performance | `rbx-perf-profiling`, `rbx-scene-analysis`, `fwjelaa:fwjelaa-performance-audit` | M2, M7, every sector pass |
| Network / device | `rbx-network-simulator`, `rbx-device-simulator-lua` | Co-op latency (M6); mobile UI deferred to the MVP (used once in M1) |
| Environment | `fwjelaa:fwjelaa-worldbuilding` (plan and critique), `fwjelaa:make-map` (method, walk test, budget), `fwjelaa:fwjelaa-assets`, `fwjelaa:fwjelaa-asset-import`, `rbx-import-asset` | Graybox, room templates, props |
| Models | `fwjelaa:make-model`, `fwjelaa:fwjelaa-blender-modeling`, Blender MCP | Vault door, Listener, artifacts (after the graybox) |
| Animation | `fwjelaa:make-anim`, `animate-roblox-characters`, `universal-r15-animation-director`, `animation` | Listener locomotion, first-person actions |
| Cinematics | `cinematic-scene-direction`, `cinematic-performance-editing`, `make-cutscene`, `blender-cutscene-production` | Vault-opening camera (M4), intro (MVP) |
| UI | `fwjelaa:fwjelaa-ui-builder` | Minimal HUD, task panels, safe areas, accessibility |
| Audio / VFX | `fwjelaa:fwjelaa-sfx` (licensed audio only), `fwjelaa:fwjelaa-vfx` | Footsteps and noise cues (M5), vault FX and camera shake (M4) |
| Onboarding | `fwjelaa:fwjelaa-tutorial` | First-expedition FTUE (MVP) |
| Physics | `make-ragdoll` | Optional death and downed presentation (MVP, owner's call) |
| Later | `rbx-configs-experimentation`, `rbx-instrument-analytics`, `fwjelaa:fwjelaa-monetization-compliance` (only if monetization is ever added) | Live tuning, funnels |
| Reviews | `scope-auditor`, `red-team` agents, `/fwjelaa:council`, `ponytail:ponytail-review`, `code-review` | Slice go/no-go, MVP scope, milestone reviews |
| Project skill | `rbx-create-skill` / `skill-creator` | A possible `unsealed-room-template` skill once room conventions settle (after M2) |

## Installed tools (owner-approved 2026-12-25, all milestones)
| Tool | When to use it, without being asked | Limits |
|---|---|---|
| **Lune 0.11.2** (pinned) | After every verified place save: `lune run places/placecheck.luau places/<file>.rbxl`, from the repo root. Exit 1 = a repo script differs or is missing | Read-only. A script that is only in the place shows only in the total. Older checkpoints differ by design |
| **StyLua, Selene**, hook `~/.claude/hooks/luau-check.js` | The hook runs by itself after Edit or Write on a `.luau` file | Rewrites the file. Misses terminal and Studio MCP writes, and is silent on a timeout: keep running `stylua --check` and `selene` |
| **context7** | Docs of third-party tools (Lune, Rojo and the like) | Queries leave the PC: no project code. Engine APIs stay with `rbx-docs-search` |
| `superpowers:systematic-debugging` | A bug or unexpected behaviour | Overlaps `fwjelaa-debugging` |
| `superpowers:verification-before-completion` | Before saying something is done or passes | |
| **claude-eyes** | When the owner sends a video | Frames only, no sound |
| **tidy-docs** | Later: when M8-C1a closes | Reports first; moves nothing without the owner's yes |

## Excluded (and why)
| Skill | Reason |
|---|---|
| `fwjelaa:fwjelaa-ui` | Cartoon/simulator house style, which conflicts with the visual direction |
| `fwjelaa:fwjelaa-trend-game`, `/fwjelaa:debate`, `market-analyst`, `revenue-modeler` | The concept is already fixed |
| `fwjelaa:fwjelaa-figma`, `frontend-design` | Wrong medium |
| `rbx-ugc-validation` | Avatar items only |
| `make-map` styles (simulator, farmhouse, forest) | Wrong aesthetic. Only the method and checks are reused. |
| `caveman`, `megacave`, `ultracave` | Output-style modes, not development skills |
| superpowers, the other 13 skills | Their plan and spec folders, TDD deletion rule, worktrees and per-task commits clash with the project's workflow. Only if the owner names one |
| pstack | Only if the owner types its command |
| `universal-r6-blender-animation-director` | The rigs are R15 |
| Wally | No third-party packages; an approved module is copied in (policy below) |
| DarkLua | No build step: the place must hold the repo's source as written |
| Asphalt | Uploads through Open Cloud (against #034); plain `asphalt sync` uploads |
| ElevenLabs | Free plan is non-commercial (terms of 2026-10-09) and the output is synthetic. No credits without asking the owner; check the current terms before proposing any use |
| Jest Lua | `tests/Run.luau` covers the need; Jest adds 48 packages, a Rojo mapping, a Studio flag and rewritten specs. If ever adopted: `roblox/jest`, not the older `jsdotlua/jest` in `~/.claude/templates/roblox-jest` |

## Per-milestone map (load only these)
| Milestone | Skills |
|---|---|
| M0 | none needed (used: Studio MCP tools only) |
| M1 | `fwjelaa-secure-remotes`, `rbx-unit-test`, `fwjelaa-ui-builder`, `rbx-device-simulator-lua`; `fwjelaa-systems` only for the candidate review |
| M2 | `fwjelaa-worldbuilding`, `make-map` (method/checks), `fwjelaa-assets`, `rbx-scene-analysis` |
| M3 | `fwjelaa-system-builder`, `fwjelaa-secure-remotes`, `fwjelaa-ui-builder` |
| M4 | `fwjelaa-system-builder`, `rbx-unit-test`, `cinematic-scene-direction`, `fwjelaa-vfx`; `fwjelaa-systems` (Odds) for the candidate review |
| M5 | `fwjelaa-system-builder`, `fwjelaa-sfx`, `rbx-debug`; `make-anim` if a rig is ready; `fwjelaa-blender-modeling` only if the Listener model is made (silhouette approved first) |
| M6 | `fwjelaa-system-builder`, `rbx-network-simulator`, `fwjelaa-anti-exploit-review` / `/fwjelaa:audit` |
| M7 | `rbx-perf-profiling`, `fwjelaa-performance-audit`, `scope-auditor` / `red-team` / council (`rbx-device-simulator-lua` moves to the MVP). **P3 environment art (owner Q12, #066; all already available, nothing installed):** lighting passes `rbx-scene-analysis` and `fwjelaa-worldbuilding` (critique and layout checks, not `make-map` building); Blender kit (P3-B/C) `fwjelaa-blender-modeling` and `fwjelaa-asset-import`; performance checks stay `rbx-perf-profiling` / `fwjelaa-performance-audit`. |
| M8 | `fwjelaa-system-builder`, `fwjelaa-secure-remotes`, `rbx-unit-test`; B1 `fwjelaa-worldbuilding`; panels `fwjelaa-ui-builder`, `rbx-device-simulator-lua`; D `rbx-network-simulator`, `fwjelaa-anti-exploit-review`. **C1a step 2, S2.0 and S2.1:** `fwjelaa-system-builder`, `fwjelaa-secure-remotes`, `rbx-unit-test`, `fwjelaa-ui-builder` (the keys on screen), `fwjelaa-sfx` (choosing licensed sounds, no upload) |

## Third-party module policy (fwjelaa-systems and others)
Modules are **candidates, not approved dependencies**. Nothing is vendored in M0. Before adopting one:
1. Inspect the full source.
2. Check the license and attribution. fwjelaa is CC BY 4.0: credit "fwjelaa vault" plus a link to the license. Record the version (0.1.0).
3. Review security and maintainability.
4. Run its specs in Studio. The library labels itself "reviewed, not run in Studio".
5. Adopt only if it clearly beats a simpler local implementation.

If adopted, the module is copied into the repo, pinned, and credited in a NOTICE file. It is never referenced from the plugin cache.

## Known conflicts and cautions
1. **fwjelaa PostToolUse hook** runs a Luau checker on every Write/Edit. Its findings are advisory and overlap with Selene. Fix the real issues it finds.
2. **make-map and make-anim are installed twice**, once as user skills and once in fwjelaa. Instructions match, but the user copies hold local additions (`make-anim/config.json`, extra lines in `anims/_r15.py`, `make-map/assets.json`; #HC02). Use the `fwjelaa:` names.
3. **Caveman hooks** inject a task contract. They classified the M0 planning prompt as a "bugfix", which was wrong. The milestone defines the scope, and terse modes must never drop docs, tests or test-status reporting.
4. **ponytail** (minimal-change) matches "no overengineering". Explicit project requirements still win: never at the cost of art quality, security or required tests.
5. **Paid generators** (Studio `generate_*`, Blender `generate_3d`/`generate_image`/`generate_video`) need the owner's approval each time.
6. **Blender:** follow `assets/README.md` (units, axes, export). If the MCP reports a protocol mismatch, run `uvx mcp-for-blender install-addon` and re-enable the add-on (M4).
7. **Skill layouts** that clash with the Rojo tree or the visual direction get adapted to the project, not followed.
8. **superpowers** asks to invoke any skill with a 1% chance of applying, to write and commit specs and plans in `docs/superpowers/`, to get approval before any creative work, to delete code written before its test and to work in worktrees. The project wins: this file picks the skills; plans stay in `docs/` and `CURRENT_MILESTONE.md`; the owner's gates and go-aheads decide; working code is kept (client controllers have no specs); work in place (place files are not in Git).
9. **pstack** says to act without asking, also outside the repo, and its `no-comments` skill strips comments. The project wins: CLAUDE.md rules 5 and 6 and the owner's approvals; spec headers and "why" comments stay.
