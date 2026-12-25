# UNSEALED — project rules for Claude sessions

Narrative-driven co-op (1–4) first-person survival horror game for Roblox, written in Luau. *Some things were never meant to be opened.*
The owner sets the creative direction. Implement that vision and don't change it. Specs live in `docs/`. Keep this file short.

## Session workflow
- **Start (Tier 1):** this file, the task, `docs/CURRENT_MILESTONE.md` and `docs/INDEX.md`. Before implementing, also read the current milestone's criteria in `docs/ROADMAP.md` and its row in `docs/SKILLS.md`.
- **Tier 2:** only the doc sections, code and decisions the task touches. Find them through `docs/INDEX.md` and read by heading, not whole files. **Tier 3:** DEVLOG, `docs/archive/`, `places/recovery/`, the fwjelaa vault and official docs, only when needed. Never re-analyse `references/`; use `docs/VISUAL_DIRECTION.md`.
- **Authority:** owner instructions > this file > UNSEALED docs > verified code, assets and runtime > official docs > fwjelaa notes > agent suggestions. Report a conflict between a requirement and the implementation; never resolve it silently (`docs/INDEX.md`).
- **Skills:** before implementing a feature, load only the skills `docs/SKILLS.md` lists for this milestone or task. Never load all of them.
- **Precedence:** project rules here override any skill or plugin default (style, UI kit, scope, terse-mode hooks). The milestone defines the scope.
- **During:** keep `docs/CURRENT_MILESTONE.md` short and current: approved decisions, completed work, exact test results, modified files, active checkpoint and the next unfinished task. Update it after each approval, decision or finished step. It is the persistent handoff. It holds only the active phase and open items: when a phase closes, move its detail to `docs/archive/`.
- **End:** reduce `docs/CURRENT_MILESTONE.md` to a summary plus a DEVLOG pointer, or archive it. Then add a DEVLOG entry (done, files, decisions, tests as Passed/Failed/Untested/Manual, issues, next task), add owner decisions to `docs/DECISIONS.md`, update the ROADMAP status, and give a handoff summary.

## Context and usage
- **Session boundaries:** start a fresh session, with a documented handoff, for each substantial new phase. Keep bounded corrections in the same session. Update `docs/CURRENT_MILESTONE.md` before context runs out (around 60–80% usage, at the next natural stopping point). Compact only when ongoing debugging needs the conversation.
- Never trade security, backup integrity or required testing for tokens.

## Token Efficiency and Tool Usage
Applies to every tool (Blender, Studio MCP, terminal, Obsidian, browser). It never overrides permission boundaries (Rules 5–6, Ownership boundaries) and never lowers artistic quality, correctness, security or required QA. When a check needs more, spend more and say why.
- **Blender:** model through headless Blender Python (`blender.exe -b` with repo scripts in `assets/blender/scripts/`) as the primary workflow. Use Blender MCP for live-scene inspection or visual checks, not as the build path. Build and edit in one batched script per step; return a compact structured result, never print scene dumps.
- **Batching:** combine related MCP operations (`multi_edit`, one `execute_luau` or `execute_blender_code` call that does several steps) instead of many single calls. Don't poll or repeat a call whose answer is unchanged.
- **Validate before looking:** check programmatically first (bounds, tri/part counts, UVs, materials, attributes, assertions, console output, unit specs). Take visual inspections only for what code can't judge (silhouette, lighting, composition).
- **Screenshots:** 768 px on the long edge is a flexible default, not a hard limit (`look` `max_size`, a render or capture size). Go higher whenever the check needs it (fine texture, text legibility, detailed inspection, final artistic review), ideally only for the crop that needs it.
- **Visual budget:** 2–4 inspections per asset is a flexible default, not a hard limit. Make each one a batched multi-angle preview (a contact sheet or one render pass), not one capture per angle. Final artistic reviews and detailed inspections may exceed it when justified; note why in `docs/CURRENT_MILESTONE.md`.
- **Output and reads:** ask for concise, filtered output (`search`, `limit`, `head_limit`, narrow queries). Retrieve Obsidian/fwjelaa notes by targeted search, not whole notes or the whole vault. Don't re-read unchanged files or dump the whole scene or game tree. Don't rerun full test matrices for unchanged functionality: rerun what the change touches and report what was not rerun.
- **Model and effort:** use the cheapest model and lowest reasoning effort that fits the task. Raise them for architecture, security, multiplayer or hard debugging, and for subjective art decisions that need care.

## Compact instructions
Preserve: current milestone, approved decisions, implementation state, exact paths, checkpoint integrity, completed and outstanding tests, known defects, approval gates and the next unfinished task. Discard redundant logs, obsolete plans and repeated tool outputs. `docs/CURRENT_MILESTONE.md` is the persistent handoff.

## Rules
1. Work on one milestone at a time, never mixing milestones, in small, testable steps. Get approval before adding mechanics that aren't in `docs/GDD.md`.
2. Inspect existing code before you change it. Keep working systems and unrelated files as they are.
3. Add no dependencies and no third-party modules without the owner's approval. `fwjelaa` modules are candidates only (see `docs/SKILLS.md`).
4. Never claim a Studio test passed unless it ran. Give manual Studio steps when you can't automate a check.
5. **Never publish**, create experiences or places, or change access or permissions. Saves need the owner's go-ahead.
6. Paid generative tools (Studio `generate_*`, Blender `generate_*`) need the owner's approval each time.
7. Rewards are earned only. Never offer paid rolls, rerolls or luck.
8. Explain important architectural decisions in `docs/ARCHITECTURE.md`.

