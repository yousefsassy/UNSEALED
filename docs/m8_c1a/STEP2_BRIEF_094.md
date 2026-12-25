# C1a Step 2, first part: working brief for S2.0 and S2.1 (#094)

**Start here in the fresh session.** Authority: #094 (below), then this brief, then Part 1 of the [plan](../M8_C1A2_PLAN_093.md), then its Part 2.

## 1. What is authorised
- **S2.0 and S2.1, then stop at Pause 1** with a verified playable candidate, instructions for the owner's playtest and an honest list of limits. **Never go on into S2.2 by yourself.** S2.2 to S2.6 are approved as a plan and depend on what Pause 1 shows.
- **Not authorised:** any private audio upload (ask separately, once the recording and its requirements are ready), C1b, C2, final art, final animation, final melody, push, publish, cloud save, three or more clients. No further planning round.
- **State of the evidence:** the human horror test is **not passed**. Solution 5 (perches) and Between the Coats are **provisional**.

## 2. The owner's safeguards (#094) and how each is met
| # | Safeguard | How, and where it is checked |
|---|---|---|
| 1 | The two-, three- and four-note performances stay coherent across every permitted clue layout, and every clue has one unambiguous solution | Rules in section 3. Spec over **all** layouts in S2.1 (performances) and S2.2 (clue pictures) |
| 2 | The two-hammer box creates investigation, not repeated travel | S2.2. One look at the piano shows both signs (`clueGaps` puts the picture into the shared journal), so whoever has looked needs one trip. **Known weak point:** whoever starts in the cellar sees both feet on the ticket but no lengths, and three of the five hammers are round. Settle it there, cheapest first: the ticket also sketches where the hammers hit. Count the trips in the Pause 2 log |
| 3 | A blow already committed keeps its normal hit-or-miss result when recognition begins | S2.1. Committed = her last cue has gone out: `Windup` in the open, `Final` in a closet. Spec one tick before, on and after it, open and closet; then simulated |
| 4 | Recognition during a hunt is an explicit exception in the priority contract | Section 4. **Recognition is the only scene that may start during a hunt or at a closet.** Every other scene waits for none and starts during none |
| 5 | Camera-dependent light verified through the lift, the stairs and the spectator camera | S2.0: ride down and up, both ways through the maintenance stair, and a dead player watching somebody on the other level. Read `Lighting` on the client at fixed heights, then look at pictures |
| 6 | Puzzle interfaces can be left at once; the real break-in sight lines and times are measured in Studio when that checkpoint is reached | S2.1: any movement key, E or walking away leaves the keys in the same frame, without waiting for the server. Break-in: S2.3 |
| 7 | The ordinary night hum stays distinct from the duet motif | Hum: no tune, caption "[humming]", means only that she hunts nobody. Motif: the piano's own pitches, only at the window, at the piano and in recognition, caption draws the marks |

**Gate for Pause 1:** a temporary hum, motif, piano tone and line hiss that the owner has listened to and accepted. **Gate for S2.3:** the two-client regression A1 has passed ([CURRENT_MILESTONE](../CURRENT_MILESTONE.md)).

## 3. The performances and the layouts
Placeholder tune: **his call 5-3-6-2, her answer 2-4-7-5.** The final melody is the owner's and still open; nothing may depend on these digits outside `Config/Melody` and `Config/Clues`.

- The **last** note is missing in every run, plus one of the first three. Twelve layouts: which other note (3) × the middle note in the photograph or in the songbook (2) × the last note in one of the two places left (2). The third place confirms a note the score shows. The inscription never holds the middle note, so that one is always found inside the house.

| Missing | Two notes: she hums | Three: she plays in the break-in | Four: the duet |
|---|---|---|---|
| 1 and 4 | a breath, 4, 7, breaks off | 2-4-7, breaks off | 2-4-7-5 |
| 2 and 4 | 2, a breath, 7, breaks off | 2-4-7, breaks off | 2-4-7-5 |
| 3 and 4 | 2, 4, a breath, breaks off | 2-4-7, breaks off | 2-4-7-5 |

- She leaves the missing place **empty in time** instead of closing up, so what she hums always matches the score. The caption draws four places. **She never plays the last note.**
- **Photograph:** solvable only if his note and hers differ in that place. True for all four today; a spec must hold it when the melody changes.
- **Songbook:** exactly one page has his complete call on the left, and only that page is right. The other places missing on the score are stained on every page. Her line per page (oldest, right, alone, alone, newest), by the place it holds: 1: 7,**2**,3,3,6 · 2: 1,**4**,6,6,8 · 3: 4,**7**,8,8,2 · 4: 8,**5**,6,6,1. His side on the oldest page: 5-3-1-2.
- **Checked on paper by a script (2026-12-25):** 12 layouts and all hammer pairings, no second solution. Not yet as a spec.

## 4. Contracts for S2.1
**Priority, highest first:** new expedition → a committed blow → **recognition (may interrupt a hunt, a search or a closet)** → hunt and closet → breakable scene (never starts during a hunt) → investigating → errands.

