# M7-P3 PowerRoom artistic finishing and composition study (#073, 2026-12-19): APPROVED AS BUILT

The materials now hold up; the room around them doesn't yet. Two material corrections are made. Seven composition groups were mocked up (§4) and then, with the planning director's approval, **built for production and saved in M7_WORKING: see §8**. Sections 4 to 6 describe the mockup study and are kept as history.

**Boards** (`docs/screenshots/M7_P3_composition_073/`, sources in `raw/`): `BOARD_073_materials.png`, `BOARD_073_composition.png`, `BOARD_073_flashlight.png`.
**To walk the mockup:** open `places/UNSEALED_M7_P3_COMPOSITION_EXPERIMENT.rbxl` (read-only, disposable) and press Play. Rebuild or remove it with `places/recovery/M7_PowerRoomComposition_Mockup.luau` (`REVERT = true` removes it).

## 1. Material corrections
| Part | Before | After | Why |
|---|---|---|---|
| `Props.PassagePipe` | built-in CorrodedMetal, `4E3E32`, bright orange | `UNS_L7_ServicePipe`, `6E675E`: worn service steel, slightly warm | L6 dark rust was tried first: it turned almost black at Level 8 and the pipe vanished |
| `Props.ValveWheel` | built-in Metal, `781E1A`, flat alarm red | `UNS_L7_PaintedSteel`, `6A3A32`: oxide red, non-metallic | Keeps the red accent without competing with the red task lamps |

Both variants recombine textures that are already uploaded: no new asset, no new texture. `Material`, size, position and collision are unchanged. They are rows in `mat_roblox_patch.py`, which generates `M7_PowerRoomMaterials_Patch.luau` (v3: 9 variants, 79 parts; `REVERT` covers them).
**Limit:** the valve wheel is a solid disc, so paint alone cannot make it read as a valve (group 7).

