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
