# Current milestone

Kept short and current during each milestone, so work survives context compaction (CLAUDE.md, Session workflow).
At the end of a milestone, reduce it to a summary that points to the DEVLOG entry.

**Sections while a milestone is active:**
- Approved plan
- Decisions
- Progress
- Outstanding tests
- Checkpoints in use

---

## Status: no active milestone (M3 closed 2026-12-08)

**M3 summary** (full record: `docs/DEVLOG.md` › 2026-12-08 M3)
- **Delivered:** a server-authoritative electrical task: junction box wire puzzle, operator lock, main breaker, vault `Authorized`.
- **Checks:** all 3 ROADMAP criteria passed in solo and 2-player tests. 28/28 specs. Static checks clean.
- **Canonical checkpoint:** `places/UNSEALED_M3_AFTER.rbxl` (read-only).
- **Still open:**
  - Truly simultaneous breaker activation: Untested.
  - 4-player test: Deferred to M7.
  - Mobile: Deferred to MVP.
  - New-player completion time (target 30–60 s): not measured.
  - ReadyGlow is subtle: revisit in the M7 lighting pass.
  - `places/recovery/M3_Electrical_Patch.luau`: linted, never executed.

**Next: M4 Vault and artifact roll** (not started; needs its own approved plan)
- Start from copies of `UNSEALED_M3_AFTER.rbxl`: `UNSEALED_M4_BEFORE.rbxl` (read-only) and `UNSEALED_M4_WORKING.rbxl`.
- **Integration points:**
  - `Workspace.Facility.Rooms.VaultChamber.Props.VaultDoor`, attribute `State`.
    - Values: `"Locked"` | `"Authorized"`. Server-written only.
    - `src/server/Services/TaskService.luau` writes `Locked` at Init and `Authorized` on the breaker.
  - M4's VaultService:
    - Listens to that attribute on the server.
    - Takes over writing the initial `Locked`.
    - Adds `Opening` and `Open`.
  - `Workspace.Facility.Rooms.PowerRoom.Props.JunctionBoxWall`, attribute `State`: `"Wiring"` | `"Ready"` | `"Powered"` (public, read-only).
