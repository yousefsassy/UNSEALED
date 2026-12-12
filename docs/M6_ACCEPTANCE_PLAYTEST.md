# M6 acceptance playtest (REPAIR2, #064)

**Build:** private place `93935497467699` ("test", universe `10783181175`), saved version 10, 61 scripts, `2562:03d15212` (repair `2c2dadb`). Identify it by the checksum; an autosave can raise the version number.

## Before you start
1. **Use Team Test only. Do not use Play on the website or the Roblox app:** the published version is still 4 (old #043 code).
2. Owner: open the place in Studio → check no Rojo connection (do not click Connect) → Test tab → Team Test.
3. Tester(s): open the same place in Studio (Shared with me), then join the owner's Team Test. Only accounts that already have Edit access can join. Granting access to anyone else is your decision and your action.
4. Desktop, headphones. 2 players are enough; 4 if available.

**Controls:** Shift sprint · C crouch · F flashlight · E interact (hold where the prompt shows) · Q / E switch spectator target.

## Rules
- Play naturally. No teleports, commands, edits or removing the Listener.
- Do not explain the puzzles during timed runs.
- Three expeditions **in a row** in one session, at least one timed at a natural pace, at least one with a death (so someone spectates).
- At least one genuine human E hold on the authorised vault door.

## Record (one row per expedition)
| # | Players | Start | End | Duration | Power / vault / artifact done | Extracted or failed | Deaths and who spectated | Reset OK |
|---|---|---|---|---|---|---|---|---|
| 1 | | | | | | | | |
| 2 | | | | | | | | |
| 3 | | | | | | | | |

The server prints `[Round] expedition N started …` and `extracted after X s` / `failed after X s`, and the debrief shows DURATION. After the session copy the whole Output window (View → Output) into a text file, including red errors and `[Remote]` / `[Interaction]` / `[Round]` warnings. If server lines are missing there, use F9 → Server. Ask each tester to report errors from their own Output too.

## Judge and note
- **A. Spectator view:** locked first person; you see what the survivor sees and cannot turn, move or zoom. Third person is M7, not this build.
- **B. Duration:** goal 5–8 min. Note early deaths separately; a miss does not by itself justify a layout or balance change.
- **C. Three in a row:** no stuck state, leftover UI, camera or items between runs.
- **D. Verdict:** accept or reject M6, explicitly.
- Also: footsteps (yours and teammates'), teammate flashlight on/off across runs and while spectating.

## If something breaks
Note the expedition number, time and what you saw, keep the Output, and stop. Do not edit the place. Rollback: version history → version 9 (original M6 code).

## Outcome (#065, 2026-12-12)
The owner reports completing the human playtest and **accepted M6 REPAIR2**. Reported natural duration: about one minute; the 5–8 min goal is deferred to future content (DECISIONS). The owner did not supply the record table, timings or Output logs, so the rows above stay empty: conditions A and C and the human vault-door hold are covered by the owner's acceptance, not by an independent record.
