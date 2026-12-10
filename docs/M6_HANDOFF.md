# M5 → M6 handoff

**Historical (M6 start).** The current brief is [M7_HANDOFF](M7_HANDOFF.md).

A start brief for a fresh M6 conversation, prepared on 2026-12-09 (#039) from the repo docs. It summarises those docs and links to them. If this file and a source disagree, the source wins ([INDEX](INDEX.md), "Authority"). It does not design M6.

## 1. Baseline
- **Git:** branch `main`, HEAD `9d06390`, "feat: complete M5 Listener AI, creature animation and audio" (2026-12-09). The knowledge-infrastructure docs (#039/#039B), including this file, are the docs-only commit `d4c9eb3` on top. That is the current HEAD; the code baseline is the M5 closure commit.
- **Canonical place:** `places/UNSEALED_M5_AFTER.rbxl`, 379,143 bytes, SHA-256 `6826bb9d35e0d88f95843abd4444f8a2d0a184dc9286f1ac50acc0c0fd718adf`, read-only. Size and hash were re-verified in #039. Never save over it or any earlier checkpoint ([places/README](../places/README.md)).
- **Tests:** 100/100 automated unit specs Passed at M5 closure (simulated, #037); `src/` and `tests/` have not changed since. Selene, StyLua and `rojo build` were re-run in #038. Separately, solo and two-client live Studio checks were run in M5 (real networked evidence; qualifications in ROADMAP "Acceptance criteria › M5").
- **Owner acceptance:** the owner accepted M5's visual and general gameplay quality and passed the 5-point manual listening check (audio).
- **Environment:** local `.rbxl` development (owner, 2026-12-09). The published dev place is outdated and not used.
- **M6:** not started when this was written. That is superseded: for the current state see [CURRENT_MILESTONE](CURRENT_MILESTONE.md), where P0 has created both checkpoints.
- Nothing has been published, pushed or cloud-saved.

## 2. Completed milestones ([ROADMAP](ROADMAP.md))
| # | Milestone | Outcome |
|---|---|---|
| M0 | Foundation | Toolchain, Rojo, docs, bootstraps, first-person camera, checkpoints |
| M1 | Player and interaction | Crouch, walk and sprint noise tiers (no stamina), replicated flashlight, validated remote pattern, prompt → UI |
| M2 | Graybox facility | 6 handcrafted rooms; lighting and atmosphere baseline |
| M3 | Electrical restoration | Server-validated wire puzzle and breaker that authorises the vault |
| M4 | Vault and artifacts | Vault state machine, cinematic opening, server loot roll, 5 custom artifact models, pickup. Artifact effects are not implemented |
| M5 | The Listener | Sound-hunting entity with a 3 s warning guarantee, original Blender creature (rig + 9 clips), 18 original sounds |

## 3. The game ([GDD](GDD.md))
A first-person co-op horror extraction game for 1–4 players. Recovery agents unseal vaults in a facility sealed in 1987. The slice covers core-loop steps 2–7 and 9 with one vault and runs about 5–8 minutes. The extract-or-continue decision starts in the MVP. Pillars: earned randomness (no paid rolls, rerolls or luck), fair and learnable horror (no unavoidable deaths), grounded realism broken by the impossible, tasks built on observation and communication, and solo works while co-op is richer.

## 4. Technical architecture ([ARCHITECTURE](ARCHITECTURE.md))
- **Ownership:** Git and Rojo own `src/`, `tests/`, configs and docs. The place owns geometry, Lighting, entity models and sounds, protected by `.rbxl` checkpoints. Rojo-managed scripts are never edited through Studio MCP.
- **Runtime:** `Main.server` and `Main.client` call `Shared/Boot` with ordered module lists (require → `Init` → `Start`). There are 6 services (Character, Noise, Interaction, Vault, Task, Listener) and 7 client controllers (§3 "Current module list").
- **Security:** the server is authoritative. Each C→S remote goes through `Remote.Listen` (rate limit → exact arg count → per-argument validators → state, distance and line-of-sight handler). State replicates as Attributes, which clients only read (§5 and its "Remote registry").
- **Existing facts M6 builds on (descriptions only, no design):**
  - `Workspace.Facility.Rooms.FreightElevator` exists, and its `Bounds` is the Listener's safe zone (§3 "Listener", §7 "Facility").
  - `ListenerService.Reset()` bumps `generation`, destroys the model, draws a new seed, resets the audio relay and spawns a fresh Listener (§3 "Listener").
  - §4 lists `RoundService` and `ExtractionService` as targets. They don't exist yet and aren't designed.
  - §5 lists the Workspace `Phase` and `Seed` attributes as planned. §6 sets one seed per expedition, with `Random.new` derived per subsystem.
  - #039 didn't check which other services already have a reset path. Read the code before planning.
  - **M6 planning investigation (reported, not fixed):** in the first 0.1 s after `Reset`, noise is judged from the world origin ([CURRENT_MILESTONE](CURRENT_MILESTONE.md)). Investigate at round reset; no gameplay code was changed in #039.
  - **Requirement:** stale delayed callbacks and connections (`task.delay`, signal connections, generation/epoch guards) must never affect a later expedition. Pattern lead: [EXTERNAL_REFERENCES](EXTERNAL_REFERENCES.md).

## 5. Asset production pipeline ([assets/README](../assets/README.md))
- **Blender:** Blender 5.3 runs headless (`blender.exe -b <file> --python <script> -- <args>`) with the repo scripts in `assets/blender/scripts/`. Re-exports are deterministic, and source `.blend` files are never saved over. Exports (FBX, `.rbxmx` clips, rig JSON) go to `assets/export/`.
- **Roblox:** the owner's account uploads through Studio's UI (3D Importer for meshes and textures, Save to Roblox for animations). Assets are private. Each upload is authorised by the owner and then verified with `MarketplaceService:GetProductInfo`. No Open Cloud is used, and the place is never published to enable it. Asset IDs are in "Roblox import and asset registry" and "Listener audio registry".
- **Rig:** 15 massless MeshParts on Motor6Ds, with a 3×4×2 HumanoidRootPart as the only collider. Recovery scripts are in `places/recovery/`.
- **Audio:** original procedural WAVs. The synthesised machinery sounds were rejected, so real, owner-picked, licensed recordings are needed ([assets/audio/README](../assets/audio/README.md)).
- Paid generators (Studio and Blender `generate_*`) need the owner's approval every time.

## 6. Creative direction (owner-approved; [VISUAL_DIRECTION](VISUAL_DIRECTION.md) §1)
- Darkness first, with one motivated light per space and heavy fog.
- Grounded Cold-War concrete and steel, broken by impossible phenomena.
- Entities appear as silhouettes against light, never in close-up, with few jumpscares.
- Minimal, diegetic UI: CRTs, gauges, paper and lamps.
- Never simulator colours, cartoon UI, SCP branding or copies of third-party creatures.
- Suspense first, with minimal blood.

## 7. Open bugs and deferred work ([ROADMAP](ROADMAP.md) is the only backlog)
- **M7, from M5:**
  - real machinery recordings
  - environmental soundscape
  - high-latency cue fairness
  - accessible caption and visual twins for essential cues
  - an intermittent hunt-start failure (1 occurrence, not reproduced)
  - Listener arm clipping and animation polish
  - facility lighting and creature visibility
  - 4-player and late-join tests
  - real streaming verification
  - an audio restore during a windup restarts the bystander windup sound
  - runtime check of the rebuilt rig's clips
  - a full sequential replay of the recovery patches
  - the stale boot warning `ContentId 203785492`
- **M7, from M4:**
  - the 8-item visual polish backlog
  - late-join vault sync (Untested)
  - 4-player tests
- **Also open:**
  - simultaneous breaker activation is Untested (M3)
  - the owner's visual reviews of M2 and M3 are pending
- **MVP:** mobile testing and optimisation.
- **Before any publish (owner action):** grant the experience access to the private audio, mesh, image and animation assets.

## 8. M6 scope (ROADMAP and GDD only)
- **Scope:** freight-elevator extraction, results screen, spectate-on-death and round reset. This completes the vertical slice.
- **Acceptance:**
  - The full loop works solo and with 2 players: spawn → task → vault → artifact → extraction → results → reset.
  - A run takes about 5–8 minutes.
  - 3 rounds in a row run without errors.
- **GDD constraints:**
  - Death means spectating until the round ends (slice).
  - Downed/rescue and the Remote Operator are MVP.
  - The extract-or-continue decision is MVP.
  - New mechanics need the owner's approval.
- **Start:** copy `UNSEALED_M5_AFTER.rbxl` to `UNSEALED_M6_BEFORE.rbxl` (read-only) and `UNSEALED_M6_WORKING.rbxl`, then open the WORKING copy.
- **Skills ([SKILLS](SKILLS.md)):** `fwjelaa-system-builder`, `rbx-network-simulator`, `fwjelaa-anti-exploit-review` / `/fwjelaa:audit`.
- **Testing:** solo plus a 2-player local Studio test. No 3–4 client tests without the owner's approval.

## 9. Workflow ([CLAUDE.md](../CLAUDE.md), [INDEX](INDEX.md))
- **Tier 1:** CLAUDE.md, the task, CURRENT_MILESTONE, INDEX.
- **Tier 2:** only the sections and code the task touches.
- **Tier 3:** DEVLOG, archive, the fwjelaa vault and official docs.
- Use a fresh session per substantial phase and the same session for bounded corrections. CURRENT_MILESTONE is the persistent handoff: update it after each decision or step.
- Owner decisions go in [DECISIONS](DECISIONS.md). Bugs and deferred work go in ROADMAP only.

## 10. External reference vault ([EXTERNAL_REFERENCES](EXTERNAL_REFERENCES.md))
- The fwjelaa vault 0.1.0 is at `C:\Projects\fwjelaa\`, outside the repo, licensed CC BY 4.0.
- Search it with `python -I "C:\Projects\fwjelaa\fwjelaa vault\_tools\vault.py" --brief "<topic>"` and read 2–3 notes by section.
- It is reference data at authority level 6. Leads already found for rounds, spectating and stale callbacks are in that doc.

## 11. Approval boundaries ([CLAUDE.md](../CLAUDE.md))
- **Owner approval first:**
  - mechanics not in the GDD
  - dependencies or third-party modules
  - place saves and checkpoints
  - every paid generator use
  - every asset upload
  - 3–4 client tests
  - commits
  - global Claude configuration
- **Never:**
  - publish, push, cloud-save, or create experiences or places
  - change access or permissions
  - paid rolls or luck
  - edit Rojo-managed scripts in Studio
  - save over a checkpoint
  - claim an untested result as Passed

## 12. Studio environment
The owner chose local `.rbxl` development for M6 (2026-12-09). Stale cloud-place instructions were corrected in CLAUDE.md, README, ARCHITECTURE and places/README. No M6 checkpoints exist yet.
