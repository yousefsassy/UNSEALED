# M7-P3 external asset study and material pipeline proposal (#070, 2026-12-17) — at the owner's planning approval gate

Research and planning only: nothing in the place, the kit, the code or Roblox changed. It answers why the integrated PowerRoom (#069) looks flat and unfinished next to the Fanix reference, and proposes a bounded material pilot. **Evidence labels:** **[V]** verified here (measured, inspected or read in the place), **[D]** official Roblox documentation (read 2026-12-17), **[I]** inference or professional judgement, not proven.

Sources: the Fanix free sample (`references/external_assets/Fanix_Underground_Facility_Free/`, [SOURCE.md](../references/external_assets/Fanix_Underground_Facility_Free/SOURCE.md)); the owner's 9 reference images (`references/robloxgameimgref/Artistic direction/Fanix_Underground_Facility/`); both itch.io pages; [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §3, §14, §15; the #069 sheets (`docs/screenshots/M7_P3_integration/`); a read-only query of M7_WORKING's Lighting and PowerRoom; Roblox docs (PBR textures, texture specifications, global lighting, `Lighting`, `SurfaceAppearance`, `MaterialVariant`).

## Summary
1. **The gap is surface and value structure, not geometry.** Fanix's props have 108–4,692 tris; ours have 164–2,432 per asset **[V]**. Their perceived quality comes from dark, low-saturation albedo, roughness variation, baked edge wear and contact grime, and readable markings, all baked from CC0 scans by procedural Blender Python: **the same toolchain we already use** **[V, README/CREDITS]**.
2. **Our PowerRoom uses no textures at all:** 0 SurfaceAppearances, 0 MaterialVariants, one built-in Material and flat Color per mesh **[V]**. Every equipment face is one uniform value, so nothing tells the eye "old, used, heavy".
3. **Roblox renders flatter than the mockup mainly because of a flat global Ambient** (76,82,94) that lights every surface equally, with no ambient occlusion and no indirect bounce, plus range-based light falloff and different tone mapping **[V values; D Ambient semantics; I weighting]**. The Blender mockup has AO and soft GI, so it promised contrast that Roblox cannot produce from lighting alone. **Contrast has to be authored into the textures** (baked AO, grime, dark crevices).
4. **Recommendation:** build an original UNSEALED material library in Blender (CC0 Poly Haven scans × procedural masks → baked PBR), deliver it as **MaterialVariants for architecture** and **SurfaceAppearance sets (TintMask paint) for hero equipment**, and judge everything in Roblox captures. Pilot it on the PowerRoom only.
5. **The Fanix sample is useful as a technical reference. Its licence would allow in-game use, but we should not use it in M7:** it is generic, not UNSEALED's identity, it is only 5 props, and our pipeline can reproduce the technique with our own material.

## 1. External sample inventory and licence assessment
### 1.1 Files (verified [V])
The owner's ZIP (57.3 MB, SHA-256 `1189f734…18e2a`) was copied to `original_archives/` and extracted to `extracted/` (74 files, identical to the owner's Desktop folder). The archive was listed before extraction: there are no path traversals, scripts or executables. The `.blend` has no text datablocks and was opened only with `--disable-autoexec`. Binaries are git-ignored.

| Group | Files | Purpose |
|---|---|---|
| Docs | `README.txt`, `LICENSE.txt`, `CREDITS.txt`, `props.csv`, `manifest.json` | Specs, import steps (Roblox, Unity, UE5, Godot, Blender), licence, CC0 sources, per-prop tris, size, pivot and parts |
| Blender source | `Blender/UndergroundFacilityProps_FreeSample.blend` (Blender 5.2) | 7 collections: one per family (Crates, Lights, Pipes, Signs) plus hidden-render LOD1 collections; textures linked from `../Textures` |
| Models | `FBX/<Prop>.fbx` ×5, `FBX/LOD1/*_LOD1.fbx` ×4, `GLB/<Prop>.glb` ×5 | FBX: Forward −Z, Up Y, FBX All scaling, textures not embedded. GLB: 1024 JPEG textures embedded |
| Textures (master) | `Textures/UFP_<Family>_<Map>.png`, 4 families × 5–6 maps, 2048² | BaseColor (sRGB, "light AO baked in"), Normal (OpenGL +Y), Roughness, Metallic, AO, Emissive (Lights, Signs) |
| Textures (targets) | `Textures/Roblox_1024/` (same maps at 1024; mean abs diff to the master 0.11–0.14/255: a plain downscale), `Textures/Unity/*_MetallicSmoothness.png` | Engine-specific copies |
| Previews | 5 JPG renders, `contact_sheet.png` | Marketing renders |

**Important finding:** the sample ships the **full-pack family atlases**. The 5 sample props use only 2.4–10.5 % of each atlas; the rest holds the islands of about 80 other props (sector signs, hazard stripes, lockers, crates) **[V, UV overlay `analysis/uv_atlas_overlay.png`]**.

