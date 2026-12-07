# UNSEALED — Visual Direction

This document replaces re-analysing `references/`. The images there are **inspiration only**. They are not licensed textures or assets, and several contain third-party IP (marked ⚠).

## 1. Core rules
- **Darkness first.** Each space gets one motivated light source. Use heavy volumetric fog and long silhouettes.
- **Grounded architecture, impossible phenomena.** Raw concrete, steel, pipes and analog machines look believable. The supernatural breaks those rules.
- **Show entities as silhouettes against light.** Never in close, detailed views. Use few jumpscares.
- **Keep the UI minimal and diegetic** where possible: CRTs, gauges, paper, lamps.
- **Never:** simulator colours, cartoon UI, SCP branding or numbering, or copies of third-party creatures.
- ✅ **Tone:** suspense first, minimal blood.

## 2. Palette
| Role | Hex | Use |
|---|---|---|
| Shadow | `#07090B` | Ambient floor, deep shadow |
| Concrete base | `#2B3238` | Walls and floors (cold blue-grey) |
| Fluorescent cyan | `#7FB8D9` | Corridor and tube fill light |
| Sodium amber | `#E8A64A` | Practical lamps, desk lamps, wall lamps |
| Emergency red | `#E0201C` | Alarms, beacons, vault events |
| CRT green | `#5BE36B` | Terminals, oscilloscopes, night-vision feeds |
| Vault haze | `#C2401E` | Vault-door interior and opening sequence |
| Forbidden white | `#F2F4FF` | Sector X and Forbidden tier only |

## 3. Roblox lighting baseline (starting values; tune in M2)
- **Lighting**
  - `Technology = Future`
  - `Ambient` and `OutdoorAmbient` near black (`#0A0C0F`)
  - `Brightness ≈ 0` underground, `ClockTime = 0`
  - Remove `SunRays` underground
- **Atmosphere:** `Density ≈ 0.35`, low `Haze`, `Color`/`Decay` cool grey-blue
- **ColorCorrection:** `Saturation ≈ -0.2`, `Contrast ≈ 0.1`, slight cool tint
- **Bloom:** low intensity, so only practical lights glow
- **DepthOfField:** off or subtle, mainly for cinematics
- **Lights:** PointLight and SpotLight practicals. Allow only 1–2 shadow-casting lights per room, because of mobile cost.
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
| Artistic direction | Brutalist architecture, Unnatural entities | Industrial/brutalist, underground, lighting, entities |
| cinematic intro | Scene 1 Arrival, Scene 2 The facility, Scene 2.1 Inside the facility, Scene 3 The descent, Scene 4 Gameplay begins | Cinematic, exterior, HQ, analog tech, emergency lighting, vault door |
| ennemies | The Broadcaster, The Listener, The Mimetic, The Origin, The Reflection (Broadcaster/Reflection swapped) | Horror entities |
| Personal containment room | Personal containment room | HQ, artifact displays |
| sectors | Sector A–D, Sector X | Underground facilities, impossible architecture, supernatural |
| tasks | Anomaly identification, Electrical restoration, Evidence reconstruction, Frequency calibration, Pressure regulation, Surveillance operation | Analog tech, CRT terminals, task concepts |
