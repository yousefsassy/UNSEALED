# M8-B1 residence and readability correction (#080, 2026-12-23)

**Status: accepted by the owner after a walk, saved and closed on 2026-12-24 (#081): [ACCEPTANCE_081](ACCEPTANCE_081.md).** The rest of this report is unchanged from before the walk; the acceptance settles none of its open items. Plan and owner clarifications, word for word: [PLAN_080](PLAN_080.md).

**Evidence:** every route, clearance, climbing and sightline result here is **simulated**: pathfinding, ray casts, or bodies driven by a script in one client at about 5 FPS. None of it shows that the chase is fair, that the scene is frightening, or how the game performs with several players. "Direct" marks a file or build comparison.

Sizes are in studs. Heights are above the yard, unless a floor is named.

## What changed
| Part | Now |
|---|---|
| Upper floor | Landing, gallery, bedroom (25 x 17), her memory room (25 x 19). Only over the east part; nothing above the workroom |
| Stairs | Main stair faces the front door. Enclosed service stair on the north wall, down to the grounds |
| Ground floor | The former bedroom is the dining room. Piano and window 2 swapped places |
| Back garden | 12 deeper, for x -130 to -66 only. The bunkhouse site and forecourt are untouched |
| Outside | Pitched roof, porch, chimney, front gable. Winding tower, two exhaust stacks, aerial mast, floodlight pole |
| Signs | Painted boards on the buildings, plus floating names. **Key N in Play turns the floating names off and on** |
| Hiding | 7 closets in the house (was 6), 15 on the map |
| Not changed | Underground: identical part for part (direct, 1,219 parts). Road, terrace, yard cover, shortcuts and both returns |

### Differences from the approved plan
| Difference | Why |
|---|---|
| Rooftop silhouettes are **solid**; the plan said not solid | Parts you can see but walk through would confuse players. The climbing checks include them |
| Service stair roof raised to 13.3 clear | A body 9 high could not use it |
| Window heads 9.5, sills 2.5, piano 3.3 high | Her head was cut off, and a seated player could not see over the piano |
| Bed moved, upstairs partitions 13 high (were 10) | One player alone could get on top of the partitions |
| Floodlight pole added | The roof was black against a black sky |

## Captures
In `docs/screenshots/M8_B1/revision_080/`:

| File | Shows |
|---|---|
| 01, 02 | Yard before and after; floating names on and off |
| 03, 04 | Front door before and after; yard at eye level |
| 05, 06 | Labelled plan of each floor |
| **07** | **View from the piano keys, with her positions marked** |
| 08 | The four steps of her approach, with a plan |
| 09 | View from the keys, before and after |
| 10 | Perches she cannot reach |

The dark figure is a 9-high placeholder made for the pictures. It is not in the walk copy.

## Piano encounter
| Step | Distance | Seen standing | Seen seated |
|---|---|---|---|
| 1. Window 1, look left | 20 | 80% | 80% |
| 2. Garden | 34 | 100% | 80% |
| 3. At window 2 | 12 | 53% | 53% |
| 4. Inside, after the break-in | 9 | 93% | 93% |

The percentage is the share of 15 test points on her body with a clear line of sight. Her head is visible in every step.

**Look at these on your walk:**
- In the garden she stands almost in front of the lantern post, so the two dark shapes touch.
- At window 2 the left window edge hides one shoulder.
- Between steps 1 and 2 she is out of sight, then crosses window 2 from left to right.

## Reconstruction (direct)
| Starting point | Script | Result |
|---|---|---|
| Saved #079 place | `M8_Blockout.luau` | 2416 rows, `3c57133a` |
| #080 build, run again | `M8_Blockout.luau` | Identical |
| #080 build | Revert only | 1435 rows, `0cda4880`: the state before any blockout |
| Clean state | `M8_Blockout.luau` | Identical to the first #080 build |
| Clean state, and on top of #080 | `M8_Blockout_079.luau` | 2216 rows, `85e33773`: the #079 build, both times |
| #079 rebuild | `M8_Blockout.luau` | Identical to the first #080 build |

- A stricter comparison gave the same answer. It adds sign text, part shapes, lights and the N-key script.
- The moved bed and higher partitions are in the script. It is 47,026 bytes, adler32 `707dba8c`, and builds 706 parts, 36 lights, 15 closets and 58 markers.
- **#079 recovers independently** from `places/recovery/M8_Blockout_079.luau` (36,626 bytes, `8ef0e356`). The saved place also still holds it.
- The saved #079 file, once loaded, reads `de723368` instead of `85e33773`. Compared row by row, no value differs at 0.001 stud: saving only rounds the numbers.

## Checks (simulated)
| Check | Result |
|---|---|
| Player reaches every place, doors open | **Passed** |
| Body 5 wide, 9 high reaches every place meant for her | **Passed**. Cannot reach gatehouse, culvert, forecourt, road, or the shut stair house, as before |
| One stair blocked: upstairs can still be reached and left | **Passed**, both stairs |
| One doorway held: a player can still leave the bedroom, memory room, parlour and dining room | **Passed**, 8 of 8. With both bedroom doors held there is no way out, as expected |
| Closets: route to each opening, clear floor in front | **Passed**, 7 of 7 |
| Recognition route, and the front door's view to the stair foot and top | **Passed** |
| Walking body, 3.9 wide and 10.9 high: both stairs up and down, both upstairs rooms | **Passed** |
| Two player bodies passing on each stair | **Passed**, side by side |
| Workroom closed before recognition; road closed until the broadcast; both returns' surface part | **Passed** |
| Clues: sound mirrors inscription, repair ticket and every other clue still present | **Passed**. Songbook, table for two, score, music-box case and hall lamp moved with their rooms |

Bodies wider than 5 were tried for information only. At 6 wide the kitchen cannot be reached; at 6.4 the cellar store cannot either. This matters if she becomes larger.

## Climbing: two separate questions
### 1. Can players escape the map or skip progress? No way found
One to four stacked players start in the yard, with the doors as they are during the hunt. None reached the road, the fence line, the outside, the closed loft or the stair house. The workroom stayed closed before recognition. The invisible wall above the forecourt from #079 now also covers the new garden.

If a player is forced over the garden's outer wall, they land in the empty space beside the bunkhouse site. The same kind of space existed in #079.

### 2. Can players avoid her for as long as they like? Yes
**These are open exploits for C1, not solved here.** A body her size has no route onto any surface below. Nothing in the graybox makes a player come down.

**One player alone**
| Perch | Height | Place (x, z) | How | Status |
|---|---|---|---|---|
| **Porch roof** | 11.8 to 12.5 | -56 to -48, 96 to 110 | Fuel tank, pipe rack, porch | **New in #080.** A real body did the whole climb and stayed up |
| **Pipe rack** | 11 | -43 to -38, 88 to 109 | From the fuel tank | Already in #079. Confirmed with a body |
| Fuel tanks (2) | 7 | -36 to -24, 60 to 72 and 78 to 90 | One jump | Already in #079. Confirmed with a body |
| Truck | 7 | 24 to 32, 62 to 78 | One jump | Already in #079 |
| Generator house: machines, window sill, one closet | 7 to 8 | 58 to 80, 75 to 81; 52, 64 to 74; 83 to 87, 87 to 90 | One or two jumps | Already in #079 |
| Winder in the headworks | 8 | -8 to 8, -6 to -2 | From the pit rail | Already in #079 |
| Cabinet in the dining room | 6 | -76 to -72, 77 to 78 | From the table | Already in #079, in the old bedroom |

- **All four players can use the porch roof at once,** because each can climb there alone.
- It lies directly below the gallery window. That window is solid glass, so she can see them but not reach them.
- Tables, beds, the piano and other furniture below 5 are also no floor for her. Whether she can strike a player standing there is undecided.

**Two players, one as a step**
| Perch | Height |
|---|---|
| **House roof** | 22 to 34. From the porch; confirmed with a body standing on one placed body. Alone it failed 7 of 7 tries |
| Lean-to, service stair roof, chimney | 13 to 20; 14 to 26; 38 |
| Store roof, signals hut roof | 12 |
| Headworks, gatehouse and generator house roofs | 20 to 21 |
| Winding tower: stays, braces, deck, wheel | 21 to 48. **New in #080** |
| Yard walls and cliffs; terrace cliffs | 20; 28 |
| Great wall, dish, stair house roof, flue top | 32; 30 to 35; 21; 17 |
| Closet tops | 8 above their floor |

**Three players** also reach the exhaust stacks (40) and two upstairs partition tops (13 above that floor). **Four** add nothing new.

One reading was false: the test reached the closed attic over the kitchen through a gap about 0.1 high, which no body fits through.

**For C1 to decide:** how high she can strike, what she does about a player she can see but not reach, and whether a perch should be removed in the final art. No geometry or barrier was added for this.

## Owner clarifications
| # | Clarification | Where it stands |
|---|---|---|
| 1 | Neither parlour exit is safe by distance alone | **Open, C1.** Calculated only: hall door 17 for the player and 25 for her; passage arch 21 and 20. Warning time, reactions and crowding are not tested |
| 2 | Endless pursuit over the two stairs | **Open, C1.** Up one stair and down the other is a full loop. Breaking line of sight may stop her speeding up, so the proposed chase rule does not prove the loop is fair or safe from abuse. Both stairs stay |
| 3 | The two open parlour windows are temporary | **Open, C1.** Tell apart: intact window, authored break-in, and whether players may climb through afterwards. In the graybox both can be climbed through now |
| 4 | Real clearance, not the exact body size | House doors on her routes are at least 7 wide and 10 high; the cellar store door is 7 by 9.5. A 10.9-high body used both stairs and both upstairs rooms. Her final size is undecided |
| 5 | Keep the clue dependencies | Kept. The inscription is untouched, and the melody still needs the same clues |
| 6 | Silhouettes must not confuse or be exploited | All are solid. No escape found; they do add perches, listed above |
| 7 | Walk with names on and off | Key N, tested in both directions |

## Recorded for later, not changed
- **Pacing:** do the road, terrace, maintenance stair and horn hall feel empty once sound, threat and goals exist? Judge in C1 to C3a.
- **Still unresolved or provisional:** Listener corner snag, lift rail defect, TEST ladder, `TestCatch` blocks, entry boundary, door permissions. Details: [RESULTS](RESULTS.md).
- **Untested:** frame rate, real second player, human reactions, fear, crowding, whether the names are still needed.
