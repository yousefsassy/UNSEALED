# UNSEALED — Architecture

Status: M4. Player, interaction, electrical task and vault systems exist (sections 3–5). Sections marked *(target)* describe planned design; update them as systems are built.

## 1. Ownership
| Owner | What | Protected by |
|---|---|---|
| Git + Rojo | `src/`, `tests/`, `default.project.json`, `rokit.toml`, lint configs, docs | git commits |
| Studio place (local `.rbxl` per milestone, `places/README.md`; the old cloud place `123215732655467` is outdated) | Workspace geometry, Lighting, `ServerStorage.RoomTemplates`, `ServerStorage.Entities`, `ReplicatedStorage.Assets`, sounds, meshes | `.rbxl` checkpoints in `places/` plus cloud version history |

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

### Current module list (M5)
| Boot order | Module | Studio path | Role |
|---|---|---|---|
| Server 1 | `CharacterService` | `ServerScriptService.Server.Services.CharacterService` | Stance and Flashlight attributes, WalkSpeed, respawn defaults, `GetAlive` |
| Server 2 | `NoiseService` | `…Services.NoiseService` | Server-derived footstep noise, `Emit`/`OnNoise` events |
| Server 3 | `InteractionService` | `…Services.InteractionService` | ProximityPrompt → session → validated panel actions; exports `CanReach` |
| Server 4 | `VaultService` | `…Services.VaultService` | Vault lifecycle, loot roll, reveal, carry and drop (M4) |
| Server 5 | `TaskService` | `…Services.TaskService` | Electrical task (M3): puzzle state, operator lock, breaker, calls `VaultService.Authorize()` |
| Server 6 | `ListenerService` | `…Services.ListenerService` | The Listener (M5): senses, navigation, strikes, animation and audio relay; owns the body and the `ListenerCue` relay |
| Client 1 | `CharacterController` | `StarterPlayer.StarterPlayerScripts.Client.Controllers.CharacterController` | Sprint/crouch input, speed and camera easing, Studio noise readout |
| Client 2 | `FlashlightController` | `…Controllers.FlashlightController` | Draws own and teammates' lights from attributes |
| Client 3 | `InteractionController` | `…Controllers.InteractionController` | Terminal panel UI |
| Client 4 | `ElectricalTaskController` | `…Controllers.ElectricalTaskController` | Junction box panel UI, drawn only from replicated attributes |
| Client 5 | `VaultController` | `…Controllers.VaultController` | Vault captions and carry line, from `VaultDoor` attributes only |
| Client 6 | `MovementAudioController` | `…Controllers.MovementAudioController` | Stance footsteps and landing from the `Stance` attribute; removes the default character sounds (M5) |
| Client 7 | `ListenerAudioController` | `…Controllers.ListenerAudioController` | Critical cue playback (`ListenerCue`) and the Listener creature audio (M5) |
| helper | `ArtifactRoll` | `ServerScriptService.Server.ArtifactRoll` | Pure weighted roll, spec-tested |
| helper | `RateLimit`, `Remote` | `ServerScriptService.Server.RateLimit`, `.Remote` | Token bucket; validated RemoteEvent factory |
| helper | `ElectricalPuzzle` | `ServerScriptService.Server.ElectricalPuzzle` | Pure puzzle logic (generate, patch, reading, solved); server-only so the solution never replicates |
| helper | `ListenerBrain`, `ListenerAnimation`, `ListenerAudio`, `DropSpot` | `ServerScriptService.Server.*` | Pure Listener rules; server-side clip driver; cue relay (injected fire/clock); artifact drop-spot check. All spec-tested except the animation driver's Instance parts |
| helper | `CriticalCues`, `AudioBus`, `ListenerSpatial` | `ReplicatedStorage.Shared.CriticalCues`, `…Client.AudioBus`, `…Client.ListenerSpatial` | Pure critical-cue state machine; SoundGroups `Critical`/`Creature`/`Gameplay`; positional creature audio |
| helper | `TouchButton` | `StarterPlayer.StarterPlayerScripts.Client.TouchButton` | Places CAS touch buttons beside the jump button |
| config | `Movement`, `Noise`, `Flashlight`, `Interaction`, `ElectricalTask`, `Vault`, `Artifacts`, `Listener`, `ListenerAudio`, `PlayerAudio` | `ReplicatedStorage.Shared.Config.*` | Tunable data |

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
  holds for `AirHoldTime` (0.6 s, a jump), then a long fall is silent. Vertical movement alone makes no footstep noise. **Landing (M5):** one `landing` event per fall, from the drop between the highest airborne sample (or take-off) and the landing height: below `Landing.MinDrop` (9) none, Moderate from 9, High from `Landing.HighDrop` (16); crouching does not lower it.