### 1.2 Licence assessment
- **Permitted [V, LICENSE.txt and both store pages]:** use in commercial and non-commercial projects, "Roblox experiences" named explicitly, modified or unmodified. Credit optional.
- **Forbidden:** redistributing the files (alone, in packs, as Creator Store free models, NFTs) and AI training. Our inspection is not training **[I]**.
- **Git:** the repo is private, but committing the files would still copy third-party binaries into a hosted service. The licence doesn't address private storage, so treat it as not allowed unless the owner decides otherwise. Done: `.gitignore` excludes `original_archives/`, `extracted/` and `analysis/`; only `SOURCE.md` and our `inspection/` scripts are tracked.
- **Roblox:** a private upload used only inside UNSEALED appears permitted **[I]**. A model or package that others can take (Creator Store, public packages, "copy allowed" places) would be redistribution. Never publish one.
- **Reference images:** the 9 PNGs in `references/robloxgameimgref/.../Fanix_Underground_Facility/` are the creator's marketing renders (copyright). They are untracked today; whether to commit them is the owner's decision (§10, Q2).
- **Verdict:** **technical reference: yes. Licensed game asset: legally possible, not recommended for M7** (generic look, identity risk, only 5 props). Reconsider case by case in the MVP only (e.g. barrels or crates for set dressing), with the owner's approval per asset.

## 2. Technical breakdown of the supplied assets (headless Blender + PIL, [V])
Scripts: `inspection/blend_inspect.py` (read-only, run with `-b --factory-startup --disable-autoexec`) and `inspection/texture_stats.py`. Output: `analysis/blend_inspection.json`.

| Prop | Tris LOD0 / LOD1 | Size (m) | Parts | Texel density (px/m @2048 → px/stud @Roblox 1024) | Edges < 6 mm (bevel faces) |
|---|---|---|---|---|---|
| Pipe_Valve_Wheel | 3,980 + 712 handle / 1,989 + 356 | 1.00 × 0.33 × 0.86 | body + spinning handle (pivot on stem) | 404 → 57 | 536 + 32 |
| Barrel_Rusty | 1,592 / 796 | 0.60 × 0.60 × 0.88 | 1 | 188 → 26 | 120 |
| Crate_Wood_Small | 1,482 / 740 | 0.64 × 0.54 × 0.45 | 1 | 184 → 26 | 1,116 |
| Light_Cage_Wall | 1,012 + 140 glow / 505 + 70 | 0.22 × 0.20 × 0.22 | housing + `_Glow` child | 589 → 82 | 696 |
| Sign_Danger_HighVoltage | 108 | 0.40 × 0.007 × 0.50 | 1 | 752 → 105 | 104 |

- **Mesh and pivots:** fully triangulated, one UV map, 0–1 space, no modifiers, identity transforms, all faces smooth-shaded with **custom split normals** (weighted normals) and hard edges marked (422–1,744 sharp edges). Pivots as documented: floor props at the footprint centre, wall props on the wall plane, the pipe at its inlet port. Moving and glowing parts are separate child objects (Roblox: separate MeshParts).
- **Edge treatment:** real geometric micro-bevels (many faces with edges under 6 mm) plus weighted normals, so edges catch light. The crate is bevelled on every plank (1,116 small faces). LOD1 halves tris mainly by dropping bevel rings.
- **Materials:** one Principled BSDF per family (Crates, Lights, Pipes, Signs). Base Color, Roughness, Metallic, Normal (via Normal Map node) and Emissive (strength 8 on Lights, 4 on Signs) are wired. **The AO map is not wired in Blender:** it is already multiplied into BaseColor ("light AO baked in").
- **Texture statistics, measured only inside each prop's UV islands:**

| Family | BaseColor median linear luminance (p5/p95) | Roughness median (p5/p95), 0–255 | Metallic | Normal map spread (B channel sd) |
|---|---|---|---|---|
| Crates (rusty drum, wood) | **0.040** (0.021/0.088) | 220 (151/227) | 94 % binary; metal only where paint is lost | 52 (strong) |
| Pipes (painted valve) | **0.031** (0.015/0.055) | 192 (150/223) | 75 % binary | 27 |
| Lights (housing + glow) | 0.031 (0.018/0.923 = lens) | 158 (64/215) | 62 % binary | 7 |
| Signs | 0.138 (0.030/0.521) | 153 (117/179) | 91 % binary | 18 |

