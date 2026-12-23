# #076B handoff: production meshes built locally, waiting at the upload gate (2026-12-22)

**State:** 25 new meshes for the Freight Elevator and Security Antechamber are built, validated and reviewed in Blender. Nothing is uploaded, integrated, committed, pushed or published. The owner's approval of revision 3 covers local production only; it is not final artistic acceptance. Composition and evidence: [M7_P3_PROPOSAL_076](M7_P3_PROPOSAL_076.md).

## 1. Look at
- **Boards** (`docs/screenshots/M7_P3_liftsa_076B/`): `BOARD_1_hero_assets`, `BOARD_2_FreightElevator`, `BOARD_3_SecurityAntechamber`, `BOARD_4_material_response` (neutral, cold, amber, flashlight). They are Blender previews with the uploaded material library; Roblox will look different.
- **Scene:** `assets/blender/materials/Preview_LiftSA_076.blend` (both rooms side by side, one `CAM_*` camera per view).

## 2. Proposed uploads: 25 meshes, 0 images
Files, SHA-256 and sizes: `assets/blender/kit/upload_inventory_076B.json`; FBX in `assets/export/kit_v076/`. Each is one mesh and one material, on an already uploaded MaterialVariant (`UNS_` prefix omitted) or plain plastic.

| Mesh | Placed | Triangles | Size X x Y x Z (studs) | Material, colour |
|---|---|---|---|---|
| CarColumn | 9 | 440 | 1.16 x 15.92 x 1.16 | L6_DarkRust `#FFE6D2` |
| Crosshead | 1 | 856 | 22.43 x 2.00 x 1.58 | L6_DarkRust `#FFE6D2` |
| GateHeader | 1 | 228 | 11.80 x 1.42 x 0.83 | L6_DarkRust `#FFE6D2` |
| FoldedGate | 1 | 576 | 1.70 x 9.47 x 0.47 | L7_PaintedSteel `#4A4C44` |
| MeshPanel | 6 | 400 | 9.06 x 7.35 x 0.16 | L7_GalvanisedSteel `#5E5E5C` |
| ControlStation | 1 | 376 | 1.34 x 5.50 x 1.34 | L7_PaintedSteel `#5C6152` |
| ControlHardware | 1 | 388 | 0.90 x 5.69 x 1.94 | L7_BareSteel `#8C8C8C` |
| RelayCabinet | 1 | 688 | 2.72 x 4.11 x 3.13 | L7_PaintedSteel `#5F6A62` |
| ShaftSteel | 4 | 408 | 24.00 x 27.80 x 0.50 | L7_PaintedSteel `#5B5A4E` |
| UpperDoor | 1 | 244 | 9.00 x 11.25 x 0.70 | L7_PaintedSteel `#66727C` |
| Counterweight | 1 | 300 | 4.24 x 59.00 x 0.66 | L7_BareSteel `#484848` |
| Ropes | 1 | 80 | 1.11 x 41.00 x 0.13 | L7_BareSteel `#303030` |
| PitCover | 1 | 36 | 24.00 x 0.03 x 22.40 | SmoothPlastic `#0B0C0D` |
| Crate | 3 | 556 | 4.01 x 2.95 x 3.00 | L7_PaintedSteel `#4A4C3C` |
| Locker | 4 | 336 | 1.78 x 6.97 x 1.50 | L7_PaintedSteel `#5D6B70` |
| LockerOpen | 1 | 456 | 3.44 x 6.97 x 1.58 | L7_PaintedSteel `#5D6B70` |
| LockerTrim | 1 | 804 | 8.90 x 5.06 x 1.39 | L7_BareSteel `#8C8C8C` |
| BoothFrame | 1 | 704 | 8.00 x 5.18 x 0.54 | L7_PaintedSteel `#66727C` |
| BoothPanel | 3 | 372 | 4.00 x 3.48 x 0.14 | L7_PaintedSteel `#66727C` |
| Desk | 1 | 472 | 2.68 x 3.02 x 2.10 | L7_PaintedSteel `#59645F` |
| Console | 1 | 460 | 3.10 x 3.99 x 2.21 | L7_PaintedSteel `#6B7168` |
| ConsoleKeys | 1 | 408 | 2.43 x 2.96 x 0.14 | SmoothPlastic `#26292A` |
| ShutterBox | 1 | 552 | 9.96 x 1.32 x 1.76 | L7_PaintedSteel `#66727C` |
| ShutterCurtain | 1 | 224 | 8.60 x 0.82 x 0.36 | L7_GalvanisedSteel `#7A7A7A` |
| ShutterGuide | 2 | 444 | 1.01 x 10.00 x 1.24 | L7_PaintedSteel `#66727C` |

