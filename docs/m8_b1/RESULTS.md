# M8-B1 validation results (2026-12-23)

> **These results are for the #079 layout, now kept in `UNSEALED_M8_B1_GRAYBOX080_BEFORE.rbxl`.** `UNSEALED_M8_WORKING.rbxl` holds the accepted #080 layout since #081; "Saved file" below describes the earlier save. The house has since been corrected: results, perches and open questions for #080 are in [REVISION_080](REVISION_080.md). Underground results still apply, because nothing there changed. "Unresolved and provisional" below stays open for both.

Final build: `places/recovery/M8_Blockout_079.luau` (at that time named `M8_Blockout.luau`), 36,626 bytes, adler32 `8ef0e356`: 564 parts, 26 lights, 14 closets, 55 markers, 19 originals stored. Workspace fingerprint of the build 2216 rows `85e33773`; after `REVERT` 1435 rows `0cda4880`, the same as before the first build.

**Evidence:** everything is *simulated* (pathfinding, or bodies driven by a script in a one-client Play session at 6 to 8 FPS) unless it says *direct*. No human walk, no real second player. Nothing here proves chase fairness, fear, AI behaviour, latency or multiplayer.

| Check | Result | Notes |
|---|---|---|
| Player reaches every point, all doors open | **Passed** | Final build |
| Monster size on the surface | **Passed** | Cannot reach only gatehouse (2 points), culvert, forecourt, road. Cabin, hut and relay room now reachable |
| Monster size underground | **Passed** | Cannot reach only the archive |
| Exploration, Recognition columns | **Passed** | Workroom, stair house, underground and road closed as planned; both bolts open changes nothing else |
| Underground column, circuits off, single doors | **Passed** | The archive's second door alone lets the corridor in: a rule for B2, not geometry |
| Blackout, Lockdown, Venting, then Broadcast | **Passed** | Exit reachable; road closed before the broadcast and open after, in all three |
| Choke points | **Passed** | Blackout: antechamber. Lockdown: antechamber and tunnel. Venting: antechamber and lobby (and the stair). Headworks or terrace to hut: none (two ramps). To the road: gatehouse |
| Snowbank backwards: climb search | **Passed after two fixes** | Heights for 1, 2, 3 and 4 stacked players (7.2, 12.4, 17.6, 22.8), from every surface top |
| Snowbank backwards: real physics | **Passed after a fix** | Alone (6 s of running jumps), and from the top of 1, 2 or 3 standing bodies (cloned, anchored; 10 tries each). Best 4.8 studs below the lip; 2.4 in the earlier build's tower of four |
| Floors, gaps, headroom | **Passed** | 2-stud grid, no unexpected hole. Lowest: 6.5 in the culvert, 12 at the top of the stair |
| Two bodies passing, stair and culvert with bend | **Passed** | Scripted lanes |
| Listener body: tunnel, gallery, passage, stair, terrace, hut and back | **Passed with a note** | Gets everywhere. Snags for about 4 s on some door and furniture corners when the path is cut tight, then frees himself by re-pathing. At 6 to 8 FPS this may be the test. Watch in C2 |
| Arrival, surface, underground, vault, both returns | **Passed** | One client, in legs. Vault to road by the stair 2 min 40 s in one go. The lift return was walked in parts: vault to car 46 s, ladder 30 s, headworks to road about 1 min |
| Ladder | **Passed with a note** | Up: only by jumping into it. Down: a drop, no damage |
| Script run repeatedly, reverted, rebuilt | **Passed after a fix** | Direct |
| Other place files | **Passed** | Direct: all 48 hashes unchanged before the save; after it, only WORKING differs (see "Saved file") |
| Frame rate, lighting quality, real two-player climb, human feel | **Untested** | Studio was not in focus; the owner's walk answers the last |

## Walking times (calculated: path length at 12 studs/s; sprint is 20)
The scripted bodies took up to 2.5 times longer, because the unfocused window ran at 6 to 8 FPS. The durations in the table above are therefore upper limits. Time it on your walk.

| Leg | Walk | Leg | Walk |
|---|---|---|---|
| Gatehouse to residence hall | 7 s | Landing to antechamber | 10 s |
| Gatehouse to generator house | 10 s | Landing to archive | 7 s |
| Gatehouse to headworks | 10 s | Tunnel to horn hall | 7 s |
| Gatehouse to hut | 11 s | Workstation to landing | 7 s |
| Gatehouse to terrace | 21 s | Vault to landing in Lockdown | 22 s |
| Generator house to residence | 13 s | Vault to terrace in Venting | 40 s |
| Hut to road | 18 s | Stair alone | 20 s |

## Geometry changes made during validation
| Change | Reason |
|---|---|
| Snowbank lip 24 high (was 19), overhang, cheek and cliff beside it raised; fence and forecourt cliffs 26 high (was 20) | The top player of a tower of four reached the lip |
| Invisible `WallTopStop` above the forecourt's north wall line | Two players could get from the residence roof to the outer wall tops and walk to the road |
| Silent room's south door 8 wide (was 6) | More room for the Listener's body. It did not remove the snag |
| Three see-through `TestCatch` blocks around the lift car | A player dropping down the shaft could get stuck behind the car |
| Script: the landing wall bands are now chosen by side | Every second run cut the band on the wrong wall (visual only) |

## Unresolved and provisional (owner, 2026-12-23: keep all of these open)
Saving the prototype accepted none of them.

| Item | Status | What is missing |
|---|---|---|
| Listener snags on some door and furniture corners | **Unresolved** | Cause unknown: tight paths, or the low frame rate of the test. Check with the real Listener at a normal frame rate, by C2 |
| Players can squeeze through the existing lift car's rails | **Unresolved defect**, from M7 | Confirm by hand, then close the car sides. The test blocks hide it in this file |
| TEST ladder in the lift shaft | **Provisional** | Stands in for the lift; removed in B2 |
| `TestCatch` blocks around the car | **Provisional** | Test aid only; removed with the ladder. Removing them exposes the rail defect again |
| One-way entry: snowbank lip, raised fence and cliffs, invisible `WallTopStop` | **Provisional** | Works in simulation. Its look, height and the invisible wall await the owner; no real second player has tried it |
| Door permissions: bolts, terminal circuits, "opens from inside", one-way doors, power, key and card, the broadcast gate | **Not implemented** | The panels only show a fixed state per column. The rules are B2 work |
| Seal rule, the Mourner's body size, how the Listener comes up | **Provisional** | Seal by B2; the Listener's way up by C3b |

## Saved file
`UNSEALED_M8_WORKING.rbxl`, saved 2026-12-23 on the owner's instruction, in Edit mode and the TEST state: 474,359 B, SHA-256 `1198295fc4257807a8f28339d70d1cd6140e2dd7cb546ae9aaec98c03c306464`. Read back from disk: blockout, stored originals and 55 markers present; no temporary module, test bodies or Rojo lock; 65 scripts equal to the repo. The other 47 place files, `UNSEALED_M8_BEFORE.rbxl` included, are unchanged. This is a working save: not a checkpoint, not layout acceptance, not the closure of M8-B1.

## Found outside this task
**Existing lift car:** a player who jumps against its side or back rails can squeeze through into the 2-stud slot outside (5 of 5 tries, scripted body at low frame rate). It comes from the accepted M7 lift, not from the blockout, whose TEST blocks hide it for now. Not fixed. See ROADMAP.
