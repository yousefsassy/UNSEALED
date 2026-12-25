# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md), [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Active: M8-C1a step 2, The Duet (#094)
**S2.0 is done. S2.1 is written but not tested live. Go on here: [m8_c1a/S21_HANDOFF](m8_c1a/S21_HANDOFF.md)** (exact state, what is proven, next steps). Then stop at Pause 1, where the owner plays. The mandate: [m8_c1a/STEP2_BRIEF_094](m8_c1a/STEP2_BRIEF_094.md) (mandate, the seven safeguards, contracts, order of work, traps). The full plan: [M8_C1A2_PLAN_093](M8_C1A2_PLAN_093.md), Part 1 wins.

| Checkpoint | State |
|---|---|
| **S2.0** dark night above ground only, glass, dining table, sound candidates | **Done**, commit `e41674c`. Open: the light through a real lift ride and the stair |
| **S2.1** the duet, whole but ugly | **In progress.** Code complete, 327 of 328 specs, no live check yet, place not saved |
| **Pause 1** | The owner plays. Needs temporary sound they have accepted |
| S2.2 to S2.6, Pause 2 | Approved as a plan, **not authorised to begin**. They depend on Pause 1 |

### Open from step 1
1. **A1, the two-client regression, is open.** Not run since jump height and player collisions changed (#091): about 7.4 GB of commit memory were free on 2026-12-25 with every test window of mine closed, about 13 are needed. **S2.3 does not begin before it has passed.** How: [brief](m8_c1a/STEP2_BRIEF_094.md) section 7. Also ROADMAP items 1 and 15.
2. **Human horror validation is not passed.** Its questions move to the house playtest ([ROADMAP](ROADMAP.md) "Technical and human validation of C1a").
3. **Provisional:** perch answer 5, Between the Coats (its second playtest is postponed; both comparison builds stay).

### The owner decides
1. **Sounds for Pause 1** (hum, motif, piano tone, line hiss, glass, steps): the candidates are in [m8_c1a/SOUNDS_S20](m8_c1a/SOUNDS_S20.md), no answer yet. A private upload, such as a recorded voice, is asked for separately.
2. **What a dead player sees** while the teammate they watch hides ([ROADMAP](ROADMAP.md) open item 24). Not urgent.
3. **Endless loops outdoors** (store shed, fuel tank, machines): the windows and the dining table are closed in S2.0, the turn-back experiment is S2.5.

### Rules that hold
- **Standing go-ahead (#088B, #090, #094):** routine work, tests, verified local saves, commits and backups in this scope. **Not authorised:** S2.2 and later, private audio upload, further changes to the coats, push, publish, cloud save, final art, animation, melody or audio, Listener redesign, C1b, C2, three or more clients.
- **She is off by default** (`Config/Mourner.Enabled`) until S2.6. Studio switches, all `ServerStorage` attributes: `MournerEnabled`, `CoatsTest` (a closet's name), `NightTest`, `NightRun` (`NightDark` is gone since S2.0). Remove them before every save of a checkpoint.
- **Two menus above the game picture belong to the PC, not to the place:** the network stands on "Bad Connection (3G)" (Play answers about 0.4 s late), the graphics on Auto. Set LAN before a playtest or a measurement; below about graphics level 15 the yard looks like a grey day.
- **Holds for every phase:** the owner's creative quality requirements ([ROADMAP](ROADMAP.md)), the permanent references ([GDD](GDD.md) §1), the lighting vision ([VISUAL_DIRECTION](VISUAL_DIRECTION.md) §1). [M8_DESIGN](M8_DESIGN.md) stays the authority.
- **Open items:** [ROADMAP](ROADMAP.md) "Open after M8-B1".

## State
- **Newest state:** `UNSEALED_M8_WORKING.rbxl`, saved after S2.0: 619,699 B, `50657fdb6de26f6e4b8b7e6436d798c02fefb2420bf7e47b70afff3d501b0cc7`. The S2.1 parts are not in it.
- **Before step 2:** read-only `UNSEALED_M8_C1A7B_CHECKPOINT.rbxl`, 617,092 B, `13b71e748760ecf556b638f9be272615b911abab913ef4c4c590bfe09f990c26`, 128 scripts `5171:85a0a512` (= commit `dae669d`) plus `TestNamesKey`. Since then the repo differs in one test driver, `tests/ChapterRun.luau` (#094).
- **Step 2 begins from** this file; it is the BEFORE of S2.0 (no separate copy needed, it is read-only).
- **For the owner to play:** `UNSEALED_M8_C1A_NIGHT_DARK.rbxl` (read-only), `UNSEALED_M8_COATS_FIRST.rbxl`, `UNSEALED_M8_COATS_REFINED.rbxl`. Never build on them.
- **Approved B2 checkpoint:** read-only `UNSEALED_M8_B2_APPROVED.rbxl`, commit `f28f721`, local tag `m8-b2-approved`. All others: [places/README](../places/README.md).
- **Stale window recovery:** a Studio window opened before the last save of `UNSEALED_M8_WORKING.rbxl` holds an older state under the same name. Close it **without saving**. If one was saved, stop and compare the hash with the one above before going on.
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** `2026-12-25_094_M8C1A_STEP1_CLOSEOUT`, verified (Git history with the tag, B2_APPROVED, C1A7B_CHECKPOINT, recovery scripts). Before it: `2026-12-25_091_M8C1A7B_INCREMENTAL`; `2026-12-25_090_M8C1A7_INCREMENTAL`; `2026-12-25_089_M8C1A5_INCREMENTAL`; `2026-12-24_087_M8B2_CLOSEOUT` holds every older place file.
- **Tests before S2.1:** 305 of 305 specs, the Listener's eleven one-player scenarios, the whole chapter without her in all three endings (Blackout #091, Lockdown and Venting #094) and 30 minutes with her (2026-12-25, simulated); B2's full final regression in [ACCEPTANCE_087](m8_b2/ACCEPTANCE_087.md).
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Studio practice:** run place patches before connecting Rojo. Config changes from a Studio command do not reach the server: use the `ServerStorage` attributes ([ARCHITECTURE](ARCHITECTURE.md) §3). After `RoundTest` `Kill`, wait until `Agent` is no longer `Alive`. With two clients a background window runs at 5 FPS and the server sees a body about 1.5 s late (`ClientRun` `C.Pause = 2`). Graphics quality goes back to Automatic with `StudioDeviceSimulatorService:SetSimulatorControlAsync("Performance", "graphics-play-quality", "Automatic")`.
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms; a prompt that has to be held never triggers there); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile. `screen_capture` does not draw prompts.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
