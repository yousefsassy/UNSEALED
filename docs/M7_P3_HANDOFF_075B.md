# #075B handoff: Main Corridor and Service Tunnel artistic production

Start brief, written at the #075A closeout (2026-12-20). **#075B is not started.** It begins only when the owner opens it with its own brief. If this file and a source disagree, the source wins ([INDEX](INDEX.md), "Authority"). Reusable assets, method and budgets: [M7_P3_PRODUCTION_HANDOFF](M7_P3_PRODUCTION_HANDOFF.md).

## 1. Scope
- **In:** `Workspace.Facility.Rooms.MainCorridor` (corridor, junction, recess) and `ServiceTunnel` (legs A and B, bend).
- **Closed:** the PowerRoom (final acceptance) and the #075A camera. No reopening without a genuine defect.
- **Out until approved:** the other three rooms, global Lighting, flashlight values, gameplay code, colliders and navigation.

## 2. Starting point
- **Place:** `places/UNSEALED_M7_WORKING.rbxl`, 433,446 B, SHA-256 `b1826519b13df97b4f794a08557d696d50d81fc9686943cebd9dd8c7ce384315`, 65 scripts `2730:11768ad2`. Read-only twin: `UNSEALED_M7_P3_CAMERA075A_APPROVED.rbxl`. Recheck the hash first, then take a read-only BEFORE copy.
- **State of both rooms:** graybox geometry, #067 lighting (owner-approved, F1), global Grade Contrast 0.05. No kit, no PBR materials, no composition.

## 3. Measured facts (read from the checkpoint file, 2026-12-20)
| | MainCorridor | ServiceTunnel |
|---|---|---|
| Clear space | Corridor 12 wide, 12 high, 52 long (x −6..6, z −16..−68), 10 wide between pilasters. Junction 28 × 28, 16 high | Both legs 8 wide, 11 high. Leg A x −61..−53, leg B z −146..−138 |
| Parts | 84 | 27 |
| Lights / shadows | 5 / 1 | 3 / 0 |
| Already colliding dressing | 12 pilasters (1 deep), 3 cabinets, 2 columns, bulkhead frame, open door leaf | BendBox |
| Already visual-only | 6 ceiling beams, pipes, collar-level pipes, lamps | pipes, 4 brackets, valve wheel, lamps |

Older docs give 16 and 12 studs of width: those are the outer shell sizes, not clear width. Floor top is y −100 in both rooms.

| Light | Type | Brightness / Range / Angle | Shadow | Colour |
|---|---|---|---|---|
| MC `Tube1`, `Tube3` | Surface | 1.0 / 22 / 180 | no | `#98B6C6` |
| MC `Tube2Dead` | none (dead on purpose) | | | |
| MC `FarEndColdSource` | Surface | 1.6 / 22 / 100 | no | `#7FB8D9` |
| MC `JunctionCageLamp` | Point | 1.6 / 22 | **yes** | `#E8A64A` |
| MC `ContainmentLamp` | Point | 0.6 / 8 | no | `#E0201C` |
| ST `LampLegA`, `LampLegB` | Point | 0.9 / 18 | no | `#E8A64A` |
| ST `LampBend` | Point | 1.2 / 16 | no | `#E8A64A` |

**Budgets now:** facility 31 of 32 lights, 7 of 8 shadows, 619 of 1,200 parts, 841 of 2,500 instances.

