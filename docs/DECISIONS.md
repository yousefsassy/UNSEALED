# UNSEALED — Decision register

A list of important architectural, creative and process decisions. Each entry points to the doc that holds the detail, and the detail stays there.

**Convention**
- One line per decision, newest first: `- **YYYY-MM-DD — Title** (milestone, Status). The decision in one sentence. Source: link.`
- Status: **Approved** (by the owner), **Proposed** (by an agent, waiting for the owner) or **Superseded** (by the newer entry it names). Only owner-approved decisions bind. Agent proposals stay Proposed until the owner approves them.
- Add an entry when the owner approves a choice that future sessions must respect: scope, architecture, dependencies, creative direction, testing policy or permissions. Routine implementation details stay in ARCHITECTURE or the DEVLOG.
- If the detail is in no doc yet, write it into the owning doc first ([INDEX](INDEX.md), "Where to find it"), then add the line here.

## Register
- **2026-12-09 — Local `.rbxl` development from M6** (M6, Approved). Work in local WORKING copies (PlaceId 0) with BEFORE/WORKING/AFTER checkpoints, continuing M5. The published dev place is outdated and is never the working environment. No publishing or cloud-saving. Source: [CLAUDE.md](../CLAUDE.md), [places/README](../places/README.md).
- **2026-12-09 — Knowledge infrastructure** (between M5 and M6, Approved in #039B). The docs stay in this repo, with `docs/INDEX.md` as the hub. The fwjelaa vault stays outside the repo. `.obsidian/` stays untracked, with no community plugins. Source: [INDEX](INDEX.md), [EXTERNAL_REFERENCES](EXTERNAL_REFERENCES.md).
- **2026-12-09 — Canonical checkpoint** (M5, Approved). `places/UNSEALED_M5_AFTER.rbxl` is the base for all further work. M6 copies it to `UNSEALED_M6_BEFORE.rbxl` (read-only) and `UNSEALED_M6_WORKING.rbxl`. Never save over any checkpoint. Source: [places/README](../places/README.md).
- **2026-12-09 — M5 limitations deferred** (M5, Approved). The open M5 items move to the M7 and MVP backlogs. Source: [ROADMAP](ROADMAP.md) "M7 backlog from M5".
- **2026-12-09 — Machinery audio** (M5, Approved). The synthesised breaker and vault sounds were rejected. Real, owner-picked, licensed recordings come in M7. Source: [assets/audio/README](../assets/audio/README.md) "Machinery sounds".
- **2026-12-09 — Asset upload route** (M5 #034, Approved). The owner's account uploads through Studio's UI (3D Importer, Save to Roblox). Assets are private, with no Open Cloud and no publishing to enable it. Each upload needs the owner's authorisation. Source: [assets/README](../assets/README.md) "Roblox import and asset registry".
- **2026-12-09 — Listener cues have no client acknowledgement** (M5, Approved). High-latency fairness is an M7 item. Source: [ARCHITECTURE](ARCHITECTURE.md) §3 "Listener audio".
- **2026-12-07 — Multiplayer testing** (all slice milestones, Approved). The default check is a 2-player local Studio test. 3–4 clients only with explicit approval. A full 4-player test is required before the slice is release-ready. Source: [ROADMAP](ROADMAP.md), [CLAUDE.md](../CLAUDE.md).
- **2026-12-07 — Platform priority** (M0–M7, Approved). The slice targets desktop. Mobile testing and optimization move to the MVP, and existing mobile controls are kept. Source: [ROADMAP](ROADMAP.md).
- **2026-12-07 — No third-party modules vendored** (M1, Approved). fwjelaa `Net`/`RateLimit` were not adopted, and local `RateLimit` and `Remote` are used instead. fwjelaa modules remain candidates only. Source: [ARCHITECTURE](ARCHITECTURE.md) §5, [SKILLS](SKILLS.md) "Third-party module policy".
- **GDD — Slice death and stamina rules** (slice, Approved ✅ in GDD). Death means spectating until the round ends. Downed/rescue and Remote Operator are MVP. No sprint stamina: noise is the cost of sprinting. Source: [GDD](GDD.md) §11.
- **GDD — Earned randomness** (all, Approved). No paid rolls, rerolls or luck, and the server decides every roll. Source: [GDD](GDD.md) §1 "Pillars", [CLAUDE.md](../CLAUDE.md) rule 7.
