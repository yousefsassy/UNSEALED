# #075B Phase A: Main Corridor and Service Tunnel, composition proposal

2026-12-20. **Phase A approved; Phase B assets built, at the upload gate (§11).** Nothing is integrated, uploaded or committed. Brief: owner message #075B; constraints: [M7_P3_HANDOFF_075B](M7_P3_HANDOFF_075B.md).

**Boards** (`docs/screenshots/M7_P3_corridors_075B/`; real Roblox captures, same cameras, left = today, right = mockup): `BOARD_MainCorridor_before_mockup.jpg`, `BOARD_ServiceTunnel_before_mockup.jpg`, `BOARD_checks_spectator_listener.jpg`. `PREVIEW_new_materials_blender.jpg` is a Blender preview of the two materials that need new textures.

## 1. The idea: one facility, one steam line, one interrupted job
- **You can follow one pipe.** The rust-brown steam main runs along the corridor, turns through the junction and enters the wall where the PowerRoom passage pipe already starts. It appears again in the tunnel and ends at a valve station on the bend. Today the corridor pipe stops in mid-air at the junction.
- **You can follow the power.** A cable tray runs from the lift, over the cabinets, through the junction and into the wall above the vault route.
- **One datum line.** The PowerRoom's painted band and dark line continue at the same height (4 studs) in every room. In the tunnel the paint stops at the first rib: maintenance ends there.
- **One job, abandoned.** The PowerRoom's taped-off cables, the corridor's open cabinet under the dead middle tube, and the blank pressure log at the bend belong to the same unfinished shift. No text invents a date, name or event.

| | PowerRoom (done) | Main Corridor, the spine | Service Tunnel, the throat |
|---|---|---|---|
| Feeling | A machine you must repair | Cold, ordered, institutional | Warm, tight, neglected |
| Rhythm | Equipment islands | Square portals every 8 studs | Haunched ribs that close in overhead |
| Light | Task pools | Cold tubes, dark centre bay, amber junction | Amber lamps, black between them |
| Surface | Painted steel | Painted band, blue-grey cabinets | Damp bare concrete, rust-brown steam pipe |
| Destination | Junction box, breaker | Cold far end, vault route | Valve and gauges at the bend |

## 2. Critique of the two rooms today
- **Geometry:** correct layout and rhythm, but flat boxes. Corridor pipe ends in the air; a red disc stands for a valve; cabinets are black slabs.
- **Materials:** built-in Concrete and Slate. The Slate floor reads as natural rock, not a worn floor.
- **Composition:** no destination at the tunnel bend; corridor walls are empty for 52 studs.
- **Lighting:** the corridor is close to black between tubes; the amber junction outweighs the cold far end; at Level 8 the tunnel shows almost no form.
- **Navigation:** only two column stencils, both in the junction. Nothing in the tunnel.
- **Storytelling:** the dead tube exists but nothing explains it.

## 3. Changes, in order of value
| # | Change | Room | Built from |
|---|---|---|---|
| 1 | Library concrete, floor, ceiling and painted band | both | existing textures |
| 2 | Steam main and cable tray as continuous lines, with flanges, trapezes and wall drops | both | existing meshes, primitives, **new elbow** |
| 3 | Bend valve station: valve on the main, three gauges, blank log, under the existing bend lamp | tunnel | existing valve, **new gauge board** |
| 4 | Concrete ribs with 45 degree haunches, replacing the pipe brackets | tunnel | primitives |
| 5 | Cabinets 1 and 3 become PowerRoom switchgear in blue-grey paint; cabinet 2 is open and stripped, its door folded flat on the pilaster | corridor | existing mesh, **new open cabinet** |
| 6 | Real fixtures: fluorescent housings (the dead one hangs from one end) and caged lamps | both | existing meshes |
| 7 | Damp staining, contact darkening, stencils | both | **new decal atlas and damp concrete** |

Reference 2's floor-level pipe is **not** proposed: the tunnel is 8 studs wide, and a pipe without a collider there would be walked through.