- **Events:** footsteps above None and discrete sources (`NoiseService.Emit(position, tier, source, player?)`, e.g. the M1
  terminal's "machinery") reach subscribers of `NoiseService.OnNoise(fn)` as `{position, tier, radius, source, player}`.
  Radii per tier are in `Config/Noise.Tiers`. The Listener (M5) subscribes. **Structural (M5):** a fourth tier, heard everywhere (radius `math.huge`), emitted only by `Config/Noise.StructuralSources` (`breaker`, `vault`; `BreakerNoise` and the vault noise were High before M5). Structural events name a location, never a player.
- Pure logic (`Classify`, `Step`) is unit-tested in `tests/NoiseService.spec.luau`.
- Studio only: every non-footstep `Emit` increments `workspace.NoiseCount_<source>` (for example `NoiseCount_breaker`).
  Tests count real emissions with it, because `execute_luau` runs in a separate module instance whose `OnNoise`
  subscribers never see the game's events.

### Flashlight
- The server only owns the `Flashlight` attribute. Each client draws lights: its own on a local part under the Camera that
  follows the camera; teammates' on a local SpotLight in their Head (no pitch: heads don't replicate look pitch).
- Shadows (M2): the **own** light casts shadows (`LocalShadows = true`); teammates' lights do not (`RemoteShadows =
  false`, cost grows per teammate). M1's self-occlusion came from the Soft/voxel lighting path; under
  `LightingStyle = Realistic` the own light is not self-occluded and props throw real shadows. Measured cost was within
  noise (60 fps capped both ways; worst frame 56.0 vs 55.3 fps). Values: Brightness 1.8, Range 45, Angle 50.
- Toggle is predicted locally; the attribute wins once the server answers or after 1 s if it rejected the request.

### Interaction pattern
- Studio-owned interactables: any Workspace instance tagged `Interactable` that contains a `ProximityPrompt`
  (optional `DisplayName` attribute). The server wires every tagged prompt.
- Prompt `Triggered` (server) → rate, alive and distance checks → session `player → target` → `Interaction("Open", target)`
  to that client. Panel buttons send `Interaction(target, action)`; the server requires the matching session, a living
  character and range. A 0.5 s watchdog closes sessions on death, range loss or a removed target (`Interaction("Close", target)`).
- **Reach (M3):** `InteractionService.CanReach(player, target, slack?)` = alive, within `MaxActivationDistance + slack`
  (default `Interaction.DistanceSlack` = 4), and, when the prompt has `RequiresLineOfSight`, a server raycast from the head
  to the prompt point that ignores all characters and may only hit the target itself. TaskService reuses it.
- **One panel at a time (M3):** the server-owned Player attribute `OpenPanel` (`"Interaction"` | `"Electrical"`) is set on
  open and cleared on every exit (Close, watchdog, death, leaving). Each service refuses to open while the other's panel is set.
- The panel (`PlayerGui.InteractionUI`) uses the VISUAL_DIRECTION palette (shadow, concrete, CRT green, sodium amber),
  `RobotoMono`, 44 px buttons, max width 380 px; `Modal` buttons free the mouse in first person.
- M1 actions: `Activate` (counts `Activations` on the target and emits Moderate "terminal" noise) and `Close`. Task
  mechanics (M3) replace `Activate` with real interactions; the session and validation pattern stays.

### Electrical task (M3)
- Studio objects in `PowerRoom.Props` (see §7): `JunctionBoxWall` (panel prompt, `TerminalLamp1..5`, `CircuitLamp`) and
  `MainBreaker` (`Plate`, `Handle`, `ReadyLamp` with `ReadyGlow`, breaker prompt). TaskService asserts they exist at Init.
- **Puzzle:** 5 lettered, coloured feeds (A red, B yellow, C blue, D white, E green) go to 5 numbered terminals. The solution
  is a random permutation; the panel shows 2 known pairs (the load schedule) and an ammeter reading = feeds seated
  correctly. `ElectricalPuzzle` is pure and spec-tested; sizes 4–6 work (`Config/ElectricalTask.Connections`).
- **Seed:** private to the server. Drawn from an unseeded `Random.new()` and logged on the server
  (`[Task] electrical puzzle seed …`). Never put in an attribute or a shared module. Studio only: the `ServerStorage`
  attribute `ElectricalSeed` overrides it, and `ServerStorage.ElectricalSolution` exposes the solution to tests
  (ServerStorage never replicates).
- **States** (`JunctionBoxWall.State`): `Wiring → Ready → Powered`, forward only.
- **Replication:** `JunctionBoxWall.Snapshot` = `"rev;state;patch;reading;operatorUserId"` is one atomic string, so clients
  never see half an update; `patch` is the terminal per feed (`0` = loose). `Known` = `"feed:terminal,..."` is written once at
  Init. The solution is never replicated. Clients draw only from these attributes.
- **Sessions:** each panel open gets a new server session id, sent as `ElectricalTask("Open", id, box)`. Every request must
  carry the current id, so a delayed request from an older session (even the same player's) fails with `session`.
- **Operator lock:** only in `Wiring`. The first valid open takes it; others are refused (`inuse`) and see the prompt text
  "JUNCTION BOX JB-2 — IN USE". Close, walking out of reach or sight (0.5 s watchdog), death, leaving and solving release
  it; progress is kept. In `Ready`/`Powered` anyone may open the panel read-only; only `Close` is accepted.
- **Client recovery:** after a send the UI waits for a new revision, or 1 s (`ResyncTimeout`) for a lost, rejected or
  rate-limited request, then redraws from the current snapshot.
- **Breaker:** the 0.5 s hold is presentation only. The server checks rate, `CanReach` (slack 2) and `State == "Ready"`,
  then without yielding sets `Powered`, disables the prompt, calls `VaultService.Authorize()`, emits one `High`
  "breaker" noise and fires `ElectricalTask("Powered")` to all clients (4 s caption). Lever, lamps and a 0.2 s tube
  dropout follow as runtime effects. A second trigger fails the state check, so the transition and noise happen once.
- TaskService never writes the vault: see Vault below.

### Vault (M4)
- **Ownership:** `VaultService` is the only writer of `VaultChamber.Props.VaultDoor` attributes and the door's parts.
- **States** (`State`): `Locked → Authorized → Opening → Open`, forward only until `Reset()`.
  - `Authorize()`: `Locked → Authorized` (TaskService, on the breaker). No-op otherwise.
  - A valid door-prompt trigger (rate, `CanReach` +2, `Authorized`; no yield between check and set) rolls once and starts `Opening`.
  - A server Heartbeat timeline (11 s, `Config/Vault`) moves the real parts and ends in `Open`, with or without players.
- **Collision:** the disc stops colliding while it moves; the invisible `Plug` blocks the entrance until `Open`; the disc collides again once no character overlaps it.
- **Replicated:** `State`, `Artifact` (id; from `Open` only), `Holder` (UserId, 0 = none). The seed, the roll, the timeline and the drop samples stay on the server. The model leaves `ServerStorage.Artifacts` only at `Open`.
- **Roll:** integer weights, total 1000 (`Config/Artifacts`), `ArtifactRoll` with a per-vault `Random`; seed logged.
- **Carry:** one carrier. Take = prompt trigger with rate, `CanReach` +2, `Open`, no holder, alive. The model is unparented while carried.
- **Drop and recovery:** death, respawn or leaving drops the same model once (idempotent) at the carrier's last valid sample: a `Shell` floor facing up with a clear box above (sampled every 0.5 s). Otherwise it returns to the pedestal. A drop faces world −Z.
- **API:** `Authorize()`, `GetHolder(): Player?`, `Reset()`. `Reset` is server-only and cancels the timeline, tweens, collision check and drop callbacks. M6 RoundService must reset TaskService in the same step (TaskService has no reset yet).
- **Noise:** `High`, source `"vault"`, at 0 s and 4.4 s of the opening, from the door's rest position, no player.
- **Effects:** `Config/Artifacts.Effect = {Key, Needs}` is data only. No benefit or curse is implemented.
- **Template contract** (`ServerStorage.Artifacts.<Model>`): PrimaryPart `Base`; pivot = bottom centre (`Base.PivotOffset`); front = −Z; all parts anchored, no CanCollide/CanTouch; only `Base` CanQuery; disabled Take prompt on `Base.PromptAttachment`.
- **Studio only:** `ServerStorage` attributes `VaultSeed`, `VaultForceRoll` (1..1000) and BindableFunction `ServerStorage.VaultTest` (`Authorize`, `Trigger`, `Take`, `DropFrom`, `Reset`, `State`).

### Listener (M5)
Server-authoritative; no client input can influence it. Pure rules in `ListenerBrain` (spec-tested, no Instances, no clock), the world in `ListenerService`. Tuning: `Config/Listener.luau` (provisional values, owner-approved, balancing in M7).
- **States:** Dormant (asleep at a seeded spawn marker) → Listening (waking 2.5 s, patrol with listening pauses) → Investigating → Hunting → Lost → Listening. It never returns to Dormant before `Reset`.
- **Senses.** *Hearing* via `NoiseService.OnNoise`: Low is never heard; Dormant hears High and Structural; awake it hears Moderate and up; radius × 0.7 while it moves; Structural ignores distance. Only `footsteps` and `landing` identify a player; machinery, terminals and Structural noise are locations only, so they cannot confirm, warn about or track a player. *Contact*: a touch-range sense (3.5 studs, clear line) that is separate from hearing.
- **Evidence.** 2 player stimuli within 1.5 s confirm a candidate; stimuli expire after 4 s; a hunt is lost after 6 s without fresh evidence or on reaching a stale last-known position, then searches 12 s. Pursuit uses stimulus positions only: a live player position never enters the brain.
- **Warning protection.** A warning cue always precedes a hunt by 3 s (`WarningLead`) and a retarget cue precedes the first attack on a retargeted player by 3 s. `Brain.warned[player]` is the earliest an attack on that player may start, per uninterrupted hunt; reacquiring a recorded player never restarts the lead, and a record goes with the hunt, death, safe zone, disconnect or character replacement. Retargets are at least `TargetSwitchLock` (2 s) apart.
- **Attacks (validated on the server).** Trigger 6 studs; 0.8 s windup; the strike resolves only if the target is still within reach (horizontal 5.5, vertical 4), in the front arc and in line of sight; cooldown 2.5 s; damage 60; 3 s post-kill pause. The safe zone (`FreightElevator` bounds) cancels a windup and ends the hunt. Clip markers and client sounds are cosmetic.
- **Navigation.** `PathfindingService` with agent 2.5 × 9; waypoints followed every Heartbeat; per-destination stuck recovery (3 retries, then 6 alternative goals, then unreachable). The place-owned `ColumnNavVolume` (`PathfindingModifier` label `ListenerAvoid`, cost 100 via `Config/Listener.PathCosts`) keeps paths off the north junction column. Anchored bodies give up and do not move.
- **Studio hook:** `ServerStorage.ListenerTest` (Studio only) drives noise and placement for tests.
- **Reset:** `ListenerService.Reset()` bumps `generation`, destroys the model (its Animator and tracks go with it), draws a new seed, resets the audio relay and spawns one fresh Listener and brain.
- **Known limits:** `docs/DEVLOG.md` M5 entry and `docs/ROADMAP.md` M7 backlog.

### Listener presentation (M5, #034)
Animation decisions:
- `server/ListenerAnimation.luau` plays clips on the server. The Animator is created by the server after spawn, so tracks replicate to every client and no client script is needed. The rig is server-owned (`SetNetworkOwner(nil)`).
- Presentation only. Attack timing (0.8 s windup), damage, cancel and movement stay in `ListenerService` / `ListenerBrain`. Clip markers (`Strike`, `Footstep`) are cosmetic.
- One base track at a time (state → clip), with AttackStrike layered at Action2. Tracks are loaded once and switched only when the chosen clip changes (no per-tick restarts). Locomotion rate = `WalkSpeed / authored speed`. Moving vs stationary uses hysteresis (2 / 1 studs/s) on the root's horizontal velocity.
- Rig: Humanoid movement with a 3×4×2 HRP as the only collider. 15 massless, non-colliding MeshParts on Motor6Ds. Template in `ServerStorage.Entities.Listener`, primitive fallback in `ServerStorage.EntityFallbacks.Listener`. Procedure: `assets/README.md`.

### Listener audio (M5 Phase 5B, #036)
Presentation only: nothing here reads or writes gameplay state. Tuning: `shared/Config/ListenerAudio.luau` (asset IDs, volumes, attenuation, caps), `shared/Config/PlayerAudio.luau`.
- **Two paths.** (1) *Critical cues* (Warning, Retarget, Telegraph) are 2D, targeted at the affected player only, and never depend on the Listener being streamed in. (2) *Creature audio* is positional, parented to the Listener root (it dies with streaming-out and is rebuilt on streaming-in): state loops (crossfaded, one at a time), Wake/PostKill one-shots, footsteps and strikes driven by `Footstep`/`Footstep2`/`Strike` animation markers read from the server-owned, replicated Animator tracks (clip identity by AnimationId), plus a primitive-body fallback (stride-based steps).
- **Relay.** `server/ListenerAudio.luau` (pure, injected fire/clock; spec-tested) turns brain cues into `ReplicatedStorage.Remotes.ListenerCue` (S→C only, no `OnServerEvent`, no client acknowledgement): `(kind: Warning|Retarget|Telegraph|Cancel|Clear, epoch, cueId, serverTime, attackId?)`. `epoch` = ListenerService `generation` (bumps on Reset), `cueId` is monotonic. Created by `Remote.Send(name)`. Clear is sent on Drop, character removal, safe zone and Reset; Cancel when a pending windup is cancelled.
- **Client.** `shared/CriticalCues.luau` is the pure state machine (stale epoch/id rejected, expiry by `serverTime`, priority replacement, late Telegraph joins at its true position or is dropped near the strike). `Controllers/ListenerAudioController` binds it to Sounds; `ListenerSpatial` owns the creature audio; `AudioBus` owns SoundGroups `Critical`/`Creature`/`Gameplay` under SoundService (Creature ducks to 0.5 while a critical cue plays; Critical is never ducked). The target never hears the positional windup (it has the 2D telegraph); bystanders do.
- **Player movement audio.** `Controllers/MovementAudioController`: stance footsteps (Character attribute `Stance`; stride 2.6/3.6/4.4 studs, volume 0.05/0.30/0.65) and landing for every character, from the engine's bundled sounds (nothing uploaded). Roblox's default character sounds are **removed here** (script `RbxCharacterSounds` destroyed, its Sounds deleted as they appear): an override script named `RbxCharacterSounds` in StarterPlayerScripts was **not honoured by Studio Play** (the engine reinserted its own), so none is used. Noise stays derived on the server and is never fed by this audio.
- **Studio hooks** (client, read-only): `ReplicatedStorage.ListenerAudioInspect`, `MovementAudioInspect`. Studio server hook `ServerStorage.ListenerTest` unchanged.
- **Verified in #037 (two real clients unless noted).** `ListenerCue` has no server handler: it is created only by `Remote.Send` (no `OnServerEvent`); four client `FireServer` calls changed nothing (no Accepted/Rejected counters, brain and relay log unchanged). Retarget: the newly targeted client played Retarget (onset +17 ms); a retarget cancelled a windup in flight (Cancel sent to the old target, no strike, no damage) and the new target's first telegraph came exactly 3.00 s after the retarget cue. Streaming: the engine kept the model streamed in even at 140 studs (StreamingTargetRadius 100), so stream-out was *simulated* by removing the model on one client; the targeted Warning and Telegraph still played there, the creature audio was torn down (0 Sounds), and re-adding the model rebound it with the state-correct loop (Listening: Listen loop only). A model re-added mid-clip treats already-playing tracks as new (a mid-windup restore would restart the bystander windup sound: accepted). Primitive fallback body (swapped in for one Play): no crash, one body, 16 Sounds, wake + loops + distance-stride steps, no windup/strike/PostKill sounds (they need clip markers), targeted cues unaffected.
- **Timing limit (documented, not changed).** Logical warning time and client-perceived time differ by network latency: with 250 ms added latency about 0.53 s of the 0.8 s windup remained when the Telegraph arrived; with 1 s added latency the Telegraphs were discarded as expired (the Warning still played). No client acknowledgement exists and none is to be added; damage and attack authority are unchanged. High-latency fairness is an M7 item.
- **Machinery audio: not implemented.** The owner rejected five synthesised revisions by ear (quality) and chose real, licensed recordings later; nothing was uploaded or wired. Intended design when it returns (no code exists): a client controller keyed on replicated state transitions (`JunctionBoxWall.State` to `Powered`, `VaultDoor.State` to `Opening`), positional on the breaker handle and the vault `Disc`, `Gameplay` group, one play per transition, stop on Reset; the vault sound laid out on the 11 s opening timeline (`Config/Vault`) so it starts with no offset. No NoiseService event comes from playback.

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
- State is replicated with **Attributes**: Workspace `Phase`/`Seed` (planned), vault `State`, task `State`/`Snapshot` (M3). Clients only read them.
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
| `Interaction` | C→S | `target: Instance, action: "Activate" \| "Close"` | exact count; target tagged `Interactable` and in Workspace; action enum; open session for that target; alive; within prompt distance + 4 studs; line of sight (M3) | 5, 2 |
| `Interaction` | S→C | `"Open" \| "Close", target` | server-built values only | — |
| (ProximityPrompt `Triggered`) | engine → S | player | alive; within prompt distance + 4 studs; line of sight; no other panel open | 3, 1 per player |
| `ElectricalTask` | C→S | `session: int, action: "Patch" \| "Close", feed: int 0..N, terminal: int 0..N, revision: int ≥ 0` | exact count (5); finite whole integers in range; then in order: current session, `CanReach` (prompt distance + 2, line of sight; failure closes the session), `Close` always allowed, `State == "Wiring"`, sender is the operator, `revision` is current, `ElectricalPuzzle.Patch` (no-change and out-of-range refused). Solved is computed on the server only | 6, 4 |
| `ElectricalTask` | S→C | `"Open", session, box` · `"Close", session` · `"Powered"` (all clients) | server-built values only | — |
| `ListenerCue` | S→C | `kind: "Warning" \| "Retarget" \| "Telegraph" \| "Cancel" \| "Clear", epoch: int, cueId: int, serverTime: number, attackId: int?` | server-built values only; no `OnServerEvent` (clients cannot call it); audio is presentation and cannot alter gameplay | — |
| (Panel / breaker prompt `Triggered`) | engine → S | player | panel: rate, no other panel open, `CanReach` (+2), not locked by another operator. Breaker: rate, `CanReach` (+2), `State == "Ready"` | 3, 1 per player |
| (Vault door / Take prompt `Triggered`) | engine → S | player | rate, `CanReach` (+2, line of sight); door: `Authorized`; take: `Open`, no holder, alive. M4 adds no remote | 3, 1 per player |

## 6. Randomness and reproducibility
- Each expedition has one seed. Every subsystem gets its own generator: `Random.new(hash(seed, "map" | "loot" | "director"))`.
- The seed is logged, and a Studio-only override exists for debugging.

## 7. Places
- **Slice:** a single place.
- **MVP:** an HQ/lobby place and an Expedition place in the same universe, connected by TeleportService reserved servers. This needs the owner's approval before any place is created.

### Facility (M2, Studio-owned)
The slice facility is handcrafted geometry in the place, not in Rojo. Floor top is Y −100, under the untouched Baseplate.
```
Workspace.Facility                      Folder
  Rooms                                 Folder
    FreightElevator | MainCorridor | PowerRoom | ServiceTunnel | SecurityAntechamber | VaultChamber   Model
      Bounds        PrimaryPart: invisible footprint, CanCollide/CanQuery/CanTouch off
        Door_<Name> Attachment per doorway, LookVector out of the room
      Shell         Folder: floor, walls, ceiling (structural)
      Props         Folder: dressing; collides only where it blocks
      Lights        Folder: fixture Models (Housing + Lens) holding the Light
  Markers                               Folder
    PlayerSpawn                         SpawnLocation (moved from M0), invisible, CanCollide off
    ExtractionPoint                     19.2×10×19.2 volume over the cage
    ElectricalTaskPoint / VaultDoorPoint / ArtifactRevealPoint   1×1×1, each with an `Approach` Attachment
    EntitySpawnPoints                   Folder: Listener1_Junction, Listener2_Tunnel, Listener3_Vault
