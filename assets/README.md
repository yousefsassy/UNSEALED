# Assets (Blender source and exports)

Original geometry only. No paid generators, third-party meshes or textures. The place owns the imported result (CLAUDE.md, Ownership boundaries); these files are the source.

| Folder | Holds |
|---|---|
| `blender/` | `.blend` sources (one asset per file, compressed) |
| `export/` | FBX files for the Roblox 3D Importer |

## Conventions
- **Scale:** scene Unit System **None**, so 1 Blender unit = 1 stud. Roblox imports with Scale Unit = Stud (the default), so the sizes carry over 1:1.
- **Axes:** Blender Z up. The asset's front faces **Blender −Y**. Export with Forward **Z** and Up **Y**: the front becomes −Z in the file, which matches the Roblox `LookVector` of the artifact template contract.
- **Pivot:** every object's origin is at the asset's **bottom centre** (0, 0, 0), so the parts stay aligned and the model pivot is the bottom centre.
- **Split:** one mesh per Roblox material, and no more than 4 MeshParts. Object name `<Asset>_<Part>`. Blender material name `<Prefix>_<RobloxMaterial>_<Colour>`, which says which built-in Material and Color to set in Studio. Blender material colours are a preview only and are not exported as textures.
- **Edges:** 1-segment bevels on the large hard-surface pieces only. Smooth by Angle 30°.
- **Preview objects** (lights, camera, floor) live in a `Preview_NotExported` collection and are never exported.

## FBX export settings
`bpy.ops.export_scene.fbx(use_selection=True, object_types={"MESH"}, apply_scale_options="FBX_SCALE_UNITS", axis_forward="Z", axis_up="Y", add_leaf_bones=False, bake_anim=False, path_mode="COPY", embed_textures=False, use_mesh_modifiers=True, mesh_smooth_type="FACE")`

`FBX_SCALE_UNITS` avoids the 100× import scale that the default export causes.

## Assets

### Whispering Radio (M4 pilot)
- Files: `blender/WhisperingRadio.blend` (124 KB), `export/WhisperingRadio.fbx` (40 KB, FBX 7.4 binary).
- Size: 1.6 × 1.0 × 0.7 studs (X × Y × Z in Roblox), the same as the primitive template's Base.
- Triangles: 1,652 in total (budget 2,000).
- Review renders: `docs/screenshots/M4_WhisperingRadio_{front34,rear34,wire}.png`.

| Mesh | Tris | Roblox Material | Color (RGB) | Role |
|---|---|---|---|---|
| `WhisperingRadio_Body` | 756 | Metal | 64, 68, 52 | Casing, corner guards, frame rails, bezel, louvres, panels. **Becomes `Base`** |
| `WhisperingRadio_Trim` | 824 | SmoothPlastic | 26, 27, 25 | Knobs, switches, handle, antenna, feet, grille backing, dial frame, ticks, needle |
| `WhisperingRadio_Dial` | 36 | SmoothPlastic | 138, 128, 96 | Dial face, knob pointer marks |
| `WhisperingRadio_Lamp` | 36 | Neon | 70, 160, 85 | Dim indicator lens |

Restrained wear and supernatural cues: the needle rests past the end of the scale ("a frequency nobody assigned"), and one louvre is bent.