## 4. New assets (the whole list)
| Asset | Why reuse fails | Size | Later rooms |
|---|---|---|---|
| Damp concrete (colour, roughness; reuses the L1 normal) | Tinted L1 looks dark, not wet | 1024, about 2.0 MB | lift shaft, vault |
| Lagged steam pipe (colour, roughness, normal) | Tinted galvanised steel has no rust or joints | 512, about 0.7 MB | every pipe run |
| Decal atlas: stains, contact shadow, stencils, gauge faces, blank log | The mockup's gradient surfaces do not batch (section 6) | 1024 with alpha, about 1.4 to 2.8 MB | all rooms |
| Mesh: steam elbow | Balls stand in for elbows now | up to 300 tris | all rooms |
| Mesh: open cabinet, interior and folded door | The switchgear mesh can't open | up to 1,400 tris | Antechamber |
| Mesh: gauge board with blank log | Hero of the tunnel, seen up close | up to 900 tris | Vault, lift |
| Mesh: flat decal quads, one per atlas region | A Roblox Decal can't crop an atlas | 2 tris each | all rooms |

**Textures: about 4 to 5.5 MB, inside the 8 MB target, all of it shared library;** no room-only texture. Estimate from the #071 table; Roblox's formats are undocumented, so it must be measured.

## 5. Lighting (same 31 lights, 7 shadows; the reserve stays unspent)
| Light | Today | Mockup | Recommended start |
|---|---|---|---|
| Tube1 / Tube3 brightness | 1.0 / 1.0 | 2.4 / 1.6 | as mockup |
| FarEndColdSource brightness, range | 1.6, 22 | 3.4, 34 | **2.6, 30**: the mockup spills cold light onto the amber junction's south side |
| Tunnel leg lamps brightness, range | 0.9, 18 | 1.2, 17 | as mockup |
| LampBend brightness, range | 1.2, 16 | 2.2, 20 | as mockup |

Junction amber, containment red, global Lighting, Grade and flashlight F1: unchanged. The mockup also holds two very faint light shafts made of Beams; without a soft texture they show hard edges, so I recommend leaving them out.

## 6. Budgets and measurements
| | Today | Mockup | Production target |
|---|---|---|---|
| Parts, facility (limit 1,200) | 619 | 950 | 900 or fewer |
| Instances, facility (limit 2,500) | 841 | 1,713 | 1,300 or fewer |
| Triangles, MC_01 at Level 21 | 21,486 | 34,878 | 37,000 or fewer |
| Triangles, ST_bend at Level 21 | 754 | 6,172 | 9,000 or fewer |
| Draw calls, MC_01 / ST_bend | 23 / 10 | **224 / 168** | 65 / 50 or fewer |

The draw calls come mostly from 68 gradient and text surfaces (cause inferred). They are a mockup tool only; the decal atlas replaces them. 900 parts leaves 300 for the last three rooms.

## 7. Camera and gameplay risks
- **Tunnel haunches and steam main** reach down to about y -91.2 (8.8 studs above the floor). A jumping player's spectator camera will shorten there. Production: raise the main and shrink it from 1.05 to 0.9.
- **Corridor conduit drops** stand 0.32 off the wall; production makes them 0.18. **Cabinet tops** rise 0.5 to 0.9 above their collider.
- **Folded cabinet door** lies 0.17 in front of existing colliders; no swing into the route.
- Elbows are separate small meshes, so no bent run gets one large bounding box.
- **Listener:** readable in the corridor. **At the bend it is partly lost in front of the pale gauges** (board). Production: darker gauge faces, station moved beside the sightline, then a new silhouette check.
- **Signs:** the corridor sign is cut by a pilaster from the lift; it must be narrower. Canonical names only: POWER ROOM, VAULT CHAMBER, FREIGHT ELEVATOR, SECURITY ANTECHAMBER.

## 8. Joins with the PowerRoom (nothing changed there)
- **Junction west door:** steam main, band and line meet the PowerRoom side.
- **North doorway:** the known floor sliver did not show from the doorway camera used. Measured: both floors and both walls end exactly at y -100 and z -108, with no overlap, so a hairline is possible at low angles. A thin threshold on the tunnel side should cover it, with **no scope change**. To confirm in production.

