# places/ — Studio place checkpoints

Git protects code only. Geometry, lighting, room templates, entity models and other Studio-owned objects live in the
place, so they are protected by `.rbxl` checkpoints stored here (git-ignored: binary and large).

**Dev place:** "roblox game", placeId `123215732655467`, universeId `10782099944` (cloud place, never published by Claude).

## How to take a checkpoint
1. Stop any playtest. In Studio: **File → Download a Copy…** (keeps Studio attached to the cloud place).
   If that menu item is missing, use **File → Save to File As…**, then re-open the cloud place from Home/Recent and
   confirm the title still shows the cloud place, not the local file.
2. Save as `places/UNSEALED_<milestone>_<BEFORE|AFTER>.rbxl`.
3. Record it in the table below with the git commit it pairs with (`git rev-parse --short HEAD`, or "uncommitted").
4. Secondary safety net: Roblox keeps cloud version history for every save (Creator Dashboard → place → Version History).

**Rule:** every milestone takes a BEFORE checkpoint before its first Studio change, and an AFTER checkpoint once its
acceptance tests pass. A git commit plus its AFTER `.rbxl` together restore the full project state.
Copy `places/` to a second drive or cloud folder now and then; it's not in git.

## Checkpoints
| File | Milestone | Git commit | Date | Notes |
|---|---|---|---|---|
| UNSEALED_M0_BEFORE.rbxl | M0 | none (pre-repo) | 2026-12-07 | Original empty baseplate, before any Rojo sync (88,265 B) |
| UNSEALED_M0_AFTER.rbxl | M0 | initial commit (pending approval) | 2026-12-07 | After the Rojo sync and verification, taken with Rojo disconnected (92,255 B) |
| UNSEALED_M1_BEFORE.rbxl | M1 | 5c27cfa | 2026-12-07 | Before any M1 change; taken by the owner, Rojo connected (92,255 B, valid header) |
| UNSEALED_M1_AFTER.rbxl | M1 | M1 commit | 2026-12-07 | After M1, taken by the owner (113,605 B, valid header): M1 scripts + `Workspace.M1TestArea`. Taken with Rojo connected, so it may contain `ServerStorage.__Rojo_SessionLock`; delete it if present after restoring. |