```
- **Marker contract:** each marker is an anchored, invisible Part with CanCollide/CanQuery/CanTouch off. Its CFrame is the
  contract (position plus facing). `Approach` is the navigable floor point next to a marker that sits inside or on
  geometry; server systems and nav tests path to the Approach, not to the marker. Markers are read on the server.
- **Room models** are self-contained (own Shell/Props/Lights and door attachments) so they can later be copied into
  `ServerStorage.RoomTemplates` for generation.
- **Collision rules:** everything anchored; decor has CanCollide/CanTouch/CanQuery off; floors keep CanQuery on because
  the NoiseService ground probe raycasts them. No route needs a jump or a crouch (crouch keeps the collision height).
- **Vault door** (`VaultChamber.Props.VaultDoor`, PrimaryPart `Plug`): seals the cell until `Open` (§3, Vault).
- **Lighting** is Studio-owned: `LightingStyle = Realistic` (the scriptable successor of the deprecated `Technology`),
  needed for shadowed local lights. Values are in VISUAL_DIRECTION §3.
- **Rollback:** `places/UNSEALED_M2_BEFORE.rbxl` plus the pre-M2 Lighting values in the M2 DEVLOG entry.
- **M3 additions** (rebuild script `places/recovery/M3_Electrical_Patch.luau`):
  - `JunctionBoxWall.Panel.PromptAttachment` at (−68.95, −95.5, −91): prompt Open / "JUNCTION BOX JB-2" / E / Max 8 / Hold 0 / LOS.
  - The 6 `BreakerLamp` parts renamed by z, descending: `TerminalLamp1` (z −88.5) … `TerminalLamp5` (z −92.5), `CircuitLamp`
    (z −93.5), so the lamps read 1→5 left to right from the panel.
  - `PowerRoom.Props.MainBreaker` Model on the north switchgear: `Plate` (1.2×1.8×0.2 at (−66.6, −96, −77.5)) with a `Hinge`
    Attachment and a `PromptAttachment` (y −95.4; Engage / "MAIN BREAKER" / E / Hold 0.5 / Max 8 / LOS); `Handle` and
    `ReadyLamp` (with PointLight `ReadyGlow`, off in Edit) have CanQuery off so they never block the prompt's sight line.
  - Facility after M3: 507 instances, 393 parts, 23 lights.

- **M4 additions** (`places/recovery/M4_Vault_Patch.luau`): door prompt on `Hub`; 16 `FrameSegment` parts replace the solid
  `FrameRing`; `SlideRail`, `ContainmentCollar`, `Placard`; `Lights.CellLight`; `ServerStorage.Artifacts` (6 templates, 5 of
  them custom meshes) and `ServerStorage.ArtifactFallbacks` (5 primitives). Mesh ids: `assets/README.md`. At most one
  artifact (≤ 4 MeshParts, ≤ 1,834 tris) is in Workspace. Scene budgets below were not re-measured in M4.
- **M5 additions** (rebuild scripts `places/recovery/M5_NavVolume_Patch.luau`, `M5_ListenerRig_Patch.luau`; canonical result `UNSEALED_M5_AFTER.rbxl`): `ServerStorage.Entities.Listener` (15 MeshParts, 15 Motor6Ds, HRP 3×4×2 the only collider, Humanoid R15, HipHeight 2.5; mesh ids and clips in `assets/README.md`), `ServerStorage.EntityFallbacks.Listener` (primitive body), `Workspace.Facility.Rooms.MainCorridor.Props.Junction.ColumnNavVolume`. No Rojo-managed or Lighting change.

## 8. Testing
| Level | How |
|---|---|
| Unit | Specs (`tests/<Module>.spec.luau`, each returns `function(t)` using `t.test`/`t.expect`) run during Play with `return require(game.ServerStorage.Tests.Run)()` from `execute_luau` on the Server. `tests/Run.luau` is a ~60-line local runner (no framework dependency). |
| Playtest | MCP runs `start_stop_play`, then `get_console_output`, `screen_capture` and `execute_luau` on Server or Client, then stops. |
| Multi-client | Default: Studio → Test → Clients and Servers with 2 players and reduced graphics quality, resource use monitored, steps in the DEVLOG. A full 4-player test is required before the slice is release-ready (stable test environment, owner approval). Systems are still designed and budgeted for 4 players. |
| Static | `selene src tests`, `stylua --check src tests`, plus the fwjelaa Luau-check hook (advisory) |

Results are reported as Passed, Failed, Untested or Requires Manual Verification.

## 9. Performance budgets (desktop; measured in M2, recalibrate in M7)
- `LightingStyle = Realistic`, few shadow-casting lights per room. StreamingEnabled stays on.
- Pathfinding and NPCs run on the server. The slice (M0–M7) targets desktop; mobile budgets are set in the MVP.

| Metric | Budget | M2 measured |
|---|---|---|
| Parts in `Workspace.Facility` | ≤ 1,200 | 390 (382 in rooms + 8 markers; +1 jamb bevel after the 2-player regression) |
| Instances in Facility | ≤ 2,500 | 496 |
| Lights total / per room | ≤ 32 / ≤ 8 | 22 / max 5 (MainCorridor) |
| Shadow-casting lights | ≤ 2 per room, ≤ 8 total | 6 (vault 2, others ≤ 1) + own flashlight |
| Triangles per view | ≤ 300k | max 10.7k (vault view; 8.6k of it shadow pass) |
| Draw calls per view | ≤ 400 | max 132 (vault view) |
| Client FPS (Studio playtest, focused) | ≥ 60 avg at the worst view | 60.0 avg at all 6 views (capped); worst frame 53.4–54.4 |
| MeshParts / textures / decals / particles | 0 in M2 | 0 / 0 / 0 / 0 |

Triangles and draw calls come from `SceneAnalysisService:GetTriangleCompositionAsync()` (view-dependent) at eye height.
Memory from `Stats:GetTotalMemoryUsageMb()` is ~3,000 MB in a Studio playtest, which includes the Studio editor, so it is not a client budget figure.