## 9. Evidence and limits
- **Captured in solo Play** at Levels 8 and 21, flashlight on and off, 12 cameras. The mockup was built on the client; agent and Listener were placed by script.
- **Deep-piece check:** every visible mockup part against real colliders (bounding points, 0.2 studs). Not the two-client camera test.
- **Not done:** frame timing, texture memory, two real spectators, Listener hunt, human walk. They belong to production.
- **Rebuild the mockup:** open `places/UNSEALED_M7_P3_CORRIDORS075B_EXPERIMENT.rbxl` (both modules are in ReplicatedStorage), press Play, and on the Client run `local M = require(game.ReplicatedStorage.M075B_Mockup) M.build() M.lights()`; `M.revert()` undoes it. Source copies: `places/recovery/M7_075B_Mockup.luau`, `M7_075B_Harness.luau`.

## 10. After approval
1. Build the three texture sets and four meshes in headless Blender; validate; show them. **Then ask for upload authorisation.**
2. Corridor as a reversible patch, then the tunnel. 3. Lighting. 4. Checks of handoff section 8, then the owner's review per room.

## 11. Phase B: assets built (2026-12-20), at the upload gate
Phase A was approved by the owner with refinements (DECISIONS). Nothing is uploaded, integrated or committed.

**Boards** (`docs/screenshots/M7_P3_corridors_075B/`, Blender previews, not Roblox): `PHASE_B_BOARD_textures.jpg`, `PHASE_B_BOARD_tunnel.jpg`, `PHASE_B_BOARD_corridor.jpg`. Scene: `assets/blender/materials/Preview_Corridors_075B.blend`.

**Upload list** (`assets/blender/kit/upload_inventory_075B.json`): 7 images (L1D Color, Roughness; L9 Color, Normal, Roughness; L10 Color RGBA, Roughness) and 5 FBX files with 21 meshes. No file equals an uploaded one. Reused, never uploaded again: L1 normal `123585560952215`, flange, valve, cable tray, lamps, switchgear, PaintedSteel and BareSteel variants.

| Check | Result |
|---|---|
| Triangles | Elbow 276 and 220 (limit 300), cabinet 1,352 (1,400), gauge board 846 (900), details 24 |
| Texture memory, estimate | 4.0 MB (1.33 + 0.67 + 2.0) against the 8 MB target; 25.3 MB if Roblox kept them uncompressed. Must be measured |
| Maps | PNG integrity, OpenGL normal, seams, albedo floor, no visible atlas edge, 16 px gaps: passed |
| Meshes | Watertight solids, normals, UV regions, FBX re-import: passed |
| Reproducible | New maps and FBX content identical on rebuild; the old library unchanged |
| Depth | Cabinet door 1.17 (collider 1.0, rule 0.19 more); gauge faces 0.178; only the line ends reach 0.49, behind the main |
| Corridor sign from the lift | 98 to 100 % visible from the middle and right, 0 % from the far left side; old sign 58 to 78 % |

**Placement rules for integration**
- Details sit 0.02 off the surface. `contact_strip` and `damp_base` have cut ends: end them against a pilaster, rib or corner. Floor contact strips in the corridor are at most 1 stud deep.
- Tunnel main: diameter 0.9, axis y -89.75, 0.75 from the wall (underside -90.2; the mockup reached -91.0). Corridor main: the elbow scaled to 0.889.
- Gauge board centre (-59.55, -94.6, -146): left of the Listener's sightline. All needles rest at zero.
- Corridor sign: centre z about -33.4, 3 wide plus the arrow. Conduits 0.18 thick, flush, at z -40 plus or minus 0.8.

**Critique**
- Good: the pipe is dark steel, not orange; the leaks start at board joints; the cabinet reads as stripped, not as a puzzle.
- Weak: oxide on the pipe is almost invisible under amber; rust runs can look slightly lighter than damp concrete under amber; the damp tile repeats every 8 studs, so long tunnel walls need the atlas leaks to break it; gauge rims and flange edges show facets up close; cabinet parts are plain plastic shapes without wear.
- Unknown until Studio: direction of the drips on each wall face (MaterialVariant projection), Level 8 look, sorting of transparent details, zero-thickness mesh import, real memory, camera and Listener silhouette checks.
