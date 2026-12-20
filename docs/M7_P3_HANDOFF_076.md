# #076 handoff: Freight Elevator and Security Antechamber artistic production

Start brief, written at the #075B closeout (2026-12-21). **#076 is not started.** It begins only when the owner opens it with its own brief. If this file and a source disagree, the source wins ([INDEX](INDEX.md), "Authority"). Reusable assets, method and budgets: [M7_P3_PRODUCTION_HANDOFF](M7_P3_PRODUCTION_HANDOFF.md). Model for the phases: #075B ([M7_P3_PROPOSAL_075B](M7_P3_PROPOSAL_075B.md), [M7_P3_HANDOFF_075B_C](M7_P3_HANDOFF_075B_C.md)).

## 1. Scope
- **In:** `Workspace.Facility.Rooms.FreightElevator` (cage, landing, shaft) and `SecurityAntechamber` (shutter, booth, lockers, terminal, vault arch).
- **Closed:** the PowerRoom, the #075A camera, and the Main Corridor and Service Tunnel (#075B, accepted as built 2026-12-21). No reopening without a genuine defect.
- **Out until approved:** the VaultChamber, global Lighting, flashlight values, gameplay code, colliders and navigation.

## 2. Starting point
- **Place:** `places/UNSEALED_M7_WORKING.rbxl`, 443,319 B, SHA-256 `65b8f88fb3dff756ac35e924cb901a0e7f49411ca140f9783d6507e41216158a`, 65 scripts `2730:11768ad2`. Read-only twin: `UNSEALED_M7_P3_CORRIDORS075B_APPROVED.rbxl`. Recheck the hash first (`places/recovery/rbxl_script_check.py` for the scripts; it needs the Python that has `zstandard`, not `python -I`), then take a read-only BEFORE copy.
- **State of both rooms:** graybox geometry, #067 lighting (owner-approved), global Grade Contrast 0.05. No kit, no PBR materials, no composition.
- **Not yet measured for these rooms:** clear sizes, part counts, light list. Read them from the BEFORE file first, as #075B handoff §3 did. Older figures (M2 rebuild): lift landing 14 high, antechamber 12 to 14, door openings 10 or 12 wide; shaft 60 studs ([M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §2.1, §7).

