# #075A test recipe: spectator camera repair

Closed: accepted by the owner as built (2026-12-20). Results: [DEVLOG](DEVLOG.md) #075A. State: [CURRENT_MILESTONE](CURRENT_MILESTONE.md). This file keeps only the recipe for repeating the tests.

## Test recipe and traps
- **A/B without changing code:** on the client, set `ReplicatedStorage.CameraOccluders.Parent = nil` for the old behaviour and back for the repair. A `WorldModel` outside the DataModel answers no casts.
- **Solo harness:** clone the player's character on the server as a body, walk it with `Humanoid:MoveTo`, send angles with `Remotes.SpectatorView:FireClient(player, fakeId, epoch, serverTime, yaw, pitch)`. On the client, `require` SpectatorView in `execute_luau` (its own module copy, so a second mirror appears), call `Start()` and `Watch(humanoid, fakeId)`, and set `CameraSubject` every frame just before the camera step.
- **Clip metric:** a 0.204-radius ball and `GetPartsInPart` in a separate mirror. `GetPartBoundsInRadius` overcounts cylinders.
- **Rojo beside the owner's Studio:** serve on port 34999 and set the plugin's port TextBox by script, so the other plugin does not react.
- **Focus:** an unfocused Studio runs at 6 FPS. Minimising and restoring the window before `SetForegroundWindow` worked when a plain call was refused. Only do it when the PC is idle.
- **Dead end:** `RobloxStudioBeta -task StartServer -localPlaceFile` failed to open the place. `%LOCALAPPDATA%/Roblox/server.rbxl` is shared with the owner's Studio; do not overwrite it.
- **Two clients:** give the agent its walk and view from its own client (`Humanoid:Move` after the Input step, `Camera.CFrame` after the Camera step), focus the spectator's window, and record there. The unfocused agent runs at 6 FPS.
- **Deterministic A/B:** record root position, yaw and pitch, then replay them through both rules. Use the real jump height (7.5 studs): a 6.4 stud jump misses the ceiling beams and hid a real clip.
- **Close the copy without a dialog:** `save_place` on the disposable copy, then `close_place`.