Total 10,808 unique triangles; placed 13,432 in the lift (32 parts) and 7,428 in the antechamber (17 parts). Limits: mesh panel 400 of 600; control station with hardware 764 of 900; terminal with keys 868 of 900.

**Reused, never upload again:** `Kit_CableTray_Hanger` (106505867564081, 5 placed), cable tray, flange, steam elbow, caged lamp, fluorescent, floor tracks, contact strip, leak run, every `UNS_` material.

## 3. Changes from the approved mockup
| Change | Why |
|---|---|
| 25 meshes, not 23 | Added ControlHardware, LockerTrim, BoothPanel and ShutterGuide; removed BoothLedge (now two plain parts) and the separate locker door (now part of LockerOpen) |
| Ring replaced by ShaftSteel, one flush frame per wall | No mesh is merged around the open shaft; same part count |
| L-shaped booth ledge split | Its box filled the booth at desk height |
| 9 trapeze and rod parts replaced by 3 uploaded hangers | Frees 6 parts for security hardware |
| Booth cladding, shutter guides, bare-steel locker fittings | The antechamber was the weaker room |

**Parts, calculated from the layout, not counted in the engine:** lift +87, antechamber +74 = **161 of 165**. The 4 spare parts are kept for the wall-light correction. Vault 120 and contingency 20 are untouched. Lights 31 and shadow casters 7 are unchanged.

## 4. Validation (offline, Blender)
| Check | Result |
|---|---|
| Watertight, normals, degenerate faces, one UV map at 4 studs per unit, one material, transforms | Passed, 25 of 25 |
| FBX re-import: names, triangles, bounds | Passed, 25 of 25 |
| Rebuild gives identical FBX content | Passed |
| No mesh's bounding box enters the corridor doorway, car gate, car interior (x within 6), shutter doorway, booth interior, vault arch, tunnel door or terminal approach | Passed |
| New meshes leave the lever knob, lever prompt point, screen and terminal lamp visible (geometry rays from sampled standing positions) | 96.5, 95.8, 97.9 and 96.9 % |
| M7_WORKING `65b8f88f…`, 075B approved checkpoint, experiment place `849837dc…` | Hashes unchanged |

**Boxes more than 0.19 from the nearest collider** (below y -89; the camera will react to them, as it did to the mockup's): MeshPanel 1.81, FoldedGate 1.29, ControlHardware 1.09, ControlStation 1.02, Counterweight 0.93 (behind the car), ShutterCurtain 0.72, Console 0.53 (rear housing), LockerOpen 0.50 and Locker 0.48 (sloped top), ShutterBox 0.41, CarColumn 0.26, BoothFrame 0.25, ShutterGuide 0.21. GateHeader 5.88 is measured at mid opening, 10.8 studs above the floor. The engine camera simulation must be repeated with the real meshes.

## 5. Remaining weaknesses
- **Paint is even.** The tiling library has no edge wear or grime per object, so lockers and cabinets are cleaner than the PowerRoom's baked heroes. Bare-steel fittings, small colour shifts and the existing stain details help; a bake would need new textures and approval.
- **Lever quadrant** is partly hidden by the station's lid from the operator's side; the red lever and knob carry the read.
- **Shutter housing** is mostly hidden by the sign and header at eye level.
- **Cage mesh** may shimmer at distance in Roblox; not testable in Blender.
- **Previews are not exposure evidence.** Blender lights only approximate the proposal's lamps.

## 6. Open for integration, all untested with these meshes
Spectator camera clearance (engine simulation, then two real clients), antechamber wall and booth light at Level 21, Level 8 readability, departure brightness (only the colour is proven), Listener visibility, prompts in Play, draw calls, texture memory, human walk.

## 7. Continue here
1. **Owner decision:** authorise the 25 mesh uploads, or ask for corrections.
2. After authorisation: verify the SHA-256 values against the inventory, upload through Studio's 3D Importer (private, once each, never Open Cloud), record the IDs in the inventory and `assets/README.md`.
3. Integrate in the **experiment place first**, from `LAYOUT` in `liftsa_build.py` (position, yaw, colour, size factor). Offset of a mesh part from its pivot: `centre_rbx` in `stats_liftsa_076.json`. The other changes (lights, colours, plain parts, text) stay as in `places/recovery/M7_076_Mockup.luau`. New lenses go to `Lights.Art076` or they will not turn amber.
4. Run section 6, then stop for the owner before M7_WORKING.

Commands (repo root, `blender` as in [MATERIAL_STANDARD](MATERIAL_STANDARD.md) §7): `liftsa_build.py`; `liftsa_validate.py`; `liftsa_preview.py [-- view_mode … | hero | save]`; `python assets/blender/scripts/liftsa_sheet.py <out> <columns> <width> <views>`.
