# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md) (M7), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Active: M8, Chapter 1 playable foundation
**M8-A (documentation and #076 closeout) closed on 2026-12-23. Next unfinished task: M8-B1, which waits for the owner's go-ahead.**

- **Read first:** [M8_DESIGN](M8_DESIGN.md) (working design; it wins over the plan), then [ROADMAP](ROADMAP.md) "M8" (phases, criteria, graybox checks) and the M8 row in [SKILLS](SKILLS.md).
- **Frozen records:** [M8_STRATEGIC_PLAN_077B](M8_STRATEGIC_PLAN_077B.md) (approved plan, owner answers, revision 1) and [M8_STRATEGIC_HANDOFF_077A](M8_STRATEGIC_HANDOFF_077A.md) (audit, reuse map, owner's direction and brief).
- **M8-B1 brief:** coarse, disposable blockout of the whole chapter in `UNSEALED_M8_WORKING.rbxl`: six surface places, the Records Archive, the Listening Gallery, the shortcuts and both exits. Navigation checks for players and monsters. No new art, gameplay code or uploads. **Gate:** the owner walks it end to end.
- **Not authorised:** M8-B1 and later, push, publish, upload, cloud save, narrative canon.
- **Do not repeat** the #077 audit.

## State
- **Places:** `UNSEALED_M8_WORKING.rbxl`, read-only `UNSEALED_M8_BEFORE.rbxl`, `UNSEALED_M7_WORKING.rbxl` and the canonical read-only `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl` share the same bytes: 455,387 B, `b9db07a2e6f58532567b83a91ddcf07ac37ef830f7738525cf8b08099dccf2f4`, 65 scripts `2730:11768ad2` (= repo). History: [places/README](../places/README.md).
- **Git:** `main`; the #075B, #076 and M8-A commits are local. Not pushed.
- **Backups (D:):** `D:/UNSEALED_Backups/2026-12-23_076_CLOSEOUT` (verified) and `2026-12-23_077_M8A_CLOSEOUT` (made right after the M8-A commit; check it with its `SHA256SUMS.txt`). Older ones are in the same folder.
- **Tests in M8-A:** specs and playtests Untested, because no code changed.
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done"; last state: [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md), final section.

## Standing notes
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
