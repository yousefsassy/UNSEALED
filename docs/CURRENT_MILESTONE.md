# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md), [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Active: M8, Chapter 1 playable foundation
**M8-B1 is accepted and closed (#081, 2026-12-24). M8-B2 has not started. Next unfinished task: the owner starts B2 in a fresh session with [M8_B2_HANDOFF_081](M8_B2_HANDOFF_081.md), which begins with five questions for the owner.**

- **Accepted baseline:** the #080 graybox. Record and checks: [m8_b1/ACCEPTANCE_081](m8_b1/ACCEPTANCE_081.md).
- **Open, none settled by the acceptance:** 17 items with their phases in [ROADMAP](ROADMAP.md) "Open after M8-B1". For B2: lift rail defect, TEST ladder and catch blocks, door rules, seal conditions, entrance, light count.
- **Read first:** the handoff, then [M8_DESIGN](M8_DESIGN.md) (working design; it wins over the plan).
- **Frozen records:** [M8_STRATEGIC_PLAN_077B](M8_STRATEGIC_PLAN_077B.md), [M8_STRATEGIC_HANDOFF_077A](M8_STRATEGIC_HANDOFF_077A.md), [m8_b1/PLAN_080](m8_b1/PLAN_080.md), [m8_b1/ACCEPTANCE_081](m8_b1/ACCEPTANCE_081.md).
- **Not authorised:** starting B2, further saves and commits (ask separately), push, publish, upload, cloud save, narrative canon.

## State
- **M8 working place:** `UNSEALED_M8_WORKING.rbxl`, 477,694 B, `8a92ce14e4ce6a3f3a7acac496f1b9e24f9dbc737f4bf809a8bdea1543d71ef5`. Same bytes as the read-only `UNSEALED_M8_B1_GRAYBOX080_APPROVED.rbxl`. 65 scripts `2730:11768ad2` (= repo) plus the graybox's `TestNamesKey`.
- **Stale window warning:** a Studio window opened before the #081 save still holds #079 under the same file name. Close it **without saving**; saving it would overwrite #080 (recover from the APPROVED copy).
- **#079 layout:** read-only `UNSEALED_M8_B1_GRAYBOX080_BEFORE.rbxl`. Start of M8: read-only `UNSEALED_M8_BEFORE.rbxl`. Finished-art reference: read-only `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`. History: [places/README](../places/README.md).
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** the newest is `D:/UNSEALED_Backups/2026-12-23_077_M8A_CLOSEOUT`. **M8-B1 is not backed up on a second drive yet.**
- **Tests:** 156 of 156 specs passed on a copy of the saved place (#081, simulated). No code changed in M8 so far.
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
