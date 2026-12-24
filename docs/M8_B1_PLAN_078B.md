# M8-B1: Chapter 1 blockout, revised proposal (#078B)

> **Status (2026-12-23): approved for construction, with the two clarifications below.** Background: [M8_B1_HANDOFF](M8_B1_HANDOFF.md). Diagrams: [surface](m8_b1/surface.svg), [residence](m8_b1/residence.svg), [underground](m8_b1/underground.svg).

## Owner approval and clarifications (2026-12-23, win over everything below)
**Construction of M8-B1 is approved.** Saving the place and committing still need a separate go-ahead.

1. **Listener's emergence stays provisional until C3b.** Keep both the flue and a monster-capable maintenance stairwell as possible mechanisms. The flue is not walkable for now. Do not implement or commit to teleportation or extra locomotion. *This changes §12: the stair is now checked for Listener clearance. Whether he may use it is a rule for later.*
2. **The arrival snowbank must be one-way in fact.** Verify that it cannot be traversed in reverse by ordinary jumping, nearby geometry or obvious cooperative movement. The final gate stays the intended escape.

**Five adjustments, approved:**
- Vault door: the running game code owns it, so the walk guide opens it through the Studio hook; the TEST override does not.
- Listener: the walk guide gives a line to park him, repeated after a round reset.
- Culvert: the ramps start inside the culvert so the fuel store keeps its floor.
- Residence: doorways on the recognition route are 8 wide.
- Great wall: flatter curve, so the flue at (−76, −44) really stands at its focus.

**Still provisional, not canon:** the seal explanation (§1) and the Mourner's body size. Minor geometry adjustments from navigation and clearance findings are allowed and must be reported.

## Context
Your review asked for a layout that serves horror, investigation and story, not only connectivity. This revision keeps the six places, the gallery, the archive and all shortcuts. It reworks the yard, residence, mirrors, gallery and door logic. Approval covers the **layout and the build** in `UNSEALED_M8_WORKING.rbxl`; saving and committing stay separate.

**Labels:** *Required* = your decision. *Provisional* = my spatial choice, expected to change after your walk. Everything without a label is provisional.

**Paper check of this revision** (simulated, from real room geometry): no new room overlaps an existing one, and in no escape state can the road be reached before the broadcast. Real navigation is still Untested.

## 1. Three design contradictions I found, and my answer
| Conflict in `M8_DESIGN.md` | Recommendation (I update the design file with it) |
|---|---|
| §3: opening the vault opens the exhaust dampers automatically. §7.4: the shaft opens only in Venting | **Split it in two.** The *flue* (air, sound, later the Listener) opens in all three states and is never walkable. The *maintenance stair* beside it is the players' way and opens only in Venting |
| §3: nothing below can ever open the seal. §7.4: players return by lift | Using the surface release **unlocks** the seal for good. It closes behind the lift but opens again for the cage, except in Venting, where the lift is dead [PROPOSAL] |
| §7.4: Blackout and Venting have "no unavoidable room" | False in real space: the vault has one door, so the **antechamber is unavoidable in every state**. I would keep it as a choke point (see §7) |

One suggestion I limited: §6.5's "every room has two ways out" is replaced by your rule in point 11.

## 2. Surface (floor Y −36; x east, z south)
| Place | x | z | Purpose and spatial idea |
|---|---|---|---|
| Road | −50 to 50 | 190 to 244 | Arrival, and the final escape |
| Forecourt | −50 to 50 | 164 to 190 | Shut gate in front of you; only the gatehouse leads on |
| Gatehouse (safe) | −22 to 22 | 136 to 164 | Guard room and locker room; window to watch the yard; checkpoint space for four |
| Yard | −44 to 44 | 46 to 136 | A choice of crossings, not a square (§3) |
| Generator house | 52 to 104 | 62 to 106 | Plant hall with two machine aisles, workshop, fuel store (dead end until the culvert opens), and a control cabin 9 up that overlooks the yard |
| Residence | −120 to −56 | 76 to 132 | Emotional centre (§4); cellar at Y −48 |
| Signals hut | −80 to −48 | 24 to 50 | Signals room with a wide window to the mirrors; small relay room (dead end) |
| Headworks | −18 to 18 | −8 to 36 | Winding hall around the seal at (0, 12) |
| Mirrors terrace, **8 studs higher** | −150 to −44 | −92 to −8 | Landmark and finale stage (§5) |