## Platform priority
- Vertical slice (M0–M7) targets **desktop**. Mobile testing and optimization are deferred and never block M1–M7 acceptance.
- M8 is accepted on desktop; new interactions are touch-ready and get one phone-simulator check. Mobile is required for release.
- Keep existing mobile controls working. Multiplayer, security and desktop performance testing stay mandatory.

## Ownership boundaries
- **Git and Rojo own the code:** `src/`, `tests/`, configs and docs. **Never edit Rojo-managed scripts through Studio MCP.** Edit the files.
- **The place owns everything else:** `Workspace` geometry, `Lighting`, `ServerStorage.RoomTemplates`, entity models, sounds and assets. Build these through Studio MCP or by hand. Protect them with `.rbxl` checkpoints (`places/README.md`).
- Rojo mapping (`default.project.json`; services use `$ignoreUnknownInstances: true`):
  - `src/shared` → `ReplicatedStorage.Shared`
  - `src/server` → `ServerScriptService.Server`
  - `src/client` → `StarterPlayer.StarterPlayerScripts.Client`
  - `tests` → `ServerStorage.Tests`
  - `StarterPlayer.CameraMode = LockFirstPerson`
- **Studio place (owner, 2026-12-09): local `.rbxl` development.** Work in `places/UNSEALED_<milestone>_WORKING.rbxl` (PlaceId 0), copied from the previous canonical AFTER, with BEFORE/AFTER checkpoints (`places/README.md`). The published dev place (`123215732655467`, universe `10782099944`) is outdated: never use it as the working environment, and never publish or cloud-save. Check the open file with `list_roblox_studios` before any Studio change.
- Canonical place: `places/UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl` (read-only, #076, owner-accepted 2026-12-22). M8 works on `UNSEALED_M8_WORKING.rbxl`. Never save over the canonical file or any earlier checkpoint. Each milestone works on a copy (`places/README.md`).

## Code conventions
- Bootstraps: `src/server/Main.server.luau` and `src/client/Main.client.luau` call `Shared/Boot.luau` with an **explicit ordered list** of ModuleScripts. A module may only require modules listed before it.
- Services (`src/server/Services/<Name>.luau`) and controllers (`src/client/Controllers/<Name>.luau`) return a table with optional `Init()` (wiring only, no yield) and `Start()`.
- Only bootstraps use the `.server` / `.client` suffix. Everything else is a ModuleScript. `--!strict`. Modules are `PascalCase`.
- The server is authoritative. Each remote validates argument types, rate, distance and state. Never trust client claims about noise, puzzle solutions, loot or inventory.
- Replicate state with Attributes. Tunable values go in `src/shared/Config/*.luau` as pure data.
- Randomness: one seed per expedition, with `Random.new` derived per subsystem. Log the seed.
- Don't create empty placeholder services, frameworks or "for later" abstractions.

## Commands (in the repo root)
```
rokit install                  # install pinned tools (rokit.toml)
rojo serve                     # live sync; then Studio → Plugins → Rojo → Connect
selene src tests               # lint
stylua --check src tests       # format check (stylua src tests to fix)
```

## Testing
- Use Studio MCP: `start_stop_play`, then `get_console_output`, `screen_capture` and `execute_luau` on Server or Client, then stop.
- Run unit specs from `ServerStorage.Tests`. For multi-client tests, write manual steps (Test → Clients and Servers).
- **Multiplayer (owner, 2026-12-07):** a 2-player local Studio test (Clients and Servers, reduced graphics quality) is the default check during the slice. Watch CPU, RAM and GPU memory; stop if usage or stability is concerning.
- Never launch 3 or 4 clients without the owner's explicit approval. A full 4-player test is still required before the slice is release-ready. The game stays designed for 1–4 players.
- **Tools:** prefer file tools, the terminal, Rojo, reusable scripted tests and Studio MCP. Reuse existing harnesses (`tests/Run.luau`, Studio-only hooks such as `ServerStorage.VaultTest`) and drive client or server directly instead of navigating UI. Use Computer Use only when other tools can't do it reliably (local place saves, Studio UI). See Token Efficiency and Tool Usage. Don't build new test frameworks without a need.
- **Reporting:** concise assertions and failure details. Label evidence as simulated (hooks, injected input), real networked (Clients and Servers) or manual (a human played). Never report an unperformed test as Passed, and never skip a required test or permission.
- Leave subjective gameplay and visual-quality judgement to the owner when available.
- Do not modify Windows settings.
- Every milestone's acceptance criteria are in `docs/ROADMAP.md`.

## Docs
- `docs/INDEX.md`: knowledge index (topic → source), authority, reading tiers, note conventions
- `docs/DECISIONS.md`: owner decision register
- `docs/EXTERNAL_REFERENCES.md`: fwjelaa vault location and reviewed search commands
- `docs/GDD.md`: design (Slice / M8 / Later); §1 holds the owner's permanent creative references and the game's identity, for every chapter
- `docs/M8_DESIGN.md`: working design of Chapter 1; every entry labelled confirmed, direction, proposal, default or open
- `docs/ARCHITECTURE.md`: runtime, services, remotes, security, budgets
- `docs/ROADMAP.md`: milestones and acceptance criteria
- `docs/VISUAL_DIRECTION.md`: art direction, the owner's lighting vision (§1) and reference index
- `docs/SKILLS.md`: skills per milestone
- `docs/DEVLOG.md`: history
- `docs/CURRENT_MILESTONE.md`: the active milestone's plan, decisions, progress and open tests
- `places/README.md`: place checkpoints
