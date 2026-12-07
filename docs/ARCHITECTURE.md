# UNSEALED — Architecture

Status: M1. Player and interaction systems exist (sections 3–5). Sections marked *(target)* describe planned design; update them as systems are built.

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
- **Locations:** services in `src/server/Services/`, controllers in `src/client/Controllers/`, config in `src/shared/Config/`.
  Helper modules that are not services (`src/server/RateLimit`, `src/server/Remote`, `src/client/TouchButton`) are required directly and are not in a Boot list.

### Current module list (M1)
| Boot order | Module | Studio path | Role |
|---|---|---|---|
| Server 1 | `CharacterService` | `ServerScriptService.Server.Services.CharacterService` | Stance and Flashlight attributes, WalkSpeed, respawn defaults, `GetAlive` |
| Server 2 | `NoiseService` | `…Services.NoiseService` | Server-derived footstep noise, `Emit`/`OnNoise` events |
| Server 3 | `InteractionService` | `…Services.InteractionService` | ProximityPrompt → session → validated panel actions |
| Client 1 | `CharacterController` | `StarterPlayer.StarterPlayerScripts.Client.Controllers.CharacterController` | Sprint/crouch input, speed and camera easing, Studio noise readout |
| Client 2 | `FlashlightController` | `…Controllers.FlashlightController` | Draws own and teammates' lights from attributes |
| Client 3 | `InteractionController` | `…Controllers.InteractionController` | Terminal panel UI |
| helper | `RateLimit`, `Remote` | `ServerScriptService.Server.RateLimit`, `.Remote` | Token bucket; validated RemoteEvent factory |
| helper | `TouchButton` | `StarterPlayer.StarterPlayerScripts.Client.TouchButton` | Places CAS touch buttons beside the jump button |
| config | `Movement`, `Noise`, `Flashlight`, `Interaction` | `ReplicatedStorage.Shared.Config.*` | Tunable data |

### Character state (M1)
- Attributes on the character model, written by the server only: `Stance` (`Walk`/`Crouch`/`Sprint`), `Flashlight` (bool).
  Studio only: `NoiseTier`, `NoiseSpeed`. A new character starts at `Walk` with the light off; death turns the light off.
- The client eases its own `WalkSpeed` and `CameraOffset` (crouch drops the camera 1.6 studs) toward its wanted stance for
  responsiveness and sends the stance at most every 0.15 s. The server sets `WalkSpeed` from config when it accepts a stance.
  A client can always change its own speed (Roblox physics ownership); that is why noise never trusts the stance alone.
- Controls: hold Left Shift sprint, C toggle crouch, F flashlight, E interact/close panel. Touch: RUN (toggle; turns off when
  movement stops), DUCK, LIGHT buttons placed beside the jump button; the ProximityPrompt is tapped. No stamina (GDD).

### Noise (M1 foundation for M5)
- Every `Noise.SampleInterval` (0.25 s) the server samples each living character's root position. Horizontal speed from the
  position delta plus the accepted stance gives the tier: < 1.5 st/s **None**; crouched and ≤ 9 **Low**; ≤ 16 **Moderate**;
  otherwise **High**. A crouch claim at walking pace is still Moderate, so lying about stance gains nothing.
- **Teleports:** a sample faster than `TeleportSpeed` (80 st/s) is an unexplained jump and counts as High. Server code that
  moves a player on purpose must call `NoiseService.Reset(player)` first.
- **Respawn:** a new root part restarts the track with a 0.5 s grace (None).
- **Falling:** grounded is a server raycast (the client-reported humanoid state could fake a fall). In the air the take-off tier
  holds for `AirHoldTime` (0.6 s, a jump), then a long fall is silent. Vertical movement alone makes no footstep noise. Landing noise is not modelled yet (M5).
- **Events:** footsteps above None and discrete sources (`NoiseService.Emit(position, tier, source, player?)`, e.g. the M1
  terminal's "machinery") reach subscribers of `NoiseService.OnNoise(fn)` as `{position, tier, radius, source, player}`.
  Radii per tier are in `Config/Noise.Tiers`. The Listener (M5) subscribes; nothing else does in M1.
- Pure logic (`Classify`, `Step`) is unit-tested in `tests/NoiseService.spec.luau`.

### Flashlight
- The server only owns the `Flashlight` attribute. Each client draws lights: its own on a local part under the Camera that
  follows the camera; teammates' on a local SpotLight in their Head (no pitch: heads don't replicate look pitch).
