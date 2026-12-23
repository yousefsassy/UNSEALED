# #076A handoff: composition mockup in progress (2026-12-22, session 1)

**Closed in session 2:** section 7 is done and revision 3 replaced revision 2. Current state: [M7_P3_PROPOSAL_076](M7_P3_PROPOSAL_076.md). The text below is history.

One line: both rooms are measured, a reversible mockup of both is built and saved in an isolated place, and its second revision has **not been looked at yet**. Phase A is **not finished**: matched BEFORE/mockup boards, checks and the proposal are still to do. Owner brief: #076A (Phase A only, stop at the composition approval gate). Room facts and protected items: [M7_P3_HANDOFF_076](M7_P3_HANDOFF_076.md).

## 1. State
| Item | Value |
|---|---|
| M7_WORKING | untouched, `65b8f88fb3dff756ac35e924cb901a0e7f49411ca140f9783d6507e41216158a`, 65 scripts `2730:11768ad2` (checked) |
| BEFORE | `places/UNSEALED_M7_P3_LIFTSA076_BEFORE.rbxl`, read-only, same bytes as M7_WORKING |
| Mockup place | `places/UNSEALED_M7_P3_LIFTSA076_EXPERIMENT.rbxl`, 537,656 B, `45db54ba4591bcb632cdbe6bb4b2306e4847bf7893296db1f4261341ce2bfacd`; mockup revision 2 built in Edit, two test modules in ReplicatedStorage. Never promote it |
| Git | `main` at `0cd8f51`; the files below are new and **uncommitted** (no commit authorised) |

New files: `places/recovery/M7_076_Mockup.luau` (build / revert / show), `M7_076_Harness.luau` (cameras), `M7_076_shots.ps1` (grabber), `M7_076_rojo.project.json`; `docs/screenshots/M7_P3_liftsa_076/` (two WIP sheets of **revision 1**, `shotlist_boards.txt`).

## 2. Measured (BEFORE place, live)
- **Facility:** 895 parts, 1,205 instances, 31 lights, 7 shadow casters. This confirms the brief's split: 895 + 165 + 120 + 20 = 1,200.
- **Freight Elevator:** 84 parts, 103 instances, 5 lights (1 shadow). Landing 24 x 14 studs, 14 high; shaft 24 x 24, 60 high; cage 19.2 square; gate 11.8 clear between posts; doorway 10 x 10.
- **Security Antechamber:** 53 parts, 72 instances, 5 lights (1 shadow). Passage 10 x 20, 12 high; room 36 x 28, 14 high; tunnel door 8 x 10; vault arch 12 clear.
- **Code-driven here:** only `FreightElevator.Lights` (RoundController tints every Light and every **Neon** part under it). No code reads the antechamber lights or the terminal's Screen and Lamp.

## 3. Finding: the spawn is not blocked
- The #066 capture `FE_01_blockedByPost` was taken from about z 23, behind the south post (21.6), outside the cage. This is inferred from the post's size in the image; no player can stand there.
- A player spawns at a random point of the 12 x 12 pad, camera 15 degrees down (one real spawn read: x 4.89, z 11.46). From a 5 x 5 grid over the pad, rays to the corridor opening were 100 % clear of colliders. Gate folds and braces have CanQuery off, so the rays do not count them; the captures show the opening clear.
- The real spawn problem was darkness and an empty floor filling the downward view. No marker or collider needs to change.

## 4. Mockup revision 2 (as saved)
Net parts: lift **+86** (target about 75), antechamber **+73** (about 90), total **159 of 165**. Facility 1,054 parts, 1,431 instances, 31 lights, 7 shadows. No light added: the spare one is still unspent.

**Freight Elevator**
- Shaft: four steel rings every 9 studs, guide rails, counterweight, upper landing door, hoist ropes, dark pit beside the car. Steam main and cable tray enter from the shaft and join the #075B corridor runs, so steam and power visibly arrive with the lift.
- Car: H-section columns over the hidden square posts, mesh panels, crosshead, gate header with FREIGHT LIFT B-2, folded gate. The four chains hung from nothing; they now sit on the car's corner columns.
- Control station over the LiftControlBox collider, lever kept, INSPECTION RECORD (blank) on the column beside it. Crates and a relay cabinet on the EquipmentCase colliders. Stripes beyond the gate opening hidden, the rest dulled.
- Lights: ShaftLight 0.6 to 3, angle 70 to 110. CageLamp moved from the east post to a bracket over the lever, 0.9 to 1.8, range 14 to 17. **New lenses live in `Lights.Art076`, otherwise they would not turn amber on departure.**

