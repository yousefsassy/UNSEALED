# UNSEALED — Architecture

Status: M0. Only the bootstraps and `Shared/Boot` exist. Later sections describe the target design; update them as systems are built.

## 1. Ownership
| Owner | What | Protected by |
|---|---|---|
| Git + Rojo | `src/`, `tests/`, `default.project.json`, `rokit.toml`, lint configs, docs | git commits |
| Studio place (placeId `123215732655467`) | Workspace geometry, Lighting, `ServerStorage.RoomTemplates`, `ServerStorage.Entities`, `ReplicatedStorage.Assets`, sounds, meshes | `.rbxl` checkpoints in `places/` plus cloud version history |

Rules:
- Never edit Rojo-managed scripts through Studio MCP; Rojo would overwrite the change.
- There is no second code-sync mechanism: no Studio Script Sync and no hand-pasted scripts.

## 2. Rojo mapping (`default.project.json`)
| Source | Studio instance |
|---|---|
| `src/shared` | `ReplicatedStorage.Shared` (Folder) |
| `src/server` | `ServerScriptService.Server` (Folder) |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` (Folder) |
| `tests` | `ServerStorage.Tests` (Folder) |
| `$properties` | `StarterPlayer.CameraMode = LockFirstPerson` |

- Every service node sets `$ignoreUnknownInstances: true`, so Rojo leaves Studio-authored siblings alone.
- *Inside* the four mapped folders, Rojo owns everything: instances added there in Studio get deleted.
- `.md` files have no Rojo sync rule and are not synced.

## 3. Runtime layout and lifecycle
- `ServerScriptService.Server.Main` (Script) and `StarterPlayer.StarterPlayerScripts.Client.Main` (LocalScript) each call `ReplicatedStorage.Shared.Boot(label, {ModuleScript...})`.
- **Boot sequence:**
  1. Require every module in list order. A module may only require modules listed before it, so there are no circular requires.
  2. Call `Init()` on each, in order. This is synchronous wiring and must not yield.
  3. `task.spawn(Start)` on each.
  4. Print `[UNSEALED] <label> boot complete (n modules, place <id>)`.
- Errors are not swallowed. A failing require or `Init` aborts the boot with a traceback, and the "boot complete" line never prints.
- **Planned locations:** services in `src/server/Services/`, controllers in `src/client/Controllers/`, config in `src/shared/Config/`.

## 4. Planned systems and dependencies (target)
```
RoundService (lifecycle, seed) → MapGenerator[MVP] → TaskService → VaultService → loot roll → InventoryService → ExtractionService → Progression/DataService[MVP]
NoiseService → ListenerService            InstabilityService[MVP] ← VaultService ; → entities, effects, HorrorDirector[MVP]
Client: CameraController, CharacterController (stance, flashlight), TaskUIController, VaultFXController, HUDController, AudioController
```
- A service is created only when a milestone needs it.
- Services call each other through direct `require`. There is no global event bus.

## 5. Networking and security (target)
- The server is authoritative for noise (derived from server-side velocity and stance), puzzle solutions, loot rolls, inventory, pickups and extraction. Entity network ownership stays on the server (`SetNetworkOwner(nil)`).
- Every client-to-server remote validates argument count and types, value ranges, a per-player rate limit, distance, and game state.
- Unreliable remotes carry cosmetic traffic only.
- State is replicated with **Attributes**: Workspace `Phase`/`Seed`, vault `State`, task `Progress`. Clients only read them.
- **Remote registry:** each remote's name, direction, arguments, validation and rate limit goes in a table here when it's added (M1+).
- The remote/rate-limit implementation is decided in M1. fwjelaa `Net`/`RateLimit` is a *candidate*, adopted only after a source, license and security review, a Studio test run, and a clear benefit over a simpler module. See `docs/SKILLS.md`.

## 6. Randomness and reproducibility
- Each expedition has one seed. Every subsystem gets its own generator: `Random.new(hash(seed, "map" | "loot" | "director"))`.
- The seed is logged, and a Studio-only override exists for debugging.

## 7. Places
- **Slice:** a single place.
- **MVP:** an HQ/lobby place and an Expedition place in the same universe, connected by TeleportService reserved servers. This needs the owner's approval before any place is created.

## 8. Testing
| Level | How |
|---|---|
| Unit | Specs for pure modules live in `tests/` (synced to `ServerStorage.Tests`) and are run through Studio MCP `execute_luau`. The runner is chosen with the first spec. |
| Playtest | MCP runs `start_stop_play`, then `get_console_output`, `screen_capture` and `execute_luau` on Server or Client, then stops. |
| Multi-client | Manual: Studio → Test → Clients and Servers (2 players), with the steps written in the DEVLOG |
| Static | `selene src tests`, `stylua --check src tests`, plus the fwjelaa Luau-check hook (advisory) |

Results are reported as Passed, Failed, Untested or Requires Manual Verification.

## 9. Performance budgets (to calibrate in M2/M7)
- Future lighting, with few shadow-casting lights per room. StreamingEnabled stays on.
- Pathfinding and NPCs run on the server. Target mobile as well as desktop.
- Per-room part and light budgets get defined in M2.
