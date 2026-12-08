# UNSEALED — project rules for Claude sessions

Cinematic co-op (1–4) first-person horror extraction game for Roblox, written in Luau. *Some things were never meant to be opened.*
The owner sets the creative direction. Implement that vision and don't change it. Specs live in `docs/`. Keep this file short.

## Session workflow
- **Start:** read this file, `docs/CURRENT_MILESTONE.md`, the last entry in `docs/DEVLOG.md`, the current milestone in `docs/ROADMAP.md`, and that milestone's row in `docs/SKILLS.md`.
- Read only the docs and files the task touches. Never re-analyse `references/`; use `docs/VISUAL_DIRECTION.md`.
- **Skills:** before implementing a feature, load only the skills `docs/SKILLS.md` lists for this milestone or task. Never load all of them.
- **Precedence:** project rules here override any skill or plugin default (style, UI kit, scope, terse-mode hooks). The milestone defines the scope.
- **During:** keep `docs/CURRENT_MILESTONE.md` short and current: approved decisions, completed work, exact test results, modified files, active checkpoint and the next unfinished task. Update it after each approval, decision or finished step. It is the persistent handoff.
- **End:** reduce `docs/CURRENT_MILESTONE.md` to a summary plus a DEVLOG pointer, or archive it. Then add a DEVLOG entry (done, files, decisions, tests as Passed/Failed/Untested/Manual, issues, next task), update the ROADMAP status, and give a handoff summary.

## Context and usage
- Prefer a focused session per independent phase. At a natural stopping point, prefer a fresh session with a documented handoff; use compaction when ongoing debugging needs the conversation.
- Around 60–80% context usage, prepare the handoff at the next natural stopping point.
- Keep this file concise and load detailed docs selectively. Avoid redundant tests, large tool outputs, repeated screenshots and unneeded file reads.
- Use the least expensive model and effort that fits the task.
- Never trade security, backup integrity or required testing for tokens.

## Compact instructions
Preserve: current milestone, approved decisions, implementation state, exact paths, checkpoint integrity, completed and outstanding tests, known defects, approval gates and the next unfinished task. Discard redundant logs, obsolete plans and repeated tool outputs. `docs/CURRENT_MILESTONE.md` is the persistent handoff.

## Rules
1. Implement one milestone per session. Work in small, testable steps. Get approval before adding mechanics that aren't in `docs/GDD.md`.
2. Inspect existing code before you change it. Keep working systems and unrelated files as they are.
3. Add no dependencies and no third-party modules without the owner's approval. `fwjelaa` modules are candidates only (see `docs/SKILLS.md`).
4. Never claim a Studio test passed unless it ran. Give manual Studio steps when you can't automate a check.
5. **Never publish**, create experiences or places, or change access or permissions. Saves need the owner's go-ahead.
6. Paid generative tools (Studio `generate_*`, Blender `generate_*`) need the owner's approval each time.
7. Rewards are earned only. Never offer paid rolls, rerolls or luck.
8. Explain important architectural decisions in `docs/ARCHITECTURE.md`.

## Platform priority
- Vertical slice (M0–M7) targets **desktop**. Mobile testing and optimization are deferred to the MVP and never block M1–M7 acceptance.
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
- Dev place: placeId `123215732655467` (universe `10782099944`). Check it with `list_roblox_studios` before any Studio change.
- Canonical place checkpoint: `places/UNSEALED_M4_AFTER.rbxl` (read-only). Never save over it or any earlier checkpoint. Each milestone works on a copy (`places/README.md`).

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
- **Tools:** prefer file tools, the terminal, Rojo, reusable scripted tests and Studio MCP. Reuse existing harnesses (`tests/Run.luau`, Studio-only hooks such as `ServerStorage.VaultTest`) and drive client or server directly instead of navigating UI. Use Computer Use only when other tools can't do it reliably (local place saves, Studio UI). Don't build new test frameworks without a need.
- **Reporting:** concise assertions and failure details. Label evidence as simulated (hooks, injected input), real networked (Clients and Servers) or manual (a human played). Never report an unperformed test as Passed, and never skip a required test or permission.
- Leave subjective gameplay and visual-quality judgement to the owner when available.
- Do not modify Windows settings.
- Every milestone's acceptance criteria are in `docs/ROADMAP.md`.

## Docs
- `docs/GDD.md`: design (Slice / MVP / Later)
- `docs/ARCHITECTURE.md`: runtime, services, remotes, security, budgets
- `docs/ROADMAP.md`: milestones and acceptance criteria
- `docs/VISUAL_DIRECTION.md`: art direction and reference index
- `docs/SKILLS.md`: skills per milestone
- `docs/DEVLOG.md`: history
- `docs/CURRENT_MILESTONE.md`: the active milestone's plan, decisions, progress and open tests
- `places/README.md`: place checkpoints