- **Arrival:** the gate is shut in every state. Players climb a snowbank beside it and drop 9 studs into the forecourt: one way, no door logic, works solo and for four.
- **Culvert** (floor Y −48): gatehouse to fuel store, 6 wide × 6.5 high, about 80 studs. It fits two players and **not** the Mourner.
- **Lane:** headworks to plant hall, 10 wide, one bend, about 95 studs. She can use it.
- **Kept free:** bunkhouse (x −64 to −26, z 140 to 164); pump plant beyond the tunnel's north wall (x −60 to −25, z −200 to −150).

## 3. Crossing the compound
| Route | Character |
|---|---|
| East apron: gatehouse → headworks, about 100 studs | Fast and exposed; one truck as cover |
| West service alley: gatehouse → hut or residence | Slower; two fuel tanks, low walls that hide a crouched player, a pipe rack; cover has gaps |
| Through the store shed, mid-yard | Shortest; blind corners at both ends, one closet |
| Terrace: headworks ↔ mirrors ↔ hut | Avoids the yard; you are visible on the ramps |
| Culvert, lane | Earned by unbolting them |

- **First decision at the gatehouse door:** the shed blocks the straight view, so players pick a side.
- **Watch points before committing:** gatehouse window, control cabin, terrace edge, hut window.
- **Different approaches:** headworks from yard, terrace or lane; residence from porch, back door or cellar hatch; generator house from yard, lane or culvert.
- **Possible endless loops, for C1:** around the shed, around the residence, hall–parlour–passage, the plant hall machines, terrace–hut–headworks. The answer in the design (she speeds up while she sees you) is not tested in B1.

## 4. Residence
> **Changed by #080 (owner, 2026-12-23):** upper floor, two stairs, dining room, piano and window 2 swapped, deeper garden, 7 closets here and 15 in total. Current layout: [REVISION_080](m8_b1/REVISION_080.md). The text below describes the #079 layout.

Ground floor, from the plan below:
- **Parlour** (35 × 19): piano on the south wall, a 6 to 8 stud window just left of the player at the keys. She comes from the porch, passes the **east window first**, then stands at the piano window: two sightings before a break-in.
- **If she breaks in** she enters from the south. Both parlour exits (hall, passage arch) and the parlour closet are on the north side, so nobody has to pass her.
- **Two linked loops** (hall–parlour–passage, hall–bedroom–passage), plus kitchen, back door and cellar for splitting up.
- **Closets: 6** (hall, parlour, two in the bedroom, kitchen, cellar).
- **Recognition route:** front door → hall lamp → parlour → workroom door → piano window → out. Kept 8 wide. Players can watch from the passage arch, bedroom door, parlour closet or either window outside.
- **Workroom is sealed until she opens it:** no windows, solid floor, the cellar is not under it. The card and music box sit over 8 studs from any wall players can reach, beyond prompt range. The inner door opens only from inside.
- **Remembrance:** set table for two, bedroom cabinet and photograph, empty music-box case, songbook; plain labelled blocks only.

## 5. Sound mirrors and finale
- **Silhouettes:** a curved great wall (58 wide, 24 high) to the north, a tilted dish (28) to the north-west, a small fallen dish (16) near the south-east edge that doubles as cover.
- **The flue mouth stands at the great wall's focus,** at (−76, −44). Below, it opens above the Listener's desk. This explains why her humming reaches him and why his answer fills the compound.
- **Stair house** (x −122 to −92) is a separate, plain building beside it.
- **First visit:** inscription clue, warm air, tapping. **Return:** she stands at the terrace's south edge between hut and flue, facing it. The hut window frames her, the flue and the wall in one view.
- **Listener's later route (C3b):** he emerges at the flue mouth out of sight, then terrace → ramp → hut. Clearance is checked; nothing is implemented.
- **Final way to the gate:** alley or apron, or terrace → headworks → lane → generator house → culvert → gatehouse.

## 6. Underground (floor Y −100)
About 7,600 square studs of new floor, roughly doubling the old facility.

