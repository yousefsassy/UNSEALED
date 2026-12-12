# places/ — Studio place checkpoints

Git protects code only. Geometry, lighting, room templates, entity models and other Studio-owned objects live in the
place, so they are protected by `.rbxl` checkpoints stored here (git-ignored: binary and large).

**Working environment (owner, 2026-12-09):** local `.rbxl` files (PlaceId 0), one `UNSEALED_<milestone>_WORKING.rbxl` per milestone copied from the previous AFTER. The old cloud dev place ("roblox game", placeId `123215732655467`, universeId `10782099944`) is **outdated**: do not use it, publish to it or cloud-save. The "Download a Copy" steps below date from M0–M2, when that cloud place was in use.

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

## Before uploading a test build (owner-authorised only)
A `.rbxl` holds the scripts from its last save, not the repo's. A playtest place uploaded from `UNSEALED_M6_WORKING.rbxl` while it held the #043 code ran without the debrief and spectating (#047). The file was last synced and saved in #050; check it again after later code changes.
1. Work on a copy of the WORKING file. Run `rojo serve`, connect the plugin and accept the changes.
2. Check that `ReplicatedStorage.Shared` has `Debrief` and `Spectate`, and that reconnecting Rojo shows no pending changes. Then disconnect.
3. Upload that copy. Never connect Rojo to a collaborative place by accident: the plugin there looks for the default port.

