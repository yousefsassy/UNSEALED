# M7-P3 material library v1 (#071): results, review and #072 plan

Blender-only candidates built under owner decisions Q1–Q8 ([DECISIONS](DECISIONS.md), 2026-12-18) and the [MATERIAL_STANDARD](MATERIAL_STANDARD.md). Basis: [M7_P3_MATERIAL_STUDY](M7_P3_MATERIAL_STUDY.md). **Status: at the owner's material library artistic approval gate.** Nothing is uploaded, nothing is in a place; all renders are Blender previews, never an in-engine verdict (study §4.3).

## 1. Inventory
| Set | Delivery (Q1) | Size | Base material kept | Use | Source scan (CC0) |
|---|---|---|---|---|---|
| L1 FormworkConcrete | MaterialVariant, StudsPerTile 8 | 1024 | Concrete | walls, pilaster shafts | `concrete_wall_008` |
| L2 PaintedBand | MaterialVariant, 8 | 1024 | Concrete | lower wall band, pilaster band lifts | `painted_concrete` |
| L3 WornFloor | MaterialVariant, 10 | 1024 | Slate (footsteps and noise unchanged) | floors | `concrete_floor_worn_001` (normal X flipped: source defect) |
| L4 CeilingConcrete | MaterialVariant, 8 | 1024 | Concrete | ceilings | `concrete_wall_008` |
| L6 DarkRust | MaterialVariant, 4; rust layer of hero bakes | 512 | CorrodedMetal | skids, hardware | `rust_coarse_01` |
| L7 GalvanisedSteel / BareSteel | MaterialVariant, 4 | 512 | Metal | trays, conduits, hangers, WallPipe / brackets, bolts, handles | `green_metal_rust` (normal, roughness and height only; colour authored) |
| L8 Markings | SurfaceAppearance (opaque) on label meshes | 1024 atlas, 21 regions | unchanged per mesh | plates, IDs, dial, tags, stripes | original art; Inter and DejaVu Sans Mono (OFL / Bitstream Vera) |
| JunctionBox Body + Trim | SurfaceAppearance TintMask | 2 × 1024 | unchanged | G3 | `green_metal_rust` micro detail, L6 |
| Transformer Body (test) | SurfaceAppearance TintMask | 1024 | unchanged | G4 | same |
| Switchgear Body (test) | SurfaceAppearance TintMask, one bake for 4 instances | 1024 | unchanged | consistency | same |

Provenance: 5 CC0 scans from Poly Haven's official API and CDN (46.1 MB), each with URL, authors, licence, real size and SHA-256 in `assets/textures/source/SOURCE_MANIFEST.json`; originals git-ignored and reproducible. No Fanix file was copied, sampled or traced (Q2). L8 wording lives in `mat_marks.py` `WORDING`; room names in the load schedule and any maintenance dates or initials are **PROPOSED** and wait for the owner (Q5).

Files: `assets/textures/library/<Set>/`, `assets/textures/bakes/<Asset>_v071/`, `assets/export/kit_v071/`, `assets/blender/materials/` ([assets/README](../assets/README.md) "Material library v1").

## 2. Validation (`mat_validate.py -- --repro`, 2026-12-18)
- **Passed (programmatic):** self-tests (PNG round trip keeps RGB under alpha 0, OpenGL vs DirectX detection, tiling noise, TintMask round trip); every map of 11 sets: PNG integrity with an independent Blender decode, sizes and channels, normal length and z > 0, OpenGL orientation, seams ≤ 1.5 on tiling sets (highest L2 V 1.47), metalness binary fraction; L8 atlas 21 regions, 0 overlaps, all in 0..1; hero bakes 0 UV overlap, 0 spacing conflicts, FBX re-import clean (tris and bounds). 0 fails.
- **Reproducibility:** rebuilding L1–L4, L6, L7 and L8 gives byte-identical PNGs (27 files). JunctionBox hero bake run twice: all 22 PNGs (maps, masks, clean) byte-identical; the FBX matches by content (positions, UVs, loop topology, transforms). FBX bytes differ by design: Blender writes a timestamp and derives object UIDs from Python's per-process randomised `hash()` (`io_scene_fbx/fbx_utils.py` `_key_to_uuid`). Recorded in the standard §5.
- **Warning, owner decision (§5):** PowerRoom texture estimate 32.3 MB vs the provisional 25 MB budget. The validator now reports this as a warning instead of passing silently.

