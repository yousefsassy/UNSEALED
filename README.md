# UNSEALED

*Some things were never meant to be opened.*

UNSEALED is a cinematic co-op survival horror extraction game for Roblox, for 1–4 players in first person. You play recovery agents sent into a facility that was sealed in 1987. Your job is to unseal its vaults, recover artifacts that carry both power and consequences, and get out before reality breaks down.

Status: see `docs/ROADMAP.md` (milestones) and `docs/CURRENT_MILESTONE.md` (active work). Documentation hub: `docs/INDEX.md`.

## Setup (Windows, PowerShell)
1. Install Rokit, a toolchain manager, from the official release at https://github.com/rojo-rbx/rokit/releases.
   - Download `rokit-<version>-windows-x86_64.zip`, extract it, and run `.\rokit.exe self-install`.
   - Open a new terminal afterwards.
2. In the repo root, run `rokit install`. This installs the pinned Rojo, StyLua and Selene versions from `rokit.toml`.
3. Run `rojo plugin install` to install the Rojo Studio plugin, then restart Roblox Studio.
4. Open the current milestone's local `places/UNSEALED_<milestone>_WORKING.rbxl` in Studio (see `places/README.md`; the published dev place is outdated).
5. Run `rojo serve`.
6. In Studio, go to **Plugins → Rojo → Connect**.

Lint and format:
- `selene src tests`
- `stylua --check src tests`

## Layout
| Path | Synced to | Contents |
|---|---|---|
| `src/shared` | `ReplicatedStorage.Shared` | Shared modules and config |
| `src/server` | `ServerScriptService.Server` | Server bootstrap and services |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` | Client bootstrap and controllers |
| `tests` | `ServerStorage.Tests` | Unit specs |
| `docs/` | — | Design, architecture, roadmap, visual direction, skills, devlog |
| `assets/` | — | Blender sources, exports, textures and audio, with their upload registry (`assets/README.md`) |
| `places/` | — | Local `.rbxl` checkpoints (git-ignored). See `places/README.md`. |
| `references/` | — | Visual inspiration only. These are not licensed assets. |

Code lives in git, synced to Studio by Rojo. Geometry and assets live in the place, protected by `.rbxl` checkpoints.

Contributors and AI sessions: read `CLAUDE.md` first.