| Place | x | z | Height | Spatial idea |
|---|---|---|---|---|
| Horn hall | −130 to −82 | −140 to −92 | 28 | You leave a low tunnel into a huge dark chamber. Three giant horns, bearing plates, a catwalk 10 up |
| Silent room | −102 to −84 | −87 to −69 | 10 | Thick walls, baffled entrances. The slow, quiet way through |
| Grated link | −120 to −112 | −92 to −66 | 10 | The fast, loud way past it |
| Workstation | −92 to −48 | −66 to −34 | 12 | Recorders and case desks; a dead-end alcove with his cot and desk under the flue |
| Shaft lobby | −120 to −94 | −66 to −56 | 12 | Stair door; warning sign about the dampers |
| Maintenance stair | −120 to −94 | −54 to −34 | 72 | 8 ramps, two lanes each 9 wide, 17 headroom, landings 6 deep |
| Landing passage | −46 to −14 | −46 to −1 | 10 | Bolted shortcut, two bends |
| Records Archive (safe) | 26 to 64 | −92 to −44 | 12 | Shelf aisles, reading desk, clear corner for four and the checkpoint |

- **Height:** 64 studs is kept because the existing lift shaft already ends there and the cellar and culvert fit above the rooms. It is **not** zone isolation: structural noise ignores distance, so zones belong to B2.
- **Closets:** 14 in total: residence 6, generator house 2; shed, hut, headworks, terrace, horn hall and workstation 1 each. None in the safe rooms or the existing six.
- **Archive's second door:** exit only, and both doors share the one Records circuit. So it cannot bypass the terminal, and nobody can be locked in. A teammate inside could let others in; I would allow that and test it in C2. The Listener should wait outside rather than give up at once (C2).

## 7. Deliberate choke points and the fairness they will need
| Unavoidable | When | Needed later (C2, C3a) |
|---|---|---|
| Antechamber | Every escape | Lockers and booth as cover; no strike in the first moments after the evidence is taken |
| Tunnel | Lockdown | Listener never patrols it (already in the design) |
| Landing and cage | Lift return | Existing safe zone |
| Lobby and stair | Venting | Listener does not enter; mirrors the cage rule |
| Gatehouse | Final escape | Safe room; two ways in (yard, culvert) |

Optional dead ends: control cabin, fuel store, relay room, cellar store, workstation alcove, vault cell.

## 8. Doors and progression (specification for B2)
Lift and stair are two ways back **to the surface**. Both lead to the hut, the broadcast, then the gate.

| Door | Exploration | After recognition | Underground | Blackout | Lockdown | Venting | After broadcast |
|---|---|---|---|---|---|---|---|
| **Outer gate** | shut | shut | shut | shut | shut | shut | **opens** |
| Workroom, main | shut | open | open | open | open | open | open |
| Workroom, inner | shut | from inside | from inside | open | open | open | open |
| Culvert (bolt in generator house) | bolted | bolt | bolt | open | open | open | open |
| Lane (bolt in headworks) | bolted | bolt | bolt | open | open | open | open |
| Seal | shut | power + key + card, then open | shut behind the lift | opens for lift | opens for lift | **shut** | as before |
| Records, entry | shut | shut | circuit; always opens from inside | open | open | open | open |
| Records, second | shut | shut | exit only | open | open | open | open |
| Gallery, main (tunnel) | shut | shut | circuit; always opens from inside | open | open | open | open |
| Landing passage (bolt in workstation) | bolted | bolted | bolt | open | open | open | open |
| Checkpoint shutter | open | open | open | open | **shut** | open | as before |
| Vault | shut | shut | power + A + B | open | open | open | open |
| Flue dampers (2, not walkable) | shut | shut | shut | open | open | open | open |
| Stair doors (2) | shut | shut | shut | shut | shut | **open** | as before |

- "Bolt" means shut until players open it from that side; bolts work from the first visit on.
- The three escape columns last from taking the evidence until the broadcast ends, on the surface too.
- **TEST override** (not a game state): everything open, including the gate, for your free walk. Door panels stay visible and show their intended rule.
- **TEST ladder** in the lift shaft stands in for the lift. It proves nothing about lift behaviour and is removed in B2.

## 9. Changes to existing geometry
| Change | Why |
|---|---|
| Lift `ShaftCap` replaced by the seal | Way down |
| `WallWestLanding`: 8 × 10 opening, z −9 to −1 | Landing passage |
| Tunnel `WallWest`: 6.4 × 9.5 opening, z −135.2 to −128.8 | Gallery entrance; compression before the horn hall |
| Junction `RecessWallEast` removed, pipe hidden | Archive entry; the recess finally has a purpose |
| `CorridorWallEast`: 6 × 9.5 opening, z −51 to −45; one lift sign and arrow hidden | Archive's second door |
| `Baseplate` removed, cage `PlayerSpawn` disabled, road spawn added | Sky over the compound; chapter starts on the road |

