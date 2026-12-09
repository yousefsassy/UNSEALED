# UNSEALED — Roadmap

One milestone at a time, in focused fresh sessions (one per substantial phase; see CLAUDE.md). Status values: Not started / In progress / Done / Blocked.

**Platform priority (owner, 2026-12-07):** the vertical slice (M0–M7) targets desktop. Mobile testing and optimization move to the MVP and do not block M1–M7. Existing mobile controls are kept. Multiplayer, security and desktop performance testing stay mandatory.

**Multiplayer testing (owner, 2026-12-07):** during slice development the default multiplayer check is a 2-player local Studio test with reduced graphics quality, while CPU, RAM and GPU memory are monitored. A full 4-player test is still required before the vertical slice is release-ready; it runs only in a stable test environment and with the owner's explicit approval. Expeditions stay 1–4 players: this changes how we test, not what we build.

| # | Milestone | Scope | Status |
|---|---|---|---|
| M0 | Foundation | Toolchain, Rojo sync, docs, bootstraps, first-person camera, place checkpoints | **Done** on 2026-12-07: all 13 criteria passed (DEVLOG). The initial commit waits for the owner's approval. |
| M1 | Player and interaction | Crouch/walk/sprint noise tiers (no stamina), replicated flashlight, validated remote pattern, ProximityPrompt→UI pattern, graybox test room | **Done** on 2026-12-07: all blocking criteria passed, 2-player check passed (owner), mobile sprint toggle Deferred to MVP (DEVLOG). |
| M2 | Graybox facility | About 5 handcrafted rooms (corridor, power room, vault chamber, freight elevator) and the lighting/atmosphere baseline from VISUAL_DIRECTION | **Done** on 2026-12-07: built and verified; west-door jamb snag fixed; 2-player regression passed; canonical checkpoint `UNSEALED_M2_AFTER_FIXED.rbxl`. 4-player test **Deferred to M7** (hardware limitations). Owner's visual review **pending** (DEVLOG). |
| M3 | Electrical restoration task | Server-validated wire-routing puzzle and breaker; authorizes the vault | **Done** on 2026-12-08: all 3 criteria passed (solo and 2-player); owner approved. Canonical checkpoint `UNSEALED_M3_AFTER.rbxl`. Truly simultaneous breaker activation is Untested. 4-player test Deferred to M7; mobile Deferred to MVP. Puzzle completion time (30–60 s) is a playtest target, not yet measured with new players (DEVLOG). |
| M4 | Vault and artifact roll | Vault state machine, cinematic opening, loot roll and specs, reveal, pickup | **Done** on 2026-12-08: all 4 criteria passed (solo and 2-player); owner approved, including the 5 custom artifact models. Canonical checkpoint `UNSEALED_M4_AFTER.rbxl`. Artifact effects are not implemented. Late-client sync **Untested**, deferred to M7; 4-player Deferred to M7; mobile Deferred to MVP (DEVLOG). |
| M5 | The Listener | NoiseService, Listener states (Dormant, Listening, Investigating, Hunting, Lost), warning cues, counterplay | **Done** on 2026-12-09: all 4 criteria satisfied (solo and 2-client; qualifications in the M5 acceptance list below); owner accepted the visual and general gameplay quality and passed the 5-point manual listening check. Canonical checkpoint `UNSEALED_M5_AFTER.rbxl`. Breaker and vault machinery audio deferred to M7. DEVLOG M5 entry. |
| M6 | Extraction and round loop | Freight-elevator extraction, results screen, spectate-on-death, round reset. **Vertical slice complete.** | **Next** (planning not started) |
| M7 | Slice polish and review | Audio/lighting pass, desktop performance, solo and 2-player playtests, full 4-player test (stable test environment; includes the deferred M2–M4 checks), late-join vault sync (M4), the visual backlog below, go/no-go | Not started |
| M8+ | MVP track | Mobile testing and optimization (deferred from the slice), generator, instability, 2 more tasks, 2 more entities, 6 artifacts, 3 vault types, Director v1, downed/rescue, Remote Operator, DataService, HQ and teleport, intro | Not started |

**Reviews still pending:** the owner's/reviewer's visual reviews of M2 and M3.

## M7 visual polish backlog (from M4; not implemented)
- The containment chamber is excessively dark.
- Excessive red lighting washes out artifact materials.
- Improve the pedestal's geometry and material quality.
- Improve the visibility of dropped artifacts.
- Reduce excessive Mirror Heart reflections.
- Improve the readability of its red seams.
- Improve the readability of the First Seal carving.
- Revisit the artifact revelation lighting.