## 3. What the #066 review observed (re-check; captures `docs/screenshots/M7_P3_review/P3_1_FreightElevator.jpg`, `P3_5_SecurityAntechamber.jpg`)
- **Freight Elevator:** distinctive rusted cage of posts and diagonal braces, red beacons, amber hazard stripes, readable `FREIGHT LIFT B-2 MAX 4000 KG` sign; the north opening frames the corridor. `Cage.Post` blocks the default spawn view. The shaft is never read. Inside the cage players stand in darkness without the flashlight; the beacons light no surface. Every cage member is CorrodedMetal at one scale; EquipmentCase ×4 and LiftControlBox are plain boxes; the lever is a stick.
- **Security Antechamber:** the strongest wayfinding composition (shutter jambs and hazard posts frame the red arch, which frames the vault door on axis); the CRT green stays on the terminal. The terminal reads as a flat green rectangle on a box; lockers, booth and walls are flat.
- Lighting as reviewed (the #067 rollout changed some values; read the live ones): WorkLamp SpotLight with shadows by the lever, ShaftLight, beacons; RoomTube, CheckpointTube, VaultArchEmergency (red, shadows), CRTGlow.

## 4. Approved direction
From [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §3 and §12.1, [M7_P3_MATERIAL_STUDY](M7_P3_MATERIAL_STUDY.md) §5A.1 and [VISUAL_DIRECTION](VISUAL_DIRECTION.md):
- **Freight Elevator, the lifeline:** rusted cage lit from a neutral bulkhead lamp; heavy rust and steel plate; tall shaft, chains, red beacons, amber warning signs. The whole lift turns sodium amber on departure.
- **Security Antechamber, the checkpoint:** the coldest, most operational room; even tube light on the walls, a small warm task lamp at the guard terminal, red only at the vault arch; cleaner institutional paint, booth and locker steel.
- **Continuity from #075B:** the 4-stud datum band, the steam main and cable tray ("follow the power" into the antechamber and the vault door), canonical sign names only.

Proposed, not approved ([M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §2.1, §2.5): caged lamp housing, control box shell on the same footprint, shaft rails and chains above head height, equipment crates, an inspection tag; locker bank, booth frame, terminal housing shell (same footprint and prompt), door frame, a sign-out sheet, a logbook, one locker forced open.

## 5. Must be preserved
- **Freight Elevator:** `Markers.ExtractionPoint` (19.2 × 10 × 19.2), `PlayerSpawn`, cage collision, the `LiftLever` prompt (Pull / FREIGHT LIFT, 1 s hold, distance 8, line of sight) and `LiftControlBox`. The room's bounds are the Listener safe zone ([ARCHITECTURE](ARCHITECTURE.md) "Listener (M5)"). RoundController tweens **every Light and Neon lens under `FreightElevator.Lights`** to sodium amber on departure and a successful Results (ARCHITECTURE, Round presentation): a lamp put there joins the effect, a lamp put elsewhere does not.
- **Security Antechamber:** the `SecurityTerminal` model and its prompt, shutter and arch collision, the axial sight line to the vault door, CRT green confined to the terminal.
- **Both:** graybox parts stay the colliders; kit meshes are visual only; floors stay primitive parts with CanQuery on and keep their base Material (noise and footsteps). Code-driven lights are not renamed or moved.
- **Joins with finished work:** the lift's north opening meets the Main Corridor (FREIGHT ELEVATOR stencil, steam main, cable tray from #075B); the antechamber meets the junction's vault route and the tunnel's SECURITY ANTECHAMBER sign. Check each join from both sides.

## 6. Reusable from #075B (uploaded, never upload again)
- **Textures:** L1D damp concrete, L9 aged steam pipe, L10 field atlas (stains, contact strips, stencils including `FREIGHT ELEVATOR` and `SECURITY ANTECHAMBER`, gauge faces, blank log). IDs: `assets/textures/roblox_texture_manifest.json`, `assets/blender/kit/upload_inventory_075B.json`.
- **Meshes:** steam elbows, open cabinet with folded door (planned for the antechamber), gauge board (planned for the lift), flat decal quads.
- **GUI art:** a SurfaceGui image is held uncompressed and whole, so it gets its own small crop ([MATERIAL_STANDARD](MATERIAL_STANDARD.md) §1; #075B cost +5.1 MB before the crop).

## 7. Budgets now (after #075B)
| | Now | Limit | Source |
|---|---|---|---|
| Lights / shadows, facility | 31 / 7 | 32 / 8 | #075B added none (file count unchanged) |
| Parts, facility | about 895 | 1,200 | 619 before #075B plus 276 (file delta) |
| Instances, facility | about 1,207 | 2,500 | 841 plus 366 (file delta) |
| Texture memory | #075B about +6.1 MB | per phase, owner sets | [M7_P3_HANDOFF_075B_C](M7_P3_HANDOFF_075B_C.md) |

About 305 parts are left for three rooms, the VaultChamber included.

## 8. Owner decisions needed before building
1. **Light budget:** one light and one shadow remain for three rooms. The lift cage needs light (players stand in darkness at spawn). Spend them here, or approve a higher budget?
2. **Lamps in `FreightElevator.Lights`** also turn amber on departure ([M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) Q14, no recorded answer). Acceptable?
3. **Part budget split** with the VaultChamber.
4. **Texture budget** and any **new uploads** (rust plate for the cage, locker or booth steel): each upload needs its own authorisation.
5. **Wording** for tags, the sign-out sheet and any dates: owner approval, no new lore.

## 9. Suggested order
1. Load the skills in [SKILLS](SKILLS.md), row M7 (P3 environment art). Verify the place, take the BEFORE copy, measure both rooms, BEFORE captures (views `FE_01`, `FE_02`, `FE_03`, `SA_01`, `SA_02` and the spawn view; Levels 8 and 21, flashlight off and on).
2. Room critique and a short proposal with the section 8 decisions. **Stop for approval.**
3. Assets in headless Blender, validated; **stop for upload authorisation.**
4. Integration as one reversible, idempotent patch with an exact revert; lighting last.
5. Checks: engine fingerprint (nothing outside the two rooms changed), budgets, same-session performance A/B, texture memory in a fresh Studio per configuration, spawn view and extraction countdown, lift amber tint on departure, terminal prompt, Listener path and safe zone, spectator camera on two real clients, owner's human playtest.

## 10. Open limits that touch these rooms
Listed in [ROADMAP](ROADMAP.md) ("M7 technical repairs from P3"): Level 8 flashlight close up; 3 to 4 players and switching between two living agents; extraction and Listener hunt on the final lighting; cold asset cache; texture memory on a live client; mobile (MVP).
