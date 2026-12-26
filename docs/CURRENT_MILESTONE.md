# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md), [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Active: M8-C1a step 2, The Duet: **Pause 1** (#095)
**S2.0 and S2.1 are technically done. The next step is the owner's:** choose the sounds, then play the candidate. Guide: [m8_c1a/PLAYTEST_PAUSE1](m8_c1a/PLAYTEST_PAUSE1.md). File: `places/UNSEALED_M8_C1A2_PAUSE1.rbxl` (read-only, she is on). **S2.2 is not authorised.** Mandate and contracts: [m8_c1a/STEP2_BRIEF_094](m8_c1a/STEP2_BRIEF_094.md); the full plan: [M8_C1A2_PLAN_093](M8_C1A2_PLAN_093.md), Part 1 wins. Numbers: [m8_c1a/RESULTS](m8_c1a/RESULTS.md) "C1a step 2".

| Checkpoint | State |
|---|---|
| **S2.0** dark night above ground only, glass, dining table | **Done.** The light through a real lift ride was wrong (it jumped) and is repaired (#095) |
| **S2.1** the duet, whole but ugly | **Technically done** (#095), simulated with one client. Two defects of recognition, the overlap of hum and tune, and a call after the answer repaired on the way |
| **Pause 1, creative gate** | **Open.** Waits for the owner's yes to the sounds (none accepted) and for the playtest |
| S2.2 to S2.6, Pause 2 | Approved as a plan, **not authorised to begin**. They depend on Pause 1 |

**Next after Pause 1:** the owner's answers into RESULTS and DECISIONS, chosen sounds to the top of their lists in `Config/DuetAudio`, then S2.2 only on the owner's word.

### Open from step 1
1. **A1, the two-client regression, is open and mandatory: S2.3 does not begin before it has passed.** Not run since jump height and player collisions changed (#091), nor with the duet. On 2026-12-25 (#095) 2.9 to 3.6 GB of commit memory were free with two Studio windows open, one of them the owner's; about 13 are needed and this PC has no pagefile. How: [brief](m8_c1a/STEP2_BRIEF_094.md) section 7; what the duet adds to it: [RESULTS](m8_c1a/RESULTS.md) "C1a step 2", "Not done". Also ROADMAP items 1 and 15.
2. **Human horror validation is not passed.** Its questions move to the house playtest ([ROADMAP](ROADMAP.md) "Technical and human validation of C1a").
3. **Provisional:** perch answer 5, Between the Coats (its second playtest is postponed; both comparison builds stay).

### The owner decides
1. **Sounds for Pause 1** (hum, her voice, piano, line hiss, steps): the listening page `assets/audio/external/prepared/AUDITION.html` (real recordings, letters from P) and `places/UNSEALED_M8_SOUNDS.rbxl` (Creator Store, letters from A); list in [m8_c1a/SOUNDS_S20](m8_c1a/SOUNDS_S20.md). **Answered (#097), with the yes to one private upload each: voice P, dead key P, snow step P, indoor step Q, hiss Q.** Open: the hum (S or T: P with wind), her two voices (#098: twelve lines chosen by the owner, their order and moments **approved**, in [m8_c1a/HER_VOICE_098](m8_c1a/HER_VOICE_098.md); all twelve and five ghost voices are saved, mixed and on the listening page; ghosts: **P** chosen by the owner; the first catch of the night: **T** (10 s), chosen by the owner; **uploaded and built 2026-12-26**, to be judged by playing `places/UNSEALED_M8_C1A2_VOICES.rbxl`, guide in the same file), piano, relay. Originals from Freesound still needed: 439504 (hum and voice), 536770 (indoor step). **Nothing is uploaded; one round for all.** Then: fetch the originals of chosen Freesound previews, prepare again, upload, ids into `Config/DuetAudio`; piano and voice then pick the recorded note nearest to the key (small change in `PianoController` and `MournerController`), and `Melody.VoiceOctave` is 1 if the owner prefers her at the piano's height. Rules: [AUDIO_SOURCING](AUDIO_SOURCING.md).
2. **What a dead player sees** while the teammate they watch hides ([ROADMAP](ROADMAP.md) open item 24). Not urgent.
3. **Endless loops outdoors** (store shed, fuel tank, machines): the windows and the dining table are closed in S2.0, the turn-back experiment is S2.5.

### Rules that hold
- **Standing go-ahead (#088B, #090, #094):** routine work, tests, verified local saves, commits and backups in this scope. **Not authorised:** S2.2 and later, private audio upload, further changes to the coats, push, publish, cloud save, final art, animation, melody or audio, Listener redesign, C1b, C2, three or more clients.
- **She is off by default** (`Config/Mourner.Enabled`) until S2.6. Studio switches, all `ServerStorage` attributes: `MournerEnabled`, `CoatsTest` (a closet's name), `NightTest`, `NightRun` (`NightDark` is gone since S2.0). Remove them before every save of a checkpoint.
- **Two menus above the game picture belong to the PC, not to the place:** the network stands on "Bad Connection (3G)" (Play answers about 0.4 s late), the graphics on Auto. Set LAN before a playtest or a measurement; below about graphics level 15 the yard looks like a grey day.
- **Holds for every phase:** the owner's creative quality requirements ([ROADMAP](ROADMAP.md)), the permanent references ([GDD](GDD.md) §1), the lighting vision ([VISUAL_DIRECTION](VISUAL_DIRECTION.md) §1). [M8_DESIGN](M8_DESIGN.md) stays the authority.
- **Open items:** [ROADMAP](ROADMAP.md) "Open after M8-B1".

## State
- **Newest state:** `UNSEALED_M8_WORKING.rbxl`, saved with her words (#098): 646,603 B, `7dec803b8563aa2ecbefa63ee2b570819f56ee834180289f4e9fa97222331c80`, 144 scripts `5786:e97b6ea2` (= repo) plus `TestNamesKey`. She is off in it. Before it: the Pause 1 candidate.
- **Her words, to play:** read-only `UNSEALED_M8_C1A2_VOICES.rbxl`, 646,627 B, `4426dd1c5993e3859d23d331768075a249b76b42f1393da0e1748232f0005ac2`: the same place with `MournerEnabled` = true.
- **Pause 1 candidate:** read-only `UNSEALED_M8_C1A2_PAUSE1.rbxl`, 641,296 B, `62e7cbc4aa5a64ae358c773b7ade241159301db2c5e6709cbe9e9791003b85dd`: the same place with `MournerEnabled` = true.
- **Before step 2:** read-only `UNSEALED_M8_C1A7B_CHECKPOINT.rbxl`, 617,092 B, `13b71e748760ecf556b638f9be272615b911abab913ef4c4c590bfe09f990c26`, 128 scripts `5171:85a0a512` (= commit `dae669d`) plus `TestNamesKey`. Since then the repo differs in one test driver, `tests/ChapterRun.luau` (#094).
- **Step 2 begins from** this file; it is the BEFORE of S2.0 (no separate copy needed, it is read-only).
- **For the owner to play:** `UNSEALED_M8_C1A_NIGHT_DARK.rbxl` (read-only), `UNSEALED_M8_COATS_FIRST.rbxl`, `UNSEALED_M8_COATS_REFINED.rbxl`. Never build on them. The sounds: `UNSEALED_M8_SOUNDS.rbxl` (not in Git).
- **Approved B2 checkpoint:** read-only `UNSEALED_M8_B2_APPROVED.rbxl`, commit `f28f721`, local tag `m8-b2-approved`. All others: [places/README](../places/README.md).
- **Stale window recovery:** a Studio window opened before the last save of `UNSEALED_M8_WORKING.rbxl` holds an older state under the same name. Close it **without saving**. If one was saved, stop and compare the hash with the one above before going on.
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** `2026-12-26_098_M8C1A2_VOICES_INCREMENTAL`, verified (Git history, M8_WORKING, the file with her words). Before it: `2026-12-25_095_M8C1A2_PAUSE1_INCREMENTAL`, verified (Git history, M8_WORKING, the Pause 1 candidate, recovery scripts). Before it: `2026-12-25_094_M8C1A_STEP1_CLOSEOUT`, verified (Git history with the tag, B2_APPROVED, C1A7B_CHECKPOINT, recovery scripts). Before it: `2026-12-25_091_M8C1A7B_INCREMENTAL`; `2026-12-25_090_M8C1A7_INCREMENTAL`; `2026-12-25_089_M8C1A5_INCREMENTAL`; `2026-12-24_087_M8B2_CLOSEOUT` holds every older place file.
- **Tests on this state (#098):** 341 of 341 specs; all eleven voice files at their moments, simulated, one client, window in the background at 4 FPS. **To repeat at full speed:** `DuetRun` "window" (at 4 FPS she got stuck on the way to the workroom; at 60 FPS before #098 she did not). Before #098: the duet live, lift and stair light both ways, the whole chapter without her (Venting) and with her (Blackout), all simulated with one client. The Listener's eleven scenarios and 30 minutes with her: before S2.1, nothing of them touched since. B2's full final regression: [ACCEPTANCE_087](m8_b2/ACCEPTANCE_087.md).
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Studio practice:** run place patches before connecting Rojo. Config changes from a Studio command do not reach the server: use the `ServerStorage` attributes ([ARCHITECTURE](ARCHITECTURE.md) §3). After `RoundTest` `Kill`, wait until `Agent` is no longer `Alive`. With two clients a background window runs at 5 FPS and the server sees a body about 1.5 s late (`ClientRun` `C.Pause = 2`). Graphics quality goes back to Automatic with `StudioDeviceSimulatorService:SetSimulatorControlAsync("Performance", "graphics-play-quality", "Automatic")`.
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms; a prompt that has to be held never triggers there); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile. `screen_capture` does not draw prompts.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