## 3. UV audit (`uv_audit_v071.json`)
None of the 31 uploaded PowerRoom meshes has bakeable UVs (world-scale box UVs overlap by design). **10 meshes need new UVs and new private uploads:** JunctionBox Body, Trim, Labels, Warning; Transformer Body, Face; Switchgear Body, Trim, Face; BreakerSurround Label. **21 keep their mesh IDs** (MaterialVariant or built-in materials map through the existing box UVs). Placement, pivots, colliders, prompts and lights never change.

## 4. Hero bake results
| Asset | Visible texel density (px/stud, p5/p50/p95) | UV coverage | Paint albedo p50 at tint (linear) | Notes |
|---|---|---|---|---|
| JunctionBox Body | 66 / 79 / 79 | 0.52 | 0.069 | 38–64 % of the body area is hidden behind kit geometry; those faces shrink to 12 % density |
| JunctionBox Trim | 80 / 80 / 80 | 0.55 | 0.021 (dark trim tint) | |
| Switchgear Body | 76 / 91 / 91 | 0.64 | 0.062 | one bake for 4 instances; the 4 approved tints through `SurfaceAppearance.Color` |
| **Transformer Body** | **33 / 33 / 33** | **0.27** | 0.037 | weakest result: 282 islands pack poorly and the deeply occluded fins pull AO and grime down |

### 4.1 Transformer (preserved for #072)
1. **UV allocation:** the packer reaches only 27 % coverage. Repack with rotation and a concave/exact shape method (target ≥ 0.55), stack the interior fins (§4.2) and keep hidden faces at 12 %: expected ≥ 65 px/stud at 1024 (estimate).
2. **Controlled fin grime:** fins are long thin cavities, so the AO- and cavity-driven grime saturates there. Cap the grime on fin faces (about half the body weight), drive it from height (bottom-up) and the fin-root cavity only, no chips on fin blades, light dust on fin tops.
3. **Edge treatment:** only 7.5 % of the hard-edge length is bevelled, so silhouettes stay razor sharp and the edge-wear mask has little to find. Bake a bevel-normal (Cycles Bevel, ~0.02 stud) into the normal map for every hard edge (0 extra tris), and add real chamfers only on the large outer tank edges that form the silhouette (small tri cost, within ±5 % of 23.8k).

### 4.2 Shared UVs for repeated fins vs unique baked AO and weathering
**They conflict.** A unique bake assumes one texel per surface point. Stacked islands make every fin write its own AO, cavity and noise into the same texels (the last write wins), so occlusion is wrong on all but one fin, and object-space masks (3D noise, streaks, chips) become identical on every fin, which reads as an obvious repeat.

**Solution for #072:**
- Stack only the **interior** fins whose occlusion context is near identical; the two **end** fins and every non-fin surface keep unique UVs.
- Bake the stack's masks once from a **master** interior fin with the neighbours present as occluders. The other copies are moved +1 in U during the bake, so only the master writes into 0..1 (to verify: Cycles ignores faces outside the 0..1 tile for a non-UDIM image; Roblox wraps UVs on MeshParts with SurfaceAppearance). Afterwards the copies return to the master's island.
- Fin weathering uses only quantities that are the same on every interior fin (height, root cavity, a low-frequency gradient); no chips or streak noise on stacked faces. Variation between fins comes from the unique end fins and the tank.
- The validator whitelists overlap only for islands in a declared stack group with congruent shapes (same face count, matching UV shape within 1e-4 after alignment); any other overlap still fails (standard §4).
- Fallback if the wrap behaviour fails in engine: unique fin UVs at a reduced density (fins are mostly seen edge-on).

### 4.3 Switchgear
Body density and values are on target. Open for #072: the Trim mesh is not baked yet; one bake on 4 adjacent cabinets repeats the same chips and grime on each, so either mirror or rotate the weathering per instance where the geometry allows, or bake 2 variants (2 + 2); decide after the first in-engine row capture.