- No light casts shadows. With voxel-based local-light shadows (ShadowMap/Voxel lighting) a light at the player's head is
  self-occluded and lights nothing (observed in the M1 playtest). Revisit with the M2 lighting baseline.
- Toggle is predicted locally; the attribute wins once the server answers or after 1 s if it rejected the request.

### Interaction pattern
- Studio-owned interactables: any Workspace instance tagged `Interactable` that contains a `ProximityPrompt`
  (optional `DisplayName` attribute). The server wires every tagged prompt.
- Prompt `Triggered` (server) → rate, alive and distance checks → session `player → target` → `Interaction("Open", target)`
  to that client. Panel buttons send `Interaction(target, action)`; the server requires the matching session, a living
  character and range. A 0.5 s watchdog closes sessions on death, range loss or a removed target (`Interaction("Close", target)`).
- The panel (`PlayerGui.InteractionUI`) uses the VISUAL_DIRECTION palette (shadow, concrete, CRT green, sodium amber),
  `RobotoMono`, 44 px buttons, max width 380 px; `Modal` buttons free the mouse in first person.
- M1 actions: `Activate` (counts `Activations` on the target and emits Moderate "terminal" noise) and `Close`. Task
  mechanics (M3) replace `Activate` with real interactions; the session and validation pattern stays.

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
- **Remote pattern (M1):** `Remote.Listen(name, rate, validators, handler)` creates `ReplicatedStorage.Remotes.<name>`.
  Order per request: per-player token bucket → exact argument count → one validator per argument → handler (state, target,
  distance). The handler returns nil (accept) or a reason (reject). Rejections warn at most once per second per remote; in
  Studio the remote counts `Accepted`/`Rejected` and keeps `LastRejection` as attributes for tests.
- **Decision:** fwjelaa `Net`/`RateLimit` were reviewed and **not adopted**. `Net` is 413 lines plus a `Signal` dependency and is
  built around RemoteFunctions; M1 needs three RemoteEvents. A local `RateLimit` (~40 lines, spec-tested) and `Remote`
  (~90 lines) cover it. Nothing third-party is vendored.

### Remote registry
| Remote | Direction | Arguments | Validation | Rate (burst, /s) |
|---|---|---|---|---|
| `SetStance` | C→S | `stance: "Walk" \| "Crouch" \| "Sprint"` | exact count, enum; character alive | 10, 8 |
| `SetFlashlight` | C→S | `on: boolean` | exact count, boolean; character alive | 6, 4 |
| `Interaction` | C→S | `target: Instance, action: "Activate" \| "Close"` | exact count; target tagged `Interactable` and in Workspace; action enum; open session for that target; alive; within prompt distance + 4 studs | 5, 2 |
| `Interaction` | S→C | `"Open" \| "Close", target` | server-built values only | — |
| (ProximityPrompt `Triggered`) | engine → S | player | alive; within prompt distance + 4 studs | 3, 1 per player |

## 6. Randomness and reproducibility
- Each expedition has one seed. Every subsystem gets its own generator: `Random.new(hash(seed, "map" | "loot" | "director"))`.
- The seed is logged, and a Studio-only override exists for debugging.

## 7. Places
- **Slice:** a single place.
- **MVP:** an HQ/lobby place and an Expedition place in the same universe, connected by TeleportService reserved servers. This needs the owner's approval before any place is created.

## 8. Testing
| Level | How |
|---|---|
| Unit | Specs (`tests/<Module>.spec.luau`, each returns `function(t)` using `t.test`/`t.expect`) run during Play with `return require(game.ServerStorage.Tests.Run)()` from `execute_luau` on the Server. `tests/Run.luau` is a ~60-line local runner (no framework dependency). |
| Playtest | MCP runs `start_stop_play`, then `get_console_output`, `screen_capture` and `execute_luau` on Server or Client, then stops. |
| Multi-client | Manual: Studio → Test → Clients and Servers (2 players), with the steps written in the DEVLOG |
| Static | `selene src tests`, `stylua --check src tests`, plus the fwjelaa Luau-check hook (advisory) |

Results are reported as Passed, Failed, Untested or Requires Manual Verification.

## 9. Performance budgets (to calibrate in M2/M7)
- Future lighting, with few shadow-casting lights per room. StreamingEnabled stays on.
- Pathfinding and NPCs run on the server. The slice (M0–M7) targets desktop; mobile budgets are set in the MVP.
- Per-room part and light budgets get defined in M2.