## 4. Approved direction
From [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §12.1, [M7_P3_MATERIAL_STUDY](M7_P3_MATERIAL_STUDY.md) §5A.1 and [VISUAL_DIRECTION](VISUAL_DIRECTION.md):
- **MainCorridor, the spine:** cold, readable working corridor; the dead middle tube stays a dark pocket; the amber junction lamp is the warm landmark.
- **ServiceTunnel, the throat:** narrow, warm, oppressive; dim wall lamps and one amber lamp at the bend as the destination; the darkest room.
- **Materials:** the same shared base as the PowerRoom. Corridor accent: cabinet paint, stencils and arrows. Tunnel accent: damp concrete and a rust-brown steam pipe.
- **Listener:** each hunting room keeps one backlight at a sightline end (corridor far end, tunnel bend). Keep dressing cooler and darker than its pale body.

Proposed, not approved (proposal §2.2 and §2.4): pilaster rhythm, cable tray and pipe runs with brackets, fluorescent housings, cabinet shells, one cabinet left open, water staining, a chalked arrow, a pressure log on the BendBox.

## 5. Must be preserved
- **MainCorridor:** `Junction.ColumnNavVolume` (Listener navigation), `EntitySpawnPoints.Listener1_Junction`, the door attachments on `Bounds`, door openings, clear route width.
- **ServiceTunnel:** clear width and height, `Listener2_Tunnel`, `Shell.WallEastA.CastShadow = false` (without it the own flashlight lights nothing in leg A at Level 8).
- **Both:** floors stay primitive parts with CanQuery on (noise ground probe) and keep their base Material (footsteps and noise). Graybox parts stay as the colliders; kit meshes are visual only.
- **Joins with finished work:** the PowerRoom passage meets the junction's west door, and the PowerRoom north doorway meets leg A. From inside that doorway the tunnel floor is visible beneath `WallNorth_1` (known graybox flaw). Check both from each side.

## 6. Camera
Follow [ARCHITECTURE](ARCHITECTURE.md) §7 "Camera convention for environment art". What matters most here:
- **The tunnel is the tightest space the spectator camera has:** 8 wide and 11 high, with a 6-stud boom. Pipes and brackets hang at y −89 to −90, near where the camera sits when a player jumps, so deep ceiling or wall art will shorten the view more often than in the PowerRoom (inferred from the sizes; not tested with new art).
- **A bent pipe or a long diagonal run as one Box-fidelity mesh is the mistake to avoid:** its bounding box would fill part of the tunnel. Build it from straight pieces and elbows.
- The existing kit pilaster has a 1.15-deep box for a 0.16 shaft. On the corridor it would sit on colliding graybox pilasters that are already 1 stud deep; check the box against that collider before reusing it.

## 7. Owner decisions needed before building
1. **Light budget:** one light and one shadow are left for all five unfinished rooms. Spend them here, or approve a higher budget?
2. **Shadowed tunnel bend lamp** (proposal §4.3 suggested it, #067 built it without a shadow): use the last shadow on it?
3. **New uploads:** damp concrete and the steam pipe finish are not in the uploaded library, and corridor cabinets or fluorescent housings may need new or first-time mesh uploads. Every upload needs its own authorisation.
4. **Texture budget:** about 32 MB was accepted for the PowerRoom, about half of it shared (estimate). What may these two rooms add?
5. **Wording** for stencils, arrows, the pressure log and any dates: owner approval, no new lore.

## 8. Suggested order
1. Load the skills in [SKILLS](SKILLS.md), row M7 (P3 environment art). Verify the place, take the BEFORE copy and BEFORE captures: views `MC_01`, `MC_junction`, `ST_A`, `ST_bend`, `ST_B` ([cameras](screenshots/M7_P3_facility_lighting/before/README.md)), Levels 8 and 21, flashlight off and on.
2. Room critique and a short proposal with the section 7 decisions. **Stop for approval.**
3. Shared materials, then geometry and composition, one room at a time, as reversible patches with an exact revert.
4. Lighting last, then the owner's review of each room.
5. Checks: engine fingerprint (nothing outside the two rooms changed), light and part budgets, same-session performance A/B, Listener path through junction and tunnel, spectator camera on two real clients (recipe: [M7_075A_HANDOFF](M7_075A_HANDOFF.md)), human walk.

## 9. Open limits that touch these rooms
Listed in [ROADMAP](ROADMAP.md): Level 8 flashlight close up; 3 to 4 players and switching between two living agents; Listener hunt on the final lighting; cold asset cache.