## 5. Budgets (estimate; Roblox formats undocumented, measured with Stats in #072)
| Group | Sets | Estimate (block-compressed, with mips) |
|---|---|---|
| Architecture variants | L1–L4 (1024), L6, L7 × 2 (512) | 13.0 MB |
| Markings | L8 (1024) | 3.3 MB |
| Hero bakes | JunctionBox Body + Trim, Transformer, Switchgear (1024) | 16.0 MB |
| **PowerRoom total** | | **32.3 MB vs 25 MB provisional** (uncompressed upper bound 185 MB) |

The Switchgear Trim bake still to come would add about 4 MB at 1024. Ways back under 25 MB, smallest visible loss first (owner decision; nothing has been downsized):
1. Hero metalness 1024 → 512 (−2.0 MB): halving softens 0.4–2.7 % of texels (chip edges), measured.
2. L8 metalness → 512 (−0.5 MB): 0.7 % of texels change by > 0.1.
3. JunctionBox Trim and Switchgear Trim at 512 (−3 MB each): trims are small parts, so 512 matches the study's "small items 256–512" rule; texel density halves to ~40 px/stud.
4. L4 ceiling at 512 (−2.0 MB): dark and far from the camera.
Or raise the budget after the #072 measurement shows the real cost.

## 6. Artistic review of the corrected board (Blender previews)
Board: `docs/screenshots/M7_P3_materials/BOARD_material_library_v1.png` (A neutral swatches, B original vs weathered, C cool fluorescent + M7 Ambient, D warm task lamp, E flashlight close-up, F L8 atlas under raking light); maps sheet `MAPS_library_v1.png` (now with an L8 row); scene file `assets/blender/materials/Material_Preview_v071.blend`.

**Corrections made in #071 after critique (three review rounds):**
| Round | Problem seen | Correction | Result |
|---|---|---|---|
| v0 (previous session) | L6 rust orange; L2 busy; chips as bright lines; darker steel needed | darker rust, 3.5 % band chips, roughness breakup, darker steel | re-viewed below |
| v1 | Hero paint reads hammered or lumpy at grazing light (C, D); edge wear still forms continuous bright lines on the louvres; L2 paint-loss patches still bright; the flashlight shot E missed the paint (door edge in shadow, 60 W) | scan normal on paint 0.6 → 0.25; wear multiplied by a fine-noise threshold so edges break into chips; L2 chips 3.5 % → 2 % and bare concrete `#56585A` → `#4C4F51`; E reframed on the lower door and louvre, 150 W | louvre lines gone; band calmer; E now shows paint sheen |
| v2 | Paint still mottled: band-pass analysis of the Body normal showed the energy at 2–8 px (≈ 1.4 cm cells at 79 px/stud), i.e. the "orange peel" term; real orange peel is sub-millimetre and cannot be represented at this density | peel normal 0.004 → 0.001 (roughness keeps its breakup) | **smooth painted sheet steel under C, D and E** |

