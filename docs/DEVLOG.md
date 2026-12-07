# UNSEALED — Development Log

Entry template:
- **Done**
- **Files**
- **Studio changes**
- **Decisions**
- **Tests:** each result is Passed, Failed, Untested, or Manual
- **Known issues**
- **Dependencies**
- **Next**

---

## 2026-12-07: M0 Foundation, verification (Done; awaiting commit approval)

**Done**
- The owner installed the toolchain: Rokit v1.2.0 and `rokit install`.
- Rojo plugin installed; `rojo serve` connected to the dev place.
- Sync verified, playtest run, lint and format checks pass, checkpoints taken.
- GDD canonical rarities set by the owner.

**Tool versions:** rokit 1.2.0, Rojo 7.7.1 (server and plugin), StyLua 2.6.0, Selene 0.33.0.

**Studio changes** (all through Rojo; nothing was edited directly with MCP):
- Added `ReplicatedStorage.Shared` (Folder) and `.Boot` (ModuleScript).
- Added `ServerScriptService.Server` (Folder) and `.Main` (Script).
- Added `StarterPlayer.StarterPlayerScripts.Client` (Folder) and `.Main` (LocalScript).
- Added `ServerStorage.Tests` (Folder, empty: README.md is not synced).
- Changed `StarterPlayer.CameraMode` from Classic to LockFirstPerson.
- While Rojo is connected, its own temporary object `ServerStorage.__Rojo_SessionLock` exists. It is removed when Rojo disconnects.

**Checkpoints**
- `places/UNSEALED_M0_BEFORE.rbxl`: 88,265 B, valid `<roblox!` header.
- `places/UNSEALED_M0_AFTER.rbxl`: 92,255 B, valid header. Contains Boot/Main, Baseplate and SpawnLocation; no Rojo lock.
- No cloud save was made (owner's choice).

**Files changed after the first entry:** `docs/GDD.md` (rarities), `docs/DEVLOG.md`, `docs/ROADMAP.md`, `places/README.md`.
`src/shared/Boot.luau` was edited for the sync test and reverted, so it is byte-identical in content.

**Tests**

| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Tools installed and versions recorded | Passed | `--version` output above |
| 2 | Verified backup of the original place | Passed | `UNSEALED_M0_BEFORE.rbxl` exists and has a valid header |
| 3 | Rojo connected to the correct place | Passed | MCP shows placeId 123215732655467 (universe 10782099944); Rojo server project "UNSEALED", 7.7.1 |
| 4 | Managed containers and bootstraps present | Passed | All four paths exist with the correct classes |
| 5 | Controlled edit syncs | Passed | The marker `M0-SYNC-TEST` appeared in `Shared.Boot.Source`, then disappeared after the revert |
| 6 | Studio-owned objects survive the sync | Passed | `Workspace.Baseplate` (+Texture) and `Workspace.SpawnLocation` (+Decal) intact; `Lighting` untouched |
| 7 | Both bootstraps run in a playtest | Passed | Console: `[UNSEALED] Server boot complete (0 modules, place 123215732655467)`, then the Client line |
| 8 | First-person camera | Passed | Client `CameraMode=LockFirstPerson`, camera 0.63 studs from the head, screenshot taken at eye level |
| 9 | No project runtime errors | Passed | See the note below |
| 10 | Selene and StyLua | Passed | `selene src`: 0 errors, 0 warnings. `stylua --check src tests`: exit 0. `rojo build` also exits 0. |
| 11 | Docs exist | Passed | CLAUDE.md, README.md, the 6 files in `docs/`, and `places/README.md` |
| 12 | Post-M0 checkpoint | Passed | `UNSEALED_M0_AFTER.rbxl` verified |
| 13 | DEVLOG/ROADMAP reflect the results | Passed | This entry |

Not tested: multi-client playtest (not needed for M0); mobile layout (no UI yet).

**Known issues**
- **Console warning:** `ContentId: rbxassetid://203785492 failed due to: Asset type does not match requested type` (×3) during the playtest.
  - No instance in the place DataModel or the player character references it, so it is not project-related; probably a Studio, CoreGui or plugin asset.
  - Watch whether it persists.
- **Rokit PATH:** after self-install, terminals opened before it need `$env:Path += ";$env:USERPROFILE\.rokit\bin"` until the user signs out and back in.
- The Claude Code auto-mode classifier blocks Claude from running downloaded installers, so tool installs stay a manual step for the owner.

**Dependencies:** none at runtime. Dev tools are pinned in `rokit.toml`.

**Next:** M1, Player and interaction (see the handoff in ROADMAP and the M1 row in SKILLS.md). Waiting for the owner's approval to make the initial git commit.

---

## 2026-12-07: M0 Foundation (setup)

**Done**
- Planning approved.
- Git repo initialized.
- Rokit v1.2.0 downloaded from the official GitHub release; SHA-256 matches the release digest `f9ba1704…96d`.
- Project files, bootstraps and docs written.

**Files**
- `.gitignore`, `rokit.toml`, `default.project.json`, `selene.toml`, `stylua.toml`
- `src/shared/Boot.luau`, `src/server/Main.server.luau`, `src/client/Main.client.luau`
- `tests/README.md`, `places/README.md`
- `CLAUDE.md`, `README.md`
- `docs/GDD.md`, `docs/ARCHITECTURE.md`, `docs/ROADMAP.md`, `docs/VISUAL_DIRECTION.md`, `docs/SKILLS.md`, `docs/DEVLOG.md`

**Studio changes:** none yet. The place was confirmed as "roblox game", placeId 123215732655467, universe 10782099944, Edit mode.

**Decisions** (owner):
- Tone: suspense-led, minimal blood.
- Slice death: spectate until the round ends.
- Downed/rescue and Remote Operator: MVP.
- No sprint stamina.
- Exterior: snowy mountains.
- Broadcaster/Reflection reference swap: documented; the files are not renamed.
- Listener and Origin: original silhouettes required.
- Extraction rewards: team-shared preferred.
- Broken Clock: canonically Epic.
- fwjelaa modules: candidates only, none vendored.

**Decisions** (technical):
- Rojo 7.7.1, StyLua 2.6.0 and Selene 0.33.0 pinned in `rokit.toml`.
- Each service node uses `$ignoreUnknownInstances`.
- Place checkpoints are kept out of git (`places/README.md`).
- `Boot` is one shared lifecycle with an explicit order and no swallowed errors.

**Blocker (resolved):** the Claude Code auto-mode permission classifier blocked Claude from running `rokit.exe self-install`, so the owner ran the toolchain install.
