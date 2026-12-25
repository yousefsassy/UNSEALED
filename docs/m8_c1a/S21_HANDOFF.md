# Handoff: M8-C1a step 2, in the middle of S2.1 (2026-12-25)

For the session that goes on. Mandate, safeguards and contracts: [STEP2_BRIEF_094](STEP2_BRIEF_094.md) (sections 3, 4, 6 and 7). This file only says where the work stands. Delete it when S2.1 is closed.

**In one line:** S2.0 is done and committed (`e41674c`). S2.1 is written in full, but only its pure rules are tested. **Not one live check of the duet has run, and the place file does not hold the S2.1 parts yet.**

## What is proven and what is not
| | State |
|---|---|
| `stylua --check`, `selene` over `src`, `tests`, `assets/audio/soundboard` | Clean |
| Specs in Play, one client | **328 run, 327 passed, 1 failed** |
| Place patch in Edit: run, run again, revert, run | Passed, simulated. 20 blockout markers in and before the house hidden |
| Start of the server and client scripts with the new modules | **Unknown.** The game started and the specs ran, but the start of the console was cut off, so nobody has read it for errors |
| Everything live: call, piano, scenes, recognition, door, sounds, captions, drivers | **Untested** |
| Sounds | The agent cannot hear. The owner has the list ([SOUNDS_S20](SOUNDS_S20.md)) and has not answered yet |

**The failing spec:** `tests/MournerBrain.spec.luau:866`, "during recognition and four seconds after it she sees nobody and strikes nobody". Probable cause, not verified: the test lets her see the player before the first `Brain.Tick`, and only that tick turns `pending` into the scene. If so, the spec is wrong and not the brain: check `people` and `hiding` only while `brain.scene ~= nil` or after it. Look at the second line of the same check (`hiding`) too.

## State of the PC
- **Studio of this work:** PID 27492, `UNSEALED_M8_WORKING.rbxl`, Edit mode, **Rojo connected, not saved**. In memory: the S2.1 place patch, and the test attributes `MournerEnabled`, `RoundAdmitTime`, `RoundReturnDelay` on `ServerStorage`.
- **File on disk:** `places/UNSEALED_M8_WORKING.rbxl` is the saved S2.0 state, 619,699 B, `50657fdb6de26f6e4b8b7e6436d798c02fefb2420bf7e47b70afff3d501b0cc7`.
- **`rojo serve`** on port 34872, PIDs 20148 and 24092, started by this work.
- **The owner's Studio:** PID 14540, `UNSEALED_M8_C1A_NIGHT_DARK.rbxl`. Never touch or close it.
- Free commit memory 3.6 GB. The two-client regression A1 needs about 13: not run, still open, blocks S2.3 only.
- If the Studio of this work is gone: open the working file, copy the patch to `tests/PatchTmp.luau`, connect Rojo, run `require(game.ServerStorage.Tests.PatchTmp)` in Edit, delete the copy again. The server does not start without the patch (`PianoService` asserts it).

## What was built, and where
- **Pure:** `src/server/Duet` (12 layouts, score, performances, the right answer), `src/server/Scenes` (window, hut, recognition as lists of beats), `MournerBrain` (state `Scene`; `Begin`, `Recognise`, `Hear`, `Leave`; `pending` until no blow is out, `committed` = "Final" is out, `blindUntil`).
- **Server:** `PianoService` (new: call, repeat, one operator with a session number, judging, `Clues`, Studio hook `PianoTest`); `MournerService` (`Call`, `Disturb`, `Recognise`, `RepeatOff`, slow turns and side steps, model attribute `Motif`, `watchScene`); `SiteService.Hold/Held` (the workroom stays shut for her hand, opens itself after 60 s **with a warning: that counts as a failed test**); `HouseService.LightHall`; `RoundService` resets the piano after her; `StandInService` and `Step` without the old clue condition.
- **Client:** `PianoController` (new: keys, score of four places, hiss, relay, his call; hook `PianoInspect`); `MournerController` (hum, steps, motif with a four-place caption; the sign now reads `[HUMMING]  NEAR`); `ChapterState().clues`, shown by `ChapterController` and `JournalController`.
- **Config:** `Clues`, `Piano` (new), `Mourner.Scenes`, `DuetAudio.DeadKey`, `Journal` (one lead for the duet, the B2 entry `Notes` is gone).
- **Drivers:** `tests/DuetRun.luau` (new, never run), `ChapterRun` and `ClientRun` (the sender and the piano now live in `M8Chapter.Duet`; both wait for the workroom door).
- **Sounds:** hers and the duet's use `AudioBus.Gameplay`, not the Creature group: that one falls silent above ground, for the Listener's sake.