- **What these numbers mean:** painted metal sits at about **0.03–0.04 linear albedo** (sRGB ≈ 50–56/255), roughness is high (0.6–0.87) but always varied, and metalness appears only where wear exposes bare steel. Our PowerRoom colours are 2–5× brighter (JunctionBox body `#74766F` ≈ 0.17 linear, transformer `#68725F` ≈ 0.15, switchgear ≈ 0.09–0.10) **[V]**. That partly explains "bright, clean, new" (G3). Built-in Roblox materials add their own texture over Color, so this is indicative, not a 1:1 comparison **[I]**.
- **Atlas strategy:** each family is **one 2048 atlas of uniquely baked islands** (no tiling, no trim sheet), shared by all props of the family, so the whole family uses one material. The trade-off: large props get low texel density (the drum is 26 px/stud at Roblox 1024, blurry up close) while signs get 105 px/stud. Modular walls and floors in the full pack use tiling world-scaled textures instead (README).
- **Weathering technique (visible in the atlases):** paint layers with chipped edges revealing rust and metal; rust bands at flanges and the drum's base and rim; grime darkening toward the bottom; scan-derived roughness and normal detail; label artwork with worn edges. This is consistent with masks (AO, curvature, height) driving blends of the CC0 scans **[I: the scripts aren't shipped; CREDITS lists 12 Poly Haven scans]**.
- **Optimisation choices:** one material per family (fewer textures), LOD1 at about 50 %, glow split into its own mesh, 1024 copies for Roblox. **Our own critique:** packing a whole family into one 2048 atlas is wrong for Roblox when only a few of its props are used, because you pay for the whole texture. A 1024 cap on a shared atlas starves large props. Prefer per-asset or per-small-family sets sized by screen size (§9).

