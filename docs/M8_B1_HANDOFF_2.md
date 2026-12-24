# M8-B1 handoff 2: blockout built, validation next

Written 2026-12-23 by the construction session, at the owner's request, so the work continues in a fresh nested session. **Construction is approved** (owner, with two clarifications, recorded at the top of [M8_B1_PLAN_078B](M8_B1_PLAN_078B.md)). The blockout is built but **not saved, not committed and mostly not validated**.

## 1. Permissions
| Action | Status |
|---|---|
| Build, change and test the blockout in `UNSEALED_M8_WORKING.rbxl`; minor geometry adjustments, reported | **Approved** |
| Save the place; commit (including all uncommitted M8-B1 files) | Ask the owner, separately |
| 3 or more Studio clients | Ask the owner |
| Gameplay code, final art, upload, publish, push, cloud save, canon, read-only checkpoints | Not authorised |

Owner clarifications: (1) the flue **and** a monster-capable stairwell both stay possible for the Listener's emergence, provisional until C3b, no teleport or extra locomotion; (2) prove that the arrival snowbank cannot be traversed in reverse by jumping, nearby geometry or obvious cooperation. The seal explanation and the Mourner's body size stay provisional.

## 2. State right now
- **Studio is open on the M8 file with the unsaved build** (PID 20124, `studio_id` `0746a3e6-0228-440d-a7f5-924b51bb906d`, Edit mode). Do not close it. If it is gone, open the file and run the script again: nothing else is lost.
- **Script:** `places/recovery/M8_Blockout.luau`, 35,863 bytes, adler32 `2364017b`. Result: 560 parts (budget 650), 26 lights (plan 24), 14 closets, 55 markers, 19 originals stored. Doors are in the TEST state (all open).
- **Temporary module** `ServerStorage.M8_BlockoutTmp` holds the same source. **Delete it before any save.** `ServerStorage.M8Originals` must stay: it holds the originals for `REVERT`.
- **File on disk is unchanged** since the start (`b9db07a2…`). Hashes of all 48 place files before the build: `docs/m8_b1/place_hashes_before.txt`.
- **Uncommitted:** `docs/CURRENT_MILESTONE.md`, `docs/INDEX.md`, `docs/M8_B1_*.md`, `docs/m8_b1/`, `docs/screenshots/M8_B1/`, `places/recovery/M8_Blockout.luau`.

## 3. How to work
- **Change the layout** in the file and the module together. File: `python docs/m8_b1/patch_script.py <pairs.json>` (JSON list of `[old, new]`, each found exactly once; prints size and adler32). Module: `_G.patch({ {[[old]], [[new]]} })` through `execute_luau` applies, rebuilds and prints the same two numbers. If `_G.patch` is gone, edit the module with `multi_edit`, clone it, `require` the clone, destroy the clone.
- **Checks:** `docs/m8_b1/route_check.luau`. Run one at a time; pathfinding works in Edit mode.
- **Captures:** blank (dark grey) means that the Studio window is minimised. Restore it without taking focus: `ShowWindow(handle, 4)`.
- Rojo stays disconnected. Skills already used: `fwjelaa-worldbuilding`; Studio best practices were read and add nothing for a disposable blockout.

## 4. Changes from the plan so far (report them to the owner)
| Change | Reason |
|---|---|
| Snowbank lip 19 high, not 9, with cheek walls and an overhang; outer walls 20 high | Two stacked players reach about 12.4 studs, three about 17.6 (calculated) |
| Landing cut 7 wide (z −9 to −2), not 8 | The existing shaft wall already stands at z −2 |
| Seal opening 20 × 20 inside the 24 × 24 shaft | 7-stud walkways around the pit |
| Culvert ramps in covered annexes outside both buildings | Both rooms keep their floor (approved adjustment) |
| Lane's north-south leg at x 56 to 66, not 63 to 73 | Room for the cabin ramp inside the plant hall |
| Residence: back door z 103 to 109.5, cellar stair z 84 to 102 | They overlapped in the diagram |
| Great wall radius 76 | Flue at its focus (approved adjustment) |
| Gatehouse, archive and culvert doors 7.5 or lower (culvert 6.5) | A 9-high monster body cannot enter |
| Generator house 20 high; signals hut without a raised floor | The first check found that the Mourner stand-in could not reach the cabin or the hut, which made them accidental safe rooms |
| 26 lights instead of 24 | Not trimmed; underground has 7 of the 8 planned |