## Next, in this order
1. Start Play and read the first console lines of server and client. Repair the spec. Specs green.
2. `DuetRun` on the server, results with `D.Lines()`; group the cases so that a run takes about a minute:
   - `far`, `window`, `hunt`, `closet`: from the call to the open door. `blow`, `found`: the boundary of a blow already begun, in the open and in a closet.
   - `death`, `reset`, `blocked`: recognition interrupted. `waitreset`: a new expedition while she waits.
   - `wrong`, `hut`, `light`, `panel`. `alone` takes five minutes: run it in one piece.
3. **No driver yet:** a disconnect during recognition; the keys leaving the screen in the same frame (movement key, E); a dead key without the hammers; hum and motif captions never together; a teammate being told that the piano is taken.
4. The whole chapter once with her on and once off; Venting once on foot with the synced `ChapterRun`. Log camera height against `Lighting.Ambient` on the client through the lift and the stair, both ways (safeguard 5, still open from S2.0).
5. Phone simulator, one look at the keys. Pictures of the window wait, the keys and recognition into `docs/screenshots/M8_C1A2/`.
6. Remove all test attributes, disconnect Rojo, no `__Rojo_SessionLock`, save, note size and hash, commit.
7. **Closeout:** read-only `places/UNSEALED_M8_C1A2_PAUSE1.rbxl` with her switched on; backup on D: after the pattern `2026-12-25_094_M8C1A_STEP1_CLOSEOUT`, verified; the 15-minute guide with the three questions of brief section 6 (LAN and graphics 21 first); list of limits.
   Documents: `CURRENT_MILESTONE`, `RESULTS`, `DEVLOG`, `ARCHITECTURE` (remote `Piano`, module lists, scenes and recognition, light per player; line 369 still names `NightDark`), `HORROR_TEST.md` line 89 (`NightDark` is gone from the code, the file NIGHT_DARK is unaffected), `ROADMAP`, `DECISIONS`, `INDEX`, `places/README`, `tests/README`.
8. **Stop at Pause 1.** S2.2 is not authorised. Stop the Studio and the `rojo serve` of this work by PID.

## S2.0 numbers that still belong into RESULTS (simulated, one client)
- Specs 305 of 305. Patch run twice, reverted, run again.
- Light by camera height: −30 and −52 give 18,20,25 / 0.100; −60 gives 47,51,60 / 0.225; −68 and below give the place's own 76,82,94 / 0.350. Both directions. The place's own `Lighting` is unchanged.
- `PursuitRun` at 60 FPS, watchful, three runs each: round the table dead after 2.4, 2.3 and 5.6 s; windows 2.1, 2.1, 2.2; window and door 2.2 each. No loop left.
- `MournerRun`: chair and lamp by hand in the new corner; seven places in the house and yard reached, none stuck.
- Listening file `places/UNSEALED_M8_SOUNDS.rbxl` (not in Git): 26 buttons, all takes load.

## Limits already known, for the final report
- Everything is one simulated client. Two real clients have not run since #091.
- The keys have no gamepad control beyond leaving with B.
- Hum, motif, piano, hiss and steps are temporary library sounds nobody has accepted yet. Without the owner's yes to them Pause 1 proves nothing about hum and motif.
- The clues and the hammers are still stand-ins (S2.2).
