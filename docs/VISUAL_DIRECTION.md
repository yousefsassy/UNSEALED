# UNSEALED — Visual Direction

This document replaces re-analysing `references/`. The images there are **inspiration only**. They are not licensed textures or assets, and several contain third-party IP (marked ⚠).

## 1. Core rules
- **Darkness first.** Each space gets one motivated light source. Use heavy volumetric fog and long silhouettes.
- **Grounded architecture, impossible phenomena.** Raw concrete, steel, pipes and analog machines look believable. The supernatural breaks those rules.
- **Show entities as silhouettes against light.** Never in close, detailed views. Use few jumpscares.
- **Keep the UI minimal and diegetic** where possible: CRTs, gauges, paper, lamps.
- **Never:** simulator colours, cartoon UI, SCP branding or numbering, or copies of third-party creatures.
- ✅ **Tone:** suspense first, minimal blood.

### Darkness interrupted by light ✅ (owner, #092, 2026-12-25)
**Applies to every later environment-art and lighting pass, in every chapter. It is no order for a lighting redesign now.** The owner played the darker night and approves its overall darkness as the foundation of UNSEALED's atmosphere. The intended final direction, in the owner's words, is *darkness interrupted by carefully placed environmental light sources*:
- Table lamps and wall lamps.
- Light spilling through doors and around corners.
- Illuminated entrances and staircases.
- Warm domestic lighting inside the residence.
- Cold industrial lighting underground.
- Isolated exterior floodlights and subtle moonlight.
- Contextual lighting changes during horror events.

The flashlight stays genuinely useful, while environmental light naturally guides players through certain areas. **Preserve the darker foundation.** First step, S2.0: the dark night above ground only; the accepted light underground stays as it is.

