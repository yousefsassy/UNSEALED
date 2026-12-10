# M6 phase log

Per-phase working notes moved out of [CURRENT_MILESTONE](../CURRENT_MILESTONE.md) so it stays short. Contract: [ARCHITECTURE](../ARCHITECTURE.md) §3 "Round lifecycle (M6)". Newest first.

## #049–#050: locked spectator view and private deployment of version 7 (online acceptance deferred in #051)
**Owner retest of the #048 build (2026-12-10; manual, two people, private place `93935497467699`): accepted.** Spectating position, spatial audio, extraction, full debrief, personnel results, assets and reset. **Natural expedition duration is still unmeasured** (goal 5–8 min).

**#049: locked spectator view (owner decision; accepted in #050 on the local evidence; uncommitted).** A spectator sees exactly what the watched agent sees and cannot turn, move or zoom. Design: [ARCHITECTURE](../ARCHITECTURE.md) §3 "Spectating" and §5 "Remote registry" (`SpectatorView`).
- New: `src/server/Services/SpectatorService.luau`, `src/client/SpectatorView.luau`, `src/shared/Config/SpectatorView.luau`. Changed: `src/shared/Spectate.luau`, `src/server/Remote.luau` (optional unreliable remote), `src/server/Main.server.luau`, `RoundController`, `tests/Spectate.spec.luau`.
- Also corrected: the spectator's eye point ignored the agent's crouch (1.6 studs too high).

