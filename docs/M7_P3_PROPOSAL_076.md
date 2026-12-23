# #076 Phase A: Freight Elevator and Security Antechamber, composition proposal

2026-12-22. **Approved by the owner for local production (2026-12-22), all eight decisions in section 7.** Production result: [M7_P3_HANDOFF_076B](M7_P3_HANDOFF_076B.md). Everything shown is a mockup in an isolated place. Room facts: [M7_P3_HANDOFF_076](M7_P3_HANDOFF_076.md); working notes: [M7_P3_HANDOFF_076A](M7_P3_HANDOFF_076A.md).

**Boards** (`docs/screenshots/M7_P3_liftsa_076/`, real Roblox captures from fixed cameras):

| Board | Shows |
|---|---|
| `BOARD_1_FreightElevator_L21.jpg` | BEFORE, revision 2, proposal |
| `BOARD_2_SecurityAntechamber_L21.jpg` | BEFORE, revision 2, proposal |
| `BOARD_3_Level8.jpg` | BEFORE and proposal on low graphics |
| `BOARD_4_flashlight_L21.jpg` | BEFORE and proposal, flashlight on |
| `BOARD_5_joins_L21.jpg` | Corridor, junction, tunnel and vault seen across the joins |
| `BOARD_6_departure.jpg` | The lift turning amber during a real departure |

## 1. The idea
- **Freight Elevator, the lifeline.** What moves is rusted; what stays is painted steel. One plain lamp hangs in the middle of the car, so the way home is a small lit room at the end of a dark corridor. Steam and power arrive down the same shaft you did.
- **Security Antechamber, the last institution.** Cold, ordered light over the checkpoint. It runs out before the vault, and red takes over. The only warm light is a lamp someone left on at the guard's desk.

## 2. Critical assessment
### What was wrong with revision 2
| Weakness | Correction |
|---|---|
| The car lost its rust and read as black posts; the lift was less recognisable than the graybox | Car columns, crosshead, gate header, rails and braces are dark rust; the fixed shaft stays painted |
| The lamp over the lever lit one side and left half the car black | Lamp hangs from the crosshead at the centre; the lever is lit from the operator's side |
| Both FREIGHT LIFT signs were harder to read than in BEFORE | The dulled amber plate and dark lettering are back |
| Landing's east side was black | The existing landing lamp has a wider beam |
| Floor lane lines were brighter than the vault arch | Dulled to worn grey |
| No change of mood towards the vault | Cold light has a shorter reach, arch red is stronger |
| Car floor almost white at Level 8 (seen in a first revision 3) | Plate colour back close to the original |

### Where the proposal stands
- **Freight Elevator: strong.** Spawn view, lever, shaft and departure all read. Limits: from the corridor without a flashlight the gate sign is dim at Level 21, and seen from far down the corridor the gain is modest.
- **Security Antechamber: good, not yet equal to the lift.** The approach from the junction, the axis and the terminal are convincing. **The side walls, lockers and the outside of the booth are still dark at Level 21**, so "even tube light on the walls" is only partly met. A ceiling tube mainly lights the floor. I would correct this in the production lighting pass before spending the spare light.
- **Restraint:** nothing was added for its own sake. The forced locker, blank shift log and mug are the only story props.

## 3. Production asset inventory
**Reused, never uploaded again:** cable tray, flange, steam elbow, caged lamp, fluorescent, floor tracks, contact strip, leak run, and the existing concrete, floor, band, rust, steel and steam-pipe materials. **The mockup uses no mesh or texture ID that is not already in the facility.**

**New meshes, 23 small pieces** (mockup unions stand in for them now):

| Group | Pieces | Placed | Mockup triangles each | Note for production |
|---|---|---|---|---|
| Car frame | column, crosshead, gate header, folded gate | 12 | 184, 116, 64, 492 | |
| Mesh panel | panel | 6 | 1,828 | **Too heavy; target 600 or fewer.** Align its axes to the panel |
| Controls | control station, relay cabinet | 2 | 240, 172 | Hero piece: allow up to 900 for the station |
| Shaft | ring, upper door, counterweight, ropes, pit cover | 8 | 36 to 82 | |
| Landing | crate | 3 | 260 | Three sizes from one mesh |
| Lockers | locker, open locker, door | 6 | 256, 60, 28 | |
| Booth | frame, ledge, desk | 3 | 84, 32, 108 | |
| Terminal | console, keys | 2 | 160, 360 | Hero piece: allow up to 900 |
| Shutter | box, curtain | 2 | 108, 92 | |

**New textures: none needed.** Signs and papers work as plain text, so I recommend no texture upload for these rooms. The remaining parts are plain primitives.

## 4. Budgets
| | BEFORE | Proposal | Limit |
|---|---|---|---|
| Parts added: lift / antechamber | | 86 / 74 = **160** | 165 combined |
| Parts, facility | 895 | 1,055 | 1,200 (145 left: 120 vault, 20 contingency, 5 spare) |
| Instances, facility | 1,205 | 1,432 | 2,500 |
| Lights | 31 | **31** | 32 (spare light unspent) |
| Shadow casters | 7 | **7** | 7 |
| New texture memory | | expected about 0 MB, **not measured** | 6 MB |