## Checkpoints
| File | Milestone | Git commit | Date | Notes |
|---|---|---|---|---|
| UNSEALED_M0_BEFORE.rbxl | M0 | none (pre-repo) | 2026-12-07 | Original empty baseplate, before any Rojo sync (88,265 B) |
| UNSEALED_M0_AFTER.rbxl | M0 | initial commit (pending approval) | 2026-12-07 | After the Rojo sync and verification, taken with Rojo disconnected (92,255 B) |
| UNSEALED_M1_BEFORE.rbxl | M1 | 5c27cfa | 2026-12-07 | Before any M1 change; taken by the owner, Rojo connected (92,255 B, valid header) |
| UNSEALED_M1_AFTER.rbxl | M1 | M1 commit | 2026-12-07 | After M1, taken by the owner (113,605 B, valid header): M1 scripts + `Workspace.M1TestArea`. Taken with Rojo connected, so it may contain `ServerStorage.__Rojo_SessionLock`; delete it if present after restoring. |
| UNSEALED_M2_BEFORE.rbxl | M2 | 3d55061 | 2026-12-07 | Before any M2 change; taken by the owner (113,605 B, valid header, same size as M1_AFTER): `M1TestArea`, SpawnLocation at origin, pre-M2 Lighting |
| UNSEALED_M2_AFTER.rbxl | M2 | M2 commit | 2026-12-07 | After M2; taken by the owner (129,444 B, valid header, 604 instances): `Workspace.Facility` (6 rooms, markers, SecurityTerminal), M2 Lighting baseline with `Grade`, no `M1TestArea` |
| UNSEALED_M2_AFTER_FIXED.rbxl | M2 | M2 commit | 2026-12-07 | **Canonical M2 checkpoint.** `UNSEALED_M2_AFTER` plus the antechamber west-door jamb bevel (130,683 B, valid header, 610 instances; only content change: +1 WedgePart `WallWest_2_JambBevel`, `WallWest_2` shortened 2 studs). Saved with Save to File As; the original AFTER file is unchanged |
| UNSEALED_M3_BEFORE.rbxl | M3 | e7dcba4 | 2026-12-07 | Byte copy of `UNSEALED_M2_AFTER_FIXED.rbxl` (130,683 B, SHA-256 `fffdebae…7cdf05c68`), made before any M3 change. **Read-only** file attribute, like the canonical M2 file |
| UNSEALED_M3_WORKING.rbxl | M3 | uncommitted | 2026-12-08 | The editable M3 file (local, PlaceId 0). Saved with Ctrl+S during M3. Later milestones copy AFTER instead of reusing this file |
| UNSEALED_M3_AFTER.rbxl | M3 | M3 commit | 2026-12-08 | **Canonical M3 checkpoint.** Copy of WORKING after all M3 tests (141,471 B, SHA-256 `a165335b93ccf4a4bf75a7911565189c010cc8f7d0a4a3d3cc90f7bae06a4180`, read-only). Adds the junction box prompt, renamed panel lamps and `MainBreaker` (Facility 507 instances / 393 parts / 23 lights). No runtime attributes saved |
| UNSEALED_M4_BEFORE.rbxl | M4 | e5b385a | 2026-12-08 | Byte copy of `UNSEALED_M3_AFTER.rbxl` (141,471 B, SHA-256 `a165335b…4180`), read-only |
| UNSEALED_M4_WORKING.rbxl | M4 | M4 commit | 2026-12-08 | The editable M4 file (local, PlaceId 0). Do not reuse; copy AFTER instead |
| UNSEALED_M4_AFTER.rbxl | M4 | M4 commit | 2026-12-08 | **Canonical M4 checkpoint.** Byte copy of WORKING (224,322 B, SHA-256 `1075de6bc7a0e4ada2d82b55d63f526dbdef8bad60863bcc4d5c5c0e2113fabe`, read-only; 769 instances; all chunks decompress). Vault objects, 6 artifact templates (18 mesh ids), 5 primitive fallbacks. No runtime attributes, no Rojo lock |
| UNSEALED_M5_BEFORE.rbxl | M5 | d480a90 | 2026-12-08 | Byte copy of `UNSEALED_M4_AFTER.rbxl` (224,322 B, SHA-256 `1075de6b…fabe`), read-only |
| UNSEALED_M5_WORKING.rbxl | M5 | M5 commit | 2026-12-09 | The editable M5 file (local, PlaceId 0). Final save in #036: 379,143 B, SHA-256 `6826bb9d…718adf`. Do not reuse; copy AFTER instead |
| UNSEALED_M5_AFTER.rbxl | M5 | M5 commit | 2026-12-09 | **Canonical M5 checkpoint.** Byte copy of M5_WORKING, owner-authorised (379,143 B, SHA-256 `6826bb9d35e0d88f95843abd4444f8a2d0a184dc9286f1ac50acc0c0fd718adf`, read-only). Adds `ServerStorage.Entities.Listener` (mesh rig), `EntityFallbacks.Listener`, `ColumnNavVolume`. Verified byte-identical at creation. Git ignores `*.rbxl`; not force-added |
| UNSEALED_M6_BEFORE.rbxl | M6 | d4c9eb3 | 2026-12-09 | Byte copy of `UNSEALED_M5_AFTER.rbxl` (379,143 B, SHA-256 `6826bb9d…718adf`), read-only. Re-verified unchanged in #043 |
| UNSEALED_M6_WORKING.rbxl | M6 | M6 implementation commit (#051) | 2026-12-10 | **Frozen provisional M6 candidate; read-only since #054 (no M6_AFTER, M6 not accepted).** The editable M6 file (local, PlaceId 0). First save in #043 (owner-authorised): 393,984 B, SHA-256 `cf3edeb7ba3abf022a05b5158c6bc6070af5025c73c15f2622fde38395b8bc62`. Adds the `LiftLever` prompt; stores `Players.CharacterAutoLoads = false`. Decoded after the save: prompt present, no runtime attributes or test objects. Second save in #048 (owner-authorised, Rojo code sync only): 404,083 B, SHA-256 `b0ae8b47d32523abc7e8f79fca927211e4fe7a9ea2a17af4db225e02c1e8349e`. Third save in #050 (owner-authorised, Rojo code sync only, adds #049): 408,026 B, SHA-256 `b1a72034e7bc89e848f240c724e433fa94880e220fae1781d47d3dd6b1a247f7`; hash re-verified in #051 |
| UNSEALED_M7_BEFORE.rbxl | M7 | f592f6c | 2026-12-10 | Byte copy of `UNSEALED_M6_WORKING.rbxl` (408,026 B, SHA-256 `b1a72034…a247f7`), read-only. Created in #054 under the owner's provisional M7 baseline authorisation (M6 not accepted) |
| UNSEALED_M6_REPAIR_WORKING.rbxl | M6 repair (provisional) | bc6ab50 | 2026-12-10 | **Provisional repaired-M6 candidate for future M6 acceptance tests; not accepted; read-only since #058.** 408,231 B, SHA-256 `a6a6fee13251ccfdd1ae685227522617cc5018968c5ac71cb6a6deebd9b8b020`; 61 scripts, identity `2562:08865266`. Original frozen M6 (`UNSEALED_M6_WORKING.rbxl`, `b1a72034…a247f7`, `2562:efef5245`) is unchanged and read-only. Stale `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` (dead Studio PID) left in place. Branch `fix/m6-movement-audio-lifecycle` and worktree `C:/Projects/UNSEALED_m6_repair` retained until cleanup is authorised. No M6_AFTER. |
| UNSEALED_M6_REPAIR2_WORKING.rbxl | M6 repair 2 (provisional) | 2c2dadb | 2026-12-12 | **Second repaired-M6 candidate (#060): movement audio (bc6ab50) + teammate flashlight (2c2dadb) connection repairs; not accepted.** Copied from M6_REPAIR_WORKING, only the `fix/m6-flashlight-lifecycle` worktree synced. 408,337 B, SHA-256 `f21ee19dab3a47ad1f86b377cba5b2c624bfdce82eb720ac51d497ab7ebd0538`; 61 scripts, identity `2562:03d15212` (verified after reopening without Rojo). **Accepted by the planning director as the provisional M6 acceptance candidate and set read-only (#061); supersedes earlier M6 candidates for acceptance testing; M6 not formally accepted.** M6_REPAIR_WORKING (`a6a6fee1…`) unchanged. No M6_AFTER. |
| UNSEALED_M7_WORKING.rbxl | M7 | f592f6c | 2026-12-10 | Editable M7 file (local, PlaceId 0), byte copy of M6_WORKING at creation (hash as above). Embedded scripts verified 61/61 equal to `src/` and `tests/` (length:adler32 per script). #054 ran Play and multiplayer tests from it with no save; hash re-verified unchanged afterwards | **Updated #058 (owner-authorised, Rojo code sync + one save):** 409,537 B, SHA-256 `a4f26cc32abf61b1055b195ddedb341ecf8b9d62e61afbbf5535f71d8a4ea0e3`; 62 embedded scripts; repo identity `2606:4b206165` (main at the M7 reconciliation commit, includes the M6 repair as `e7d6b04`); no Rojo lock, no hook or probe objects. Synced via local `rojo serve --port 34872` with the Studio title showing this path; Rojo disconnected before the save. **Updated #059 (owner-authorised third-person spectator, Rojo code sync + one save):** 411,829 B, SHA-256 `f87c3d076f35a228662b81ad75a0ca97a1974ef1e48723d134f1f24804cf0ef3`; 62 embedded scripts; identity `2607:9c3a6157` (uncommitted working tree on main 3c97738); synced via `rojo serve` port 34872, Rojo disconnected and graphics quality restored before the save; no Rojo lock, probe or hook objects. **Updated #061 (flashlight repair `257317d`, Rojo code sync + one save):** 411,961 B, SHA-256 `122f6128e3d10efb43945d42d85b7ac07a5a261f0ecc25bbd436cbe8d8e9daef`; 62 scripts, identity `2607:88c16103` (verified after reopening without Rojo); no probe objects. **Updated #062 (Listener cue captions and visual twin, uncommitted working tree on main `a7a2770`; Rojo code sync + one save):** 414,960 B, SHA-256 `fbf6b146a2a13c94e4589603e6d0f2b00da0ec79b8f374b8505351afa3b2a31d`; 63 scripts, identity `2648:5d6b6ff7` (checked in Studio after Rojo was disconnected, before the save); no probe objects or Rojo lock; graphics quality Automatic, IncomingReplicationLag 0. **Updated #063 (caption placement fix, owner approved; Rojo code sync + one save):** 415,081 B, SHA-256 `49e7d7d8aa189ac97260c8d4a482dc6c51be6b5739f95df65075c0af1e32dc88`; 63 scripts, identity `2648:0a806faf`; no probe objects or Rojo lock.

**Canonical checkpoint (owner, 2026-12-09):** `UNSEALED_M5_AFTER.rbxl` is the base for all further development. M6 starts by copying it to `UNSEALED_M6_BEFORE.rbxl` (read-only) and `UNSEALED_M6_WORKING.rbxl`, then opens the WORKING copy. Never save over it or any earlier checkpoint.

**Previous canonical checkpoint (owner, 2026-12-08):** `UNSEALED_M4_AFTER.rbxl` was the base for M5. M5 started by copying it to `UNSEALED_M5_BEFORE.rbxl` (read-only) and `UNSEALED_M5_WORKING.rbxl`. Both stay read-only / unchanged.

**Previous canonical checkpoint (owner, 2026-12-08):** `UNSEALED_M3_AFTER.rbxl` was the base for M4. M4 started by copying it to `UNSEALED_M4_BEFORE.rbxl` (read-only) and `UNSEALED_M4_WORKING.rbxl`, then opened the WORKING copy. Every earlier checkpoint stays as it is, and `UNSEALED_M2_AFTER_FIXED.rbxl` and `UNSEALED_M3_BEFORE.rbxl` stay read-only.

**Previous canonical checkpoint (owner, 2026-12-07):** `UNSEALED_M2_AFTER_FIXED.rbxl` was the base until M3. Treat it as immutable: never save over it. Each later milestone starts from a copy (M3: copy it to `UNSEALED_M3_BEFORE.rbxl` and open the copy, or bring the cloud dev place up to it). All earlier checkpoints are kept.

## Recovery scripts
- `recovery/M4_Vault_Patch.luau`: rebuilds the M4 Studio content on a place restored from `UNSEALED_M3_AFTER.rbxl` / `UNSEALED_M4_BEFORE.rbxl`. Run once in Edit mode; guarded against running twice; needs access to the owner's mesh assets. **The whole patch has not been run from a clean checkpoint** (its mesh-swap block ran on the live place), so prefer `UNSEALED_M4_AFTER.rbxl`.
- **Primitive fallback:** if a mesh artifact fails to load or must be rolled back, move `ServerStorage.Artifacts.<Name>` out and `ServerStorage.ArtifactFallbacks.<Name>` into `Artifacts`. No code change.
- `recovery/M5_NavVolume_Patch.luau`: recreates `ColumnNavVolume` (Edit mode). Run on a disposable copy of M4_AFTER in #037: the object matched production. Prefer `UNSEALED_M5_AFTER.rbxl`.
- `recovery/M5_ListenerRig_Patch.luau`: rebuilds `ServerStorage.Entities.Listener` from the README procedure. Run on a disposable copy in #037: structure and properties match (clips on the rebuilt rig and the M2 to M4 patches in sequence are Untested, M7).
- `recovery/M6_LiftLever_Patch.luau`: adds the `LiftLever` PromptAttachment and ProximityPrompt (Pull / FREIGHT LIFT, 1 s hold) on a place restored from `UNSEALED_M5_AFTER.rbxl` / `UNSEALED_M6_BEFORE.rbxl`. Edit mode, guarded against running twice. Run once on M6_WORKING in #043 (that run is the production object).
`places/recovery/` holds scripts that rebuild Studio-owned content when no `.rbxl` checkpoint exists yet.
- `M2_Facility_Rebuild.luau` (pre-fix snapshot; it does not include the jamb bevel, so prefer `UNSEALED_M2_AFTER_FIXED.rbxl`): rebuilds `Workspace.Facility` and the M2 Lighting baseline on top of `UNSEALED_M2_BEFORE.rbxl` (see the M2 DEVLOG entry).
- `M2_JambFix_Patch.luau`: applies the west-door jamb bevel (`WallWest_2` shortened, `WallWest_2_JambBevel` added). Run it after `M2_Facility_Rebuild.luau`, or on a place restored from `UNSEALED_M2_AFTER.rbxl`. It checks the pre-fix state first. Linted, not executed.
- `M2_build_commands.md`: the M2 Edit-mode build history.
- `M3_Electrical_Patch.luau`: applies the M3 Studio edits (junction box prompt, lamp renames, `MainBreaker`) to a place
  restored from `UNSEALED_M2_AFTER_FIXED.rbxl` / `UNSEALED_M3_BEFORE.rbxl`. Guarded against running twice. Linted, not
  executed: the edits were made live and saved in `UNSEALED_M3_AFTER.rbxl`, so prefer that file.

**Off-PC backup candidates (not yet copied, owner to decide):** `places/*.rbxl` (git-ignored; at least M5_AFTER, M6_BEFORE, M6_WORKING, M7_BEFORE, M7_WORKING) and `docs/screenshots/M7_P1_baseline/`.
