# UNSEALED — Development Log

Entry template:
- **Done**
- **Files**
- **Studio changes**
- **Decisions**
- **Tests:** each result is Passed, Failed, Untested, or Manual
- **Known issues**
- **Dependencies**
- **Next**

---

## 2026-12-26: Artist onboarding
**Done:** a guide for the 3D artist and their Claude.
**Files:** new `docs/ARTIST_GUIDE.md`; `docs/INDEX.md`, `docs/DECISIONS.md`, `.gitignore` (`CLAUDE.local.md`). Pushed to GitHub with the earlier local commits.
**Then:** the guide got a brief on the Mourner, and names `UNSEALED_M8_C1A2_VOICES.rbxl` (she is on in it).
**Studio changes:** none.
**Tests:** Untested: the setup steps on a second PC.
**Next:** the owner adds the friend on GitHub and sends the place file `UNSEALED_M8_C1A2_VOICES.rbxl`, the fwjelaa folder and the skills folder.

## 2026-12-26: Her words in the game (#098)
**Done:** eleven voice files uploaded privately; each line built in at its approved moment, with captions, the ten-second first catch and the shorter later one.
**Files:** new `src/server/MournerVoice.luau`, `Config/MournerVoice.luau`, `tests/MournerVoice.spec.luau`; `MournerService`, `MournerController`; test drivers `MournerRun` (`Voices`) and `DuetRun` (`voices`); `assets/README`, `ARCHITECTURE`, [HER_VOICE_098](m8_c1a/HER_VOICE_098.md), `DECISIONS`, `CURRENT_MILESTONE`, `places/README`.
**Studio changes:** `UNSEALED_M8_WORKING.rbxl` saved with the new scripts only; new read-only `UNSEALED_M8_C1A2_VOICES.rbxl`. No other place opened or saved.
**Tests:** Passed: 341 of 341 specs, selene, stylua; both files hold the scripts of the repo. Passed, simulated, one client: all eleven files at their moments with the right caption, never two at once, hum silent meanwhile, the first catch whole over the return, nothing said in recognition. The window ran in the background at about 4 FPS, so no timing counts. **Found and repaired on the way:** the sounds could not be preloaded by bare id; "Come out" was lost when she lost somebody at once. **Untested:** the same at full speed, two players, a phone. **Manual: nothing; nobody has heard her in the game yet.**
**Known issues:** in the 4 FPS run of recognition she got stuck on the way to the workroom and the hand was out of reach; the scene ended by its limits. Not seen at 60 FPS before; to be repeated.
**Next:** the owner plays the file and says what is too often, too loud or misplaced.

## 2026-12-26: Her two voices, a place for each of twelve lines (#098)
**Done:** the owner's twelve recordings read on their pages (words, length, licence line) and compared with her states, scenes and rules; one proposal for where each sounds, with the turn from demon to woman after a catch.
The owner saved the seventeen files; all lines cut, deepened and laid over ghosts, the turn and the catch put together, all on the listening page.
**Files:** `prepare_external.py` (`mix`, `scene`, four sounds at a time), `sounds.json`, `INVENTORY.md`, `report.json`; new [HER_VOICE_098](m8_c1a/HER_VOICE_098.md); [SOUNDS_S20](m8_c1a/SOUNDS_S20.md), `DECISIONS`, `CURRENT_MILESTONE`. No game script changed.
**Tests:** Passed, simulated and silent: 64 files prepared (60 after the choice of P, the kept ones unchanged), 0 failed, the 43 older ones byte for byte as before; words 8 to 20 dB above the ghosts between 500 and 4000 Hz; the 23 new buttons give sound, no script error. **Not listened to.**
**Decisions:** ghosts P, the quieter mix, by the owner's ear (the louder versions removed, the first catch in 10 s instead of 20: T). The owner approved the order as proposed, and wants ghost voices (Paranormal Voices, same library) behind the demon. Five of 600 proposed from names and descriptions.
**Next:** hum, piano, relay and two Freesound originals; then the upload round and, with their go, the building.

## 2026-12-25: The owner's first choice of sounds, wind behind her hum, the search for a catch line (#097)
**Done:** five choices recorded. Hum P laid on a real winter wind (Ivo Vicic, Sonniss) in two strengths, one loop of 22 s in which the wind goes on while she breathes; the "wind" in Q is the steady air of its room, about 30 dB under the voice. New group "She has you" with the devilish layer: a woman's rage (Coll Anderson, Sonniss) and the same voice nine semitones lower. A performer's library with the wanted lines found and its licence read.
**Files:** `prepare_external.py` (`bed`, `low`, `chosen`), `sounds.json`, `INVENTORY.md`, `report.json`, [SOUNDS_S20](m8_c1a/SOUNDS_S20.md), [AUDIO_SOURCING](AUDIO_SOURCING.md), `DECISIONS`, `CURRENT_MILESTONE`. No game script changed.
**Tests:** Passed, simulated and silent: 43 files prepared, 0 failed; wind in the pauses 21 dB (S) and 11 dB (T) under the voice; the low voice lies exactly under the first (0 ms) and 2 dB softer; the 9 buttons of the rows concerned give sound, no script error. **Not listened to.**
**Known issues:** no spoken catch line yet: the library gives files only through its own button, whose save dialog only the owner can answer. Seven pages of OpenGameArt were read in the same command that showed that the site turns AI tools away; nothing was downloaded, no further visit.
**Next:** the owner chooses S or T, saves the lines, answers piano and relay; then one upload round and the integration.

## 2026-12-25: Sounds from real recordings, up to the owner's choice (#096)
**Done:** sources searched and licences read; 40 recordings from outside Roblox cut, levelled, looped and measured (13 groups), with reasons for what was refused; 19 more Creator Store sounds in the Studio listening file; an offline listening page; permanent sourcing rules; a brief for a human voice session.
**Files:** new [AUDIO_SOURCING](AUDIO_SOURCING.md), `assets/audio/external/` (`sounds.json`, `INVENTORY.md`, `report.json`), `assets/audio/scripts/prepare_external.py` and `audition.html`, `soundboard/Candidates.luau`; `SoundBoard.client.luau` and its project file; `.gitignore`; [SOUNDS_S20](m8_c1a/SOUNDS_S20.md), [PLAYTEST_PAUSE1](m8_c1a/PLAYTEST_PAUSE1.md), `INDEX`, `DECISIONS`, `CURRENT_MILESTONE`, both READMEs. **No game script changed**; `Config/DuetAudio` is as before.
**Studio changes:** `UNSEALED_M8_SOUNDS.rbxl` rebuilt. No other place opened or saved.
**Decisions:** #096, one entry ([DECISIONS](DECISIONS.md)).
**Tests:** Passed, simulated and silent: all 40 prepared files (no clipping, peak, ends, loop seams); all 61 buttons of the page give sound, no script error; all 39 Creator Store takes load and give a level; the Studio file shows its 45 buttons, real clicks in 11 of the 14 groups started the right sound, no script error; selene and stylua. **Manual: nothing. Nobody has listened yet.**
**Known issues:** the snow step in the game is "Dragon Footsteps 27" in its catalogue, not snow. 14 of the 40 are made from lossy previews (12 Freesound sounds) and need their originals before an upload. The Freesound pages were first read by script, before their wish that robots stay away was noticed; after that only through the browser, now not at all.
**Next:** the owner listens, names letters and decides about uploads. Nothing uploaded, pushed or published.

## 2026-12-25: M8-C1a step 2, S2.0 and S2.1 technically done, Pause 1 (#094 and #095)
**Done:** S2.0 (dark night per player, panes, dining table, sound candidates) and S2.1 (his call, the keys, her wait at the window, recognition, the workroom by her hand). #095 found the cause of the failing spec, ran everything live for the first time and repaired what that showed.
**Repaired in #095:** she still noticed people in the one tick before recognition (the spec was right and is unchanged); after a missed "She has found you" in a closet recognition waited up to 2.6 s and a second blow could begin; hum and tune sounded together at the end of every recognition, and her one voice sang several notes at once; the light jumped in the middle of a lift ride; the sender and the repeat switch relied on a hidden prompt after the right answer; the prompt's block covered the score's last place; the workroom door told the scene in a blockout note.
**Files:** `MournerBrain`, `MournerService`, `PianoService`, `MournerController`, `NightController`; `tests/DuetRun` (cases dodged, missed, states, clues, dead, spam, disconnect; frame rate in every line), `MournerBrain.spec` (two cases more); `places/recovery/M8_C1A2_Patch.luau`; `assets/audio/soundboard`; new [PLAYTEST_PAUSE1](m8_c1a/PLAYTEST_PAUSE1.md); `RESULTS`, `ARCHITECTURE`, `ROADMAP`, `INDEX`, `HORROR_TEST`, `SOUNDS_S20`, `CURRENT_MILESTONE`, both READMEs. `S21_HANDOFF` deleted, its numbers are in RESULTS.
**Studio changes:** `M8_C1A2_Patch` in full, saved in `UNSEALED_M8_WORKING.rbxl`; new read-only `UNSEALED_M8_C1A2_PAUSE1.rbxl`; `UNSEALED_M8_SOUNDS.rbxl` rebuilt.
**Decisions:** none new. S2.2 stays not authorised.
**Tests:** Passed, simulated (one client, this PC): 330 of 330 specs; every case of `DuetRun`; lift and stair light in both directions; the whole chapter without her (Venting, 372 s) and with her (Blackout, 373 s, she was made blind for it). Real key input through the real prompt: opening, playing and leaving the keys. **Untested: two real clients** (2.9 to 3.6 GB of memory free, about 13 needed), and with them everything a teammate sees of the duet; phones beyond one check in the simulator; gamepad. Manual: nothing. Numbers: [RESULTS](m8_c1a/RESULTS.md) "C1a step 2".
**Known issues:** **no sound is accepted;** the hammers and clues are stand-ins (S2.2); the engine's old warning about `rbxassetid://203785492` at start.
**Next:** the owner chooses sounds and plays Pause 1. Nothing pushed, uploaded, published or saved to the cloud.