### Lighting: the same ten lights
| Light | BEFORE | Proposal |
|---|---|---|
| ShaftLight | 0.6, angle 70 | 3, angle 110 |
| CageLamp, **moved** | East post, 0.9, range 14 | Car centre under the crosshead, 1.2, range 26 |
| WorkLamp | Angle 110 | Angle 175 |
| RoomTube, **moved** | z -132, 1.5, range 26 | z -136 (room centre), 4, range 30 |
| CheckpointTube, **moved** | z -110, inside the shutter roll, 1, range 18 | z -105, in front of it, 2, range 24 |
| VaultArchEmergency | 0.8 | 1.3 |
| CRTGlow | 0.6, range 7 | 0.35, range 5 (green stays on the terminal) |
| TerminalLamp | 1.6, pale | 2.4, warm |
| Two lift beacons | | unchanged |

## 5. Technical validation
All of it ran in solo Play in the experiment place.

| Check | Evidence | Result |
|---|---|---|
| Colliders, queries, prompts | 198 facility entries compared with and without the mockup. After the last rebuild, all 160 new parts still have collision, touch and query off | Passed, no difference |
| Revert | Returns to 895 parts, 1,205 instances, no leftover values | Passed |
| LiftLever prompt | Real prompt held 1.02 s, server accepted it. New art blocks 0 of 1,527 sight lines | Passed |
| Terminal prompt | Shown and triggered. New art blocks 0 of 4,000 sight lines | Passed |
| Amber departure and Results | Vault opened and artifact taken by Studio test hooks, then the real lever: 5 of 5 lights and 5 of 5 visible lenses turned amber, held through Results, returned exactly | Passed |
| Spectator camera rule, simulated | 7,500 standing poses: boom shortened by more than 0.5 studs in 31 (BEFORE 8). 7,500 jumping poses: 175 (BEFORE 100). Poses with no clear spot: 227 (BEFORE 217) | Acceptable; not a two-client test |
| Navigation | Six computed routes between lift, corridor, tunnel, terminal and vault | Passed; no scripted or human walk |
| Render cost, Level 21, focused, interleaved | CPU 2.7 to 3.0 ms, GPU 4.3 to 4.5 ms; BEFORE 2.8 to 3.1 and 4.4 to 4.6. Frame 16.7 ms | No measurable cost |

| View | Draw calls, BEFORE to proposal | Triangles, BEFORE to proposal |
|---|---|---|
| Spawn | 53 to 78 | 14,566 to 24,716 |
| Inside the car | 49 to 77 | 16,418 to 32,360 |
| Lift from the corridor | 9 to 37 | 890 to 20,116 |
| Antechamber entry | 11 to 35 | 1,954 to 4,346 |
| Vault axis | 23 to 39 | 2,770 to 5,654 |

**Found and fixed:** an L-shaped door frame filled its own doorway for the spectator camera (52 of 3,000 poses). It is now two straight parts. **Rule for production:** never one mesh around an opening.

## 6. Unresolved risks
- **Cold light on the vault floor.** The brighter RoomTube reaches the first studs of the VaultChamber through the arch. The vault door itself looks the same. Giving the tube the arch lamp's shadow was tried: no visible gain, and red leaked past the arch.
- **Not tested:** two real spectator clients, 3 to 4 players, a human walk, a Listener hunt or its silhouette in the new light, texture memory in a fresh Studio, a cold asset cache.
- **Level 8 flashlight** still adds almost nothing (known open item, unchanged).
- **Revision 2 at Level 8 is not on the boards:** those captures were taken before the light had settled. The Level 8 board was retaken with a longer wait.
- **Brightness during departure:** the capture tool kept resetting the brightness of two lamps, so only their colour is proven.

## 7. Decisions for the owner
| # | Decision | My recommendation |
|---|---|---|
| 1 | Approve the composition of both rooms | **Approve**, with the antechamber wall light as a correction for the production lighting pass |
| 2 | Move CageLamp, RoomTube and CheckpointTube, and change the values in section 4 | **Approve.** The CageLamp move is the most valuable change in the proposal |
| 3 | 86 / 74 part split | **Accept**, 5 parts under the limit |
| 4 | Build the 23 meshes in headless Blender | **Approve production only**; uploads stay a separate decision |
| 5 | Texture uploads | **None** |
| 6 | SECURITY ANTECHAMBER on the idle terminal screen | **Accept.** It is an approved name and invents nothing |
| 7 | Spare light | **Keep it** for the vault |
| 8 | Slight cold spill onto the vault floor | **Accept for now**, judge it again when the vault is designed |

## 8. Rebuild the mockup
Open `places/UNSEALED_M7_P3_LIFTSA076_EXPERIMENT.rbxl`; it is saved with the proposal built. In Edit, `require(game.ReplicatedStorage.M076_Mockup:Clone()).revert()` restores the graybox and `.build()` rebuilds it. Sources: `places/recovery/M7_076_*`.
