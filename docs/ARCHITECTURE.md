# UNSEALED — Architecture

Status: M6. Player, interaction, electrical task, vault, Listener and round systems exist (sections 3–5). Sections marked *(target)* describe planned design; update them as systems are built.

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

### Current module list (M8-C1a, step 1 in progress)
| Boot order | Module | Studio path | Role |
|---|---|---|---|
| Server 1 | `CharacterService` | `ServerScriptService.Server.Services.CharacterService` | Stance attribute, WalkSpeed, respawn defaults, `GetAlive` |
| Server 2 | `NoiseService` | `…Services.NoiseService` | Server-derived footstep noise, `Emit`/`OnNoise` events |
| Server 3 | `ChapterService` | `…Services.ChapterService` | Chapter 1 facts, circuits, escape state, checkpoint (M8-B2) |
| Server 4 | `InteractionService` | `…Services.InteractionService` | ProximityPrompt → session → validated terminal requests; exports `CanReach` |
| Server 5 | `SiteService` | `…Services.SiteService` | Doors, bolts, one-way passages and corridor lights follow the chapter (M8-B2.3) |
| Server 6 | `VaultService` | `…Services.VaultService` | Vault lifecycle, loot roll, reveal, carry and drop (M4) |
| Server 7 | `TaskService` | `…Services.TaskService` | Electrical task (M3): puzzle state, operator lock, breaker (sets `facilityPower`) |
| Server 8 | `StandInService` | `…Services.StandInService` | Temporary prompts for steps that C1 and C2 build (M8-B2.3) |
| Server 9 | `EvidenceService` | `…Services.EvidenceService` | The one evidence case: carrying, setting down, handing over, the broadcast (M8-B2.4) |
| Server 10 | `EquipmentService` | `…Services.EquipmentService` | Personal flashlight, battery and spares; supply spots and dropped piles; the `SetFlashlight` remote (M8-B2.5) |
| Server 11 | `TransportService` | `…Services.TransportService` | The lift as transport, the way up in Venting, who may leave through the gate (M8-B2.4) |
| Server 12 | `ListenerService` | `…Services.ListenerService` | The Listener (M5): senses, navigation, strikes, animation and audio relay; owns the body and the `ListenerCue` relay |
| Server 13 | `HouseService` | `…Services.HouseService` | The ordinary night as a place: her on/off switch, dimmed lamps, the front door (M8-C1a) |
| Server 14 | `HidingService` | `…Services.HidingService` | Closets: one occupant each, their one position on the rail, the door's opening (M8-C1a) |
| Server 14b | `PhotographService` | `…Services.PhotographService` | The photograph on his cabinet: one object, one place (M8-C1a.5) |
| Server 15 | `MournerService` | `…Services.MournerService` | The Mourner: body, eyes, walking, warnings and strikes, looking into closets (M8-C1a) |
| Server 15a | `PianoService` | `…Services.PianoService` | His call, the repeat switch, the one player at the keys, judging the answer, what the team has read of it (M8-C1a step 2) |
| Server 15b | `NightTestService` | `…Services.NightTestService` | Horror test only, off by default, disposable: "Another way out", the order of the runs, the log (M8-C1a.8) |
| Server 16 | `RoundService` | `…Services.RoundService` | Round lifecycle (M6): phase, epoch, seed, roster, the only spawn path, death, returns, outcomes, leaving through the gate, coordinated reset |
| Server 17 | `SpectatorService` | `…Services.SpectatorService` | Checks living agents' view angles and relays them to spectators (M6 #049); presentation only |
| Client 1 | `CharacterController` | `StarterPlayer.StarterPlayerScripts.Client.Controllers.CharacterController` | Sprint/crouch input, speed and camera easing, Studio noise readout |
| Client 2 | `FlashlightController` | `…Controllers.FlashlightController` | Draws own and teammates' lights from attributes |
| Client 3 | `EquipmentController` | `…Controllers.EquipmentController` | Battery line, gear notices, hides supply spots this player has used (M8-B2.5) |
| Client 4 | `ChapterController` | `…Controllers.ChapterController` | Notices for a new fact, a secured checkpoint or a refusal (M8-B2.3) |
| Client 5 | `JournalController` | `…Controllers.JournalController` | Objective line, stall hints and the shared journal, J / Select / tap (M8-B2.5) |
| Client 6 | `InteractionController` | `…Controllers.InteractionController` | Terminal circuit panel |
| Client 7 | `ElectricalTaskController` | `…Controllers.ElectricalTaskController` | Junction box panel UI, drawn only from replicated attributes |
| Client 8 | `VaultController` | `…Controllers.VaultController` | Vault captions and carry line, from `VaultDoor` attributes only |
| Client 9 | `EvidenceController` | `…Controllers.EvidenceController` | Carry line of the case, G / H, D-pad and touch buttons (M8-B2.4) |
| Client 10 | `RideController` | `…Controllers.RideController` | Moves this player's own body at the agreed moment of a lift ride (M8-B2.4) |
| Client 11 | `MovementAudioController` | `…Controllers.MovementAudioController` | Stance footsteps and landing from the `Stance` attribute; removes the default character sounds (M5) |
| Client 12 | `ListenerAudioController` | `…Controllers.ListenerAudioController` | Critical cue playback (`ListenerCue`) and the Listener creature audio (M5) |
| Client 13 | `MournerController` | `…Controllers.MournerController` | Her humming sign, warning captions and dark edges, the answer to a cue, her head turning (M8-C1a) |
| Client 13a | `PianoController` | `…Controllers.PianoController` | The eight keys on this screen, the hiss, his four notes, the relay (M8-C1a step 2) |
| Client 13b | `NightController` | `…Controllers.NightController` | How dark it is for this player, from the height of the camera alone (M8-C1a step 2) |
| Client 14 | `HidingController` | `…Controllers.HidingController` | The view from inside a closet and its key help; runs the rail ahead of the server (M8-C1a) |
| Client 15 | `RoundController` | `…Controllers.RoundController` | Round presentation (M6 P1–P4): preparation and waiting cards, deployment line, lift countdown/cancel/refusal line, freight-lift amber lighting, signal-lost cut, spectating (camera, Q/E/L1/R1/touch switching, observing HUD), Results fade and debrief dossier, audio isolation; disables the reset button |
| helper | `Expedition`, `RoundState` | `ServerScriptService.Server.Expedition`, `.RoundState` | Pure round rules (transitions, roster, `Decide`, outcome, frozen snapshot, seed derivation; spec-tested); authoritative phase/epoch and the `CanAct` gate (requires nothing, written only by RoundService) |
| helper | `Step`, `Tell`, `Within` | `ServerScriptService.Server.*` | Prompt that sets one chapter fact; tells one player why they were refused; point in a box (M8-B2.3) |
| helper | `ChapterState`, `Notice` | `StarterPlayer.StarterPlayerScripts.Client.*` | Decodes `Workspace.Chapter` for the client; the one stack of short notice lines (M8-B2.5) |
| helper | `Gear` | `ServerScriptService.Server.Gear` | Pure rules of the flashlight, battery and spares; spec-tested (M8-B2.5) |
| helper | `Objective`, `Zones` | `ReplicatedStorage.Shared.*` | Pure: what the team can do next; which level a position is on (M8-B2.5) |
| helper | `MournerBrain`, `Warnings`, `Sight`, `Coats`, `Walker`, `Strike` | `ServerScriptService.Server.*` | M8-C1a. Pure and spec-tested: her decisions; when a warned player may be struck; how fast somebody is noticed; Between the Coats. Shared with the Listener, moved out of `ListenerService` unchanged: path following (`Walker`), reach and cover of a blow (`Strike`) |
| helper | `Duet`, `Scenes` | `ServerScriptService.Server.*` | M8-C1a step 2. Pure and spec-tested: the twelve clue layouts, her performances and the right answer; her scenes as lists of beats |
| helper | `Takes` | `StarterPlayer.StarterPlayerScripts.Client.Takes` | Plays one part of a licensed sound with faded ends (M8-C1a step 2) |
| helper | `Rail` | `ReplicatedStorage.Shared.Rail` | Pure: the body's movement on a closet's rail, the same steps on server and client (M8-C1a) |
| helper | `ArtifactRoll` | `ServerScriptService.Server.ArtifactRoll` | Pure weighted roll, spec-tested |
| helper | `RateLimit`, `Remote` | `ServerScriptService.Server.RateLimit`, `.Remote` | Token bucket; validated RemoteEvent factory |
| helper | `ElectricalPuzzle` | `ServerScriptService.Server.ElectricalPuzzle` | Pure puzzle logic (generate, patch, reading, solved); server-only so the solution never replicates |
| helper | `ListenerBrain`, `ListenerAnimation`, `ListenerAudio`, `DropSpot` | `ServerScriptService.Server.*` | Pure Listener rules; server-side clip driver; cue relay (injected fire/clock); artifact drop-spot check. All spec-tested except the animation driver's Instance parts |
| helper | `CriticalCues`, `AudioBus`, `ListenerSpatial`, `ListenerCueTwin` | `ReplicatedStorage.Shared.CriticalCues`, `…Client.AudioBus`, `…Client.ListenerSpatial`, `…Client.ListenerCueTwin` | Pure critical-cue state machine; SoundGroups `Critical`/`Creature`/`Gameplay` (creature duck, debrief isolation); positional creature audio; caption and visual twin of the Listener's critical cues (M7 #062) |
| helper | `Spectate` | `ReplicatedStorage.Shared.Spectate` | Pure spectator rules (who spectates, target pick and cycling with wrap and move-on; view-sample checks and replay; follow-camera easing and boom (M7 #059); spec-tested) |
| helper | `SpectatorView` | `StarterPlayer.StarterPlayerScripts.Client.SpectatorView` | Sends the own view angles while somebody spectates; shows the watched agent from a third-person camera that follows the agent's view (M6 #049; third person M7 #059) |
| helper | `CameraOccluders` | `StarterPlayer.StarterPlayerScripts.Client.CameraOccluders` | Keeps the spectator camera out of visual-only art through a client-only mirror (M7 #075A; spec-tested) |
| helper | `Debrief` | `ReplicatedStorage.Shared.Debrief` | Pure debrief text from the replicated results record (labels, clock, personnel; spec-tested) |
| helper | `TouchButton` | `StarterPlayer.StarterPlayerScripts.Client.TouchButton` | Places CAS touch buttons beside the jump button |
| config | `Movement`, `Noise`, `Flashlight`, `Interaction`, `ElectricalTask`, `Vault`, `Artifacts`, `Listener`, `ListenerAudio`, `PlayerAudio`, `Round`, `SpectatorView`, `Chapter`, `Evidence`, `Lift`, `Journal`, `Mourner`, `Melody`, `Clues`, `Piano`, `DuetAudio` | `ReplicatedStorage.Shared.Config.*` | Tunable data |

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
- **Ownership and battery (M8-B2.5):** see "Equipment" below. `EquipmentService` writes the `Flashlight` attribute; nobody starts with a light.
- The server only owns the `Flashlight` attribute. Each client draws lights: its own on a local part under the Camera that
  follows the camera; teammates' on a local SpotLight in their Head (no pitch: heads don't replicate look pitch).
- Shadows (M2): the **own** light casts shadows (`LocalShadows = true`); teammates' lights do not (`RemoteShadows =
  false`, cost grows per teammate). M1's self-occlusion came from the Soft/voxel lighting path; under
  `LightingStyle = Realistic` the own light is not self-occluded and props throw real shadows. Measured cost was within
  noise (60 fps capped both ways; worst frame 56.0 vs 55.3 fps). Values: Brightness 1.5, Range 45, Angle 65 (#074 F1; was 1.8 / 45 / 50).
- Toggle is predicted locally; the attribute wins once the server answers or after 1 s if it rejected the request.

### Interaction pattern
- Studio-owned interactables: any Workspace instance tagged `Interactable` that contains a `ProximityPrompt`
  (optional `DisplayName` attribute). The server wires every tagged prompt.
- Prompt `Triggered` (server) → rate, alive and distance checks → session `player → target` → `Interaction("Open", target)`
  to that client. Panel buttons send `Interaction(target, action, on)`; the server requires the matching session, a living
  character and range. A 0.5 s watchdog closes sessions on death, range loss or a removed target (`Interaction("Close", target)`).
- **Reach (M3):** `InteractionService.CanReach(player, target, slack?)` = alive, within `MaxActivationDistance + slack`
  (default `Interaction.DistanceSlack` = 4), and always (#046, whatever the prompt's `RequiresLineOfSight`) a server raycast from the head
  to the prompt point that ignores all characters and may only hit the target itself. TaskService reuses it. When false it
  also returns why: `"inactive"` (not an acting agent, `RoundState.CanAct`; M6) or `"reach"`. Logs and Studio
  `LastRejection` records use that reason.
- **One panel at a time (M3):** the server-owned Player attribute `OpenPanel` (`"Interaction"` | `"Electrical"`) is set on
  open and cleared on every exit (Close, watchdog, death, leaving). Each service refuses to open while the other's panel is set.
- The panel (`PlayerGui.InteractionUI`) uses the VISUAL_DIRECTION palette (shadow, concrete, CRT green, sodium amber),
  `RobotoMono`, 44 px buttons, max width 380 px; `Modal` buttons free the mouse in first person.
- **The one interactable is the Security Terminal (M8-B2.3).** Actions: `Close`, or a circuit name with the wanted state.
  Any number of players may have it open; a request says "on" or "off", never "toggle". A change emits Moderate "terminal" noise.
- **Prototype until the C2 design review (#084A).** The review decides whether the circuits stay, are simplified or go.
  The mechanic is in four places; `SiteService` and the client's chapter view only read the result: `Config/Chapter`
  (`Circuits`, `CircuitLabels`, `CircuitLamps`, `DoorCircuits`, two `circuit` cells in `Doors`), `Chapter.SetCircuit` and the
  `circuit` door rule, one branch in `InteractionService`, and the panel in `InteractionController`. Sessions, reach, noise,
  clearances and the vault do not depend on it. Two doors do, `RecordsEntry` and `GalleryMain`: without circuits they need
  another opening rule.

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
  then without yielding sets the chapter fact `facilityPower` (refused before the descent) and `Powered`, disables the prompt, emits one `High`
  "breaker" noise and fires `ElectricalTask("Powered")` to all clients (4 s caption). Lever, lamps and a 0.2 s tube
  dropout follow as runtime effects. A second trigger fails the state check, so the transition and noise happen once.
- TaskService never writes the vault: see Vault below.

### Vault (M4)
- **Ownership:** `VaultService` is the only writer of `VaultChamber.Props.VaultDoor` attributes and the door's parts.
- **States** (`State`): `Locked → Authorized → Opening → Open`, forward only until `Reset()`.
  - `Locked → Authorized` when the chapter has everything the evidence needs: facility power and clearances A and B (M8-B2.3). A locked door tells the player what is missing.
  - A valid door-prompt trigger (rate, `CanReach` +2, `Authorized`; no yield between check and set) rolls once and starts `Opening`.
  - A server Heartbeat timeline (11 s, `Config/Vault`) moves the real parts and ends in `Open`, with or without players.
- **Collision:** the disc stops colliding while it moves; the invisible `Plug` blocks the entrance until `Open`; the disc collides again once no character overlaps it.
- **Replicated:** `State`, `Artifact` (id; from `Open` only), `Holder` (UserId, 0 = none). The seed, the roll, the timeline and the drop samples stay on the server. The model leaves `ServerStorage.Artifacts` only at `Open`.
- **Roll:** integer weights, total 1000 (`Config/Artifacts`), `ArtifactRoll` with a per-vault `Random`; seed logged.
- **Carry:** one carrier. Take = prompt trigger with rate, `CanReach` +2, `Open`, no holder, alive. The model is unparented while carried.
- **Drop and recovery:** death, respawn or leaving drops the same model once (idempotent) at the carrier's last valid sample: a `Shell` floor facing up with a clear box above (sampled every 0.5 s). Otherwise it returns to the pedestal. A drop faces world −Z. A dropped artifact's prompt has `RequiresLineOfSight = false` (#046): the engine's check counts character limbs, so the dead carrier's body hid it; `CanReach` still refuses a Take through geometry. After `Halt` (Results) no drop happens until `Reset`.
- **API:** `GetState()`, `Secure()` (the way out; the artifact and its carrier, if any), `Settle(level)` (an artifact lying in the lift comes along), `Halt()` (Results), `Reset(seed)`. `Reset` is server-only and cancels the timeline, tweens, collision check and drop callbacks. `RoundService` resets TaskService in the same step ("Round lifecycle (M6)").
- **Noise:** `Structural` (heard at any distance), source `"vault"`, at 0 s and 4.4 s of the opening, from the door's rest position, no player.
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
- **Navigation.** `PathfindingService` with agent 2.5 × 9; waypoints followed every Heartbeat; per-destination stuck recovery (3 retries, then 6 alternative goals, then unreachable). The place-owned `ColumnNavVolume` (`PathfindingModifier` label `ListenerAvoid`, cost 100 via `Config/Listener.PathCosts`) keeps paths off the north junction column. `Workspace.M8Chapter.ListenerAvoid` (M8-B2.6, same label) does the same for the landing: he refuses every path through his safe zone, and with the landing passage open the shortest way west led through it. Such a part must keep `CanQuery` on, otherwise the navigation mesh ignores it (measured). Anchored bodies give up and do not move.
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
- **Accessibility twin (M7-P2B, #062).** Listener-specific, like the cues it mirrors: hearing is the Listener's mechanic, not a game-wide rule, and nothing here is a framework for other monsters. `Client/ListenerCueTwin` shows a caption and a non-directional screen-edge glow for Warning, Retarget and Telegraph. `ListenerAudioController` calls `ListenerCueTwin.Show(CriticalCues.Showing(state, now))` every Heartbeat, the same query that silences the positional windup, so the twin appears only while the cue sound plays: same recipient (server-targeted; the client already drops cues without a living character, so teammates and spectators never see one), same priority, expiry, late catch-up, Cancel, Clear and epoch rules. A local death clears it the same frame. No new remote, payload or server change.
  - Captions describe the sound only, never state, intent or position: Warning `[ A TAUT, DISSONANT STING ]`, Retarget `[ A FALLING STING ]`, Telegraph `[ RATCHETING CLICKS ]` (owner approved, #063). House style: stencil RobotoMono bold on a shadow plate (0.2 transparency; text contrast about 10.9:1 over black and 6.2:1 over white), with a cue-coloured accent bar. The words tell the cues apart; colour is secondary. Own slot at bottom −184 px, above the vault (−136) and power (−96) captions. One voice means one caption at a time. While the junction-box panel is open (`OpenPanel == "Electrical"`) the caption moves to 160 px from the top, above the panel and below the round banner (#063; at 1280×720 it spans 124–160 and the panel starts at 169).
  - Glow: four equal edge bands (16 % top and bottom, 10 % sides) fading inward, so it says "now", never "where". Warning and Retarget ease in to 0.35 opacity in sodium amber (they share one voice, as in the audio); the Telegraph tightens from 0.2 to 0.55 in emergency red across the windup that is left. One rise and one fade per cue, never a pulse (real cues are at least 2 s apart, telegraphs 3.3 s). Respects `GuiService.ReducedMotionEnabled` (no tweening).
  - Controls: `K` captions and `V` visual cues, independent ContextActionService toggles (the house input convention), both on by default, not saved. A one-line status (`K CAPTIONS ON · V VISUAL CUES ON`) shows between expeditions and for 2.5 s after a toggle. Tuning in `Config/ListenerAudio.Twin`. `ScreenGui` `ListenerCueUI` (DisplayOrder 5, under RoundUI's blackout and debrief), built once, `ResetOnSpawn` false.
- **Player movement audio.** `Controllers/MovementAudioController`: stance footsteps (Character attribute `Stance`; stride 2.6/3.6/4.4 studs, volume 0.05/0.30/0.65) and landing for every character, from the engine's bundled sounds (nothing uploaded). Roblox's default character sounds are **removed here** (script `RbxCharacterSounds` destroyed, its Sounds deleted as they appear): an override script named `RbxCharacterSounds` in StarterPlayerScripts was **not honoured by Studio Play** (the engine reinserted its own), so none is used. Noise stays derived on the server and is never fed by this audio.
- **Studio hooks** (client, read-only): `ReplicatedStorage.ListenerAudioInspect`, `MovementAudioInspect`. Studio server hook `ServerStorage.ListenerTest` unchanged.
- **Verified in #037 (two real clients unless noted).** `ListenerCue` has no server handler: it is created only by `Remote.Send` (no `OnServerEvent`); four client `FireServer` calls changed nothing (no Accepted/Rejected counters, brain and relay log unchanged). Retarget: the newly targeted client played Retarget (onset +17 ms); a retarget cancelled a windup in flight (Cancel sent to the old target, no strike, no damage) and the new target's first telegraph came exactly 3.00 s after the retarget cue. Streaming: the engine kept the model streamed in even at 140 studs (the place uses StreamingMinRadius 64, StreamingTargetRadius 1024, PauseOutsideLoadedArea; re-read in M6, an earlier note said TargetRadius 100), so stream-out was *simulated* by removing the model on one client; the targeted Warning and Telegraph still played there, the creature audio was torn down (0 Sounds), and re-adding the model rebound it with the state-correct loop (Listening: Listen loop only). A model re-added mid-clip treats already-playing tracks as new (a mid-windup restore would restart the bystander windup sound: accepted). Primitive fallback body (swapped in for one Play): no crash, one body, 16 Sounds, wake + loops + distance-stride steps, no windup/strike/PostKill sounds (they need clip markers), targeted cues unaffected.
- **Reaction windows measured in #062 (real 2-client, target window focused at 60 FPS, server 20 Hz unfocused).** `IncomingReplicationLag` on the target client delays only server→client traffic. Telegraph presentation to strike resolution: about 0.96 s (no added delay), 0.88 s (+100 ms), 0.77 s (+200 ms), 0.47 s (+300 ms); the strike resolves on the brain's 0.1 s tick, 0.8–1.0 s after the telegraph in these runs. Warning presentation to hunt start: 2.65–3.16 s. Detail and limits: DEVLOG #062. Real latency also delays the player's escape on the way up, which this test did not simulate.
- **Timing limit (documented, not changed).** Logical warning time and client-perceived time differ by network latency: with 250 ms added latency about 0.53 s of the 0.8 s windup remained when the Telegraph arrived; with 1 s added latency the Telegraphs were discarded as expired (the Warning still played). No client acknowledgement exists and none is to be added; damage and attack authority are unchanged. High-latency fairness is an M7 item.
- **Machinery audio: not implemented.** The owner rejected five synthesised revisions by ear (quality) and chose real, licensed recordings later; nothing was uploaded or wired. Intended design when it returns (no code exists): a client controller keyed on replicated state transitions (`JunctionBoxWall.State` to `Powered`, `VaultDoor.State` to `Opening`), positional on the breaker handle and the vault `Disc`, `Gameplay` group, one play per transition, stop on Reset; the vault sound laid out on the 11 s opening timeline (`Config/Vault`) so it starts with no offset. No NoiseService event comes from playback.

### Round lifecycle (M6)
Owner-approved in #040–#042 ([DECISIONS](DECISIONS.md), M6 entries). Code: `RoundService`, `RoundState`, `Expedition`, `Config/Round`.
- **Phases:** `Resetting → Preparing (Admit, then Spawn) → Expedition → Results(Failed | Success) → Resetting`. Abandonment (no deployed agent left) or a start that produced no agent goes `Resetting → Preparing`, or to `Idle` when nobody is connected. `Idle` always holds an expedition the last reset already prepared, so the first arrival goes `Idle → Preparing` (tick action `Admit`) with no second reset or seed (#043). `Idle → Resetting` stays allowed for the Studio reset hook. `Expedition.CanTransition` rejects every other edge (asserted).
- **One tick** (0.2 s) makes every transition through the pure `Expedition.Decide(roster, view)`. Player and death events only update the roster; they never transition the phase themselves.
- **Epoch:** `RoundState.NextEpoch()` at the start of every reset. Async work (character loads) captures the epoch and is judged against it on completion.
- **Roster:** up to 4 agents per expedition (`MaxAgents`). Admission: 10 s from Idle, 3 s after a round, closing early when full. Late arrivals and same-user rejoins wait for the next expedition (`Agent = Waiting`). A player who leaves while admission is still open is withdrawn (`Expedition.Withdraw`): the entry and its slot are freed, as if never admitted. Once admission closes the roster is closed and a departure only marks the entry Left (#043). Status graph: `Pending → Alive | Failed | Left`, `Alive → Dead | Left | Extracted`; Dead, Failed, Left and Extracted are final.
- **Spawning:** `Players.CharacterAutoLoads = false` (in `default.project.json` and set at runtime by `Init`), so `RoundService` is the only spawn path: one `LoadCharacterAsync` per admitted player per expedition, never two in flight for one player. The Spawn step has a 10 s deadline. Missing it marks the agent Failed (since M8-B2.6 one more try first, see "Returns and checkpoints"); it does not cancel the load. A completion that is stale (other epoch, not Spawn, not Pending, player leaving) destroys only the character it produced, never an accepted one. If nobody became Alive, the start counts as failed and the next admission waits longer (`AdmitNext + min(5 s × failures, 30 s)`).
- **Death** (M6 rule; since M8-B2 see "Returns and checkpoints") is final: no respawn, the reset button is disabled, and bodies stay until the reset. When no agent is Alive, the round ends. The outcome is `Failed` if at least one dead agent is still connected, which leads to Results (12 s, then automatic reset). It is `Abandoned` if every agent has left, which skips Results. `reconcile` runs before every decision, so a living state the events missed (died without the signal, character swapped, left) is settled before the outcome. Death or departure during Preparing never finalizes the round.
- **Outcome snapshot:** `Expedition.Snapshot` is deep-frozen and kept on the server: `epoch`, `outcome` (`Failed` | `Success`), `duration` (s since the expedition started), `cargo` (Success only: artifact `id`, `name`, `rarity` and the carrier's `userId`) and `agents` (`userId`, `name`, `status`, `connected`; survivors are `Extracted`).
- **Extraction (P2, #043): replaced in M8-B2.4** by "Evidence, transport and the way out" below. Kept here as the history of the rule; the lift no longer ends a round.
  - The Studio-owned `FreightElevator.Props.LiftLever` carries the prompt (`places/recovery/M6_LiftLever_Patch.luau`: Pull / FREIGHT LIFT, 1 s hold, distance 8, line of sight). The prompt only asks; its hold, distance and line of sight are presentation.
  - **A pull** (prompt `Triggered`) is checked in order: rate (`Round.LeverRate`, 3 burst, 1/s) → `InteractionService.CanReach(lever, LeverSlack 2)` (CanAct: Expedition and an Alive participant on their spawned character; distance; server line of sight) → no countdown running → not rearming → `reconcile()` → `Expedition.Eligibility`. Check and set happen with no yield, so one pull starts the countdown and every other is refused.
  - **Eligibility** (pure, spec-tested): the vault is `Open` (else `sealed`); the carrier (`VaultService.GetHolder`, and `CanAct`) is an Alive participant (else `cargo`); every Alive participant's root is inside `Facility.Markers.ExtractionPoint` (its oriented box, 19.2×10×19.2; else `aboard`). Dead, Failed and Left entries never block.
  - **Countdown:** `Round.DepartureTime` 5 s. Every tick re-reads eligibility while departing: any failure cancels at once (`Cancel`, reason replicated) and the lever rearms after `Round.RearmTime` 3 s. A wipe or abandonment is decided before the countdown, so it always wins.
  - **Finalize** only in the tick (`Extract`), in the step that just reconciled the roster and found it eligible, with no yield: `VaultService.Secure()` (cuts the carrier's drop paths, so the artifact cannot reappear) → Alive agents `Extracted` and removed from the gate → frozen Success snapshot → `Results` (12 s) → the normal automatic reset. Any reset clears the countdown and rearm synchronously, so a countdown never outlives its expedition.
- **Gameplay gate:** `RoundState.CanAct(player)` is true only during Expedition, for an Alive participant whose current character is the one the round spawned. `InteractionService.CanReach` checks it first, so it covers terminal, panel, breaker, vault and Take prompts and the `Interaction`/`ElectricalTask` remotes. `ListenerService` gates noise (`OnNoise`: phase Active plus CanAct for player-sourced events), contact, protection and strike resolution, and its step pauses outside Expedition.
- **Reset order (one non-yielding pass, asserted by running it in a coroutine that must finish):** set phase Resetting and the new epoch → drop per-expedition connections and the roster → new seed → `InteractionService.Reset` (sessions, `Activations`) → `VaultService.Reset(Derive(seed,"loot"))` (clears `Artifact` before the holder, so there is no false drop caption) → `TaskService.Reset(Derive(seed,"electrical"))` (generation token stops a pending power-on effect, lever tween cancelled, tubes/lamps/prompt restored, new puzzle) → `ListenerService.Reset(Derive(seed,"listener"))` → remove every character, reset noise tracks, set every player to Waiting → Idle or Preparing.
- **Replication:** Workspace `Phase`, `Expedition` (epoch), `PhaseEndsAt` (server time), `Outcome`, `Lift` (`Departing` | `Cancelled`), `LiftEndsAt` (server time of departure or rearm), `LiftReason` (`sealed` | `cargo` | `aboard`); Player `Agent` = `Waiting | Pending | Alive | Dead`, `LiftRefusal` and `LiftRefusalAt` (a refused pull's reason, for the puller's line; rate and reach refusals are not shown). The seed is never replicated; the snapshot is replicated as `Results` from P4 (#045; it holds only names, statuses and the recovered artifact). Extracted agents keep `Agent = Alive` during Results; their status lives in the snapshot. `Results` (P4): the frozen snapshot as JSON, set when Results begins and cleared by the reset; the debrief's only source.
- **Results (P4, #045):** both outcomes enter Results through one synchronous step (`enterResults`): keep the snapshot, `VaultService.Halt()` (the opening timeline and light tweens stop where they are: no reveal, no noise, no `Artifact` attribute, and from #046 no artifact drop; the reset restores every value), anchor every living character's root (server-set, so survivors cannot walk during the debrief; the reset removes the characters, which ends it), set the phase (`ResultsTime` 12 s), publish `Results` and `Outcome`. Nothing gameplay-relevant runs in Results: the gate closes, and the Listener step and senses pause. During Expedition a living agent sees one line: the departure countdown, a cancellation with its reason, or for 3 s why their own pull was refused.
- **Presentation (P4, #045; client only, `RoundController` and `Shared/Debrief`).** It observes the attributes above and never decides an outcome or a time; every countdown comes from `PhaseEndsAt`/`LiftEndsAt`.
  - **Cover:** one full-screen black frame. Blackout states (preparing, waiting, signal lost, no target) set it opaque at once, so the camera, which may still be on a body, is never seen; lifting a blackout fades it out over 1.2 s; Results fades it in over 2 s.
  - **Preparation:** "EXPEDITION 0007 / PREPARING — AGENTS ASSIGNED n / 4 / DEPLOYMENT T-n" (Pending; `PhaseEndsAt` is the admission or spawn deadline). Waiting outside an expedition: "AWAITING NEXT EXPEDITION" (and "ROSTER CLOSED" while another one prepares). Alive while Preparing: a stand-by line; at the start of the expedition, "EXPEDITION 0007 — AGENTS DEPLOYED" for 4 s.
  - **Extraction:** the lift line (amber while departing). While `Lift = Departing`, and through a successful Results, the Studio-owned `FreightElevator.Lights` (lamps and Neon lenses) tween locally to sodium amber (`#E8A64A`, lenses `(190,118,44)`, brightness ×1.25) over 1.5 s; otherwise they tween back over 0.8 s to the values recorded before the first shift (a strong table: weak Instance keys lost entries in #045). No movement, no machinery audio.
  - **Death:** own death shows "SIGNAL LOST / AGENT VITAL SIGNS ABSENT" for 1.5 s, then spectating (P3, below) fades in.
  - **Debrief:** after the 2 s fade, a dark dossier sheet (600 px wide at most, values wrap): UNSEALED · CONTAINMENT DIVISION / RESTRICTED, "FIELD DEBRIEF — EXPEDITION 0007", OUTCOME (a tinted block at 28 px: EXTRACTION COMPLETE amber, EXPEDITION FAILED red), DURATION mm:ss, ARTIFACT name · CLASS rarity and CARRIER (Success only; a failure reads NOT RECOVERED), PERSONNEL RECOVERED extracted / deployed, then each agent with EXTRACTED, KIA, DISCONNECTED or NOT DEPLOYED, and "NEXT EXPEDITION IN n". Lines appear one per 0.2 s. No buttons, rewards or progression. Built once per record; removed as soon as the reset clears `Results`.
  - **Audio:** `AudioBus.Isolate` fades every project SoundGroup to 0 over the 2 s fade and back over 1.5 s when the phase leaves Results (`Config/ListenerAudio.Isolate`); each group's goal combines it with the creature duck.
  - **After the reset:** the new character brings an unanchored root, its own camera and default movement; the controller restores lights, audio, cover and HUD from the new phase. Verified over consecutive expeditions in #045.
- **Results record (verified #044):** `cargo.rarity` is the catalog's `Rarity` (`Config/Artifacts`, the roll's tier); a recovery is `outcome = Success` with `cargo` and the survivors `Extracted`; `cargo.carrier` is a `userId`, never a name; `status` and `connected` are separate fields and `Expedition.Leave` never changes Dead, Failed or Extracted (spec "a death stays recorded when the agent disconnects before the results"); the snapshot is deep-frozen when it is taken.
- **Spectating (P3, #044; locked view #049).** `RoundController` with the pure `Shared/Spectate`, `Client/SpectatorView` and `SpectatorService`. The server sets a streaming focus and relays view angles (both below).
  - **Who and whom:** a player whose `Agent` is `Dead` or `Waiting` spectates while the phase is Expedition (the lift countdown included). Targets are the other players with `Agent = Alive` and a living Humanoid whose `RootPart` is present (so never a body that is not streamed in, never a living non-participant), in ascending `UserId` order.
  - **Camera:** `CurrentCamera.CameraSubject` = the target's Humanoid, and `CameraType` = Custom (`look()`, #046: a client that joined during an expedition starts with a Fixed camera, which a subject alone does not move). The PlayerModule's LockFirstPerson camera still runs (its transparency controller hides the subject for its own first-person view; `SpectatorView` undoes that, below). The mouse stays locked. Until M7 #059 the spectator saw the agent's first-person eye view (M6 #049).
  - **Locked third-person view (#049; third person M7 #059, approved design change):** in a render step right after the PlayerModule's camera, `SpectatorView` rebuilds `Camera.CFrame` every frame. The orientation is the agent's replayed yaw and pitch (below), eased (`FollowRate`) with the pitch capped at `PitchLimit`. The position is a pivot at the body's root, its height eased (`HeightRate`) and lowered by the crouch drop eased from the replicated `Stance` (the agent's own `CameraOffset` does not replicate), raised by `Height`, then a boom of `Distance` back along that orientation. Values in `Config/SpectatorView.Camera`; field of view stays the default 70 (nothing set). The PlayerModule reads its look direction back from the camera, so spectator input is overwritten every frame and never accumulates: no orbit, zoom or free look; nothing is bound, sunk or set that needs restoring. The lock applies only while the camera's subject is the watched Humanoid, so the own spawn ends it and the living first-person camera is never touched.
  - **Collision (#059):** two `workspace:Spherecast` sweeps of radius `Radius` (0.4, wider than the near plane's 0.15 reach at FOV 70): root to raised pivot, then pivot to camera. `RespectCanCollide`, excluding every player character and the watched body, so walls, ceilings and closed doors stop the camera and the Listener (no colliding parts) never does. Visual-only art is handled by the next bullet. A shorter free length applies at once (the camera never enters geometry); a longer one eases back (`RestoreRate`), so it neither clips nor oscillates. Nothing is made transparent. Below `HideDistance` (backed against a wall) the watched body is hidden from the camera. Information: the camera stays inside space swept from the agent's own root, so it never sees through walls; it does see a few studs behind and around the agent, more than first person (accepted; no claim about external communication).
  - **Visual-only art (#075A):** `CameraOccluders` keeps the camera from resting inside art that has CanCollide and CanQuery off. No workspace cast can see such parts, whatever its `RaycastParams`, so dropping `RespectCanCollide` would not have helped.
    - **Mirror:** each client copies every anchored, visible (Transparency < 1), non-colliding part under `Workspace.Facility` into a `WorldModel` in ReplicatedStorage, with CanQuery on. Only `CameraOccluders.Settle` queries it. Workspace queries, prompts, the Listener, navigation and physics cannot see it, and nothing is drawn or replicated. Copies follow streaming, movement (vault door), visibility and collision changes.
    - **Rule:** after the collider sweeps the boom settles at the longest length where a `DecorRadius` (0.21) sphere is clear of the art. Only when the pivot itself is in art and the camera finds no clear place (a jump into a ceiling beam) is the pivot lowered out of it. Settling every pivot was tried and rejected: it dropped the view about 1.3 studs beside every pilaster. A piece the boom only passes does not pull the camera in. A first-hit sweep was measured and rejected: it more than tripled 1-stud camera pops while jumping (simulated).
    - **Limits:** a MeshPart with CollisionFidelity Box counts as its bounding box, so the camera can stop early beside a tapered mesh (the pilaster shafts: box 1.15 deep, visible shaft 0.16). If the body itself stands inside a piece, that piece is ignored.
    - **Cost (measured in Studio, #075A):** one copy per art part (386 today), built once at client start in about 13 to 16 ms (35 µs per part). A `Settle` takes 0.7 µs and does not grow with the facility (same at 10,036 parts); ten times the density in one room costs 6 µs. Memory is about 2 to 3 KB per part. Studio itself shows about 27 KB per part, because the copies are top-level children in ReplicatedStorage (the same parts one folder deeper cost 2 KB; Studio bookkeeping, inferred, not confirmed on a live client).
    - **For new art:** §7 "Camera convention for environment art".
    - **Status:** accepted by the owner as built (2026-12-20, #075A closeout).
  - **Body and flashlight (#059):** every frame the watched body's parts and decals get `LocalTransparencyModifier` 0 (1 while hidden), overriding the PlayerModule; the watched agent's flashlight (FlashlightController's head attachment) is pointed along the agent's replayed view, not the camera's, so a spectator sees the beam where the agent looks, up and down included. On a new target or release both are reset (transparency 0, attachment back to `Flashlight.RemoteOffset`). Living players' teammate lights are unchanged (level beam, see ROADMAP).
  - **View channel (#049):** one `UnreliableRemoteEvent`, `SpectatorView`. A living agent sends `epoch, sentAt, yaw, pitch` at 20/s, only while somebody spectates. `SpectatorService` validates (§5) and sends server-built values to current spectators only. No position is sent and no gameplay code reads the angles. Spectators keep about 1 s of samples per agent and replay them 0.1 s behind the newest, interpolated on sender time, so jitter, reordering and a single loss do not show. Without a sample yet, the view is level along the body's heading; when samples stop (loss, Results), the last view holds; samples from another epoch are dropped and the first sample of a new epoch clears the old ones.
  - **Why this mechanism:** the body replicates yaw but not pitch, and `Player:GetCameraState()` needs Server Authority (not authorised). A reliable remote or an Attribute would queue or resend stale angles.
  - **Switching:** Q / E, gamepad L1 / R1 (`ContextActionService`, High priority, bound only while spectating, so E reaches prompts again once it ends), and two touch buttons (`<` `>`) shown when `UserInputService.PreferredInput` is Touch. A lost target (death, departure, character or root gone) is detected every frame and replaced by the next one after it in order (wrapping).
  - **No target:** a blackout "SIGNAL LOST / NO AGENT SIGNAL" (or "AWAITING NEXT EXPEDITION / NO AGENT SIGNAL"). The engine ignores `CameraSubject = nil`, so the camera stays on the last body behind the blackout until a target or the own spawn takes it.
  - **HUD:** a banner "SIGNAL LOST — OBSERVING <NAME>" (Dead) or "AWAITING NEXT EXPEDITION — OBSERVING <NAME>" (Waiting) and a hint line for the preferred input. While the lift departs, the hint slot shows `LIFT DEPARTING IN n` in amber instead (#046; no reasons or refusals). Banner and hint stack and wrap on narrow windows.
  - **End:** when the local player stops qualifying (Results, a new expedition), the bindings are removed, and the target is forgotten. Whenever the player is not spectating, `render` points the camera at the own living body (#046: the engine did not do it for a client that had joined mid-expedition). A dead player entering Results keeps the last view through the fade, until the next spawn (#047). The view's rotation stays locked for that time (#049).
  - **Hearing:** project Sounds are heard from `CurrentCamera` (the SoundService default; nothing calls `SetListener`), so distance and direction follow the watched agent (measured in #047); since #059 the listener sits at the third-person camera, about 6 studs behind the agent, matching what the spectator sees. Targeted cues (Warning, Retarget, Telegraph) stay with their own player; a spectator hears the positional windup instead.
  - **Streaming:** `StreamingEnabled`, target radius 1024; the facility fits inside it. A real late joiner has never had a character, so nothing streamed in and it had nobody to watch (#046; the #044 Waiting test missed it because that client had already streamed the facility). `RoundService.setAgent` therefore sets `ReplicationFocus` to the `ExtractionPoint` part while `Agent` is Waiting or Pending, and nil otherwise. Revisit if the facility outgrows the radius.
- **Studio only:** the `ServerStorage.RoundTest` BindableFunction (`"Reset"`; `"Lever", {Player}` pulls through every server check except the engine prompt; returns the state, including `Departure`, `Rearm`, `Eligibility` and `Results`) and the attributes `ExpeditionSeed`, `RoundAdmitTime`, `RoundTestLoadDelay` and `RoundTestLoadFail` (both on ServerStorage or as a server-set Player attribute). All of them are read only when `RunService:IsStudio()` is true, and ServerStorage never replicates.

## 4. Planned systems and dependencies (target)
### Chapter 1 state (M8-B2, in progress)
- **One truth.** `ChapterService` is the only writer of the expedition's facts, terminal circuits, escape state and secured checkpoint. Data: `Config/Chapter`. Pure rules: `src/server/Chapter.luau`. Doors are computed from the state (`Chapter.Door`), never stored, so doors, objective and tests cannot disagree.
- **Contract for puzzles and scenes:** `ChapterService.Complete(fact, player): string?` (nil: done; otherwise the reason). It checks the phase, the player and the fact's needs with no yield. The caller checks reach. C1, C2 and C3a replace stand-ins by calling the same function.
- **Facts are permanent** until `Reset()` (RoundService). Key, card, map, hammers and clearances are facts, not objects: nobody can lose or duplicate them.
- **Escape state:** fixed once, together with `evidence`. Default `Blackout`.
- **Checkpoints** only move forward. `landing` and `surfacing` are secured in the same step as `descended` and `surfaced`, so a return can never appear on the level the team left.
- **Circuits** are set on or off, never toggled; at most two; `lights` starts on.
- **Replicated:** `Workspace.Chapter`, a JSON snapshot `{ facts, circuits, escape, checkpoint }`.
- **Softlock proof:** `tests/Chapter.spec.luau` searches every reachable state and requires a way out from each.
- **Listener switch:** `Config/Listener.Enabled = false` during B2: he is not spawned; everything else about him is unchanged.
- **Studio only:** `ServerStorage` attributes `EscapeState`, `ListenerEnabled`; BindableFunction `ServerStorage.ChapterTest` (`Complete`, `Circuit`, `Secure`).

### Doors, circuits and steps (M8-B2.3)
- **`SiteService`** makes each part in `Workspace.M8Blockout.Doors` behave as `ChapterService.Door` says, after every change. It decides nothing.
- **Never closes on a body:** a door becomes solid only when no living character is within its box plus 4 studs. Until then it stays open.
- **One-way doors** (rule `inside`) are always solid. A living character on the inner side (`M8Chapter.Inside.<door>`) is put in the collision group `LeavingInside`, which the door's group `OneWayDoor` ignores, until clear of the panel. Nobody can follow from outside, and no opened door has to be closed again.
- **`Step`** wires one prompt to one fact: rate, `CanReach`, the fact's needs, then `Complete`. Bolts and levers are `M8Chapter.Steps` (permanent); `M8Chapter.StandIns` are B2's placeholders. A real puzzle calls `ChapterService.Complete` itself and its stand-in part is deleted.
- **Refusals** reach one player through the attributes `Refusal` and `RefusalAt`.
- **Corridor lights** (circuit `lights`): `Tube1`, `Tube3`, `JunctionCageLamp`; off in Blackout. These are all working ceiling lamps of the corridor; the dead tube, the cold light at the far end and the red lamp stay as they are. Neon glass within 2 studs of a circuit lamp goes dark with it (the #075B art has its own glass). The choice is provisional.
- **Proof on the real place:** `tests/SiteCheck.luau` drives 13 chapter columns and compares door parts, the way through each door and the connections between all places with the rules.
- **Studio only:** BindableFunction `ServerStorage.StepTest(fact, { Player })`.

### Returns and checkpoints (M8-B2)
Rules: `src/server/Returns.luau` (pure) and `Expedition.Return` / `Rejoin`. Owner: `RoundService`. Values: `Config/Round`. Where this differs from "Round lifecycle (M6)" above, this wins.
- **Death is no longer final.** One charge of the shared reserve (3) brings back everyone who is waiting, 10 s after the first death alone, 40 s in a group. A wipe is the same rule. In a group one player's deaths start at most two returns; while nobody is alive the wait always runs.
- **Statuses:** `Dead → Returning → Alive`, or back to `Dead` when no usable body came. Such a player is *owed*: the next return is free. `Expedition.Mark` still never revives.
- **One charge, once:** `Returns.Take` is the only place that spends one, called in the 0.2 s tick with no yield, never while a body is on its way or the lift is leaving.
- **Loads:** each has its own token and a 10 s deadline. A late result, or the body somebody died in, is never accepted.
- **First body fails** (M8-B2.6, `Expedition.NoBody`): exactly one more try, 5 s later (`Round.RejoinDelay`), free of charge, at the current checkpoint. A second failure is final for this expedition (`Failed`, the player waits). When nobody got a body the expedition starts over with growing waits, as in M6. This is not late admission: whoever joins after admission closes still waits.
- **Failure** needs nobody alive, no body on its way and no return to come.
- **Leaving:** alive: free body 5 s after rejoining. Dead, hunted or on the way back: rejoins as dead (hunted: as of the last tick).
- **Checkpoints:** `Workspace.M8Chapter.Checkpoints` holds one `SpawnLocation` per pad and exactly one is enabled; each roster slot gets a corner of it, because the engine puts every body on the centre of a small pad. `Zones.<checkpoint>` is secured when every living, unhunted player is inside. With the Listener within 40 studs a return uses an earlier checkpoint of the same level, or waits.
- **Results** carry `run = { id, facts, escape, returns }`; `id` is a GUID made at every reset (M9 can refuse a duplicate).
- **Replicated:** Workspace `Returns`, `ReturnAt` (server time); Player `Agent` adds `Returning`. Whoever has no body streams around the checkpoint pad instead of the lift.
- **Studio only:** attribute `RoundReturnDelay`; `RoundTest` commands `Kill`, `Leave`, `Back`.

### Evidence, transport and the way out (M8-B2.4)
Code: `EvidenceService`, `TransportService`, `Carry`, `DropSpot`, `Expedition.Eligibility`, `Shared/Ride`, `Config/Evidence`, `Config/Lift`. Place: `Workspace.M8Chapter` (`Evidence`, `Lift`, `Exit`, `Stairwell`).
- **One case.** A single part that is moved, never copied. `State`: `InVault`, `Held`, `Dropped`, `Safe`, `InMachine`, `Gone`. Only its first pickup sets `evidence`.
- **It is never lost.** Its carrier dies or leaves: it stays on their last good ground. No such ground, nobody alive, 90 s untouched, or lost during a ride: it goes to the checkpoint. Nobody can take it from a living carrier.
- **`Carry`** holds who carries something and reports the loss once; the case, the artifact and the photograph share it. The inside of a closet never counts as good ground, and the case cannot be set down in one: it would lie behind a shut door. The artifact is optional and may leave with its carrier.
- **Broadcast.** Needs `surfaced` and the carrier. After that it ends at the server's 10 s deadline, whoever dies or leaves, and the case lies beside the machine.
- **Two cars, one ride.** The upper car is an exact copy 64 studs above the accepted one; neither moves. `Boarding` (5 s, cancels when somebody steps out) → `Moving` (8 s) → idle on the other level. Down once, up once.
- **Who moves whom.** The passengers are everyone living at departure, all aboard. Each gets a ticket (`Ride`: token, time, direction) written by the server. At that time their own client moves their own body by the fixed offset; a server move of a walking player is visibly thrown back. The client sends nothing. 1.7 s later, and again on arrival, the server looks where each body is and moves whoever is not in the other car.
- **Nothing to forge.** A client cannot ask for a ride, a destination or a passenger. Moving its own body by itself sets no fact: `descended` and `surfaced` are set only by the arrival of a ride that everybody living boarded.
- **Struck off:** a passenger who dies or leaves. Nobody left alive: the car goes back and the ride never happened. Items lying in the car come along on arrival.
- **Returns wait** while the lift boards or moves, so nobody appears on the level the team is leaving.
- **Seal:** open only while the upper car stands in it; the car's floor is solid first.
- **Venting:** the lift is dead. `surfaced` is set when everyone living and the case are above ground and out of the stair.
- **The end:** after `broadcastDone`, everyone living on the road with the evidence starts a 5 s countdown (`Round.GateTime`), re-checked every tick. Only this ends the chapter with success.
- **Replicated:** Workspace `Lift` (`Departing`, `Moving`, `Cancelled`), `LiftEndsAt`, `LiftReason`, `LiftMissing`, `Gate` (`Open`, `Leaving`), `GateEndsAt`, `GateReason`, `GateMissing`; Player `Ride`, `LiftRefusal`, `LiftRefusalAt`; the case's `State` and `Holder`.
- **Run record:** `run.carrier` is the user id of who carried the evidence out.
- **Drop spots:** `DropSpot` knows floors by name, `Catwalk` and `Switchgear` (generator cabin) included since B2.6. A new walkable floor with another name needs an entry there; `tests/SiteCheck.luau` `floors()` lists places without a spot, `recover(player)` sets the case down and takes it back on every floor.
- **Studio only:** `ServerStorage.EvidenceTest`, `ServerStorage.TransportTest`; `tests/ChapterRun.luau` walks a real body from the road to the gate.

### Equipment, objective and journal, spectators' streaming (M8-B2.5)
- **Gear is personal.** Each player finds an own flashlight and spare batteries. Every supply spot (`M8Chapter.Gear`, 7 spots) gives each player one thing per expedition, so nobody can empty a spot for the others and one player cannot collect everything. Rules: `Gear.luau`; values: `Config/Flashlight.Battery` (`Life` 300 s of light, `Start` 120 s, `MaxSpares` 2, `Low` 20%).
- **Keyed by user id**, not by character: death, a return and rejoining keep the flashlight and its charge. Spares drop in one pile where the player died; any teammate can take it as far as they have room. A reset clears everything.
- **Battery** drains on the server only while the light is on. Empty: the light goes out; switching it on again loads a spare. Darkness never blocks progress: the light is a tool, no rule asks for it.
- **Replicated:** Player `Light` (owns one), `Charge` (0 to 1 in steps of 0.05, 0 only when empty), `Spares`, `GearTaken`.
- **Objective and journal are derived, never stored.** `Objective.Leads(view)` turns the chapter's facts, the escape state, the case and the player's own level into the open leads; `Config/Journal` holds all texts (provisional). The headline is the first open lead in story order; the journal lists all of them and one entry per known fact. Each client works it out for its own body, so separated players get different lines in Venting; a spectator reads the watched team's state.
- **No answers.** A goal names a place or a purpose. After `StallTime` (240 s without a new fact, `Workspace.Chapter.since`) a hint says where to look. `tests/Chapter.spec.luau` walks every reachable state and requires an objective in each, and no lead that the chapter would refuse.
- **Levels:** `Zones.Underground(position)` (below Y −60). The Listener ignores noise from the surface, structural noise included. His own sounds carry 90 studs and the levels are 64 apart, so `ListenerSpatial` mutes the creature group while camera and Listener are on different levels (`AudioBus.Elsewhere`).
- **Spectators stream around whoever they can watch:** `RoundService` gives Dead and Waiting players an extra replication focus (`Player:AddReplicationFocus`) on every living agent's root and takes it back afterwards. Without it, the world around a teammate far away is not on the spectator's client.
- **Phones** (checked in the device simulator at 667 × 375): on touch the objective stands on the evidence row and grows upwards, the battery line goes to the top right, and the objective is hidden while a panel is open. The evidence row and the objective lie in the thumbstick's area; whether thumbs hit them by accident needs a real phone (M11).
- **Zone lighting was not built:** at graphics Level 21 all 26 places ran at 60 FPS with 68 lights (§9, M8-B2.5).
- **Studio only:** `ServerStorage.EquipmentTest` (`Take` { players }, spot name or pile; `Charge` { players }, seconds). `tests/ClientRun.luau` plays the chapter on the client through real prompts and panel requests and reports the frame cost per place.

### The ordinary night (M8-C1a, step 1, in progress)
Contract: [acceptance notes](m8_c1a/ACCEPTANCE_NOTES_088B.md). Results: [m8_c1a/RESULTS](m8_c1a/RESULTS.md).
- **One switch, off by default:** `Config/Mourner.Enabled` (Studio: `ServerStorage` attribute `MournerEnabled`). Off, `HouseService.Night()` is nil, nothing is added to the world and the game is B2, part for part. Everything she needs waits in `ServerStorage.M8Night`, built by `places/recovery/M8_C1A_Patch.luau`; no B2 object is edited.
- **She knows only what her eyes reach.** `MournerService` sends rays from her head to a body and feeds `MournerBrain` nothing else. A light makes her curious, a body makes her certain. People below ground do not exist for her; somebody in the gatehouse or the culvert ends her hunt only if she sees them in there. A stance is only what the client claims: whoever `NoiseService` measures running does not count as crouching.
- **Hunting (C1a.6).** Her speed grows with sight and fades after 2 s without it, through a search too, so a corner alone saves nobody. Out of sight she still goes to where she last saw them, but looks the way they were going (`heading`). Close to somebody she sees she stands still and turns to them. Nobody can stand on her: whoever is in the air beside her passes through her until clear. `shed` exists twice: in `MournerController`, because a player's body moves on their own screen and the server's answer would come after the landing, and in `MournerService` (`NoCollisionConstraint`s in a folder `PastHer` in the character), so that such a body does not shove her. Somebody she sees and has no way to gets one long look from below (`computeBelow`), then she leaves them alone up there (`spared`): what a perch should do instead is the owner's open choice. After one person has gone round something twice before her eyes (`circled`: the way since she saw them at the same place encloses an area) she waits once a hunt where she lost them, looking back, and may be wrong.
- **Nobody climbs out of her reach (#091).** `Config/Movement.JumpHeight` 2.5, set by `CharacterService` beside the walking speed; every part of a player's body is in the collision group `CharacterService.BODIES`, which does not collide with itself; `SiteService` swaps it for `LeavingInside` at a one-way door and back. `MournerService.straighten` drops a path point the engine put inside a wall.
- **Warnings are personal.** `MournerCue` goes to one player, their client answers `CueShown` after a drawn frame, `Warnings` works out the earliest strike. An answer proves what a client says, not what a person saw. Every strike is logged as confirmed or not.
- **One at a time.** Whoever she hunts comes before anybody she sees hide; that closet is next once the hunted one is lost (`MournerBrain` `later`). Otherwise going in and out of a closet would buy the hunted one a new warning every time.
- **A closet has one truth.** The server moves the occupant's real root along the rail; the client sends only wishes (`ClosetMove`) and predicts with the same `Rail` code; the avatar is replaced by a figure exactly as wide as the body she judges. What she sees is worked out from her eye, the gap and that body.
- **What she is about to do shows on her** (#089). `Coats` holds her eye along the door and the place her head is turned to; `MournerService` poses body and head from them and replicates `Eye`; the client lights the same strip with the same `Rail.Zone`. The controls inside a closet are read by `Rail.Wish`, so they do not depend on where the player looks.
- **The house changes only by her hand** (C1a.5). She must see a disturbance; `MournerBrain` then holds one `Chore` (state `Tend`), and `MournerService` lets the hand act only within reach and facing it. First time a run: an event, silence and a search. `PhotographService` keeps the photograph in one place at a time (cabinet, one carrier, the ground), with `Carry` and `DropSpot`.
- **The front door has one state** for sight, bodies and strikes; the leaves are only a picture.
- **Movement with a sense of failure:** a path that fails is given up after three attempts; stranded and out of sight she is placed at the front step; below her lowest floor she is put back at once, since the engine deletes what falls out of the world.
- **Replicated:** Workspace `Mourner` (`Humming`, `Silent`, nil); her model's `Gaze`, `Tilt`; closet `Phase`, `Wide`, `Eye`, `Side`; the photograph's `State`, `Holder`; Player `Closet`, `Watched`.
- **Studio only:** `ServerStorage.MournerTest` and `PhotographTest` (hooks), `ReplicatedStorage.MournerInspect` and `HidingInspect` (what this client drew), Player `TestAnswer` (late or missing answers), `ServerStorage` attribute `CoatsTest` (the owner's trial of the coats). Live drivers: `tests/MournerRun.luau`, `PursuitRun.luau`, `PairRun.luau` (two clients).
- **Disposable, for the horror test only (C1a.8):** `NightTestService` with `NightTest` and `Config/NightTest`: the stand-in objective "Another way out", hidden notices, the order of the runs and the log. Off by default (`ServerStorage` attribute `NightTest`; `NightRun` varies it, `NightDark` is gone since step 2), needs her switched on. Lines marked "horror test" in other files go with it. [Guide](m8_c1a/HORROR_TEST.md).

### The duet (M8-C1a, step 2, in progress)
Contract: [brief](m8_c1a/STEP2_BRIEF_094.md) section 4. Results: [m8_c1a/RESULTS](m8_c1a/RESULTS.md) "C1a step 2".
- **Who decides what.** `PianoService` owns the call, the keys and the judgement; `MournerService` what she makes of them (`Call`, `Disturb`, `Recognise`); `SiteService.Hold` keeps the workroom shut for her hand. The fact `duet` is recorded before anything she does, so no scene can lose a right answer.
- **A scene is a list of beats** (`Scenes`: walk, wait, hand), each with its own end, played by the one state `Scene` of `MournerBrain`. No framework, no queue. The window wait and the hut may be broken by anybody she is certain of; recognition is guarded and only a new expedition, her leaving the world or its own limits end it.
- **Recognition waits for one thing: a committed blow.** Committed means its last cue is out: `Windup` in the open (`b.attack`), `Final` in a closet (`b.committed`, set and cleared by `MournerService` because only `Coats` knows when that blow is judged). It is cleared at the **next event of the visit after `Final`**, hit or miss; until #095 it stayed set after a miss and a second `Final` could begin. From the moment nothing is committed any more she senses nobody, also in the one tick before the scene begins (`recognising`), so nobody is warned of a hunt that never comes.
- **Hum and motif never together.** The server says `Mourner` = `Humming` and `Motif` = `time;notes`; the client that plays both keeps hum and sign still until the tune's caption has gone. `Motif` = nil, or her body out of this client's world, breaks the tune off. One voice: a note ends before the next.
- **The light is this client's own** (`NightController`): night above ground, the place's own values below, by the height of the camera, so a spectator sees what the watched player sees. On the stair it changes with the height; in the lift, which moves a body 64 studs in one frame, over 2.5 s in the shut car. Nothing is written into the place.
- **Her words (#098).** `src/server/MournerVoice` (pure, spec) watches what she does each tick and decides whether a line may sound; it feeds nothing back, so no timing, speed or warning can change. Lines, volumes, captions and how often: `Config/MournerVoice`. `MournerService` puts the result on her model as `Line` = `time;name;UserId of whom she caught`; no new remote. The client plays it where she stands, but to the caught player from everywhere, over the respawn. Hum and sign wait as they do for the tune, and the tune ends a line. Captions follow the caption switch and lie above the round's blackout.
- **Replicated:** `Workspace.M8Chapter.Duet`: `Waiting`, `Repeat`, `Sent`, `Dropped`, `Key`; Workspace `Clues` (JSON, only what somebody has read); her model's `Motif` and `Line`; Player `OpenPanel` = `Piano`.
- **Studio only:** `ServerStorage.PianoTest`, `ReplicatedStorage.PianoInspect`. Live driver: `tests/DuetRun.luau`.
- **Without her** (`Mourner.Enabled` = false) the keys, the call and the clues work and nothing is held. "Mourner off" is no longer the B2 place.

### Planned for M8 (not implemented)
Copied on 2026-12-23 from [M8_DESIGN](M8_DESIGN.md) §9.1 and §9.2, which wins if they differ. Untested defaults: nothing below exists in code. New systems: [M8_DESIGN](M8_DESIGN.md) §9.3.

1. **Acts are chapter facts, not round phases.** The phase graph in `src/server/Expedition.luau` stays as it is. The finale becomes facts such as `evidence`, `surfaced`, `broadcast`, `answered`, `gate`. Adding him later adds a fact and a routine.
2. **The lift becomes transport; the gate becomes the exit.** Built in B2.4 ("Evidence, transport and the way out" above).
3. **Dead is no longer final.** Built in B2.2 ("Returns and checkpoints" above).
4. **Monsters accept an ordered routine** (walk to markers, hold, ignore senses, cannot strike). Built for the recognition scene in C1, so it is proven long before the finale needs it.
5. **No monster is tied to a zone in code.** The Listener's single `SafeZoneRoom` and fixed room list become data. Each brain starts a hunt in one place, where the hunter limit is a setting that can be raised later (7.6).
6. **The melody is stored once, as two separate halves,** each with a sound, a caption and a visual sign.
7. **Results carry a unique run id and the facts found.** M9 saves from that one record, which prevents duplicate rewards.

| Reuse as is | Extend | Split or replace |
|---|---|---|
| Boot, Remote, RateLimit, RoundState, CharacterService, seeds, ArtifactRoll, ListenerCueTwin, CriticalCues, AudioBus | InteractionService, VaultService (evidence case), NoiseService (zones, quiet and loud rooms), DropSpot (surface floors), RoundService and Expedition, flashlight (ownership, charge), spectating (stream around the watched player), Results | ListenerService: share movement and strike checks with the Mourner. TaskService: share its panel pattern when the piano is built. The terminal's `Activate` stub: replace |

### Older target (MVP track)
Kept as reference; M8 to M12 replaced its order on 2026-12-22 ([ROADMAP](ROADMAP.md)).
```
RoundService (lifecycle, seed, extraction) → MapGenerator[MVP] → TaskService → VaultService → loot roll → InventoryService → Progression/DataService[MVP]
NoiseService → ListenerService            InstabilityService[MVP] ← VaultService ; → entities, effects, HorrorDirector[MVP]
Client: CameraController, CharacterController (stance, flashlight), TaskUIController, VaultFXController, HUDController, AudioController
```
- Extraction is part of `RoundService` (owner, #041). There is no separate ExtractionService.
- A service is created only when a milestone needs it.
- Services call each other through direct `require`. There is no global event bus.

## 5. Networking and security (target)
- The server is authoritative for noise (derived from server-side velocity and stance), puzzle solutions, loot rolls, inventory, pickups and extraction. Entity network ownership stays on the server (`SetNetworkOwner(nil)`).
- Every client-to-server remote validates argument count and types, value ranges, a per-player rate limit, distance, and game state.
- Unreliable remotes carry cosmetic traffic only.
- State is replicated with **Attributes**: Workspace `Phase`/`Expedition`/`PhaseEndsAt`/`Outcome` and Player `Agent` (M6), vault `State`, task `State`/`Snapshot` (M3). Clients only read them. The expedition seed stays on the server (M6 replaces the planned Workspace `Seed`).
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
| `SetFlashlight` | C→S | `on: boolean` | exact count, boolean; `CanAct`; owns a flashlight with charge or a spare (M8-B2.5, `EquipmentService`) | 6, 4 |
| (Supply and pile prompts `Triggered`, M8-B2.5) | engine → S | player | rate, `CanReach` (+2, line of sight; `CanAct`); spot not used yet by this player, room for a spare. No remote | 3, 1 per player |
| `Interaction` | C→S | `target: Instance, action: "Close" \| circuit name, on: boolean` | exact count; target tagged `Interactable` and in Workspace; action enum; boolean; open session for that target; alive; within prompt distance + 4 studs; line of sight (M3); then the circuit rules (power, two at most, not after the evidence) | 5, 2 |
| `Interaction` | S→C | `"Open" \| "Close", target` | server-built values only | — |
| (ProximityPrompt `Triggered`) | engine → S | player | alive; within prompt distance + 4 studs; line of sight; no other panel open | 3, 1 per player |
| `ElectricalTask` | C→S | `session: int, action: "Patch" \| "Close", feed: int 0..N, terminal: int 0..N, revision: int ≥ 0` | exact count (5); finite whole integers in range; then in order: current session, `CanReach` (prompt distance + 2, line of sight; failure closes the session), `Close` always allowed, `State == "Wiring"`, sender is the operator, `revision` is current, `ElectricalPuzzle.Patch` (no-change and out-of-range refused). Solved is computed on the server only | 6, 4 |
| `Evidence` (M8-B2.4) | C→S | `action: "SetDown" \| "HandOver"` | exact count, enum; the caller carries the case, `CanAct`, not riding. The server picks the ground or the nearest teammate (8 studs, nothing solid between) | 3, 1 |
| (Case / transmitter prompt `Triggered`, M8-B2.4) | engine → S | player | rate, `CanReach` (+2, line of sight); case: at rest, vault `Open` for the first pickup; transmitter: `surfaced`, the caller carries the case | 3, 1 per player |
| `ElectricalTask` | S→C | `"Open", session, box` · `"Close", session` · `"Powered"` (all clients) | server-built values only | — |
| `ListenerCue` | S→C | `kind: "Warning" \| "Retarget" \| "Telegraph" \| "Cancel" \| "Clear", epoch: int, cueId: int, serverTime: number, attackId: int?` | server-built values only; no `OnServerEvent` (clients cannot call it); audio is presentation and cannot alter gameplay | — |
| `MournerCue` (M8-C1a) | S→C | `kind: "Warning" \| "Windup" \| "Look" \| "Final" \| "Struck" \| "Clear", id: int (0: nothing to answer), serverTime: number` | sent to the one player it concerns; server-built values only | — |
| `CueShown` (M8-C1a) | C→S | `id: int` | exact count; whole, positive, below 2^31; must be this player's open cue, once. Anything else is refused and changes nothing | 8, 6 |
| `ClosetMove` (M8-C1a) | C→S | `direction: -1 \| 0 \| 1, fast: boolean, leaning: boolean` | exact count, enum, booleans; the caller is inside a closet with its door shut. A wish, never a position | 20, 20 |
| `Piano` (M8-C1a step 2) | C→S | `session: int, key: int 0 to 8` (0 leaves) | exact count; whole numbers in range; the caller is the one operator, the number is this session's, reach and line of sight of the piano. An old number, a stranger or somebody too far away changes nothing. The server alone judges the fourth note | 8, 6 |
| `Piano` (M8-C1a step 2) | S→C | `"Open", session` · `"Close"` | sent to the operator only | — |
| (Piano, sender and repeat switch prompts `Triggered`, M8-C1a step 2) | engine → S | player | rate, `CanReach` (+2, line of sight; `CanAct`); piano: free, no other panel open; sender: the fact's needs; sender and switch: refused once he is answered. No remote | 3, 1.5 per player |
| (Closet and front door prompts `Triggered`, M8-C1a) | engine → S | player | rate, `CanReach` (+ slack, line of sight; `CanAct`); closet: empty and shut; door: nobody in the opening when shutting. No remote | 3, 1.5 per player (closet); `Config/Mourner.Door.Rate` |
| (Photograph prompts `Triggered`, M8-C1a.5) | engine → S | player | rate, `CanReach` (+ slack, line of sight; `CanAct`); take: nobody holds it; put back: the caller holds it. No remote | `Config/Mourner.Photograph.Rate` |
| `SpectatorView` (unreliable, M6 #049) | C→S | `epoch: number, sentAt: number, yaw: number, pitch: number` | exact count; all finite; yaw within ±π, pitch within ±π/2; current epoch; `CanAct` (Expedition, Alive participant, own spawned character); `sentAt` newer than the last one and within 2 s of the server clock. Rejections are counted in Studio but never warned (late packets are normal) | 10, 30 |
| `SpectatorView` (unreliable) | S→C | `userId, epoch, sentAt, yaw, pitch` | sent only to Dead or Waiting players during Expedition; server-built from validated numbers; presentation only | — |
| (Panel / breaker prompt `Triggered`) | engine → S | player | panel: rate, no other panel open, `CanReach` (+2), not locked by another operator. Breaker: rate, `CanReach` (+2), `State == "Ready"` | 3, 1 per player |
| (Chapter step prompts `Triggered`, M8-B2.3) | engine → S | player | rate, `CanReach` (+4, line of sight), the fact's needs, phase and `CanAct`. No remote | 3, 1 per player |
| (Vault door / Take prompt `Triggered`) | engine → S | player | rate, `CanReach` (+2, line of sight); door: `Authorized`; take: `Open`, no holder, alive. M4 adds no remote | 3, 1 per player |
| (Both lift lever prompts `Triggered`, M8-B2.4) | engine → S | player | rate, `CanReach` (+2, line of sight; `CanAct`), the car stands on this lever's level and is idle. The pull only asks; the next tick decides with `Expedition.Eligibility` on the reconciled roster. No remote | 3, 1 per player |

## 6. Randomness and reproducibility
- Each expedition has one seed. Every subsystem gets its own generator: `Random.new(hash(seed, "map" | "loot" | "director"))`.
- The seed is logged, and a Studio-only override exists for debugging.
- **Implemented (M6 P1):** `RoundService` picks the seed at each reset (Studio override `ServerStorage.ExpeditionSeed`). `Expedition.Derive(seed, name)` is 32-bit FNV-1a over the seed's 4 bytes and then the name, mapped into `1..2^31-1`. Names in use: `"loot"` (Vault), `"electrical"` (Task), `"listener"` (Listener). The older per-service Studio overrides (`VaultSeed`, `ElectricalSeed`, `ListenerSeed`) take precedence over the derived value.

## 7. Places
- **Slice:** a single place.
- **M9 (was MVP):** an HQ/lobby place and an Expedition place in the same universe, connected by TeleportService reserved servers. This needs the owner's approval before any place is created.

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
- **Camera convention for environment art (#075A; binds every room and every later environment phase).** The spectator camera handles visual-only art by itself (§3 "Visual-only art"), so:
  - **Build** under `Workspace.Facility`, anchored, with CanCollide, CanTouch and CanQuery off. Nothing to tag or list. Art outside `Workspace.Facility`, or unanchored, is not covered.
  - **Never** turn on collision or CanQuery for the camera's sake: CanQuery would block the server's prompt sight check.
  - **Bounding boxes count, not shapes:** a Box-fidelity MeshPart counts as its whole box. Split a large bent or tapered mesh, or import it with a finer CollisionFidelity, when its empty box reaches into walkable space. The PowerRoom pilaster shafts are the example to avoid (box 1.15 deep for a 0.16 shaft: small camera steps when a player scrapes along them). They stay as they are.
  - **Any visible part counts as solid,** however faint. Make haze and glow with particles, beams or lights, not translucent parts.
  - **Flush dressing** within 0.19 studs of a collider never moves the camera (the #068B rule).
  - **Cost is no constraint:** at PowerRoom density in all six rooms (about 1,250 parts) the mirror would take about 45 ms once and 4 MB, with no extra cost per frame (extrapolated from #075A measurements).
  - **Check** each finished room on two real clients with the recipe in [M7_075A_HANDOFF](M7_075A_HANDOFF.md).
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
| Round hooks (M6) | `ServerStorage.RoundTest:Invoke("Reset")` forces a reset; since M8-B2.4 the levers are pulled with `ServerStorage.TransportTest:Invoke("Lever", {player}, "Top" \| "Bottom")` through the server checks (Studio input cannot drive a ProximityPrompt hold: `InputHoldBegin` and synthetic keys did nothing in #043). The Studio-only attributes are listed in §3 "Round lifecycle (M6)". `execute_luau` has its own require cache, so read round state from the replicated attributes or the hook's return value, not from `require(RoundState)`. |
| Camera checks (M6 P3) | A Client `execute_luau` call that is still running when the camera type changes (a spawn turns Fixed into Custom) makes the MCP tool restore the old type at the end of the call ("The execute_luau changed camera type. Resetting…"), leaving the camera Fixed. Keep client calls short across spawns: start a recorder thread (log to a Camera attribute) in one call and read it later, and wait on the Server instead. Synthetic keys reach `ContextActionService` through `user_keyboard_input`; `CAS:CallFunction` is not allowed from `execute_luau`. |
| Presentation checks (M6 P4) | `screen_capture` lands 1–3 s after it is requested, longer than the 5 s countdown's useful window when chained after a server call: do the timing-critical step inside the server call, then capture, or lengthen admission with `RoundAdmitTime`. Sample short-lived UI states (the 1.5 s signal-lost cut) with a client recorder started before the event (a `task.spawn` thread writing to `_G` survives the call), not with a call started after it. In a 2-client session one client may be unreachable from MCP (`DMN_ID_PLAYCLIENT` not reachable); restart the session if both are needed. |

Results are reported as Passed, Failed, Untested or Requires Manual Verification.

## 9. Performance budgets (desktop; measured in M2, recalibrate in M7)
- `LightingStyle = Realistic`, few shadow-casting lights per room. StreamingEnabled stays on.
- Pathfinding and NPCs run on the server. The slice (M0–M7) targets desktop; mobile budgets are set before release (M11).
- **M8 (planned): budgets per zone.** 31 of the 32 lights below are already used underground, so the surface and the underground each get their own budget, and each client lights only its current zone. The numbers per zone are set from measurements in the graybox; until then the table below applies to the underground.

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

**M8-B2.5, the whole chapter (2026-12-24, this PC, Studio window focused, 1475 × 764, graphics Level 21, solo, walking the Venting run from road to gate, no light switched on):** 60.0 FPS in all 26 places. Frame: 99% within 18.6 ms, worst 20.6 ms. GPU: mean 2.2 to 3.6 ms, worst 10.3 ms (vault). Render CPU: mean 2.1 to 3.1 ms. Worst view 155 draw calls and 52,736 triangles (facility corridor); surface at most 60 and 8,124. 68 lights stand in the place, 31 above and 37 below (more than the 32 of the table, at no measurable cost), 7 with shadows. **So no zone lighting was built.** Measure again when the surface gets its art. **M8-B2.6, the final build:** three more full runs (Blackout; Lockdown and Venting with the flashlight on for two minutes each, above and below ground): again 60.0 FPS in every place, 99% within 18.8 ms, one single frame of 28.0 ms (yard), GPU worst 8.5 ms, at most 155 draw calls and 52,876 triangles. Method: `tests/ClientRun.luau`, `Zones()`. **M8-C1a.7, with the Mourner about (2026-12-25):** again 60.0 FPS in every place, worst frame 21.2 ms; her step on the server 0.09 ms on average, 0.98 ms at most, ten times a second ([RESULTS](m8_c1a/RESULTS.md)).

Triangles and draw calls come from `SceneAnalysisService:GetTriangleCompositionAsync()` (view-dependent) at eye height.

**Current Facility, measured in M7-P1 #054 (M7_WORKING, Studio, solo; the M2 column above stays historical):** 414 parts, 546 instances, 24 lights (6 shadow-casting). Provisional new targets are set in M7 P2+. **After the PowerRoom lighting pilot (#066, provisional):** 419 parts, 555 instances, 26 lights (7 shadow-casting; PowerRoom 6 / 2). The two new PowerRoom lamps are Studio-owned and read by no service; see [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §10. **Option D (#066B, provisional):** 420 parts, 27 lights (7 shadow-casting; PowerRoom 7 / 2); the new `TubeSpillFill` is a static, non-shadow bounce approximation read by no service, and TaskService still drives only the tube's `Enabled` and `Brightness` (§11).
Classification of the #054 measurements:
- **Usable as baseline evidence:** triangles 416–3,152 and draw calls 9–16 per view (solo, eye height, `GetTriangleCompositionAsync`); Facility counts; server heartbeat 0.03–0.11 ms (hunt max 0.24 ms); reset time 4.6–5.2 s.
- **Invalid for gameplay comparison:** the idle frame time of about 200 ms (5 FPS), taken in an unfocused Studio window.
- **Unmeasured:** standalone-client FPS and frame times, GPU time, 2-player network traffic.
- **Stable counts vs the open question:** instance count stayed flat across 5 resets, but Lua heap rose about 7 MB (872.9 to 879.8 MB) and `GetUnparentedInstancesAsync` listed 9 instances under ListenerService. Neither is confirmed as a leak (see ROADMAP "M7-P1 findings carried to P2").
Memory from `Stats:GetTotalMemoryUsageMb()` is ~3,000 MB in a Studio playtest, which includes the Studio editor, so it is not a client budget figure.