## 2026-12-25: M8-C1a step 1 closed technically, step 2 "The Duet" approved (#092 to #094)
**Done:** step 2 planned (#092), revised after the owner's review (#093) and approved (#094); step 1 closed: the regressions #091 had left out, the owner's lighting vision and permanent references recorded, the B2 commit tagged, a brief for the fresh session.
**Files:** documents, and one test driver (`tests/ChapterRun.luau`: an expedition that ends while the body still walks is an arrival). New [STEP2_BRIEF_094](m8_c1a/STEP2_BRIEF_094.md) and [M8_C1A2_PLAN_093](M8_C1A2_PLAN_093.md); `GDD` §1, `VISUAL_DIRECTION` §1, `DECISIONS`, `ROADMAP`, `M8_DESIGN`, `INDEX`, `SKILLS`, `CLAUDE.md`, `CURRENT_MILESTONE`, `RESULTS`, `archive/M8_PHASE_LOG`.
**Studio changes:** none. All tests ran in a throwaway copy; every place file keeps its hash. Local Git tag `m8-b2-approved` on `f28f721`.
**Decisions:** #092 and #094, five entries ([DECISIONS](DECISIONS.md)).
**Tests:** Passed, simulated (one client): 305 of 305 specs, the Listener's eleven one-player scenarios, the whole chapter without her in Lockdown (1061 s at 5 FPS) and Venting (371 s at 60 FPS). Passed on paper, by a script: the twelve clue layouts and all hammer pairings of step 2 have one solution each. **Untested: two real clients on the code since #091** (memory). Manual: none; the human horror test is not passed.
**Known issues:** two players through one door or in one lift are unproven since players pass through one another; the outdoor loops; whoever starts the hammer puzzle in the cellar lacks the lengths (S2.2).
**Next:** S2.0 and S2.1 in a fresh session, then Pause 1. Nothing pushed, uploaded or published.

## 2026-12-25: M8-C1a.7b, perch answer 5 built, a darker horror-test file (#091)
**Done:** the owner played and decided: perches answer 5; the night is too bright. Answer 5 built in code and place; a fault in her walking that the new geometry uncovered found and repaired; the darkest prepared step set in a new test file; the owner's first solo try and its log recorded.
**Files:** `Config/Movement`, `Config/Mourner`, `Config/Noise` (comment), `CharacterService`, `SiteService`, `MournerService`; `MournerRun.Doorway`, `PursuitRun`; new `places/recovery/M8_Perch_Patch.luau`; documents.
**Studio changes:** low wall 5 shorter, winder 3 taller, fallen dish 4 lower. New read-only `UNSEALED_M8_C1A7B_CHECKPOINT.rbxl`, same bytes in `UNSEALED_M8_WORKING.rbxl`; new `UNSEALED_M8_C1A_NIGHT_DARK.rbxl`.
**Decisions:** #091, two entries ([DECISIONS](DECISIONS.md)).
**Tests:** Passed, simulated (one client): 305 of 305 specs, climbing, the whole chapter in 279 s, 38 of 38 places, the affected chases, 30 minutes unattended. Untested: two real clients (memory), phone and gamepad with the low jump. Manual: the owner's first solo try of the horror test, **not a pass**. Numbers: [RESULTS](m8_c1a/RESULTS.md) "C1a.7b" and "C1a.8".
**Known issues:** both parlour windows are still a loop in which she never catches a human-like runner; the coats verdict is open.
**Next:** the owner plays the darker night; the two-client scenes once the memory allows. Nothing pushed, uploaded or published.

## 2026-12-25: M8-C1a.7, the last two checks on the saved file (#090)
**Done:** the two checks the entry below left open, on `UNSEALED_M8_WORKING.rbxl` itself (same bytes as the checkpoint, its 128 scripts equal to the repo). Both passed, nothing had to be repaired.
**Files:** documents only (`RESULTS`, `CURRENT_MILESTONE`, this entry).
**Studio changes:** none. Place not saved, hash unchanged (`dc0252d6…`). No new checkpoint or backup, because neither code nor place changed.
**Decisions:** none.
**Tests:** Passed, simulated (one real client, solo Play, window in front, graphics level 21, network simulator at zero): 305 of 305 specs, 25 spec files; the whole chapter with the Mourner off (`ClientRun`, Blackout) in 279 s, success, every step in order, evidence taken in hand twice, no return used, no error, 60 FPS in every place (one single frame of 35.6 ms on the road, all others 20.3 ms at most). Not repeated: everything else in the entry below, the endings Lockdown and Venting (last walked in #087), two clients. Manual: nothing.
**Known issues:** as below. The only console warning is the known `rbxassetid://203785492` at start, from the engine. The network simulator is back on "Bad Connection (3G)", the graphics on Automatic: set LAN before the next playtest.
**Next:** the owner's decisions ([CURRENT_MILESTONE](CURRENT_MILESTONE.md)). Nothing pushed, uploaded or published.

## 2026-12-25: M8-C1a.6 and C1a.7, the horror test prepared, audit of step 1 (#090)
**Done:** C1a.5 promoted to the working file and backed up; chases, perches, windows, body size and exploits measured in the real graybox and repaired where they were defects; robustness and regression; "Another way out" with hidden notices, run order, log, log reader, guide and candidate; a playable comparison of five perch answers; an independent second reading of all C1a code against the plan. Found and repaired: **a player going in and out of a closet before her eyes made a hunted teammate safe for good**; what somebody carried (photograph, evidence case, spare batteries) could end up behind a shut closet door; the horror-test build still offered the chapter's story prompts; its log could name somebody who had left. And one run per chase is not enough to conclude from, so the chases were repeated (63 human-like runs). Numbers: [RESULTS](m8_c1a/RESULTS.md).
**Files:** `MournerBrain`, `MournerService`, `HouseService`, `HidingService`, `RoundService`, `Carry`, `EvidenceService`, `EquipmentService`, `Main.server`, `Config/Mourner`, `MournerController`, `JournalController`, `Notice`; new `NightTest`, `NightTestService`, `Config/NightTest`; drivers `PursuitRun`, `PairRun`, `PerchTrial`, `MournerRun`; [PLAYTEST_PERCHES](m8_c1a/PLAYTEST_PERCHES.md), [HORROR_TEST](m8_c1a/HORROR_TEST.md), `safe_spots.luau`, `night_log.py`.
**Studio changes:** no geometry. New read-only `UNSEALED_M8_C1A7_CHECKPOINT.rbxl`, same bytes in `UNSEALED_M8_WORKING.rbxl`; play copies `PERCHES` and `C1A_NIGHT_CANDIDATE` ([places/README](../places/README.md)).
**Decisions:** the retest of the coats is postponed and blocks nothing ([DECISIONS](DECISIONS.md)). None taken for the owner: perches, coats, night darkness, hum, upload stay open.
**Tests:** Passed, simulated: 305 of 305 specs (in the build session); B2 without her (13 chapter states, evidence on 39 floors, the whole chapter walked in 280 s); the same walk with her; the Listener's eleven reference scenarios; closets, deaths, lost connections, new expeditions, late and missing answers, house events; phone simulator; six runs of the horror test. Passed, real networked (one server, two clients, this PC): all seven scenes of `PairRun.All` on the final code, six of them earlier also at 365 and 187 ms; the photograph's carrier dropping out (before the last changes, not repeated). Passed, simulated: 30 minutes unattended at normal speed (108 errand stops, never lost, memory flat). Untested: three and four players, separate computers, a real phone, a real gamepad. **Not run, because the session was closed at the owner's word:** the specs inside the saved checkpoint file itself, and one more walk of the whole chapter after the last changes to `Carry`, `EvidenceService` and `EquipmentService`. The saved horror-test build and the perch build were each started and tried once by script. Manual: nothing in this session; the horror test is **not held**.
**Corrected:** the highest ledge a player reaches is 10.5 studs, not 7.2 (all notes since B1); "the night is bright outside" came from low graphics quality in Studio, not from the place.
**Known issues:** every roof is reachable today; a perfect runner still outlasts her round tight loops; below about graphics level 15 the yard looks like a grey day.
**Next:** the two checks above ([CURRENT_MILESTONE](CURRENT_MILESTONE.md)), then the owner's three playtests and the perch decision. Then the chases, the soak and the two-client scenes again, the horror test, Step 2 only after it passes. Nothing pushed, uploaded or published.

## 2026-12-25: M8-C1a.4b refined once, C1a.5 she notices (#089)
**Done:** the owner's playtest recorded; one refinement of Between the Coats (controls that do not depend on the view, a body with weight, a gap in the coats to watch her through, a caption without the side, a head that turns first, an eye that follows what it glimpses, a lit strip); C1a.5: the door left open, the photograph as one team object, chair and dining lamp, all by sight and by hand.
**Files:** `Rail`, `Coats`, `MournerBrain`, `MournerService`, `HouseService`, new `PhotographService`, `RoundService`, `Main.server`, `HidingController`, `MournerController`, `ChapterController`, `Config/Mourner`; `places/recovery/M8_C1A_Patch.luau`; specs and `MournerRun`; docs under `m8_c1a/`.
**Studio changes:** new read-only `UNSEALED_M8_C1A5_CHECKPOINT.rbxl`; play copies `COATS_FIRST` and `COATS_REFINED`. `UNSEALED_M8_WORKING.rbxl` not touched: it was open in the owner's window.
**Decisions:** coats kept as a direction, not finally accepted ([DECISIONS](DECISIONS.md)).
**Tests:** Passed (simulated, one client): 289 of 289 specs, live runs in [RESULTS](m8_c1a/RESULTS.md); her off equals B2 by spot checks. Manual: the owner's playtest of the first version. Untested: refined version by a person, two clients, touch and gamepad, performance in the baseline places, Listener regression.
**Known issues:** the best blind rhythm still lives about 60 % in the coats; two real clients have never run with her; the night is still bright outside.
**Next:** C1a.6 experiments. Nothing pushed, uploaded or published.

## 2026-12-25: M8-C1a.0 to C1a.4b, the Mourner's ordinary evening and Between the Coats (#088B)
- **Done:** the Listener's walking and strike code shared without a change in his behaviour; the Mourner walks her errands, works the front door by hand, notices by sight, warns one player at a time, hunts, strikes, looks into closets she saw somebody enter; closets with one shared truth; Between the Coats playable, with a trial switch for the owner.
- **Files:** new `HouseService`, `HidingService`, `MournerService`, `MournerBrain`, `Warnings`, `Sight`, `Coats`, `Walker`, `Strike`, `Shared/Rail`, `Config/Mourner`, `MournerController`, `HidingController`, specs, `tests/MournerRun.luau`, `places/recovery/M8_C1A_Patch.luau`, `docs/m8_c1a/`; small changes in both bootstraps, `RoundService`, `EquipmentService`, `ListenerService`, `ListenerCueTwin`, `CharacterController`, `ChapterController`.
- **Studio changes:** `ServerStorage.M8Night` added; no B2 object changed. New place checkpoint ([places/README](../places/README.md)).
- **Decisions:** #088B ([DECISIONS](DECISIONS.md)): step 1 approved, the photograph falls on the ground, what an acknowledgement proves, Step 2 answers in principle only.
- **Tests:** Passed (simulated, one client): 277 of 277 specs and everything in [RESULTS](m8_c1a/RESULTS.md). Untested: two clients (9.7 GB of memory free, about 12.6 needed), phone, frame rate with her on, B2 and Listener regression with her on, any human judgement.
- **Known issues:** a blind left-right rhythm of 3.5 to 4 s survives the coats about 70 % of the time; the night is still bright outside.
- **Next:** the owner plays Between the Coats and decides. C1a.5 can go on without that.

## 2026-12-24: M8-B2 closeout, technically accepted (#087)
- **Done:** the owner finished the chapter by hand and accepted B2 as a technical foundation, not as an experience. Final regression on the exact candidate, feedback recorded, checkpoint, documents, two local commits, backup. No gameplay code, place or test file changed.
- **Files:** new [ACCEPTANCE_087](m8_b2/ACCEPTANCE_087.md); ROADMAP (C1a/C1b/C2a/C2b, creative quality requirements, open items 21 to 23), both C1 handoffs, DECISIONS, INDEX, CURRENT_MILESTONE, `archive/M8_PHASE_LOG`, `places/README`, one status line in the #086 proposal. The missing #086 entry below went into its own commit with the #086 documents.
- **Studio changes:** none. Tests ran in a throwaway copy of the candidate.
- **Decisions:** B2 closed; creative quality requirements; C1a next, beginning with the ordinary-night Mourner.
- **Corrected:** the technical C1 handoff called the generator and seal off limits for all of C1. Both change in C1b; C1a leaves them alone.
- **Tests:** Passed: 219 of 219 specs; 13 door states; road to gate in Blackout (293.9 s), Lockdown (299.5 s) and Venting (301.7 s) with one driven client; deaths, returns, evidence, gates and resets; the last changed return rule with two real local clients. Manual: the owner's own expedition. Untested: four players, real networks, real phones, a real rejoin, fear and fairness.
- **Known issues:** ROADMAP "Open after M8-B1", items 1 to 8, 11, 13 to 18 and 20 to 23.
- **Next:** C1a, in a fresh session, after the owner's go-ahead: plan first ([brief](M8_C1_CREATIVE_HANDOFF.md)).

## 2026-12-24: #086 Chapter 1 creative review (#086A to #086C), documentation only
- **Done:** audit of Chapter 1 before C1 (is there enough real gameplay behind the five-minute automated run?), then a creative proposal that the owner corrected and approved as a **provisional creative production reference**. Not canon, not an authorisation to build. Written up later, in #087.
- **Files:** new [M8_CREATIVE_PROPOSAL_086](M8_CREATIVE_PROPOSAL_086.md) (approval register at the top) and [M8_C1_CREATIVE_HANDOFF](M8_C1_CREATIVE_HANDOFF.md); changed CURRENT_MILESTONE, DECISIONS, INDEX.
- **Studio changes:** none.
- **Decisions:** direction, two contrasting monsters, musical and acoustic investigations, five signature sequences, investigative terminal as a direction (final design in C2b), fixed melody, no additional rooms at present, duration targets as hypotheses without padding, and the order C1a, house playtest, C1b, surface playtest, C2a, C2b, C3, D. Exact mechanics, numbers, geometry and story stay provisional. [M8_DESIGN](M8_DESIGN.md) stays the authority; every difference and the phase that decides it is listed in the proposal.
- **Tests:** none run; every duration, cost and performance statement in the proposal is an unverified estimate.
- **Next:** the owner's B2 playtest.

## 2026-12-24: M8-B2.6, integrated validation; B2 completion candidate (#085)
- **Done:** the whole B2 matrix run again on the final build; five defects found and fixed; a failed first body gets one more try. Detail and numbers: [CURRENT_MILESTONE](CURRENT_MILESTONE.md).
- **Defects fixed (gameplay code and place):** the corridor lamps' own glass kept glowing with the circuit off; the evidence could not be set down on the generator cabin's floor and on the horn hall's catwalk; the Listener was audible through the rock between the levels; once the landing passage was open he refused his shortest path west (through his safe zone) and stood still; on phones the objective covered the battery line and a row of the terminal.
- **Files:** `Expedition`, `RoundService`, `DropSpot`, `SiteService`, `ChapterService` (test hook), `AudioBus`, `ListenerSpatial`, `JournalController`, `EquipmentController`, `Notice`, `Config/Round` (comment), `M8_B2_Patch.luau`, `tests/ClientRun`, `tests/SiteCheck`, two specs; new [PLAYTEST_GUIDE](m8_b2/PLAYTEST_GUIDE.md) and [M8_C1_HANDOFF](M8_C1_HANDOFF.md).
- **Studio changes:** `M8Chapter.ListenerAvoid`, one invisible part with a path modifier.
- **Decisions:** none new. Whoever joins late still waits for the next expedition (item 20); the terminal and the Listener's behaviour stay for C2.
- **Tests:** Passed: 219 of 219 specs; full runs in all three escape states through real prompts and panels (simulated input); place check in 13 states; evidence on 39 floors; Listener on; returns, interrupted rides, resets; two real local clients (load retry, a Lockdown run, hand-over, carrier's death, watched player's death, simulated rejoin); phone simulator at 667 × 375; 60 FPS in every place; patch file against the place, 0 differences. Untested: four players, the same user really rejoining, real phones, real latency. Manual: none yet.
- **Known issues:** ROADMAP "Open after M8-B1", items 1 to 8, 15 to 18, 20; all texts provisional; no lift sound; the choice of the three corridor lamps is provisional.
- **Next:** the owner's playtest and B2 acceptance. Then C1, in a new session, with its own go-ahead.

## 2026-12-24: M8-B2.5, flashlight, journal, objective, zones, spectators' streaming (#085)
- **Done:** personal flashlight with battery and spares, objective line with stall hints, shared journal, Listener deaf to the surface, spectators stream around teammates, frame cost measured per place. Detail: [CURRENT_MILESTONE](CURRENT_MILESTONE.md), [ARCHITECTURE](ARCHITECTURE.md) "Equipment, objective and journal, spectators' streaming".
- **Files:** new `EquipmentService`, `Gear`, `EquipmentController`, `JournalController`, `Notice`, `Shared/Objective`, `Shared/Zones`, `Config/Journal`, two specs, `tests/ClientRun.luau`; changed `RoundService`, `CharacterService` (its flashlight remote moved), `ListenerService`, `StandInService`, `TransportService`, `ChapterService`, `ChapterController`, `FlashlightController`, `SpectatorView`, `Config/Flashlight`.
- **Studio changes:** `M8Chapter.Gear` (7 supply spots and a hidden pile).
- **Tests:** Passed: 218 of 218 specs; a full Venting run through real prompts and panel requests (simulated input); two real local clients (supplies, pile, spectator streaming, separated objectives). Measured: 60 FPS in all 26 places. Untested: phones (B2.6), four players, the same user really rejoining. Manual: none yet.
- **Known issues:** all journal and objective texts are provisional.
- **Next:** B2.6.

## 2026-12-24: M8-B2.3 and B2.4, doors, evidence, lift, broadcast, gate (#084, #084A)
- **Done:** Chapter 1 runs from the road to the outer gate in all three escape states. Doors and circuits follow the chapter; the evidence case, paired lift, maintenance stair, broadcast and final gate replace the M7 extraction. Detail: [CURRENT_MILESTONE](CURRENT_MILESTONE.md), [ARCHITECTURE](ARCHITECTURE.md) "Evidence, transport and the way out".
- **Files:** new `EvidenceService`, `TransportService`, `Carry`, `Shared/Ride`, `Config/Evidence`, `Config/Lift`, `EvidenceController`, `RideController`, `Carry.spec`, `Ride.spec`, `tests/ChapterRun.luau`; `tests/SiteCheck.luau` moved from `docs/m8_b2`; changed `RoundService` (lift code out), `VaultService`, `SiteService`, `DropSpot`, `Expedition`, `Debrief` and their specs.
- **Studio changes:** `M8Chapter` gains `Evidence`, `Lift`, `Exit`, `Stairwell`; TEST ladder and catch blocks removed; M8_WORKING saved as `61db7654…`.
- **Decisions:** the Security Terminal's circuits are a prototype until its C2 design review (#084A, [DECISIONS](DECISIONS.md)).
- **Tests:** Passed: 204 of 204 specs, three full walked runs, failure and reset batches (simulated input, one real client), two real local clients including a real disconnect during a ride. Untested: the same user really rejoining, four players, phones, frame rate. Manual: none yet.
- **Known issues:** the lift has no sound (needs a real recording); stand-in prompts and placeholder station power remain by plan.
- **Next:** the owner's review of the build, then B2.5 in a new session.

## 2026-12-24: M8-B2.0 to B2.2, lift prototype, chapter rules, death and returns (#083)
- **Done:** the paired-car lift is proven with two clients; chapter facts, door rules, circuits and escape states with a softlock search; shared returns, checkpoints and rejoining. Detail: [CURRENT_MILESTONE](CURRENT_MILESTONE.md), [M8_B2_PLAN_083](M8_B2_PLAN_083.md).
- **Files:** new `Chapter`, `Returns`, `ChapterService`, `Config/Chapter`, two specs, `places/recovery/M8_B2_Patch.luau`; changed `Expedition`, `RoundService`, `ListenerService`, `Debrief`, `RoundController`, `Config/Round`, `Config/Listener`.
- **Studio changes:** `Workspace.M8Chapter` (6 pads, 2 zones), `RoadSpawn` disabled; M8_WORKING saved as `95bdd35c…`.
- **Decisions:** [DECISIONS](DECISIONS.md) #083. The Listener is off during B2 (`Config/Listener.Enabled`).
- **Tests:** Passed: 191 of 191 specs, live solo runs (simulated input), two real local clients. Untested: the same user really rejoining (needs a published test place), four players, phones. Manual: none.
- **Known issues:** see the handoff list in CURRENT_MILESTONE. Doors and the lift are not connected to the chapter yet.
- **Next:** B2.3 in a new session.

## 2026-12-22: M7-P3 #076C, lift and antechamber final candidate (at the owner's review gate)
- **Done:** Level 8 over-brightness fixed with darker antechamber paint, checkpoint tube 2 to 1.2 and terminal lamp 2.4 to 3; test modules removed; raw captures ignored by Git. Detail: [M7_P3_HANDOFF_076C](M7_P3_HANDOFF_076C.md).
- **Files:** `places/recovery/M7_LiftSA076_Patch.luau`, `.gitignore`, `docs/screenshots/M7_P3_liftsa_076C/BOARD_*`, the experiment place (`e255385d…`).
- **Tests:** Passed: simulated camera, real prompts, departure and restoration, Listener navigation and hunt, performance A/B, fresh-process texture memory, exact revert, isolation, script identity. Untested: two real clients (memory limit), sprint-speed mesh shimmer. Manual: none yet.
- **Next:** owner playtest, then the two-client test.

## 2026-12-20: M7-P3 #075B Phase B, corridor and tunnel assets (built, at the upload gate)
- **Done:** 3 texture sets and 5 FBX (21 meshes) in headless Blender; upload inventory; three review boards. Detail: [M7_P3_PROPOSAL_075B](M7_P3_PROPOSAL_075B.md) §11.
- **Files:** `assets/blender/scripts/{mat_field,corridor_build,corridor_validate,corridor_board}.py`, `mat_tile.py`, `mat_validate.py`, `assets/textures/library/{L1D,L9,L10}*`, `assets/export/kit_v075/`, `assets/blender/kit/*075B*`.
- **Tests:** Passed: asset gate, map checks, rebuild comparison (new and old library). Untested: everything in Studio (look at Level 8, memory, draw calls, camera, Listener silhouette).
- **Next:** owner decision on the uploads.

## 2026-12-10: M6 Extraction and round loop (Done 2026-12-12; owner accepted REPAIR2)

Consolidated record of #040 to #051, closed in #065. Phase history and measurements: [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md).

**Closure (#065, 2026-12-12):** the owner accepted **M6 REPAIR2** (frozen M6 + `bc6ab50` movement-audio and `2c2dadb` teammate-flashlight connection repairs; 61 / `2562:03d15212`; private test place version 10, #064). Evidence types: the owner reports completing a human playtest (manual, owner report); the owner supplied no per-expedition record, timings or Output logs, so none are recorded here. Reported natural duration about **one minute**; the 5–8 min target is deferred to future content and the expedition is not padded ([DECISIONS](DECISIONS.md)). Canonical checkpoint `places/UNSEALED_M6_AFTER.rbxl`, a byte copy of REPAIR2 ([places/README](../places/README.md)). M6 keeps its locked first-person spectator view; the third-person camera is M7. The table below is the pre-closure evidence and stays as it was.

**Done**
- **Round lifecycle:** one server-owned state machine (admission, spawning, expedition, results, reset), final death, wipe and abandonment, one expedition seed with derived subsystem seeds, and a coordinated non-yielding reset of every gameplay service.
- **Gameplay gate:** only living participants of the current expedition can interact, carry, make noise or be hunted.
- **Freight-lift extraction:** lever, eligibility, 5 s countdown with cancellation, and an artifact that cannot drop back once extracted.
- **Presentation:** preparation card, deployment line, lift lighting, signal-lost cut, results fade, debrief dossier and audio isolation.
- **Spectating:** dead and waiting players see a living agent's true first-person view, locked (#049), through one validated unreliable remote that carries angles only.

**Files**
- New `src/`: `server/{Expedition,RoundState}.luau`, `server/Services/{RoundService,SpectatorService}.luau`, `client/SpectatorView.luau`, `client/Controllers/RoundController.luau`, `shared/{Debrief,Spectate}.luau`, `shared/Config/{Round,SpectatorView}.luau`.
- Changed: both boot lists, `Remote`, `ListenerBrain`, `InteractionService`, `ListenerService`, `TaskService`, `VaultService`, `AudioBus`, `ElectricalTaskController`, `FlashlightController`, `Config/ListenerAudio`, `default.project.json` (`CharacterAutoLoads = false`).
- Tests: new `tests/{Debrief,Expedition,Spectate}.spec.luau`; `ListenerBrain.spec` extended.

**Studio changes** (`UNSEALED_M6_WORKING`): the `LiftLever` prompt (`places/recovery/M6_LiftLever_Patch.luau`) and `Players.CharacterAutoLoads = false`. No other geometry or Lighting change. Hashes: [places/README](../places/README.md).

**Decisions:** the M6 entries in [DECISIONS](DECISIONS.md).

**Tests**
| Check | Result | Evidence |
|---|---|---|
| Unit specs | Passed, 140/140 | Simulated, final code (#049) |
| Selene, StyLua, `rojo build` | Passed | Re-run in #051 |
| Full loop, solo and two clients | Passed on the #046 build | Real networked for two clients; injected keys, teleported traversal |
| Three expeditions in a row, two clients | Passed on the #046 build; **Untested on the final code** | Real networked |
| Online playtest of the #048 build | Passed | Manual (owner, two people) |
| Locked spectator view | Passed locally; **Untested online** | Two real clients, scripted look, simulated setup |
| Private version 7 | Passed: scripts and non-code fingerprint equal M6_WORKING | Read back after reopening (#050) |
| Natural duration (5–8 min) | **Untested** | The recorded 97–157 s runs skipped the walking |
| Same-user rejoin, 3–4 clients, gamepad, touch | Untested | See ROADMAP |

**Known issues:** [ROADMAP](ROADMAP.md) "M6 known limitations" and "M7 backlog from M6". Earlier M7 and MVP deferrals are unchanged.

**Dependencies:** none added.

**Next:** the owner's deferred test of version 7, then M6 closure. M7 brief: [M7_HANDOFF](M7_HANDOFF.md).

---

## 2026-12-09: M5 The Listener (Done; owner accepted)

Phase history (prompts #025, #027 to #037, with per-phase measurements) is archived in `docs/archive/M5_PHASE_LOG.md`; this entry is the consolidated record. Closed in #038.

**Done**
- **Server-authoritative Listener AI** (`ListenerBrain` pure rules, `ListenerService` senses, strikes and navigation): Dormant, Listening, Investigating, Hunting, Lost. Hearing and evidence accumulation (2 player stimuli within 1.5 s confirm; stimuli expire after 4 s), patrol, investigation, hunt, loss (6 s without evidence), retargeting with a 2 s switch lock. Contract and tuning: `ARCHITECTURE` §3 "Listener", `Config/Listener.luau`.
- **Structural noise tier** (breaker, vault; heard everywhere, only those two sources may emit it) and landing noise (Moderate from a 9-stud drop, High from 16). Crouching and standing still are never heard.
- **Warning protection and attack validation:** a warning record per hunt (earliest attack = warning + 3 s for the first target and for a retargeted newcomer), 0.8 s windup, server-checked reach, front arc and line, cooldown, safe zone (freight elevator), character and death handling. Damage 60.
- **Navigation:** a place-owned `PathfindingModifier` volume (`ListenerAvoid`, cost 100) keeps paths off the north junction column; per-destination stuck recovery. 32/32 test routes arrive (before: 3.6 to 10.0 s with recoveries to the west and north approaches; after: 1.1 to 3.7 s with none).
- **Original Blender creature "The Resonant":** 9,132 triangles, 15 visual MeshParts, one original 1024x1024 albedo atlas, a custom rigid 15-bone rig (15 Motor6Ds in the template; HRP 3x4x2 the only collider), and **9 animation clips** (DormantIdle, Wake, Listen, PatrolWalk, HuntRun, AttackStrike, InvestigateWalk, LostSearch, PostKill). Primitive body kept as `ServerStorage.EntityFallbacks.Listener`.
- **18 original Listener sounds** (procedural WAVs, `assets/audio/scripts/listener_sfx.py`), uploaded private under the owner account. **Targeted warning and attack audio:** Warning, Retarget and Telegraph are 2D and sent only to the affected player through the S-to-C `ListenerCue` event; creature audio is positional on the Listener. **Stance-dependent player movement audio** (crouch, walk, sprint footsteps and landing from engine sounds; default character sounds removed).
- Asset IDs, ownership, source paths and upload records: `assets/README.md` (Listener sections and "Listener audio registry"). Audio design and measurements: `assets/audio/README.md`.

**Files**
- New `src/`: `server/{ListenerBrain,ListenerAnimation,ListenerAudio,DropSpot}.luau`, `server/Services/ListenerService.luau`, `shared/{CriticalCues}.luau`, `shared/Config/{Listener,ListenerAudio,PlayerAudio}.luau`, `client/{AudioBus,ListenerSpatial}.luau`, `client/Controllers/{ListenerAudioController,MovementAudioController}.luau`.
- Changed: `Main.server`/`Main.client` boot lists, `Remote.luau` (`Remote.Send`), `NoiseService`, `VaultService`, `Config/{Noise,Vault,ElectricalTask}` (breaker and vault noise High to Structural), `default.project.json`.
- Tests: `tests/{ListenerBrain,ListenerAnimation,ListenerAudio,CriticalCues,DropSpot}.spec.luau`, `NoiseService.spec.luau` extended.
- Assets (local sources, exports and recovery): `assets/blender/{Listener_Blockout,Listener,Listener_Rigged}.blend` and `scripts/`, `assets/export/` (FBX, `Listener_Rig.json`, `anim/*.rbxmx`), `assets/textures/Listener_Albedo.png`, `assets/audio/` (README, 18 WAVs, review media, scripts), `places/recovery/{M5_NavVolume_Patch,M5_ListenerRig_Patch}.luau`, review media in `docs/screenshots/M5_Listener_*`.
- Docs: ARCHITECTURE, ROADMAP, CURRENT_MILESTONE, `assets/README.md`, `assets/audio/README.md`, `places/README.md`, `.gitignore`.

**Studio changes** (`UNSEALED_M5_WORKING`, final checkpoint `UNSEALED_M5_AFTER.rbxl`): `ServerStorage.Entities.Listener` (production rig), `ServerStorage.EntityFallbacks.Listener`, `Workspace.Facility.Rooms.MainCorridor.Props.Junction.ColumnNavVolume`. No other geometry or Lighting change.

**Decisions** (owner unless noted)
- Original silhouette (blockout approved #032, detailed model approved #033); triangle budget raised to 10,000 in total.
- Plastic material kept; albedo atlas only (no other maps).
- Critical cues are targeted and server-timed; no client acknowledgement and no new client-to-server remote.
- Machinery (breaker, vault) audio: five synthesised revisions rejected by ear; **real licensed recordings in M7** (approved deferral, 2026-12-09). Synthesised WAVs kept as rejected research.
- Warning lead 3 s, windup 0.8 s, gameplay values are provisional until human balancing (M7).
- Rojo-managed code is edited as files only; place content only through Studio.

**Tests** (simulated = hooks and injected input; networked = real server with 2 local clients; manual = a human played)

| # | Test | Result | Evidence |
|---|---|---|---|
| 1 | Unit specs | Passed (simulated) | 100/100 in Play on the Server (reran in #037, no `src/` change since) |
| 2 | Selene, StyLua, `rojo build` | Passed | 0/0/0, clean, OK (re-run at closure) |
| 3 | ROADMAP 1: reacts to sprint and machinery, not crouch or still | Passed | Simulated noise with real movement, solo; networked 2 clients |
| 4 | ROADMAP 2: warning at least 3 s before a hunt or retargeted attack | Passed | 3.00 s logical lead measured live (solo and networked). Client-perceived lead depends on latency (below) |
| 5 | ROADMAP 3: loses target in the configured time | Passed | Solo and networked |
| 6 | ROADMAP 4: no death without a warning | Passed for observed deaths | Solo, 2 clients, retarget, respawn, safe zone. 3 to 4 players, late join: Untested |
| 7 | Two-client Listener, audio, retarget (Level01) | Passed (networked) | Warning and Telegraph reached only the targeted player; a genuine retarget cancelled P1's windup (no strike) and gave P2 a telegraph 3.00 s later; both clients saw the same state and clip transitions within about 0.25 s; Reset clean (1 Listener, 1 Animator) |
| 8 | Latency simulation | Documented | +0.25 s: Warning +0.25 s, Telegraph +0.27 s (0.53 s of windup left); +1.0 s: Warning played, both Telegraphs discarded as expired. Unchanged by design |
| 9 | Streaming-out of the Listener | Simulated only | The engine did not stream it out at 140 studs; the model was removed on one client: creature audio torn down and rebound, Warning and Telegraph independent |
| 10 | Primitive fallback body | Passed (simulated) | No crash, 1 body, brain and strikes unaffected; no marker-driven sounds |
| 11 | Movement audio after death and respawn | Passed | Only the controller's Sounds, no default character sounds |
| 12 | `ListenerCue` is not client-callable | Passed | No server handler; 4 client `FireServer` calls changed nothing |
| 13 | Recovery patches | Partly | `M5_NavVolume_Patch` and `M5_ListenerRig_Patch` run on a disposable copy of M4_AFTER: structure matches. Clips on the rebuilt rig, and the M2 to M4 patches in sequence: Untested |
| 14 | Breaker and vault audio playback | Untested | Not built (rejected, deferred to M7) |
| 15 | Owner manual listening check | Manual (owner, headphones) | All five passed: warning clearly audible; windup distinguishable from the warning; crouch, walk and sprint distinct; ambience does not overwhelm critical warnings; overall volume acceptable for the slice |
| 16 | Owner visual and general gameplay review | Manual (owner) | Accepted |
| 17 | 3 to 4 clients, late join, mobile | Untested | M7 (3 to 4 clients, late join), MVP (mobile) |

Resources, two-client runs: Studio RAM 1.7 to 3.0 GB per process with 10 to 14 GB free of 31.9, CPU 6 to 11 %, GPU memory 2.8 to 3.8 of 12 GB, at most 58 C. Server 56 fps heartbeat.

**Known issues (unresolved defects and limits)**
- Intermittent new-hunt failure: 1 unexplained in the #030 full run, 0 in about 14 later starts. Not reproduced, not fixed.
- Minor clipping of the Listener's arms against walls at a few spots (visual parts do not collide). Facility is near-dark before power, so the creature is hard to see there.
- Windup audio restarts for a bystander if the creature is restored mid-windup. Engine landing sounds are placeholders. Noise in the first 0.1 s after `Reset` is judged from the world origin (check in M6).
- A warned player reacquired late in a long hunt can be attacked after the windup alone (as specified); teammates trading attention can keep strikes landing on one of them; a player being removed can be struck in the ~0.2 s before removal.
- Stale boot warning `ContentId 203785492 ... Asset type does not match`.
- **Deferred:** M7 and MVP backlog in `docs/ROADMAP.md` ("M7 backlog from M5", "MVP backlog from M5"). **Deployment prerequisite:** grant the published experience access to the private audio assets and verify all other private asset permissions.

**Dependencies:** none added.

**Next:** M6, Extraction and round loop (planning phase; no M6 checkpoint created yet).

---

## 2026-12-08: M4 Vault and artifacts (Done; owner approved)

**Done**
- Server-owned vault lifecycle (`Locked → Authorized → Opening → Open`), 11 s server-driven opening, one loot roll per opening, reveal with placard and cell light, single carrier, drop and recovery. Contract: ARCHITECTURE §3 "Vault".
- Six outcomes at weights 450/280/170/70/27/3 of 1000. **Artifact effects are not implemented.**
- Five original Blender models imported as 18 meshes under the owner's account (uploads authorized per asset; no payment). Primitive fallbacks kept. Ids and specs: `assets/README.md`.
- Blind Eye description updated to match its model.

**Files**
- New: `src/shared/Config/Artifacts.luau`, `Vault.luau`; `src/server/ArtifactRoll.luau`; `src/server/Services/VaultService.luau`; `src/client/Controllers/VaultController.luau`; `tests/ArtifactRoll.spec.luau`; `places/recovery/M4_Vault_Patch.luau`; `assets/` (README, 5 `.blend`, 5 FBX); `docs/screenshots/M4_*`.
- Changed: `TaskService.luau` (calls `VaultService.Authorize()`), both `Main` boot lists, `.gitignore`, `CLAUDE.md`, docs.
- No code dependencies added.

**Studio changes** (`UNSEALED_M4_WORKING`, reproduced by the M4 patch): see ARCHITECTURE §7 "M4 additions". Also fixed: primitive artifact pivots were at the Base centre, so models sank into surfaces. Canonical result: `UNSEALED_M4_AFTER.rbxl`.

**Decisions** (owner): six canonical outcomes; VaultService is the only writer of `VaultDoor.State`; server-driven animation, no flashing or camera shake; secrecy until `Open`; one carrier, team rewards wait for M6; effects are data only; hybrid assets (primitive door and pedestal, custom artifacts).

**Tests** (simulated = Studio hooks or injected input; networked = real server with 2 local clients)

| # | Test | Result | Evidence |
|---|---|---|---|
| 1 | 100k rolls within ±0.5 points (ROADMAP) | Passed | Spec. Observed C 45.187, U 27.955, R 16.987, E 6.905, L 2.660, F 0.306 % (config 45 / 28 / 17 / 7 / 2.7 / 0.3) |
| 2 | Same seed, same result (ROADMAP) | Passed | Spec |
| 3 | Opening plays on every client (ROADMAP) | Passed (networked) | Same door pose at +3/+6/+9 s on both; no artifact or attribute before Open; same reveal and placard |
| 4 | Picked up only once, in range (ROADMAP) | Passed (networked + simulated) | Take race 0.4 ms apart: 1 carrier. Far request refused (`reach`) |
| 5 | Door race | Passed (networked) | 0.25 ms apart: 1 roll, second refused (`state`). Race input was scripted on both clients |
| 6 | Carrier disconnect | Passed (networked) | One drop, same artifact, other client took it |
| 7 | Death drop, invalid spots, Reset, blocked entrance, no door push | Passed (simulated, solo) | Server hook; invalid spots → pedestal; entrance blocked until Open; Reset mid-opening cancels all |
| 8 | Puzzle and breaker → vault `Authorized` | Passed (networked) | Both clients |
| 9 | Desktop run with real input | Passed (automated, solo) | Computer Use clicks and E holds: puzzle → breaker → door → take |
| 10 | Mesh import (5 models) | Passed | Triangles, sizes, bottom-centre pivot, front −Z, prompt, collision flags, owner of all uploads |
| 11 | Mesh artifacts: reveal, take, drop, retake (all 5) | Passed (simulated, solo) | Forced roll; flush on pedestal and floor. For the last four: door via hook, E hold injected through Studio MCP, drop via `DropFrom` |
| 12 | M1 regression, navigation | Passed (solo) | Speeds and noise tiers, flashlight, terminal; spawn → cell → power room |
| 13 | Specs and static checks | Passed | 35/35; `selene` 0/0; `stylua --check`; `rojo build` |
| 14 | 2-player resources | Passed | CPU 6–12 %, free RAM ≥ 10.7 GB, GPU ≤ 43 %, VRAM ≤ 3.1 GB, ≤ 53 °C (graphics not lowered) |
| 15 | Checkpoint integrity | Passed | AFTER = WORKING by SHA-256; all chunks decompress; 18 mesh ids present |
| 16 | Late-client synchronization | **Untested**, deferred to M7 | `AddPlayers` is refused from MCP scripts. Steps: open the vault and take the artifact, add a client, check door pose, placard, `Holder`, no carry line; repeat with a join during Opening |
| 17 | 4-player test | Deferred | M7 |
| 18 | Mobile | Deferred | MVP |
| 19 | Recovery patch from a clean checkpoint | Untested | |
| 20 | Desktop performance / scene budgets | Untested | Not re-measured in M4 |

The 2-player runs (3–6, 8, 14) used the primitive templates, before the mesh imports.

**Known issues**
- Visual: ROADMAP "M7 visual polish backlog".
- No vault audio or alarms yet (licensed audio, M7).
- A dropped artifact always faces world −Z.
- Console: known `rbxassetid://203785492` warning only.
- Owner/reviewer visual reviews of M2 and M3 are still pending.
- MCP `user_keyboard_input` completed the 0.75 s Take hold (it had not completed holds in M3).

**Next**
- M5 The Listener, in a fresh session. Handoff: `docs/CURRENT_MILESTONE.md`.

---

## 2026-12-08: M3 Electrical restoration (Done; owner approved)

**Done**
- Backups: `UNSEALED_M3_BEFORE.rbxl` and `UNSEALED_M3_WORKING.rbxl` copied from the canonical `UNSEALED_M2_AFTER_FIXED.rbxl` (hashes matched). M2_AFTER_FIXED and M3_BEFORE set read-only. Work happened in WORKING only (local file, PlaceId 0). Nothing was published or saved to the cloud.
- Electrical task, server-authoritative. Flow: junction box panel → wire puzzle → main breaker → power restored → vault `Authorized`.
  - Puzzle: 5 lettered and coloured feeds go to 5 numbered terminals. The solution is a seeded permutation. The panel's load schedule shows 2 known pairs; an ammeter shows how many feeds sit correctly. Wrong wires can be pulled or displaced, so no restart is needed.
  - The server owns the solution and seed. Clients only see `State`, `Snapshot` and `Known`.
  - Co-op: one operator at a time with shared progress. "IN USE" is shown to others. Read-only viewing in Ready/Powered.
- Robustness (PROMPT #012):
  - The snapshot attribute is atomic and carries a revision. Each open gets a session id, so old-session requests are refused.
  - The UI recovers within 1 s after a rejected, stale or lost request.
  - The lock is released on close, walk-away, loss of sight, death, leaving and solving.
  - `OpenPanel` prevents the terminal and junction box panels from overlapping.
  - The breaker is atomic and idempotent, with exactly one High noise emission.
- InteractionService gained a server line-of-sight check and an exported `CanReach`. NoiseService counts non-footstep emissions in Studio (`workspace.NoiseCount_<source>`).
- Visual feedback:
  - Lamps per terminal plus a circuit lamp. The breaker has a ReadyLamp with an amber glow in Ready.
  - Power-on: the switchgear lamps turn green, the lever swings up, the tube drops out for 0.2 s and returns brighter.
  - All players see a 4 s caption "POWER RESTORED / VAULT ACCESS AUTHORIZED". No audio (waits for M7 licensed assets).

**Files**
- New:
  - `src/shared/Config/ElectricalTask.luau`
  - `src/server/ElectricalPuzzle.luau`
  - `src/server/Services/TaskService.luau`
  - `src/client/Controllers/ElectricalTaskController.luau`
  - `tests/ElectricalPuzzle.spec.luau`
  - `places/recovery/M3_Electrical_Patch.luau`
  - `docs/screenshots/M3/01_panel_before.jpg`, `02_circuit_completed.jpg`, `03_breaker_ready.jpg`, `04_power_restored.jpg`
- Changed:
  - `src/server/Services/InteractionService.luau`: `CanReach` with line of sight, `OpenPanel`.
  - `src/server/Services/NoiseService.luau`: Studio emission counter.
  - `src/server/Main.server.luau`, `src/client/Main.client.luau`: Boot lists.
  - `docs/ARCHITECTURE.md`, `docs/ROADMAP.md`, `docs/DEVLOG.md`, `places/README.md`.
- No dependencies. The planned `src/shared/Seed.luau` was dropped (the puzzle seed is private to the server).

**Studio changes** (WORKING, Edit mode via MCP; reproduced by `places/recovery/M3_Electrical_Patch.luau`)
- `JunctionBoxWall.Panel.PromptAttachment` + ProximityPrompt (Open / "JUNCTION BOX JB-2" / E / Max 8 / Hold 0 / LOS).
- `BreakerLamp` ×6 renamed `TerminalLamp1..5` and `CircuitLamp`, in z-descending order. That order reads 1→5 left to right from the panel. The first plan had the order reversed.
- New `PowerRoom.Props.MainBreaker`: Plate, Hinge, Handle, ReadyLamp + `ReadyGlow` PointLight, PromptAttachment + prompt (Engage / "MAIN BREAKER" / Hold 0.5 / Max 8 / LOS). Handle and ReadyLamp have CanQuery off: the lowered lever first blocked the prompt's line of sight.
- Facility: 496 → 507 instances, 389 → 393 parts, 22 → 23 lights. No runtime attributes were saved into the place.
- Rollback: restore `UNSEALED_M3_BEFORE.rbxl`. Code: `git checkout` the 4 changed files and delete the new ones.

**Decisions** (owner-approved in PROMPT #012 and the final approval)
- 5 feeds / 5 terminals, 2 known pairs plus an ammeter. Single operator, shared progress. Breaker noise `High`; wiring makes no noise. Visual-only power-on feedback.
- Session id is the 1st of the 5 `ElectricalTask` arguments. Read-only sessions (Ready/Powered) accept Close only and are cleaned up like the others.
- Reach is the configured prompt distance plus `ElectricalTask.DistanceSlack = 2`. That covers walking at 12 st/s with about 0.15 s latency; the config documents it. It replaces the M1 "+4". The M1 terminal keeps its own `Interaction.DistanceSlack = 4`.
- `OpenPanel` is cleared on every exit path.
- Exactly-once noise is checked with a Studio-only server counter, not `OnNoise`: `execute_luau` runs a separate module instance (verified), so test-side subscribers never see game events.
- Completion time (30–60 s) is a design target only.
- Skills loaded: `fwjelaa-secure-remotes`, `fwjelaa-ui-builder`. `fwjelaa-system-builder` and `rbx-unit-test` were not loaded; the existing service and spec patterns covered them.

**Tests**

| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Solving sets the vault to `Authorized` (ROADMAP) | Passed | Solo and 2-player: solve → `Ready`; breaker → `Powered`, `VaultDoor.State = Authorized`, server log `power restored by -1; vault Authorized` |
| 2 | Wrong solutions through remotes rejected (ROADMAP) | Passed | Specs: rotations and swaps never solve. Play: a wrong full arrangement stays `Wiring`/`Locked`. Breaker in `Wiring` is refused (`state`), no noise |
| 3 | Two players without desync (ROADMAP) | Passed | 2-player run: P1 operates, P2 refused (`inuse`, prompt "IN USE"). Both clients read identical snapshots and lamps through rev 12. P1 walks away and is released; P2 takes over, fixes a wrong pair with the ammeter and solves. P1 reopens read-only while P2's panel is open |
| 4 | Real UI playthrough | Passed | Solo, E key and mouse clicks only: solved from the displayed schedule and ammeter; a wrong wire was corrected by pulling and re-routing; close and reopen worked |
| 5 | Malformed requests | Passed | Rejected: wrong arg count, string session, bad action, 1.5, NaN, inf, feed 99, negative revision, extra argument, wrong session, Patch after Ready (`state`), no-change |
| 6 | UI recovery after rejection | Passed | A rejected `nochange` request; input unlocked and the next patch was accepted after about 1 s |
| 7 | Old session | Passed | After a reopen, the old session's Close and Patch were rejected (`session`); the new session kept the lock and stayed open |
| 8 | Lock release | Passed | Walk-away and death: `Operator = 0`, `OpenPanel` cleared, panel hidden, progress kept. Disconnect: P2 was kicked while holding a read-only panel; the server cleaned up and the state was unchanged |
| 9 | Breaker only after a valid physical interaction | Passed | Solo: a real 0.5 s E hold (Computer Use) → Powered. A forced local re-enable plus 2 more holds → `state`. 2-player: both clients held the prompt (`InputHoldBegin/End`) |
| 10 | Noise exactly once | Passed | `NoiseCount_breaker = 1` after every breaker attempt, solo and 2-player |
| 11 | Modal conflict with the SecurityTerminal | Passed | Junction box refused (`otherpanel`) while the terminal panel is open, and the reverse. The terminal still opens and closes normally with the new line-of-sight check |
| 12 | Rate limit | Passed | A burst of 12 requests: all rejected (`session`, then `rate`) |
| 13 | Specs | Passed | 28/28 (20 existing + 8 `ElectricalPuzzle`; 1,000-seed validity, reproducibility, variety, patch rules) |
| 14 | Static checks | Passed | `selene` 0/0/0, `stylua --check` OK, `rojo build` OK |
| 15 | M1/M2 intact | Passed | Boot 4+4 modules; flashlight F toggles; SecurityTerminal works; Facility counts only grew by the M3 objects |
| 16 | Console | Passed | Server and both clients: only the known `rbxassetid://203785492` warning and expected test rejections |
| 17 | 2-player resources (Level01 graphics, 2 clients only) | Passed | Sampled every 2 s for about 9 min. Peak GPU memory 2,921 MB, GPU 55 °C, GPU load 78%. Free RAM ≥ 14.1 GB. Peak Studio total 7,752 MB over 4 processes. No instability. Quality restored to Automatic |
| 18 | Screenshots | Passed | `docs/screenshots/M3/01–04` |
| 19 | Truly simultaneous breaker triggers | Untested | The two 2-player holds ran 6 s apart (sequential tool calls). The second found the prompt already disabled. Same-frame handling relies on the non-yielding handler plus the state guard |
| 20 | 4-player test | Deferred | M7 (owner policy) |
| 21 | Mobile | Deferred | MVP; no mobile-specific M3 work. The panel uses `Activated` and the ProximityPrompt is tappable |

**Known issues**
- MCP `user_keyboard_input` key down/up does not complete a ProximityPrompt hold. Solo breaker tests used Computer Use `hold_key`; the 2-player test used `InputHoldBegin/End`.
- The ReadyGlow is subtle in Ready. Revisit in the M7 lighting pass.
- The recovery patch is linted, not executed.
- New-player completion time has not been measured.

**Next**
- The owner approved M3 on 2026-12-08 and made `UNSEALED_M3_AFTER.rbxl` the canonical checkpoint. M4 starts from a copy of it.
- New workflow rule (CLAUDE.md): keep `docs/CURRENT_MILESTONE.md` during each milestone, and summarize or archive it at the end.
- M4 integration points:
  - Read `VaultDoor.State` (`Locked` / `Authorized`) on the server.
  - Take over writing the initial `Locked`; TaskService currently writes it at Init. Add `Opening` / `Open`.
  - `JunctionBoxWall.State` is public for any UI or entity logic.

---

## 2026-12-07: M2 Graybox facility (Done; 4-player test Deferred to M7; owner visual review pending)

**Done**
- Preflight: HEAD `3d55061`, clean tree, placeId 123215732655467, Rojo connected. The owner saved `places/UNSEALED_M2_BEFORE.rbxl` (113,605 B, valid header) before the first Studio change.
- Built `Workspace.Facility`: 6 room models (FreightElevator, MainCorridor + junction, PowerRoom, ServiceTunnel, SecurityAntechamber, VaultChamber + sealed cell) and the marker set. Layout, dimensions and hierarchy follow the approved plan (floor top Y −100; hierarchy in ARCHITECTURE §7).
- Loop junction → power room → service tunnel → antechamber kept; power room and antechamber each have two exits.
- Vault chamber cover: CoolantTank (−12,−172), crate stack near (12,−162), MachineLow (−6,−186), Generator (13,−188), plus 5 ribs with pilasters. Lanes ≥ 13.25 wide, so no unavoidable pursuit trap.
- Atmosphere pass: industrial silhouettes (cage, pipes, ribs, pilasters, beams, switchgear, booth, lockers), motivated practicals (22 lights, 6 shadowed), light-coded wayfinding (cyan circulation, amber task, red vault), stencilled junction arrows, freight-lift sign, hero vault door (Ø16 disc, hub, spokes, pistons, clamps, key light).
- Lighting baseline (Studio-owned): `LightingStyle = Realistic`; final values in VISUAL_DIRECTION §3.
- `SpawnLocation` moved to `Facility.Markers.PlayerSpawn` (decal removed). M1 Terminal moved to `SecurityAntechamber.Props.SecurityTerminal` ("SECURITY TERMINAL S-01"). The rest of `M1TestArea` deleted (kept in the BEFORE checkpoint).
- Flashlight recalibrated (config only): Brightness 5 → 1.8, Angle 55 → 50, Range 45, own-light shadows on.

**Files**
- `src/shared/Config/Flashlight.luau`: values and comment.
- `docs/ARCHITECTURE.md` (flashlight shadows, Facility section, measured budgets), `docs/VISUAL_DIRECTION.md` (§3 final values), `docs/ROADMAP.md`, `docs/DEVLOG.md`, `places/README.md`.
- No new scripts, services, remotes or dependencies.

**Studio changes** (via MCP, not saved to the cloud)
- Created `Workspace.Facility` (389 parts, 496 instances, 0 MeshParts/decals/textures/particles).
- Moved and modified SpawnLocation and the M1 Terminal; deleted `Workspace.M1TestArea`. Baseplate untouched.
- Lighting: properties changed; SunRays disabled; Atmosphere and Bloom retuned; ColorCorrectionEffect `Grade` added. Sky and DepthOfField untouched.
- **Pre-M2 Lighting (rollback values):** LightingStyle Soft, PrioritizeLightingQuality true, Ambient/OutdoorAmbient (70,70,70), Brightness 3, ColorShift (0,0,0), EnvironmentDiffuse/SpecularScale 1/1, GlobalShadows true, ShadowSoftness 0.2, ClockTime 14.5, Latitude 0, Exposure 0, Fog (192,192,192) 0–100000. SunRays on 0.01/0.1. Atmosphere Density 0.3, Offset 0.25, Color (199,199,199), Decay (106,112,125), Glare 0, Haze 0. Bloom 1/24/2. No ColorCorrection. SpawnLocation at (0,0.5,0) with its Decal. Terminal pivot (59,2,−14.25), yaw 180, DisplayName "TERMINAL T-01".
- Full rollback: delete `Workspace.Facility`, copy SpawnLocation and M1TestArea back from `UNSEALED_M2_BEFORE.rbxl`, restore the values above. Code: `git checkout -- src/shared/Config/Flashlight.luau`.

**Decisions**
- `LightingStyle = Realistic` replaces VISUAL_DIRECTION's `Technology = Future` (deprecated, not scriptable; checked with rbx-docs-search). Needed for shadowed local lights.
- Ambient (76,82,94) + Exposure 0.35, far above the near-black start value: under Realistic the dark concrete went pure black at (10,12,15). Darkness stays oppressive; routes stay readable.
- Own flashlight casts shadows (not self-occluded under Realistic; cost within noise). Teammates' lights stay shadowless.
- Per-room Shell/Props/Lights folders (not global Props/Lights folders) so each room can become a RoomTemplate later.
- Markers that sit in or on geometry carry an `Approach` Attachment on navigable floor; nav tests and future systems path to it.
- Room sizes and light counts set the per-room budgets in ARCHITECTURE §9.
- **Multiplayer testing strategy (owner, after the crash):** 2-player local Studio testing with reduced graphics quality is the default multiplayer check during the slice. 3–4 clients only with explicit owner approval. The full 4-player test stays required before the slice is release-ready and is deferred until a stable test environment exists (M7 at the latest). Four-player requirements and the 1–4 expedition size are unchanged. Recorded in CLAUDE.md, ROADMAP and ARCHITECTURE §8.

**Tests**

| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Every intended room reachable | Passed | PathfindingService Success for Player agent (r 2, h 5) and Listener agent (r 2.5, h 9) to every room; VaultCell Success only with the door's collision disabled in the playtest (NoPath when closed, by design) |
| 2 | Elevator → power room → vault → back | Passed | `character_navigation` walk spawn → power → tunnel → vault → cage; paths both ways, no Jump waypoints (Vault door ↔ Extract 202 studs) |
| 3 | Four-player movement | Partly Passed; 4-player test **Deferred** due to hardware limitations, not Passed (attempt aborted by a PC crash, see Known issues) | Clear widths after props: landing gate 9.75, corridor 9.75–10.75, doors 9.75, power north door / tunnel / antechamber west door 7.75, checkpoint shutter 8.25, vault arch 11.75, vault lanes ≥ 13.25. The 2-abreast proxy agent (r 3) fails only mid-corridor (navmesh voxel quantization; measured width 9.75). Owner's 4-player test below |
| 4 | No collision gaps or inaccessible spaces | Passed | Floor-gap ray scan: no gaps. Seam scan: no leaks. Headroom ≥ 10 everywhere. 0 parts below Y −102, 0 unanchored. Openings and props excluded from scans by design |
| 5 | Listener navigation | Passed (provisional size) | Listener agent Success on the whole loop and Spawn → L1/L2/L3; all markers clear for a 4.6×9×4.6 box |
| 6 | Atmosphere with visibility | Passed (visual review) | First-person playtest screenshots per room (below) |
| 7 | Flashlight useful | Passed | Tested 5/45/55 (blown out), 2.5/45/60, 1.4/40/50, 1.8/45/50 (chosen); shadows and self-occlusion tested separately; runtime light reads 1.8/45/50, Shadows true; F toggles on and off |
| 8 | M1 systems intact | Passed | Boot 3+3 modules; 20/20 specs; noise on facility floors: idle None, walk Moderate, sprint High, crouch Low; SecurityTerminal: E opens panel, E closes it, prompt restored; flashlight toggle |
| 9 | Desktop performance | Passed | 6 views: 60.0 fps avg (capped), worst frame 53.4–54.4 fps; max 10.7k tris / 132 draw calls (vault). Studio memory ~3,000 MB (includes the editor) |
| 10 | Scene analysis | Passed | Facility 389 parts / 496 instances / 22 lights (6 shadowed); `GetUnparentedInstancesAsync`: 0 |
| 11 | Organized and named | Passed | Hierarchy matches ARCHITECTURE §7 |
| 12 | Real first-person screenshots | Passed | Playtest, character camera: elevator, corridor, junction, power room, tunnel, antechamber, vault, flashlight off/on, terminal panel |
| 13 | Static checks | Passed | `selene` 0/0/0, `stylua --check` OK, `rojo build` OK |
| — | AFTER checkpoint | Passed | `places/UNSEALED_M2_AFTER.rbxl` saved by the owner at the PC: 129,444 B, valid `<roblox!` binary header, ends with `</roblox>`. All 1,908 chunks decompressed (zstd) and parsed read-only: 604 instances, 95 classes. Holds `Facility`, all 6 rooms, every marker, `SecurityTerminal` ("SECURITY TERMINAL S-01"), `Grade`; no `M1TestArea`/`DarkRoom`. Part 379 + WedgePart 10 = 389 and SpotLight 4 + PointLight 12 + SurfaceLight 6 = 22 lights, matching the live Facility. BEFORE parsed the same way: 140 instances, `M1TestArea` present, no Facility |
| — | Rojo sync after the save | Passed | Studio placeId 123215732655467, Edit mode; `ServerStorage.__Rojo_SessionLock` present; `rojo serve` listening on 34872 with connections from Studio; Studio's `Shared.Config.Flashlight` source matches the file (1,035 chars, M2 values) |
| — | Console | Passed | Only the known `rbxassetid://203785492` warning |
| — | Mobile | Deferred | MVP (platform priority) |

Per-view measurements (Client, eye height, flashlight on):

| View | Avg fps | Worst fps | Triangles | Draw calls |
|---|---|---|---|---|
| Spawn | 60.0 | 54.1 | 4,076 | 31 |
| Corridor | 60.0 | 54.4 | 5,925 | 92 |
| Junction | 60.0 | 54.2 | 5,277 | 90 |
| Power room | 60.0 | 54.2 | 1,774 | 27 |
| Antechamber | 60.0 | 53.4 | 4,996 | 70 |
| Vault | 60.0 | 54.1 | 10,674 | 132 |

**Controlled 2-player regression (2026-12-07 23:08–23:19)**
Setup: the local checkpoint file `UNSEALED_M2_AFTER.rbxl` opened in Studio (PlaceId 0); Test → Server & Clients, 2 players, started with Computer Use. Graphics quality Level01 in Studio and in both clients (`settings().Rendering.QualityLevel`), restored to Automatic afterwards. Nothing saved: the checkpoint's SHA-256 is unchanged (`95064b21…cffd`). Characters were driven with `Humanoid:MoveTo` along PathfindingService paths (agent r 2, h 5), positions sampled on the server.

| Check | Result | Evidence |
|---|---|---|
| Spawning | Passed | Both in the cage on the floor (HRP Y −96.9), 5.7 studs apart, velocity 0 |
| Corridor circulation | Passed | Both walked side by side from the cage to the junction (targets 6 studs apart), no stuck events; closest 1.2 studs (bodies touching), no fall |
| Doorway clearance | Passed, with one finding | Landing gate, corridor, junction doors, power-room north door, antechamber south door, vault arch: no stuck events. Antechamber west door: see the finding below |
| Service tunnel | Passed | Players crossed the tunnel in opposite directions at the same time: closest 1.5 studs at (−48, −139), no one stuck or fallen (lowest HRP Y −98.5 during the bump). P2 crossed in 7.9 s; P2 later went power room → tunnel → vault in 13.4 s |
| Flashlight replication | Passed | P1 on: server attribute true, P1 own light on (1.8, shadows on), P2 sees P1's head light on (no shadows). P1 off: P2 sees it off. P2 on: P1 sees it. Toggled through the `SetFlashlight` remote; the F key itself was not pressed |
| Return to extraction | Passed | Both walked vault → cage (16.5 s / 19.5 s) and ended inside the `ExtractionPoint` volume |
| Console | Passed | No project errors. Known `rbxassetid://203785492` warning. Client 2 logged Roblox CoreGui errors (`Invalid value for enum CreatorType` in PlayerList/TopBar), most likely because the local file has no place identity (PlaceId 0); not project code |
| Resources | Passed | 201 samples: GPU memory 1,130 → 2,481 MB max of 12,288 (≥ 9,633 MB free), RAM ≥ 17 GB free, 4 Studio processes ~7.9 GB, CPU low, GPU ≤ 49 °C. No alerts, no instability |

- **Finding (fixed, see below):** a character walking a path that hugs the tunnel's south wall (z ≈ −138.8) catches on the antechamber west door's jamb corner at (−19, −139) and stays stuck. Through the middle of the doorway it passes freely (18 studs in 2.5 s), and P2 used the same door at least three times without trouble. The doorway is wide enough for players; the risk is for AI agents (Listener, M5) whose PathfindingService waypoints hug walls. Possible fixes: chamfer the jamb, or handle it in M5 with path smoothing or a PathfindingModifier.
**West-door jamb fix (owner-approved, 2026-12-07 23:20–23:34)**
- Cause, reproduced in solo Play: on the route power room → antechamber, PathfindingService puts a waypoint at (−18.0, −135.5), on the antechamber face of `WallWest_2` just past its square south end. The character turns into that end face and wedges at (−19.2, −138.5), touching `WallWest_2` and `WallSouthB`. Straight wall-hugging and diagonal walks did not snag.
- Obstructing instance: `Workspace.Facility.Rooms.SecurityAntechamber.Shell.WallWest_2` (the doorway's north jamb; square corner at (−18, −138)).
- Change (Studio, one ChangeHistory step each):
  - `WallWest_2`: size (2,14,16) → (2,14,14), position (−19,−93,−130) → (−19,−93,−129). The jamb end moves from z −138 to z −136.
  - New `WallWest_2_JambBevel` (WedgePart, same Concrete, colour, anchoring and collision flags as the wall), size (14,2,2) at (−19,−93,−137): a 45° bevel from (−20,−138) to (−18,−136), full wall height. The tunnel wall `WallSouthB` still meets it along x −20, so the enclosure is closed.
  - A first 1×1 bevel (with a 1-stud fill block) still snagged (3/3) on the remaining flat face; it was replaced by the 2×2 bevel. The fill part was deleted.
  - Rollback: set `WallWest_2` back to (2,14,16) at (−19,−93,−130) and delete `WallWest_2_JambBevel`.
- Verification (solo Play; Studio window in the background ran the client at ~7 fps, so walk times are slow but equal on every route):

| Check | Result |
|---|---|
| Original route power room → antechamber (the snag) | Passed 3/3 (was Stuck 3/3) |
| Reverse antechamber → power room | Passed 2/2 |
| Tunnel ↔ antechamber near-wall routes, vault ↔ power room both ways | Passed |
| Pushes: hug z −138.8 east and west, diagonal into the bevel both ways, turn the corner, north/south past the bevel | Passed |
| Player agent (r 2, h 5) and Listener agent (r 2.5, h 9) paths through the west door, 5 routes each, both directions | Success, 0 Jump waypoints |
| Character walking the Listener agent's waypoints, both directions | Passed |
| Listener box (4.6×9×4.6) in the doorway | No blockers |
| Leak sweep (2,160 horizontal rays around the doorway) | 0 escaped, 0 non-facility hits |
| Floor and headroom grid inside the doorway area | All open cells have floor at Y −100, headroom ≥ 10 |
| Console | No project errors |

- Facility now 390 parts, 497 instances, 22 lights. Saved as `places/UNSEALED_M2_AFTER_FIXED.rbxl` with File → Save to File As (130,683 B, valid header, 610 instances; vs AFTER only +1 WedgePart plus Studio-internal services). `UNSEALED_M2_AFTER.rbxl` unchanged (SHA-256 `95064b21…cffd`). The open Studio document now points to the FIXED file.
- `places/recovery/M2_Facility_Rebuild.luau` predates the fix; `places/recovery/M2_JambFix_Patch.luau` applies it (linted, not executed).

**Finalization (owner-approved)**
- `UNSEALED_M2_AFTER_FIXED.rbxl` re-read from disk: `WallWest_2` size (2,14,14) at (−19,−93,−129) and WedgePart `WallWest_2_JambBevel` size (14,2,2) at (−19,−93,−137). The original AFTER file still has the pre-fix wall.
- It is the canonical M2 checkpoint; all earlier checkpoints are kept (places/README).
- 4-player test: **Deferred to M7** (hardware limitations; 2-player regression passed).
- Owner's ChatGPT visual review of the M2 screenshots: **Pending**.
- Testing stays desktop-first with 2-player local tests by default; tool-efficiency rules added to CLAUDE.md.

- Harness note: server-issued `MoveTo` on a client-owned character stopped reaching P1's client after an idle period (no geometry near it). Moving the driver to the clients fixed it. Not a project defect.

**Manual four-player test (owner; Deferred, hardware limitations)**: Studio → Test → Clients and Servers, 4 players.
1. All four spawn in the cage without overlapping or falling.
2. All four walk the main corridor side by side, then pass through the landing gate and junction doors together.
3. Two players pass each other in the service tunnel, including at the bend.
4. All four enter the vault chamber through the arch and spread behind the cover pieces.
5. All four cluster inside the cage (extraction volume).
6. Each toggles the flashlight; check that teammates' beams are visible in the dark tunnel.
7. Record any snag, stuck spot or frame drop with its location.

**Known issues**
- The corridor's middle stretch is dim between tube fixtures; readable with the flashlight. Revisit in the M7 lighting pass.
- 2-abreast proxy agent fails mid-corridor due to navmesh quantization, not geometry; the 4-player manual test is the authority.
- Listener size is provisional (r 2.5, h 9); re-run the nav tests if M5 changes it.
- Whether the Listener may enter the cage: decide in M5/M6.
- Teammate flashlight yaw-only (from M1): before multiplayer horror testing.
- Studio window minimized → blank captures; fixed during the session by restoring the window (owner request). No effect on the place.
- **Remote attempt at the AFTER checkpoint and 4-player test (owner on Remote Control): Blocked.** Computer use needs a one-time setup in the desktop app on the PC, so no Studio UI could be driven: no Rojo disconnect, no File → Download a Copy, no Test → Clients and Servers. MCP `save_place` was not used because this place is cloud-persisted (`persistedToCloud: true`), so it would create a cloud version. No new test results; `UNSEALED_M2_AFTER.rbxl` does not exist yet. Studio left open in Edit mode with all M2 changes unsaved.
- **M2 stopped by the owner** pending the checkpoint and 4-player test. Crash insurance while the place is unsaved:
  - `places/recovery/M2_Facility_Rebuild.luau`: read-only snapshot of the final `Workspace.Facility` (497 instances, tags, attributes, PrimaryParts) and the Lighting baseline, written as a standalone script. Run once in Edit mode on a place restored from `UNSEALED_M2_BEFORE.rbxl`; it refuses to run if `Workspace.Facility` exists. Parses cleanly (selene: 0 errors). **Not yet test-run** (running it would need the live facility removed).
  - `places/recovery/M2_build_commands.md`: every Edit-mode `execute_luau` call from the M2 session, verbatim and in order, with results.
  - Screenshots: `docs/screenshots/M2/` (10 files).
- **Back at the PC:** the owner saved `UNSEALED_M2_AFTER.rbxl` (verified above), so the checkpoint is no longer blocked. The recovery files stay as a second backup.
- **4-player attempt crashed the PC (2026-12-07 22:47).** Started through Computer Use (Test → Server + 4 clients). No test result.
  - Timeline: server and 4 clients launched 22:47:02–22:47:11. Two clients logged `RBXCRASH: OutOfMemoryGraphics` (22:47:13–14), one `RBXCRASH: FatalRuntimeError (RSL - panic)`. Windows hard-reset before 22:47:41: Kernel-Power 41 with BugcheckCode 0, no power-button press, no WHEA errors, no dump (`volmgr 46`, no pagefile configured).
  - Load at launch: 8 Studio processes (main Studio up 7+ h at ~2.7 GB, 2 idle Studio start-page windows, server, 4 clients), plus Blender, Brave and Discord. One GPU: RTX 3060.
  - Probable cause: GPU memory exhaustion while five Studio windows initialised their renderers at once, on a machine with no pagefile. The facility itself is small (≤ 10.7k tris, 22 lights per scene), but each window also allocates Realistic-lighting shadow maps.
  - Not UNSEALED alone: the same PC had 4 earlier unexpected shutdowns (2026-11-09, 11-14 ×2, 12-02), before the project began. A full OS reset from one app's GPU OOM points to a platform weakness (driver, PSU transients or hardware stability) as well.
  - Recovery check after the reboot: git tree unchanged (6 modified files, 2 untracked folders, HEAD `3d55061`); `UNSEALED_M2_AFTER.rbxl` intact (129,444 B, 604 instances, re-parsed); recovery files and all 10 screenshots intact (valid JPEG markers). Studio has two places open: the cloud dev place (placeId 123215732655467) and the local file `UNSEALED_M2_AFTER.rbxl` (PlaceId 0, not linked to the universe). Both hold `Workspace.Facility`: 6 rooms, 389 parts, 22 lights (6 shadowed), all markers, terminal tagged, Realistic + `Grade`. Both have all 19 Rojo-managed scripts matching the files on disk. The cloud place's Rojo panel shows Connected; the local-file Studio also holds a connection to `rojo serve`.
  - Safer retry plan (owner's go-ahead first): reboot, close Blender, browsers and idle Studio windows; one Studio only; start with 2 clients (3–4 only with owner approval); lower Studio's graphics quality for the client windows; watch GPU memory in Task Manager.
  - Pagefile (owner decision): Windows paging settings stay unchanged. Enabling a system-managed pagefile is an optional troubleshooting step for repeated crashes or missing crash dumps, not a prerequisite for UNSEALED development.

**Dependencies:** none added. No paid generative tools, no imported assets.

**Next: M3, Electrical restoration task.** Handoff:
- Start from a copy of the canonical checkpoint (`places/UNSEALED_M3_BEFORE.rbxl`), never the canonical file itself.
- Studio integration points:
  - `Workspace.Facility.Markers.ElectricalTaskPoint`: (−68.9, −95.5, −91), LookVector +X (towards the player). Its `Approach` Attachment is at (−65, −97, −91) on the floor.
  - `Workspace.Facility.Rooms.PowerRoom`: PrimaryPart `Bounds` (Door_Junction, Door_ServiceTunnel attachments).
  - `PowerRoom.Props.JunctionBoxWall`: the junction-box stand-in for the puzzle panel.
  - `PowerRoom.Props.Switchgear` ×4 and `SwitchgearLamp` ×4: breaker cabinets and indicators.
  - `PowerRoom.Lights.TaskLamp`: amber key light.
  - Vault: `Workspace.Facility.Markers.VaultDoorPoint` and `Rooms.VaultChamber.Props.VaultDoor`. M3 only sets the vault state to `Authorized`; the door's behaviour is M4.
- Code: a new service under `src/server/Services/`, a client controller under `src/client/Controllers/` and pure-data config in `src/shared/Config/`, each added to the explicit lists in `src/server/Main.server.luau` / `src/client/Main.client.luau`. Remotes go through `src/server/Remote.luau` (type, rate, distance and state checks). The panel opens with the existing tag + ProximityPrompt pattern (`InteractionService`, as used by `SecurityTerminal`).
- Acceptance (ROADMAP M3): puzzle → vault `Authorized`; wrong solutions sent through remotes rejected; 2-player test with no desync.

---

## 2026-12-07: M1 finalization (Done)

**Done**
- Owner saved `places/UNSEALED_M1_AFTER.rbxl`: 113,605 B, valid `<roblox!` header (binary format, so contents were not inspected byte-wise). Studio state at the time: placeId 123215732655467, `M1TestArea` with 25 parts, Rojo connected.
- Owner ran the manual two-player checks: **Passed** (flashlight visible to teammates, noise attributes, interaction sessions).
- Owner approved all documented M1 decisions.
- **Platform priority decision (owner):** the vertical slice (M0–M7) targets desktop. Mobile testing and optimization move to the MVP and no longer block M1–M7. Existing mobile controls stay. Multiplayer, security and desktop performance remain mandatory. Recorded in CLAUDE.md, ROADMAP, SKILLS and ARCHITECTURE.

**Final M1 acceptance**

| # | Criterion | Result |
|---|---|---|
| 1–5, 7–9, 12–14 | Movement, speeds, stance, server noise, no stance advantage, prompt UI, rejected interactions, respawn, lint/format/build, no errors, M0 intact | Passed (entry below) |
| 6 | Flashlight works and teammates see it | Passed (own: MCP playtest; teammate: owner's 2-player check) |
| 10 | Desktop and mobile controls | Desktop Passed. Mobile layout checked in the simulator. **Touch sprint toggle: Deferred** to the MVP. |
| 11 | Two-player sync | Passed (owner's manual check) |

**Known limitations, by milestone**
- Flashlight brightness and shadows: **M2** lighting pass.
- Teammate flashlight vertical orientation (yaw only): **before multiplayer horror testing** (by M5/M6).
- Crouch animation: later animation and polish pass.
- Landing noise: **M5**.
- `rbxassetid://203785492` warning: monitor (not project-related).
- Remaining mobile testing and optimization, including the touch sprint toggle: **MVP**.

**Next:** M2, Graybox facility.

---

## 2026-12-07: M1 Player and interaction (implementation and tests)

**Done**
- First-person movement: walk 12, crouch 6, sprint 20 (config); smooth speed and camera-height easing; desktop and touch controls; resets on respawn. No stamina.
- Server-derived noise (None/Low/Moderate/High) from server-observed root movement plus the accepted stance. Handles abnormal speed, teleports, respawn grace and falls (server raycast). `Emit`/`OnNoise` events for future machinery, tasks and The Listener. Studio-only readout.
- Flashlight: server-owned `Flashlight` attribute; each client draws its own (camera) and teammates' (head) lights; cleaned up on death and respawn; F / LIGHT button.
- Secure interaction: tagged `Interactable` + ProximityPrompt → server session → minimal industrial terminal panel; validated `Interaction` remote.
- Local `RateLimit` and `Remote` (validated RemoteEvent) helpers; local spec runner with 20 specs.
- Graybox `Workspace.M1TestArea` built through Studio MCP.
- Skills used: `rbx-unit-test`, `rbx-device-simulator-lua`, fwjelaa-systems candidate review (Net/RateLimit, not adopted). `fwjelaa-secure-remotes` / `fwjelaa-ui-builder` not loaded: the validation order and the 44 px touch-target rule were applied directly.

**Files**
- New: `src/shared/Config/{Movement,Noise,Flashlight,Interaction}.luau`; `src/server/{RateLimit,Remote}.luau`; `src/server/Services/{CharacterService,NoiseService,InteractionService}.luau`; `src/client/TouchButton.luau`; `src/client/Controllers/{CharacterController,FlashlightController,InteractionController}.luau`; `tests/{Run,RateLimit.spec,NoiseService.spec}.luau`.
- Changed: `src/server/Main.server.luau`, `src/client/Main.client.luau` (boot lists); `docs/ARCHITECTURE.md`, `docs/ROADMAP.md`, `docs/DEVLOG.md`, `tests/README.md`, `places/README.md`. `src/shared/Boot.luau` unchanged.

**Studio changes**
- Through Rojo: `ReplicatedStorage.Shared.Config.{Movement,Noise,Flashlight,Interaction}`; `ServerScriptService.Server.{RateLimit,Remote}` and `.Services.{CharacterService,NoiseService,InteractionService}`; `StarterPlayer.StarterPlayerScripts.Client.TouchButton` and `.Controllers.{CharacterController,FlashlightController,InteractionController}`; `ServerStorage.Tests.{Run,RateLimit.spec,NoiseService.spec}`.
- Created at runtime by the server: `ReplicatedStorage.Remotes.{SetStance,SetFlashlight,Interaction}`.
- Studio-owned, through MCP (one ChangeHistory recording each): `Workspace.M1TestArea` (Folder, 25 parts):
  - `MovementLane` (80-stud lane, amber marker every 10 studs, x = 20)
  - `FallLedge` (`Ledge` 12 studs high + `Ramp` wedge, z ≈ −55…−84)
  - `DarkRoom` (30 × 12 × 30 roofed room at x = 65, west doorway, two pillars, near-black concrete)
  - `DarkRoom.Terminal` (Model tagged `Interactable`, `DisplayName = "TERMINAL T-01"`; `Body`, `Screen`, `Lamp`; `Screen.PromptAttachment.ProximityPrompt`: E, hold 0, range 8, line of sight).
- Lighting, Baseplate and SpawnLocation untouched. Nothing saved to the cloud, nothing published.

**Decisions**
- Owner approved: local RateLimit instead of fwjelaa modules; touch sprint is a toggle that turns off when movement stops; terminal activation emits machinery noise.
- fwjelaa `Net`/`RateLimit` not adopted (see ARCHITECTURE §5). No dependencies added.
- CharacterService owns both stance and flashlight state (a separate FlashlightService would only hold one remote and one attribute).
- Noise bands sit midway between configured speeds (crouch 6 | 9 | walk 12 | 16 | sprint 20) so network jitter does not flip tiers.
- Unexplained teleports count as High; intentional server teleports must call `NoiseService.Reset` first.
- Flashlights cast no shadows: with this place's lighting, a shadow-casting light at the player's head lit nothing (self-occlusion, checked with probes). Brightness raised from 2.4 to 5. Revisit with M2 lighting.
- Touch buttons are placed relative to the live jump button: CAS discards a `SetPosition` made at bind time, and its frame changes shape with orientation.

**Tests** (Studio MCP playtests unless noted)

| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | First-person movement works | Passed | Camera stays LockFirstPerson; W moves; screenshots taken |
| 2 | Walk/crouch/sprint use configured speeds | Passed | Server `WalkSpeed` 12 / 6 / 20; measured 11.9–12.3, 5.4–6.9, 19.8–20.8 st/s at normal FPS |
| 3 | Stance changes responsive and stable | Passed | Stance attribute follows key presses; camera offset eases to −1.6 and back; no rejections in normal play |
| 4 | Server noise tiers match movement | Passed | Walk → Moderate, sprint → High, crouch → Low, stopped → None; specs for teleport, respawn, jump, long fall, vertical-only and NaN |
| 5 | Invalid stance/noise requests give no advantage | Passed | Client spammed `SetStance("Crouch")` while sprinting at 20: noise stayed High (one Moderate sample at 14.8). 7 malformed stance and 2 malformed flashlight requests rejected. A noise remote does not exist. |
| 6 | Flashlight works; others can see it | Passed (own) / Manual → **Passed** by owner (teammate) | Own light lights the dark room (screenshots `M1_Final_LightOff/On`); teammates' head lights need two clients |
| 7 | Prompt opens and closes its UI | Passed | E opens the panel (prompt hides locally); RUN CYCLE (mouse click) counted Activations and emitted `terminal:Moderate`; E and CLOSE close it |
| 8 | Invalid, distant and spammed interactions rejected | Passed | From the Client: no session → `nosession`; untagged target, string target, bad action, extra arg → rejected; 40× spam → 5 accepted, 35 `rate`; 40 studs away → `reach` and the server closed the panel; walking out of range → watchdog closed it in 0.6 s |
| 9 | Recovery after respawn | Passed | Killed while crouched with the light on: light off at death; new character Walk / light off / WalkSpeed 12 / camera offset 0; controls worked after respawn; open panel closed on death; touch buttons kept their places |
| 10 | Desktop and mobile controls | Passed (desktop, mobile layout) / **Deferred** to MVP (touch sprint toggle) | Device simulator iPhone 17 Pro landscape and iPhone 7 portrait + landscape (after a live rotation): no overlap or off-screen elements, panel text fits, 44 px buttons; tapping panel buttons works. The RUN toggle could not be confirmed through simulated clicks. |
| 11 | Two-player sync | Manual → **Passed** by owner | Steps below |
| 12 | Selene, StyLua, Rojo build | Passed | `selene src tests`: 0/0/0; `stylua --check src tests`: exit 0; `rojo build`: ok |
| 13 | No project runtime errors | Passed | Final console: both boot lines, 20/20 specs, no errors. Only the known `rbxassetid://203785492` warning (M0 known issue) and the expected throttled `[Remote] … rejected` warnings during exploit tests. |
| 14 | M0 functionality intact | Passed | Both bootstraps boot (3 modules each); CameraMode LockFirstPerson; Rojo sync and Studio-owned objects intact |
| — | Unit specs | Passed | `ServerStorage.Tests.Run`: 20 run, 20 passed (RateLimit 7, NoiseService 13), twice |

**Manual verification steps for the owner**
1. *Two players:* Test → Clients and Servers → 2 players. Player 1 walks into the DarkRoom and presses F. Player 2 should see a light on Player 1's head pointing where Player 1 faces (yaw only). Toggle off; it should go dark for Player 2. Kill Player 1 (reset): the light disappears.
2. *Two players, noise:* in the Server window, select each character and watch `Stance`/`NoiseTier` attributes while each player walks, crouches and sprints.
3. *Two players, interaction:* both open the terminal; each RUN CYCLE raises `Activations` for both panels; one walking away closes only their own panel.
4. *Touch sprint toggle:* Device Simulator (any phone) → Play. Hold the thumbstick forward, tap RUN: the readout shows `STANCE Sprint`, `NOISE High`. Release the thumbstick: stance returns to Walk.

**Known issues**
- Studio throttled the playtest to about 6–8 FPS while the window was unfocused, and characters then moved at 8–13 st/s. Noise correctly followed the real movement. Tier checks were done at normal FPS.
- Teammates' flashlights point along the head's yaw only (no pitch replication). Acceptable for M1; revisit if needed.
- Crouch has no animation or collision-height change; teammates do not see a crouch pose. Needs an animation asset (owner's call).
- A Studio-only debug readout (`PlayerGui.NoiseDebug`) shows at bottom left in Studio playtests; it never appears in live servers.
- `screen_capture` during play sometimes shows a drifted camera; the execute_luau harness resets a Scriptable camera. Test artefact only.
- ProximityPrompt `Triggered` from out of range cannot be produced from the client, so that server rejection path is covered only by code review.
- Landing noise is not modelled yet (M5 decides).
- The M0 `rbxassetid://203785492` warning persists (not project-related).

**Dependencies:** none added.

**Next:** see the finalization entry above.

---

## 2026-12-07: M0 Foundation, verification (Done; awaiting commit approval)

**Done**
- The owner installed the toolchain: Rokit v1.2.0 and `rokit install`.
- Rojo plugin installed; `rojo serve` connected to the dev place.
- Sync verified, playtest run, lint and format checks pass, checkpoints taken.
- GDD canonical rarities set by the owner.

**Tool versions:** rokit 1.2.0, Rojo 7.7.1 (server and plugin), StyLua 2.6.0, Selene 0.33.0.

**Studio changes** (all through Rojo; nothing was edited directly with MCP):
- Added `ReplicatedStorage.Shared` (Folder) and `.Boot` (ModuleScript).
- Added `ServerScriptService.Server` (Folder) and `.Main` (Script).
- Added `StarterPlayer.StarterPlayerScripts.Client` (Folder) and `.Main` (LocalScript).
- Added `ServerStorage.Tests` (Folder, empty: README.md is not synced).
- Changed `StarterPlayer.CameraMode` from Classic to LockFirstPerson.
- While Rojo is connected, its own temporary object `ServerStorage.__Rojo_SessionLock` exists. It is removed when Rojo disconnects.

**Checkpoints**
- `places/UNSEALED_M0_BEFORE.rbxl`: 88,265 B, valid `<roblox!` header.
- `places/UNSEALED_M0_AFTER.rbxl`: 92,255 B, valid header. Contains Boot/Main, Baseplate and SpawnLocation; no Rojo lock.
- No cloud save was made (owner's choice).

**Files changed after the first entry:** `docs/GDD.md` (rarities), `docs/DEVLOG.md`, `docs/ROADMAP.md`, `places/README.md`.
`src/shared/Boot.luau` was edited for the sync test and reverted, so it is byte-identical in content.

**Tests**

| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Tools installed and versions recorded | Passed | `--version` output above |
| 2 | Verified backup of the original place | Passed | `UNSEALED_M0_BEFORE.rbxl` exists and has a valid header |
| 3 | Rojo connected to the correct place | Passed | MCP shows placeId 123215732655467 (universe 10782099944); Rojo server project "UNSEALED", 7.7.1 |
| 4 | Managed containers and bootstraps present | Passed | All four paths exist with the correct classes |
| 5 | Controlled edit syncs | Passed | The marker `M0-SYNC-TEST` appeared in `Shared.Boot.Source`, then disappeared after the revert |
| 6 | Studio-owned objects survive the sync | Passed | `Workspace.Baseplate` (+Texture) and `Workspace.SpawnLocation` (+Decal) intact; `Lighting` untouched |
| 7 | Both bootstraps run in a playtest | Passed | Console: `[UNSEALED] Server boot complete (0 modules, place 123215732655467)`, then the Client line |
| 8 | First-person camera | Passed | Client `CameraMode=LockFirstPerson`, camera 0.63 studs from the head, screenshot taken at eye level |
| 9 | No project runtime errors | Passed | See the note below |
| 10 | Selene and StyLua | Passed | `selene src`: 0 errors, 0 warnings. `stylua --check src tests`: exit 0. `rojo build` also exits 0. |
| 11 | Docs exist | Passed | CLAUDE.md, README.md, the 6 files in `docs/`, and `places/README.md` |
| 12 | Post-M0 checkpoint | Passed | `UNSEALED_M0_AFTER.rbxl` verified |
| 13 | DEVLOG/ROADMAP reflect the results | Passed | This entry |

Not tested: multi-client playtest (not needed for M0); mobile layout (no UI yet).

**Known issues**
- **Console warning:** `ContentId: rbxassetid://203785492 failed due to: Asset type does not match requested type` (×3) during the playtest.
  - No instance in the place DataModel or the player character references it, so it is not project-related; probably a Studio, CoreGui or plugin asset.
  - Watch whether it persists.
- **Rokit PATH:** after self-install, terminals opened before it need `$env:Path += ";$env:USERPROFILE\.rokit\bin"` until the user signs out and back in.
- The Claude Code auto-mode classifier blocks Claude from running downloaded installers, so tool installs stay a manual step for the owner.

**Dependencies:** none at runtime. Dev tools are pinned in `rokit.toml`.

**Next:** M1, Player and interaction (see the handoff in ROADMAP and the M1 row in SKILLS.md). Waiting for the owner's approval to make the initial git commit.

---

## 2026-12-07: M0 Foundation (setup)

**Done**
- Planning approved.
- Git repo initialized.
- Rokit v1.2.0 downloaded from the official GitHub release; SHA-256 matches the release digest `f9ba1704…96d`.
- Project files, bootstraps and docs written.

**Files**
- `.gitignore`, `rokit.toml`, `default.project.json`, `selene.toml`, `stylua.toml`
- `src/shared/Boot.luau`, `src/server/Main.server.luau`, `src/client/Main.client.luau`
- `tests/README.md`, `places/README.md`
- `CLAUDE.md`, `README.md`
- `docs/GDD.md`, `docs/ARCHITECTURE.md`, `docs/ROADMAP.md`, `docs/VISUAL_DIRECTION.md`, `docs/SKILLS.md`, `docs/DEVLOG.md`

**Studio changes:** none yet. The place was confirmed as "roblox game", placeId 123215732655467, universe 10782099944, Edit mode.

**Decisions** (owner):
- Tone: suspense-led, minimal blood.
- Slice death: spectate until the round ends.
- Downed/rescue and Remote Operator: MVP.
- No sprint stamina.
- Exterior: snowy mountains.
- Broadcaster/Reflection reference swap: documented; the files are not renamed.
- Listener and Origin: original silhouettes required.
- Extraction rewards: team-shared preferred.
- Broken Clock: canonically Epic.
- fwjelaa modules: candidates only, none vendored.

**Decisions** (technical):
- Rojo 7.7.1, StyLua 2.6.0 and Selene 0.33.0 pinned in `rokit.toml`.
- Each service node uses `$ignoreUnknownInstances`.
- Place checkpoints are kept out of git (`places/README.md`).
- `Boot` is one shared lifecycle with an explicit order and no swallowed errors.

**Blocker (resolved):** the Claude Code auto-mode permission classifier blocked Claude from running `rokit.exe self-install`, so the owner ran the toolchain install.

## #058 — M6 repair acceptance and M7 reconciliation (2026-12-11)
**Done:** verified baselines (main at 2fc421d incl. the authorised token-efficiency policy commit; origin/main f592f6c; protected hashes unchanged). Reviewed `bc6ab50`: connections owned per character and released on removal; `release` idempotent and also run before re-tracking; Died still only stops audio; the Inspect hook is the pre-existing `RunService:IsStudio()` hook (frozen M6 has it) with one added field; no probe in `src/`; diff is EOL-only noise in the repair worktree. Repair candidate hashed and made read-only; Studio was already closed. Committed P2A tests (`33041fe`) and cherry-picked the repair onto main (`e7d6b04`, clean, no conflict). M7_WORKING synced and saved.
**Files:** `src/client/Controllers/MovementAudioController.luau`, `tests/README.md` (via cherry-pick); places README, DECISIONS, DEVLOG, CURRENT_MILESTONE.
**Identities:** frozen M6 `2562:efef5245` (61); repaired M6 `2562:08865266` (61); M7 before repair `2606:2cec6144` (62); **M7 now `2606:4b206165` (62)**, #055 naming/normalisation (`.server`/`.client` stripped, CRLF to LF, adler32).
**Tests:** combined 146/146 Passed (simulated, solo Play on M7_WORKING after Rojo sync); Selene 0 warnings, StyLua clean (a CRLF checkout of the cherry-picked file was normalised to LF first). Bounded movement-audio check on M7 (solo, real engine): after 3 respawns `characters=1`, `owned=1`, footsteps counted (5). The 10-reset retention experiment was not repeated; the weak-reference/GC check was not possible (`collectgarbage("collect")` is blocked in Studio). Evidence for the repair itself stays #057: original 10/10 retained vs repaired 0 retained over ten resets, and 0 over 15 characters incl. 3 deaths (solo, simulated resets). **Limits:** solo only; teammate and spectator audio and real networked play are unvalidated.
**Open observations:** suspected `FlashlightController.watchCharacter` teammate-character leak (same pattern, not repaired, not confirmed). The transient one-cycle character reference seen in #057 is an observation, not a confirmed leak.
**Unchanged:** the online private build still contains the original M6 code. No push, publish, upload, branch deletion, worktree removal, M6_AFTER or P2B work.
**M6 acceptance still outstanding (4):** multiplayer/spectator movement audio; repaired-M6 online acceptance; C1 late-join sync at Opening/Taken, C2 non-participant refusal in Expedition and C3 two-player competing requests; genuine human vault interaction (see ROADMAP and CURRENT_MILESTONE for the owner's list).
**Next:** owner authorises multiplayer investigation, then P2B (see CURRENT_MILESTONE).

## #059 — M7 multiplayer correctness and third-person spectator camera (2026-12-11/12)
**Done:** baseline verified (main 3c97738, 6 ahead of origin/main f592f6c; 62 scripts `2606:4b206165` in repo and M7_WORKING; protected hashes unchanged; MovementAudioController diff is line-ending only). Consolidated two-client investigation on the unmodified M7_WORKING (the owner closed apps: 14.1 GB commit free; never more than 2 clients). Implemented the owner-approved third-person spectator camera, synced through Rojo, validated in solo and two-client Play and saved M7_WORKING once.
**Files:** `src/client/SpectatorView.luau`, `src/shared/Spectate.luau`, `src/shared/Config/SpectatorView.luau`, `src/client/Controllers/RoundController.luau` (header comment only), `tests/Spectate.spec.luau`; docs ARCHITECTURE (Spectating), DECISIONS, ROADMAP, CURRENT_MILESTONE, places/README.
**Decision:** third-person spectator camera (owner, approved M7 design change; supersedes the first-person viewpoint of "Locked spectator view" from M7 on). Implementation choices: pivot at the root, boom along the agent's replayed view, `RespectCanCollide` sphere sweeps (non-colliding decoration and the Listener never move the camera, nothing turns transparent), body shown every frame (hidden only when backed against a wall), beam pointed along the agent's view, FOV left at the default 70 so nothing needs restoring, listener stays the camera.
**Identities:** M7 now `2607:9c3a6157` (62), uncommitted; frozen M6 `2562:efef5245`; repaired M6 `2562:08865266`.
**Tests:**
- Specs 149/149 Passed (simulated, solo Play on synced M7_WORKING; 146 + 3 new). Selene 0 warnings; StyLua clean.
- Living first person unchanged: Passed (solo Play: camera 0.64 from the head, head hidden, FOV 70, LockCenter).
- Real networked 2-client, agent-driven (injected movement, hooks for teleports, deaths, door and Take): C1 Opening Passed; C1 Taken Passed; teammate movement audio Passed (8 steps for 19 studs); spectator movement audio Passed (8 for 24 studs, baseline; 22 counted across the camera scenarios); teammate flashlight on/off Passed.
- FlashlightController teammate retention: **Failed (confirmed defect, frozen M6)**: weak-reference probe in the game VM, 8 resets incl. a death: teammate 8/8 removed characters retained, own 1 (known transient), MovementAudio `owned=2`; engine replica of `watchCharacter`'s connections: 8/8 retained, 0/8 disconnected. Not repaired (M6 repair process).
- C2 in Expedition and two-player C3: Untested (Blocked: `InputHoldBegin` did nothing and no prompt was shown on the unfocused clients; no hook added).
- Third-person camera (real 2-client, spectator recorder per frame; windows at about 5 FPS): framing 6.0 back, 2.4 up, body fully visible; walk, sprint, crouch (pivot drops); full boom in the corridor centre; boom shortened by a real wall 2 studs away; backed 1.2 from a wall: boom about 0.8, body hidden, then eased back to 6.3 in about 1.5 s with no oscillation; doorway and ServiceTunnel walk with the full boom; **0 clip frames** in every segment (collidable parts within 0.2 of the camera); beam pitch -30/+30/0 equal to the agent's view; death to spectator, watched agent death, departure, Results, reset and first-person restore Passed; late Waiting joiner spectated at once. Consoles clean except the known ContentId warning.
- Untested: switching between two live survivors (needs 3 players; spec only), smoothness at a real frame rate, human judgement of the camera feel, gamepad and touch, a spectator-side retention probe for the watched body (the code holds one humanoid at a time and releases it on the own spawn).
**Issues:** the multiplayer test client asked for a Roblox sign-in once (owner signed in). FlashlightController leak above. Test windows' 5 FPS makes the motion numbers diagnostic only.
**Checkpoints:** M7_WORKING saved: 411,829 B, `f87c3d076f35a228662b81ad75a0ca97a1974ef1e48723d134f1f24804cf0ef3`. M7_BEFORE and M6_WORKING `b1a72034…a247f7`, M6_REPAIR_WORKING `a6a6fee1…b8b020`, M5_AFTER and M6_BEFORE `6826bb9d…718adf`, all unchanged. Repair branch and worktree untouched. No commit, push, upload or publish.
**Next:** owner review of the camera in a focused session; commit decision; M6 repair decision for FlashlightController; C2/C3 method.

## #060 — Spectator review, #059 commit and isolated M6 flashlight repair (2026-12-12)
**Done:** baseline verified (3c97738, 6 ahead of f592f6c; M7 62 / `2607:9c3a6157` in repo and M7_WORKING; protected hashes unchanged; repair worktree differences line-ending only). Owner reviewed the third-person spectator camera in a real 2-client session (scripted survivor route, injected sprint/crouch, death, Results, respawn) and approved it unchanged. Committed `570c828` "feat: add third-person survivor spectating". Repaired the FlashlightController teammate retention on a new branch from `bc6ab50` and saved a second repair candidate.
**Files:** main: #059 files + DECISIONS/CURRENT_MILESTONE (approval). Branch `fix/m6-flashlight-lifecycle`: `src/client/Controllers/FlashlightController.luau`. Docs (uncommitted): CURRENT_MILESTONE, DEVLOG, places/README.
**Decisions:** owner approved the spectator camera tuning (Distance 6, Height 2, FOV 70, follow rates).
**Tests:**
- M7 pre-commit: 149/149 specs Passed (real 2-client server); Selene 0, StyLua clean. After death, Results and respawn without a driver: both clients standard first person (own subject, 0.63–0.64 from head, head hidden, FOV 70, LockCenter), at most one camera write per frame, no own-body transparency changes (real networked, programmatic). Window focus was not controlled (both about 20 FPS).
- Owner review (manual): the owner judged the camera fine and approved the tuning. Flicker the owner saw in the other window was attributed to the scripted driver writing the camera alongside the PlayerModule (inference; not confirmed by eye after removing the driver).
- M6 repair (real 2-client, UNSEALED_M6_REPAIR2_WORKING, weak-reference probe in the game VM, 9 resets incl. a death): teammate removed characters retained **0/9 per client** (before: 8/8, #059 on identical FlashlightController code with the movement audio repair present); own 1 (known transient); MovementAudio `owned=2` (no growth). Teammate light on/off via real F key Passed before and after the resets, one attachment per head; late Head (simulated, client-local) re-lit; M6 first-person spectating Passed (0.62 from target head). 140/140 specs; Selene 0; StyLua clean on an LF copy (the Windows checkout is CRLF).
- Untested: stream-out and stream-in of a teammate (not re-watched after stream-in, same as movement audio; the facility fits the streaming radius); player departure mid-expedition with the fix; 3–4 players.
**Checkpoints:** REPAIR2 408,337 B `f21ee19d…0538` (61 / `2562:03d15212`, verified after reopen without Rojo). M7_WORKING `f87c3d07…` unchanged (not re-saved). M6_REPAIR_WORKING, M6_WORKING, M7_BEFORE, M5_AFTER, M6_BEFORE unchanged.
**Issues:** Studio was closed between the review and the pre-commit check (clean close, no crash event); the Rojo plugin needed a manual Connect.
**Next:** owner review of the M6 repair; M7 reconciliation of `2c2dadb` needs separate approval.

## #061 — Flashlight repair acceptance and M7 reconciliation (2026-12-12)
**Done:** baselines verified (main 570c828, repair 2c2dadb on bc6ab50, checkpoint hashes). Repair diff is the lifecycle fix only. REPAIR2 set read-only. #060 docs committed (`da14b6c`); `2c2dadb` cherry-picked as `257317d` with no conflict (SpectatorView owns the watched light's orientation; FlashlightController only sets it at creation). Synced main into M7_WORKING through Rojo, validated, saved, verified after reopening.
**Decision:** planning director accepted the repair; REPAIR2 is the provisional M6 acceptance candidate (M6 not accepted).
**Tests** (real 2-client unless noted): 149/149 specs; Selene 0; StyLua clean (the cherry-picked file's CRLF checkout converted to LF, as in #058). Teammate light on/off living and while spectating; spectator beam pitch 30° = survivor camera 30°; one attachment; respawn: own subject, 0.64 from head, head hidden, FOV 70, LockCenter, teammate light back on its usual offset; departure (LeaveTest): departed character not retained (weak-reference probe, 1 departure), server 0 errors. Two client errors were a mistyped probe of mine (child name), not the game. Retention experiment not repeated.
**Untested:** teammate stream-out/re-entry; departure on REPAIR2; 3-4 players; C2/C3.
**Checkpoints:** M7_WORKING 411,961 B `122f6128…daef`, 62 / `2607:88c16103`. M5_AFTER, M6_BEFORE, M6_WORKING, M6_REPAIR, REPAIR2, M7_BEFORE unchanged and read-only. No push, upload, publish, M6_AFTER or M7_AFTER.
**Next:** accessibility implementation needs separate approval.

## #062 — M7-P2B Listener cue accessibility and latency fairness (2026-12-12)
**Done:** baseline verified (main `a7a2770`, 10 ahead of origin/main, HEAD identity 62 / `2607:88c16103`, M7_WORKING `122f6128…daef`; the two modified controllers were line-ending only and now match HEAD after a `git stash` round trip). Listener-specific caption and non-directional edge glow for Warning, Retarget and Telegraph, driven every frame by a new pure query `CriticalCues.Showing` (also replaces the inline windup-silencing check). Independent `K`/`V` toggles. Latency reaction windows measured at four levels. Contract: ARCHITECTURE §3 "Listener audio" (Accessibility twin, Reaction windows).
**Files:** new `src/client/ListenerCueTwin.luau`; `src/client/Controllers/ListenerAudioController.luau`, `src/shared/CriticalCues.luau`, `src/shared/Config/ListenerAudio.luau` (`Twin`), `tests/CriticalCues.spec.luau` (+3). Docs: ARCHITECTURE, ROADMAP, DECISIONS, places/README, CURRENT_MILESTONE, this entry; `docs/screenshots/M7_P2B/` (2 captures).
**Decisions:** owner clarification recorded (sound-based detection is the Listener's mechanic, not game-wide). Wording, styling and defaults are Proposed.
**Tests:**
- Specs 152/152 Passed (simulated, solo Play; 149 + 3 `Showing` cases). Selene 0/0/0, StyLua clean (both re-run after the last code edit; no code change since).
- Twin behaviour (simulated: cues fired through the real `ListenerCue` remote, solo): Warning caption and amber glow for its 1.8 s; Telegraph red ramp 0.79→0.45 transparency over 0.78 s; Warning replaced by Telegraph at once; a lower Retarget waited and showed only when heard; Cancel and Clear hid it; 20 Warnings in 1 s left one caption and a constant 13 GUI descendants. Real key input: K and V toggled captions and glow independently (audio unaffected), status line shown 2.5 s then hidden. Listener reset: twin cleared one frame after the new epoch. Death mid-telegraph: cleared on the same frame. Results: cleared before the phase change. All Passed.
- Information boundary (real 2-client, real Listener path via `ListenerTest` noise): while Player1 was targeted (5 runs), Player2 (living teammate) showed no twin; after Player1 died, Player2 was targeted and Player1 (spectating, third-person camera 6.8 studs behind Player2) showed none and received no cue. Passed.
- Latency (real 2-client; `IncomingReplicationLag` on Player1 only, i.e. added **server→client** delay; Player1's window focused at 60 FPS; server unfocused at 20 Hz). One-way S→C = client `GetServerTimeNow() − serverTime` at receipt; RTT = median of 9 scripted RemoteFunction calls; engine ping (`GetNetworkPing`) 2–5 ms throughout. Window = strike resolution (server) − presentation (cue time + one-way + about 17 ms to the first audible frame); the conservative figure uses the server-side arrival of a client probe sent on the presentation frame.

| Added | RTT med | One-way S→C | Telegraph cue→strike (server) | Telegraph window (est / conservative) | Windup left vs nominal 0.8 s | Warning shown→hunt | Warning shown→strike |
|---|---|---|---|---|---|---|---|
| 0 | 34 ms | 20 ms | 1.00 s | 0.96 / 0.96 s | 0.78 s | 3.16 s | 4.96 s |
| 100 ms | 200 ms | 101 ms | 1.00 s | 0.88 / 0.80 s | 0.70 s | 2.80–2.87 s | 4.80 s |
| 200 ms | 218 ms | 217 ms | 1.00 s | 0.77 / 0.76 s | 0.58 s | 2.95 s | 4.76 s |
| 300 ms | 400 ms | 317 ms | 0.80 s | 0.47 / 0.40 s | 0.48 s | 2.60–2.65 s | 4.60 s |

Every telegraph played (late join at its true position, so the sound ends at the nominal strike); none expired. Audio onset 16–34 ms after receipt. The strike resolves on the brain tick (0.1 s; 20 Hz server), 0.8–1.0 s after the telegraph here, which gave the player extra time in 3 of 4 runs; on a 60 Hz server expect ≤ 0.1 s.
**Fairness concerns (no change made):** (1) at about 300 ms one-way the telegraph leaves 0.4–0.5 s, near human visual reaction time plus a step out of reach; (2) real latency is symmetric, so the escape movement also travels up to the server: a realistic movement window is about 0.8 s − RTT − frame time (about 0.6 s at 200 ms RTT, 0.2 s at 600 ms), which this test did not simulate; (3) the Warning keeps ≥ 2.6 s at every level. Any timing correction needs owner approval.
**Limitations:** one run per level; unfocused server at 20 Hz and an unfocused teammate client at 5 FPS (an unfocused target client measured 0.2 s cue-to-screen, an artefact of its frame rate); simulated delay is downstream only; no jitter or loss; clock-sync estimates ± one frame. Runtime probes (`P2BProbe`, `P2BPing`) existed only in the Play session.
**Not rerun:** movement audio and teammate flashlight lifecycle checks (their files are byte-identical to HEAD after line-ending normalisation); spectator camera beyond the distance check; bystander positional windup by ear.
**Known issues:** Player1's client logged Roblox CoreGui start-up errors at PlaceId 0 (`Invalid value for enum CreatorType`, PlayerList/TopBar) and therefore "[Round] could not disable the reset-character button"; engine-side, unrelated to this change. On a very short viewport (about 300 px) the caption sits near mid-screen.
**Checkpoints:** M7_WORKING saved: 414,960 B, `fbf6b146a2a13c94e4589603e6d0f2b00da0ec79b8f374b8505351afa3b2a31d`, 63 / `2648:5d6b6ff7`. M5_AFTER, M6_WORKING, M6_REPAIR2, M7_BEFORE hashes unchanged. No commit, push, upload or publish.
**Next:** owner P2B review (wording, glow, defaults, latency findings); then C2 in Expedition, two-player C3, streaming re-entry.

## #063 — M7-P2 closure: cue checks, C2, C3 and teammate streaming (2026-12-12)
**Done:** baseline verified (main `a7a2770`, 63 / `2648:5d6b6ff7`, M7_WORKING `fbf6b146…a31d`, protected checkpoints unchanged). Planning director approved the accessibility implementation, wording, K/V and defaults; owner visual acceptance not yet given. No source or place change.
**Decisions:** realistic bidirectional latency, jitter and escape window go to P5; the 300 ms result stays unclassified.
**Tests** (Studio; scripted input, not a human):
- K/V: no other bound action uses K or V (`GetAllBoundActionInfo`; engine core bindings are not listed). K toggles normally and does nothing while a TextBox has focus. Passed (solo).
- Viewport (emulated 1280×720, real GUI rects): the caption (y 500–535) covers the open junction-box panel's help text (y 511–543); ammeter, status and Close stay clear. 900 px high: a few pixels over the Close button (computed). 1080 px: clear (computed). **Limitation, fix proposed, not implemented.**
- Reduced motion: `GuiService.ReducedMotionEnabled` is read-only to scripts; verified by code only (tween time 0). Untested on screen.
- Results/death/reset clearing: not rerun (#062 Passed, source unchanged).
- **C2 Passed** (real 2-client, late joiner as non-participant, Expedition): terminal, junction box and breaker triggers from Player2 reached the server and were refused (`inactive` on box and breaker); snapshot, vault, activations, noise and panels unchanged. Positive control: Player1 from the same spots opened the box panel and the terminal and reached the breaker's `state` check. Player2 was given a body with `LoadCharacter`, and its client dropped its local spectator view so the engine would show prompts (test-only, Play session).
- **C3 Passed** (real 2-client, both participants): both holds scheduled for one server time with 0.5 s server→client delay on both clients. Sends 10 ms apart, arrivals 17 ms apart (two server frames, not the same frame), and neither client saw `Powered` until 0.6 s after sending. One `power restored` line, one `NoiseCount_breaker`, one refusal (`state`), prompt disabled, vault `Authorized`. Duplicate counters in my probes came from listeners left by an aborted first attempt (Player2 had been placed inside geometry and fell; test error).
- **Teammate streaming Passed** (real engine streaming, `StreamOutBehavior` Opportunistic, no config change): Player2 moved 3000 studs away; on Player1 all 17 character parts streamed out while the model stayed in `workspace`; after return the parts, head light, flashlight off/on and footsteps (17 counted) all worked. One cycle. The suspected lost-watcher defect is not present.
- Selene 0, StyLua clean. Specs not rerun (152/152, #062; no source change). No errors on server or clients.
**Checkpoints:** M7_WORKING not saved, unchanged. Device emulation, graphics quality and replication lag restored.
**Owner review:** approved the captions and glow with the proposed 720p fix (chat, #063).
**Fix:** `ListenerCueTwin` places the caption 160 px from the top while `OpenPanel == "Electrical"`, else in its bottom slot. Verified at emulated 1280×720 through the real junction prompt: caption y 124–160, panel from y 169, nothing covered; closing with E put it back. 152/152 specs (solo Play), Selene 0, StyLua clean on an LF copy (the working-copy checkout is CRLF; not normalised). No errors.
**Demo note:** the first owner demo showed nothing for a while (a screenshot step used higher cue ids, so later demo cues were rejected as duplicates); it was restarted before approval.
**Checkpoints:** M7_WORKING saved: 415,081 B, `49e7d7d8aa189ac97260c8d4a482dc6c51be6b5739f95df65075c0af1e32dc88`, 63 / `2648:0a806faf` (supersedes the unchanged-checkpoint note above). M5_AFTER, M6_WORKING, M6_REPAIR2, M7_BEFORE unchanged.
**Next:** M6 acceptance preparation; P3 when authorised.

## #064 — Repaired M6 private test upload (2026-12-12) — STOPPED at the M6 acceptance gate
**Done:** baselines and checkpoint hashes verified; REPAIR2 copy opened from the scratchpad and its 61 scripts matched worktree `2c2dadb` one by one. Synced that worktree only (`rojo serve` port 34999) into the private test place: patch was `FlashlightController`, `MovementAudioController` and the in-session DataModel name. Disconnected, saved (Team Create cloud save, not published).
**Passed:** before upload v9 = `2562:efef5245`, non-code fingerprint `166915:b70bbd64` equal in v9 and REPAIR2; universe PRIVATE (Open Cloud), only the owner in the session. After reopen: v10, `2562:03d15212`, no Rojo lock; non-code fingerprint unchanged before the save; version list shows only v4 published.
**Untested:** Team Test of v10, asset access for testers (no asset change), all human acceptance conditions.
**Not run:** specs, Selene, StyLua (no code change).
**Files:** `docs/M6_ACCEPTANCE_PLAYTEST.md` (new), `docs/CURRENT_MILESTONE.md`, this entry. Uncommitted. Protected checkpoints unchanged; M7 not uploaded.
**Next:** owner playtest, then the acceptance decision (M6_AFTER needs separate authorisation).

## #065 — Official M6 closure and M7-P3 creative direction (2026-12-12) — STOPPED at the P3 creative-direction gate
**Done:** recorded the owner's M6 REPAIR2 acceptance and the duration decision (DECISIONS, ROADMAP, GDD §1, playtest sheet outcome); created `places/UNSEALED_M6_AFTER.rbxl` as a byte copy of REPAIR2 and set it read-only; verified the M7 baseline; built room contact sheets from the 35 P1 captures; wrote the P3 creative, lighting and Blender proposal (uncommitted draft, awaiting approval).
**Decisions (owner):** M6 accepted on REPAIR2; duration follows content, 5–8 min deferred, no artificial lengthening. No P3 artistic decision taken.
**Tests / verification:**
- Passed: REPAIR2 and M6_AFTER both 408,337 B, SHA-256 `f21ee19d…0538`, `cmp` identical, both read-only. Repo at `2c2dadb` (worktree `C:/Projects/UNSEALED_m6_flashlight`) → 61 / `2562:03d15212`; main `c84176b` (= origin/main by `ls-remote`) → 63 / `2648:0a806faf`; `src/` and `tests/` unchanged since `c84176b`. M5_AFTER, M6_BEFORE, M6_WORKING, M6_REPAIR, M7_BEFORE, M7_WORKING hashes equal their recorded values.
- Not re-decoded: script identity inside the `.rbxl` files (Studio saves zstd chunks; no decoder installed, none added). Carried by the SHA-256 matches to the earlier Studio checks.
- Not run: specs, Selene, StyLua (no code change; last 152/152 in #063). No Studio session.
**Files:** `CLAUDE.md` (canonical checkpoint line), `docs/{DECISIONS,ROADMAP,GDD,M7_HANDOFF,M6_ACCEPTANCE_PLAYTEST,CURRENT_MILESTONE,DEVLOG}.md`, `places/README.md`. Uncommitted, awaiting approval: `docs/M7_P3_PROPOSAL.md`, `docs/screenshots/M7_P3_review/`.
**Next:** owner and planning director review of the P3 proposal; P3-A lighting pass only after approval.

## #066 — M7-P3 PowerRoom lighting pilot (2026-12-12) — STOPPED at the PowerRoom lighting approval gate
**Done:** recorded the provisional P3 approval (Q1–Q5, Q11, Q12 and constraints); reviewed the six new owner references and indexed them (VISUAL_DIRECTION §7, source unknown, cautions noted); inspected the live PowerRoom; captured the baseline including the missing breaker view; evaluated A (baseline), B (restrained) and C (atmospheric); implemented C in the PowerRoom only; verified it; saved M7_WORKING. Detail: [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §10.
**Cause of the darkness (verified live):** the tube is 15.8 studs above the floor at Range 18 (power-on 0.8 → 1.4 lit no surface); the breaker is outside the TaskLamp cone; dark albedo multiplies both. The breaker is hidden behind transformer 1 from the doorway (geometry).
**Studio changes:** PowerRoom shell, switchgear and transformer colours; tube 0.65 / R 26 / `#98B6C6`; new `Lights.SwitchgearWorkLamp` (shadowed) and `Lights.TunnelDoorLamp`. No global Lighting, other room, material, geometry or code change.
**Decisions (owner):** see DECISIONS 2026-12-12 "M7-P3 creative direction provisionally approved". Pilot values are provisional.
**Tests:**
- Passed (simulated): real power transition (tube out +0.53 s, back +0.20 s at 1.40 / R 26; switchgear and ready lamps green); panel and breaker prompts with the new lamps.
- Passed: fingerprints of the five other rooms, Lighting, Markers, `ServerStorage.Entities` and PowerRoom geometry equal to the pre-pilot copy; 63 embedded scripts = repo `2648:0a806faf`; budgets 26 lights / 7 shadowed (PowerRoom 6 / 2).
- Limited: 60.0 FPS for A and C at the doorway (frame cap, unfocused Studio, Automatic quality); triangles, draw calls and GPU time not measured.
- Not run: specs, Selene, StyLua (no source change; last 152/152 in #063); multiplayer and lifecycle (unaffected); dedicated Listener regression.
**Known issues:** pre-existing panel text "SWITCHGEAR, NORTH WALL" against `WallSouth` (`ElectricalTaskController.luau:222`), not changed; pre-existing `ContentId 203785492` boot warning; the passage is lighter than the MainCorridor junction (seam); `rbx-perf-profiling` and `fwjelaa-performance-audit` were not loaded (frame cap made profiling uninformative).
**Files:** `places/UNSEALED_M7_WORKING.rbxl` (415,514 B, `c735213e…2f0b`), new `places/UNSEALED_M7_P3A_BEFORE.rbxl` (read-only, `49e7d7d8…dc88`); `docs/{M7_P3_PROPOSAL,VISUAL_DIRECTION,DECISIONS,SKILLS,ARCHITECTURE,ROADMAP,CURRENT_MILESTONE,DEVLOG}.md`, `places/README.md`, `docs/screenshots/M7_P3_powerroom_lighting_pilot/`. Uncommitted. Protected checkpoints unchanged.
**Next:** owner review of the sheets and decisions P1–P6; then the other five rooms on separate approval.

## #066B — M7-P3 PowerRoom lighting refinement, Option D (2026-12-15) — STOPPED at the visual approval gate
**Done:** the owner reviewed SHEET_1/SHEET_2 and accepted C as an intermediate improvement only (not the facility-wide standard; walls, ceilings, machinery and room boundaries disappeared). Verified M7_WORKING against #066 (`c735213e…2f0b`); preserved C as read-only `places/UNSEALED_M7_P3C_CANDIDATE.rbxl`; diagnosed the dark vertical surfaces; built D on C; validated it; captured a C-vs-D sheet; saved D into M7_WORKING. Detail: [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §11.
**Cause (verified live):** no light faced a wall (tube SurfaceLight cone 120° from a thin lens just under the ceiling; TaskLamp 75° on the floor); walls got only `Lighting.Ambient`, and `#40464A` is about 5 % linear reflectance. Atmosphere is not a factor (Density 0 test); Ambient is the only wall fill; global settings were tested in Edit, restored exactly and not changed.
**Studio changes:** tube Angle 120 → 180, Range 26 → 36; TaskLamp Angle 75 → 110; new non-shadow `Lights.TubeSpillFill` PointLight 0.35 / 20 / `#9FB3BF` under the tube (invisible, non-colliding emitter). Palette, other lamps, geometry, code and global Lighting unchanged.
**Decisions (owner):** DECISIONS 2026-12-15 "PowerRoom C is intermediate only". D values provisional.
**Tests:**
- Passed (simulated): real power transition with D (tube out, back after 0.20 s at 1.40 with R 36 / A 180 kept; switchgear and ready lamps green); panel and breaker prompts.
- Passed: Workspace/ServerStorage/Lighting fingerprint of the saved file equals the C candidate minus the three deltas (748 entries, `fa56832a`); 63 scripts; budgets 27 / 7 (PowerRoom 7 / 2); protected checkpoints unchanged.
- Limited: D 59.8 FPS (worst 19.0 ms) against C 60.0 (18.6 ms), frame cap, Automatic quality; GPU time not measured.
- Not run: specs, Selene, StyLua (no source change); multiplayer; dedicated Listener regression; human look.
**Known issues:** the spill does not follow the 0.2 s tube dropout (no code drives it); the TaskLamp pool is less concentrated; far ceiling corners stay black; the first breaker hold of the test driver did not register (prompt not yet shown). The Studio window was maximized through Computer Use to restore the 1475×764 viewport.
**Files:** `places/UNSEALED_M7_WORKING.rbxl` (415,637 B, `a302dd81…a18c`), new `places/UNSEALED_M7_P3C_CANDIDATE.rbxl` (read-only, `c735213e…2f0b`); `docs/{M7_P3_PROPOSAL,DECISIONS,ROADMAP,CURRENT_MILESTONE,DEVLOG}.md`, `places/README.md`, `docs/screenshots/M7_P3_powerroom_lighting_D/`. Uncommitted.
**Next:** owner visual approval of D (§11.6: D1, D2, Q6, Q13; §10.9 P2–P5 still open); no other room relit.

## #067 — M7-P3 facility lighting rollout (2026-12-15/16) — STOPPED at the facility-lighting approval gate
**Done:** resumed after a Studio update (MCP working; plugin-version warning). Relit MainCorridor, ServiceTunnel, SecurityAntechamber, FreightElevator and VaultChamber; shells to the P2 palette; new LampBend, TerminalLamp and CageLamp (no shadows); WallEastA CastShadow off. Tuned live from the drafted plan: VC emergency 0.35→0.6 and key light kept at 2.8 / 120° (0.35 lost the architecture), bend lamp 0.7→1.2, terminal lamp tilted 30°. PowerRoom D unchanged. Details: [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §12.
**Files:** `places/UNSEALED_M7_WORKING.rbxl` (416,572 B, `e3286b56…16c5`, scripts `2648:0a806faf`); `docs/screenshots/M7_P3_facility_lighting/{after/,SHEET_*.jpg}`; docs M7_P3_PROPOSAL §12, DECISIONS, CURRENT_MILESTONE, ROADMAP, places/README (P3D row), this entry.
**Decisions:** owner D1, D2, P2–P5, Q6, Q13 and the WallEastA authorisation (DECISIONS 2026-12-16).
**Tests:**
- Passed (simulated, solo Play, Level 8): vault Locked → Authorized → Opening → Open → Taken light transitions; lift departure amber on all five lift lights and restore after extraction; flashlight restored in ST leg A; no-flash leakage 0.08/255 mean; console free of script errors.
- Passed: fingerprint vs P3D (geometry 420 parts, props 280, other 113, global Lighting, PowerRoom identical); embedded scripts = repo `2648:0a806faf`; budgets 30 / 7.
- Limited: GPU 1.9–2.4 ms, CPU 1.9–2.2 ms per frame at the 60 FPS cap; new lights within noise; one machine, solo.
- Untested: 2-client, Listener regression, low-end hardware, human look. Not run: specs, Selene, StyLua (no source change).
**Known issues:** `MC_01_flash` AFTER missing; second opening frame at t≈8.5 s; WallEastA is a workaround for an unexplained engine shadow artifact; P3D left open read-only in Studio; `Config/Vault.luau` comment still says the Studio emergency value is 1.2 (now 0.6; comment only, not changed).
**Next:** owner visual approval (§12.6 F1–F3); then the Blender production items in §12.5.

## #068 — M7-P3 Blender pilot: PowerRoom asset batch and mockup (2026-12-16) — STOPPED at the artistic review gate
**Done:** owner approved F1–F3 and made the two UNSEALED concept images the primary art references. Built 17 kit assets (6 families, 32 meshes) with headless Blender and gated each one: watertight, normals, one material and one UV map per mesh, bounds, FBX re-import. Measured the PowerRoom read-only from the approved checkpoint in Studio (79 parts, 8 lights, 2 prompts). Assembled the kit on the measured graybox and converted the Roblox lights. One light scale (1.00) and one ambient strength (0.19) were fitted to the four Option D captures (means plus lit regions), with a graybox-only CorrodedMetal correction. Rendered V1b/V2/V3/V4 as D | graybox | kit. Checked clearances, doorways, prompt approaches, objective visibility, interpenetration, cost and screen coverage. Evaluated the four over-budget assets (no detail removed). Saved `PowerRoom_Mockup.blend` and opened it in a visible Blender window. Report: [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §13.
**Files:** `assets/blender/scripts/kit_lib.py`, `kit_build.py`, `kit_sheet.py`, `kit_overview.py`, `kit_mockup.py`, `kit_mockup_post.py`; `assets/blender/kit/` (Kit_<Family>.blend ×6, Kit_Pilot_Overview.blend, PowerRoom_Mockup.blend, powerroom_measured.json, stats_*.json, mockup_report.json); `assets/export/kit/` (17 FBX); `docs/screenshots/M7_P3_kit_pilot/` (sheets, views, mockup); docs: M7_P3_PROPOSAL §13, assets/README kit section, VISUAL_DIRECTION §7, DECISIONS (F1–F3), ROADMAP, CURRENT_MILESTONE, this entry. No place, `src/` or test change; nothing uploaded or committed.
**Decisions:** owner F1–F3 and the concept-image references (DECISIONS 2026-12-16 #068). Open: R1–R9 (§13.9).
**Tests:**
- Passed (Blender, programmatic): all 17 asset gates and FBX re-imports; doorways clear; objective visibility from V1b–V4 unchanged or better; prompt sight lines 362/366 (panel) and 174/180 (breaker; graybox 172). The lost cells stand inside pilaster footprints.
- Failed (needs a decision): the 6 pilasters and the NW pipe drop sit in walkable space without colliders; the kept Ø0.6 wall pipe runs through the N pilasters. Pilot totals of 131 MeshParts and 31,272 tris are about 2× the §6 targets.
- Calibration: graybox mean luma within +10 to +15 % of the D captures; lit regions within about ±20 % (exceptions in §13.2).
- Untested: everything in Roblox (no upload or integration), in-engine performance, powered and flashlight states, the human look. Not run: specs, Selene, StyLua (no source change).
**Known issues:** the §6 per-piece budgets are lower than the build gates for several pieces (pilaster 60 against 492, and others): reported in §13.6, not resolved. UV scale still to confirm in Studio. The kit's painted transformer removes the rust accent the graybox shows in Roblox (§13.7). Studio's checkpoint was opened and closed without saving (hash `e3286b56…16c5` re-verified).
**Next:** the owner's artistic review and R1–R9; upload and integration only with separate authorisation.

## #068B — M7-P3 PowerRoom kit refinement R2 (2026-12-16) — STOPPED at the artistic approval gate
**Done:** owner approved the #068 direction and kit as a foundation and authorised one refinement pass. Archived the #068 kit, exports, scripts and mockup (`assets/blender/archive/kit_v1_068/`, hash manifest). Built an original junction-box housing over the Panel block (`Kit_JunctionBox`), repainted the transformer paler with selective CorrodedMetal wear on the skid and hardware, added restrained per-cabinet tints, a lighter pier concrete and a band colour proposal. Optimised the flange (752 → 236), pilaster (shallow 0.16 pier with corbel, 492 → 224) and bracket (400 → 184), added an 8-stud tray, replaced plain pipe and conduit runs with native Cylinder Parts, folded two low-value meshes. Removed the NW pipe drop; moved the kept Ø1 WallPipe Part 0.15 off the wall and 0.2 down. Rebuilt the mockup with the #068 calibration, added powered and flashlight frames, a camera-clearance check, comparison sheets, a neutral overview and three hero views. Opened `PowerRoom_Mockup_R2.blend` in a new Blender window. Report: [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §14.
**Files:** `assets/blender/scripts/kit_lib.py`, `kit_build.py`, `kit_mockup.py`, `kit_mockup_post.py`, `kit_overview.py`; `assets/blender/kit/` (family blends, `Kit_Junctionbox.blend`, `Kit_Overview_R2.blend`, `PowerRoom_Mockup_R2.blend`, `stats_*.json`, `mockup_report_R2.json`); `assets/export/kit/` (19 FBX); `assets/blender/archive/kit_v1_068/`; `docs/screenshots/M7_P3_kit_refine/`; docs: M7_P3_PROPOSAL §14, assets/README kit section, ROADMAP, CURRENT_MILESTONE, this entry. No place, `src/` or test change; nothing uploaded or committed.
**Decisions:** owner #068B brief (refinement scope). Open: R1–R9 as restated in §14.8 (R2–R4 proposed resolved).
**Tests:**
- Passed (Blender, programmatic): 19 asset gates and FBX re-imports; camera clearance for pilasters and junction box; interpenetration 0 unintended; doorways clear; prompt sight lines 360/366 panel, 176/180 breaker; objective visibility no loss; v1 archive manifest; all 27 place hashes unchanged.
- Measured: 92 MeshParts (was 131), 23,816 tris (was 31,272), 45 instances + 16 native Parts.
- Untested: everything in Roblox (upload, integration, material appearance, UV scale, CorrodedMetal tint response, performance); human look. Not run: specs, Selene, StyLua (no source change).
**Known issues:** Blender flashlight falloff under-lights distant surfaces (V1b); visual-only items a camera can still reach (switchgear canopies, T2 bushings, conduits, tunnel-door lamp; as in #068 or the graybox); 92 MeshParts and 23.8k tris still above the pilot targets; the Ø0.6 pipe stays unsupported.
**Next:** owner artistic approval and R1–R9; upload and integration only with R9 authorisation.

## #HC01 — Project health check and documentation cleanup (2026-12-17)
**Done:** documentation only. CURRENT_MILESTONE reduced to the active #069 handoff, carry-overs and open items; #054–#068B and M4–M6 notes moved verbatim to [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md). Small de-duplication and pointer fixes in CLAUDE.md, INDEX, DECISIONS (two dead source links) and M7_HANDOFF. No milestone change.
**Tests:** Selene 0 warnings; `stylua --check src tests` fails on CRLF working copies only (passes with `--line-endings Windows`); Markdown link check. Not run: specs, Studio, Blender.
**Backup:** pre-edit docs and a hash manifest in `C:\Projects\UNSEALED_maintenance_backups\HC01` (outside the repo).

## #HC02 — Final maintenance and context deduplication (2026-12-17)
**Done:** VISUAL_DIRECTION concrete base corrected to the approved `#40464A` (#067); generated `assets/blender/scripts/__pycache__/` removed and ignored; `.gitattributes` added (`*.luau text eol=lf`; seven existing CRLF working copies not rewritten); one stale sentence in SKILLS corrected. MCP, skill and hook duplication inspected read-only; no configuration changed. #069 not resumed.
**Tests:** file-hash comparison and Markdown link check. Not run: specs, Selene, StyLua, Studio, Blender.

## #HC03 — Context and integration optimisation (2026-12-17)
- **Done:** MCP, startup-hook and skill audit. `.claude/settings.local.json` (local, git-ignored) now denies Claude Docs, claude-artifacts and claude-in-chrome: 0 calls in 56 project transcripts. Rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`.
- **Tests:** Passed: settings JSON parses; the denied tools left the running session's tool list. Untested: fresh-session `/context` saving, and whether the server instructions are also dropped.
- **Not changed:** CLAUDE.md, global configuration, plugins, skills, source, places, Blender assets, recovery scripts. #069 state intact.

## #069 — M7-P3 PowerRoom kit Roblox integration (2026-12-17) — technical integration approved, final art not approved
**Done:** (session 1, interrupted) private upload of 14 FBX / 31 meshes and the place patch generation; the patch applied in Edit; the flashlight Level-8 diagnosis; integrated and hero captures. (Session 2) re-verified the state left behind (Studio still in Play, patch applied, temp module present, nothing saved). Same-session performance A/B (revert and re-apply). Gameplay checks: Listener traversal, player pathfinding, round reset. 2-player test: replication and spectator camera. A spectator/first-person sweep and captures. A 108-entry placement and material check. Comparison sheets. Cleanup and one save of M7_WORKING. Details: [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §15.
**Files:** place `places/UNSEALED_M7_WORKING.rbxl` (422,841 B, `9d078a9a…17e9`); `places/recovery/M7_PowerRoomKit_Patch.luau`, `M7_KitCaptureHelpers.luau`; `assets/blender/scripts/kit_roblox_layout.py`, `kit_roblox_patch.py`; `assets/blender/kit/powerroom_kit_layout.json`, `roblox_asset_manifest.json`; `docs/screenshots/M7_P3_integration/` (baseline, integrated, flashlight_diag, spectator, 5 sheets); docs: M7_P3_PROPOSAL §15, assets/README, places/README, DECISIONS, ROADMAP, CURRENT_MILESTONE, this entry. No `src/` or test change; no commit.
**Decisions:** owner R1–R9 (#069), recorded in DECISIONS.
**Tests:**
- Passed (engine): 108/108 layout entries match; 31 mesh IDs = manifest; patch idempotent, revert exact; scripts 63 `2648:0a806faf` = repo; 26 other checkpoint files unchanged; both 2-player clients replicate 92 MeshParts; spectator camera positions match the formula.
- Passed (engine, simulated input): Listener traversal without stuck events; player pathfinding through both doorways and around the transformers; round reset; power-on, vault, artifact drop and retrieval (session 1 log).
- Measured: tris/draws and frame, CPU, GPU and memory A/B (§15.2); 60 FPS cap held.
- Failed / defect: spectator camera inside the tunnel-door lamp at the 60° pitch limit (pre-existing; the graybox lamp was in the same place).
- Untested / Manual: human look and playtest; 3–4 players; first load on a cold cache; mobile (deferred). Not run: specs, Selene, StyLua (no source change).
**Known issues:** band dominance, bright clean JunctionBox, bright CorrodedMetal rust, flatter lighting than the mockup (§15.3); the flashlight is barely visible at Level 8 (engine quality level); a conduit strip in spectator view.
**Closeout (owner):** technical integration approved; final artistic quality not approved; G2–G6 stay open. Preserved as the read-only `places/UNSEALED_M7_P3_KIT_INTEGRATED.rbxl` (`cmp`-identical to M7_WORKING, `9d078a9a…17e9`). Local commit only, no push.
**Next:** #070, a dedicated artistic direction and material pipeline review, before any further environment production.

## #070 — M7-P3 external asset study and material pipeline proposal (2026-12-17) — at the owner's planning approval gate
**Done:** verified the #069 closeout (HEAD `9fa1bde`; M7_WORKING `9d078a9a…17e9` unchanged). Copied the owner's Fanix free-sample ZIP (SHA-256 `1189f734…18e2a`) and extracted it into `references/external_assets/Fanix_Underground_Facility_Free/` after listing it (no scripts or executables). Inspected the `.blend` headless with `--disable-autoexec` (tris, UVs, texel density, normals, bevels, material wiring) and the texture atlases with PIL (albedo, roughness, metalness and normal statistics inside each prop's UV islands). Studied the 9 reference images, both store pages and the Poly Haven licence. Compared against the #069 captures and a read-only query of the place's Lighting and PowerRoom materials. Read the Roblox docs on PBR textures, texture specifications, global lighting, `Lighting`, `SurfaceAppearance` and `MaterialVariant`. Opened the sample in a new visible Blender window.
**Findings:** the gap is surface and value structure, not geometry (comparable tris); the PowerRoom has 0 SurfaceAppearance and 0 MaterialVariant; reference paint albedo is about 0.03–0.04 linear vs our 0.09–0.17; Roblox flatness comes mainly from the flat global Ambient (76,82,94) with no AO or GI, plus range falloff, tone mapping and Blender-only material breakup. The sample ships the full-pack atlases. Licence allows use in Roblox experiences but forbids redistribution.
**Files:** `docs/M7_P3_MATERIAL_STUDY.md` (new); `references/external_assets/Fanix_Underground_Facility_Free/SOURCE.md`, `inspection/blend_inspect.py`, `inspection/texture_stats.py` (new, tracked); `original_archives/`, `extracted/`, `analysis/` (git-ignored); `.gitignore`; EXTERNAL_REFERENCES, INDEX, ROADMAP, CURRENT_MILESTONE, this entry. No `src/`, test, place, kit or Roblox change; no commit.
**Decisions:** none yet; Q1–Q8 open (study §10).
**Tests:** none required (no source change). Verified: ZIP copy hash, extracted tree identical to the owner's folder, M7_WORKING hash unchanged, ignore rules. Not run: specs, Selene, StyLua.
**Next:** owner planning approval; then #071 (bake toolkit and material library, Blender only).

## #071 — M7-P3 material library v1 and hero test bakes (2026-12-18) — at the owner's material library artistic approval gate
**Done:** (session 1, ended at ~81 % context) Q1–Q8 recorded; MATERIAL_STANDARD; 5 CC0 scans downloaded and verified; scripts `mat_lib`, `mat_tile`, `mat_marks`, `mat_bake`, `mat_audit`, `mat_board`, `mat_validate`; tiling sets L1–L4, L6, L7 (galvanised, bare), L8 atlas (21 regions); JunctionBox, Transformer and Switchgear test bakes; PowerRoom UV audit; board v0 and its first corrections. (Session 2) baseline re-verified; first full `mat_validate.py -- --repro` run; JunctionBox reproducibility; board regenerated with an L8 row and an atlas scene; two critique-and-correct rounds (paint normal and orange peel read as hammertone, edge wear as lines on louvres, L2 paint loss too bright, flashlight shot missed the paint); all three heroes rebaked; preview file opened in a visible Blender. Details: [M7_P3_MATERIAL_LIBRARY](M7_P3_MATERIAL_LIBRARY.md).
**Files:** `assets/blender/scripts/mat_*.py` (new; this session edited `mat_validate.py` budget warning, `mat_board.py` L8 row and scene F and flashlight framing, `mat_bake.py` paint normal, peel and wear breakup, `mat_tile.py` L2 chips); outputs in `assets/textures/library/`, `assets/textures/bakes/*_v071/`, `assets/export/kit_v071/`, `assets/blender/materials/`, `docs/screenshots/M7_P3_materials/`; docs: M7_P3_MATERIAL_LIBRARY (new), MATERIAL_STANDARD, INDEX, VISUAL_DIRECTION, assets/README, ROADMAP, CURRENT_MILESTONE, DECISIONS (Q1–Q8, session 1), this entry; `.gitignore` (scan originals, L8 render intermediates). No `src/`, test, place, Lighting or Roblox change; no upload; no commit.
**Decisions:** owner Q1–Q8 (session 1). None this session; open for the owner: library approval, texture budget, L8 wording, Switchgear repetition, #072 authorisation.
**Tests:**
- Passed (programmatic): `mat_validate.py -- --repro`, 0 fails: self-tests; every map of 11 sets (integrity, sizes, normals OpenGL, seams ≤ 1.5, metalness); atlas 21 regions without overlap; tiling sets and atlas rebuilt byte-identical (27 PNGs); hero bakes 0 UV overlap, FBX re-import clean.
- Passed (reproducibility): JunctionBox bake run twice on the final code: 22 PNGs byte-identical; FBX identical by content (positions, UVs, topology, transforms). FBX bytes differ by design (timestamp, hash-randomised UIDs in Blender's exporter).
- Passed: kit sources, exports, pre-#071 scripts and checkpoints unchanged (`baseline_071.sha256`, 57/57 OK).
- Warning: PowerRoom texture estimate 32.3 MB vs 25 MB provisional (owner decision; options in library §5).
- Manual (Blender previews only): board review in library §6. Untested: everything in engine (TintMask, `Color × ColorMap`, MaterialVariant on MeshParts, metal at ESS 0.3, memory, legibility in play). Not run: specs, Selene, StyLua (no Luau change).
**Known issues:** Transformer weak (33 px/stud, 27 % UV coverage, dark streaky fins); wear concentrates on louvres while door panels stay clean; L8 plates look new; the transformer skid in the board is still the kit's orange Wear mesh (L6 lands in #072); Switchgear Trim not baked.
**Next:** owner approval at the gate; then #072 PowerRoom material integration (plan: library §7).

## #072 — M7-P3 PowerRoom material integration (2026-12-18) — in progress (Blender part done; Studio next)
**Done:** (session 1) preflight hashes; engine-doc checks; puzzle-wording conflict found and fixed in `mat_marks.py` v072 (JB-2, TERM 1–5 + CIRCUIT, blank schedule form). (Session 2) script identity verified in the place (63 / `2648:0a806faf` = repo); `mat_bake.py` v072: JunctionBox door grime and handling wear (P4 position pass), Switchgear calmer Body and Trim bake, Transformer v2 (fin stacks with occluder bake, strip unwrap and concave pack, fin grime cap, bevel-normal bake, chamfers), label remap of 13 delivered meshes into L8 regions, per-asset FBX in `kit_v072/`; validator v072 (FBX fin-stack whitelist, label regions, `--repro-bakes`); board v072 rendered and opened in a visible Blender. Results: [M7_P3_MATERIAL_LIBRARY](M7_P3_MATERIAL_LIBRARY.md) §8.
**Files:** `assets/blender/scripts/mat_{bake,validate,board,marks}.py`; `assets/blender/archive/mat_v071/` (v071 bake, validator, board); outputs `assets/textures/bakes/*_v072/`, `assets/textures/library/L8_Markings/` (v072; v071 in `_v071/`), `assets/textures/library/validation_v072.json`, `assets/export/kit_v072/`, `assets/blender/materials/{Bake_*,Material_Preview}_v072.blend`, `docs/screenshots/M7_P3_materials/v072/`; docs CURRENT_MILESTONE, DECISIONS, MATERIAL_STANDARD, M7_P3_MATERIAL_LIBRARY §8, ROADMAP.
**Decisions:** planning director (2026-12-18): corrected JB-2 markings and blank schedule; 13 mesh uploads; SG-1..SG-4; JB ammeter face blank. #071 approval and #072 authorisation recorded in DECISIONS.
**Tests:**
- Passed (programmatic): `mat_validate.py -- --repro --repro-bakes`, 0 fails (maps of 12 sets, atlas 20 regions, FBX re-import, Transformer stacks 2 × 11 with 0 overlap outside, 13 label meshes inside regions with 0 overlap, library 27/27 and hero 20/20 maps byte-identical, 4/4 FBX identical by content); every delivered mesh keeps its #069 bounds (1e-4); Transformer stack rebuild error 0; kit sources unchanged (57/57).
- Fixed during testing: the first Transformer bakes were not reproducible (BMesh bevel/duplicate order output by memory address); `canonical()` rebuilds those meshes in a geometry-derived order; rechecked with shifted memory layouts and in-process.
- Manual (Blender preview only): board v072 reviewed (library §8). Untested: everything in engine (uploads, TintMask, `Color × ColorMap`, MaterialVariants, memory, performance, 2-player, gameplay regression).
**Known issues:** texture estimate 36.3 MB vs 25 MB provisional; Switchgear Trim at 205 px/stud is oversized for its screen size (512 is an option); shared Switchgear louvre wear visible side by side in the preview (owner judges in engine); board shot G framed too tight; image upload route for a local place not yet confirmed.
**Next:** #072 session 3 (Studio): CURRENT_MILESTONE "#072 handoff", step 1.

### #072C session 3 (2026-12-19): import pipeline proven, stopped before the bulk import
**Done:** baseline verified; "before" captures; representative private import (4 JunctionBox meshes, 7 images) through Studio's Importer; engine rules for TintMask and MaterialVariant colour measured. Place not changed or saved; all test objects removed.
**Files:** `assets/textures/roblox_texture_manifest.json` (new registry), `assets/export/upload_072/B_rest` (temporary staging), `docs/screenshots/M7_P3_materials/engine_072/`, CURRENT_MILESTONE, MATERIAL_STANDARD.
**Tests:** Passed (real engine, Edit mode): pixel-exact upload with alpha, ownership and sale status, mesh bounds, per-instance tint, `Color × ColorMap` on Part and MeshPart. Failed: scripted breaker hold (no powered capture; #069 set used). Untested: normal orientation by eye, 38 images and 9 meshes not uploaded, patch, texture memory, performance, 2-player, idempotence and revert.
**Next:** CURRENT_MILESTONE "#072C handoff", step 1.

### #072D (2026-12-19): materials integrated and saved, at the in-engine artistic approval gate
**Done:** bulk import (38 textures, 9 meshes; 45 and 13 in total, private, verified); patch v2 generated and applied; steel Colors tuned; captures; fresh-session A/B; breaker diagnosis; regression; 2-player test; M7_WORKING saved; two comparison boards. The first session overshot the owner's 75–80 % context stop (91 %); work resumed on the owner's go-ahead.
**Files:** `places/UNSEALED_M7_WORKING.rbxl` (427,035 B, `c1145203…3845`), `places/recovery/M7_PowerRoomMaterials_Patch.luau`, `assets/blender/scripts/mat_roblox_patch.py`, `assets/textures/roblox_texture_manifest.json`, `docs/screenshots/M7_P3_materials/` (engine_072, 2 boards), docs. No `src/` or test change, no commit.
**Decisions:** tune steel with part Color, not textures or Lighting. Validate on a copy, then place the same bytes in M7_WORKING.
**Tests:**
- Passed (engine): patch idempotent, REVERT exact, re-apply exact, now including SurfaceAppearance maps and AlphaMode (0 diffs); Lighting, scripts and every other service unchanged; saved file reopened, fingerprint and 63 scripts `2648:0a806faf` = repo; every checkpoint with a README hash matches.
- Passed (engine, focused): A/B, 8 view and level pairs per configuration at 16.67 ms; +31.66 MB textures (M7_P3_MATERIAL_LIBRARY §9).
- Passed (specs, solo Play): 152/152.
- Passed (simulated input, solo): breaker 6/6 holds of 0.6–1.5 s trigger at 60 FPS, a 0.3 s hold does not; full power-on (panel, 0.7 s hold, vault Authorized); 5/5 paths through the doorways and round the transformers; Listener traversal passage, room and back; round reset to Wiring and Locked with all materials kept.
- Passed (real networked, 2 clients, Level 1): server and both clients hold identical material state (192 entries, `101d11b8`); Player1 wires, Player2 engages, both see Powered.
- Failed, then explained: the earlier 1.0 s breaker hold. Reproduced at about 6 FPS (Studio window unfocused): holds of 0.8–1.2 s do not trigger and the 0.5 s prompt needs about 1.4 s. Roblox runs the prompt timer, so no code defect; the same could affect a player only at very low frame rates.
- Untested / Manual: owner's look and playtest; 3–4 players; low-end and mobile hardware; cold asset download; Selene and StyLua not rerun (no source change).
**Issues:** Studio updated itself between the first captures and the A/B (0.751.0.7511598), so some before and after captures come from different builds; the A/B does not. Free commit memory fell to 2.7 GB in the 2-client test.
**Next:** owner's artistic decision. #073 not started.

## #073 — M7-P3 PowerRoom artistic finishing (2026-12-19) — at the artistic finishing review gate
**Done:** #072 closed and checkpointed; baseline verified; passage pipe and valve wheel corrected with existing textures; room audit and critique; reversible composition mockup (7 groups, 133 parts) with before and after views; recommendations for #074. Report: [M7_P3_COMPOSITION_073](M7_P3_COMPOSITION_073.md).
**Files:** `assets/blender/scripts/mat_roblox_patch.py`, `places/recovery/M7_PowerRoomMaterials_Patch.luau` (v3), `places/recovery/M7_PowerRoomComposition_Mockup.luau` (new), `places/UNSEALED_M7_P3_{MATERIALS_INTEGRATED,COMPOSITION_EXPERIMENT}.rbxl` (new), `docs/screenshots/M7_P3_composition_073/`, docs. No `src/` or test change, no upload, no commit.
**Decisions:** #072 closeout ([DECISIONS](DECISIONS.md)). Pipe in service steel, because L6 dark rust vanished at Level 8. Organic tiling rejected for the band. Experiments ran in a second Studio on a copy, because the owner's playtest was running in M7_WORKING.
**Tests:**
- Passed (engine): only 2 parts and 2 variants differ from the open M7_WORKING (8 services fingerprinted); the filed mockup script rebuilds the tuned state with 0 differences; no mockup part collides, queries, touches or lights; solo Play boot without new errors.
- Measured (Play, Level 8): mockup +3,308 tris and +4 draws in the widest view, +6,944 and +7 from JB-2; no texture memory.
- Untested / Manual: frame time (window unfocused, 5.5 FPS); full v3 patch run in Studio; gameplay, Listener, 2-player and specs not rerun (nothing they cover changed); owner's look.
**Issues:** **M7_WORKING not saved yet:** Studio refuses to save during the owner's playtest. The corrections are in its Edit datamodel; steps in CURRENT_MILESTONE.
**Next:** save M7_WORKING; owner's artistic finishing review; then #074 if authorised.

## #073 — PowerRoom composition, production (2026-12-19) — Approved as built
**Done:** the two unsaved material corrections saved and re-verified; composition rebuilt for production (81 parts, 7 groups); valve and feed-cable meshes built headless and uploaded privately; validated; saved in M7_WORKING. Detail: [M7_P3_COMPOSITION_073](M7_P3_COMPOSITION_073.md) §8.
**Files:** `assets/blender/scripts/comp_{build,camera}.py`, `assets/export/kit_v073/`, `assets/blender/kit/{Kit_Composition_073.blend,stats_composition_073.json,surface_073.json,roblox_asset_manifest.json}`, `places/recovery/M7_PowerRoomComposition_Patch.luau`, `places/UNSEALED_M7_{WORKING,P3_COMPOSITION_BEFORE,P3_COMPOSITION_CANDIDATE}.rbxl`, `docs/screenshots/M7_P3_composition_073/final/`, docs. No `src/`, test, Lighting or flashlight change; no commit, push or publish.
**Decisions:** valve moved overhead and T2's tray laid against its radiator, both to stay out of camera reach ([DECISIONS](DECISIONS.md)).
**Tests:** Passed: mesh gate, solo boot, scripted walk, both objectives to power-on, Listener traversal (hook-driven), standing spectator clearance (simulated), rollback, reopened file, Selene and StyLua on the patch. Measured: 16.67 ms at Level 8 and 21; widest view +3,152 tris, +6 draws. Untested: powered captures, real 2-player spectator view, unit specs, human play.
**Issues:** a jumping spectated player's camera can touch ceiling-level pieces; two scripted waypoints timed out between JB-2 and the breaker (no collider there, cause not found).
**Closeout (same day):** composition approved as built; final PowerRoom art pending #074. `places/UNSEALED_M7_P3_COMPOSITION_APPROVED.rbxl` created read-only (`e6474e4d7a99781d1f8a809c9dd4716310b4fa01732ac29592430a4e3b041979`); a copy opened in Studio gave 63 scripts `2648:0a806faf` (= repo) and 81 parts. Five open items carried forward in [M7_P3_HANDOFF_074](M7_P3_HANDOFF_074.md) §6. No gameplay or visual test was rerun: the bytes are unchanged.
**Next:** #074 lighting, once authorised; it needs the decisions in the handoff §8.

## #074 — M7-P3 PowerRoom lighting (2026-12-19) — at the owner's artistic gate
**Done:** flashlight shadow question answered; global Lighting A/B in all six rooms; candidate S6 written as a reversible patch, corrected and saved as a separate place; performance, waypoint, 2-client and spec checks; four boards and a critique. Report: [M7_P3_LIGHTING_074](M7_P3_LIGHTING_074.md).
**Files:** `places/recovery/M7_PowerRoomLighting_Patch.luau`, `M7_074_{LightingHarness,Variants}.luau`, `M7_074_grab.ps1`, `places/UNSEALED_M7_P3_LIGHTING074_{BEFORE,EXPERIMENT,CANDIDATE}.rbxl`, `docs/screenshots/M7_P3_lighting_074/`, docs. No `src/`, test, global Lighting or flashlight change; no upload, commit, push or publish.
**Decisions:** none yet. Five are waiting for the owner (CURRENT_MILESTONE).
**Tests:** Passed: patch idempotent and exact revert, 63 scripts = repo, 152/152 specs, scripted power-on twice, teammate flashlight and spectator camera on 2 real clients. Measured: no frame, CPU or GPU cost. Untested: vault, extraction and Listener hunt, 3–4 players, human play, the flush lamp on a second client.
**Issues:** S6's new lamp hung about 1 stud off its pilaster (fixed); the first flashlight offset runs were invalid because the game's controller undid the offset (rerun); the power-on jump is smaller than in #073; Level 8 cannot show the beam at close range.
**Next:** owner's artistic review of the boards.

## #074 — PowerRoom lighting, final integration (2026-12-20) — at the final PowerRoom acceptance gate
**Done:** preservation checked (#070–#073 were committed and backed up; #074 was not) and completed; approved lighting, flashlight F1, Grade contrast 0.05 and a stronger power-on integrated and saved in M7_WORKING. Report: [M7_P3_LIGHTING_074](M7_P3_LIGHTING_074.md) §8.
**Files:** `src/shared/Config/{Flashlight,ElectricalTask}.luau`, `places/recovery/M7_PowerRoomLighting_Patch.luau`, `places/UNSEALED_M7_{WORKING,P3_LIGHTING074_INTEGRATED}.rbxl`, three `BOARD_074_FINAL_*.jpg`, `.gitignore` (raw captures), docs.
**Decisions:** the #074 integration brief ([DECISIONS](DECISIONS.md)). Powered tube 2.2: 0.65 unpowered alone left the jump at ×1.31.
**Tests:** Passed: patch idempotence and revert, 152/152 specs, scripted power-on, round reset, own flashlight, saved scripts = repo. Not run yet: 2-client flashlight with the F1 values (not enough free memory), focused frame timings (PC in use).
**Issues:** spectator camera clipping stays open. The first Level 8 shots after a quality change render black until the light grid warms up: take a warm-up pass.
**Next:** owner's final PowerRoom acceptance.

## #074 — PowerRoom pilot closeout (2026-12-20) — Done; owner accepted after a human playtest
**Done:** the two checks still owed from the integration. Report: [M7_P3_LIGHTING_074](M7_P3_LIGHTING_074.md) §8.
**Closeout:** the owner's human playtest passed and the owner gave final artistic acceptance. `places/UNSEALED_M7_P3_POWERROOM_APPROVED.rbxl` created read-only (`cmp` identical to M7_WORKING; `2da570dd…0a90a1`). Backup `D:/UNSEALED_Backups/2026-12-20_074_CLOSEOUT`. Production handoff: [M7_P3_PRODUCTION_HANDOFF](M7_P3_PRODUCTION_HANDOFF.md).
**Files:** docs, `places/README.md`, the approved place. M7_WORKING was played, never saved (hash unchanged).
**Decisions:** the owner accepted the final artistic direction ([DECISIONS](DECISIONS.md)).
**Tests:** Passed: 2-client teammate and spectator flashlight with the F1 values (real networked, scripted input); focused performance (12 of 12 samples at 16.6 ms; CPU 3.30 to 3.34 ms with the final values, 3.31 to 3.35 with #073 values in the same session). Manual: the owner's human playtest of the PowerRoom (Passed, reported by the owner; Levels 21 and 8 only). Untested: 3 to 4 players, human spectator validation, vault, extraction and Listener hunt on the final lighting.
**Issues:** spectator camera clipping is now its own repair item in [ROADMAP](ROADMAP.md). CPU cost varies between sessions with PC load (2.5 to 2.8 ms on 2026-12-19): compare configurations only within one session.
**Next:** none authorised. Facility-wide production (#075) needs the owner's approval; push and publish are not authorised.

## 2026-12-20: #075A spectator camera repair (integrated; accepted, see the closeout entry below)
**Done:** the spectator camera no longer rests inside environment art. Cause (verified in engine): the art has CanCollide and CanQuery off, so no workspace cast sees it.
- **Repair:** each client mirrors the art into a private `WorldModel` (`CameraOccluders`), and `SpectatorView` settles its boom clear of it. Design: [ARCHITECTURE](ARCHITECTURE.md) §3 "Visual-only art".
- **Corrected during the two-client test:** the first version also settled the pivot on every frame. Beside a pilaster that dropped the view about 1.3 studs (bounding box 1.15 deep, visible shaft 0.16). Removing that step altogether clipped in ceiling beams during jumps (92 of 2,401 live frames). Final rule: lower the pivot only when the camera has no clear place otherwise.

**Files:** new `src/client/CameraOccluders.luau`, `tests/CameraOccluders.spec.luau`; changed `src/client/SpectatorView.luau`, `src/shared/Config/SpectatorView.luau` (`DecorRadius`); docs, `places/README.md`.
**Studio changes:** M7_WORKING got the four scripts through Rojo and one save (`b1826519…4315`). No art, light, collider or property change (fingerprint equal).
**Decisions:** none new from the owner. Distance, height, field of view, follow rates and remotes are unchanged.

**Tests, final code unless noted**
| Check | Result | Evidence |
|---|---|---|
| Spectating a live agent: walk, sprint and jump (up and down), crouch, stand, pilaster hugging; pitch to 80 degrees; all rooms except the closed vault | Passed: 0 clipped of 16,205 frames at 60 FPS | Real networked, 2 clients, scripted input |
| Same jump route, mirror unplugged | 206 of 3,001 clipped (control) | Real networked |
| Camera steps over 1 / 2 / 4 studs on that route | 185 / 148 / 39 before, 184 / 117 / 23 after | Real networked; the agent's unfocused window ran at 6 FPS and adds steps to both |
| Same inputs through old and final rule, 166,000 frames | Passed: 2,391 clipped before, 1 after. Ordinary walking adds no step; near-wall walking goes from 47 to 55 steps over 1 stud in 6.75 min | Simulated, deterministic replay (an earlier replay matched the live camera to 0.012 studs) |
| Scraping along pilasters, 45 s | 60 steps over 1 stud before, 70 and 91 after; none over 4; 0 clipped | Real networked |
| Teammate light and watched beam follow pitch beyond the camera limit | Passed | Real networked |
| Death, spectating, Results, respawn to first person, both directions | Passed | Real networked; 5 full cycles and 6 fast resets on the previous build, 1 full cycle on the final one (the mirror code did not change between them) |
| One mirror, copies equal to the art, after every stage above | Passed, 386 of 386 | Real networked |
| Streaming out and in twice (386, 62, 0, 386) | Passed | Real engine streaming through `ReplicationFocus` (mirror code unchanged since) |
| 8,000 parts added and removed | Passed: 0 copies left, 0 of 1,600 sampled parts still referenced | Simulated |
| Isolation: 18,000 workspace queries with and without the mirror | Passed: 0 differ; same draw calls and triangles, no contacts, no tags, prompts or lights copied; no mirror on the server | Real client |
| Cost | Start 13 to 16 ms once; 0.7 µs per settle, same at 10,036 parts; about 2 to 3 KB per part | Studio client, see ARCHITECTURE for the Studio-only memory reading |
| Vault door opening, copy error 0 over 1,441 frames | Passed | Earlier #075A session, not rerun |
| Unit specs | Passed, 156 of 156 | Test copy and M7_WORKING |
| Selene | Passed, 0 | |
| StyLua | Passed on the changed files | Six untouched files fail only for CRLF line endings on disk; their LF content passes |

Free commit never went below 8.1 GB (floor 6). **Untested:** switching between two living agents (three players), 3 to 4 players, mobile, a human's impression of the motion. The board `docs/screenshots/M7_075_camera/BOARD_075_before_after.jpg` was taken with the first version.
**Issues:** in one jump frame the straight line from the body to the camera crossed a collider; the camera itself stays in the space swept from the body. The 25 s crouch run had 3 steps over 4 studs and no control run. The pilaster shaft meshes count as their bounding box; optional place-side fix in [ROADMAP](ROADMAP.md).
**Next:** owner review of #075A. Not committed. Remaining-room production is not authorised.

## 2026-12-20: #075A closeout: accepted by the owner, checkpointed and committed
**Done:** the owner accepted the technical results and the camera as built, after a satisfactory human spectator playtest. Closeout only: no code, art, light or place change.
- **Place verified:** M7_WORKING on disk is still `b1826519…4315` after the playtest. All 65 embedded scripts read from the saved file equal `src/` and `tests/`, path by path. Compared offline with `UNSEALED_M7_P3_POWERROOM_APPROVED.rbxl`, the 1,111 instances that are not scripts are the same: 2,020 of 2,026 property blocks are byte-equal, and the other six hold unique IDs and internal references, which point to the same objects in both files. No Rojo lock, no saved camera mirror.
- **Identity corrected:** the script identity recorded for #075A (`2836:c2667b9f`) came from a check script that wrote the checksums in decimal. With the documented recipe ([M7_HANDOFF](M7_HANDOFF.md) §2, 8-digit hex) the same 65 scripts give **`2730:11768ad2`**. The same decoder reproduces the recorded `2648:086e6feb` for POWERROOM_APPROVED. The code was never different, only the notation.
- **Checkpoint:** `places/UNSEALED_M7_P3_CAMERA075A_APPROVED.rbxl`, read-only, `cmp` identical to M7_WORKING.
- **Backup:** `D:/UNSEALED_Backups/2026-12-20_075A_CLOSEOUT` (Git bundle, every place file, this phase's handoffs, `SHA256SUMS.txt`).
- **Camera convention** moved to its permanent home, [ARCHITECTURE](ARCHITECTURE.md) §7, with pointers from the production handoff and [assets/README](../assets/README.md).

**Files:** the four #075A code and test files (unchanged since validation), docs, `places/README.md`, `assets/README.md`, new [M7_P3_HANDOFF_075B](M7_P3_HANDOFF_075B.md).
**Decisions:** accepted as built; no further camera tuning; pilaster meshes unchanged; remaining limits to M7-P5 or later ([DECISIONS](DECISIONS.md)).
**Tests:** Manual: the owner's spectator playtest (Passed, reported by the owner; rooms, quality level and player count not recorded). Passed today: Selene (0), StyLua on the four changed files, the offline place checks above. Not rerun: the 156 specs and the two-client tests, because neither the code nor the place changed since they passed.
**Issues:** remaining camera limits are in [ROADMAP](ROADMAP.md), "Spectator camera: accepted limits".
**Next:** #075B, MainCorridor and ServiceTunnel, on the owner's brief ([M7_P3_HANDOFF_075B](M7_P3_HANDOFF_075B.md)). Not started. Nothing pushed, uploaded or published.

## 2026-12-20: #075B Phase C validation (session 2): promoted, one sign fix open
**Done:** Play captures, corrections with existing assets (dry roughness on damp concrete, whiter stencils, framed door leaf, floor wear, 12 redundant rods removed), full technical validation, promotion to M7_WORKING (`4cd4ec51`), boards.
**Files:** `places/recovery/M7_Corridors075B_Patch.luau`, `places/recovery/rbxl_script_check.py`, `docs/screenshots/M7_P3_corridors_075B/` (`board_c.py`, four `BOARD_C_*`), docs. No source change.
**Tests:** all results, with evidence type, in [M7_P3_HANDOFF_075B_C](M7_P3_HANDOFF_075B_C.md). Untested: human look, 3 to 4 players, mobile; specs not rerun.
**Issues:** the POWER ROOM column sign is nearly invisible at Level 21.
**Next:** that sign fix, re-promotion, owner's artistic review. Nothing committed, uploaded, pushed or published.

## 2026-12-20: #075B Phase C sign fix (session 3): at the artistic approval gate
**Done:** the two junction column signs are readable again: same atlas art on a SurfaceGui (LightInfluence 0.7, tint `fff2d9`) in place of four meshes. Cause: grey ink tinted darker again. Candidate rebuilt (`4c2062f1`), captures and boards redone.
**Files:** `places/recovery/M7_Corridors075B_Patch.luau`, `docs/screenshots/M7_P3_corridors_075B/` (`board_c.py`, `BOARD_C_signs.jpg`, junction captures), docs. No source change, no upload.
**Tests (real engine, solo):** Passed: revert and idempotency, readability at Levels 8 and 21, MC_01 51 draws, offline script check. Not rerun: memory, hunts, navigation, two clients, specs. Untested: human look, 3 to 4 players, mobile.
**Issues:** M7_WORKING was open in the owner's Studio, so the new candidate is not copied over it yet.
**Next:** that copy, then the owner's artistic review. Nothing committed, uploaded, pushed or published.

## 2026-12-21: #075B closeout (session 3): art approved, texture fix, promoted, playtest pending
**Done:** owner approved the art as built. Checked the recorded results (performance, memory, navigation, hunts, transitions, two-client spectator: all in the handoff, Passed) and every read-only checkpoint hash. Found that the column-sign SurfaceGuis held the whole atlas uncompressed (+5.1 MB); fixed with one authorised upload, a pixel-identical 416x336 crop (`92869386357802`). Rebuilt, re-measured, promoted to M7_WORKING (`65b8f88f`), opened it for the owner.
**Files:** `assets/blender/scripts/mat_field.py` (GUI_CROPS, `--crops-only`), `assets/textures/library/L10_FieldAtlas/{L10_FieldAtlas_ColumnSigns.png,gui_crops.json}`, `upload_inventory_075B.json`, `roblox_texture_manifest.json`, the patch, docs (MATERIAL_STANDARD convention, DECISIONS, handoff, places and assets README).
**Tests (real engine, solo, fresh Studio per configuration):** Passed: texture memory 90.68 MB final vs 89.84 previous (#075B about +6.1 MB, target 8); upload pixel-exact; revert and reapply identical; sign pixels within 1/255 at Levels 8 and 21, flashlight off and on; scripts equal the repo; checkpoint hashes. Not rerun: navigation, hunts, two clients, specs (no collider, light or code change). Untested: human playtest (next), 3 to 4 players, mobile.
**Next:** owner's playtest; then approved checkpoint, closeout docs, local commit.

## 2026-12-21: #075B closeout: accepted by the owner, checkpointed and committed
**Done:** the owner completed the human playtest and accepted the Main Corridor and Service Tunnel as built, with no further artistic changes. Verified M7_WORKING against the final candidate; recorded the read-only approved checkpoint; closeout docs; local commit; D: backup; #076 start brief ([M7_P3_HANDOFF_076](M7_P3_HANDOFF_076.md)).
**Checkpoint:** `places/UNSEALED_M7_P3_CORRIDORS075B_APPROVED.rbxl`, read-only, 443,319 B, SHA-256 `65b8f88fb3dff756ac35e924cb901a0e7f49411ca140f9783d6507e41216158a`, 65 scripts `2730:11768ad2`. The file was already copied at promotion (00:15); the closeout verified it rather than copying again.
**Files:** docs (CURRENT_MILESTONE, ROADMAP, DECISIONS, INDEX, M7_P3_HANDOFF_075B_C, M7_P3_PRODUCTION_HANDOFF, new M7_P3_HANDOFF_076), `places/README.md`; plus the uncommitted #075B work from sessions 1 to 3.
**Texture memory (final):** GraphicsTexture 90.68 MB, previous candidate 89.84; #075B about +6.1 MB of 8 (two Studio measurements with different views, fresh process each; not a live client, not a cold cache).
**Tests:** Passed (offline, this session): M7_WORKING, CANDIDATE and APPROVED SHA-256 equal and `cmp` identical; 65 scripts equal to the repo (`2730:11768ad2`) in M7_WORKING and APPROVED; every earlier approved checkpoint hash unchanged; part and instance deltas read from the files (+276 parts, +366 instances, lights unchanged). Manual: owner's human playtest, accepted. Not rerun (passed in sessions 2 and 3, nothing changed): performance, memory, navigation, hunts, two clients. Untested: 3 to 4 players, specs, cold cache, live-client memory, mobile.
**Next:** #076, Freight Elevator and Security Antechamber, only with the owner's brief. Nothing pushed, uploaded or published.

## 2026-12-22 — M7-P3 #076A: Freight Elevator and Security Antechamber composition study (Phase A complete, approval pending)
**Done:** measured both rooms and built a reversible mockup in an isolated place (session 1); inspected revision 2, corrected it into revision 3, captured matched boards, ran the checks and wrote the proposal (session 2): [M7_P3_PROPOSAL_076](M7_P3_PROPOSAL_076.md).
**Main corrections:** the car is dark rust again; one lamp hangs at the car centre; amber FREIGHT LIFT plates restored; quieter lane lines; shorter cold light and stronger arch red; door frame split so its hull no longer fills the doorway for the spectator camera.
**Files:** new `docs/M7_P3_PROPOSAL_076.md`, `docs/M7_P3_HANDOFF_076A.md`, `docs/screenshots/M7_P3_liftsa_076/`, `places/recovery/M7_076_*` (mockup, harness, shot and board scripts, Rojo test project); updated CURRENT_MILESTONE, INDEX, ROADMAP, `places/README.md`. No source change.
**Places:** M7_WORKING unchanged (`65b8f88f…`); read-only `UNSEALED_M7_P3_LIFTSA076_BEFORE.rbxl`; `UNSEALED_M7_P3_LIFTSA076_EXPERIMENT.rbxl` (`849837dc…`, never promote).
**Tests:** Passed (solo Studio Play, hook-driven): collider and prompt fingerprint, revert, LiftLever and terminal prompts, amber departure and Results, six computed routes, render cost A/B. Simulated: spectator camera, 15,000 poses. Untested: two real spectators, 3 to 4 players, human walk, Listener hunt, texture memory. Specs not run (no source change).
**Next:** the owner's answers to the proposal, section 7. Nothing committed, pushed, uploaded or published.

## 2026-12-22 — M7-P3 #076B: Freight Elevator and Security Antechamber production meshes (upload gate)
**Done:** built 25 meshes in headless Blender from the approved revision 3, reviewed them under neutral, cold, amber and flashlight-like light, corrected the defects found, and prepared boards, a preview scene and the upload inventory: [M7_P3_HANDOFF_076B](M7_P3_HANDOFF_076B.md).
**Files:** new `assets/blender/scripts/liftsa_{build,validate,preview,sheet}.py`, `assets/blender/kit/{Kit_LiftSA_076.blend,stats_liftsa_076,validation_liftsa_076,upload_inventory_076B}`, `assets/blender/materials/Preview_LiftSA_076.blend`, `assets/export/kit_v076/`, `docs/screenshots/M7_P3_liftsa_076B/`; updated CURRENT_MILESTONE, DECISIONS, INDEX, the proposal's status line.
**Studio changes:** none. One read-only query of both rooms' parts in the open M7_WORKING Studio; its file hash is unchanged.
**Corrected in review:** quadrant plates read as horns; bare fittings read black; key caps vanished into their backing; the station's conduit entry was on the wrong side; the terminal badge stood 0.20 off the collider.
**Tests:** offline mesh gate, FBX re-import, rebuild comparison, clear openings, sightlines: Passed. All engine, camera, multiplayer and human tests: Untested.
**Known issues:** even paint without edge wear; see the handoff, section 5.
**Next:** the owner's upload decision. Nothing uploaded, integrated, committed, pushed or published.

## 2026-12-22: M7-P3 #076C, lift and antechamber integrated in the experiment place (validation unfinished)
**Done:** 25 private mesh uploads, reversible patch, lighting corrections, captures at Levels 21 and 8. Detail: [M7_P3_HANDOFF_076C](M7_P3_HANDOFF_076C.md).
**Files:** `places/recovery/M7_LiftSA076_Patch.luau`, `M7_076_Harness.luau`, `M7_076_rojo.project.json`, `upload_inventory_076B.json`, experiment place, `docs/screenshots/M7_P3_liftsa_076C/`, docs. No source change, no commit.
**Tests:** Passed (real engine): import fidelity 25 of 25, idempotence, exact revert, budgets, M7_WORKING and checkpoint hashes. Failed: Level 8 look of booth and lockers (almost white). Untested: camera, two clients, prompts, navigation, Listener, departure, performance, texture memory, mesh shimmer.
**Issues:** the session overshot the owner's 80 % context stop (82 %).
**Next:** Level 8 correction, then the remaining validation.

## 2026-12-22: M7-P3 #076D, camera regression solved and two-client test passed
**Done:** root cause of the 85 camera poses, art-only correction of the landing steam riser, real two-client spectator test, sprint check of the cage mesh. Detail: [M7_P3_HANDOFF_076D](M7_P3_HANDOFF_076D.md).
**Files:** `places/recovery/M7_LiftSA076_Patch.luau`, experiment place, `docs/screenshots/M7_P3_liftsa_076D/`, `.gitignore`, docs. No source change, no commit.
**Decisions:** no camera code changed; the pipe moved instead.
**Tests:** Passed (simulated): 61,200 poses, 75,264 replayed frames and 12,096 raised-surface poses, 0 real clips. Passed (real networked, 2 clients, scripted): 0 of 7,022 frames in art. Passed (real engine): sprint mesh at Levels 21 and 8, exact revert, idempotence, budgets, scripts = repo, checkpoint hashes. Not rerun: performance, prompts, departure, Listener, texture memory (two parts fewer, nothing they cover changed). Untested: human look, 3 to 4 players, mobile, unit specs.
**Issues:** the first two-client start took free commit to 5.90 GB before the guard stopped it. `Settle` and the old check use bounding boxes, so a round pipe counts as its box.
**Next:** the owner's playtest at Level 21 and verdict.

## 2026-12-23: M7-P3 #076 closeout, Freight Elevator and Security Antechamber accepted
**Done:** the owner accepted both rooms as built ("Accepted, close it", #077A). Candidate verified, copied to a read-only approved checkpoint and promoted to M7_WORKING; records updated.
**Files:** new `places/UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`; `places/UNSEALED_M7_WORKING.rbxl` (now `b9db07a2…`); CURRENT_MILESTONE, DECISIONS, INDEX, ROADMAP, `places/README.md`, `assets/README.md`. No source change.
**Tests:** Passed (offline): candidate, APPROVED and M7_WORKING share SHA-256 `b9db07a2e6f58532567b83a91ddcf07ac37ef830f7738525cf8b08099dccf2f4`; their 65 scripts equal the repo (`2730:11768ad2`); the previous M7_WORKING bytes are kept in the read-only #075B checkpoint. Not rerun: everything #076C and #076D passed, because the bytes did not change. Untested: 3 to 4 players, mobile, unit specs.
**Next:** M8, by the owner's strategic plan. Nothing pushed, uploaded or published.

## 2026-12-23: #077 M8 strategic rebaseline (#077A, #077B) and M8-A closeout
**Done:** the owner reset the direction to gameplay first (2026-12-22). #077A audited the project; #077B finished the strategic plan. The owner approved revision 2 on 2026-12-23. M8-A then preserved the documents, closed #076, created the M8 checkpoints and updated the project documentation.
**Files:** new [M8_DESIGN](M8_DESIGN.md), [M8_STRATEGIC_PLAN_077B](M8_STRATEGIC_PLAN_077B.md), [M8_STRATEGIC_HANDOFF_077A](M8_STRATEGIC_HANDOFF_077A.md); updated GDD, ROADMAP, DECISIONS, ARCHITECTURE, SKILLS, INDEX, CURRENT_MILESTONE, `CLAUDE.md`, `places/README.md`; M7 notes moved to [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md). New `places/UNSEALED_M8_BEFORE.rbxl` (read-only) and `UNSEALED_M8_WORKING.rbxl`. No change in `src/` or `tests/`.
**Decisions:** 36 confirmed owner decisions recorded in DECISIONS; the slice death rule, the freight lift as the ending and the desktop-only wording are superseded for M8. M7 is suspended, not completed.
**Tests:** Passed (offline): plan body, revision 1 and every owner text equal their sources; M8_DESIGN keeps every line of plan sections 3 to 9; relative links in new and changed documents resolve; place hashes. Untested: specs and playtests (no code changed).
**Next:** M8-B1, the coarse blockout of the whole chapter, only with the owner's go-ahead. Nothing pushed, uploaded or published.

## 2026-12-24: M8-B1 closeout, Chapter 1 graybox accepted (#078B to #081)
**Done:** built, checked and corrected a disposable graybox of the whole chapter; the owner walked the #080 version and accepted it as the spatial baseline. Saved, checkpointed, documented; B2 handoff written. Phase history: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md).
**Files:** new `places/recovery/M8_Blockout.luau` and `M8_Blockout_079.luau`, `docs/m8_b1/`, `docs/M8_B1_*.md`, `docs/M8_B2_HANDOFF_081.md`, `docs/archive/M8_PHASE_LOG.md`, `docs/screenshots/M8_B1/`; updated CURRENT_MILESTONE, DECISIONS, INDEX, M8_DESIGN, ROADMAP, `places/README.md`. No change in `src/` or `tests/`.
**Studio changes:** `UNSEALED_M8_WORKING.rbxl` holds #080 (`8a92ce14…`); new read-only `UNSEALED_M8_B1_GRAYBOX080_APPROVED.rbxl` (same bytes) and `UNSEALED_M8_B1_GRAYBOX080_BEFORE.rbxl` (#079, `1198295f…`).
**Decisions:** #080 accepted as the baseline; the seal shuts behind the lift, in principle and on conditions; B2 stays functional ([DECISIONS](DECISIONS.md)).
**Tests:** Passed (direct): fingerprint, saved file against script build, rebuild and revert of both layouts, underground unchanged, scripts equal the repo, 47 other place files unchanged. Passed (simulated): routes, clearance, climbing and sightlines (#080), 156 of 156 specs. Manual: the owner's walk. Untested: frame rate, two real clients, fairness, fear, pacing.
**Known issues:** 17 open items with their phases in [ROADMAP](ROADMAP.md) "Open after M8-B1", first of all the raised places the Mourner cannot reach.
**Next:** M8-B2, only with the owner's go-ahead. Nothing pushed, uploaded or published.
