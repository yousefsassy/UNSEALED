# M7-P3 handoff: facility-wide artistic production

Written 2026-12-20 at the PowerRoom pilot closeout, updated at the #075A closeout. Updated at the #075B closeout (2026-12-21): the Main Corridor and Service Tunnel are accepted as built. The next step is #076, Freight Elevator and Security Antechamber ([M7_P3_HANDOFF_076](M7_P3_HANDOFF_076.md)); it begins only when the owner opens it with its own brief. If this file and a source disagree, the source wins ([INDEX](INDEX.md), "Authority").

## 1. Starting point
- **Accepted:** the PowerRoom pilot, final artistic acceptance by the owner after a human playtest (2026-12-20; [DECISIONS](DECISIONS.md)). Geometry, materials, composition, lighting, flashlight F1 and the powered tube 2.2 are closed. No reopening without a genuine defect.
- **Approved checkpoint:** `places/UNSEALED_M7_P3_CORRIDORS075B_APPROVED.rbxl` (read-only; PowerRoom, #075A camera and the #075B rooms; hash in [places/README](../places/README.md)). Continue on `UNSEALED_M7_WORKING.rbxl` (same bytes at the #075B closeout); never save over a checkpoint. `UNSEALED_M7_P3_POWERROOM_APPROVED.rbxl` is the same place with the old camera code.
- **Other three rooms** (FreightElevator, SecurityAntechamber, VaultChamber) keep the approved #067 graybox lighting plus global Grade contrast 0.05. They have no kit, no PBR materials and no composition yet.

## 2. What to reuse
| Asset | Where | Note |
|---|---|---|
| Material library v1 and standard | [M7_P3_MATERIAL_LIBRARY](M7_P3_MATERIAL_LIBRARY.md), [MATERIAL_STANDARD](MATERIAL_STANDARD.md), `assets/textures/roblox_texture_manifest.json` | Built-in Roblox materials by default; library textures only where the standard asks for them |
| Environment kit | `assets/blender/kit/`, [assets/README](../assets/README.md) "Environment kit", registry `roblox_asset_manifest.json` | Visual-only meshes (collision off); the graybox part stays as the collider; pivot by mounting |
| Composition method | [M7_P3_COMPOSITION_073](M7_P3_COMPOSITION_073.md) | Reversible mockup first, then production, then owner review |
| Lighting method | [M7_P3_LIGHTING_074](M7_P3_LIGHTING_074.md) | Reversible patch (`places/recovery/M7_PowerRoomLighting_Patch.luau`, `REVERT = true`), A/B boards, interleaved performance control |
| Test harness | `places/recovery/M7_074_LightingHarness.luau`, `M7_KitCaptureHelpers.luau` | Test-only, Client side |
| Visual rules | [VISUAL_DIRECTION](VISUAL_DIRECTION.md) | Cyan circulation, amber task, red vault and alarms only. Concept images give shape and material targets, never exposure |

## 3. Lighting budget and rules that carried over
- Per room at most 8 lights and 2 shadow casters; facility 32 lights and 8 shadows. PowerRoom ends at 8 of 8 and 2 of 2; the facility at 31 of 32 and 7 of 8 (unchanged by #075B), so **one shadow caster and one light are left for the last three rooms** unless the owner approves a budget change.
- Level 21 is the artistic benchmark, Level 8 the minimum read. Check both.
- Near-black percentage is diagnostic, never a gate. Nothing may clip to white.
- Code-driven lights (TaskService looks them up by name) must not be renamed or moved.
- Flashlight and tube values live in `src/shared/Config`, edited in Git and synced by Rojo, never through Studio MCP.
- Global Lighting changes affect every room: test all six.
- Contact shadows are deferred (they need two alpha textures uploaded; code at commit `196e8b1`).

## Camera convention
Every new room follows [ARCHITECTURE](ARCHITECTURE.md) §7 "Camera convention for environment art": visual-only art needs no tag, collider or CanQuery, but the bounding box of every mesh must stay out of walkable space.

## 4. Method that worked
1. Study, then propose, then owner approval before each phase.
2. Build in headless Blender; validate programmatically before looking; batched multi-angle boards.
3. Integrate through a reversible, idempotent patch script; verify with an engine fingerprint, including an exact revert.
4. Same-camera before/after captures; stills need no focus, timings do.
5. Compare performance only inside one session with an interleaved control (CPU read 2.5 to 2.8 ms one day and 3.2 to 4.3 ms the next with no change).
6. Checkpoint read-only, back up to D:, then commit locally. Never push or publish.

## 5. Open items that production must not forget
Listed with owners in [ROADMAP](ROADMAP.md) ("M7 technical repairs from P3") and [CURRENT_MILESTONE](CURRENT_MILESTONE.md):
- **Spectator camera:** closed in #075A, accepted by the owner as built. No further tuning, and the pilaster meshes stay as they are. Remaining limits wait for M7-P5 or later ([ROADMAP](ROADMAP.md)).
- **Level 8 flashlight close up:** observed, cause inferred.
- **Art item G6** from #069 (Conduit_Cab4 strip in spectator view). G5 (camera inside the cage lamp) is covered by #075A.
- **Validation limits:** 3 to 4 players, cold asset cache, mobile, vault, extraction and Listener hunt on the final lighting, specs on the final art pass.
