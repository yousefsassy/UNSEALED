# Current milestone

Kept short and current during each milestone, so work survives context compaction (CLAUDE.md, Session workflow).
At the end of a milestone, reduce it to a summary that points to the DEVLOG entry.

---

## M4 Vault and artifacts: Done (2026-12-08, owner approved)
Details, tests and known issues: `docs/DEVLOG.md`, M4 entry. Contract: `docs/ARCHITECTURE.md` §3 "Vault".

Open from M4: late-join sync (Untested, M7), 4-player (M7), mobile (MVP), M4 patch never run from a clean checkpoint, M7 visual backlog (ROADMAP), M2/M3 owner visual reviews. Artifact effects unimplemented.

## Next: M5 The Listener (not started)
**Checkpoint:** copy `places/UNSEALED_M4_AFTER.rbxl` (read-only, canonical) to `UNSEALED_M5_BEFORE.rbxl` (read-only) and `UNSEALED_M5_WORKING.rbxl`.

**Integration points**
- **Noise** (`src/server/Services/NoiseService.luau`): `OnNoise(fn)` → unsubscribe; event `{position, tier, radius, source, player?}`. Sources: `footsteps` (every 0.25 s per moving player), `terminal`, `breaker`, `vault`. Radii (`Config/Noise.Tiers`): Low 10, Moderate 28, High 60. Also `GetTier(player)`; call `Reset(player)` before a server teleport.
- **Player movement:** `src/server/Services/CharacterService.luau` (`GetAlive(player)`, character attribute `Stance`); `src/client/Controllers/CharacterController.luau`; `src/shared/Config/Movement.luau` (walk 12, crouch 6, sprint 20).
- **Spawn markers:** `Workspace.Facility.Markers.EntitySpawnPoints` → `Listener1_Junction` (19, −99.5, −84), `Listener2_Tunnel` (−57, −99.5, −142), `Listener3_Vault` (16, −99.5, −172). Floor top Y −100. Entity models: `ServerStorage.Entities` (place-owned); server network ownership.
- **Vault noise:** `src/server/Services/VaultService.luau` `startTimeline`; `Config/Vault.NoiseAt = {0, 4.4}`, `Noise = "High"`. GDD says opening the vault directly alerts the Listener: radius 60 reaches `Listener3_Vault` but not `Listener1_Junction`, so decide this in the M5 plan.
- **Artifact ownership:** `VaultService.GetHolder(): Player?`; `VaultDoor` attributes `Holder`, `Artifact`. `Config/Artifacts.Effect.Needs == "M5"` marks effects that depend on entities; implementing them is not in M5's ROADMAP scope.
- **Boot order** (`src/server/Main.server.luau`): Character, Noise, Interaction, Vault, Task. A new service may require only modules listed before it.

**Blender notes** (`assets/README.md`): Unit System None (1 BU = 1 stud); front = Blender −Y; FBX Forward Z, Up Y, `FBX_SCALE_UNITS`; origin at the bottom centre; one mesh per Roblox material. Import with the 3D Importer (Stud, Merge Meshes off, Anchored on). Validated for static props only: **rigged or skinned import is untested**. The Listener needs an original silhouette approved by the owner, and each upload needs authorization.