**Tests (#049, on the final code unless noted)**
- Automated: 140/140 specs Passed (7 new), Selene 0/0, StyLua clean, `rojo build` OK.
- Two real clients, setup through hooks (simulated); the survivor's look was scripted, the spectator's mouse was OS-level relative input.
  - Follow: yaw ±100°, pitch ±35°; error 0.3° RMS, 0.8° at most, 0.2–0.3 s behind (the unfocused survivor window hitched for about 157 ms at a time). No held frame at 60 fps.
  - Lock: about 3,000 px of spectator mouse movement changed nothing. Control: 400 px turned a living player by 160°.
  - Eye point equal to the survivor's own camera within 0.0002 studs, standing and crouched (before the send-timer fix; that code is unchanged).
  - Hearing (Windows left/right meters, not a listening test): a fixed sound was only in the right ear, and only in the left after the survivor turned 180°.
  - Late joiner (Waiting) and dead spectator both locked. Results, wipe and success: 0.000° rotation with the mouse moving; success 0 studs (after a wipe the view sinks with the watched body). Success debrief complete. After each reset: own camera free, no spectate binding, no hidden body part left.
  - Channel: 0 samples while everyone lives, 19.9/s from a focused survivor. Rejected: dead sender, NaN, infinity, out of range, wrong type, missing and extra arguments, old epoch, old and future time; a 200-packet flood was rate-limited (before the send-timer fix; the server code is unchanged).
- Jitter (60 ms), reordering and 5% loss: spec only. Studio's network simulator is a persistent global setting, so it was not used.
- **Untested:** the new view online or judged by eye, two focused 60 fps clients at once, several living targets live, gamepad and touch look input, natural duration. The P5 matrix was not rerun.

**Place:** `places/UNSEALED_M6_WORKING.rbxl` synced through Rojo and saved in #050 (owner-authorised): 408,026 B, SHA-256 `b1a72034e7bc89e848f240c724e433fa94880e220fae1781d47d3dd6b1a247f7` (before: `b0ae8b47…e8349e`). Checked by opening a copy of the saved file: scripts equal the repo, non-code fingerprint unchanged since #048. M6_BEFORE and M5_AFTER unchanged (`6826bb9d…718adf`, read-only).

**Private test deployment (#050; owner-authorised exception for this place only)**
- Destination: place `93935497467699`, universe `10783181175` ("test"), PRIVATE before and after. Cloud save, not published; no permission change.
- Before: version 6, exactly the #048 build (`2427:3fc42589`), no collaborator edits and no other editor present. After: **version 7** (2026-12-10 11:15 UTC). Rollback: version 6 in the version history.
- Build identity: 61 scripts, combined content checksum `2562:efef5245`, equal in the repo, M6_WORKING and the deployed place (HEAD `d4c9eb3` plus uncommitted #040–#049 work).
- Stored version read back: the version list shows 7, and the place reopened after about 3 minutes closed reported `PlaceVersion` 7 with the same scripts and non-code fingerprint, without Rojo's session lock.
- **Retest through Team Test only.** The version list marks version 4 (#043 code) as the published one, so the Play button is expected to start that old build (not tried).
- Not run: a Team Test of version 7; asset loading was not rechecked (no asset change since #048).

## #047–#048: owner playtest findings, correction and private deployment (retest accepted in #049)
**Place:** `places/UNSEALED_M6_WORKING.rbxl` synced through Rojo and saved in #048 (owner-authorised): 404,083 B, SHA-256 `b0ae8b47d32523abc7e8f79fca927211e4fe7a9ea2a17af4db225e02c1e8349e` (before: `cf3edeb7…b8bc62`). Non-code content unchanged. M6_BEFORE and M5_AFTER unchanged (`6826bb9d…718adf`, read-only).

**Private test deployment (#048; owner-authorised exception for this place only)**
- Destination: place `93935497467699`, universe `10783181175` ("test"), PRIVATE before and after. Cloud save, not published; no permission change.
- Before: version 4, #043 code (`2292:bf4ff9d9`), no collaborator edits. After: **version 6**. Roll back through the version history.
- Build identity: 58 scripts, combined content checksum `2427:3fc42589`, equal in the repo, M6_WORKING and the deployed place (HEAD `d4c9eb3` plus uncommitted #040–#047 work).
- Assets: every referenced mesh, texture, sound and animation loaded in Studio on the owner's account. The second player's access was not tested.
- Checked in the live Team Create session, also after reopening Studio. That session still reports `PlaceVersion` 4, so the stored version 6 was not read back on its own. An empty `__Rojo_SessionLock` (not archivable, so not saved) remains in the session.
- Not run: a Team Test of the deployed build.

**Owner playtest (#047; manual, two people, Team Test, collaborative place `93935497467699`).** Gameplay worked. Three reports: no debrief after a successful extraction, the dead player did not spectate, and the dead player's audio was spatially wrong.

**Confirmed cause: the playtest ran the #043 code.** The place was created by uploading `M6_WORKING.rbxl` with Rojo not running (Studio log, 22:36–22:37), so it got the scripts stored in the file at its last save. All 54 scripts are identical to that file. `Shared/Debrief` and `Shared/Spectate` are absent and 10 other files are older than the repo.
- Debrief: #043 publishes no `Results` record and shows a one-line outcome card (reproduced, one client).
- Spectating: it did not exist before #044, so the camera stayed on the corpse (code reading).
- Audio: project Sounds are heard from `CurrentCamera`, so the dead player heard from the corpse (code reading).

**Correction (uncommitted):** one defect found in the current code. When Results began, a spectator's camera, and so their hearing, cut back to their own corpse during the 2 s fade. `RoundController` now returns the camera only to a living own body. No other change was needed. No spec was added: the cause is the uploaded build, and the fix is a camera hand-back that a pure spec cannot reach. The safeguard is the upload check in [places/README](../../places/README.md).

**Tests (#047)**
- Automated, on the final code: 133/133 specs Passed, Selene 0/0, StyLua clean, `rojo build` OK.
- Two real clients, setup through hooks (simulated). Audio levels are the Windows per-process left/right meters, not a listening test.
  - Spectating starts 1.8 s after death. The camera stays within 1 stud of the walking survivor's head, up to 140 studs from the corpse.
  - Listener beside the corpse: silent for the spectator. Beside the survivor: audible. On the right, R is about 18 times L; after turning the camera the ratio flips.
  - The survivor's footsteps play for the spectator. In a real Listener attack the target got Warning and Telegraph; the spectator got neither, and heard each windup once, positionally.
  - Success debrief complete on both clients, and after a wipe the failure debrief; each visible for about 10 s of the 12 s Results.
  - Record forced 5 s late on one client and before the phase on the other: both show the full debrief, never early.
  - After the fix the spectator's view moves 0 studs during Results. Resets restore camera, audio groups and cover on both clients.
  - Streaming focus: nil while Alive or Dead (target loss does not touch it), the lift while Pending, nil again on spawn.
- Not retested on the last edit: the attack and left/right measurements (that code is unchanged).
- **Untested:** the current build in the collaborative environment, a listening check by ear, natural duration on the current build, same-user rejoin, 3–4 clients, gamepad, touch.

**Owner checks (Team Test in the private place, version 6 or later)**
1. Two players, one full expedition on foot: both see the debrief. Note its duration (goal 5–8 min).
2. Headphones, one player dies: the view moves to the survivor; their footsteps and the Listener sound near the survivor, not the corpse; turning the view moves the Listener between ears; no doubled sounds.
3. Review the debrief, preparation card and spectator countdown.
4. Decide on a Windows pagefile before heavier multi-client tests (see #046 in the archive).

## #046: P5 integration, security and acceptance tests
**Corrections (#046, uncommitted)**
- Presentation (`RoundController`): tinted outcome block; secondary text 4.92 → 7.66:1, red text 3.97 → 5.69:1; larger, wrapping preparation card; wrapping banner and hint; spectators see `LIFT DEPARTING IN n`.
- `VaultService`: no artifact drop after `Halt` until `Reset`. A dropped artifact's prompt no longer needs the engine's line of sight (the carrier's body hid it); `InteractionService.CanReach` now always checks sight on the server.
- `RoundService`: `accepted` is a strong table; `ReplicationFocus` on the lift while Waiting or Pending.
- `RoundController.look()`: sets CameraType Custom and the subject. Before it, a real late joiner's camera stayed Fixed at the origin, in later expeditions too.

**Security review:** 4 Medium defects found and fixed (drop after Results, hidden Take prompt, late joiner streams nothing, late joiner's camera stuck), 1 Low hardened (weak keys). No defect found, by code reading, in prompt and remote gating, the extraction commit, stale-work guards, the snapshot's contents or the Studio gating of hooks. No Critical or High.

**Tests (#046)**
- Automated, on the final code: 133/133 specs Passed, Selene 0/0, StyLua clean, `rojo build` OK.
- Solo (real client, injected keys, teleported traversal): full successful expedition through the real panel, breaker, vault, Take and lever prompts, 157 s; the puzzle used the known solution. Results: injected W, Shift and Space moved 0 studs; movement, camera, audio and cover restored after the reset. Drop after Results refused (simulated setup).
- Two clients, one server, three expeditions in a row (real networked; injected keys, teleported traversal):
  1. Countdown cancelled by walking out, then both extracted. Success, 131 s.
  2. Planned as the recovery run: the Listener killed the carrier, the body hid the Take prompt, then the survivor was killed too. Failed, 140 s, 12 s Results, automatic restart.
  3. Hook setup and a simulated carrier death; the survivor recovered the artifact (real prompt) and extracted (real lever). Success, 97 s.
- Spectator countdown and an isolated 4 s no-target blackout (target removed on one client): Passed.
- Regression on the fixes: late join mid-expedition watches Player1 in first person, then plays the next expedition with a working camera and movement; the Take prompt shows with a limb in the way and the recovery went through; a Take through a temporary wall was refused (`reach`); the failure debrief and the wrapped cancellation line fit at 392 px.
- Not rerun after the last fixes: the full solo and three-expedition runs.
- **Untested:** natural duration, human E-holds, same-user rejoin, 3–4 clients, gamepad, touch.

## #045: P4 expedition presentation (accepted in #046)
**P4 expedition presentation (#045, implemented, uncommitted).** Client presentation observes replicated state only; the server change is limited to the Results entry.
- Server: one `enterResults` path for both outcomes publishes the frozen snapshot as Workspace `Results` (JSON; no new field), calls `VaultService.Halt()` (new: stops the opening timeline and light tweens, so no reveal, noise or loot attribute during Results) and anchors every living character's root (server-set; the reset removes the characters). Reset clears `Results`.
- `Shared/Debrief` (pure, spec-tested) formats the record: serial, outcome, duration mm:ss, artifact and class and carrier (Success only), personnel recovered, per-agent EXTRACTED / KIA / DISCONNECTED / NOT DEPLOYED.
- `RoundController`: fading cover; preparation card (expedition number, agents assigned n/4, deployment T-n); deployment line for 4 s at the start; lift countdown in amber; signal-lost cut (1.5 s, opaque at once) before the spectator view; Results: 2 s fade, then the dossier revealed line by line (0.2 s), next-expedition countdown, all inside the 12 s Results; freight-lift lights to sodium amber while departing and through a successful Results, restored on cancel and reset; responsive widths (dossier, banner, hint).
- `AudioBus.Isolate`: every project SoundGroup fades to 0 over the 2 s fade and back over 1.5 s when Results ends; combined with the creature duck so neither undoes the other. `Config/ListenerAudio.Isolate`.

**Files changed in #045:** `src/server/Services/RoundService.luau`, `src/server/Services/VaultService.luau`, `src/client/Controllers/RoundController.luau`, `src/client/AudioBus.luau`, `src/shared/Config/ListenerAudio.luau`, new `src/shared/Debrief.luau`, new `tests/Debrief.spec.luau`. Docs: this file, ARCHITECTURE, DECISIONS, ROADMAP, `archive/M6_PHASE_LOG.md` (the #044 record moved there).

**Tests (#045)**
- Automated: 133/133 specs Passed (5 new, `Debrief.spec`; solo Play server on the final build; server code unchanged after the first 133/133 run). Selene 0/0, StyLua clean, `rojo build` OK (re-run after the last edit).
- Solo, real client; setup through the `VaultTest`/`RoundTest` hooks and server `Health = 0`, so simulated: success debrief (artifact, class, carrier, 1/1, EXTRACTED); failure debrief (NOT RECOVERED, 0/1, KIA); preparation card; deployment line; lift countdown banner and amber cage lighting; cancellation banner with the original lighting back (cyan shaft, red beacons, work lamp 2.20) within 1.2 s; success → reset: lights restored, audio 1/1/1, cover clear, dossier removed, root unanchored, WalkSpeed 12, own camera Custom, mouse LockCenter, nothing bound; seven expeditions in a row across two Play sessions with no project error.
- Results isolation (solo, simulated): vault triggered, agent killed 4 s into the 11 s opening → Results Failed: timeline stopped, 0 tweens, still Opening 12 s later, no `Artifact` attribute, no artifact model, no cargo in the record. During a success Results the survivor's root was anchored (0 studs moved in 3.2 s; no input was injected).
- Two clients (real networked; Clients and Servers, Level01, restored to Automatic): P1 killed → SIGNAL LOST card opaque at once for 1.5 s (camera still on the own body behind it) → P2's view faded in over 1.2 s with the observing banner. P2 killed while P1 spectated → bindings removed at once, audio 0.81 → 0 over ~2 s, dossier at 2 s. P2 KIA + P1 extracted → two-agent success debrief (carrier P1, 1/2, P2 KIA in red) on a ~392 px wide client window, values wrapping; P1 anchored. After that reset, on both clients: own camera, Custom, LockCenter, cover clear, no dossier, audio 1, unanchored, lights original; P2 showed "EXPEDITION 0002 — AGENTS DEPLOYED" at the start.
- Found and fixed during testing: lift lights stayed amber after a cancel (weak-keyed originals lost when an Instance proxy was collected; now a strong table pruned of removed instances); the hidden dossier outlived Results (now removed when the record clears); fixed-width dossier/banner overflowed narrow windows.
- Not run: a survivor actually pressing movement keys during Results (anchoring verified, no input injected); a spectator who sees the lift countdown (spectators get no lift line); the no-target blackout on a real client with its full duration (it lasts one tick before Results with two clients); 3–4 clients (not authorised); gamepad and touch (**Untested**). One 2-client session lost Player2 (died during the vault opening, then disconnected; cause unknown, like the #043 client drop).

**Screenshots for owner review** (Studio captures, this session): preparation card, deployment line, lift departing (amber cage), departure cancelled (original lighting), success debrief, failure debrief, two-agent success debrief on a narrow client.

## #044: results record check and P3 spectating (accepted in #045)
**#044 results record check.** Rarity comes from the catalog `Rarity`; success is `outcome = Success` + `cargo` + `Extracted` agents; the carrier is a `userId`; status and connection are independent (Leave never touches Dead/Failed/Extracted); the snapshot is frozen when it is taken. No code change was needed; 1 spec added.

**P3 spectating.** Client only, no remote. New `src/shared/Spectate.luau` (pure: `Active`, `Pick`) and `tests/Spectate.spec.luau`. `RoundController`: Dead or Waiting in Expedition → `CameraSubject` = a living participant's Humanoid; Q/E, L1/R1, touch `<` `>` (PreferredInput Touch), bound only while spectating; per-frame loss check with move-on; blackout "NO AGENT SIGNAL" when nobody can be watched; banner "SIGNAL LOST — OBSERVING <NAME>" (or AWAITING NEXT EXPEDITION — …) and an input hint. Ending unbinds and returns the camera to the own body; the engine re-points it at each spawn.

**Files changed in #044:** `src/client/Controllers/RoundController.luau`, new `src/shared/Spectate.luau`, new `tests/Spectate.spec.luau`, `tests/Expedition.spec.luau` (1 spec). Docs: this file, ARCHITECTURE, DECISIONS, ROADMAP, new `docs/archive/M6_PHASE_LOG.md` (the #043 record moved out of this file).

**Tests (#044)**
- Automated: 128/128 specs Passed (6 new; solo Play server, on the final client code's build). Selene 0/0, StyLua clean, `rojo build` OK (re-run after the last edit).
- Solo, real client (deaths through a server `Health = 0`, so the setup is simulated): death → Failed results card, no errors; three expeditions in a row (two deaths, one hook reset) each returned to Custom first person on the new character, bindings removed, mouse locked (recorder thread, no tool interference).
- Two clients (real networked; Clients and Servers, Level01; quality restored to Automatic). All Passed:
  - P1 killed → P1 observes P2: subject P2's Humanoid, camera 0.63 studs from P2's head, all 17 of P2's parts and the accessory hidden locally, own body visible again, mouse LockCenter, banner and hint shown; screen capture shows the vault from P2's eyes with no body parts in view.
  - P2 moved (server pivot) into the VaultChamber, 198 studs from P1's body: the camera followed; P1's client had 121/121 facility parts near P2 (same as the server). No ReplicationFocus.
  - Synthetic Q/E/E (`user_keyboard_input`) with one target: stays on P2, no errors.
  - P2 killed → Failed results; spectating ended (bindings removed). After the reset, on both clients: own camera, own head hidden, the other player's head visible, nothing bound.
  - Mid-expedition Waiting: P2's spawn delayed past the deadline (`RoundTestLoadDelay` 12) → P2 Failed → Waiting, characterless → P2 observes P1 (first person, bound, mouse locked); the discarded late spawn didn't disturb it; the characterless client had 92/92 parts near P1 and 546/546 facility descendants.
  - Target disconnect: P1 (target) kicked while P2 (Waiting) watched → Abandoned → reset → P2 spawned with its own camera. The momentary no-target blackout was not captured (the round ends in the same tick with two clients).
  - No project errors. P2's Studio client had CoreGui load failures (CreatorType enum, TopBar), which also caused its existing "could not disable the reset-character button" warning; not project code.
- Findings: the engine ignores `CameraSubject = nil` (code no longer sets nil). The MCP `execute_luau` tool reverts the camera type after a long Client call that spans a spawn, which left the camera Fixed in my checks; it is a test artifact, recorded in ARCHITECTURE §8. In the first two-client session the test server process vanished after a long server call (ROADMAP limitation).
- Not run: switching among several living targets live (needs 3+ clients; spec only, M7), gamepad and touch (**Untested**), the momentary no-target blackout on a real client, a dead spectator who disconnects (spec only), 3–4 clients (not authorised).

## #043: P1 corrections and P2 freight-lift extraction (accepted in #044)
**P1 corrections**
- One reset per expedition: Idle holds the expedition the last reset prepared; the first arrival opens admission (`Idle → Preparing`, action `Admit`), so first join logs one seed.
- A player leaving while admission is open is withdrawn (`Expedition.Withdraw`), freeing the slot. After admission, the roster stays closed.
- `InteractionService.CanReach` returns a reason: `inactive` (not an acting agent) or `reach`. It is used in the Interaction log, the remote rejection and the Vault/Task `LastRejection`.

**P2 freight-lift extraction**
- `RoundService`: the lever handler (rate, CanReach, countdown/rearm, reconcile, eligibility), tick `Cancel` and `Extract`, `setLift` replication, the `RoundTest "Lever"` hook. `Expedition`: `Eligibility`, `Withdraw`, `Extracted` status, `Success` outcome with `cargo`. `VaultService`: `GetState`, `Secure` (no drop after extraction). `Config/Round`: `DepartureTime` 5, `RearmTime` 3, `LeverSlack` 2, `LeverRate` 3/1. `RoundController`: the lift line and the success card.
- Results snapshot fields: `epoch`, `outcome`, `duration`, `cargo {id, name, rarity, carrier}`, `agents {userId, name, status, connected}` (approved in #044).
- Place: `places/UNSEALED_M6_WORKING.rbxl` saved once (owner-authorised): 393,984 B, SHA-256 `cf3edeb7…b8bc62`. It adds the `LiftLever` prompt (`places/recovery/M6_LiftLever_Patch.luau`) and stores `CharacterAutoLoads = false`; decoded after the save, with no runtime attributes or test objects.

**Files changed:** `src/server/Expedition.luau`, `src/server/Services/RoundService.luau`, `…/InteractionService.luau`, `…/VaultService.luau`, `…/TaskService.luau`, `src/shared/Config/Round.luau`, `src/client/Controllers/RoundController.luau`, `tests/Expedition.spec.luau`; new `places/recovery/M6_LiftLever_Patch.luau`. Docs: CURRENT_MILESTONE, ARCHITECTURE, DECISIONS, ROADMAP, `places/README.md`.

**Tests**
- Automated: 122/122 specs Passed (7 new; solo Play server). Selene 0/0, StyLua clean, `rojo build` OK.
- Solo, real client; the lever was pulled through the `RoundTest` hook, so the setup is simulated:
  - First join: one seed and one reset (Idle → admission).
  - Refusals: `sealed`, `cargo` (not taken), `cargo` (dropped), `aboard` (carrier outside the rail), `reach` (far away).
  - Five pulls in one frame: one countdown, 4 refused.
  - Leaving the cage cancels the countdown (`aboard`); pulling while rearming is refused; the re-pull works.
  - Success after 5.3 s: Success snapshot, vault `Secured`. In Results the lever is `inactive`, and the carrier's death does not drop the artifact or change `Extracted`.
  - The client card read "EXTRACTION COMPLETE — RECOVERED: …", and the automatic reset followed.
  - A reset during the countdown left no stale finalization over 6 s. The carrier's death during a countdown (solo) gave Failed, and the countdown was cleared.
  - The engine prompt shows from 5–8 studs inside the cage and is hidden at 4.3 (control box).
  - Flashlight: F alive sent 1 request; F twice while dead sent none.
  - Caption token: an old timer never hid a newer caption, and a new expedition hid it at once.
- Two clients (real networked; Clients and Servers, Level01; quality restored to Automatic). All Passed:
  - Player1's client dropped by itself mid-countdown while carrying: artifact dropped, `cargo` cancel, P1 Left. P2 recovered the artifact and extracted (Left does not block).
  - New session: one seed on first join. Teammate outside gives `aboard`. Six pulls from both players in one frame: one countdown.
  - Cancel and rearm, then reactivation. The carrier was killed mid-countdown (`cargo` cancel); P2 recovered the artifact and extracted with P1 Dead (Dead does not block).
  - Both clients showed the countdown, the cancel reason, the countdown again and the success card, about 0.2 s behind the server.
  - Living non-participant (a Studio `LoadCharacter` foreign body; roster Dead): vault door, Take and lever all refused `inactive`, and P1 could still act. The Listener ignored its High noise (stimuli 0) but heard the same noise from P1 (Listening). Its `Interaction` remote was rejected (`nosession`).
  - P2 kicked during a 20 s admission: no roster entry left, admission closed with 1 agent.
  - No script errors. Server memory 1.65–1.77 GB.
- Manual (owner, accepted in #044): the physical E-hold on the lever: countdown, cancel on leaving the cage, rearm, success and new expedition.
- Not run: rejoin and late join mid-expedition, 3–4 clients (not authorised), the full integrated loop (P5).
