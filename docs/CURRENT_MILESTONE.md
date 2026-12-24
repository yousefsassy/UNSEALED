# Current milestone

Active phase and open items only, so work survives context compaction (CLAUDE.md, Session workflow). Finished phase detail: [archive/M8_PHASE_LOG](archive/M8_PHASE_LOG.md), [archive/M7_PHASE_LOG](archive/M7_PHASE_LOG.md), [archive/M6_PHASE_LOG](archive/M6_PHASE_LOG.md), [DEVLOG](DEVLOG.md).

## Active: M8-B2, functional Chapter 1 progression (#083)
**Approved plan, owner decisions and stop conditions: [M8_B2_PLAN_083](M8_B2_PLAN_083.md).** It wins over [M8_B2_HANDOFF_081](M8_B2_HANDOFF_081.md). Design: [M8_DESIGN](M8_DESIGN.md).

| Checkpoint | Status |
|---|---|
| B2.0 Baseline and lift prototype | **Passed** (simulated + two real local clients) |
| B2.1 Chapter rules | **Passed** (simulated); saved and committed |
| B2.2 Death, returns, checkpoints, rejoin | **In progress**. Then report and handoff; new session |
| B2.3 Doors, circuits, stand-ins | Not started |
| B2.4 Evidence, lift, broadcast, gate | Not started. Then report and handoff; new session |
| B2.5 Flashlight, journal, zones | Not started |
| B2.6 Regression, two clients | Not started; final acceptance is the owner's |

- **Authorised (#083):** code, disposable prototypes, up to two Studio clients, one verified save and one local commit per passed checkpoint. **Not:** push, publish, upload, cloud save, three or more clients, C1 to C3 content.
- **Old formatting debt, not B2:** six files fail `stylua --check` only because their local copies have Windows line endings; the committed versions pass and Git shows no difference (`FlashlightController`, `ListenerAudioController`, `MovementAudioController`, `CriticalCues`, `Config/ListenerAudio`, `CriticalCues.spec`). Left alone.
- **Open items from B1:** all kept in [ROADMAP](ROADMAP.md) "Open after M8-B1".

### B2.0 results (passed)
- **Baseline:** 156 of 156 specs, `selene` clean, checkpoint hashes as documented.
- **Lift prototype:** works. Method, numbers and rules for B2.4: [M8_B2_PLAN_083](M8_B2_PLAN_083.md) §4.5 "Prototype result". Scripts and pictures: [m8_b2/lift_prototype](m8_b2/lift_prototype/). The throwaway place is deleted.

### B2.1 results (passed, simulated only)
- **Built:** `Config/Chapter` (facts, doors, circuits, escape states, checkpoints), `Chapter` (pure rules), `ChapterService` (only writer, one replicated snapshot), `Config/Listener.Enabled = false`.
- **Specs:** 175 of 175, 19 of them new, 2.4 s. The search covers about 110,000 states (alone from the road; two players from the landing; all three escape states; death, dropped case and circuit switches anywhere): **none without a way out**. A deliberately broken chapter is detected.
- **Live service, solo:** refusals, double completion, three escape states, four clean resets, Listener off, on and off again.
- **Limits:** the search runs on a paper map. The place is checked by comparing every door part with the table; walking it comes with B2.3 and B2.4.
- **Moved to B2.2:** `places/recovery/M8_B2_Patch.luau`; it would have been empty here.

## State
- **Start of B2:** read-only `UNSEALED_M8_B2_BEFORE.rbxl`, `8a92ce14…`.
- **M8 working place:** `UNSEALED_M8_WORKING.rbxl`, 487,173 B, `27886f81f346f7b3a1549456ad503540e53c6ed07840ec3170e3ec8e3e6a5692` (B2.1). 69 scripts `2886:2040be09` (= repo) plus the graybox's `TestNamesKey`; otherwise the instances of `UNSEALED_M8_B1_GRAYBOX080_APPROVED.rbxl` (`8a92ce14…`).
- **Stale window warning:** a Studio window opened before the #081 save still holds #079 under the same file name. Close it **without saving**; saving it would overwrite #080 (recover from the APPROVED copy).
- **#079 layout:** read-only `UNSEALED_M8_B1_GRAYBOX080_BEFORE.rbxl`. Start of M8: read-only `UNSEALED_M8_BEFORE.rbxl`. Finished-art reference: read-only `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`. History: [places/README](../places/README.md).
- **Git:** `main`, local commits only since #075B. Not pushed.
- **Backups (D:):** the newest is `D:/UNSEALED_Backups/2026-12-24_081_M8B1_CLOSEOUT` (Git bundle at `3f1cb6b`, all 50 place files, key documents, `SHA256SUMS.txt`; verified). Older ones are in the same folder.
- **Tests:** 175 of 175 specs passed (B2.1, simulated).
- **M7:** suspended, not completed. Obligations: [ROADMAP](ROADMAP.md) "M7 obligations: suspended, not done".

## Standing notes
- **Uploads done, never repeat:** IDs in [assets/README](../assets/README.md) and `assets/blender/kit/upload_inventory_*.json`.
- **Test practice:** Studio throttles an unfocused window to 5 FPS (discard timings unless the frame mean is about 16.7 ms); playtest clients lock the mouse; two clients cost about 7.4 GB of memory and this PC has no pagefile.
- **Stale lock files:** `UNSEALED_M6_REPAIR_WORKING.rbxl.lock` and `UNSEALED_M7_WORKING.rbxl.lock` (dead PIDs).
- **#HC03:** `.claude/settings.local.json` denies Claude Docs, claude-artifacts and claude-in-chrome for this project only (rollback: delete the `deny` array; backup `~/.claude/backups/unsealed-settings.local.json.hc03`).