## 2. Audit
| Check | Result |
|---|---|
| Floating elements | One real case: the valve wheel, 0.7 studs off the wall and connected to nothing. Two lamps show 0.07 gaps, not visible |
| Dead ends | The Ø1 water pipe has a wall flange at its W end only; the passage pipe has none; the main tray stops at the E wall |
| Texture repetition | The band's pale chips repeat every 8 studs, visible on the long E wall. Roblox's Organic tiling was tried and **rejected**: it smears the chips into blotches. Pilasters and the new wall furniture break it up better |
| UV seams | None found in the views captured. Wall panels restart their pattern at each wall part (doorway edges); the door frames cover this |
| Wall-to-floor junction | Weak: the painted band meets the floor with no skirting |
| Grounding | T1 and T2 sit well on their skids. Cabinets and walls lack contact shadow, a lighting matter (#074) |
| Floor readability | Readable at Level 8 and 21 near the lamps; nothing on the floor tells the player where to stand |
| Material assignment | Consistent. Still on built-in materials: lamp and fluorescent housings, tray cables, bushings, breaker plate and surround, switchgear lamp rod. Acceptable at play distance |

## 3. Critique of the room
**Works:** the junction box is the clear focus in its amber pool, the cold tube balances it, the hero equipment is convincing, and the floor is open for play.
**Weak, in order of importance:**
1. **Nothing is wired up.** The transformers' bushings end in air. In a substation that is the first thing that looks wrong.
2. **The shell is a box.** Corbels sit on top of every pilaster and carry nothing; the ceiling is one flat black plane.
3. **The doorways are holes.** No frame, no threshold, so there is no foreground between passage and room.
4. **The E half is empty.** Looking back from the junction box there is one transformer and a bare 17-stud wall.
5. **No trace of people.** "Sealed mid-shift" is not told anywhere in the room.

**Principles taken from the references** (not their assets or layouts): dense services above a clear floor; a dark line where paint meets concrete; framed openings; one story spot with few objects, each with a reason; cables that visibly arrive at equipment (the UNSEALED concept image).

## 4. Composition proposal (mockup, in order of value)
| Pri. | Group | What it does | Built from | Parts |
|---|---|---|---|---|
| 1 | **4. Transformer feeds** | T1's bushings are cabled to a new branch of the south tray. T2's new tray run stops one length short: three taped-off cables hang over its bare bushings and the next tray length leans on the wall. One object group tells the whole interrupted job | tray, hanger meshes; cylinders | 58 |
| 2 | **1. Ceiling beams** | Two main beams and four secondaries land on the existing corbels: structure, rhythm, depth | primitives, L1 | 6 |
| 3 | **3. Door frames** | Painted steel linings and thresholds at both doorways; foreground frame from the passage | primitives, PaintedSteel | 14 |
| 4 | **2. Wall base** | Skirting and the thin dark line above the band | primitives, L4 | 12 |
| 5 | **7. Pipe ends and valve** | Flanges where pipes meet walls; the wheel gets a riser, body, stem and spokes | flange mesh, primitives | 30 |
| 6 | **5. Keep-clear marking** | Worn yellow floor lines only at JB-2 and the main breaker: leads the eye to both objectives | primitives | 8 |
| 7 | **6. E wall board** | A small lighting distribution board with two conduits, using the existing warning plate | primitives, warning mesh | 5 |

**Recommendation:** approve 1 to 5 as a set; 6 and 7 are optional. Weakest item as mocked: the leaning tray length can be mistaken for a short ladder; laying it with its cables on, or on the floor along the wall, would read better.

## 5. New assets worth making (each needs approval; no new texture)
| Asset | Why a primitive isn't enough | Est. tris |
|---|---|---|
| Valve wheel and body | Replaces about 25 mockup parts; seen up close in the passage | ≤ 500 |
| Transformer feed cables (T1 set, T2 taped set) | Replaces 51 cylinders; smooth curves at the room's main silhouette | ≤ 900 each |
| Lockout tag and padlock for the breaker or T2 | Says "maintenance" without clutter. Needs one new region in the L8 atlas (a re-upload) and owner wording: optional | ≤ 150 |

Not proposed: toolboxes, barrels, debris, signs, desks, extra cabinets, a second switchgear bake.

## 6. Checks
| Check | Result | Evidence |
|---|---|---|
| Baseline: M7_WORKING hash, 63 scripts `2648:0a806faf` = repo | Passed | file hash; Studio read-back |
| Only intended items changed, against the open M7_WORKING | Passed | 8 services fingerprinted, 0 differences outside the 2 parts, 2 variants and the mockup folder (Workspace `746:7014e99e`, Lighting `7:450d9fb7`) |
| Mockup: filed script rebuilds the tuned state | Passed | 133 parts, 0 differences |
| Mockup: no colliders, queries, touch or lights | Passed | property check on all 133 |
| Play boot with corrections and mockup (solo) | Passed | no new console errors (the `203785492` content warnings also appear in the M7_WORKING playtest) |
| Geometry cost of the mockup, Play, Level 8 | 21,498 to 24,806 tris, 45 to 49 draws (widest view); 24,382 to 31,326 and 45 to 52 (from JB-2) | SceneAnalysisService |
| Texture memory, mockup on and off | no change (98.26 MB, same session; absolute value is cached and not comparable with #072D) | Stats |
| Frame time | **Not measured**: the window was unfocused and throttled to 5.5 FPS | |
| Full v3 patch run in Studio | **Not run**: its two new rows were applied directly; the rest is byte-identical to v2 | diff |
| Gameplay, Listener, 2-player, specs | **Not rerun**: no source, collision or prompt change | |

**For approval, not hidden:** the 0.196-stud camera-safe depth ([M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §14.5) is exceeded by the leaning tray (about 0.6), the valve riser and wheel (0.43; the wheel about 0.9, as today), the board's conduits (0.31) and the hanging cables. A camera could pass through them. The final version must move them, thin them, or get a collider decision.

## 7. Recommendations for #074 (lighting)
1. **Ceiling first.** At Level 21 the beams and trays fall into black; at Level 8 they read. A weak upward bounce at the fluorescent would pay for the whole ceiling proposal. Judge it with the beams in place.
2. **Contact shadow** under cabinets and transformers and along the skirting.
3. **T2 corner** needs a faint motivated reason to look there; without the flashlight the story is nearly invisible at Level 21.
4. **Decide beam shadows.** The mockup casts none, to keep #073 neutral. Beams that cast could improve the lamps or cost a shadow pass.
5. **Steel specular:** galvanised pipes still read evenly grey at Level 8 and much better at Level 21.
6. **Flashlight on low graphics** is still the open engine limitation (0.58 luma at Level 8, 30.14 at 21).
7. **The tunnel beyond the N doorway** renders lit in some Level 8 captures and dark in others from the same camera. Cause not investigated; check it before any Level 8 A/B.

## 8. Production composition (2026-12-19): approved as built
**Approved 2026-12-19.** Final PowerRoom artistic acceptance is pending #074. Open items and next steps: [M7_P3_HANDOFF_074](M7_P3_HANDOFF_074.md).

**Boards** (`docs/screenshots/M7_P3_composition_073/final/`): `BOARD_before_after_L08.jpg`, `BOARD_after_matrix.jpg` (Level 8 and 21, flashlight off and on), `blender/SHEET_new_meshes.png`; sources in `raw/`.
**Built by** `places/recovery/M7_PowerRoomComposition_Patch.luau` (`REVERT = true` removes it) into `PowerRoom.Composition`: 81 parts (mockup 133), 7 groups, all anchored, with no collision, query, touch or shadow. Existing textures only.

**Changed from the mockup, for camera safety**
- **Valve:** from head height, 0.9 off the wall, to in line on the overhead passage pipe, with a thin riser against the wall. The old disc `Props.ValveWheel` is hidden, not deleted.
- **T2:** cables sling over an installed, empty hanger and end taped above the bare bushings. The missing tray length lies on its edge against T2's radiator, inside T2's collider footprint, so it can't read as a ladder to climb.
- **Wall pieces** (board, conduits, riser) are at most 0.19 deep. Floor lines are broken into worn dashes.

**New meshes** (private; IDs in `assets/blender/kit/roblox_asset_manifest.json`; builder `assets/blender/scripts/comp_build.py`): valve 804 tris, T1 feeds 936, T2 feeds 1,080. All are over the §5 estimates (500 and 900 each).

| Check | Result | Evidence |
|---|---|---|
| Mesh gate, UV density, FBX re-import, imported sizes | Passed | headless Blender, Studio read-back |
| Solo Play boot | Passed | only the known `203785492` warnings |
| First-person walk of the room, N doorway and passage | Passed | real character, scripted route, unfocused window |
| JB-2 and main breaker | Passed: both prompts show from the approach; puzzle solved, breaker held, power restored | real engine, scripted input. Two waypoints between them timed out; no collider is there and the breaker was reached. Cause not found |
| Listener traversal | Passed: passage to the W side, T2 and the N doorway in 5.1, 2.1 and 1.5 s | hook-driven noise, real pathfinding |
| Spectator camera, standing player | Passed: 45,000 poses, real sphere casts, no near-plane contact; closest 0.05 (riser, board conduit), valve 0.30, T2 cables 0.36 | simulated on a solo client; box bounds, and boxes standing in for the cables and valve |
| Spectator camera, jumping player | **Known limit:** can touch the valve, flanges and other ceiling-level pieces for a moment | offline replay |
| Frame time, 5 views, Level 8 and 21 | 16.67 ms with and without the composition | focused, 1475×764, one sample each |
| Render CPU | 2.17–2.51 ms (L8), 2.68–2.95 ms (L21) | #072: 2.65–2.81 |
| Render GPU | 1.50–1.74 ms (L8), 2.00–4.01 ms (L21). Level 21 is above #072 (2.92–2.97), but so is the same session without the composition (up to 3.33). Two views rose by 0.8 and 1.0 ms with it, the other three by 0 or less | single samples, noisy |
| Tris and draws | widest view 21,498 → 24,650 and 45 → 51; looking back 14,730 → 19,578 and 43 → 51 (L8) | SceneAnalysisService |
| Texture memory | No new texture asset. 98.0 MB either way, but hiding parts does not unload textures, so that comparison proves little | Stats |
| Rollback | Passed. The first fingerprint comparison did not match; compared with the original file, the only difference is the computed `TextBounds` of text labels, which the patch never touches | per-class property comparison |
| M7_WORKING reopened from disk | Passed: 81 parts, 9 variants, 63 scripts `2648:0a806faf` | Studio read-back |
| Powered-room captures; real 2-player spectator view; unit specs; human play | **Not done** (the powered captures were lost to a script error; no source changed) | |

**Critique**
- **Better:** T1 is now visibly connected; the beams give the ceiling structure; the frames and dark band line finish the walls; the passage valve is a real object instead of a red disc.
- **Weak:** T2's story depends on light it doesn't have. At Level 21 without the flashlight it is close to invisible, and the taped ends are small even when lit.
- **Weak:** the valve sits high and dark, so the passage lost its one clear red accent.
- **Weak:** the floor dashes barely register, and the E-wall board is filler.
- Ceiling, T2 and valve are lighting problems: #074, §7 items 1 to 3.
