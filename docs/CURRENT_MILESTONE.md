# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md), [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## No active phase. Next: M8-C1a, the house and the Mourner
**M8-B2 is technically accepted and closed (#087):** [ACCEPTANCE_087](m8_b2/ACCEPTANCE_087.md). It is not creative acceptance of the current gameplay.

- **C1a is not authorised.** It needs the owner's go-ahead, then a plan and its approval. Start brief: [M8_C1_CREATIVE_HANDOFF](M8_C1_CREATIVE_HANDOFF.md); technical facts: [M8_C1_HANDOFF](M8_C1_HANDOFF.md).
- **First task then:** step 1, an ordinary night: the Mourner by sight and errands, closets, disturbances, pursuit, prototypes for perches and stairs. No scenes, no piano. It ends at the horror test; if that fails, step 2 does not start.
- **Holds for every phase:** the owner's creative quality requirements ([ROADMAP](ROADMAP.md)). [M8_DESIGN](M8_DESIGN.md) stays the authority; [M8_CREATIVE_PROPOSAL_086](M8_CREATIVE_PROPOSAL_086.md) is a provisional reference and its story details are not canon.
- **Not authorised:** push, publish, upload, cloud save, three or more clients.
- **Decision needed early in C1a:** the neutral hum for the horror test. The rest: start brief, section 5.
- **Open items:** all kept in [ROADMAP](ROADMAP.md) "Open after M8-B1" (1 to 8, 11, 13 to 18, 20 to 23), each with its phase.
- **Old formatting debt:** six files fail `stylua --check` only because their local copies have Windows line endings; the committed versions pass (`FlashlightController`, `ListenerAudioController`, `MovementAudioController`, `CriticalCues`, `Config/ListenerAudio`, `CriticalCues.spec`). Left alone.

## State
- **M8 working place:** `UNSEALED_M8_WORKING.rbxl`, 533,088 B, `b060412acec4682d56f07beb3eb2ad5af5d54b177476924109693ed711599d96`. 101 scripts `4130:a2e450cd` (= repo) plus the graybox's `TestNamesKey`.
- **Approved B2 checkpoint:** read-only `UNSEALED_M8_B2_APPROVED.rbxl`, same bytes; so is `UNSEALED_M8_B2_CANDIDATE.rbxl`. All others: [places/README](../places/README.md).
- **Stale window recovery:** a Studio window opened before the last save of `UNSEALED_M8_WORKING.rbxl` holds an older state under the same name: no `Workspace.M8Chapter.ListenerAvoid` means older than B2.6. Close it **without saving**. If one was saved, copy `UNSEALED_M8_B2_APPROVED.rbxl` over the working file and check the hash. **Never recover it from `GRAYBOX080_APPROVED`:** that holds none of B2's code or objects.
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** the newest is `D:/UNSEALED_Backups/2026-12-24_087_M8B2_CLOSEOUT`, a full one (all of Git, every place file).
- **Tests:** 219 of 219 specs (#087, simulated); full final regression in [ACCEPTANCE_087](m8_b2/ACCEPTANCE_087.md).
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Studio practice:** run place patches before connecting Rojo. Config changes from a Studio command do not reach the server: use the `ServerStorage` attributes ([ARCHITECTURE](ARCHITECTURE.md) §3). After `RoundTest` `Kill`, wait until `Agent` is no longer `Alive`. With two clients a background window runs at 5 FPS and the server sees a body about 1.5 s late (`ClientRun` `C.Pause = 2`). Graphics quality goes back to Automatic with `StudioDeviceSimulatorService:SetSimulatorControlAsync("Performance", "graphics-play-quality", "Automatic")`.
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
