# UNSEALED material production standard (v1, #071)

How every UNSEALED surface material is made, checked and delivered. Approved basis: owner decisions Q1–Q8 ([DECISIONS](DECISIONS.md), 2026-12-18) on the #070 study ([M7_P3_MATERIAL_STUDY](M7_P3_MATERIAL_STUDY.md)). Results, inventory and the #072 plan: [M7_P3_MATERIAL_LIBRARY](M7_P3_MATERIAL_LIBRARY.md). Direction: "Sealed mid-shift, 1987" ([VISUAL_DIRECTION](VISUAL_DIRECTION.md)).

## 1. Delivery paths (Q1)
| Surface | Roblox mechanism | Rule |
|---|---|---|
| Architecture: walls, band, floors, ceilings, pilasters, trays, conduits, hardware | `MaterialVariant` in MaterialService, assigned **per part** (`BasePart.MaterialVariant`) | Never override a built-in material globally. The variant's `BaseMaterial` is the part's current `Material`, so physics, footsteps and Listener noise stay unchanged (walls and ceilings Concrete, floors Slate, metal Metal, rust CorrodedMetal) |
| Hero equipment: JunctionBox, transformers, switchgear | `SurfaceAppearance`, `AlphaMode = TintMask`, unique baked maps | One set per mesh; per-instance colour through `SurfaceAppearance.Color`; the MeshPart keeps its `Material` |
| Markings: plates, IDs, dial, tags, stripes | `SurfaceAppearance` (opaque) from the shared L8 atlas on the label meshes | UVs of label meshes point into atlas regions (`L8_Markings/atlas_layout.json`) |
| Atlas art shown through a `SurfaceGui` (`ImageLabel`), e.g. signs that need `LightInfluence` below 1 | Its **own small image**, cropped from the atlas by `mat_field.py` `GUI_CROPS` (`-- --crops-only`; rects in `gui_crops.json`) | Never point an `ImageLabel` at a shared atlas: a GUI image is held uncompressed and whole (the 1024 L10 atlas cost +5.1 MB measured; its 416×336 crop +0.6 MB, #075B). Same pixels, 8 px border per region, upload once and reuse |

Colour maps of variants carry the final albedo at part `Color = #FFFFFF`; darker or tinted parts use a neutral `Color` multiplier. `Color × ColorMap` confirmed in engine on Parts and MeshParts (#072C).

## 2. Maps, colour spaces and sizes
- **Maps per set:** Color (sRGB; RGBA with straight alpha for TintMask), Normal (OpenGL tangent space, +Y = +V, linear), Roughness and Metalness (8-bit grey, linear). Metalness only where something is metal. All maps of one set have the **same square power-of-two size** (Roblox texture guidance); nothing above **1024** in the pilot.
- **Size by screen coverage and texel density:** large architecture 1024 at `StudsPerTile` 8 (128 px/stud, built-in parity; floors 10 → 102 px/stud); small tiling surfaces 512 at 4 (128 px/stud); hero equipment 1024 unique (target ≥ 75 px/stud on visible faces); markings one shared 1024 atlas (365–1,900 px/stud on plates).
- **TintMask encoding:** alpha = how much paint shows; `rgb = F / lerp(1, tint_ref, alpha)`, where `F` is the authored final colour at the reference tint. `Color = tint_ref` reproduces `F`; other tints recolour only the paint. RGB under alpha 0 is kept (own PNG writer; Blender's float save would clear it). **Validated in engine (#072C):** RGB under alpha 0 survives upload and rendering; partial alpha blends in gamma space, not linear (error ≤ 7/255 on the v072 maps, accepted).
- **Albedo:** colour only, no directional light or shadow. Subtle baked occlusion is allowed (hero: ≤ 22 % AO, ≤ 25 % cavity; tiling: scan AO at 30–35 %). Dielectric albedo ≥ 0.008 linear is a sanity floor, not a target.
- **Values:** start from the approved palette (P2 walls `#40464A`, ceilings `#282C30`, floors `#36393A`) and the study's diagnostics (painted equipment ≈ 0.06–0.08 linear). These are starting points for engine tuning, never mandatory targets. Keep contrast between material classes and keep objectives readable.
- **Roughness:** varied, never flat; include the Roblox grazing-Fresnel compensation (about +0.1 over physical values). Concrete 0.80–0.96, paint 0.52–0.72, bare steel 0.32–0.60, rust 0.82–0.97.

## 3. Weathering rules
- **Steel indoors (#072D):** full metalness reflects the skybox even in closed rooms. Darken the part `Color` in engine (galvanised `7A7A7A`, thin pipe `606060`, bare steel `484848`) and judge at Level 8; do not rebake or change Lighting for it.
- **Three scales in every material:** broad value variation (tile or object scale), medium structure (stains, seams, wear patches, grime gradients), fine imperfection (scan micro-normal and roughness, speckle).
- **Physically placed, coverage-controlled:** edge wear only on convex edges, clustered in patches, more on lower and exposed parts; rust only in chips, cavities and lower areas; grime from the bottom up and in cavities; dust on up-facing open surfaces. Coverage is set by percentile (for example 1.2 % chips), so results don't drift with mask scale.
- **Avoid:** uniform grunge, random scratches everywhere, wear on every edge, saturated orange rust, strong noise. Equipment looks maintained but aged; the green band stays restrained.
- More geometry, resolution or layers do not automatically mean better. Judge in Roblox.

## 4. Hero bake rules
- Unique, non-overlapping UVs (Smart UV Project 60°, packed with 10 px spacing at 1024, padding by `EXTEND` margin). Faces nobody sees (wall or floor side, or covered within 0.05 studs by kit geometry) shrink to 12 % texel density.
- Identical repeated parts (transformer fins) may share UV space. That is the one allowed overlap, and the validator must whitelist it per declared stack group. Only parts with the same occlusion context stack (interior fins, not end fins); their masks are baked once from a master copy, and stacked faces get no position-dependent wear (chips, 3D noise, streaks). Method: [M7_P3_MATERIAL_LIBRARY](M7_P3_MATERIAL_LIBRARY.md) §4.2.
- Paint micro-relief (orange peel) below the texel size goes into roughness, not the normal map: at ~80 px/stud a stronger normal term reads as hammertone (#071 review).
- Masks are baked in Cycles from the mesh (convex edge via the bevel-normal difference, cavity via short AO, long AO, height, up-facing, 3D noise). Scans are sampled in UV space at real scale (0.28 m per stud).
- Placement, pivots, colliders, prompts and lights never change. Only the UVs of the delivered meshes change, which means new private mesh uploads.

## 5. Automated checks (must pass before any look)
Each map: PNG integrity (signature, every CRC, an independent Blender decode), size and channels, normal unit length and z > 0, **OpenGL orientation** (normal vs height correlation positive on both axes), tiling seam ratio (≤ 1.5) for tiling sets, RGB kept under alpha 0, metalness binary fraction, albedo percentiles. Each bake: UV bounds, overlap 0, island spacing ≥ padding, texel density per visible face, FBX re-import (tris and bounds), mesh gate (`kit_lib.validate`), bounds equal to the uploaded #069 mesh (patch Size and CFrame reused). Stacked fins: translation-congruent with identical UVs, no other overlap (checked from the FBX). Label meshes: every non-degenerate UV triangle inside one L8 region, no overlap. Reproducibility: the same command gives byte-identical maps. FBX files are compared by content (positions, UVs, loop topology, transforms): Blender's exporter writes a timestamp and derives object UIDs from Python's per-process randomised `hash()`, so FBX bytes differ between runs by design. Estimated GPU memory per set (provisional: Roblox formats are undocumented).

## 6. Sources (Q2, Q3)
- CC0 scans only, downloaded from Poly Haven's official API and CDN, verified by MD5 and size, recorded in `assets/textures/source/SOURCE_MANIFEST.json` (URL, author, licence, size, real dimensions, SHA-256). Originals stay unmodified in `assets/textures/source/polyhaven/` (git-ignored, reproducible from the manifest); authored output lives in `assets/textures/library/` and `assets/textures/bakes/`.
- Fanix assets and marketing images are local references only: never copied, sampled or traced; their atlases, meshes and label art are never reused.
- Markings are original. Wording lives in `mat_marks.py` `WORDING`; lore-bearing lines (room names, dates, initials, manufacturers) are proposals for the owner.

## 7. Commands (repo root; `blender` = `"C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup --python`)
| Step | Command | Output |
|---|---|---|
| Tiling sets | `blender assets/blender/scripts/mat_tile.py -- [L1 L2 …]` | `assets/textures/library/<Set>/` |
| Markings | `blender assets/blender/scripts/mat_marks.py` | `library/L8_Markings/` + `atlas_layout.json` |
| Field atlas (#075B) | `blender assets/blender/scripts/mat_field.py` | `library/L10_FieldAtlas/` + `atlas_layout.json` |
| Corridor meshes, gate, boards (#075B) | `corridor_build.py`, `corridor_validate.py` (rebuilds and compares), `corridor_board.py` | `export/kit_v075/`, `blender/kit/*_075B.json`, `docs/screenshots/M7_P3_corridors_075B/` |
| Hero bake and label remap | `blender assets/blender/scripts/mat_bake.py -- JunctionBox Switchgear Transformer BreakerSurround` (about 2–5 min per asset) | `textures/bakes/<Asset>_v072/`, `blender/materials/Bake_<Asset>_v072.blend`, `export/kit_v072/` (every changed mesh) |
| UV audit | `blender assets/blender/scripts/mat_audit.py` | `blender/materials/uv_audit_v071.json` |
| Validate all | `blender assets/blender/scripts/mat_validate.py [-- --repro --repro-bakes]` | `textures/library/validation_v072.json` (FBX fin stacks and label regions included) |
| Review board | `blender assets/blender/scripts/mat_board.py` | `blender/materials/Material_Preview_v072.blend`, `docs/screenshots/M7_P3_materials/v072/` |

Blender renders are previews only: they are labelled as such and never replace Roblox captures (study §4.3).

v071 scripts (bake, validator, board) are archived in `assets/blender/archive/mat_v071/`; their outputs stay in the `*_v071` folders.