**Imported 2026-12-08 (PROMPT #019, the owner authorized this upload only).** The meshes were uploaded through Studio's official 3D Importer (Home → Import). Creator = **Me**, the owner's Roblox user account. No payment or extra permission was requested.

| MeshPart (template name) | MeshId | Tris (read from the uploaded mesh) |
|---|---|---|
| `Base` (was Body) | `rbxassetid://74475759863634` | 756 |
| `Trim` | `rbxassetid://118867604760239` | 824 |
| `Dial` | `rbxassetid://105263989012508` | 36 |
| `Lamp` | `rbxassetid://80883754009368` | 36 |

**Importer settings:**
- Import to Roblox on.
- Add to Workspace on.
- Set pivot to scene origin on.
- Anchored on.
- World Forward = Front, World Up = Top.
- Scale Unit = Stud, factor 1. The importer read the file as 1.60 × 1.00 × 0.70 with 1,652 polygons.
- Merge Meshes off.

**Template in the place:** `ServerStorage.Artifacts.WhisperingRadio`
- **Base:** PrimaryPart. `Base.PivotOffset` makes the pivot the bottom centre: GetPivot = (0, 0, 0), and the bounding box bottom is at 0.
- **Front:** local −Z (LookVector).
- **Prompt:** the Take `PromptAttachment` and its prompt, copied unchanged from the primitive, at (0, 1.1, 0).
- **Parts:**
  - All parts: Anchored, CanCollide and CanTouch off, CollisionFidelity Box.
  - Only Base has CanQuery on.
  - CastShadow is off on Dial and Lamp.
- **Fallback:** the primitive radio is unchanged in `ServerStorage.ArtifactFallbacks.WhisperingRadio`, outside the folder VaultService reads. To roll back, move it back into `Artifacts`.

**Facing:** the template's front is local −Z. VaultService places it with `CFrame.lookAlong(pedestal top, ArtifactRevealPoint.LookVector)`, and that marker looks +Z world, towards the vault door. So the radio faces the players. Verified in Play: the dial sits 0.31 studs nearer the door than the body.

**Drop orientation:** a drop uses `CFrame.new(floor hit)` with no rotation, so on the floor the radio always faces world −Z. This is existing behaviour and was kept.

### Blind Eye (M4 batch 1): imported
- Files: `blender/BlindEye.blend` (137 KB), `export/BlindEye.fbx` (31 KB). Render: `docs/screenshots/M4_BlindEye_34.png`.
- Size: 1.30 × 0.96 × 0.44 studs (X × Y × Z in Roblox). 692 tris. 3 meshes and 3 materials.
- Design: an eye-shaped obsidian slab with chipped edges, standing in a stepped stone cradle. A glassy almond eyeball bulges from a carved socket. A tall vertical slit pupil crosses a carved iris ring. Faint cold fractures run across the rim and the base.

| Mesh | Tris | Roblox Material | Color (RGB) | Role |
|---|---|---|---|---|
| `BlindEye_Stone` | 432 | Slate | 34, 33, 38 | Slab, socket, iris ring, cradle. **Becomes `Base`** |
| `BlindEye_Eye` | 220 | Glass (Transparency 0) | 16, 16, 20 | Eyeball |
| `BlindEye_Glow` | 40 | Neon | 44, 70, 86 | Slit pupil, fractures (dim cold cyan) |

### Broken Clock (M4 batch 1): imported
- Files: `blender/BrokenClock.blend` (160 KB), `export/BrokenClock.fbx` (51 KB). Render: `docs/screenshots/M4_BrokenClock_34.png`.
- Size: 1.00 × 1.29 × 0.41 studs. 1,406 tris. 4 meshes and 4 materials.
- Design: an antique pocket watch standing on its rim, tilted back 12° so the dial reads from eye height.
  - **Case:** worn case with crown and bow.
  - **Dial:** cracked enamel with a broken-out sector at 7–8 o'clock. One loose shard sits askew, and the movement plate and two gears show through the hole.
  - **Hands:** the hour hand sits at 03:17. The minute hand is too long and slides under the bezel. The second hand is kinked out through the broken crystal.
  - **Crystal:** three shards of it remain.

| Mesh | Tris | Roblox Material | Color (RGB) | Role |
|---|---|---|---|---|
| `BrokenClock_Case` | 1,004 | CorrodedMetal | 124, 100, 60 | Case, crown, bow, movement plate, gears. **Becomes `Base`** |
| `BrokenClock_Dial` | 142 | SmoothPlastic | 168, 158, 132 | Fractured dial and loose shard |
| `BrokenClock_Hands` | 224 | Metal | 30, 30, 32 | Hands, hub, markers, dial cracks |
| `BrokenClock_Glass` | 36 | Glass (Transparency ≈ 0.5) | 190, 200, 205 | Crystal shards |

**Validation of both (local):**
- The FBX binary parse shows Y up, front at −Z, the bottom at y = 0 and centred in X, rotation only (no mirroring), and the same triangle counts as in Blender.
- No degenerate faces or loose vertices.
- Every origin is at the bottom centre.
- Both fit the 3.4 × 3.4 pedestal top.

### Mirror Heart (M4 batch 2): imported
- Files: `blender/MirrorHeart.blend` (126 KB), `export/MirrorHeart.fbx` (57 KB). Render: `docs/screenshots/M4_MirrorHeart_34.png`.
- Size: 0.62 × 1.12 × 0.52 studs (X × Y × Z in Roblox). 1,573 tris. 3 meshes and 3 materials.
- Design: an anatomical heart with its ventricles, atria, aortic arch with three branch stubs, pulmonary trunk and venae cavae.
  - **Shell:** a mosaic of angular dark-silver mirror plates that follows the heart's form. Each plate is tilted slightly, so plates overlap and catch light at different angles.
  - **Damage:** some plates are missing, which exposes the obsidian beneath, and three are lifted away from the surface.
  - **Seams:** dim deep-red seams show through some of the cracks.
  - **Cradle:** the heart rests apex-down in a low obsidian cradle (a chamfered foot, a post under the apex and three claws).

| Mesh | Tris | Roblox Material | Color (RGB) | Role |
|---|---|---|---|---|
| `MirrorHeart_Core` | 889 | Glass (Transparency 0) | 16, 16, 20 | Heart body, atria, vessels, cradle. **Becomes `Base`** |
| `MirrorHeart_Shards` | 636 | Metal | 128, 132, 140 | Mirror plates (flat shaded) |
| `MirrorHeart_Glint` | 48 | Neon | 96, 18, 22 | Fracture seams (dim) |

- Glint strips are single-sided, with normals checked to face outward. Their open edges are by design. The Core's open vessel ends are buried inside the body, so they are not visible.
- Primitive Take prompt height is 1.2, which still clears the model (1.12 tall).

### First Seal (M4 batch 2): imported
- Files: `blender/FirstSeal.blend` (132 KB), `export/FirstSeal.fbx` (71 KB). Render: `docs/screenshots/M4_FirstSeal_34.png`.
- Size: 1.32 × 1.40 × 0.48 studs. 1,834 tris. 4 meshes and 4 materials.
- Design: an ancient upright stone seal (Ø1.3) sunk into a stepped basalt plinth.
  - **Face:** carved in concentric bands with a 9-fold geometric order: a chipped outer rim, a ring of 18 blocks (2 worn away, uneven heights), a pale inlay groove, a band of 9 tapered spokes, and a stepped 9-gon boss.
  - **Fractures:** one crack runs across the whole seal, opened 1.4 cm, with a pale seam visible deep inside it. Iron staples are hammered across the crack. A wedge from the upper right has split along a second crack and pushed forward, out of the face.
  - **White accents:** only the worn inlay arcs and the crack seam.

| Mesh | Tris | Roblox Material | Color (RGB) | Role |
|---|---|---|---|---|
| `FirstSeal_Stone` | 1,608 | Slate | 36, 36, 40 | Seal disc and its three fracture pieces. **Becomes `Base`** |
| `FirstSeal_Plinth` | 88 | Basalt | 30, 29, 28 | Two chamfered steps, one chipped corner |
| `FirstSeal_Staples` | 84 | CorrodedMetal | 70, 58, 46 | Two face staples with rivets, one wrapped over the rim |
| `FirstSeal_Glow` | 54 | Neon | 150, 154, 168 | Worn inlay arcs and the crack seam (pale and dim, not pure `#F2F4FF`) |

- Glow faces are single-sided and face front (−Z in Roblox). The seam ribbon is hidden inside the stone and only shows through the crack.
- The primitive's Take prompt height is 1.0, at the middle of the seal.

**Validation of batch 2 (local, 2026-12-08):**
- FBX binary parse (an independent reader, not Blender): Y up, front −Z, bottom at y = 0, every origin at (0, 0, 0), rotation only (det +1, no mirroring), and the same triangle counts as in Blender.
- No degenerate faces or loose vertices. The two sub-millimetre slivers left by the cuts were welded.
- Every ngon from the cuts was ear-clip triangulated in Blender, so the importer never triangulates a concave face.
- Both fit the 3.4 × 3.4 pedestal top.
- Both renders use the batch-1 review lights plus one extra softbox (`Preview_NotExported`, not exported), so the mirror plates read.

## Batch import (2026-12-08, PROMPT #022)
The owner authorized uploading the mesh components of Blind Eye, Broken Clock, Mirror Heart and First Seal, and nothing else. Same 3D Importer settings as the radio. No payment or extra permission was requested. `MarketplaceService` reports all 14 meshes as owned by the owner's user account (id 9225283024).

| Asset | MeshPart (was) | MeshId (`rbxassetid://`) | Tris (uploaded) |
|---|---|---|---|
| Blind Eye | `Base` (Stone) | 84492219822371 | 432 |
| | `Eye` | 102791706361152 | 220 |
| | `Glow` | 81431157095152 | 40 |
| Broken Clock | `Base` (Case) | 71952428630004 | 1,004 |
| | `Dial` | 77440814886974 | 142 |
| | `Hands` | 117909839893864 | 224 |
| | `Glass` | 103056456073809 | 36 |
| Mirror Heart | `Base` (Core) | 120207484886109 | 889 |
| | `Shards` | 86119708338163 | 636 |
| | `Glint` | 86259551650831 | 48 |
| First Seal | `Base` (Stone) | 138867150892041 | 1,608 |
| | `Plinth` | 127745469099257 | 88 |
| | `Staples` | 88015891869360 | 84 |
| | `Glow` | 107236979754657 | 54 |

- **Templates** in `ServerStorage.Artifacts` follow the radio's contract: bottom-centre pivot, front = −Z, anchored, Box collision, only `Base` queryable. The prompt is copied from the primitive (heights: Eye 0.8, Clock 1.3, Heart 1.2, Seal 1.0). The First Seal keeps the primitive's `Glow` PointLight, now on `Base`.
- **Materials and colours** are as in the tables above. `CastShadow` is off on Neon meshes and on the clock's Dial, Hands and Glass.
- **Fallbacks:** all five primitives are in `ServerStorage.ArtifactFallbacks`, with bottom-centre pivots. To roll one back, swap it with the model of the same name in `Artifacts` (`places/README.md`).
- **Totals:** 5 custom models, 18 uploaded meshes (4 radio + 14 here). Blender `*.blend1` backups are git-ignored.
- **Rebuild:** `places/recovery/M4_Vault_Patch.luau` (offsets and ids).
- **In-game screenshots:** `docs/screenshots/M4_{BlindEye,BrokenClock,MirrorHeart,FirstSeal}_ingame.jpg` (Eye and Clock from the player's view; Heart and Seal close-ups).
- **Known look:** in the vault's red light the Mirror Heart's dim red seams almost disappear, and one mirror plate can flare bright. The Seal's carving reads close up but is flat from a few studs. Geometry is correct; this is lighting.

## The Listener ("The Resonant", M5): uploaded and rigged in the place (#034); all 9 clips uploaded (#035)
Audio (original, procedural; 18 WAVs uploaded in #036, IDs in "Listener audio registry" below): `audio/README.md`. **Status at M5 closure (2026-12-09):** model, texture, rig and all 9 clips uploaded, in the place and owner-accepted; audio accepted by the owner's listening check; machinery WAVs rejected (see the registry note).

- **Files:**
  - `blender/Listener_Blockout.blend`: the approved #031 blockout. Read-only, never saved over.
  - `blender/Listener.blend`: the #032 refined model, approved in #033. Unrigged source, never saved over.
  - `blender/Listener_Rigged.blend` (#033): atlas UVs, baked albedo material, armature, the 6 clips (actions with fake users). Generated, so rebuild it rather than hand-editing the mesh.
  - `textures/Listener_Albedo.png`: 1024² sRGB colour map, original, made locally.
  - `export/Listener.fbx`, `export/Listener_Rig.json`, `export/anim/Listener_<Clip>.rbxmx` (+ `Listener_Clips.json`, the same pose data as JSON).
  - `export/Listener_Textured.fbx` (#034): the same meshes with the albedo embedded (`Listener.fbx` points at a PNG path the importer cannot find). This is the file that was imported.
- **Scripts:**
  - `blender/scripts/listener_refine.py` rebuilds `Listener.blend` from the blockout:
    `blender -b assets/blender/Listener_Blockout.blend --python assets/blender/scripts/listener_refine.py -- assets/blender/Listener.blend`
  - `blender/scripts/listener_review.py <out> <prefix> views,close,light,fp,poses,stats` writes the renders, the measurements and the temporary pose tests. It never saves.
  - Phase 4A, run in this order from the repo root (`blender` = `"C:/Program Files/Blender Foundation/Blender 5.3/blender.exe"`):
    1. `blender -b assets/blender/Listener.blend --python assets/blender/scripts/listener_rig.py -- assets/blender/Listener_Rigged.blend assets/textures/Listener_Albedo.png <review_dir>`: UVs, bake, material, armature. Writes the flat/textured comparison renders.
    2. `blender -b assets/blender/Listener_Rigged.blend --python assets/blender/scripts/listener_anims.py`: keys the clips and saves in place.
    3. `blender -b assets/blender/Listener_Rigged.blend --python assets/blender/scripts/listener_anim_review.py -- <out_dir> measure,frames,rig,hero`: never saves.
    4. `blender -b assets/blender/Listener_Rigged.blend --python assets/blender/scripts/listener_export_rbx.py -- assets/export`: never saves.
    5. (#034) `blender -b assets/blender/Listener_Rigged.blend --python assets/blender/scripts/listener_export_textured.py -- <abs>/assets/export/Listener_Textured.fbx`: never saves.
  - Re-running step 2 is deterministic: in #034 the re-export of the 6 uploaded clips gave identical numbers (only XML referents differ). Export to a scratch folder and copy only new clips, so uploaded sources stay byte-identical.
- **Review sheets:** `docs/screenshots/M5_Listener_refine_*.jpg`.
- **Size:** 8.36 H, half-width 1.48, shoulders 2.91, depth 2.01 studs. 9,132 tris over 15 rigid segments.
- **Placement:** every origin is at the bottom centre (0,0,0), front −Y, no rotation or scale.

| Segment (mesh) | Tris | Joint to parent (empty → Motor6D) | Parent |
|---|---|---|---|
| `Listener_Pelvis` | 860 | Root (HumanoidRootPart, not modelled) | – |
| `Listener_Chest` | 3,740 | `Joint_Waist` → `Waist` (0, 0.422, 4.984) | Pelvis |
| `Listener_Stump` | 608 | `Joint_Neck` → `Neck` (0, 0.415, 7.683) | Chest |
| `Listener_UpperArm_L/R` | 228 | `Joint_Shoulder_*` → `Left/RightShoulder` (±1.33, 0.02, 7.454) | Chest |
| `Listener_Forearm_L/R` | 312 / 276 | `Joint_Elbow_*` → `*Elbow` (±1.38, 0.34, 5.594) | UpperArm |
| `Listener_Hand_L/R` | 492 | `Joint_Wrist_*` → `*Wrist` (±1.34, −0.22, 3.274) | Forearm |
| `Listener_Thigh_L/R` | 240 | `Joint_Hip_*` → `*Hip` (±0.45, 0, 3.824) | Pelvis |
| `Listener_Shin_L/R` | 238 | `Joint_Knee_*` → `*Knee` (±0.55, −0.62, 2.674) | Thigh |
| `Listener_Foot_L/R` | 470 | `Joint_Ankle_*` → `*Ankle` (±0.6, 0.55, 1.254) | Shin |

`L` is the creature's left (Blender +X). Each child segment owns the dark joint ball centred on its pivot.

**Three different transforms (do not mix them up):**
1. **Export reference:** the shared bottom-centre origin (0,0,0). It only keeps the 15 meshes aligned on import ("Set pivot to scene origin").
2. **Articulation pivot:** the empties in `Articulation_Reference_NotExported`, in Blender coordinates. Roblox position = (−x, z, y) for the FBX settings above (front −Y → −Z, up Z → Y; a rotation, det +1).
3. **Motor6D:** after import each MeshPart's `CFrame` sits at its own bounding-box centre, not at the origin. For each joint, build `J = CFrame.new(pivot in Roblox space)` with world-aligned axes, then set `C0 = Part0.CFrame:Inverse() * J` and `C1 = Part1.CFrame:Inverse() * J`, measured from the imported parts. Assigning R15 part names does **not** make an R15 rig, so keep the descriptive names. Roblox treats R15-named parts as an avatar (scaling, default Animate expectations), and this creature has no R15 head or hands.

### Rig (#033, built)
- **Roblox target:** 15 MeshParts plus the existing `HumanoidRootPart` (3×4×2 at floor +4.5, the only collider), 15 Motor6Ds (`Root` + 14), `Humanoid` (RigType R15, HipHeight 2.5, RequiresNeck **false**: there is no Head) with an `Animator`. `ListenerService` keeps driving the Humanoid with `MoveTo` and pathfinding. Other parts: massless, CanCollide, CanTouch and CanQuery off.
- **Why it works without R15 names:** a Pose drives the Motor6D whose Part1 has the Pose's name, under the Pose whose name is Part0 (Roblox Pose docs). The names stay descriptive (`Listener_*`), so Roblox never treats the creature as an R15 avatar.
- **Blender:** armature `Listener_Rig`. Bone `HumanoidRootPart` (head (0,0,2.5), tail (0,0,6.5)) is never keyed. Every other bone has the same name as its mesh, its head on the joint pivot and its tail toward the child. Roll puts local Z toward the front where the bone direction allows. `use_deform` is off, and each mesh is bone-parented with `matrix_parent_inverse` so its rest world matrix is identity. Bone custom properties: `motor6d`, `part0`, `pivot_blender`, `pivot_roblox`. Blender bone parenting is only an authoring convenience: no armature reaches Roblox. The meshes import unrigged and Motor6Ds are built from `Listener_Rig.json`.
- **Units and axes:** 1 unit = 1 stud. Roblox (x, y, z) = (−x, z, y) in Blender terms (rotation, det +1; front −Y → −Z). The creature's left is Blender +X and Roblox −X.
- **C0/C1:** each imported MeshPart sits at its mesh bounding-box centre with world axes. For a joint with pivot p (Roblox), J = CFrame.new(p), C0 = Part0.CFrame⁻¹·J, C1 = Part1.CFrame⁻¹·J. The Root pivot is the HRP centre, so Root C0 = identity. Expected values are in `Listener_Rig.json` (`parts`, `joints`). Recompute them from the parts as actually imported, using the same formula.
- **Pose conversion** (`listener_export_rbx.py`): per frame, S = segment world delta from rest. Δ = S_parent⁻¹·S_child; Pose.CFrame = Motor6D.Transform = J⁻¹·Δ·J, mapped to Roblox axes. It is pure rotation for every joint except Root, which also carries the pelvis bob and drop. One Keyframe per frame, Linear poses, `HumanoidRootPart` pose Weight 0.

| Motor6D | Part0 → Part1 | Pivot (Roblox) |
|---|---|---|
| Root | HumanoidRootPart → Pelvis | (0, 4.5, 0) |
| Waist | Pelvis → Chest | (0, 4.984, 0.422) |
| Neck | Chest → Stump | (0, 7.683, 0.415) |
| Left/RightShoulder | Chest → UpperArm_L/R | (∓1.33, 7.454, 0.02) |
| Left/RightElbow | UpperArm → Forearm | (∓1.38, 5.594, 0.34) |
| Left/RightWrist | Forearm → Hand | (∓1.34, 3.274, −0.22) |
| Left/RightHip | Pelvis → Thigh | (∓0.45, 3.824, 0) |
| Left/RightKnee | Thigh → Shin | (∓0.55, 2.674, −0.62) |
| Left/RightAnkle | Shin → Foot | (∓0.6, 1.254, 0.55) |

### Texture (#033)
- One material per mesh, `Listener_SurfaceAppearance_Albedo` (Principled, roughness 0.85, preview only). In Roblox it becomes a `SurfaceAppearance` with **ColorMap only** (no normal, roughness or metalness maps). Keep MeshPart.Material = Limestone for physical properties.
- UVs: one shared atlas `UVMap` for the 15 meshes. Rasterised check: 0 overlapping pixels, 85.6 px/stud on every mesh, 31 % coverage, ~2.5 px gaps. The island count (~800) is set by the separate shells. 459 sliver faces under 0.0005 stud² are snapped into neighbouring islands.
- Bake: four Cycles EMIT passes, composited in numpy with fixed seeds (`listener_rig.py` §5). Layers: macro tone and warm/cool drift, brown stains, pale mineral crust biased to convex edges, grain, pits, cavity and AO darkening, darker joints (vertex attribute `joint_prox`), desaturated tendons with fibre streaks. No lights are baked. Unused texels are flat bone grey.
- Review: `docs/screenshots/M5_Listener_tex_{flat_vs_textured,closeups,hero,atlas_uv}.jpg`.

### Clips (#033)
Authored by `listener_anims.py` as parameter scripts: upper body by forward kinematics about the pivots, legs by analytic 2-bone IK (feet planted, toe-pivot heel roll). Every frame is keyed linearly at 30 fps. All clips are in place: the HRP bone never moves.

| Clip | Length | Loop | Priority | Notes |
|---|---|---|---|---|
| DormantIdle | 4.0 s | yes | Idle | Folded (pelvis −0.55, chest 40°), 0.6° breath, one restrained hand twitch at 2.6 s |
| Wake | 2.5 s | no | Action | Stump twitch, hips rise before the chest, chest overshoots back, arms lag, stump snaps last; ends in neutral. Marker `Awake` 2.5 |
| Listen | 3.0 s | yes | Action | Rigid; ribcage yawed 10° and scanning ±3°, 6 Hz tremor in 1.5 s pulses |
| PatrolWalk | 0.70 s | yes | Movement | Authored at 7 studs/s. Stride 4.90 per cycle, duty 0.60, toe stance travel 2.94, arm swing ±5°. Markers `Footstep`, `Footstep2` |
| HuntRun | 0.40 s | yes | Movement | Authored at 18 studs/s. Stride 7.2, duty 0.36 (flight phase), pelvis −0.5, total lean ~36°, stump/chest lurch |
| AttackStrike | 1.5 s | no | Action2 | Windup 0–0.8 (right arm back, chest coils), strike 0.8–0.93, hold, recover. Markers `Strike` 0.8, `Extended` 0.93 (cosmetic only) |
| InvestigateWalk (#034) | 0.567 s | yes | Movement | Authored at 10 studs/s (InvestigateSpeed). Duty 0.50, stance travel 2.83, chest leads 15°, forearms half raised. Rate 1.10 at 11 |
| LostSearch (#034) | 3.0 s | yes | Action | Stationary. Abrupt ±18–20° ribcage turns between held scans, stump lags, faint Listen tremor |
| PostKill (#034) | 3.0 s | no | Action | = PostKillPause. Stoops over the body (pelvis −0.5, chest 38°), listens down with a stump twitch, straightens to neutral |

- **Playback speed:** `track:AdjustSpeed(humanoid.WalkSpeed / authored)`. PatrolWalk: 1.0 at 7, 1.29 at 9, 1.43 at 10, 1.57 at 11 (cycle 0.45 s). HuntRun: 1.0 at 18. Damage and attack timing stay in `ListenerService` (windup 0.8 s), and the markers only drive client cosmetics.
- **Measured** (`listener_anim_review.py`, every frame; collisions every 2nd frame):

| Clip | Lateral | Front | Rear | Radial (by) | Top |
|---|---|---|---|---|---|
| DormantIdle | 1.68 | 2.01 | 0.82 | 2.06 (UpperArm_L) | 6.70 |
| Wake | 2.14 | 2.38 | 1.16 | 2.41 (Stump) | 8.36 |
| Listen | 2.00 | 1.82 | 0.95 | 2.42 (Hand_L) | 8.27 |
| PatrolWalk | 1.62 | 2.36 | 2.29 | 2.44 (Foot_R) | 7.93 |
| HuntRun | 1.85 | 2.40 | 1.93 | 2.48 (Foot_R) | 7.06 |
| AttackStrike | 2.81 | **4.99** | 3.04 | 5.17 (Hand_R) | 8.30 |
| InvestigateWalk | 1.76 | 2.36 | 2.26 | 2.44 (Foot_L) | 7.67 |
| LostSearch | 2.17 | 2.02 | 0.90 | 2.27 (Hand_L) | 7.94 |
| PostKill | 1.75 | 2.34 | 0.96 | 2.37 (Stump) | 8.29 |

  - Joint gaps ≤ 2e-6. Floor: lowest point 0.00 in every clip.
  - Foot slip: 0, except the walk's heel roll (one frame at most 1.6 studs/s, mean 0.004 studs per frame).
  - Intersections: 0, except one walk frame where the hip-socket rim grazes the thigh ball 0.323 from the pivot (threshold 0.32).
  - #034 clips: leg reach ≤0.93, 0 intersections, LostSearch/PostKill feet slip 0; InvestigateWalk heel-roll slip mean 0.007 studs per frame.
- **Review media:** `docs/screenshots/M5_Listener_anim_<Clip>.gif` (3/4 + side; locomotion floor scrolls at the gameplay speed), `M5_Listener_anim_sheet_<Clip>.jpg`, `M5_Listener_rig_hierarchy.jpg`.

### Roblox compatibility (#033)
- **Import path:** the FBX imports as 15 plain MeshParts (the M4 path, Rig Type "No Rig"). Motor6Ds are then built by script from `Listener_Rig.json`. The importer's Custom-rig and FBX-animation paths are not used: they were not tested, and testing them needs an upload.
- **Animations:** `.rbxmx` KeyframeSequences (Insert from File). Local preview: `AnimationClipProvider:RegisterAnimationClip` in Studio only. These temporary ids do not work in a published multiplayer game, so each clip needs an Animation upload.
- **Verified:** offline, the joint formula with the exported C0/C1/Poses matches Blender within 2.6e-5 studs (6 clips × 3 times × 15 parts). In Studio Edit mode, on a temporary model (destroyed, never saved), the Animator wrote every Pose into the matching Motor6D.Transform within 1e-5 studs.
- **Untested:** the rig in Play mode with real MeshParts (Edit mode does not move parts); Animation Editor opening the `.rbxmx`; SurfaceAppearance in the facility lights; clip blending; replication.
- **Upload needed later (owner approval):** 15 meshes (one FBX import), 1 image (`Listener_Albedo.png`), 6 animations. FBX import note: the FBX references `Listener_Albedo.png` by file name, so the importer may offer to upload it with the meshes.

| Material (Blender, #032 flat preview, replaced by the atlas in Listener_Rigged.blend) | Roblox Material | Color (RGB) | Where |
|---|---|---|---|
| `Listener_Limestone_BoneGrey` | Limestone | 102, 99, 92 | Bone |
| `Listener_Slate_MineralDark` | Slate | 40, 39, 38 | Joint balls, spine and neck cores, nails and toe tips, rib heads, callus, broken faces, ground pads |
| `Listener_Leather_Tendon` | Leather | 88, 77, 73 | Strings, neck fibres |

The Blender materials are flat colours, with no procedural noise. They preview what per-part Material + Color can show; the Roblox material textures add their own surface detail, which Blender does not render.

**Roblox material strategy: (B) built in #033** (atlas and albedo above):
- **(A) Per-part:** split every segment by material. This gives 32 MeshParts, because each limb segment becomes bone + dark ball. It needs no textures and no image upload.
- **(B, recommended) Baked:** 15 MeshParts and one shared 1024² `SurfaceAppearance` ColorMap, baked from the three flat colours plus ambient occlusion. That halves the part count, darkens recesses and keeps the joints dark. It needs one image upload (owner go-ahead).
- **UV layout:** repacked in #033 (see Texture).
- **Not available:** vertex colours were not relied on (unverified in Roblox), and procedural Blender shaders do not transfer through FBX.

### Roblox import and asset registry (#034)
Uploaded by the owner's account through Studio UI (owner-authorised in #034; the local place has PlaceId 0, so no Open Cloud). Every asset: owner user **9225283024** (OmekKahba1), private, not for sale, no Robux spent. Checked with `MarketplaceService:GetProductInfo` (AssetTypeId 4 Mesh, 1 Image, 24 Animation). The importer created no Model or package asset. No duplicates.

| Asset | Type | Asset ID | Source |
|---|---|---|---|
| Listener_Chest | Mesh | 80285488577477 | `export/Listener_Textured.fbx` |
| Listener_Pelvis | Mesh | 111816033993914 | 〃 |
| Listener_Stump | Mesh | 130125340079210 | 〃 |
| Listener_UpperArm_L / _R | Mesh | 100877699799369 / 76405634224872 | 〃 |
| Listener_Forearm_L / _R | Mesh | 102396499348203 / 113378665563996 | 〃 |
| Listener_Hand_L / _R | Mesh | 101895135445448 / 88432845513243 | 〃 |
| Listener_Thigh_L / _R | Mesh | 107857733547237 / 71473656740047 | 〃 |
| Listener_Shin_L / _R | Mesh | 119769084136163 / 130847545824574 | 〃 |
| Listener_Foot_L / _R | Mesh | 93975954428205 / 86146162648789 | 〃 |
| Albedo (uploaded as `base_color_texture`) | Image 1024² | 86019833973499 | `textures/Listener_Albedo.png`, embedded in the FBX |
| DormantIdle | Animation | 73926342601010 | `export/anim/Listener_DormantIdle.rbxmx` |
| Wake | Animation | 136430036891493 | `export/anim/Listener_Wake.rbxmx` |
| Listen | Animation | 134598650392977 | `export/anim/Listener_Listen.rbxmx` |
| PatrolWalk | Animation | 122229447735779 | `export/anim/Listener_PatrolWalk.rbxmx` |
| HuntRun | Animation | 71006116882243 | `export/anim/Listener_HuntRun.rbxmx` |
| AttackStrike | Animation | 125302290583651 | `export/anim/Listener_AttackStrike.rbxmx` |
| InvestigateWalk (#035) | Animation | 75928787435731 | `export/anim/Listener_InvestigateWalk.rbxmx` |
| LostSearch (#035) | Animation | 79945146586916 | `export/anim/Listener_LostSearch.rbxmx` |
| PostKill (#035) | Animation | 72601594605023 | `export/anim/Listener_PostKill.rbxmx` |

- **3D Importer settings:** Import as model only (Rig Type none), Creator = Me, not a package, Anchored, Set pivot to scene origin, Forward Front, Up Top, Stud ×1, merge meshes off. Importer preview: 2.95 × 8.36 × 2.01, 9,132 polygons, 15 meshes, no warnings.
- **Animation upload:** Explorer → right-click the KeyframeSequence → Save to Roblox → Creator Me, off sale → Save. Upload only after the clip's local Play check.
- **#035 uploads:** before upload, a fresh headless re-export was byte-identical to the repo files, and a Play check on the real rig matched the Blender selftest within 0.0006 studs / 0.07°. The KeyframeSequences were synced temporarily from `tests/_AnimTmp/` (removed afterwards). Owner, type and sale status were checked as above.
- **Material (#035):** Plastic is kept. Limestone over the same TextureID atlas differed from Plastic by only 0.05–0.11 mean luma in identical shots (`docs/screenshots/M5_Listener_material_plastic_vs_limestone.jpg`), so the material has no visible effect here.
- **Texture:** applied as `MeshPart.TextureID` on all 15 (the importer's path; no SurfaceAppearance).

### Rig assembly procedure (#034, place: `ServerStorage.Entities.Listener`)
Place-owned (not Rojo). Re-do in Edit mode only if the template is lost and no checkpoint has it.
**Scripted (#037):** `places/recovery/M5_ListenerRig_Patch.luau` does steps 1-4 (meshes by ID through `AssetService:CreateMeshPartAsync`, the `Listener_Rig.json` positions and pivots, HRP, Humanoid, 15 Motor6Ds). Run on a disposable copy of `UNSEALED_M4_AFTER.rbxl` (no `Entities` folder there; the script makes it): structure and properties matched the production rig; part positions are the JSON's 5 decimals, so Motor6D C0/C1 differ from production by up to 1.1e-5 studs. **Step 5 (Play check of the clips on the rebuilt copy) was not run.**
1. Import `export/Listener_Textured.fbx` with the settings above (or insert the 15 meshes by ID). Keep part offsets: they must match `Listener_Rig.json` `parts` within 1e-5.
2. Clone the placeholder's `HumanoidRootPart` (3×4×2, Transparency 1, CanCollide on, PivotOffset (0, −4.5, 0) so the model pivot is the floor) and `Humanoid` (RigType R15, HipHeight 2.5, RequiresNeck false). Set it as PrimaryPart. No `Animator` in the template: `ListenerAnimation.Attach` creates it on the server after spawn.
3. Every MeshPart: Anchored false, Massless true, CanCollide, CanTouch and CanQuery false, CollisionFidelity Default (as built), CastShadow on, Material Plastic (as imported), PivotOffset = minus its position (the importer's pivot), TextureID = the albedo. HRP: SmoothPlastic, CanTouch false. Humanoid DisplayDistanceType None.
4. For each joint in `Listener_Rig.json` `joints`: Motor6D named `motor6d`, Part0/Part1 as listed, parented to Part1, `J = CFrame.new(pivot)` positioned relative to the assembled pose, `C0 = Part0.CFrame:Inverse() * J`, `C1 = Part1.CFrame:Inverse() * J`, computed from the parts as imported. Root: HRP → Listener_Pelvis, pivot = HRP centre, C0 = identity.
5. Check in Play: one collider (HRP), assembly mass = HRP only, HRP bottom 2.5 above the floor, feet on the floor, network owner nil (server), every clip reproduces `Listener_Rig.json` `selftest` within 0.001 studs.
6. Fallback: the primitive placeholder lives at `ServerStorage.EntityFallbacks.Listener`. To revert, swap it back into `ServerStorage.Entities`. Since #035, `ListenerAnimation.Attach` loads no clips for a body without a `Listener_Pelvis` Motor6D (one warning; no Animator). Tested in Play: the brain still woke and investigated.

### Listener audio registry (Phase 5B, #036)
The 18 original WAVs of `assets/audio/listener/` (SHA-256 list: `assets/audio/listener_sha256.txt`, unchanged by this phase) were uploaded on 2026-12-09 through Studio's Content Manager importer (rights certification, fee 0 Robux, no Open Cloud, nothing published; the local place has PlaceId 0). Every asset: owner user **9225283024** (OmekKahba1), private, one upload each (no duplicates). The same IDs are in `src/shared/Config/ListenerAudio.luau` (recoverable from the repo).

| File | Asset ID |
|---|---|
| Listener_Presence_Loop | 84418336755064 |
| Listener_Wake | 94731647387671 |
| Listener_Listen_Loop | 92154304952496 |
| Listener_Warning | 137756081707806 |
| Listener_Retarget | 73391584238972 |
| Listener_Hunt_Loop | 108229416185166 |
| Listener_Footstep_01 … 06 | 120525242714278 / 138919300753799 / 138792337348133 / 120400307068625 / 118053825837744 / 80318853885125 |
| Listener_Windup | 77108745217351 |
| Listener_Strike_01 … 03 | 129904296644304 / 140109892477193 / 100130385025404 |
| Listener_Lost_Loop | 129628264956772 |
| Listener_PostKill | 78759074499740 |

- Permissions: private assets of the owner's account; no per-experience grant was changed (CLAUDE.md rule 5). They play in local Studio under this account. **Before any publish the owner must grant the experience access** (deployment prerequisite, `docs/ROADMAP.md`; the same check applies to the meshes, image and animations) (and a different account or group owner would need a re-upload).
- **Rejected, not approved for upload:** `assets/audio/machinery/Breaker_Activate.wav`, `Vault_Open.wav` (synthesised by `assets/audio/scripts/machinery_sfx.py`, hashes in `machinery_sha256.txt`). The owner rejected them by ear; real licensed recordings replace them in M7. Kept as research and source only. Not uploaded: player stance footsteps and landing reuse engine sounds (`rbxasset://sounds/action_footsteps_plastic.mp3`, `action_jump_land.mp3`).

### Mourner voice registry (#098)
Eleven WAVs, her spoken lines, uploaded on 2026-12-26 with the owner's yes through Studio's Content Manager importer (rights statement confirmed with the owner's yes, fee 0 Robux, no Open Cloud, nothing published). Owner user 9225283024, AssetTypeId 3, not for sale, not public; all load in Studio with the length of the file. Sources and licences: [inventory](audio/external/INVENTORY.md); what each is for: [HER_VOICE_098](../docs/m8_c1a/HER_VOICE_098.md). **Never upload them again, never put them on the Creator Store** (both licences forbid passing the sounds on). Before any publish the experience needs access, as with the Listener's sounds.

| Asset | Id | File in `prepared/` | Seconds | SHA-256 (start) |
|---|---|---|---|---|
| Mourner_01_Crazy | 70456070269466 | `Self_Crazy` | 5.90 | `4b21f4c9b3590904` |
| Mourner_02_Where | 81324697059384 | `Self_Where` | 8.50 | `1a30565d85d7b64d` |
| Mourner_03_Nerves | 134807351204971 | `Demon_Nerves` | 5.60 | `a7b2f2268d009ae2` |
| Mourner_04_GetOut | 117655670790581 | `Demon_GetOut` | 3.60 | `319fa96147cf5c9f` |
| Mourner_05_ComeOut | 113279112988938 | `Demon_ComeOut` | 5.90 | `237d10cddadd564e` |
| Mourner_06_Wrong | 103945092440705 | `Demon_Wrong` | 4.60 | `f2f6fc0a06677d2e` |
| Mourner_07_Laugh | 93943293809600 | `Demon_Laugh` | 5.20 | `03cd088e28b84feb` |
| Mourner_08_Help | 108414472663750 | `Self_Help` | 6.50 | `9a2db6ee635f25e8` |
| Mourner_09_Worse | 135848715475977 | `Self_Worse` | 5.00 | `601f89e4b5418a79` |
| Mourner_10_CatchFirst | 79569496834416 | `Catch_Ten` | 10.10 | `8ec46fdafbc5583f` |
| Mourner_11_CatchLater | 130852948763069 | `Catch_Short` | 6.10 | `2b2c12f48a20324d` |

## Environment kit (M7-P3 PowerRoom pilot, #068; refined R2, #068B; uploaded and integrated, #069)
Status: built and reviewed in Blender; refined in #068B; **uploaded privately and integrated into `UNSEALED_M7_WORKING.rbxl` in #069** (owner R9), at the in-engine artistic approval gate ([M7_P3_PROPOSAL](../docs/M7_P3_PROPOSAL.md) §15). **#072 material assets (images, v072 meshes):** `textures/roblox_texture_manifest.json` (import in progress). **Asset registry:** `blender/kit/roblox_asset_manifest.json` (14 FBX, 31 mesh IDs, FBX SHA-256, owner, importer settings, validation); not uploaded: Pipe_Straight, Pipe_Elbow90, Conduit Straight / Elbow90 / Box. Placement source: `blender/kit/powerroom_kit_layout.json` (`kit_roblox_layout.py`); place patch: `places/recovery/M7_PowerRoomKit_Patch.luau` (generated by `kit_roblox_patch.py`). The #068 version is archived in `blender/archive/kit_v1_068/`. Art references: the two UNSEALED concept images ([VISUAL_DIRECTION](../docs/VISUAL_DIRECTION.md) §7).
- **Spectator camera:** every kit mesh follows [ARCHITECTURE](../docs/ARCHITECTURE.md) §7 "Camera convention for environment art" (its bounding box must stay out of walkable space).
- **Kit rules on top of the conventions above:** pivot by mounting (floor props bottom centre, wall props the centre of the mounting face, ceiling props top centre, runs on their axis at the segment start); constant world-scale box UVs, 4 studs per UV unit (to confirm in Studio); Blender material `Kit_<RobloxMaterial>_<Key>` from `PALETTE` in `kit_lib.py`, with Roblox Material and Color stored as object properties. In Roblox the meshes are visual only (CanCollide, CanTouch, CanQuery off) and the graybox part they replace stays as the collider.
- **Assets (R2: 19 FBX, 36 meshes; tris per asset):** Switchgear 1,576 (3 meshes), BreakerSurround 164, Transformer 2,432 (Body, Wear, Porcelain, Face), JunctionBox 1,348 (new), Pipe Straight 60, Elbow90 284, FlangeJoint 236, Bracket 184, CableTray Straight 280, Straight8 328 (new), Bend90 1,096, Hanger 212, WallBracket 140, Conduit Straight 112, Elbow90 136, Box 320, Lamp Cage 580, Fluorescent 296 (2 meshes), Pilaster_16 224. Budgets: proposal §6, §13.6, §14.4. Blender-only shader effects vs exported Material + Color: §14.3.
- **Files:** sources `blender/kit/Kit_<Family>.blend` (export collections at the origin, hidden; `Preview_NotExported_Layout` shown), `Kit_Overview_R2.blend`, `PowerRoom_Mockup_R2.blend`, `powerroom_measured.json` (read-only place dump), `stats_<family>.json`, `mockup_report_R2.json`; exports `export/kit/Kit_<Asset>.fbx`; review images `docs/screenshots/M7_P3_kit_refine/` (#068: `M7_P3_kit_pilot/`).
- **Commands** (repo root, `blender` = `"C:/Program Files/Blender Foundation/Blender 5.3/blender.exe"`):
  - `blender -b --factory-startup --python assets/blender/scripts/kit_build.py -- <family>`: build, gate, export and render one family (see the script header).
  - `blender -b --factory-startup --python assets/blender/scripts/kit_overview.py`: all families in one inspection file, neutral overview and hero renders.
  - `blender -b --factory-startup --python assets/blender/scripts/kit_mockup.py` then `python assets/blender/scripts/kit_mockup_post.py`: PowerRoom mockup with the #068 calibration reused, unpowered / powered / flashlight frames, checks, review sheets.


### Composition meshes (#073, 2026-12-19): uploaded privately, in M7_WORKING
`Kit_Valve_v073` (Cast 588 tris, Wheel 216) and `Kit_FeedCables_v073` (T1 Cable 852 and Cast 84; T2 Cable 948 and Tape 132). Source `blender/kit/Kit_Composition_073.blend`, exports `export/kit_v073/`, IDs and hashes in `blender/kit/roblox_asset_manifest.json`. Existing textures only. Build: `blender -b --factory-startup --python assets/blender/scripts/comp_build.py`. Camera clearance: `python assets/blender/scripts/comp_camera.py assets/blender/kit/surface_073.json`. Placement: `places/recovery/M7_PowerRoomComposition_Patch.luau`.

### Corridor and tunnel assets (#075B, 2026-12-20): uploaded and integrated
Inventory, hashes, sizes and asset IDs: `blender/kit/upload_inventory_075B.json`. Gate: `blender/kit/validation_corridors_075B.json`. Design, placement rules and critique: [M7_P3_PROPOSAL_075B](../docs/M7_P3_PROPOSAL_075B.md) §11.
- **Meshes** (`export/kit_v075/`, source `blender/kit/Kit_Corridors_075B.blend`): SteamElbow90 276 tris, SteamElbow45 220, OpenCabinet 1,352 (Shell, Gear, Bare, Door), GaugeBoard 846 (Board, Bare, Face), FieldDetails 24 (12 atlas quads).
- **Textures:** `L1D_DampConcrete` (reuses the uploaded L1 normal), `L9_AgedSteamPipe`, `L10_FieldAtlas`, and its GUI crop `L10_FieldAtlas_ColumnSigns` (`92869386357802`, #075B closeout) for the two junction column signs.
- **Provenance:** `concrete_wall_008` and `rust_coarse_01` (CC0, already in `SOURCE_MANIFEST.json`); atlas drawn by our scripts with Blender's bundled Inter and DejaVu Sans Mono. No new download.

### Lift and antechamber meshes (#076, 2026-12-22): uploaded privately, integrated in M7_WORKING (2026-12-23)
25 meshes, no images. Hashes, sizes and asset IDs: `blender/kit/upload_inventory_076B.json`; source `blender/kit/Kit_LiftSA_076.blend`, exports `export/kit_v076/` (`Kit_TrayHanger_v076.fbx` is the already uploaded hanger 106505867564081, never upload it). Placement: `places/recovery/M7_LiftSA076_Patch.luau`.

## Material library (M7-P3, #071–#072): uploaded and integrated
**Status (#072D, 2026-12-19):** 45 textures and 13 v072 meshes uploaded privately (owner 9225283024, not for sale, not public) and used by the PowerRoom in M7_WORKING; accepted as the production foundation (#073), final room art approval pending. All IDs: `textures/roblox_texture_manifest.json` (`textures`, `meshes_v072`). Never upload them again.

Library v1 (#071) was built and validated headless. Standard: [MATERIAL_STANDARD](../docs/MATERIAL_STANDARD.md) (commands in §7). Results, critique and the #072 plan: [M7_P3_MATERIAL_LIBRARY](../docs/M7_P3_MATERIAL_LIBRARY.md).
- **Scripts** (`blender/scripts/`): `mat_lib.py` (PNG IO, checks), `mat_tile.py` (L1–L4, L6, L7 tiling sets), `mat_marks.py` (L8 atlas), `mat_bake.py` (hero bakes), `mat_audit.py` (UV audit), `mat_board.py` (preview .blend and review board), `mat_validate.py` (all checks, `-- --repro` rebuilds and compares bytes).
- **Outputs:** `textures/library/<Set>/` (tiling sets, L8 atlas + `atlas_layout.json`, `validation_v071.json`); `textures/bakes/<Asset>_v071/` (JunctionBox, Transformer, Switchgear test bakes; `masks/`, `clean/`, `report.json`); `export/kit_v071/Kit_<Asset>_v071.fbx` (re-unwrapped candidates); `blender/materials/` (`Bake_<Asset>_v071.blend`, `Material_Preview_v071.blend`, `uv_audit_v071.json`, `baseline_071.sha256`).
- **Sources:** CC0 Poly Haven scans recorded in `textures/source/SOURCE_MANIFEST.json`; originals in `textures/source/polyhaven/` are git-ignored and reproducible from the manifest. The kit sources in `blender/kit/` are read through library loads and never written.