## 5. Results so far
| Check | Result | Evidence |
|---|---|---|
| Script builds; module equals file | Passed | Direct |
| **Player**, all doors open: road to every surface point, landing to every underground point, terrace down the stair | Passed | Simulated (pathfinding, no jumping) |
| **Monster** size, all doors open: every underground point except the archive; stair from the terrace to the landing | Passed | Simulated |
| **Monster**, surface: cannot reach gatehouse, culvert, forecourt, road | Passed | Simulated |
| **Monster**, surface: cabin, hut, relay room | **Failed, then changed; not rerun** | Simulated |
| Door-state columns, choke points, walking times | **Untested.** The runs were stopped: two overlapped and changed the same doors, so any output is invalid | None |

## 6. Next, in order
1. Run `route_check.luau` SETUP, then rerun the monster surface check.
2. **Door columns.** Expected: Exploration and Exploration with both bolts open: road, workroom, stair house and all underground closed. Recognition: only road and stair house closed (the seal is a "rule" door; walking cannot use the ladder). Underground with the terminal off: archive, gallery and stair closed. The second Records door alone would let the corridor in: that is a rule for B2, not geometry. Each escape state: exit reachable, road closed. Broadcast on top of each: hut to road open.
3. **Choke points** must match plan §7: Blackout and Venting only the antechamber (with its checkpoint corridor where the shutter route is used), Lockdown also the tunnel; headworks or terrace to hut none; hut to road the gatehouse.
4. **Snowbank in reverse:** a climb search over all surface tops (up 7.2 alone, 12.4 with one player as a step, also 17.6 for three), from the forecourt and from every roof or prop near it, to the lip, fence or wall tops. Then a real character in Play trying to jump it, and the same with a second body underneath.
5. Floors, gaps and headroom: 4-stud grid over every floor; stair and culvert bends. Two bodies passing on the stair and in the culvert.
6. **Play, one client:** spawn on the road (10 s admission), snowbank drop, a full walk by both returns, ladder up and down. Park the Listener: `ServerStorage.ListenerTest:Invoke("Place", Vector3)`. Vault: `ServerStorage.VaultTest:Invoke("Authorize")`, then `:Invoke("Trigger", { player })` (read in the code, untested; Trigger applies the normal server checks). Then a cloned Listener body on the gallery, tunnel cut, passage, stair and terrace route.
7. **Script safety:** run twice (same counts), `Revert` attribute on the module, compare the Workspace fingerprint (1435 rows, `0cda4880`), then rebuild.
8. Captures: surface and underground overview, yard, piano window, mirrors, horn hall, and the landing and corridor cuts. The "before" captures of the two cuts came out blank; take them during the REVERT step.
9. Docs: [M8_DESIGN](M8_DESIGN.md) (layout, plan §1 answers still labelled provisional or proposal, change log), `places/README.md`, [INDEX](INDEX.md), [CURRENT_MILESTONE](CURRENT_MILESTONE.md), and a short walk guide with one Command Bar line per door state, the Listener and vault lines, and the TEST ladder explained.
10. Delete the temporary module, set the TEST state, check all place hashes, report each check as Passed, Failed or Untested, **ask before saving and before committing, then stop at the gate**.

Command Bar line for a state (replace the name; `Broadcast` goes on top of an escape state):
```
for _,d in workspace.M8Blockout.Doors:GetChildren() do local v=d:GetAttribute("Lockdown") if v then local s=(v=="shut")~=(d:GetAttribute("Invert")==true) d.Transparency=s and 0 or .8 d.CanCollide=s d.CanQuery=s end end
```

## 7. Watch out for
- `ShaftLight` now hangs from a small beam under the seal.
- The spectator camera reads only `Workspace.Facility`, and dropped items need a facility floor: both will misbehave in the new areas until B2. Expected, by reading the docs and code; untested.
- Never claim chase fairness, fear, AI behaviour, latency or multiplayer from B1.
