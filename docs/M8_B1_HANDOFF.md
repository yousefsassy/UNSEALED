# M8-B1 handoff: from the revised plan to construction (#078B)

Start brief for the M8-B1 implementation session. Written 2026-12-23 by the planning session. **Nothing has been built, no place file was opened or changed, nothing was committed.**

## 1. Gate: stop here first
1. **Construction is not approved.** The owner called the revised plan satisfactory and will give the **final approval and two additional clarifications** in the new session. Being started from a card is not that approval.
2. Read the documents below, then tell the owner in a few lines that you are ready, name anything unclear, and **wait** for both clarifications and the approval.
3. Record the clarifications in [M8_B1_PLAN_078B](M8_B1_PLAN_078B.md) (they win over it) before building.

| Gate | Needs the owner |
|---|---|
| Start construction | Yes, with the two clarifications |
| Save `UNSEALED_M8_WORKING.rbxl` | Yes, separately |
| Commit (including these handoff files) | Yes, separately |
| Three or more Studio clients | Yes |
| Push, publish, upload, cloud save, gameplay code, final art, narrative canon | Not authorised |
| End of B1 | Owner walks the chapter end to end; then stop |

## 2. Read in this order
1. `CLAUDE.md`, [CURRENT_MILESTONE](CURRENT_MILESTONE.md), [INDEX](INDEX.md).
2. This file.
3. **[M8_B1_PLAN_078B](M8_B1_PLAN_078B.md): the full revised plan.** Layout tables, residence, routes, door table, cuts, markers, validation.
4. Diagrams, to scale, north up: [surface](m8_b1/surface.svg), [residence](m8_b1/residence.svg), [underground](m8_b1/underground.svg).
5. [Owner brief #078B](m8_b1/OWNER_BRIEF_078B.md): the requirements behind the plan, verbatim. Check the result against it.
6. [M8_DESIGN](M8_DESIGN.md) §3 to §7.5 and [ROADMAP](ROADMAP.md) "M8".
7. Skill `fwjelaa-worldbuilding` only, then the Studio MCP's own skills and `get_best_practices`.

If a diagram and a table disagree, the plan's tables win. Report it.

## 3. Decision status
**Required by the owner:** six surface places; expanded gallery; archive; culvert, lane and landing passage; stair instead of a ladder in the shaft; gate shut until the broadcast; workroom sealed until she opens it; two exits per room is not a rule; markers; reserved space for bunkhouse and pump plant; no zone isolation by hearing radius.

**Provisional (mine, expected to change after the walk):** all dimensions, Y −36 surface, 72-stud stair, raised mirrors terrace, one-way drop at arrival, player-only culvert, exit-only second archive door, residence room plan, 650 parts, 24 lights.

**Proposed answers to contradictions in M8_DESIGN** (plan §1; not yet in that file):
- The flue opens in all three states and is never walkable; the maintenance stair opens only in Venting.
- The surface release unlocks the seal for good, so the lift can return. **[PROPOSAL], owner decides by B2.**
- The antechamber is unavoidable in every escape state and stays a choke point.
- §6.5 "every room has two ways out" is replaced by the owner's point 11.

Edit `M8_DESIGN.md` only after construction is approved, with a change-log row.

## 4. Technical findings (verified unless marked)
- **State:** HEAD contains `00ad438`. `UNSEALED_M8_WORKING.rbxl` (writable) and `UNSEALED_M8_BEFORE.rbxl` (read-only) both hash to `b9db07a2…`, rechecked after this handoff was written.
- **Axes:** −Z is north (vault), +Z is south (lift, road). Existing floor top is Y −100. Walk 12, crouch 6, sprint 20 studs/s.
- **Existing facility:** 1,433 instances, 1,055 parts, 31 lights. All six rooms are closed boxes; every new connection needs a cut.
- **Cut targets (centre; size):** `ShaftCap` (0, −39, 12; 28×2×28). `WallWestLanding` (−13, −93, −7; 2×14×14). Tunnel `WallWest` (−62, −94.5, −127; 2×11×38). `RecessWallEast` (23, −95, −84; 2×10×6). `CorridorWallEast` (7, −94, −42; 2×12×52). `Baseplate` spans Y −16 to 0.
- **Dressing at the cuts:**
  - Landing: `Art076` `Band`, `BandLine` and `contact_strip` run the whole wall. `EquipmentCase` ends at z −9.5, half a stud from the opening.
  - Tunnel: rib piers at z −136 and −128 leave 6.4 clear; `SteamMain` bottom is at about Y −90.25; one `leak_joint`, `rust_run`, `damp_base` and `floor_spot` fall in the bay.
  - Recess: `RecessPipe` crosses it; `RecessGrate` is on the floor.
  - Corridor: `sign_freight_elevator`, one `arrow`, `contact_strip`, `Band` and `BandLine`; piers at z −44 and −52.
- **Lift shaft:** `ShaftLight` hangs at Y −40 at the centre and will float once the cap goes. `Crosshead` at (0, −83, 12) and `TopBeam` at z 12 and 21.6 cross the car. A 2×2 test ladder at about x −7, z 19 clears them (by position, Untested).
- **Keep out of `Workspace.Facility.Rooms`:** the Listener's room list and the camera occluder mirror read `Facility`. New geometry goes in `Workspace.M8Blockout`.
- **Spawning:** the round service loads characters through the engine's spawn choice, so exactly one `SpawnLocation` may be enabled. The first spawn comes after a 10 s admission window.
- **In Play, the Listener is live** and can kill the walker underground. Park him with `ServerStorage.ListenerTest:Invoke("Place", Vector3)`; a round reset respawns him. `VaultTest` and `RoundTest` hooks also exist (Studio only). Climbing or dropping the test shaft may count as a loud landing (Untested).
- **Lighting:** midnight, Brightness 0, ambient about 0.3, exposure 0.35. The surface should be readable with a few lamps (Untested).
- **Budgets:** 650 parts and 24 shadowless lights are provisional. Underground would reach 39 lights against 32, for B1 readability only.
- **PC:** no pagefile. One Studio is fine; two clients cost about 7.4 GB.

## 5. Paper check (simulated, passed on these coordinates)
`docs/m8_b1/paper_check.py`, run with Blender's bundled Python, reads the place file only. Rerun it if coordinates change.

| Question | Result |
|---|---|
| New rooms against existing shells | No overlap |
| Closed during surface exploration | Road, workroom and everything underground |
| Closed after descent, before the terminal | Archive, all gallery rooms, stair, vault, surface |
| Road reachable before the broadcast, any state | No |
| Unavoidable, vault to exit | Blackout and Venting: antechamber. Lockdown: antechamber and tunnel |
| Unavoidable, headworks or mirrors to hut | None |
| Unavoidable, hut to road | Gatehouse |

It knows nothing about walls, navigation, drops or moving monsters. It does not cover the residence interior. All real navigation is **Untested**.

## 6. Build order and script
1. Confirm hashes, then open **only** `UNSEALED_M8_WORKING.rbxl` and confirm it with `list_roblox_studios`. The owner's Studio was on its start page; do not close it. Record hashes of all place files first.
2. Capture two or three existing views for comparison.
3. Write `places/recovery/M8_Blockout.luau`: guard for the right place; store untouched originals on first run; every run restores them, then rebuilds; `REVERT` restores everything.
4. Underground and cuts, then surface, then doors, markers, signs and lights.
5. Validate with plan §12. A failed route changes the layout and is reported.
6. Two overview captures plus the key views (yard, piano window, mirrors, horn hall).

- Gate parts carry one attribute per column of the plan's door table, so one Command Bar line sets a state. No scripts in the place.
- Keep Rojo disconnected. The scripts in the file already equal the repo (`2730:11768ad2`).
- Keep the TEST override (all open) and the TEST ladder clearly labelled as tests.

## 7. Validation and done
- Requirements: plan §12 and [ROADMAP](ROADMAP.md) B1 row. Report each as Passed, Failed or Untested with its evidence type.
- Validate player, Listener and Mourner permissions separately. Do not demand monster paths through safe rooms, culvert or stair.
- Never claim chase fairness, fear, AI behaviour, latency or multiplayer from B1.
- **Done:** the owner can walk arrival to escape by both returns; results are reported; `CURRENT_MILESTONE`, `M8_DESIGN` and `places/README` are updated; a short walk guide exists. Then ask about saving and committing, and stop at the gate.

## 8. Open questions
- The owner's two clarifications (unknown to the planning session).
- The seal rule (by B2), and the Mourner's body size (she uses the Listener's 2.5 × 9 as a stand-in).
- Questions only the walk or later playtests can answer: plan §14.