I looked for a sixth cut. The only candidate is a second vault exit, and I advise against it until C3a shows the antechamber is unfair.

## 10. Markers
About 50 small labelled blocks, no logic, coloured by type:
- **Puzzle:** lockers and equipment, gauge plate, valves, breaker, hut line and tape, piano, dead hammers, seal levers, wiring, terminal, archive index and case file, horn bearings, vault evidence, optional artifact.
- **Story and clues:** score, three clue spots, repair ticket, photograph, music-box case, card and music box, altered log, his desk and line, broadcast desk, inscription.
- **Encounter:** two windows, break-in, recognition stops, her finale position, watch points, flue emergence, his later route.
- **Safety:** checkpoints (gatehouse, landing, archive, surfacing), closets, bolts, dampers.

## 11. Build
- All new parts go in `Workspace.M8Blockout`, outside `Workspace.Facility`, so existing monster and camera code is untouched. No scripts, meshes or textures. `Lighting` unchanged; Rojo disconnected.
- One script, `places/recovery/M8_Blockout.luau`. On first run it stores the original existing parts; every later run restores them first and rebuilds, and `REVERT` puts everything back.
- **Provisional budget:** about 650 parts (was 450; markers, closets and the mirrors are the increase) and 24 shadowless lights (16 surface, 8 underground). Underground reaches 39 against a budget of 32: accepted for B1 readability only. Per-zone budgets are deferred.
- Order: open the M8 file and confirm it → Studio skills and best practices → underground → surface → checks and fixes → markers → captures.

## 12. Validation
| Check | Method | Evidence |
|---|---|---|
| Tables, diagrams and built geometry agree | Script asserts sizes, positions, doors, overlaps, part count | Simulated |
| **Player** on every route | Pathfinding, then a real character walking; two bodies passing on stair and culvert | Simulated |
| **Listener** (2.5 × 9) in the gallery, tunnel cut, passage, terrace route | Pathfinding, then a cloned Listener body | Simulated |
| **Mourner** stand-in (same size; her body is undecided) on the surface and in the residence | Same | Simulated |
| Places monsters must **not** reach: gatehouse, culvert, archive, cage, stair; and she cannot get below | Path must fail, or listed as a rule for later | Simulated |
| Every column of the door table | Gates set, then routes checked; workroom, underground and road must be unreachable too early | Simulated |
| Choke points | Block each room in turn; result must match §7 | Simulated |
| Floors, drops, tight turns, headroom | 4-stud floor grid, clearance sweeps | Simulated |
| Script safety | Run twice, then `REVERT`: existing rooms identical | Simulated |
| Files | All other place files keep their hashes; WORKING is writable (confirmed) | Direct check |

A failed route changes the layout and is reported. None of this proves chase fairness, fear, AI behaviour or multiplayer.

## 13. Changes from the first proposal
1. Outer gate stays shut until the broadcast; one-way arrival added.
2. Door table covers the whole chapter, not only four states.
3. Flue and maintenance stair separated.
4. Yard broken up with a shed, cover and watch points.
5. Residence redesigned around window, break-in, recognition and a sealed workroom.
6. Mirrors raised, shaped and aligned to the flue.
7. Generator house, hut and horn hall enlarged inside; silent and loud ways through the gallery.
8. Culvert is player-only.
9. Archive's second door is exit only.
10. Hearing-radius argument withdrawn; markers added; budget raised.

## 14. Only your walk or later playtests can answer
- **Your walk:** Does the compound feel isolated? Are crossings a real choice? Is the residence the right size? Do the mirrors read as a landmark? Is the 72-stud stair too long?
- **C1:** cover density, loops, whether the culvert makes her harmless, the two-window approach.
- **C2 and C3a:** archive as a safe base, the antechamber choke, Listener limits near the exits.
- **Your decision by B2:** the seal rule in §1.

## Finish
Update `docs/CURRENT_MILESTONE.md`, `docs/M8_DESIGN.md` (layout, §1 answers, change log) and `places/README.md`. Give you a short walk guide with one Command Bar line per door state. **Ask before saving the place or committing**, then stop at the gate.