**Critique of the current board (owner judges; Roblox will render flatter and brighter, study §4.3):**
- **Green wall band (L2): restrained.** Dark, low-chroma grey-green (albedo ≈ 0.05 linear), sparse darker paint loss, faint scuffs; it no longer competes with the equipment in B–D. Risk: in engine the flat Ambient may lift it again; G2 can only close in #072.
- **Oxidation (L6, hero rust): dark and believable on the swatch and inside the bakes** (brown-black, low chroma, only in chips, cavities and lower areas). **Not yet visible on the transformer skid:** the board still shows the kit's Wear mesh with its CorrodedMetal-style preview, which reads orange; L6 replaces it in #072 (G4).
- **Painted-metal roughness variation: present and now readable** as soft sheen changes under the flashlight (E) and the cool tube (C), without the hammered look.
- **Chipped edges and localized grime: localized, but concentrated on the louvres.** The percentile cover puts a large share of chips, rust and grime on the louvre slats (strong edge and cavity signals); the large door panels stay almost clean, so B's original and weathered differ mostly at louvres, edges and the bottom. Defensible (louvres collect dirt and knocks), but the JunctionBox may still read "maintained and new" at a distance (G3). Tuning knob for #072 after the engine look: cap wear per island and add a faint bottom-up grime gradient on the doors.
- **Concrete and floor (L1, L3, L4): good.** Low-contrast formwork panels and tie holes, a dark worn slab with polished traffic patches, a darker ceiling; no visible tiling at the board's distances (seams ≤ 1.47).
- **Markings (L8): legible and period-correct**, no sci-fi signage. Large text (DANGER, HIGH VOLTAGE, IDs, nameplate) reads at 0.6×; the load schedule's small rows are marginal at 0.6× but on the label meshes they get 365–1,900 px/stud. Weakness: the plates look **clean and new** next to the aged equipment; a light grime and edge-wear pass on the atlas is a candidate after the engine look. Lore lines are PROPOSED (Q5).
- **Lighting response:** neutral (A, B) shows true values; cool fluorescent plus M7 Ambient (C) keeps the paint grey-green and the concrete blue-grey; the warm task lamp (D) warms the paint without turning the band brown; the flashlight (E) shows roughness and normal response with a soft highlight. L7 steel is bright in neutral light, as metal should be; at EnvironmentSpecularScale 0.3 it may go dark in Roblox (verify in #072).
- **Transformer:** too dark (0.037) and low density (33 px/stud), streaky fins: the §4.1 work is required before it is integrated.

## 7. #072 implementation plan (needs separate authorisation: uploads, Studio, M7_WORKING)
**Scope:** PowerRoom only, on `UNSEALED_M7_WORKING.rbxl`; checkpoints read-only; no gameplay or Lighting change (Q6: no bounce light until material integration is evaluated).

1. **Preflight (no change):** verify checkpoint hashes, M7_WORKING hash and script build identity (M7_HANDOFF §2), Rojo state; record the #069 baseline cameras V1b–V4 and hero close-ups at L8, L10, L21 (unpowered, powered, flashlight).
2. **Owner decisions first:** L8 PROPOSED wording; budget option (§5); Switchgear repetition approach (§4.3).
3. **Blender finishing (headless):** Transformer v2 (§4.1–4.2: repack, stacked interior fins with the master bake, fin grime cap, bevel-normal bake, outer chamfers) and a validator stack whitelist; Switchgear Trim bake; UV remap of the 4 label meshes into `atlas_layout.json` regions; rerun `mat_validate.py -- --repro`; one batched Blender preview.
4. **Justified mesh re-uploads (10, private):** exactly the meshes in §3, because new UVs need new mesh assets; the 21 others keep their IDs. Upload route per the asset-upload memory (Studio UI; PlaceId 0, never publish). Update `roblox_asset_manifest.json` with old → new IDs.
5. **Texture uploads (private):** maps of the approved sets only; final count depends on the budget decision (maximum: 6 variant sets × 3–4 maps, L8 × 4, 5 hero sets × 4). Record each asset ID next to the map's SHA-256.
6. **Integration (patch v2, idempotent, exact `REVERT`):** MaterialVariants in MaterialService (BaseMaterial = the part's current Material, assigned per part, never a global override); SurfaceAppearance (TintMask, Color = tint_ref) on hero MeshParts; L8 SurfaceAppearance on label meshes; L6 replaces the CorrodedMetal on the Transformer Wear skid and hardware. Colliders, prompts, lights, navigation and the gameplay fingerprint unchanged (108-entry check from #069).
7. **Engine verification of the provisional rules:** `Color × ColorMap` on variants; TintMask recolouring and RGB under alpha 0; MaterialVariant on MeshParts (R-c); metal at EnvironmentSpecularScale 0.3; UV wrap for stacked fins.
8. **Performance (same session, fixed viewport, A/B by revert and re-apply):** frame time, render CPU and GPU, draw calls, tris (±5 % of 23.8k), **texture memory from Stats categories** against §5; first load on a cold cache noted; 2-player replication (Clients and Servers, reduced quality).
9. **In-engine artistic validation:** same cameras before/after at L8, L10, L21, unpowered, powered and flashlight; diagnostics from study §7.1 (band chroma, JunctionBox vs lamp luma, skid rust hue and value, markings legible at 3–6 studs, Listener silhouette unchanged). Owner judges G2–G4.
10. **Docs and gate:** asset registry, DEVLOG #072, CURRENT_MILESTONE; stop at the owner's in-engine artistic review.

## 8. #072 Blender results (v072, sessions 1–2, 2026-12-18)
Scripts: `mat_marks.py` (v072 wording, session 1), `mat_bake.py`, `mat_validate.py`, `mat_board.py` (v072; v071 copies in `assets/blender/archive/mat_v071/`). Outputs: `assets/textures/bakes/<Asset>_v072/`, `assets/export/kit_v072/`, `assets/blender/materials/{Bake_<Asset>,Material_Preview}_v072.blend`, `docs/screenshots/M7_P3_materials/v072/`.

| Part | Visible px/stud (p5/p50/p95) | UV coverage | Tris | Albedo p50 at tint (lin) | v072 change |
|---|---|---|---|---|---|
| JunctionBox Body | 66 / 79 / 79 | 0.49 | 316 | 0.068 | bottom-up door grime; handling wear and hand grime around the latches (±0.42, z −1.45) and hasp (0, −1.0), from a P4 position bake |
| JunctionBox Trim | 87 / 87 / 87 | 0.55 | 924 | 0.021 | same door grime and handling zone |
| Switchgear Body | 89 / 105 / 105 | 0.65 | 448 | 0.069 | calmer for one bake on 4 cabinets: chips 1.2 → 0.6 %, rust 0.6 → 0.3 %, streaks × 0.4 |
| Switchgear Trim | 184 / 205 / 205 | 0.45 | 1016 | 0.031 | first bake (JB Trim recipe); 1024 is generous here (512 gives ~100 px/stud, budget option 3) |
| **Transformer Body** | **75 / 75 / 76** (v071: 33) | **0.59** (0.27) | 884 (788) | 0.057 (0.037) | §4.1–4.2 done: see below |

**Transformer v2:** 2 fin stacks (one per side; master = index 6 at x 0; interior copies 1–11; end fins unique). The bake runs on a copy without the copies, with the copies as a separate occluder object for AO (no reliance on UV-tile clipping); afterwards the copies are rebuilt as translated duplicates of the master (same UVs; rebuild error 0). Fin texels: AO weight 0.11 (0.22 elsewhere), grime × 0.5, no streaks, chips, rims or rust, constant medium noise. Bevel-normal bake (Cycles Bevel 0.02) under the paint normal. Chamfers, 1 segment: end-fin tips 0.012, stiffener outer edges 0.025, lifting-lug top corners 0.06 (+96 tris; Transformer total 2528 ≤ 2600). UVs: long thin parts unfold as one strip island each (seams at the caps and one long edge), packed concave with 90° rotations; faces inside a closed kit shell (fin roots in the tank) count as hidden.

**Labels (L8 atlas, planar remap):** front faces fill their region, sides collapse onto the region border, backs collapse to the `edge` region centre. JB Labels → legend_1–6 (TERM 1–5, CIRCUIT by lamp position), jb_header, schedule_card; Warning → warning_plate; Switchgear Face × 4 variants `Kit_Switchgear_Face_SG1–4` (ammeter, voltmeter, sg_id_n, sg_rating); Transformer Face → nameplate_transformer, dial_thermometer; BreakerSurround Label → label_main_breaker. Aspect error ≤ 0.25 %.

**Delivered meshes (13, `kit_v072/`):** JunctionBox Body, Trim, Labels, Warning; Switchgear Body, Trim, Face_SG1–4; Transformer Body, Face; BreakerSurround Label. Each keeps the bounds of its #069 upload (checked to 1e-4), so the patch reuses Size and CFrame.

**Validation (`mat_validate.py -- --repro --repro-bakes`, 0 fails):** every map of 12 sets; atlas 20 regions; FBX re-import; Transformer stacks 2 × 11 members, translation-congruent with identical UVs, 0 overlap texels outside the stacks; all 13 label meshes inside their regions with 0 overlap; library rebuild 27/27 byte-identical; hero rebuild 20/20 maps byte-identical and 4/4 FBX identical by content. Reproducibility fix: BMesh bevel and duplicate order their output by memory address, so `mat_bake.canonical()` rebuilds those meshes in a geometry-derived order.

**Budget estimate:** 36.3 MB block-compressed (L1–L4 2.7 MB each, L6 0.7, L7 × 2 0.8 each, L8 3.3, JunctionBox 8.0, Switchgear 8.0, Transformer 4.0) vs 25 MB provisional: measure in engine first (owner); options in §5.

**Preview review (Blender, not Roblox; board `v072/BOARD_material_v072.png`):** the weathered JunctionBox now darkens towards the bottom and shows wear at the latches; labels read JB-2 / TERM 1–5 / CIRCUIT with a blank schedule form; the 4 cabinets differ by tint and ID plate, and their shared louvre wear is visible side by side (owner judges repetition in engine); the transformer fins read clean and even, with soft bevel highlights. The label close-up G is framed too tight (TERM 1 and the warning plate are cropped; legibility shows in G and B). The skid in the board is still the kit's orange Wear preview (L6 applies in Roblox).

## 9. #072D in-engine results (2026-12-19)
Integrated and saved in M7_WORKING: 7 MaterialVariants on 77 parts (room and passage shell, band, pilasters, steel, skids), 21 hero and label meshes with SurfaceAppearance. Boards: `docs/screenshots/M7_P3_materials/BOARD_powerroom_072_{rooms,equipment}.png`.

**Controlled A/B** (Studio 0.751.0.7511598, a fresh Studio process per configuration, same cameras, 1475x764, same warm-up tour, focused window, unpowered, RTX 3060 12 GB; one run each):

| | #069 | #072D | Change |
|---|---|---|---|
| GraphicsTexture, Play after the tour | 63.63 MB | 95.29 MB | **+31.66 MB** |
| GraphicsTexture, Edit after opening | 34.62 MB | 66.54 MB | +31.92 MB (independent check) |
| Frame time, 4 views x L08 and L21 | 16.67 ms | 16.67 ms | none (60 FPS cap) |
| Render CPU, range of means | 2.69–2.82 ms | 2.65–2.81 ms | within noise |
| GPU L08 / L21, range of means | 1.36–1.53 / 3.01–3.13 ms | 1.21–1.52 / 2.92–2.97 ms | within noise |
| Triangles / draw calls, V1b (widest) | 21,050 / 34 | 21,498 / 45 | +448 / +11 |
| MeshParts memory | 3.76 MB | 3.75 MB | none |

95.29 MB is the **total** for the whole client, not the cost of the materials. The earlier 99.45 MB baseline (#072D first run) was a cached session and is void. Process GPU memory (635 to 642 MB) is too noisy to use. Not measured: per-map sizes, powered state, low-end or mobile hardware, cold download time.

**Budget recommendation (owner decides):** accept about 32 MB for the PowerRoom. By the estimates in §8, about 16 MB of it (L1–L4, L6–L8) is the shared library that later rooms reuse without paying again; the hero bakes are the room's own cost. If 25 MB must hold, take the trims to 512 first (about −6 MB), then hero metalness to 512 (about −2 MB).

**In-engine corrections:** steel part Colors darkened (7A7A7A, 606060, 484848) because full metalness reflects the skybox indoors and glowed near-white at L08.
**For the owner:** PassagePipe and ValveWheel unchanged on instruction; SG-1/SG-2 share one bake; plain porcelain bushings; slight mottling on the transformer tank corner at L08; blank ammeter face by decision.

## 10. #073 additions (2026-12-19)
**#072D accepted as the production foundation** (planning director): about 32 MB accepted provisionally, no downsizing, no more Switchgear variants.
Two variants made only from uploaded maps (no new texture):
- `UNS_L7_ServicePipe` (CorrodedMetal base, 4 studs): the L7 galvanised maps on a part that must keep Material CorrodedMetal. PassagePipe, `6E675E`.
- `UNS_L7_PaintedSteel` (Metal base, 2 studs): L7 galvanised colour, L2 band normal and roughness, no metalness. Aged paint on small steel parts, tinted by `Color`. ValveWheel, `6A3A32`.

Tried and rejected: L6 DarkRust on a whole pipe (near black at Level 8); `MaterialPattern.Organic` on L2 and L3 (smears the chips).