**Security Antechamber**
- Datum band, steam main from the tunnel to the vault wall, ceiling tray along the axis, conduit to the terminal, shutter housing and curtain, SECURITY ANTECHAMBER plate, two faded lane lines to the vault.
- Five lockers, one forced open with its door folded flat on the next; booth frame and ledge; desk with blank SHIFT LOG (TIME / ID / INITIALS), pencil, mug; terminal console with bezel and keys around the original Screen, Lamp and prompt.
- Lights: RoomTube centred on the room (z -132 to -136.5), 1.5 to 3, range 36, angle 170. CheckpointTube moved out of the shutter roll (z -110 to -105), 1 to 2, range 24, angle 160. CRTGlow 0.6 to 0.35, range 7 to 5 (green had spread over the wall). TerminalLamp 1.6 to 2.4.

## 5. What revision 1 showed, and what revision 2 must prove
Revision 1 was seen in Play at Level 21, flashlight off (WIP sheets). Good: spawn view, shaft depth, lift portal seen from the corridor, vault axis, terminal.

| Weak in revision 1 | Changed in revision 2, **unseen** |
|---|---|
| Control station a black silhouette | Lamp moved to the operator's side |
| Checkpoint plate invisible | Tube moved in front of the shutter |
| Antechamber floor lit, walls dark | Wider tube angle |
| Lockers flat | Door shadow gap, deeper louvres |
| Axis could be stronger | Lane lines |

Still open, not changed: red patch with a sharp edge on the landing ceiling (check whether the BEFORE place has it too); gate plate dim from the corridor; landing's east wall and controller cabinet dark; `ST` tunnel join and corridor join not checked from the other side.

## 6. Not done
- **No BEFORE captures of this session, no Level 8, no flashlight captures, no matched boards.**
- No camera-depth check, prompt sight check, navigation walk, departure amber test, draw calls, performance or texture memory. No proposal document.
- The mockup uses CSG unions as stand-ins for new meshes. `selene` was not run; `stylua --check` fails on the two test scripts (formatting only).

## 7. Continue here
1. Check free commit memory (6 GB floor; 17 GB was free with one Studio open). Open the EXPERIMENT place in a **second** Studio; leave the owner's M7_WORKING Studio alone.
2. Start Play. On the Client: `_G.H = require(game.ReplicatedStorage.M076_Harness)`. On the Server, park the Listener: `ServerStorage.ListenerTest:Invoke("Place", Vector3.new(16,-99.5,-172))`; it may show on the vault axis, so check `SA_axis`.
3. Capture `shotlist_boards.txt` (60 shots, about 100 s: 12 views, base and mock, Levels 21 and 8, plus 8 flashlight shots). On the Client set `t0 = now + 12000` ms and `task.spawn(_G.H.run, t0, shots, 1700)`, return t0, then run `M7_076_shots.ps1 -Set -Out -T0 -ProcId`. Lines 1 and 2 of each level are warm-up shots.
4. Judge revision 2 against section 5 and fix it. To edit: `rojo serve places/recovery/M7_076_rojo.project.json --port 34999` from the repo root, set the plugin's port box to 34999 in the experiment Studio only, check that the diff lists just the two modules, accept; then in Edit `require(ReplicatedStorage.M076_Mockup:Clone()).build()`. Disconnect before saving. Studio blocks HTTP to localhost.
5. Checks: visible art deeper than 0.19 studs from a collider below y -88 (ARCHITECTURE §7; the mesh panels close gaps the spectator camera used to pass through), LiftLever and terminal prompt sight lines, `RoundTest` lever then amber on the new lenses, draw calls at `FE_01` and `SA_axis`.
6. Write `docs/M7_P3_PROPOSAL_076.md` (model: [M7_P3_PROPOSAL_075B](M7_P3_PROPOSAL_075B.md)) with the boards, asset list, estimates and the decisions below. **Stop for the owner's composition approval.**

## 8. Decisions the proposal must put to the owner
1. Moving three existing lamps (CageLamp, RoomTube, CheckpointTube): not code-driven by position, but it is a change of approved #067 lighting.
2. Lift at +86 parts against about 75, inside the combined 165.
3. New meshes instead of the unions. Candidates: car column, mesh panel, control station, locker and open locker, terminal console, crate, relay cabinet, booth frame, folded gate. No new texture is needed so far except small GUI crops for the signs and papers (target 6 MB, not measured).
4. The terminal's idle screen shows the approved words SECURITY ANTECHAMBER: acceptable as screen text?