## 3. Artistic analysis of the reference facility
The 9 images are marketing renders. Their soft indirect light, contact shadows, haze and specular floors show a path-traced or high-end real-time render, **not Roblox** **[I; the store pages don't name the renderer]**. Treat them as targets for material and composition, never for exposure or GI.

What makes them convincing, ranked by contribution **[I, from inspection of the images]**:
1. **Value and colour hierarchy.** Large surfaces are dark, low-saturation neutrals (concrete grey, desaturated teal-green dado, gunmetal). Saturation goes only to **small, functional accents**: red barrels, a yellow handrail, hazard stripes, an extinguisher, a sector letter, a red alarm. The eye lands where the story is.
2. **Material breakup at three scales.** Macro: the two-tone wall (a darker painted dado about a third of the wall height with a thin separating stripe), floor wear paths, dirt gradients at the wall base. Meso: formwork tie holes in the concrete, panel seams, bolts, louvres, flanges. Micro: scanned roughness and normal detail, so specular highlights break up instead of sliding across flat paint.
3. **Edge wear and contact grime that follow the geometry.** Chipped paint on convex edges, rust where water would sit (flanges, drum rims, bases), darkening where objects meet the floor. This is what sells weight and age.
4. **Readable graphic markings.** Sector boards, level signs, hazard plates, direction arrows, stencilled crate codes. They give scale, place and narrative. Ours: blank white label plates and a blank dial face, the strongest "unfinished" signal (G3).
5. **Motivated, sparse lighting with a colour accent.** One or two fluorescent sources per space, falloff into real darkness, one saturated accent at the end of a sightline (the red corridor light, the red alarm in the machine room, green tanks in the lab). Warm/cool contrast is mild.
6. **Dense ceiling services, clear floors.** Pipe bundles, trays and ducts fill the ceiling and upper walls; the floor stays mostly empty with props against the walls. Debris is clustered at one storytelling spot (a collapsed ceiling, a broken light), not spread evenly.
7. **Environmental storytelling by state:** doors ajar, a cabinet open, a fallen panel, a cart left mid-corridor. Few objects, each with a reason.

**Not responsible:** polygon count (comparable to ours) or brightness (the images are dark overall). Elements that **don't fit UNSEALED** and should not be copied: the generic "sci-fi bunker" sign vocabulary (Sector A/B/C, radiation trefoils, biohazard bins), bright red-on-white danger plates as the dominant accent, glowing specimen tanks. UNSEALED's identity is "Sealed mid-shift", a Cold-War utility facility (M7_P3_PROPOSAL §3).

At gameplay distances (3–15 studs, first person), what still reads is (1), (2) macro, (3) and (4). Micro detail only matters within about 3 studs, under the flashlight. **[I]**

## 4. Quality-gap analysis against UNSEALED
### 4.1 What we already do well [V, #069 sheets]
- **Composition and silhouette:** substation layout, transformer fins, switchgear row, converging cable trays, pilaster rhythm. The room reads as a real place (§15.3).
- **Lighting identity:** one amber task key with shadows, cold tube after power, a lighting hierarchy and budgets per room (approved F1–F3).
- **Objective readability:** junction lamps and breaker are the focal points; collision, prompts and navigation are unaffected by the kit.
- **Pipeline discipline:** reproducible headless Blender, layout JSON, an idempotent patch with exact revert, a performance A/B. The kit cost about +0.1–0.4 ms render CPU at 60 FPS.
- **Geometry budget:** 23.8k tris for the room, in line with the reference's per-prop density.

### 4.2 What is missing
| Gap | Evidence | Fix (layer) |
|---|---|---|
| No surface variation: one value and one roughness per mesh | 0 SurfaceAppearance, 0 MaterialVariant **[V]** | Baked PBR (§5) |
| Albedo too bright and clean on equipment | JunctionBox ≈ 0.17 linear vs reference paint 0.03–0.04 | Darker base paint plus wear and grime layers; don't just darken the flat colour |
| No contact shadow or AO | Flat Ambient, no SSAO in Roblox **[D/I]** | Baked AO in textures; contact-shadow decals under heavy equipment |
| Rust reads bright orange | CorrodedMetal `#2F2A24` stays orange in engine (G4) **[V]** | Rust as authored texture (SurfaceAppearance), not the built-in CorrodedMetal |
| Saturated band dominates | `#3B5242` Concrete on 7 bands and pilaster lifts **[V]** (G2) | Desaturated, darker, worn dado MaterialVariant with a thin dark separator stripe |
| Blank labels and dial | JunctionBox labels SmoothPlastic `#C8C4B4` **[V]** | Original markings atlas (§6.3) |
| Unpowered lenses glow | Neon on lens parts **[V]** | Emissive mask with scriptable `EmissiveStrength` **[D]**: a code change, so deferred (§8) |
| Concrete is generic | Built-in Concrete on all walls | Custom concrete MaterialVariant (formwork panels, tie holes, staining) |

### 4.3 Why Roblox looks flatter than the Blender mockup
| Cause | Evidence | Weight |
|---|---|---|
| **Flat global Ambient.** `Ambient = OutdoorAmbient = (76,82,94)` adds the same light to every surface, whether in a corner, under the switchgear or in the open. In Blender the ambient is occluded (AO, GI), so corners darken. | Values **[V]**; semantics **[D]**: Ambient applies to sky-occluded areas, sky occlusion is voxel-based at 4×4×4 studs, so nothing inside a room is occluded more finely than that | **High [I]** |
| **Exposure +0.35** lifts the shadows further | **[V]** | Medium **[I]** |
| **Light falloff:** Roblox lights fade to zero at `Range`; Blender uses inverse-square. Roblox pools are broader and flatter, and Blender's hot centre and deep edge are lost | §14.6 **[V]** | Medium |
| **No indirect bounce** (no GI or colour bleeding from local lights) | Roblox has no runtime GI for local lights **[I]**; the docs describe only sky/environment diffuse **[D]** | Medium |
| **Tone mapping:** Blender (Filmic/AgX) compresses highlights and desaturates; Roblox uses its own fixed tonemapper, with only ColorCorrection available | **[I]** | Medium (warm pools look less rich) |
| **Materials:** the mockup's noise, bump and roughness breakup was Blender-only (§14.3). Roblox shows flat Color × the built-in material texture | **[V]** | **High** |
| **Quality level:** at Level 8, local-light shadows and the flashlight are much weaker | flashlight luma 0.58 at L8, 30.14 at L21 **[V]** | High on low settings |
| `EnvironmentSpecularScale` 0.3: metalness has no effect at 0, and the docs recommend 1 with Ambient 0 for realistic metal **[D]**; underground the environment map is dark night sky | **[D]/[I]** | Low–medium (metals look dull) |

**Consequence for method:** Blender is the **authoring** tool (geometry, bakes); **Roblox captures are the only judge** of appearance. Future mockups shouldn't use AO, GI or soft shadows that Roblox lacks. Use a "Roblox-proxy" Blender preview (EEVEE, AO off, no raytracing, flat world colour at the Ambient value) only to catch gross errors.

### 4.4 Upgrade, don't rebuild
The R2 geometry is sound (§4.1) **[V]**. Upgrading needs (a) clean, non-overlapping UVs on hero meshes for unique bakes, (b) re-export with tangents, (c) a re-upload of changed meshes (UV edits change the mesh asset), (d) SurfaceAppearance plus MaterialVariant assignment in the patch script. Native Parts (bands, pipe and conduit cylinders) take MaterialVariants directly. **No layout, collider, prompt or light change is needed.** Risk: current UVs were authored for built-in tiling at 4 studs per UV unit (§14.7), not unique bakes. The audit in pilot step 1 decides per asset whether to re-unwrap.

## 5. Recommended Blender-to-Roblox material pipeline
### 5.1 Two delivery paths
| Surface type | Roblox mechanism | Why |
|---|---|---|
| **Architecture** (walls, dado band, floors, ceilings, pilasters, plain pipes and conduits) | **MaterialVariant** in MaterialService, assigned **per part** with `BasePart.MaterialVariant` (no global `BaseMaterial` override, so other rooms are untouched until approved) | Tiling at `StudsPerTile` **[D]**; works on native Parts; one texture set shared across the facility; colour per part via `Color` |
| **Hero equipment** (JunctionBox, transformers, switchgear, cage lamps, trays) | **SurfaceAppearance** with unique baked maps; `AlphaMode = TintMask` so `SurfaceAppearance.Color` tints only the painted areas **[D]** | Baked AO, edge wear and grime need unique UVs; TintMask keeps the per-instance switchgear tints while rust and bare metal stay untinted; `SurfaceAppearance.Color` tinting costs nothing at runtime **[D]** |
| **Markings** (plates, stencils, hazard stripes, dial faces, tags) | Baked into the hero sets where they are fixed; a small shared **Markings** set on thin quads where they repeat | Real legibility without new geometry |
| **Lit lenses** (later) | SurfaceAppearance emissive mask; `EmissiveStrength`/`EmissiveTint` are script-writable **[D]** | Would let power state dim lenses; needs a code change, so deferred |

### 5.2 Authoring (headless Blender, one reusable script)
1. **Inputs:** our meshes; CC0 Poly Haven scans (painted metal, rust, concrete, grime), downloaded with the owner's approval and stored with their licence note in `assets/textures/source/`; procedural masks from our geometry.
2. **Masks:** baked AO (Cycles), convexity/edge (pointiness or bevel-normal difference), height gradient (object Z), top-facing (normal Z for dust), drip direction (below bolts and flanges).
3. **Layer stack per material:** base paint (dark, desaturated) → edge chips revealing primer/steel (metal 1) → rust in cavities, flanges and bases → grime gradient at the bottom 10–20 % → dust on tops → markings. Roughness and normal come from the scans, modulated by the same masks.
4. **Bake** to BaseColor (AO multiplied in lightly, like Fanix), Normal (OpenGL), Roughness, Metalness; plus an alpha channel = paint mask for TintMask.
5. **Validate programmatically before looking:** map sizes, value ranges (albedo median 0.03–0.08 linear for painted metal; dielectric ≥ 0.02), metalness mostly binary, normal mean ≈ (128,128,255), texel density per asset, UV overlap 0. Then one batched contact sheet per batch.
6. **Export:** FBX with tangents; PNGs at Roblox size (1024 colour and normal; roughness and metalness 512–1024).

### 5.3 Rendering facts to design around [D unless marked]
- SurfaceAppearance maps can't be changed by scripts at runtime, except `Color`, `EmissiveStrength` and `EmissiveTint`. Plan power-state effects on lights and those properties only.
- Roblox supports only OpenGL tangent-space normal maps; meshes must carry tangents.
- Roughness: Roblox's Fresnel can add unexpected specular at grazing angles; the docs suggest about +0.1 roughness to compensate.
- Texture size: the specification page says both "up to 4096×4096" and "maximum 1024×1024 pixel spaces for texture maps", which conflict. **Plan for 1024 and test larger only if needed.** Roblox may downsample under memory pressure; textures stream in low-res first.
- Built-in materials: Parts show 1024 px per 8 studs (128 px/stud). That is the density our architecture variants should match so custom and built-in surfaces sit together.
- Graphics quality: SurfaceAppearance detail and local lighting vary with quality level **[D: the class page advises previewing at several levels]**. Every capture set includes Level 8 (default-ish), 10 and 21.

### 5.4 Production time and token cost [I]
- One-time: bake toolkit plus 6–8 library materials, about 2 sessions.
- Per hero asset afterwards: mask parameters, bake and validate, about 0.25–0.5 session; 2–3 visual checks per asset, batched.
- In-engine: one upload batch and one patch per room; captures reuse `M7_KitCaptureHelpers.luau`.
- Token savers: programmatic validation first, contact sheets, no per-angle captures, a 768 px default (full size only for label legibility).

## 5A. Lighting, rendering and atmosphere study
Columns: **Fanix** = visible in the references (E = evidence, I = inference); **Blender** = native support; **Roblox** = N native, P partial, B by baking, A approximation, X none; **M7** = appropriate now. All Roblox costs are [I] unless measured.

| Technique | Contribution | Fanix | Blender | Roblox | Efficient UNSEALED approach; cost | M7 |
|---|---|---|---|---|---|---|
| Ambient occlusion / contact shadows | Grounds objects, gives corners depth | E (dark junctions, under props) | N (AO, raytracing) | **B/A** (no SSAO; voxel sky occlusion only at 4 studs) | Bake AO into BaseColor; soft dark decals under equipment and at wall–floor junctions; zero runtime cost beyond a texture | **Yes** |
| GI, bounce, colour bleeding | Fills shadows with tinted light; ties colours together | E (soft fill, green tint in the lab) | N (Cycles) | **A** | One dim non-shadow PointLight per key pool, coloured by the lit surface (warm off the floor); already allowed by the "Bounce" rule (§3); about one extra light per room | Yes (PowerRoom only) |
| Volumetric shafts, scattering | Shapes light, adds depth | I (light haze) | N (volume) | **A** (Atmosphere is global; no per-light volumetrics) | Optional: a faint Beam or ParticleEmitter dust cone in the task lamp; cost scales with quality; must not hide objectives | Defer |
| Falloff, range, cone | Separates pools from darkness | E | N (inverse-square) | N (range-based) | Tighten SpotLight cones and Range on keys; prefer several small pools to one broad wash | Tuning only, inside budgets |
| Soft shadows, penumbra, bias | Realism, softness | E | N | P (`ShadowSoftness` global 0.2; shadow maps for local lights in Realistic) | Keep 1–2 shadowed lights per room; consider a softness A/B globally (affects all rooms) | Evaluate, gated |
| Practical, motivated sources | Believability, wayfinding | E | — | N | Existing rule (§3); make the fixture read as the source (emissive lens, housing) | Yes (existing) |
| Key, fill, accent, rim | Hierarchy, silhouettes | E (red accent at sightline end) | — | N | Existing hierarchy plus one backlight per hunting room (Listener silhouette) | Yes (existing) |
| Chiaroscuro, negative space | Horror, focus | E | — | N | Lower the flat Ambient and Exposure only after materials, by A/B; keep the navigation floor readable | Gated (global) |
| Colour temperature contrast | Depth, mood | E (cool fill, warm practicals) | N | N | Existing amber/cyan/red code; desaturate the band so light colour carries hue | Yes |
| PBR (metal/rough) | Correct response under every light | E | N | **N** (SurfaceAppearance, MaterialVariant) | §5 | **Yes** |
| Specular, Fresnel | Reads material type | E (floor, metal sheen) | N | N (env specular depends on `EnvironmentSpecularScale`; local-light specular in Realistic) | Roughness variation does most of the work; evaluate ESS 0.3 → 0.5 in the A/B | Evaluate |
| Roughness variation, micro-surface | Breaks up highlights, "real" | E | N | N (maps) | Scan-based roughness in every library material | **Yes** |
| Normal maps | Bolts, seams, pitting without tris | E | N | N (OpenGL, tangents) | Baked from scans plus high-poly details where cheap | **Yes** |
| Edge wear, chipped paint, oxidation, grime | Age, weight, story | E | N (masks, bake) | **B** | Mask stack (§5.2) | **Yes** |
| Emissive vs illumination | Lamps that look lit and light the scene | E | N (emission lights the scene in Cycles) | P (emissive and Neon don't light the scene; a Light object does) **[D/I]** | Always pair an emissive lens with a Light; emissive mask for labels and lenses later | Partly (pair already exists) |
| SSS, caustics | Skin, liquids | — | N | X | Not relevant to the facility | No |
| Exposure, dynamic range | Mood | E (dark) | N | P (`ExposureCompensation`, global) | A/B 0.35 → 0.1–0.2 after materials | Gated |
| Tone mapping, grading | Cohesion | E | N (view transform) | P (ColorCorrection only) | Keep the Grade; maybe a mild tint shift; no per-room grading without code | Minor |
| Bloom | Lamps glow | E | N | N (threshold 1.4) | Keep; emissive strengths authored to clear the threshold only on lit lenses | Yes (existing) |
| Atmospheric perspective, haze | Depth in long views | E (corridor depth) | N | P (global Atmosphere) | Existing values; local haze only through particles | Existing |
| Hierarchy, silhouette separation | Readability | E | — | N | Dark backgrounds with mid-value equipment and bright lamps; the JunctionBox must not be the brightest *surface* | **Yes** |

**Flashlight across quality levels [V measured, I cause]:** cabinet luma from the flashlight alone is 0.58 at Level 8, 7.71 at 10 and 30.14 at 21. The likely cause is that lower levels fall back to coarse voxel-based lighting for local lights (4-stud voxels per the Lighting docs **[D]**), which under-represents a narrow camera-attached spot **[I]**. The owner accepted it (#069). A **separate optional investigation** (§8, step 8) could measure Levels 1–21 and test compensations that need no code (beam Angle, Range) and one that does (per-level Brightness via the client's saved quality level, so a gameplay-code gate). It should not block the material pilot.

### 5A.1 Reusable lighting and material methodology for the six rooms
1. **Materials first, at the current lighting.** Darker, varied albedo plus baked AO restores contrast without touching global Lighting.
2. **Then one facility-wide A/B** (gated, global): Ambient −15–30 %, Exposure 0.35 → 0.15–0.25, ESS 0.3 → 0.5, ShadowSoftness. Captures in all six rooms at L8, L10 and L21, plus the Listener silhouette check and the navigation readability check.
3. **Per room:** one key (unchanged), at most one bounce fill coloured by its surface, one accent at the end of a sightline, the flashlight for detail. No new shadowed lights (budgets unchanged).
4. **Shared library + room accent:** every room uses the same concrete, floor, paint and metal set; identity comes from one or two room-specific materials and the light colour:

| Room | Shared base | Room-specific accent material |
|---|---|---|
| PowerRoom | Concrete, floor, dado, painted steel | Transformer paint (aged grey-green), electrical markings |
| MainCorridor | same | Cabinet paint, corridor stencils and arrows |
| ServiceTunnel | same, wetter grime | Damp concrete variant, rust-brown steam pipe |
| SecurityAntechamber | same | Cleaner institutional paint, booth and locker steel |
| FreightElevator | same | Heavy rust and steel plate (lift cage) |
| VaultChamber | same | Machined steel for the door; frost "too regular" detail later |

## 6. Proposed reusable material library (v1; all original, built from CC0 scans)
| # | Material | Delivery | Base (CC0 candidates, from Fanix CREDITS and Poly Haven) | Notes |
|---|---|---|---|---|
| L1 | **Concrete wall (formwork)** | MaterialVariant (Concrete), StudsPerTile ≈ 8–12 | `concrete_wall_008`, `rough_concrete` + our tie-hole grid | Low-contrast panels and tie holes; vertical staining |
| L2 | **Painted dado band** | MaterialVariant (Concrete or SmoothPlastic) | `painted_concrete` | Desaturated grey-green (start near `#3A443D`, chroma well below `#3B5242`), scuffs, a darker bottom edge; separator stripe as a thin dark Part or in the tile |
| L3 | **Floor concrete, worn** | MaterialVariant (Slate) | `concrete_floor_worn_001` | Dirt toward walls; floors stay primitive (noise probe unaffected) |
| L4 | **Ceiling concrete** | MaterialVariant (Concrete) | L1, darker | Soot near lamps (optional) |
| L5 | **Painted steel, equipment** | SurfaceAppearance, TintMask | `metal_plate`, `green_metal_rust` | Grey-green base tinted per instance; chips, edge wear, bottom grime |
| L6 | **Rust, dark** | Inside L5 and hardware bakes | `rust_coarse_01`, `rusty_metal_02` | Brown-black, low saturation; replaces CorrodedMetal on skids and hardware |
| L7 | **Galvanised and bare steel** | MaterialVariant (Metal) | `metal_plate_02` | Trays, conduits, brackets, the WallPipe |
| L8 | **Markings atlas** | SurfaceAppearance (shared, 1024) | Our own vector art (OFL fonts) | Equipment IDs, load schedule, dial faces, hazard stripes, lockout tag; wording needs the owner's approval (Q10) |

Reuse across the other five rooms: L1–L4, L7 and L8 directly; L5 with new tints; per-room accents listed in §5A.1.

## 7. Prioritised PowerRoom improvement plan (pilot scope)
| Priority | Item | Change | Resolves |
|---|---|---|---|
| P1 | **Dado band** | L2 on the 7 bands and the pilaster band lifts; add a thin dark separator stripe if it reads | G2 |
| P1 | **JunctionBox** | Unique bake: darker paint (target median ≈ 0.06–0.08 linear), edge wear, grime under the canopy and on the door bottoms, real legend plates, a dial face, a schedule card, a warning plate. Lamps and ammeter untouched | G3 |
| P1 | **Transformers** | Unique bake shared by T1/T2 with TintMask; dark rust on the skid, bolts and conduit hubs via L6; remove the CorrodedMetal Wear mesh or re-map it to L6 | G4 |
| P2 | **Switchgear** | One bake for 4 instances; TintMask keeps the 4 approved tints; door-handle wear, louvre grime, ID plates | Consistency |
| P2 | **Walls, floor, ceiling** | L1, L3, L4 on room Parts (graybox shells) | Material richness |
| P2 | **Contact shadows** | Soft dark decals or quads under T1, T2, the switchgear row and the JunctionBox; wall–floor grime strip | Flatness |
| P3 | Trays, conduits, brackets, WallPipe | L7 | Cohesion |
| P3 | Cage lamps, fluorescent housings | Small bake (dirty lens rim, housing grime) | Polish |
| — | Storytelling (wording from the owner) | Lockout tag on the main breaker, a load-schedule card, a stencilled "T1 / T2" and voltage, a maintenance date, a chalk tally near the JunctionBox | Story |

**Not in the pilot:** new geometry or rooms, light changes (except, at most, one bounce fill and only after approval), global Lighting, gameplay code (the emissive power state), spectator lamp fixes (G5), Fanix assets.

### 7.1 Acceptance criteria (proposed)
**Artistic (owner-judged; numbers are diagnostics, never gates):**
- The band no longer reads as the dominant hue in V1b–V4 (diagnostic: band chroma in captures ≤ about half of #069's).
- The JunctionBox reads as old and used; the six lamps and the ammeter remain the brightest focal points (diagnostic: lamp luma > body luma in V2 at L8).
- Rust reads dark brown, not orange (diagnostic: hue and value of the skid pixels).
- Equipment shows wear, grime and markings at 3–6 studs; the room still reads at L8 without the flashlight; the Listener silhouette test is unchanged.
- The mood matches "Sealed mid-shift"; no generic sci-fi signage.

**Technical (engine-verified):**
- Colliders, prompts, lights, navigation and the gameplay fingerprint are unchanged; the patch is idempotent with exact `REVERT`.
- Same cameras V1b–V4 plus the hero close-ups, before/after at L8, L10, L21, unpowered, powered and flashlight.
- Performance A/B in the same session at a fixed viewport: frame time, render CPU, GPU, draw calls, tris (±5 %), **texture memory** (Stats categories) within the §9 budgets; 2-player replication; first-load time noted.
- Asset registry updated; all uploads private; no Creator Store exposure.

## 8. Proposed remaining M7-P3 sequence
| Step | Content | Gate |
|---|---|---|
| **#070** (this) | Study and plan | **Owner planning approval** (now) |
| #071 | Bake toolkit + material library v1, **Blender only**: download the CC0 scans (approval), L1–L8, a texel-density and UV audit of the PowerRoom kit, programmatic validation, one batched preview | Owner review of the library previews (not final judgement) |
| #072 | PowerRoom hero bakes (JunctionBox, transformer, switchgear) + architecture variants; private upload; patch v2 with revert; engine captures and performance A/B | **Owner in-engine artistic review** (G2–G4 closure) |
| #073 | Tuning pass inside the PowerRoom (material values; at most one bounce fill) | Owner approval |
| #074 | Facility-wide Lighting A/B (Ambient, Exposure, ESS, softness), all six rooms, captures only, then the owner's choice | Owner (global change) |
| #075 | Rollout of L1–L4, L7, L8 to the other five rooms (architecture first), then room accents as the budget allows | Owner per room batch |
| Optional | Flashlight quality-level investigation (§5A) | Owner decides if needed |
| Deferred to MVP or later | Emissive power state for lenses (code), volumetric dust cones, per-room hero bakes beyond the PowerRoom, any Fanix asset use, mobile texture tiers | — |

P4 (audio) and P5 (validation) remain after P3.

## 9. Performance and production budgets (proposed; to measure in #072)
| Budget | Value | Basis |
|---|---|---|
| SurfaceAppearance sets per room | ≤ 6 unique (PowerRoom: JunctionBox, Transformer, Switchgear, Lamps/Housing, Hardware, Markings) | **[I]** |
| Set size | Colour and normal 1024; roughness and metalness 512–1024; small items 256–512 (docs: 256 per 2×2×2 units, 1024 max) | **[D]** |
| MaterialVariants (facility) | ≤ 8 (L1–L4, L7 + room accents), 1024 each | **[I]** |
| Estimated GPU texture memory | ≈ 3–3.5 MB per 1024 set with mips if block-compressed (estimate, not measured); PowerRoom ≤ 25 MB; facility ≤ 60 MB | **[I]**, verify with Stats in #072 |
| Tris | PowerRoom ±5 % of 23.8k (re-unwrap only) | #069 |
| Frame | ≤ +0.5 ms render CPU and GPU vs #069 at V1b–V4 (same session, fixed viewport) | #069 method |
| Lights | Unchanged budgets; +1 non-shadow bounce at most, only if approved | §4.2 of the proposal |
| Visual inspections | 2–4 per asset, batched; full resolution only for label legibility | CLAUDE.md |

## 10. Risks, open questions and decisions needing approval
**Risks**
- **R-a** Unique bakes need UV work on hero meshes, so meshes change and must be re-uploaded. Medium effort; the audit in #071 sizes it.
- **R-b** The texture-size limit conflicts between doc pages. Plan for 1024.
- **R-c** MaterialVariant mapping on **MeshParts** (UV scale vs StudsPerTile) is unverified **[I]**: test on one pilaster and one tray in #072.
- **R-d** Darker albedo plus current lighting could make the room too dark at L8. Mitigation: the value targets in §7, and the global A/B (#074) comes after.
- **R-e** Texture memory and streaming on low-end desktops; first-load time not yet measured.
- **R-f** "Looks good in Blender" bias again. Mitigation: Roblox captures are the judge (§4.3).
- **R-g** Identity drift toward the reference's generic sci-fi look. Mitigation: original markings and "Sealed mid-shift" wording only.

**Decisions for the owner**
1. **Q1** Approve the direction: the library and delivery paths (§5–6) and the "materials before lighting" order.
2. **Q2** Fanix files: confirm reference-only status, out of Git (done), and no in-game use in M7. Also: should the 9 Fanix marketing images stay untracked?
3. **Q3** Approve downloading the listed CC0 Poly Haven scans (each with filename, source and size before download) and storing them in `assets/textures/source/` with a CC0 note.
4. **Q4** Approve the pilot scope (§7), acceptance criteria (§7.1) and budgets (§9).
5. **Q5** Markings: the approach (baked plus a shared atlas) and who writes the wording (Q10 in the proposal).
6. **Q6** Allow one bounce fill in the PowerRoom in #073, or keep lights frozen until #074.
7. **Q7** Schedule the flashlight quality-level investigation, or leave it closed (owner decision #069).
8. **Q8** Confirm the sequence (§8), and whether #074 (global Lighting A/B) belongs in M7 or later.

**Not verified in this study:** in-engine appearance of any proposed material; MaterialVariant behaviour on MeshParts; real texture memory; the renderer used for the reference images; the Fanix scripts' exact masks (not shipped).