## 2. Palette
| Role | Hex | Use |
|---|---|---|
| Shadow | `#07090B` | Ambient floor, deep shadow |
| Concrete base | `#40464A` | Walls (cold blue-grey). Approved P2 palette (#067): ceilings `#282C30`, floors `#36393A`; per-room variation allowed, such as ServiceTunnel walls `#3A3F43` and the lift shaft `#383D41` ([M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §12.2). M2 used `#2B3238` |
| Fluorescent cyan | `#7FB8D9` | Corridor and tube fill light |
| Sodium amber | `#E8A64A` | Practical lamps, desk lamps, wall lamps |
| Emergency red | `#E0201C` | Alarms, beacons, vault events |
| CRT green | `#5BE36B` | Terminals, oscilloscopes, night-vision feeds |
| Vault haze | `#C2401E` | Vault-door interior and opening sequence |
| Forbidden white | `#F2F4FF` | Sector X and Forbidden tier only |

**Surface materials:** how wear, values and maps are authored for these colours is in [MATERIAL_STANDARD](MATERIAL_STANDARD.md); the v1 library and its review are in [M7_P3_MATERIAL_LIBRARY](M7_P3_MATERIAL_LIBRARY.md).

## 3. Roblox lighting baseline (M2 final values, tuned with first-person screenshots)
- **Lighting**
  - `LightingStyle = Realistic`, `PrioritizeLightingQuality = true`. (`Technology` is deprecated and not scriptable;
    `LightingStyle` replaces it. Realistic is needed for shadowed local lights and a non-occluded flashlight.)
  - `Ambient` and `OutdoorAmbient` `(76,82,94)`, `ExposureCompensation = 0.35`. The first idea, near-black `#0A0C0F`,
    rendered dark concrete as pure black under Realistic; this value keeps unlit walls readable but oppressive.
  - `Brightness = 0`, `ClockTime = 0`, `EnvironmentDiffuseScale = 0.2`, `EnvironmentSpecularScale = 0.3`
  - `SunRays.Enabled = false` (kept, not deleted). Sky untouched (never seen underground).
- **Atmosphere:** `Density 0.35`, `Offset 0`, `Haze 0.5`, `Glare 0`, `Color (34,40,48)`, `Decay (18,22,28)`
- **ColorCorrection** `Grade`: `Saturation -0.2`, `Contrast 0.05` (#074; 0.1 crushed dark pixels to black), `TintColor (232,240,255)`
- **Bloom:** `Intensity 0.6`, `Size 20`, `Threshold 1.4`, so only Neon lenses and practicals glow
- **DepthOfField:** off (kept for cinematics)
- **Lights:** PointLight, SpotLight and SurfaceLight practicals in fixture models (dark Housing + Lens: Neon when lit,
  Glass when dead). 1–2 shadow-casting lights per room. Amber lens `(190,118,44)`. Range clamps at 120, SpotLight
  Angle at 180.
- **Wayfinding by light:** cyan = circulation, amber = task, red = vault and containment.
- **Flashlight:** Brightness 1.5, Range 45, Angle 65 (#074 F1), own light shadowed (see ARCHITECTURE §3).
- **Materials:** Concrete, Slate, DiamondPlate, CorrodedMetal, Metal and Glass. MaterialVariants for custom PBR come later.

## 4. Space recipes
| Space | Recipe | Main reference |
|---|---|---|
| Corridors (Sectors A/C) | Low concrete tunnel, ceiling pipe runs, electrical cabinets, steel doors, a single cold blue source at the far end | Brutalist architecture |
| Freight elevator and extraction | Tall shaft, chains, catwalks, red beacons, amber warning signs | Scene 3, The descent |
| Vault door | Circular mechanical door with radial locking pistons, red-orange haze | Scene 4, Gameplay begins |
| Power room (electrical task) | Rusty junction boxes, analog ammeter, red/green lamps | Electrical restoration |
| Surface HQ | Dim operations room, CRTs, desk lamps, pinned documents | Scene 2.1 |
| Personal containment room | Arched bunker, glass cases on plinths, gas cylinders, red CRT readouts, hazard tape | Personal containment room |
| Exterior (intro) | ✅ Isolated snowy mountains at night, a bunker facade cut into the cliff, warm windows, an armoured truck | Scene 2 (the snow version). The jungle Scene 1 is mood only, for headlights in fog. |
| Sector A Administration | Towering paper archives, a backlit silhouette | Sector A Offices |
| Sector B Labs | Suspended specimen containers, catwalks, teal light | Sector B (⚠ third-party concept art; mood only) |
| Sector C Containment | Colossal vessel venting red light, grated floors | Sector C (⚠ contains SCP text and logos; scale and light only) |
| Sector D Impossible | Recursive white-concrete stairs, Escher-like, too clean | Sector D |
| Sector X Forbidden | White monolith, colossal stone hands, black sky, pure white light | Sector X |

### Containment chamber and artifacts (M4)
- Vault events: emergency red and vault haze; status lamp amber only while `Authorized`. No flashing, no camera shake.
- Reveal: one cell SpotLight fades in, coloured by rarity (`Config/Artifacts.RarityLight`): cyan (Common–Rare), vault haze (Epic, Legendary), forbidden white (Forbidden).
- Artifacts are original, low-poly, built-in materials, no textures; Neon only as small dim accents (`assets/README.md`).
- Known shortfalls (dark chamber, red wash, readability): ROADMAP, M7 visual polish backlog.

## 5. Entity visual identity
| Entity | Direction | Reference notes |
|---|---|---|
| The Listener | Very tall, gaunt and eyeless, built around hearing. **An original silhouette is required** (owner approves). | ⚠ `ennemies/The Listener.jpg` closely resembles a famous third-party creature design. Do not copy its horn/speaker head. |
| The Mimetic | A "facility worker who is wrong": faceless, hard hat, filthy coat, flooded corridors with amber lamps | `ennemies/The Mimetic.jpg` |
| The Reflection | Emerges from mirrors and cracked glass; pale, with grasping hands | ⚠ The file **`ennemies/The Broadcaster.jpg` actually shows the Reflection concept** (mirror). The filenames are swapped and the originals are kept unchanged. |
| The Broadcaster | Lives in CRT static; long-haired figure in TV noise; corrupts screens and announcements | ⚠ The file **`ennemies/The Reflection.jpg` actually shows the Broadcaster concept** (static TV). It echoes a famous film scene, so use the CRT-static idea only. |
| The Origin | Colossal presence filling an arch, acid green | ⚠ Third-party poster style with a franchise-like creature. Use palette and scale only. **An original design is required** (owner approves). |
| General | `Artistic direction/Unnatural entities.jpg`: thin backlit humanoid at the end of a ribbed tunnel, grey-green fog | Silhouette rule |

## 6. Task visual language
| Task | Look | Reference |
|---|---|---|
| Electrical restoration | Colour-coded crossed wires, numbered terminals, ammeter, breaker lamps | tasks/Electrical restoration |
| Security surveillance | Green night-vision CRT wall, 2×6 | tasks/Surveillance operation (⚠ commercial-game screenshot; layout only) |
| Frequency calibration | Green oscilloscope waveform, chunky knobs | tasks/Frequency calibration |
| Pressure regulation | Gauge cluster, red valve wheels, clipboard log | tasks/Pressure regulation |
| Anomaly identification | Glowing containment cube, floating objects | tasks/Anomaly identification (⚠ SCP signage; concept only) |
| Evidence reconstruction | Desk lamp, card index, photos, node-graph wall | tasks/Evidence reconstruction |

## 7. Reference index (`references/robloxgameimgref/`)
| Folder | Files | Categories |
|---|---|---|
| Artistic direction | Brutalist architecture, Unnatural entities; 2 screenshots of 2026-12-12 and 2 UNSEALED concept images (below) | Industrial/brutalist, underground, lighting, entities |
| facility/lighting | 4 screenshots of 2026-12-12 (below) | Practical lighting, readable darkness, industrial horror |
| cinematic intro | Scene 1 Arrival, Scene 2 The facility, Scene 2.1 Inside the facility, Scene 3 The descent, Scene 4 Gameplay begins | Cinematic, exterior, HQ, analog tech, emergency lighting, vault door |
| ennemies | The Broadcaster, The Listener, The Mimetic, The Origin, The Reflection (Broadcaster/Reflection swapped) | Horror entities |
| Personal containment room | Personal containment room | HQ, artifact displays |
| sectors | Sector A–D, Sector X | Underground facilities, impossible architecture, supernatural |
| tasks | Anomaly identification, Electrical restoration, Evidence reconstruction, Frequency calibration, Pressure regulation, Surveillance operation | Analog tech, CRT terminals, task concepts |

### Owner references added 2026-12-12 (#066; reviewed for the PowerRoom lighting pilot)
Inspiration only, not designs to copy, textures or redistributable files. **Source: owner screenshots, original creators and licences unknown** (no attribution recorded; none invented). Files keep their screenshot names. The requested `facility/Architecture`, `Materials` and `Industrial assets` folders do not exist; nothing was moved or renamed.

| File | Shows | Useful principles | Cautions |
|---|---|---|---|
| `Artistic direction/Screenshot 2026-12-12 222841.png` | Photo: underground plant room, corroded pipe runs, valve wheels, filter tanks, ribbed green-painted tunnel, workbench | Aging painted steel over concrete; rust on pipes and fittings, not everywhere; dense services overhead; abandoned work surface | Evenly lit HDR photo: a material and architecture reference, not an exposure target |
| `Artistic direction/Screenshot 2026-12-12 223038.png` | Photo: analog control room, mimic-diagram panels, rows of switches, warm ceiling fixtures | Interrupted human operation; analog switchgear language; warm practical fixtures over work surfaces | ⚠ Identifiable real people; never reuse the image. Warm cream palette and bright exposure differ from §2 |
| `facility/lighting/Screenshot 2026-12-12 223109.png` | Near-black industrial space, one caged amber lamp, grated floor, pipe silhouettes | Readable darkness: one motivated practical, forms read as silhouettes against its glow | Very dark; gameplay needs more floor read than this |
| `facility/lighting/Screenshot 2026-12-12 223115.png` | Wet concrete corridor, cold wall fixtures on both sides, bright cold doorway at the far end, crates | Rhythm from repeated practicals; far-end cold source as the target (matches the §4 corridor recipe); wet floor catching light | Likely a render or generated image (unverified). Roblox cannot reproduce the wet reflections cheaply |
| `facility/lighting/Screenshot 2026-12-12 223121.png` | Photo: switch room, cold fluorescent tube, green-painted switchgear with gauges, warm amber room beyond a doorway | Cool/warm separation between spaces; switchgear cabinet language; floor lit by the overhead tube | Teal grade is more saturated than wanted (avoid saturated cyan) |
| `facility/lighting/Screenshot 2026-12-12 223125.png` | Red-lit circular vault door with radial pistons in haze | Red as the event colour around the vault door | Likely a render or third-party still (unverified). Supports reserving strong red for the vault event (Q4) |

**Consistency with the approved direction:** the lighting references agree with §1 (darkness first, motivated practicals, silhouettes) and §4. The two photographs are brighter and warmer than §2; they inform materials, wear and machinery only, so the palette is unchanged. How the pilot used them: [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §10.

### UNSEALED concept images (owner, #068): primary art references for the Blender kit
Owner-supplied concept art for UNSEALED. They are **targets for the shapes, materials and asset families, not geometry, layout or exposure specs** (DECISIONS 2026-12-16 #068).

| File | Shows | Used for |
|---|---|---|
| `Artistic direction/UNSEALED_concept_asset_families.webp` | The PowerRoom asset families | The six kit families of the pilot (switchgear, transformer, pipe, cable tray and conduit, lamps, pilaster) |
| `Artistic direction/UNSEALED_concept_powerroom_environment.webp` | A plant-room corridor: finned grey-green transformers with red-brown bushings on skids, a row of switchgear with gauges, louvres and handles, a ceiling ladder tray, caged bulkhead lamps on conduit, fluorescent fittings, concrete pilasters and a dark green lower wall band | Kit shapes and dressing density; the mockup comparison ([M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §13.7) |

Caution: the environment image is far brighter and more evenly lit than gameplay. §1–§3 and the approved #067 lighting stay the exposure reference; the concept image is never an exposure target.
