# M7-P3 creative direction proposal (#065)

**Status (#066):** the creative direction is **provisionally approved** with refinements (planning director, owner decisions Q1–Q5, Q11, Q12; [DECISIONS](DECISIONS.md)). Everything not listed under "Approved decisions" below stays **Proposed**. [VISUAL_DIRECTION](VISUAL_DIRECTION.md) stays the authority. The PowerRoom lighting pilot is §10 (C, accepted by the owner as an intermediate improvement only, #066B) and §11 (Option D, **at the owner's visual approval gate**, not approved).

**Approved decisions (#066):**
- **Q1, approved with refinement:** an aging industrial installation sealed during normal operation: analog machinery, interrupted work, signs of a sudden evacuation. **1987 is a provisional aesthetic reference, not a canonical year or lore.**
- **Q2, approved:** supplementary dim lights are allowed where readability and atmosphere need them, within budget; prefer convincing, motivated light.
- **Q3, approved for visual testing only:** a slightly lighter concrete palette (the palette in VISUAL_DIRECTION §2 is unchanged until the owner judges the test).
- **Q4, approved:** the strongest red vault light is reserved for the vault event; verify the runtime transitions before the wider vault pass.
- **Q5, not approved:** restoring power lights no additional rooms; existing gameplay consequences stay.
- **Q11, resolved:** the M6 acceptance and duration decision satisfy the "duration before substantial art" condition.
- **Q12, approved:** the P3 skills mapping uses the capabilities actually available; nothing new installed ([SKILLS](SKILLS.md)).
- **Constraints:** light colours are a flexible hierarchy, not a mandatory code; avoid saturated cyan and futuristic neon; pilaster spacing is a modular starting point; storytelling shows former human activity and interrupted work; no new canonical lore without approval; preserve the Listener's capacity to surprise; sound-based detection stays the Listener's; artistic quality is never traded for darkness metrics.

*Below, §0–§9 are the #065 proposal text. Where they conflict with the decisions above, the decisions win.*

## 0. Sources and limits
- **Captures:** the 35 M7-P1 baseline images (`docs/screenshots/M7_P1_baseline/`, README and `manifest.json`), taken in #054 from the M6 candidate place. Studio-owned geometry and Lighting have not changed since: every later M7_WORKING save was a Rojo code sync. Edit captures have no player light. Play captures were teleported with hook-driven states (simulated). Review sheets: §9.
- **Dimensions and light values:** read from `places/recovery/M2_Facility_Rebuild.luau` (M2 snapshot) plus the M3–M6 patch scripts and the code. They were **not re-read from the live place** in this session. P3-A starts by confirming them in Studio.
- **Labels:** *Observed* = visible in the captures or stated by code/data. *Proposed* = an artistic recommendation. *Hypothesis* = a cause still to be checked in Studio.
- Near-black percentages in the manifest are diagnostic only, never acceptance thresholds (DECISIONS #054).

## 1. Facility-wide observations
- **Darkness without hierarchy (observed).** In true pixels most views are a black frame with a few lens dots. Darkness is the intended mood. The problem is that no room reads as a shape before the flashlight finds it, so mood, navigation and the Listener's silhouette all depend on one 50° cone.
- **Short light ranges (hypothesis).** Ceiling lights have ranges close to their mounting height: corridor tubes are Range 14 about 10–11 studs above the floor, the PowerRoom tube Range 18 about 15 studs up, the tunnel lamps Range 13 about 10 studs up. Roblox light falloff reaches zero at Range, so floors get almost nothing. The ServiceTunnel lamps (Brightness 1.1) visibly light no wall even beside the lens. Check this first in P3-A.
- **Very dark albedo (observed).** Concrete `(43,50,56)` = palette "Concrete base" `#2B3238`, painted steel `(58,66,62)` / `(60,64,52)`. Under dim practicals these surfaces stay black, which flattens every falloff.
- **Material scale (observed).** CorrodedMetal on large blocks (lift cage posts, transformers, vault gas cylinder) reads as noisy camouflage up close (`PR_03`, `PR_03b`, `FE_01_blockedByPost`). On thin members (pipes, braces) it reads well.
- **Graybox signature (observed).** Plain boxes stand in for cabinets, switchgear, transformers, lockers and cases. The structural shells are clean, consistent and correctly scaled.
- **Strong existing compositions (observed):** `MC_02` (amber junction pool, column, pipes, dark doorway), `PR_02` (task-lit junction box), `SA_01` (axial view to the red-framed vault door) and `VC_03` (door open on the lit pedestal). The direction below builds on these rather than replacing them.

## 2. Six-room audit

### 2.1 FreightElevator (spawn and extraction)
- **Strengths (observed):** a distinctive rusted cage of posts and diagonal braces; red beacons; amber hazard stripes; the readable `FREIGHT LIFT B-2 MAX 4000 KG` sign; the north opening frames the corridor (`FE_01b`).
- **Composition (observed):** `Cage.Post` blocks the default spawn view (`FE_01_blockedByPost`). The 60-stud shaft is never read: ShaftLight (0.6 / 62, down) shows no structure.
- **Lighting (observed):** WorkLamp (SpotLight 2.2 / 26 / 80°, shadows) makes a good pool by the lever (`FE_02`). Inside the cage players stand in darkness without the flashlight; the beacons (0.8 / 10) light no surface.
- **Landmarks:** the lift reads from the corridor (`FE_03`) through the beacons and stripes. That return landmark works.
- **Materials and graybox (observed):** every cage member is CorrodedMetal at one scale; EquipmentCase ×4 and LiftControlBox are plain boxes; the lever is a stick.
- **Storytelling (proposed):** the lift is the team's only lifeline. Contrast a fresh corporate inspection tag with 1987 decay.
- **Blender candidates (proposed):** caged lamp housing, control box shell (same footprint), shaft rails and chains (non-colliding, above head height), equipment crates.
- **Preserve:** `Markers.ExtractionPoint` (19.2×10×19.2), `PlayerSpawn`, cage collision, the `LiftLever` prompt and `LiftControlBox` (the box already blocks the prompt's sight line at about 1 stud). RoundController tints **every Light and Neon lens under `FreightElevator.Lights`** to sodium amber during departure, so any lamp added there joins that effect.

### 2.2 MainCorridor (the spine and the junction hub)
- **Strengths (observed):** a long axial corridor (16 × 52) with a lit target at the north end; the junction (32 × 32) has the facility's best warm pool (JunctionCageLamp, PointLight 1.6 / 22, shadows) around a column (`MC_02`).
- **Composition (observed):** flat, featureless corridor walls; three identical cabinets on the east wall; one ceiling pipe run; frame ribs that show only under the flashlight.
- **Lighting (observed):** Tube1 and Tube3 (SurfaceLight 1.2 / 14) leave the floor almost unlit; Tube2Dead is a good existing beat. The recipe's "single cold blue source at the far end" (FarEndColdSource 1.6 / 22) is not legible: the far end reads red and amber.
- **Landmarks (observed):** the lit north-end target reads from the lift (wayfinding works); the junction is the natural hub.
- **Storytelling (proposed):** stencilled sector and route markings, a cabinet left open, the dead tube kept dead.
- **Blender candidates (proposed):** wall pilasters (rhythm), cable tray, pipe run with brackets, fluorescent housings, cabinet shells.
- **Preserve:** `Junction.ColumnNavVolume` (Listener navigation), floors with CanQuery on (noise ground probe), the clear 16-stud width, door openings, `EntitySpawnPoints.Listener1_Junction`.

### 2.3 PowerRoom (electrical task; proposed pilot)
- **Strengths (observed):** `PR_02` is the best task read in the game: TaskLamp (SpotLight 4 / 26 / 75°, shadows), round ammeter, red/green lamp row, conduits fanning upward.
- **Composition (observed):** the entry view (`PR_01`) is black: lens dots, a red disc and one transformer silhouette. The room is 34 × 34 with 16-stud walls; the switchgear row and the MainBreaker (the second objective) are readable in no capture.
- **Lighting (observed):** before power the room has one pool (the task lamp). CeilingTubeDim (0.8 / 18) is server-controlled (drop-out, then 1.4 after power); PassageLamp 0.8 / 12.
- **Materials and graybox (observed):** transformers are CorrodedMetal blocks (6×8×4, 4×6×6) that read as camouflage; switchgear ×4 are plain 3.2×7×1.4 boxes; the cable tray is one slab; insulators are plastic stubs.
- **Storytelling (proposed):** the last shift stopped mid-repair: a lockout tag on the breaker, a maintenance chart dated 1987, a tool tray left open. Cable trays converge here and leave toward the vault (§3, "follow the power").
- **Blender candidates (proposed):** switchgear cabinet, transformer, cable tray, pipes and fittings, caged lamp, fluorescent housing, pilasters, door frame.
- **Preserve:** `JunctionBoxWall` with `Panel.PromptAttachment`, `TerminalLamp1`–`5` and `CircuitLamp` (names and order); `MainBreaker` (`Plate`, `Hinge`, `PromptAttachment`, `Handle`, `ReadyLamp`, `ReadyGlow`; Handle and ReadyLamp keep CanQuery off); the four `SwitchgearLamp` parts as **direct children of `Props`** (TaskService finds them by name there); `Lights.CeilingTubeDim.Lens.SurfaceLight` (path read by TaskService); `ElectricalTaskPoint` and its `Approach`. Prompts use line of sight, so any mesh near a prompt needs CanQuery off.

### 2.4 ServiceTunnel (alternate route)
- **Strengths (observed):** a narrow L (12 wide, 11 high) with crowded pipes, brackets, a valve wheel and a bend box. Good tension, and the spectator camera passed here with 0 clip frames (#059).
- **Composition and lighting (observed):** black without the flashlight even beside a lamp lens (`ST_02b_noflash`); with it, olive concrete fills the frame (`ST_02b_flash`). There is no landmark at the bend and no sense of direction. `ST_01` was framed outside the tunnel. ROADMAP already lists "the unpowered tunnel is near-invisible".
- **Storytelling (proposed):** water staining, a chalked arrow, a pressure log on the bend box.
- **Blender candidates (proposed):** pipes, elbows and fittings, one caged lamp at the bend.
- **Preserve:** clear width and height (no crouch or jump), `Listener2_Tunnel`, nothing protruding into the spectator boom path.

### 2.5 SecurityAntechamber (checkpoint and terminal)
- **Strengths (observed):** `SA_01` is the strongest wayfinding composition: shutter jambs and hazard posts frame the red arch, which frames the vault door at the end of the axis. The CRT green confined to the terminal is correct.
- **Composition (observed):** the terminal reads as a flat green rectangle on a box (`SA_02`); lockers, booth and walls are flat.
- **Lighting (observed):** RoomTube (2.2 / 18) and CheckpointTube (1 / 12); VaultArchEmergency (red PointLight 1.2 / 18, shadows); CRTGlow (0.6 / 7).
- **Storytelling (proposed):** a sign-out sheet whose last entries date from 1987; a booth window with a logbook; one locker forced open.
- **Blender candidates (proposed):** locker bank, booth frame, terminal housing shell (same footprint and prompt), door frame.
- **Preserve:** the `SecurityTerminal` model and its prompt, shutter and arch collision, and the axial sight line to the vault door.

### 2.6 VaultChamber (the seal)
- **Strengths (observed):** the facility's set piece: circular door with hub, 16 frame segments and radial pistons; ribbed frames down the approach; ceiling pipes; framing props; the open door reveals the pedestal on axis (`VC_03`).
- **Composition and lighting (observed):** everything is red in every state (EmergencyWest/East 1.2 / 18, DoorHazeStrip 3.2 / 20, DoorKeyLight 2.8 / 20), so Locked, Authorized and Opening share one look. The door face is flat, smooth red up close (`VC_02_*`); the artifact is small and hard to read. ROADMAP "M7 visual polish backlog" already lists the dark chamber, the red wash and the pedestal.
- **Storytelling (proposed):** the "impossible" layer concentrates here (§3).
- **Blender candidates (proposed):** pedestal (backlog), bolt ring and rim detail for the door (only after the pilot, because the door assembly moves; see §5).
- **Preserve:** the whole `VaultDoor` hierarchy that VaultService animates; `Hub` prompt; `PedestalTop` (artifact placement), `Placard`, `ContainmentCollar`, `SlideRail`; `Lights.EmergencyWest`/`EmergencyEast`/`DoorHazeStrip`/`CellLight` (paths read by VaultService); `VaultDoorPoint`, `ArtifactRevealPoint`, `Listener3_Vault`.

## 3. Unified direction: "Sealed mid-shift" (provisionally approved, #066; 1987 is a provisional aesthetic reference only)
A Cold-War state utility facility that was maintained, then abandoned in the middle of a shift. Grounded everywhere; wrongness grows only toward the vault. This extends VISUAL_DIRECTION §1 rather than replacing it.

- **Architectural language:** poured concrete shells (unchanged), with **pilasters about every 8 studs** for rhythm (a modular starting point, not a rule; #066), and an **institutional two-tone wall**: a painted lower band about 4 studs high (dark olive-grey steel tone) under bare concrete. The band gives a horizon line in the dark, which helps navigation and the first read of a room. Openings get steel door frames. Floors stay primitive (noise probe).
- **Infrastructure tells the route ("follow the power"):** one consistent cable and conduit run leaves the PowerRoom junction box, crosses the corridor ceiling and enters the antechamber and the vault door. Players who restore power can see where the power goes. Other services are colour-coded by function: rust-brown steam, grey water, black cable bundles.
- **Materials:** built-in materials (DECISIONS #054). Concrete for structure, Slate floors, Metal for painted steel, DiamondPlate in the lift and on catwalks. CorrodedMetal only on thin or genuinely rusted members, never on large blocks. SmoothPlastic for insulators and plates, Neon for lit lenses, Glass for dead ones. Wear comes from geometry (dents, open panels, missing parts), not from decals everywhere.
- **Colour palette:** the VISUAL_DIRECTION palette is unchanged. Proposed refinement: lift the concrete albedo slightly so practicals produce readable falloff (open decision Q3). Light colour follows a **flexible hierarchy, not a mandatory code** (#066), with desaturated tones and no saturated cyan or neon: **cyan = circulation, amber = task and practical, red = vault and alarm events (strongest red reserved for the vault event, Q4), green = terminals, forbidden white = Forbidden reveal only.**
- **Lighting hierarchy (per space):** *Key*, one motivated practical (unchanged rule). *Accent*, objectives and landmarks. *Bounce*, at most one or two dim non-shadow lights that extend the key's pool so walls read as shapes (open decision Q2). *Player*, the flashlight, which stays necessary for detail and reading but no longer for basic orientation.
- **Detail density, three tiers:** A, objective zones (junction box, breaker, terminal, vault door, lift lever): most detail and light. B, landmarks (junction column, antechamber arch, lift cage): medium. C, transit walls: rhythm only (pilasters, band, pipe run), with darkness carrying the rest. Routes stay clear; dressing stays within about 0.5 stud of walls and ceilings.
- **Room identity:**

| Room | Identity | Dominant light | Signature |
|---|---|---|---|
| FreightElevator | The lifeline | amber work lamp, red beacons | rusted cage, shaft chains, inspection tags |
| MainCorridor | The spine | cold cyan tubes (one dead); warm hub at the junction | pilaster rhythm, cabinets, conduit overhead |
| PowerRoom | The heart | amber task lamp; cold tube after power | transformers, switchgear row, converging trays |
| ServiceTunnel | The throat | one amber practical at the bend | crowded pipes, wet concrete, darkest room |
| SecurityAntechamber | The checkpoint | neutral tubes, CRT green | shutter, booth, lockers, axial view of the vault |
| VaultChamber | The seal | neutral and cold until authorised; red as the event | ribs, circular door, rarity-lit cell |

- **Environmental storytelling:** restrained and diegetic: 1987 logs, lockout tags, sign-out sheets, chalk marks, forced lockers. No SCP branding or numbering, minimal blood. Readable text needs a small custom texture (Q7) and owner-approved wording (Q10).
- **Horror atmosphere:** pools of light separated by real darkness, silhouettes at the end of sightlines, rare quiet wrongness near the vault (for example frost that is too regular on the ribs, a frame slightly off-square). Visual only, never a mechanic.
- **Consistency with the Listener and artifacts:** the Listener is pale and mineral-crusted. Keep the environment cool and darker than its body, avoid bone or pale stone dressing, and give each hunting room one backlight at a sightline end (corridor far end, tunnel bend, PowerRoom task lamp) so it reads as a silhouette (VISUAL_DIRECTION §5). The kit shares the artifacts' language: low-poly, built-in materials, restrained bevels, Neon only on small lit parts. The vault cell stays neutral so rarity colours read.

## 4. Lighting production plan (P3-A; nothing implemented)

### 4.1 Runtime lighting that the pass must respect
| Owner | What it changes | Consequence for the pass |
|---|---|---|
| `Config/Flashlight` + FlashlightController | Own SpotLight 1.8 / 45 / 50°, shadowed; teammates' lights without shadows | Judge every room with the flashlight on and off. No flashlight change proposed (Q6). |
| TaskService | PowerRoom `CeilingTubeDim` drops out for 0.2 s and returns at 1.4; `SwitchgearLamp` colours; terminal, circuit and ready lamps; `ReadyGlow` | Studio values are remembered at boot and restored on reset, so a Studio retune needs no code change. Keep the Studio tube value **below 1.4** so power still "returns brighter". |
| VaultService | Emergency lights to 2.0 during opening and back to their Studio value at `Open`; DoorHazeStrip to 5.0 from unseat to `Open`; CellLight fades 0 → Studio brightness over 1.5 s in the rarity colour | Lowering the Studio emergency and haze values makes red the event with **no code change**, and the reveal then happens in neutral light (helps the M4 backlog). |
| RoundController (client) | Every Light and Neon lens under `FreightElevator.Lights` tweens to sodium amber ×1.25 during departure and a successful Results | New lift lamps join the effect automatically. |
| Listener cue twin | Screen-edge glow only | No world-light interaction. |

Renaming or moving any light named above breaks a service lookup at boot.

### 4.2 Budgets
ARCHITECTURE §9: ≤ 32 lights, ≤ 8 per room, ≤ 2 shadow-casting per room, ≤ 8 shadow-casting in total (plus the own flashlight). Current: 24 lights, 6 shadow-casting (FE 1, MC 1, PR 1, SA 1, VC 2). The plan below ends at about **28 lights and 7 shadow-casting**, leaving one shadow in reserve.

### 4.3 Room plan (starting values; tune against captures)
Global Lighting (Ambient, Exposure, Atmosphere, Grade, Bloom) stays as it is in the first pass. Change it only if room-level fixes fail, because a global lift flattens every room at once. Rule of thumb: a ceiling fixture meant to light a floor gets Range ≥ 1.5 × its mounting height.

| Room | Proposed changes | Lights / shadows after |
|---|---|---|
| PowerRoom (first) | Keep TaskLamp. Add one dim non-shadow lamp over the switchgear and MainBreaker so the second objective reads before power. CeilingTubeDim range 18 → about 24 (Studio brightness stays under 1.4). Consider a longer ReadyGlow range so the breaker face shows its ready state. | 5 / 1 |
| MainCorridor | Tube1/Tube3 range 14 → about 20 at about 1.0 brightness; keep Tube2Dead. Make FarEndColdSource legible as the cold end source (check its placement). Junction lamp unchanged (hub). | 5 / 1 |
| ServiceTunnel | Find out why LampLegA/B light nothing (Hypothesis: range vs height). Turn the bend into the key: a shadowed amber practical as the Listener's backlight (the one new shadow caster). Legs dim. | 3 / 1 |
| SecurityAntechamber | CheckpointTube range 12 → about 16. Lower VaultArchEmergency so the arch frames instead of washing. Green stays confined to the CRT. | 4 / 1 |
| FreightElevator | Re-aim WorkLamp to cover the lever and the cage mouth. Add one non-shadow caged lamp inside the cage roof so spawn and the extraction countdown read. Shaft structure comes later (Blender). | 5 / 1 |
| VaultChamber | Emergency West/East 1.2 → about 0.35 and DoorHazeStrip 3.2 → about 1.5 in Studio (code raises both during the opening). DoorKeyLight to a cold neutral so the door's form reads while Locked. Optional dim non-shadow fill in the cell for the artifact. | 6 / 2 |

### 4.4 Comparison captures
- Reuse the P1 camera transforms (README table) in Play mode, flashlight off/on pairs, powered and unpowered for the PowerRoom, Locked, Authorized, Opening and Open for the vault. Same viewport (1920×1020) and **one fixed graphics quality level** (P1 used Automatic; Q13).
- **New framings needed at P3-A start (not now):** the switchgear and MainBreaker (no usable P1 view), the tunnel bend (`ST_01` was outside the tunnel), and the inside of the lift cage facing the lever. They are BEFORE images for the pass, and they would not change any decision asked for here, so they were not collected in this session.
- BEFORE/AFTER sheets come from the same script that made the review sheets (§9).

### 4.5 Proposed acceptance criteria (owner-judged; numbers are diagnostics)
1. From each room entrance, with the flashlight off, a viewer can tell the room's shape, its exits and where the objective is.
2. The flashlight is still needed to read objectives, text and detail.
3. Each objective reads at prompt distance (8 studs) with the flashlight on.
4. In each room where the Listener hunts, at least one sightline backlights its silhouette.
5. Colour meaning holds: red appears only at vault or alarm events, green only on terminals.
6. All code-driven light events still play: power drop-out and return, the vault timeline and reveal, the lift amber shift, reset restoring the new Studio values.
7. Budgets in §4.2 hold, and a focused Studio client averages ≥ 60 FPS at the worst view.
8. The owner approves the BEFORE/AFTER sheets.

## 5. Blender production plan: PowerRoom pilot (P3-C; no meshes made)
**Why the PowerRoom:** it holds the most kit types in one place (switchgear ×4, transformers ×2, pipes, cable tray, fixtures, a door), its weakest views are the worst in the facility, both objectives are there, and it has none of the vault door's moving-assembly risk. MainCorridor would test rhythm pieces but not hero props.

**Workflow:** headless Blender Python (`blender.exe -b` with repo scripts in `assets/blender/scripts/kit_*.py`), one batched build script per piece family, sources in `assets/blender/kit/`, exports in `assets/export/kit/`. Each piece gets one batched review contact sheet (front, ¾, side, top, wire); 2–4 visual inspections per asset. Programmatic checks first: bounds, tri counts, one material per mesh, UV metrics, origin.

**Conventions (from [assets/README](../assets/README.md) "Conventions", plus kit rules):**
- 1 Blender unit = 1 stud; front faces −Y; FBX Forward Z, Up Y, `FBX_SCALE_UNITS`; one material per mesh; at most 4 MeshParts per prop; 1-segment bevels on large hard surfaces only; smooth by angle 30°.
- **Pivot by mounting:** floor props at bottom centre (existing rule), wall props at the centre of the mounting face, ceiling props at top centre, pipes on their axis at the segment start.
- **UVs:** one set at a constant world-scale texel density across the kit, so built-in material textures tile alike on every piece and match neighbouring Parts. How Roblox maps built-in material textures on MeshParts must be confirmed against the current docs in the pilot.
- Names `Kit_<Piece>_<Variant>`; Blender material `Kit_<RobloxMaterial>_<Colour>` (preview only).

**Roblox integration and collision:**
- Kit meshes are **visual only:** CanCollide, CanTouch and CanQuery off; CollisionFidelity Box; CastShadow off on small dressing.
- A replaced graybox part **stays as the collider** (Transparency 1, original collision and query flags), so player collision, Listener navigation, the noise probe, prompt line of sight and the spectator sweep stay identical. This is the pattern the fwjelaa vault describes (Exporting and Validating Models for Roblox, §6).
- The spectator camera sweeps against collidable parts only (`SpectatorView`, `RespectCanCollide`), so non-colliding dressing must not protrude into open space where the boom travels. Re-check spectator clipping in the PowerRoom and the tunnel after dressing.
- Objective parts keep their names, parents and CFrames (§2.3 list). Kit meshes go in a `Kit` folder inside the room's `Props`.
- Uploads go through Studio's 3D Importer under the owner's account, only on explicit authorisation per batch. IDs go in the assets/README registry, plus a recovery patch script in `places/recovery/` and BEFORE/AFTER `.rbxl` checkpoints.

**Textures:** built-in materials by default. A selective custom texture only where geometry cannot carry the information: one shared signage and label atlas (≤ 1024², ColorMap only) for plates, stencils and gauge faces. MaterialVariants (at most two) only if built-in painted steel fails the pilot comparison. Both need approval (Q7). Remember that TextureID overrides Material on a MeshPart.

**Performance checks (per integration step):** Facility parts, instances, MeshParts, lights and shadow lights by script; `GetTriangleCompositionAsync` and draw calls at the fixed views (P1 baseline: 416–3,152 tris and 9–16 draw calls per view; budget 300k and 400); focused client FPS at the worst view; texture memory if a texture is added; Listener path lengths from each spawn to each objective approach unchanged; the default 2-client regression at reduced quality.

## 6. Revised modular asset inventory (proposed)
Dimensions come from the M2 rebuild data (to confirm live). Door openings are 10 or 12 studs wide and 10 or 12 high; room heights: lift landing 14, corridor about 12, PowerRoom 16, tunnel 11, antechamber 12–14, vault 24. Existing pipe diameters: 0.6–1.6.

| # | Piece | Size and variants | Tris (budget) | Pilot use | Later rooms | Verdict |
|---|---|---|---|---|---|---|
| 1 | Straight pipe | Ø 0.6 / 0.8 / 1.1 / 1.6; 4 and 8 stud lengths | ≤ 48 each | wall pipes, passage pipe | MC, ST, VC | Keep |
| 2 | Pipe elbow 90° | the same 4 diameters, bend radius 1.5 Ø | ≤ 200 | wall-pipe turns | ST, VC | Keep |
| 3 | Pipe fittings: flange + U-bracket | per diameter; bracket stand-off 0.3–0.5 | ≤ 150 | every pipe run | all | Keep, merged (flange and bracket as one set) |
| 4 | Wall pilaster | 2 wide × 1 deep; base, shaft (stretchable) and cap for heights 11–16 | ≤ 60 | PowerRoom walls | MC, SA, ST | Keep |
| 5 | Door frame | 10×10, 12×10, 12×12; inside the 2-stud wall depth | ≤ 300 | east door, passage | all doorways | Keep (never colliding: the M2 jamb snag) |
| 6 | Caged lamp housing | about 1.2 × 1.0 × 1.2; Housing + Lens meshes (Neon lit, Glass dead) | ≤ 400 + 40 | TaskLamp, PassageLamp, new switchgear lamp | FE, ST, VC | Keep |
| 7 | Fluorescent fixture | about 4 × 0.4 × 0.8; Housing + Lens strip | ≤ 200 + 12 | CeilingTubeDim | MC, SA | Keep |
| 8 | Switchgear cabinet | 3.2 × 7 × 1.4 (existing footprint); door, louvres, handle, nameplate, lamp socket | ≤ 1,200 | the 4 cabinets (existing `SwitchgearLamp` parts stay) | MC cabinets (variant) | Keep: pilot hero |
| 9 | Artifact pedestal | 3 × 3.4 × 3 under the existing `PedestalTop` | ≤ 800 | none | VC | Keep, scheduled with the vault |
| 10 | Transformer (oil-cooled, finned) | 6 × 8 × 4 and 4 × 6 × 6 | ≤ 2,000 | the 2 transformers (worst-reading blocks) | none yet | **Add** |
| 11 | Cable tray segment | 4 and 8 stud lengths, 1.2 wide | ≤ 150 | the cable tray; "follow the power" run | MC, SA, VC | **Add** |

Candidates after the pilot (separate approval): locker bank, terminal housing, junction box shell, equipment crate, shaft rails and chains, door bolt ring. PowerRoom pilot total: about 60–90 MeshParts and ≤ 15k added triangles, all instanced from about 15 unique meshes.

## 7. Proposed P3 sequence
1. **P3-0 (this session):** direction, lighting and pilot plan. **Approval gate.**
2. **P3-A lighting pass (Studio only, no meshes):** protective copy of M7_WORKING; confirm the live light inventory and dimensions; BEFORE captures, including the 3 new framings; PowerRoom first, then MainCorridor, ServiceTunnel, SecurityAntechamber, FreightElevator, VaultChamber; regression of the code-driven light events; AFTER sheets; owner review; save with authorisation.
3. **P3-B kit specification:** freeze sizes against the live place; owner approves the inventory and any texture exception.
4. **P3-C PowerRoom pilot:** headless build and review sheets → owner approves the renders → upload with authorisation → visual-only integration → comparison and performance → owner pilot verdict.
5. **P3-D kit roll-out** to the other rooms (separate approval), the vault last because its door moves.
6. **P3-E P3 review:** full capture set, performance, 2-client regression, checkpoint. Then P4 audio.

## 8. Open decisions (owner or planning director)
**Before P3-A:** *(#066: Q1–Q5, Q11 and Q12 decided, see the top of this file; Q6 and Q13 remain open. The pilot kept the flashlight unchanged and used Automatic quality.)*
- **Q1** Approve the unified direction "Sealed mid-shift, 1987" (§3), including "follow the power" and the room identities.
- **Q2** Refine "one motivated light per space" to allow one or two dim non-shadow bounce lights per room?
- **Q3** Lift the concrete albedo a little (palette `#2B3238`, a VISUAL_DIRECTION change)?
- **Q4** Vault: red only as the event, by lowering the Studio emergency and haze values (no code change). Does Locked keep a faint red?
- **Q5** Should restored power light more than the PowerRoom (for example corridor tubes)? It would change visibility in the Listener encounter, so the default proposal is **no**.
- **Q6** Keep the flashlight values unchanged during P3-A? (Proposed: yes.)
- **Q11** Does the #065 duration decision satisfy the #054 condition "duration investigated before substantial art"?
- **Q12** Add `fwjelaa-worldbuilding`, `fwjelaa-blender-modeling` and `rbx-scene-analysis` to the SKILLS M7 row for P3? They are not listed today.
- **Q13** Fix one graphics quality level for comparison captures?

**Before P3-C:**
- **Q7** Allow one shared signage atlas (≤ 1024²) and, if needed, up to two MaterialVariants?
- **Q8** Approve the revised inventory (§6: add transformer and cable tray, merge fittings, pedestal with the vault).
- **Q9** Confirm the PowerRoom as the pilot.
- **Q10** Storytelling text: the wording, and whether the 1987 organisation has a name or insignia (no SCP style).
- **Q14** New lamps inside `FreightElevator.Lights` will also turn amber on departure. Acceptable?

## 9. Review material
- **Room sheets (true pixels):** `docs/screenshots/M7_P3_review/P3_<n>_<Room>.jpg`, n = 1 FreightElevator, 2 MainCorridor, 3 PowerRoom, 4 ServiceTunnel, 5 SecurityAntechamber, 6 VaultChamber. All 35 captures, labelled EDIT or PLAY.
- **Diagnostic lifts:** the same names with `_lifted`: gamma 0.45, used only to read geometry. **Not what players see**; judge mood from the true-pixel sheets.
- **Worth full-resolution review** (in `docs/screenshots/M7_P1_baseline/`):
  1. `M7P1_MC_02_MainCorridor_edit_unpowered_noflash.jpg`: the best existing mood, a reference for the target.
  2. `M7P1_PR_02_PowerRoom_edit_unpowered_noflash.jpg`: the best task read, the pilot anchor.
  3. `M7P1_play_PR_01_unpowered_flash.jpg`: the pilot room as a player enters it, the problem statement.
  4. `M7P1_play_SA_01_unpowered_flash.jpg`: the vault sightline to protect.
  5. `M7P1_play_VC_03_open_artifact_noflash.jpg`: the reveal composition and the red wash.
  6. `M7P1_play_FE_01b_unpowered_flash.jpg`: the spawn view, the first impression.
  7. Optional: `M7P1_play_PR_01_powered_noflash_listener_visible.jpg`, how the Listener reads in practice.

## 10. PowerRoom lighting pilot (P3-A pilot, #066) — Implemented, awaiting owner review
PowerRoom only, Studio only, no code change. Saved in `places/UNSEALED_M7_WORKING.rbxl` (415,514 B, `c735213e…2f0b`); pre-pilot copy `places/UNSEALED_M7_P3A_BEFORE.rbxl` (`49e7d7d8…dc88`, read-only). Captures and sheets: `docs/screenshots/M7_P3_powerroom_lighting_pilot/` (README there). **Every value below is provisional until the owner approves.**

### 10.1 Cause of the darkness (verified in Studio, not from scripts)
Live inventory matched the M2 data: floor top y −100, ceiling underside y −84 (16 studs), 4 lights, 1 shadowed. Hypothesis from §1:
- **Fixture height against range: confirmed for the tube.** `CeilingTubeDim` sits 15.8 studs above the floor with Range 18, so the floor gets almost nothing. Baseline powered and unpowered views look the same apart from lamp colours (`play/A_V1b_powered_noflash` against `A_V1b_unpowered_noflash`): the 0.8 → 1.4 power-on step lit no surface. The TaskLamp (14 studs up, Range 26) does reach the floor.
- **Fixture placement: an extra cause the hypothesis missed.** The breaker sits about 54° off the TaskLamp axis, outside its 75° cone, and no other light reaches the switchgear wall. The second objective was black at prompt distance (`A_V3_breaker`).
- **Dark albedo: confirmed as a multiplier.** Concrete `#2B3238` and floor `#24282C` turned the little light that arrived into near-black.
- **Geometry, not light:** from the doorway the breaker is hidden behind transformer 1 (6 × 8 × 4 block). No light can show it from there.

### 10.2 Configurations evaluated
| | A baseline | B restrained readability | C atmospheric industrial (**chosen**) |
|---|---|---|---|
| Tube | 0.8 / R 18, `#7FB8D9` | 0.8 / R 26 | 0.65 / R 26, desaturated `#98B6C6` (powered 1.4 by code) |
| Breaker light | none | wall-flush amber lamp, 1.2 / 16 / 95°, no shadow | aisle pendant aimed back at the switchgear, 1.6 / 20 / 100°, shadowed |
| Exit cue | none | none | dim warm-white lamp over the tunnel door, 1.2 / 18 / 110° |
| Surfaces | M2 colours | lifted concrete, floor, ceiling, switchgear | as B, plus a less orange transformer tint |
| Lights / shadows (room) | 4 / 1 | 5 / 1 | 6 / 2 |

B lifted the floor but left the breaker black: a lamp flush with the wall only grazes the cabinet faces (`B_V3_breaker`). C fixes that by lighting the faces from the aisle. Rejected along the way: a weaker exit lamp (0.7 / 14, invisible), and a stronger ReadyGlow (1.2 / 8 and 1.0 / 6.5 washed the west wall green; the original 0.8 / 5 stays).

### 10.3 Why C
- **Readable darkness, not ambient fill:** three pools (junction box, switchgear aisle, tunnel door) on a cool, dim floor. Walls, ceiling and corners stay dark; no global setting changed.
- **Objective relationship:** the junction pool and the switchgear pool are both amber, and the warm wash on the wall above transformer 1 tells a player at the doorway that something is lit behind it (`edit/C_V1b_doorway`, `C_V4_machinery`). The transformers read as silhouettes against those pools.
- **Breaker readable at prompt distance** with the flashlight off (`play/C_V3_unpowered_noflash`); the flashlight still adds the detail and the far wall (`play/C_V1b_unpowered_flash`).
- **Power state:** unpowered is dimmer than before (0.65), powered reaches further (1.4 at R 26), so the power-on change now reads across the floor and brings the switchgear row out (`play/C_V1b_powered_noflash`).
- **Restrained colour:** amber practicals, desaturated cool tube, one warm-white exit lamp; no new hue.

### 10.4 Exact changes (Studio, `Workspace.Facility.Rooms.PowerRoom`)
| Object | Before | After |
|---|---|---|
| `Shell` walls and lintels ×10 (room and passage), Concrete | `#2B3238` | `#40464A` |
| `Shell.RoomCeiling`, `PassageCeiling` | `#1E2226` | `#282C30` |
| `Shell.RoomFloor`, `PassageFloor`, Slate | `#24282C` | `#36393A` |
| `Props.Switchgear` ×4, Metal | `#3A423E` | `#48544C` |
| `Props.Transformer` ×2, CorrodedMetal | `#4E3E32` | `#48443A` |
| `Lights.CeilingTubeDim.Lens.SurfaceLight` | B 0.8, R 18, `#7FB8D9` | B 0.65, R 26, `#98B6C6` (Angle 120 and Face unchanged) |
| `Lights.CeilingTubeDim.Lens` (Neon) | `#50788C` | `#5C7682` |
| **New** `Lights.SwitchgearWorkLamp` (Model) | — | Housing 1.1×0.9×0.7 Metal `#26282A` at (−65.6, −88.4, −83.6) aimed at (−64.6, −94, −77.2); Lens 0.8×0.6×0.2 Neon `#BE762C`; Rod 0.15×4.4×0.15 Metal `#202224` to the ceiling; `SpotLight` Face Front, B 1.6, R 20, Angle 100, **Shadows on**, `#E8A64A` |
| **New** `Lights.TunnelDoorLamp` (Model) | — | Housing 1.1×0.9×0.7 Metal `#26282A` at (−57, −89.6, −105.4) on the north lintel aimed at (−55, −97, −96); Lens Neon `#AA9678`; `SpotLight` Face Front, B 1.2, R 18, Angle 110, no shadows, `#D6C8B0` |

All new parts are Anchored with CanCollide, CanQuery, CanTouch and CastShadow off. No material, size, position, collision or name of an existing part changed. `TaskLamp`, `PassageLamp` and `MainBreaker.ReadyLamp.ReadyGlow` are unchanged. The new names avoid every name a service looks up (`SwitchgearLamp`, `CeilingTubeDim`; the historical `BreakerLamp` name was not used).

### 10.5 How the references were applied (new references: VISUAL_DIRECTION §7)
- `facility/lighting/…223121`: cool overhead tube over warm task pools, and painted-green switchgear → desaturated cool tube, amber work light on the switchgear aisle, switchgear lifted to a grey-green.
- `facility/lighting/…223109`: one caged practical in deep darkness → only two new practicals; machinery read as silhouette against warm pools; walls left dark.
- `facility/lighting/…223115`: a lit target at the end of a sightline → the pale pool at the tunnel door as an exit cue. The same principle suits the MainCorridor far end.
- `Artistic direction/…222841`, `…223038`: interrupted work at analog switchgear → the switchgear aisle is the lit work area. Their materials and wear inform the Blender pilot, not the lighting.
- `facility/lighting/…223125`: not used in the PowerRoom; it supports Q4 (red as the vault event).

### 10.6 Verification (#066)
- **Runtime power transition, Passed (simulated):** real panel and breaker prompts, wiring through the `ElectricalTask` remote. Tube dropped out at +0.53 s and returned 0.20 s later at 1.40 with Range 26; four `SwitchgearLamp` and `ReadyLamp` green; ReadyGlow green, enabled. The new Studio values survived boot (tube 0.65 / 26 before power).
- **Prompts, Passed (simulated):** panel and breaker prompts shown and triggered with the new lamps in place (new parts have CanQuery off).
- **Other rooms, global Lighting, entities, Markers and PowerRoom geometry unchanged, Passed:** per-room fingerprints (size, CFrame, material, colour, transparency, collision, query, touch, shadow flags, light values, attachments, prompts, attributes) of the saved file equal the pre-pilot copy for FreightElevator, MainCorridor, ServiceTunnel, SecurityAntechamber, VaultChamber, Markers, Lighting and `ServerStorage.Entities`; the PowerRoom geometry fingerprint (colour and light values excluded, new lamps excluded) is also equal.
- **Navigation, collision and Listener, Passed by construction, not playtested:** no collidable part changed; new parts are non-colliding (PathfindingService and the spectator sweep ignore them). The lowest new part is 11.0 studs above the floor; the Listener model is 8.36 tall (AgentHeight 9). Listener behaviour seen in Play (wake, warning, hunt, telegraph, strikes) was normal; not a dedicated regression.
- **Flashlight, unchanged:** no code or config change; seen working in Play.
- **Budgets, Passed:** facility 26 lights / 7 shadowed (≤ 32 / ≤ 8); PowerRoom 6 / 2 (≤ 8 / ≤ 2). Facility 419 parts, 555 instances (P1: 414 / 546).
- **Performance, limited:** A and C both rendered 60.0 FPS (16.67 ms) over 4 s at the doorway view in the same Play session, Automatic quality, unfocused Studio window. That is the frame cap, so headroom was not measured; triangles, draw calls and GPU time were not measured. Treat as "no visible regression", not as a measurement.
- **Build identity, Passed:** 63 embedded scripts equal the repo, `2648:0a806faf`; no other scripts in the place.
- **Not run:** specs, Selene, StyLua (no source change; last 152/152 in #063); multiplayer and lifecycle regressions (unaffected); a human look at the result.

### 10.7 Left for Blender production (lighting cannot fix these)
- Transformers: flat blocks; CorrodedMetal at block scale still reads as camouflage up close (`C_V3_breaker`, left). Needs the finned transformer mesh (kit #10) or, as an interim, a painted-metal material (not done: outside this pilot's colour-only scope).
- Switchgear: plain slabs now visibly lit, so the missing doors, louvres, handles and nameplates show more (kit #8). The breaker is a black plate with a red stick.
- Fixtures: the lamps are boxes (caged lamp kit #6, fluorescent kit #7); the cable tray is one slab and does not read as "follow the power" (kit #11).
- Walls: now readable as blank planes; the pilaster rhythm and painted lower band (§3) are needed to give them structure.
- The breaker is hidden behind transformer 1 from the doorway (layout; not authorised to change).
- Doorway seam: the PowerRoom passage is now lighter than the MainCorridor junction; it resolves once the palette is applied facility-wide.

### 10.8 Recommendations for the other five rooms (Proposed)
1. Ceiling fixtures meant to light a floor: Range ≥ 1.5 × mounting height (MainCorridor tubes 14 → about 20; ServiceTunnel lamps; SecurityAntechamber CheckpointTube).
2. Light an objective's face from the aisle, aimed back at it; a wall-flush lamp only grazes the surface.
3. Keep the unpowered state darker than the powered one wherever code raises a light.
4. Apply the lighter concrete room by room only if the owner accepts Q3, so doorway seams stay brief.
5. Shadow budget: 7 of 8 are used. Either the tunnel bend takes the 8th (as §4.3 planned) and every other new light is non-shadowed, or the SwitchgearWorkLamp loses its shadow to keep a reserve.
6. Vault (Q4): measure the runtime emergency, haze and cell transitions first, then lower the Studio values.

### 10.9 Open decisions from the pilot
- **P1** Approve C as the PowerRoom pilot (or B, or a mix).
- **P2** Q3 test result: adopt `#40464A` / `#36393A` / `#282C30` (a VISUAL_DIRECTION §2 change)?
- **P3** Keep the SwitchgearWorkLamp shadowed (uses the 7th shadow) or make it non-shadowed?
- **P4** Keep the TunnelDoorLamp exit cue, or remove it for more restraint?
- **P5** Pre-existing text mismatch: the panel says "ENGAGE THE MAIN BREAKER: SWITCHGEAR, NORTH WALL" (`src/client/Controllers/ElectricalTaskController.luau:222`), but the switchgear stands on `Shell.WallSouth`. Fix the text (a code change) or leave it?
- **P6** Q6 (flashlight unchanged) and Q13 (fixed quality level for captures) are still open; the pilot used Automatic.

## 11. PowerRoom lighting, Option D (#066B, 2026-12-15) — Implemented, awaiting owner visual approval
Owner review of #066: **C accepted as an intermediate improvement, not as the facility-wide standard.** The problem: walls, ceiling, machinery silhouettes and room boundaries disappear. D builds on C. PowerRoom only, Studio only, no code, geometry, collision, objective or power-mechanic change. Saved in `places/UNSEALED_M7_WORKING.rbxl` (415,637 B, `a302dd81…a18c`); C kept as the read-only `places/UNSEALED_M7_P3C_CANDIDATE.rbxl` (byte copy, 415,514 B, `c735213e…2f0b`). Captures: `docs/screenshots/M7_P3_powerroom_lighting_D/`. **Every value is provisional until the owner approves.**

### 11.1 Why the vertical surfaces stayed dark (verified live, Edit mode)
- **No light faced a wall.** The tube's SurfaceLight emits from the 0.4 × 8 underside of its lens with Angle 120 (60° half-angle). From 0.2 below the ceiling, a wall point at mid-height lies about 62° off its axis, outside the cone. The TaskLamp cone (75°) lands on the floor, and the SwitchgearWorkLamp only on the switchgear faces. Walls and ceiling received only `Lighting.Ambient`.
- **Albedo in linear terms.** `#40464A` is about 5 % reflectance in linear light (`#36393A` about 4 %), so the ambient fill that does arrive barely registers. A white test wall in the same place was clearly lit (`diag_wall_albedo`, not kept): the light was there, the surface swallowed it. The revised palette was kept, as the owner asked.
- **Widening the tube alone was not enough unpowered.** Angle 170–180 and Range 36–40 at 0.65 changed little; at the powered 1.4 the walls and tunnel door appeared. That makes the tube the right lever for the power-on change, not for the unpowered read.
- **Global settings (reported, not changed):** `Atmosphere.Density 0` made no visible difference here, so fog is not the cause. `Lighting.Ambient` (`#4C525E`) is the only fill on walls today: with it at black, the transformers vanished. The `Grade` contrast +0.10 deepens the lowest tones a little. Raising Ambient or Exposure would lift every room evenly (a uniform fill the owner rejected), so the fix stays local. Edit-mode test values were restored exactly (fingerprint below).

### 11.2 Changes (Studio, `Workspace.Facility.Rooms.PowerRoom.Lights`)
| Object | C | D |
|---|---|---|
| `CeilingTubeDim.Lens.SurfaceLight` | Angle 120, Range 26 | **Angle 180, Range 36** (Brightness 0.65, colour, Face unchanged; code still raises it to 1.4) |
| `TaskLamp.Lens.SpotLight` | Angle 75 | **Angle 110** (B 4, R 26, shadows, colour unchanged) |
| **New** `TubeSpillFill` (Model) | — | `Emitter` part 0.2³, Transparency 1, Anchored, CanCollide/CanQuery/CanTouch/CastShadow off, at (−55, −87, −91) under the tube; `PointLight` B 0.35, R 20, **no shadows**, `#9FB3BF` |
Unchanged: palette, `SwitchgearWorkLamp`, `TunnelDoorLamp`, `PassageLamp`, `ReadyGlow`, every part. TaskService only stores and sets the tube's `Enabled` and `Brightness`, so Angle and Range survive boot, power-on and reset. `TubeSpillFill` avoids every name a service looks up.

### 11.3 Artistic rationale
- **Room size from the doorway:** the far wall now reads full width as a warm-lit plane behind the junction box, the south wall recedes with the switchgear row on it, and the ceiling line and the north pipes give the room its height and depth (`D_V1b_unpowered_noflash`).
- **Separation, not fill:** three different values: a warm task wash on the west wall (TaskLamp), a cool, dim spill on the upper walls and ceiling around the tube (TubeSpillFill), and the dark floor between the pools. Corners, the space behind the transformers and the far north-east stay deep (`D_V4`). The fill is a point light with falloff from the fixture, so walls darken toward the corners instead of lifting evenly.
- **Machinery silhouettes:** the switchgear cabinets, transformer 1 and the junction box's conduits now stand against lit walls instead of black (`D_V2`, `D_V3`).
- **Motivation:** the spill reads as the tube's own light on the ceiling and upper walls (the industrial plant-room references show ceilings and upper walls lit around fluorescent fittings); the wider TaskLamp is the same caged lamp throwing light onto the wall behind its work area. No new hue, no glow, no new visible fixture.
- **Power-on:** because the tube now reaches the walls, the 0.65 → 1.4 step lights the walls and floor in cool light, not just the floor centre (`D_V1b_powered_noflash` against `D_V1b_unpowered_noflash`; C changed only the floor).
- **Flashlight:** its warm, hard pool is still the brightest, sharpest light on the far wall and adds the detail and texture D's soft fill does not (`D_V1b_unpowered_flash`).

### 11.4 Verification (#066B)
- **Power transition, Passed (simulated):** real panel prompt, five `Patch` calls through `ElectricalTask`, breaker prompt held. The tube dropped out and returned 0.20 s later at 1.40 with Range 36 / Angle 180 kept; four `SwitchgearLamp` and `ReadyGlow` green; snapshot `Powered`. The first breaker hold did not trigger (the prompt was not shown yet); the second did. Test driver, not a defect.
- **Prompts, Passed (simulated):** panel and breaker prompts shown and triggered with D in place.
- **Integrity, Passed:** a fingerprint of Workspace, ServerStorage and Lighting (size, CFrame, colour, material, transparency, collision, query, touch and shadow flags, light values, attachments, prompts, attributes, Lighting and Atmosphere values) of the saved M7_WORKING equals the C candidate's (748 entries, `fa56832a`) once the three D deltas are excluded. So global Lighting, other rooms, geometry and objectives are unchanged. 63 scripts in each; no code sync. Protected checkpoints re-hashed unchanged.
- **Budgets, Passed:** facility 27 lights / 7 shadowed (≤ 32 / ≤ 8); PowerRoom 7 / 2 (≤ 8 / ≤ 2). One light and no shadow added.
- **Performance, limited:** at the powered doorway, D 59.8 FPS (worst frame 19.0 ms) against C 60.0 (18.6 ms) over 4 s, same session, maximized but not necessarily focused Studio, Automatic quality. That is the frame cap: headroom, GPU time and draw calls were not measured. Treat as "no visible regression".
- **Not run:** specs, Selene, StyLua (no source change; 152/152 in #063); multiplayer; a dedicated Listener regression (no collidable or queryable part added; the Listener was parked); a human look.

### 11.5 Limits and what lighting cannot fix
- The ceiling is lit only near the fixture; the far ceiling corners stay black (intended depth, but the owner may want more).
- The spill does not drop out with the tube during the 0.2 s power-on dropout, because no code drives it. Barely visible at 0.35; noting it.
- The TaskLamp's wider cone spreads its floor pool, so the junction pool is less concentrated than in C.
- The east (entrance) wall is not addressed: it is behind the player from the doorway.
- §10.7 still applies: flat transformer blocks, slab switchgear, boxy lamps and blank walls need the Blender kit.

### 11.6 Decisions open at this gate
- **D1** Approve D as the PowerRoom candidate (or ask for a variant: spill 0.25–0.45, TaskLamp 90–110°).
- **D2** Keep `TubeSpillFill` as a static bounce approximation, or ask for it to follow the tube's power state (needs a code change, not done).
- **Q6 (open, exact text §8):** "Keep the flashlight values unchanged during P3-A? (Proposed: yes.)" Values in question: `Config/Flashlight` own light SpotLight Brightness 1.8, Range 45, Angle 50°, colour (255, 238, 214), shadows on; teammates' lights the same without shadows. D was judged with them unchanged.
- **Q13 (open, exact text §8):** "Fix one graphics quality level for comparison captures?" §4.4 proposed the same viewport (1920×1020 there) and one fixed quality level for every BEFORE/AFTER sheet; P1, #066 and #066B all used **Automatic** at 1475×764 (#066 and #066B match each other; P1 does not match in viewport).
- Still open from §10.9: P2 (palette adoption), P3 (work-lamp shadow), P4 (tunnel-door lamp), P5 (panel text).

## 12. Facility lighting rollout (#067, 2026-12-16) — Implemented, at the owner's facility-lighting approval gate
Decisions D1, D2, P2–P5, Q6, Q13 were taken by the owner at the start of #067 ([DECISIONS](DECISIONS.md), 2026-12-16). PowerRoom (Option D) is unchanged. Studio-owned changes only; no code, no global Lighting change.

### 12.1 Room identities
- **MainCorridor:** cold, readable working corridor; the dead middle tube stays a dark pocket; the amber junction cage lamp is the warm landmark at the crossroads.
- **ServiceTunnel:** narrow, warm, oppressive; dim sodium wall lamps and one amber lamp at the bend as the destination, everything else falls off into dark.
- **SecurityAntechamber:** the coldest, most "operational" space; even tube light on the walls, a small warm task lamp at the guard terminal, red only at the vault arch.
- **FreightElevator:** rusted cage lit from a neutral bulkhead lamp; the whole lift turns sodium amber on departure (the new lamp joins the existing tint).
- **VaultChamber:** quiet and dark while Locked/Authorized (cold key light on the door, red only as side accents), so the code's Opening surge (emergency 2.0, haze 5.0) now reads as an event; cold, clinical cell when Open.

### 12.2 Exact changes (`Workspace.Facility.Rooms.<Room>`)
| Room | Change |
|---|---|
| Shells (MC, SA, VC, FE landing) | walls `#2B3238`→`#40464A`, ceilings `#1E2226`→`#282C30`, floors `#24282C`→`#36393A` |
| ServiceTunnel shell | walls `#3A3F43`, ceilings `#24282B`, floors `#313435` (darker variant) |
| FreightElevator shaft | WallWest/East/SouthShaft and ShaftHeader `#383D41`, ShaftCap `#24282B` |
| MC Tube1, Tube3 | SurfaceLight Angle 120→180, Range 14→22, Brightness 1.2→1.0, Color `#7FB8D9`→`#98B6C6`; lens Neon `#98B6C6`. Tube2Dead, FarEndColdSource, JunctionCageLamp, ContainmentLamp unchanged |
| ST LampLegA, LampLegB | Brightness 1.1→0.9, Range 13→18 |
| ST **new** `Lights.LampBend` | ceiling fixture at (-57,-88.75,-142), PointLight 1.2 / 16 `#E8A64A`, no shadow; lens Neon `#BE762C` (LampBendDead kept) |
| ST `Shell.WallEastA` | CastShadow true→false (§12.3); collision/query unchanged |
| SA CheckpointTube | Angle 180, Range 12→18, Color `#98B6C6`; lens `#98B6C6` |
| SA RoomTube | Angle 180, Range 18→26, Brightness 2.2→1.5, Color `#98B6C6`; lens `#98B6C6` |
| SA VaultArchEmergency | Brightness 1.2→0.8 (shadow kept) |
| SA **new** `Lights.TerminalLamp` | wall lamp on WallEast above the terminal (17.55,-94.3,-128.15), tilted 30° toward the operator; SpotLight 1.6 / 10 / 100° `#E6D6B8`, no shadow |
| FE ShaftLight / WorkLamp | Angle 40→70 / 80→110 |
| FE **new** `Lights.CageLamp` | bulkhead on the east cage rail (9.4,-92.5,12), PointLight 0.9 / 14 `#C9CED1`, no shadow; under `Lights`, so RoundController tints it amber on departure |
| VC EmergencyWest/East | Brightness 1.2→0.6 (code still drives 2.0 in Opening, restores 0.6 at Open) |
| VC DoorHazeStrip | Brightness 3.2→1.2 (code still drives 5.0 from unseat to Open) |
| VC DoorKeyLight | Color `#C2401E`→`#A9BCC8`, Angle 90→120, Range 20→26 (Brightness 2.8 kept); lens `#C2401E`→`#8FA6B3` |
| VC CellLight | Brightness 3.0→4.0, Angle 70→55 (colour still set to rarity at Open) |

New fixtures: Housing (Metal `#26282A`) + Lens (Neon), anchored, CanCollide/CanQuery/CanTouch/CastShadow off. Budget: **30 lights / 7 shadows** (limit 32 / 8; was 27 / 7).

### 12.3 ServiceTunnel flashlight (WallEastA)
Reproduced at Level 8, focused, 60 FPS: with `WallEastA.CastShadow = true` the own (shadowed) flashlight lights nothing in leg A. Setting it false restores the beam (frame mean luma 17.3→20.9). Leakage: no-flashlight frames with the shadow on vs off differ by 0.08/255 mean, max 14, 0.00 % of pixels above 8 (JPEG noise). The only enabled light east of the wall within reach is LampLegB, inside the tunnel itself; teammate flashlights already cast no shadows. The engine cause is unknown (a test shadowed SpotLight at the same CFrame did light in #067's first session); the change is a workaround. **Kept.** Evidence: `docs/screenshots/M7_P3_facility_lighting/SHEET_ServiceTunnel_flashlight_WallEastA.jpg`.

### 12.4 Verification (#067)
- **Captures:** 19 of the 21 BEFORE views re-taken at the same cameras, Level 8, focused, 60 FPS, 3 s settle (simulated; `after/README.md`). Not re-taken: `MC_01_flash` (missed) and the tunnel-wide CastShadow diagnostic (superseded by the WallEastA A/B); `VC_01_opening_t7` landed at t≈8.5 s (`..._t9`). Added: lift departure pre/amber, WallEastA on/off A/B (flash and no flash), Level 1 spot checks (MC junction, ST bend). After the vault Take the HUD shows the carry banner in the FE views. Viewport now 1914×764 after the Studio update; AFTER frames are the centre 1475×764 crop, which reproduces the BEFORE framing exactly (same vertical FOV and height).
- **Runtime (simulated, solo Play):** vault Locked → Authorized → Opening → Open → Taken driven through `VaultTest`: emergency rises in Opening and falls back at Open, cell light enables in rarity colour (`7FB8D9` for EmergencySupplies), Taken changes no light. Lift: `RoundTest Lever` → departure; all five lift lights (incl. CageLamp) tint amber, restored to Studio values after extraction (checked on the client). No script errors in the console.
- **Preservation:** fingerprint of the saved Edit model vs `UNSEALED_M7_P3D_CANDIDATE.rbxl` (new fixtures excluded): geometry (420 parts: CFrame, size, collision, query, touch, anchored), props appearance (280), other instances (113), global Lighting, and every PowerRoom category identical; differences only in shells, lenses and lights of the five rooms. Embedded scripts 63, identity `2648:0a806faf` = repo.
- **Performance (Level 8, focused, own shadowed flashlight on):** GPU 1.9–2.4 ms, render CPU 1.9–2.2 ms per frame at MC junction, ST A, SA, VC (60 FPS cap, p95 frame 17.6–18.0 ms, worst 18.3–19.0 ms). Three new lights on vs off: ≤0.5 ms GPU, inside run-to-run noise and not consistent in direction. Single machine, solo, Studio Play; no multi-client or low-end measurement.
- **Not run:** specs, Selene, StyLua (no source change); 2-client test; Listener regression; human look.

### 12.5 Left for Blender production (lighting cannot fix these)
- Fixtures are blocks: tube housings, wall lamps, the new bend/terminal/cage lamps and the work lamp need real meshes (cages, diffusers, conduit).
- Vault ribs and walls are flat boxes; the room reads only through light. Bevelled ribs, panel seams and cable trays would carry the architecture with less light.
- The vault door and containment props are saturated red base colours, so the room still reads red under neutral light; PBR materials (painted steel with wear) are needed.
- ServiceTunnel walls are single flat slabs; ceilings read black from most angles. Pipe runs, brackets and wet/dirty concrete would add depth.
- SecurityTerminal is a black box with a green plane; the task lamp has little to light. A modelled terminal (keys, bezel, paper) would justify it.
- Corridor cabinets and the junction signage are flat; the P5 sign text discrepancy remains.

### 12.6 Decisions open at this gate
- **F1** Approve the facility lighting as the slice candidate, or ask for per-room variants.
- **F2** Keep `WallEastA.CastShadow = false` as the flashlight workaround (or revert and accept the defect).
- **F3** VaultChamber Locked brightness: emergency 0.6 / key 2.8 (current) or darker/brighter.

## 13. Blender pilot: PowerRoom asset batch and mockup (#068, 2026-12-16): STOPPED at the artistic review gate
Owner, #068: F1–F3 approved; the two UNSEALED concept images (`Artistic direction/UNSEALED_concept_asset_families.webp`, `..._powerroom_environment.webp`) are the primary art references (targets, not layout specs). Blender only: nothing uploaded, no place or code change, nothing committed. **Every value here is provisional until the owner's artistic review.**

### 13.1 Deliverables
| # | Deliverable | Where |
|---|---|---|
| 1 | 17 kit assets (32 meshes) built headless, gated, exported | `assets/blender/kit/Kit_<Family>.blend`, `assets/export/kit/Kit_<Asset>.fbx`, `stats_<family>.json` |
| 2 | Per-asset review sheets (front, ¾, side, back, top, wire) | `docs/screenshots/M7_P3_kit_pilot/SHEET_*.jpg`, `views/` |
| 3 | All-assets inspection file | `assets/blender/kit/Kit_Pilot_Overview.blend` |
| 4 | Measured PowerRoom (read-only Studio dump of the approved checkpoint) | `assets/blender/kit/powerroom_measured.json` |
| 5 | Mockup build script, calibration and checks | `assets/blender/scripts/kit_mockup.py` (+ `kit_mockup_post.py` for labels and the sheet) |
| 6 | Mockup scene (kit state, calibrated lights, cameras V1b–V4) | `assets/blender/kit/PowerRoom_Mockup.blend`, open in a visible Blender window |
| 7 | Four comparison views: Roblox D capture / graybox mockup / kit mockup | `docs/screenshots/M7_P3_kit_pilot/mockup/SHEET_mockup_D_graybox_kit.jpg`, `MOCKUP_<view>_<state>.jpg` |
| 8 | Machine-readable results (calibration, clearances, sight lines, cost, coverage) | `assets/blender/kit/mockup_report.json` |
| 9 | This report; asset README kit section; VISUAL_DIRECTION §7 concept entries; DEVLOG #068 | docs |

### 13.2 Mockup method
- **Graybox:** the 79 visible parts and 8 lights within reach of the room, dumped read-only from `UNSEALED_M7_P3_LIGHTING_APPROVED.rbxl` (Studio opened it, nothing changed, hash `e3286b56…16c5` re-verified). Blender (x, y, z) = Roblox (−X, Z, Y); Roblox yaw = Blender rot_z.
- **Lights:** converted, not hand-tuned: energy 2·Brightness·Range² W, spot size = Angle, cutoff = Range, shadows exactly as in Roblox, the tube's SurfaceLight as a 0.4 × 8 area light, world colour = `Lighting.Ambient`. Unpowered state, no flashlight (ReadyGlow off).
- **Calibration:** one light scale and one ambient strength fitted to the four D captures (whole-frame mean luma plus ten lit Metal/Concrete/Slate regions), after sRGB and the Roblox Grade (contrast +0.1, saturation −0.2, tint `E8F0FF`). Result: light scale **1.00** (the conversion needed no correction), ambient **0.19**.
- **Material correction (graybox only):** Roblox CorrodedMetal reads 4–9× brighter than its `#48443A` colour (the rust texture is largely untinted), so the graybox transformers use a mottled rust albedo matched to the captures. It is not fitted and does not affect the kit, which uses painted Metal.
- **Not modelled:** Roblox's tone mapper, Atmosphere (no visible effect in this room, §11.1), Bloom, Roblox material textures (the kit uses the preview noise materials).

| View | Mean luma D / graybox / kit | Near-black ≤10 % D / graybox / kit | Lit regions D / graybox |
|---|---|---|---|
| V1b doorway | 6.2 / 6.8 / 6.8 | 80.2 / 78.0 / 79.1 | panel 29.0 / 24.1, floor 10.2 / 9.8 |
| V2 junction | 19.1 / 21.1 / 18.9 | 44.7 / 34.6 / 37.8 | panel 27.8 / 21.5, wall above panel 11.3 / 24.6, floor pool 44.5 / 33.4 |
| V3 breaker | 26.6 / 30.7 / 16.0 | 17.5 / 7.1 / 26.9 | cabinet 21.0 / 17.5, right wall 18.2 / 22.3, floor 20.9 / 16.2 |
| V4 machinery | 11.9 / 13.1 / 13.1 | 61.0 / 55.4 / 54.0 | panel 31.0 / 25.9, floor 23.5 / 23.0 |

Graybox means are within +10 to +15 % of the captures; lit regions are within about ±20 %. The exceptions are the TaskLamp cone (wall above the panel brighter, floor pool dimmer: the Blender spot has a different falloff) and the transformer faces (rust approximation, not fitted). Camera framing matches the captures. Near-black % is diagnostic only.

### 13.3 Assembly (Roblox coordinates; kit meshes visual only, graybox colliders unchanged)
- **Replaced in the kit view (28 graybox parts hidden, kept as colliders in Roblox):** 4 Switchgear, 2 Transformer, 2 TransformerFins, 4 Insulator, CableTray slab, the Ø1 WallPipe, 4 junction conduit sticks, and the housings and lenses of TaskLamp, PassageLamp, CeilingTubeDim, SwitchgearWorkLamp and TunnelDoorLamp. **Kept:** shell, junction panel and lamps, MainBreaker (plate, handle, ReadyLamp), the four SwitchgearLamp parts, WorkLamp rod, Ø0.6 wall pipe, passage pipe and valve, every light at its measured position.
- **Hero props:** Switchgear ×4 on the graybox bottom centres; BreakerSurround at (−66.6, −96, −77.44); Transformer T1 at (−60, −100, −80), T2 at (−48, −100, −100) yaw −90.
- **Pilasters ×6:** W wall z −97.5 / −84.5, N wall x −63 / −51, E wall z −91 / −100 (none on the S wall).
- **Cable trays:** main run x −41.15 to −68, rail top −85.25, z −91, four trapeze hangers (the first segment is cut to 2.85 at the E pilaster). South branch on three wall brackets over the switchgear (z −76.75, x −67.3 to −47.3), a Bend90, then north to the main tray's side at x −46.1 (three segments stretched 3.75 %; a 1-hanger support). Four cabinet conduits from the gland hubs up into the branch; the four junction conduits rebuilt to the ceiling.
- **Pipe:** Ø1 run at y −87.4, axis z −104.4 on three wall brackets, flanges at x −67.6 / −59.6 / −47.6 (moved off the pilasters), an elbow at the west end dropping to a floor flange at (−69.1, −100, −104.4).
- **Lamps:** cage lamps on the TaskLamp (hung under the main tray, 0.3 below the light), SwitchgearWorkLamp (on its rod), TunnelDoorLamp (conduit feed to the wall) and PassageLamp (passage wall) light directions; two fluorescents along Z at x −55 under the ceiling.
- **Painted band:** 4 high, Part-level, provisional (`Kit_PartLevel_Provisional`).
- **Length scaling** (Roblox MeshPart Size, no new mesh): 3 tray segments ×1.0375, 1 tray ×0.7125, cabinet conduits ×1.755, the last pipe ×0.9, drop pipe ×0.775, lamp feed ×0.17. UVs stretch by the same factor along the run (galvanised steel; not noticeable at these sizes, to confirm in Studio).

### 13.4 Verification (simulated in Blender, against the measured colliders)
| Check | Result |
|---|---|
| Kit inside the space a standing player occupies (2 × 5.2 × 2 box, 3,219 walkable cells) | **Fail, needs a decision:** the 6 pilasters (1.15 deep, about 20 cells each) and the NW pipe drop with its floor flange (19 cells, 0.96 deep) have no collider, so players and the spectator boom would pass through them. Switchgear canopy 0.02–0.04 and band 0.05: negligible. |
| Kit in open air below y −90 (spectator boom space) | Pilasters, pipe drop, T2 above its collider (kit 7.1 tall, collider 6), switchgear canopies and lifting eyes (0.43 above the collider), cabinet conduits (0.5 off the S wall). |
| Collider larger than the visual | T1: collider 6 × 8 × 4, kit 6 × 7.1 × 3.54, so 0.23 of invisible collision on each long side and 0.9 above; T2 0.23 on each side. |
| Doorways (E 10 × 10, N 8 × 10) | **Clear.** Only the band ending at the jambs, and the tunnel-door lamp above the 10-stud head (as in the graybox). |
| Junction panel prompt approach (366 cells within 8 studs) | Clear sight line from eye height: graybox 366, kit 362. The 4 lost cells stand inside the W pilasters' footprint. |
| Breaker prompt approach (180 cells) | Graybox 172, kit 174. The 2 lost cells are again inside a W pilaster. Roblox prompt LOS only queries colliders and the kit is CanQuery off, so LOS itself cannot change. |
| Objective visibility from V1b–V4 (panel, plate, ReadyLamp, SwitchgearLamps, junction lamps) | **No loss in any view.** Gains: V2 breaker plate 2 → 7 of 9 points and ReadyLamp visible, V3 SwitchgearLamps 1 → 2, V4 2 → 3 (the kit transformer is slimmer than its graybox block). |
| Interpenetration | 20 intended contacts (pipe/flange/bracket, tray/hanger/bracket, conduit/gland, surround/plate). **Unintended:** the kept Ø0.6 graybox wall pipe (0.6 off the N wall) runs through both N pilasters. Fixed during the session: the main tray ran into the E pilaster, and the TaskLamp cage touched the tray. |

### 13.5 Performance cost
- **Totals:** 75 instances, **131 MeshParts**, **31,272 triangles**, 30 unique meshes (31 mesh/material pairs), plus 6 band Parts; 28 graybox parts become invisible colliders. The pilot targets in §6 were **60–90 MeshParts and ≤ 15k triangles**: the assembly is about 2× both.
- **Against the slice budgets** (§5): 31k is about 10 % of the 300k per-view budget even if everything is on screen at once (P1 views: 416–3,152). If Roblox instances each unique mesh and material, that is about 31 more draw calls against the 400 budget (an estimate, not measured). Nothing was measured in Roblox: no upload.
- **Where the triangles go:** switchgear 6,304, transformers 4,864, tray straights 4,200 (15 instances), flanges 3,760, pilasters 2,952, cage lamps 2,320, conduits 1,456, pipe brackets 1,200, tray bend 1,096, hangers 1,060, other 2,060.

### 13.6 The four assets over their provisional budgets (no detail removed)
| Asset | Tris each (§6 budget) | In mockup | Excess | Screen share V1b / V2 / V3 / V4 | Nearest view | Assessment |
|---|---|---|---|---|---|---|
| Switchgear | 1,576 (1,200) | 4 | +1,504 | 6.6 / 3.6 / 10.7 / 4.4 % | 10.3 studs, 53 px/stud | Hero prop, on screen in every view and next to the breaker objective. The extra triangles are the gauges, hinges, louvres and handle that make it read as switchgear at 50+ px per stud. **Recommend keep.** |
| Transformer | 2,432 (2,000) | 2 | +864 | 1.5 / 0.4 / 23.4 / 1.5 % | 6.7 studs, 82 px/stud | The largest silhouette in V3; fins and bushings carry the concept's shape. **Recommend keep.** |
| Pipe FlangeJoint | 752 (150) | 5 | +3,010 | 0.1 / 0.6 / – / – % | 11.9 studs, 46 px/stud | The worst ratio in the kit: 12 % of the kit's triangles for under 1 % of the screen, bolts a few pixels wide. **Recommend a lighter variant** (fewer bolts and segments, about 150–250) or fewer flanges; saves about 2.5–3k. Owner decides. |
| Lamp Cage | 580 (440) | 4 | +560 | 0.1 / 0.1 / – / 0.1 % | 8.1 studs, 67 px/stud | Small on screen, but it is the visible source of every warm pool; the cage wires read at 67 px per stud. Small total cost. **Recommend keep.** |

**Also over §6 (not in the four; the build script's gates were higher than §6, a discrepancy reported here, not resolved):** pilaster 492 (60), tray straight 280 (150), pipe bracket 400 (150 with the flange), fluorescent 296 (212), pipe elbow 284 (200), pipe straight 60 (48). The §6 value of 60 for a 16-stud pilaster with shoe and band looks unrealistic and needs restating. The FBX files are unchanged: nothing was simplified.

### 13.7 Observations for the artistic review (facts, not judgements)
- **The rust accent disappears:** in Roblox the graybox transformers are the brightest, warmest surfaces in V1b, V3 and V4 because of the CorrodedMetal texture. The kit's painted Metal transformer drops V3 from 30.7 to 16.0 mean luma and turns the room uniformly olive. Setting the transformer Body to CorrodedMetal in Studio is a material choice that needs no new mesh.
- The concept image's transformers are pale grey-green with red-brown bushings; the kit's are olive (`#4C5848`), the same paint as the switchgear.
- The painted band (`#3E4A41`) is almost invisible at gameplay exposure; the concept's band is a clear dark green.
- The pilasters frame the junction panel in V2 and give the walls rhythm in V3 and V4; they are also the main collision question (§13.4).
- The concept image is far brighter than gameplay. It was used for shapes and families only, never as an exposure target.

### 13.8 Not done / limits
No Roblox upload, import, place edit, Studio render or in-engine performance measurement. Blender lighting is an approximation calibrated to four captures (one machine, Automatic quality). No powered-state or flashlight frames. No human playthrough. The UV scale (4 studs per UV unit) still needs calibrating in Studio. Not run: specs, Selene, StyLua (no `src/` change).

### 13.9 Decisions open at the artistic review gate
- **R1** Artistic approval of the kit as shown (shapes, palette, density), or a list of revisions.
- **R2** Pilasters: add invisible colliders (2.3 × 16 × 1.15 each, a small collision and Listener-navigation change), make them shallow (about 0.3, no collider), or drop them.
- **R3** NW pipe drop: give it a collider, move it out of the walkable corner, or drop it.
- **R4** Ø0.6 wall pipe against the N pilasters: a Ø0.6 kit variant on the same brackets, notched pilasters, or no N pilasters.
- **R5** The four over-budget assets: keep switchgear, transformer and cage lamp (recommended); lighter flange variant (recommended) or keep as is. Restate the §6 budgets (pilaster, tray, bracket) or rebuild those pieces to them.
- **R6** Pilot totals of 131 MeshParts and 31k triangles against the 60–90 / 15k targets: accept or reduce the instance count.
- **R7** Transformer material: painted Metal (current) or CorrodedMetal (keeps today's rust accent); the painted band's colour and visibility.
- **R8** Colliders against visuals at integration: shrink T1's collider to the kit (6 × 7.1 × 3.54), raise T2's to 7.1, or keep the graybox colliders as they are.
- **R9** After approval: a separate authorisation for the upload, Studio integration and in-engine measurement (proposal §5).

## 14. Refinement pass: PowerRoom kit R2 (#068B, 2026-12-16): STOPPED at the artistic approval gate
Owner, #068B: the art direction and the modular kit are approved as a foundation, and one bounded refinement pass before Roblox integration is authorised. Blender only: nothing uploaded, no place, gameplay-code or lighting change, nothing committed. **Every value here is provisional until the owner's artistic approval.**

### 14.1 Preservation
- The #068 state is archived as a recoverable version: `assets/blender/archive/kit_v1_068/` (`blend/` 22 files incl. `PowerRoom_Mockup.blend`, `Kit_Pilot_Overview.blend`, the family blends and JSON; `export/` 17 FBX; `scripts/` 6 scripts; `MANIFEST.sha256`, 45 files, re-verified intact). The #068 review images in `docs/screenshots/M7_P3_kit_pilot/` were not touched; R2 writes to `M7_P3_kit_refine/`.
- `PowerRoom_Mockup.blend` and `Kit_Pilot_Overview.blend` (both still open in Blender windows from #068, the latter with unsaved changes) were not overwritten: R2 is `PowerRoom_Mockup_R2.blend` and `Kit_Overview_R2.blend`. The owner's unsaved Blender window was not touched; R2 opened in a new Blender process.
- All 27 `places/*.rbxl` re-hashed after the pass: unchanged (M7_WORKING `e3286b56…16c5`, M6_AFTER `f21ee19d…0538`).

### 14.2 Artistic refinements
| Item | Change | Gameplay interfaces |
|---|---|---|
| **Junction box (new asset `Kit_JunctionBox`, 4 meshes, 1,348 tris)** | Original wall distribution-board housing over the Panel block: enclosure, fixed instrument plate, double lower doors with 0.08 seams on a dark backing, 4 hinges, 2 quarter-turn latches, padlock hasp, pressed louvres, indicator rail, six blank legend plates and a header plate, ammeter bezel, a load-schedule card holder (the puzzle's printed known pairs), one small warning plate, 4 wall lugs with bolts, a canopy with drip edge exactly on the PanelHood collider volume, four conduit hubs. Warm light-grey paint (`#74766F`, concept wall boxes) so the objective separates from the olive machinery. | Unchanged. The six Neon lamps and the Ammeter stay place Parts at their positions (lamp fronts 0.06 proud of the rail); Panel keeps the prompt and collision, PanelHood its collision. At integration both become Transparency 1. |
| **Transformer** | Geometry and fin silhouette unchanged. Body `#68725F` (paler aged grey-green, concept); the former Trim mesh becomes **Wear** = CorrodedMetal `#2F2A24` on the skid, bolts, cable conduits and hardware only. Painted surfaces stay painted. | n/a |
| **Materials** | Restrained per-instance switchgear tints (`#4C5848`, `#505B49`, `#4A5547`, `#4E5848`) via MeshPart.Color; pilaster shaft one step lighter than the walls (`#4B5154`); painted band proposed `#3B5242` (clearer green, R7). | n/a |
| Switchgear, cage lamp, tray, hangers, surround | Unchanged geometry. | n/a |

Under the reused calibration, V3 (transformer) mean luma is 18.5 unpowered (#068 kit 16.0, graybox 30.7, Roblox D 26.6), 25.2 powered, 28.0 with the flashlight. The fins hold their definition in the powered and flashlight frames.

### 14.3 Material strategy and Roblox compatibility
- **Exported and reproducible in Roblox:** mesh geometry; one built-in Material + Color per mesh (Metal, CorrodedMetal, SmoothPlastic, Concrete, Rubber, Glass/Neon); per-instance MeshPart.Color; native Parts (Cylinder pipe and conduit runs, band Blocks), which tile built-in textures by Roblox's own studs-per-tile mapping. No textures, MaterialVariants or SurfaceAppearance: no new texture pipeline was needed.
- **Blender-only (preview, not exported):** the noise break-up, bump and roughness variation in `kit_lib.material()`; the CorrodedMetal approximation (mottled rust, matched in #068 to the D captures at `#48443A`). For the darker Wear tint the approximation is scaled by tint luminance, an **assumption that Roblox multiplies the texture by Color; confirm in Studio** before relying on it. Roblox's own material textures are not rendered in Blender.

### 14.4 Geometry and instance optimisation
| | #068 | #068B R2 |
|---|---|---|
| Kit instances (MeshPart groups) | 75 | 45 |
| MeshParts | 131 | **92** |
| Native Parts | 6 band | 6 band + 10 Cylinder (pipe run, 4 cabinet conduits, 4 junction conduits, tunnel-lamp feed) |
| All visual instances (MeshParts + Parts) | 137 | 108 |
| Triangles (kit meshes) | 31,272 | **23,816** (−24 %) |
| Unique meshes (mesh/material pairs) | 30 (31) | 31 (35: the 4 extra pairs are the per-instance switchgear tints, one mesh in Roblox) |
| Graybox parts replaced | 28 | 30 (+ Panel, PanelHood) |

What changed: **flange** 752 → 236 tris (one 12-sided revolved body and 8 square through-bolts, same silhouette; 5 → 4 instances); **pilaster** 492 → 224 (shallow pier, two lifts, corbel); **pipe bracket** 400 → 184 (0.95 stand-off); **tray** new `Kit_CableTray_Straight8` (328 tris), 15 straights → 6 × 8 + 3 × 4; **pipe straights, elbow and drop** (11 MeshParts) → the kept graybox Ø1 WallPipe Part, recoloured; **conduit straights** (13 MeshParts) → 9 native Cylinder Parts; **switchgear** dead lens folded into Trim (4 → 3 meshes); **fluorescent** clips folded into Housing (3 → 2 meshes). Not merged: unrelated assets; every asset stays modular.

Repeated contributions (R2, tris): switchgear 4 × 1,576 = 6,304; transformer 2 × 2,432 = 4,864; cage lamp 4 × 580 = 2,320; tray 8 6 × 328 = 1,968; junction box 1,348; pilaster 6 × 224 = 1,344; bend 1,096; hanger 5 × 212 = 1,060; flange 4 × 236 = 944; tray 4 3 × 280 = 840; fluorescent 2 × 296 = 592; pipe bracket 3 × 184 = 552; wall bracket 3 × 140 = 420; surround 164.

**Remaining exceptions:** 92 MeshParts against the 60–90 target (2 over; pilasters 18 = 6 × 3 materials); 23.8k tris against ≤ 15k (the hero props alone are 11.2k, kept per the R5 recommendation); per piece over §6: switchgear, transformer, cage lamp (keep, §13.6), flange 236 (inside the recommended 150–250), pilaster 224 (§6's 60 is unrealistic; restate to about 230), tray 280/328, bracket 184, fluorescent 296. **No Roblox performance claim is made:** nothing was measured in engine, and Roblox instances identical meshes, so MeshPart count is not a draw-call count.

### 14.5 Collision and placement (colliders, navigation and camera unchanged; no invisible colliders added)
- **Pilasters (R2):** shaft 0.16, shoe 0.18 (bolt heads 0.19) deep; the 1.15-deep corbel haunch is only in the top 1.3 (above every player and camera). No camera can come closer than 0.4 to a collider (spectator boom radius; the living camera stays ≥ 0.5 from walls) and the near plane reaches at most 0.204 (0.1, 70°, up to 21:9), so geometry within 0.196 of a collider can never be cut by a camera. Checked on every kit surface (0.2-stud sampling): pilasters and junction box pass. Another player's body can overlap a pier by up to 0.18 (cosmetic, 7 cells per pier).
- **NW pipe drop (R3):** removed. The Ø1 run now enters the W wall through a wall flange; nothing is left in the walkable corner.
- **Ø0.6 wall pipe vs N pilasters (R4):** resolved by the pier depth: 0.12 clear. The Ø1 WallPipe Part is kept on the graybox line, moved 0.15 off the wall and 0.2 down (axis y −87.6, z −105.05) so the flanges clear the wall and the Ø0.6 pipe (a non-colliding Part: no gameplay effect). Interpenetration: 0 unintended (21 intended contacts).
- **Doorways:** E clear (band only), N clear except the tunnel-door cage lamp above the 10-stud head (same place as the graybox lamp). **Junction approach:** 360/366 clear sight lines (6 lost cells stand at the wall beside the box, sight lines grazing its face); **breaker:** 176/180 (graybox 172). Roblox prompt LOS queries colliders only and the kit is CanQuery off, so prompts cannot change. Objective visibility from V1b–V4: no loss (V2 breaker plate 2 → 7, ReadyLamp visible; V4 SwitchgearLamps 2 → 3).
- **Still reachable by a camera (visual only, all as in #068 or the graybox):** switchgear canopies and lifting eyes (0.43 above the collider), T2's bushings (1.1 above its 6-stud collider, R8), the cabinet and junction conduits (the graybox sticks were also visual-only), the tunnel-door lamp.

### 14.6 Review material (Blender approximations, not Roblox rendering)
- **Mockup:** `assets/blender/kit/PowerRoom_Mockup_R2.blend` (open in a Blender window; flashlight object hidden), `mockup_report_R2.json`. Calibration reused unchanged from #068 (light scale 1.00, ambient 0.19), no refit.
- **Sheets:** `docs/screenshots/M7_P3_kit_refine/mockup/SHEET_previous_vs_refined.jpg` (V1b–V4: #068 kit | R2), `SHEET_conditions.jpg` (V1b powered and flashlight next to the Roblox D captures; V2 flashlight; V3 powered and flashlight), single frames `MOCKUP_R2_<view>_<condition>.jpg`.
- **Neutral:** `OVERVIEW_neutral.png` (every refined asset), `HERO_Kit_Switchgear_InSitu.png`, `HERO_Kit_Transformer.png`, `HERO_Kit_JunctionBox.png` (1600 px; the lamps, ammeter and wall in the junction view are place stand-ins); inspection file `assets/blender/kit/Kit_Overview_R2.blend`.
- **Powered** = TaskService power-on (tube 1.4, ReadyGlow on, indicators green). **Flashlight** = Config/Flashlight converted like the room lights. Blender's inverse-square falloff is steeper than Roblox's range-based falloff, so the V1b flashlight frame (panel 34 studs away) under-lights the panel compared with the D capture; V2 and V3 (6–14 studs) are closer.

### 14.7 Not done / limits
No upload, Studio import, place edit or in-engine measurement; no human playthrough. UV scale (4 studs per UV unit), the CorrodedMetal tint response and built-in material appearance on MeshParts are unconfirmed in Studio. The Ø0.6 pipe is still unsupported (graybox, unchanged). Kit_Pipe_Straight, Kit_Pipe_Elbow90 and Kit_Conduit_Straight stay in the kit but are not used in this room. Specs, Selene and StyLua not run (no source change).

### 14.8 Decisions open at the artistic approval gate
- **R1** Artistic approval of the refined kit (junction box, transformer paint and wear, tints, overall density), or a list of revisions.
- **R2** Confirm the shallow-pier pilaster (no collider) as the resolution. *(Proposed resolved.)*
- **R3** Confirm removing the NW pipe drop (run enters the W wall). *(Proposed resolved.)*
- **R4** Confirm the depth resolution of the Ø0.6 pipe vs N pilasters. *(Proposed resolved.)*
- **R5** Keep switchgear, transformer and cage lamp as is (recommended); accept the lighter flange (done); restate the §6 budgets (proposed: pilaster 230, tray 4 280, tray 8 330, bracket 190, fluorescent 300).
- **R6** Accept 92 MeshParts / 23.8k tris (+ 16 native Parts), or reduce further (next candidates: pilaster to 2 meshes by moving the band to Part level; fewer flanges).
- **R7** Transformer: painted aged grey-green + selective CorrodedMetal wear (R2) or another treatment; band colour `#3B5242` (proposed) or keep `#3E4A41`.
- **R8** Colliders vs visuals at integration: T1's collider vs the slimmer kit, T2's height (unchanged from #068).
- **R9** Separate authorisation for upload, Studio integration and in-engine measurement. New integration items to approve with it: Panel and PanelHood Transparency 1; the WallPipe Part moved 0.15 off the wall and 0.2 down, recoloured to galvanised Metal; native Cylinder Parts for plain pipe and conduit runs; per-instance switchgear Color.

## 15. Roblox integration of the R2 kit (#069, 2026-12-17): technical integration APPROVED, final art NOT approved
**Owner closeout (2026-12-17):** technical integration approved; artistic quality not approved; G2–G6 stay open for the #070 artistic direction and material pipeline review. Preserved read-only as `places/UNSEALED_M7_P3_KIT_INTEGRATED.rbxl`. No further art, lighting, spectator-camera or other-room changes until then.
Owner decisions R1–R9 ([DECISIONS](DECISIONS.md), 2026-12-17). Work spans two sessions; the first was interrupted and its state was re-verified before resuming (CURRENT_MILESTONE).

### 15.1 What is in the place
- **Upload (private, owner account):** 14 FBX through the Studio 3D Importer, 31 meshes, 0 duplicates; size/offset maxdiff 0.0000 on the validation batch. Registry: `assets/blender/kit/roblox_asset_manifest.json`.
- **Integration:** `places/recovery/M7_PowerRoomKit_Patch.luau` (from `powerroom_kit_layout.json`) builds `PowerRoom.Kit`: 45 Models, 92 MeshParts (31 unique IDs = manifest), 15 Parts; all anchored, CanCollide/CanTouch/CanQuery off, Box fidelity. 29 graybox parts in 18 paths at Transparency 1 (Panel, PanelHood keep their gameplay properties); the Ø1 WallPipe moved 0.15 off the wall, 0.2 down and recoloured. Colliders, prompts, lights and everything outside the PowerRoom unchanged (fingerprints). Idempotent (apply ×2 identical), `REVERT = true` restores the pre-patch room exactly; re-applied.
- **Saved:** `UNSEALED_M7_WORKING.rbxl` 422,841 B, `9d078a9a…17e9`; 63 scripts `2648:0a806faf` (= repo); other 26 checkpoint files unchanged. Recovery point: `UNSEALED_M7_P3_LIGHTING_APPROVED.rbxl`.

### 15.2 Verification (engine)
- **Placement and materials:** all 108 layout entries (92 MeshParts, 15 Parts, WallPipe) match the export: position ≤ 0.005, rotation, size, Material, Color, CastShadow, flags. Both 2-player clients replicate all 92 MeshParts.
- **Performance (solo Play, same session and viewport 1475×764, Level 8, unpowered, Studio focused, 3 s per view):** tris/draws graybox → kit: V1b 1,106/10 → 21,050/34; V2 578/10 → 7,738/27; V3 146/7 → 6,298/20; V4 662/8 → 18,566/32. Frame mean 16.67 ms both (60 FPS cap held, p95 ≤ 18.1). Render CPU mean +0.05…0.41 ms (2.42–2.67 → 2.72–2.83). GPU mean 1.65–2.04 → 1.72–2.24 ms (kit p95 ≤ 3.96, max 8.49 at V3). GraphicsMeshParts 4.53 MB both; GraphicsParts 1.21 → 1.29 MB; total ≈ 3.1 GB both. First-load time not measurable locally (asset cache).
- **Gameplay (simulated input, real engine):** real power-on, vault release, artifact take/drop/pedestal (first session); Listener walked corridor → E door → centre → SW → past T1 and out of the N door, no stuck events; player pathfinding through both doorways and around both transformers, timings equal to the graybox at 60 FPS; round reset keeps the kit (92/15) and re-enables both prompts. The NE-corner goal is unreachable in the graybox too (pre-existing).
- **Cameras:** spectator camera positions on a real 2-player client equal the SpectatorView formula; a 16,968-sample sweep plus captures. No cut at the JunctionBox, T2 side, T2 bushings or pilasters (bounding-box hits on pilasters are the corbel's box, not the 0.16 shaft). Found: (a) at the 60° pitch limit in the N doorway the spectator camera sits inside the tunnel-door cage lamp and the Neon lens fills the screen. **Pre-existing:** the graybox lamp was in the same place, also visual-only Neon. (b) Conduit_Cab4 crosses the view as a thin strip over the switchgear tops (graybox conduits were also visual-only). First person facing a pier from the closest standing spot: intact.

### 15.3 Artistic read (facts for the owner; judgement is the owner's)
Sheets: `docs/screenshots/M7_P3_integration/SHEET_*.jpg`.
- Layout, silhouettes and density match the R2 mockup; the room now reads as a real substation instead of blocks.
- Roblox renders flatter and brighter than the mockup: the mockup's warm lamp pools and deep falloff are mostly gone at Level 8.
- The `#3B5242` band reads as a strong, saturated green stripe on every wall and becomes the room's dominant hue.
- The JunctionBox body `#74766F` (SmoothPlastic labels, blank dial and label plate) is the brightest object and reads clean and new, competing with the objective lamps. It is the weakest hero up close (flashlight hotspot, no grime).
- Transformer paint reads paler sage-green than the mockup at distance (fine at close range). CorrodedMetal `#2F2A24` on the skids stays bright orange: R7 "selective dark rust" is not achieved in engine.
- The Neon tube and cage lenses glow while unpowered, as in the graybox (the power state drives Light objects only).
- Flashlight: comparable to the mockup only at Level 21; at Level 8 the engine barely renders it (finding (1), CURRENT_MILESTONE).

### 15.4 Not done / limits
- Flashlight captures at Level 21 only. Spectator captures at full size are reproduced on a solo client at the validated camera positions; the real 2-client capture is small (954×305). No human playtest. 3–4 clients not run. Specs, Selene and StyLua not run (no source change).
- Graybox observation, not kit: from inside the N doorway the ServiceTunnel floor is visible beneath `WallNorth_1`.

### 15.5 Decisions open at the in-engine approval gate
- **G1** Approve the integrated PowerRoom, or list revisions.
- **G2** Band `#3B5242`: keep, darken or desaturate.
- **G3** JunctionBox: darken or age the body and plates.
- **G4** Rust: accept bright CorrodedMetal on the skids, or switch to painted Metal / a darker treatment.
- **G5** Tunnel-door lamp: accept the spectator view inside it (pre-existing), or move or raise the lamp.
- **G6** Conduits over the switchgear: accept the thin strip in spectator view.