## Acceptance criteria

### M0
1. Tools are installed and their versions recorded.
2. A verified local backup of the original place exists.
3. Rojo is connected to place `123215732655467`.
4. The managed containers and bootstraps appear in Studio.
5. A controlled source edit syncs into Studio.
6. Studio-owned objects survive the sync.
7. Both bootstraps run in a playtest.
8. The camera is locked to first person.
9. There are no project runtime errors.
10. `selene` and `stylua --check` pass.
11. The docs exist.
12. A verified post-M0 place checkpoint exists.
13. The DEVLOG and ROADMAP reflect the real results.

### M1
- Crouch, walk and sprint speeds come from config.
- The server derives the noise tier itself and ignores client claims.
- Teammates can see each player's flashlight.
- A prompt opens a UI.
- The server rejects requests that are out of range or spammed. This is shown with a client-side exploit attempt through `execute_luau` on the Client.
- ~~The UI holds up in the mobile device simulator.~~ Deferred to the MVP (platform priority). Layout was checked in M1 anyway; the touch sprint toggle is untested.

### M2
- Every room can be walked from spawn to the vault and the elevator (`character_navigation`).
- Screenshots match the VISUAL_DIRECTION lighting recipe.
- `rbx-scene-analysis` reports the place within budget.

### M3
- Solving the puzzle sets the vault to `Authorized`.
- A wrong solution sent through remotes is rejected.
- Two players can work the panel without desync (manual test).

### M4
- Over 100k rolls, the tier rates match the config within ±0.5%.
- The same seed always gives the same result.
- The opening sequence plays on every client.
- An artifact can be picked up only once, by a player in range.

### M5
- The Listener reacts to sprinting and machinery, but not to crouching or standing still. **Satisfied** (simulated noise plus real movement, solo; 2 clients).
- A warning cue plays at least 3 s before any hunt (and before the first attack on a retargeted player). **Satisfied:** 3.00 s logical lead measured live; the owner confirmed by ear that the warning is clearly audible. Qualification: the 3 s is server time; the client-perceived lead is shorter by network latency (+0.25 s latency: 0.53 s of the 0.8 s windup left; +1.0 s: Telegraphs expired, Warning still played). Tested on a local connection only; high-latency fairness is M7.
- It loses its target within the configured time. **Satisfied** (HuntEvidenceTimeout 6 s, LostSearch 12 s; solo and 2 clients).
- No death happens without a warning first. **Satisfied for the deaths observed** in tested scenarios (solo, 2 clients, retarget, respawn, safe zone). Not proven for 3–4 players, late join or high latency (M7).

### M6
- The full loop works solo and with 2 players: spawn → task → vault → artifact → extraction → results → reset.
- A run takes about 5–8 min.
- 3 rounds in a row run without errors.

## M7 backlog from M5 (not implemented; owner approved deferral 2026-12-09)
- Realistic breaker and vault machinery sounds from real, owner-picked, licensed recordings (the synthesised WAVs were rejected).
- Broader facility environmental soundscape.
- High-latency audio fairness (measured: at 1.0 s of added latency both Telegraphs were discarded as expired; no client acknowledgement, by design).
- Accessible alternatives to essential audio cues (caption and visual twin for Warning, Retarget, Telegraph).
- Unexplained intermittent hunt-start failure (1 in the first full run; 0 in about 14 later starts; not reproduced, not fixed).
- Minor visual clipping (Listener arms against walls in a few spots) and animation polish.
- Facility lighting and creature visibility (the unpowered tunnel is near-invisible).
- Four-player and late-join testing.
- Real engine streaming verification of the Listener (stream-out was only simulated by removing the model on one client).
- Audio restoration during an active windup (a restore mid-windup restarts the bystander windup sound).
- Runtime animation verification of the reconstructed rig (`M5_ListenerRig_Patch.luau` step 5: clips on the rebuilt rig were not played).
- Full sequential replay of the M2 to M5 recovery patches from a clean checkpoint (only `M5_NavVolume_Patch` and `M5_ListenerRig_Patch` were run, on a copy of M4_AFTER).
- Stale boot warning `ContentId 203785492 ... Asset type does not match` (present since M0; not project-related as far as checked).

## MVP backlog from M5
- Mobile testing and optimization (the slice targets desktop).

## Deployment prerequisite (before any publish; owner action)
- Grant the published experience access to the private audio assets (18 Listener WAVs, owner account) and verify the permissions of every other private asset: 15 Listener meshes and the albedo image, 9 animations, M4 artifact meshes.
