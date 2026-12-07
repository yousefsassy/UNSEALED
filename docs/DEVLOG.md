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

## 2026-12-07: M1 finalization (Done)

**Done**
- Owner saved `places/UNSEALED_M1_AFTER.rbxl`: 113,605 B, valid `<roblox!` header (binary format, so contents were not inspected byte-wise). Studio state at the time: placeId 123215732655467, `M1TestArea` with 25 parts, Rojo connected.
- Owner ran the manual two-player checks: **Passed** (flashlight visible to teammates, noise attributes, interaction sessions).
- Owner approved all documented M1 decisions.
- **Platform priority decision (owner):** the vertical slice (M0–M7) targets desktop. Mobile testing and optimization move to the MVP and no longer block M1–M7. Existing mobile controls stay. Multiplayer, security and desktop performance remain mandatory. Recorded in CLAUDE.md, ROADMAP, SKILLS and ARCHITECTURE.

**Final M1 acceptance**

| # | Criterion | Result |
|---|---|---|
| 1–5, 7–9, 12–14 | Movement, speeds, stance, server noise, no stance advantage, prompt UI, rejected interactions, respawn, lint/format/build, no errors, M0 intact | Passed (entry below) |
| 6 | Flashlight works and teammates see it | Passed (own: MCP playtest; teammate: owner's 2-player check) |
| 10 | Desktop and mobile controls | Desktop Passed. Mobile layout checked in the simulator. **Touch sprint toggle: Deferred** to the MVP. |
| 11 | Two-player sync | Passed (owner's manual check) |

**Known limitations, by milestone**
- Flashlight brightness and shadows: **M2** lighting pass.
- Teammate flashlight vertical orientation (yaw only): **before multiplayer horror testing** (by M5/M6).
- Crouch animation: later animation and polish pass.
- Landing noise: **M5**.
- `rbxassetid://203785492` warning: monitor (not project-related).
- Remaining mobile testing and optimization, including the touch sprint toggle: **MVP**.

**Next:** M2, Graybox facility.

---

## 2026-12-07: M1 Player and interaction (implementation and tests)

**Done**
- First-person movement: walk 12, crouch 6, sprint 20 (config); smooth speed and camera-height easing; desktop and touch controls; resets on respawn. No stamina.
- Server-derived noise (None/Low/Moderate/High) from server-observed root movement plus the accepted stance. Handles abnormal speed, teleports, respawn grace and falls (server raycast). `Emit`/`OnNoise` events for future machinery, tasks and The Listener. Studio-only readout.
- Flashlight: server-owned `Flashlight` attribute; each client draws its own (camera) and teammates' (head) lights; cleaned up on death and respawn; F / LIGHT button.
- Secure interaction: tagged `Interactable` + ProximityPrompt → server session → minimal industrial terminal panel; validated `Interaction` remote.
- Local `RateLimit` and `Remote` (validated RemoteEvent) helpers; local spec runner with 20 specs.
- Graybox `Workspace.M1TestArea` built through Studio MCP.
- Skills used: `rbx-unit-test`, `rbx-device-simulator-lua`, fwjelaa-systems candidate review (Net/RateLimit, not adopted). `fwjelaa-secure-remotes` / `fwjelaa-ui-builder` not loaded: the validation order and the 44 px touch-target rule were applied directly.

**Files**
- New: `src/shared/Config/{Movement,Noise,Flashlight,Interaction}.luau`; `src/server/{RateLimit,Remote}.luau`; `src/server/Services/{CharacterService,NoiseService,InteractionService}.luau`; `src/client/TouchButton.luau`; `src/client/Controllers/{CharacterController,FlashlightController,InteractionController}.luau`; `tests/{Run,RateLimit.spec,NoiseService.spec}.luau`.
- Changed: `src/server/Main.server.luau`, `src/client/Main.client.luau` (boot lists); `docs/ARCHITECTURE.md`, `docs/ROADMAP.md`, `docs/DEVLOG.md`, `tests/README.md`, `places/README.md`. `src/shared/Boot.luau` unchanged.

**Studio changes**
- Through Rojo: `ReplicatedStorage.Shared.Config.{Movement,Noise,Flashlight,Interaction}`; `ServerScriptService.Server.{RateLimit,Remote}` and `.Services.{CharacterService,NoiseService,InteractionService}`; `StarterPlayer.StarterPlayerScripts.Client.TouchButton` and `.Controllers.{CharacterController,FlashlightController,InteractionController}`; `ServerStorage.Tests.{Run,RateLimit.spec,NoiseService.spec}`.
- Created at runtime by the server: `ReplicatedStorage.Remotes.{SetStance,SetFlashlight,Interaction}`.
- Studio-owned, through MCP (one ChangeHistory recording each): `Workspace.M1TestArea` (Folder, 25 parts):
  - `MovementLane` (80-stud lane, amber marker every 10 studs, x = 20)
  - `FallLedge` (`Ledge` 12 studs high + `Ramp` wedge, z ≈ −55…−84)
  - `DarkRoom` (30 × 12 × 30 roofed room at x = 65, west doorway, two pillars, near-black concrete)
  - `DarkRoom.Terminal` (Model tagged `Interactable`, `DisplayName = "TERMINAL T-01"`; `Body`, `Screen`, `Lamp`; `Screen.PromptAttachment.ProximityPrompt`: E, hold 0, range 8, line of sight).
- Lighting, Baseplate and SpawnLocation untouched. Nothing saved to the cloud, nothing published.

**Decisions**
- Owner approved: local RateLimit instead of fwjelaa modules; touch sprint is a toggle that turns off when movement stops; terminal activation emits machinery noise.
- fwjelaa `Net`/`RateLimit` not adopted (see ARCHITECTURE §5). No dependencies added.
- CharacterService owns both stance and flashlight state (a separate FlashlightService would only hold one remote and one attribute).
- Noise bands sit midway between configured speeds (crouch 6 | 9 | walk 12 | 16 | sprint 20) so network jitter does not flip tiers.
- Unexplained teleports count as High; intentional server teleports must call `NoiseService.Reset` first.
- Flashlights cast no shadows: with this place's lighting, a shadow-casting light at the player's head lit nothing (self-occlusion, checked with probes). Brightness raised from 2.4 to 5. Revisit with M2 lighting.
- Touch buttons are placed relative to the live jump button: CAS discards a `SetPosition` made at bind time, and its frame changes shape with orientation.

**Tests** (Studio MCP playtests unless noted)

| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | First-person movement works | Passed | Camera stays LockFirstPerson; W moves; screenshots taken |
| 2 | Walk/crouch/sprint use configured speeds | Passed | Server `WalkSpeed` 12 / 6 / 20; measured 11.9–12.3, 5.4–6.9, 19.8–20.8 st/s at normal FPS |
| 3 | Stance changes responsive and stable | Passed | Stance attribute follows key presses; camera offset eases to −1.6 and back; no rejections in normal play |
| 4 | Server noise tiers match movement | Passed | Walk → Moderate, sprint → High, crouch → Low, stopped → None; specs for teleport, respawn, jump, long fall, vertical-only and NaN |
| 5 | Invalid stance/noise requests give no advantage | Passed | Client spammed `SetStance("Crouch")` while sprinting at 20: noise stayed High (one Moderate sample at 14.8). 7 malformed stance and 2 malformed flashlight requests rejected. A noise remote does not exist. |
| 6 | Flashlight works; others can see it | Passed (own) / Manual → **Passed** by owner (teammate) | Own light lights the dark room (screenshots `M1_Final_LightOff/On`); teammates' head lights need two clients |
| 7 | Prompt opens and closes its UI | Passed | E opens the panel (prompt hides locally); RUN CYCLE (mouse click) counted Activations and emitted `terminal:Moderate`; E and CLOSE close it |
| 8 | Invalid, distant and spammed interactions rejected | Passed | From the Client: no session → `nosession`; untagged target, string target, bad action, extra arg → rejected; 40× spam → 5 accepted, 35 `rate`; 40 studs away → `reach` and the server closed the panel; walking out of range → watchdog closed it in 0.6 s |
| 9 | Recovery after respawn | Passed | Killed while crouched with the light on: light off at death; new character Walk / light off / WalkSpeed 12 / camera offset 0; controls worked after respawn; open panel closed on death; touch buttons kept their places |
| 10 | Desktop and mobile controls | Passed (desktop, mobile layout) / **Deferred** to MVP (touch sprint toggle) | Device simulator iPhone 17 Pro landscape and iPhone 7 portrait + landscape (after a live rotation): no overlap or off-screen elements, panel text fits, 44 px buttons; tapping panel buttons works. The RUN toggle could not be confirmed through simulated clicks. |
| 11 | Two-player sync | Manual → **Passed** by owner | Steps below |
| 12 | Selene, StyLua, Rojo build | Passed | `selene src tests`: 0/0/0; `stylua --check src tests`: exit 0; `rojo build`: ok |
| 13 | No project runtime errors | Passed | Final console: both boot lines, 20/20 specs, no errors. Only the known `rbxassetid://203785492` warning (M0 known issue) and the expected throttled `[Remote] … rejected` warnings during exploit tests. |
| 14 | M0 functionality intact | Passed | Both bootstraps boot (3 modules each); CameraMode LockFirstPerson; Rojo sync and Studio-owned objects intact |
| — | Unit specs | Passed | `ServerStorage.Tests.Run`: 20 run, 20 passed (RateLimit 7, NoiseService 13), twice |

**Manual verification steps for the owner**
1. *Two players:* Test → Clients and Servers → 2 players. Player 1 walks into the DarkRoom and presses F. Player 2 should see a light on Player 1's head pointing where Player 1 faces (yaw only). Toggle off; it should go dark for Player 2. Kill Player 1 (reset): the light disappears.
2. *Two players, noise:* in the Server window, select each character and watch `Stance`/`NoiseTier` attributes while each player walks, crouches and sprints.
3. *Two players, interaction:* both open the terminal; each RUN CYCLE raises `Activations` for both panels; one walking away closes only their own panel.
4. *Touch sprint toggle:* Device Simulator (any phone) → Play. Hold the thumbstick forward, tap RUN: the readout shows `STANCE Sprint`, `NOISE High`. Release the thumbstick: stance returns to Walk.

**Known issues**
- Studio throttled the playtest to about 6–8 FPS while the window was unfocused, and characters then moved at 8–13 st/s. Noise correctly followed the real movement. Tier checks were done at normal FPS.
- Teammates' flashlights point along the head's yaw only (no pitch replication). Acceptable for M1; revisit if needed.
- Crouch has no animation or collision-height change; teammates do not see a crouch pose. Needs an animation asset (owner's call).
- A Studio-only debug readout (`PlayerGui.NoiseDebug`) shows at bottom left in Studio playtests; it never appears in live servers.
- `screen_capture` during play sometimes shows a drifted camera; the execute_luau harness resets a Scriptable camera. Test artefact only.
- ProximityPrompt `Triggered` from out of range cannot be produced from the client, so that server rejection path is covered only by code review.
- Landing noise is not modelled yet (M5 decides).
- The M0 `rbxassetid://203785492` warning persists (not project-related).

**Dependencies:** none added.

**Next:** see the finalization entry above.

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