| Thing | Rule |
|---|---|
| Call | Sent from the hut. Waits until a complete answer or a new expedition, nothing else ends it. Repeat sends only while no call waits |
| Her response | Hears the call, walks to window 1, faces the gate, hums, waits 25 to 30 s with the beats of plan Part 1 section 3, gives up. The call goes on waiting |
| A right answer | Counts wherever she is. Sets `duet` once per expedition, so recognition can never repeat |
| Recognition | Runs behind a committed blow (1.2 s, at most 2.6 s). She sees and collects nothing during it. Each step has a time limit, the whole scene ends after 90 s at most, then 4 s before she notices anybody |
| Workroom | `duet` is recorded first. The door is held only while recognition runs; it opens by her hand, when the scene ends for any reason, or after 60 s. Without her it is never held. A door opened by the time limit is a failed test |
| Piano | One operator with a session number; death, disconnect, distance or a new expedition frees it at once; half an answer is dropped; old key presses are refused. Server decides, one small remote validated like `ElectricalTask` |
| Reset | Every service puts back its own things. Tested in the middle of the wait at the window and in the middle of recognition |

No framework: one new state `Scene` in `MournerBrain`, an ordered list of *walk, look, wait, hand*, each with a time limit.

## 5. S2.0, in this order
1. **Two-client regression A1, if it is still open and at least 13 GB are free** (section 7). Otherwise go on; it blocks S2.3, not this.
2. **Sound candidates to the owner, early:** the short list in plan Part 1 section 6, played by the owner in Studio or the Creator Store. Look for better piano, hiss and hum first; only the licensed partner libraries. Recommended for hum and motif: a real voice recorded by the owner. Building goes on while the owner decides.
3. New `places/recovery/M8_C1A2_Patch.luau` (revertible, may run twice, like `M8_Perch_Patch.luau`): glass in both parlour windows; dining table turned into the north-east corner (x −63 to −57, z 77.5 to 85.5) with its chair and lamp switch. `M8_Blockout`, `M8_B2_Patch`, `M8_C1A_Patch` and `M8_Perch_Patch` stay **unedited**.
4. The dark night per player, from the height of their camera: a small client controller. Above ground step 2 of the test (`Ambient` 18,20,25, exposure 0.1); underground the values that are in the place, **read and never written back into the place**. Blend inside the lift shaft and the stair (`Zones.Underground`, limit `SurfaceY`). `NightTestService` stops writing light.
5. **Done when:** underground light unchanged (numbers and picture), safeguard 5 passed, no loop at the windows and round the table (`PursuitRun`), all routes through both rooms free, specs green, verified save, local commit.

## 6. S2.1: the duet, whole but ugly
- **Content:** call and repeat, receiver with four lamps, line hiss and the relay that drops at a wrong answer; her wait at window 1; the eight keys with a free view; right answer; recognition; the workroom door; the priority contract.
- **Still stand-ins:** hammers and the three clue places (S2.2). The duet's stand-in and its `ASKS` entry in `StandInService` go. The marks must be findable **in the game** at Pause 1, so the clue stand-ins show their mark and place as text and the score shows its layout.
- **A wrong answer in S2.1** drops the relay, ends the call and lets her come and see who plays, by her ordinary rules. The break-in is S2.3.
- **Files:** `MournerBrain`, `MournerService`, `HouseService`, `SiteService`, `StandInService`, `RoundService` (reset order), `Config/Chapter`, `Config/Mourner`, both bootstraps. New: `Duet` + spec, `PianoService`, `PianoController`, `Config/Melody`, `Config/Clues`.
- **Done when:** from the call to the open door alone, with her far away, at the window, hunting, and at a closet; recognition stopped by death, disconnect, new expedition and a blocked way; repeat left alone for five minutes does not hold her at the window; the whole chapter once with her on and once off; specs green; two clients if memory allows, otherwise named as open.
- **Pause 1:** read-only `UNSEALED_M8_C1A2_PAUSE1.rbxl` and a guide of about 15 minutes. Questions: does recognition move you, is the wait at the keys tense, do hum and motif tell you two different things?

## 7. Traps found so far
- `Chapter.Column` returns "Recognition" as soon as `duet` is set, which opens `WorkroomMain` at once: the hold belongs in `SiteService`.
- `MournerBrain.Tick` returns nothing while an attack is pending, `restUntil` already blocks blows, `chooseErrand` uses `Config/Mourner.Errands` weights: use these.
- The piano's front is at z 127, the stool at (−72.25, 125.4). Window 1 lies 95 to 115 degrees to the **left** of the keys *(paper)*: the view must stay free to turn.
- "Mourner off" stops meaning "exactly the B2 place" from S2.1 on. B2 itself is the read-only file and the tag `m8-b2-approved`.
- **Two clients** ([tests/README](../../tests/README.md)): `PairRun.All()`, then `Carrier()`; both players through a one-way door; one lift ride together; `ListenerBaseline` with `only = "retarget"` and `"leaves"`. Commit memory about 13 GB free, every other Studio closed; stop below 6 GB.
- **First Rojo sync:** besides your own changes it brings one test driver, `tests/ChapterRun.luau` (#094). Walk Venting once more with the synced file when you next run the chapter.
- `ChapterRun` walks (about 370 s at 60 FPS, 1060 s with the window in the background), `ClientRun` sprints (about 280 to 300 s). Do not compare their times.
- PC settings, not place settings: network on "Bad Connection (3G)", graphics on Auto. Set LAN before a playtest.

**Skills** ([SKILLS](../SKILLS.md)): `fwjelaa-system-builder`, `fwjelaa-secure-remotes`, `rbx-unit-test`, `fwjelaa-ui-builder` for the keys, `fwjelaa-sfx` for choosing licensed sounds. `get_best_practices` before touching audio, input or camera APIs.
