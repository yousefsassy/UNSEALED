# UNSEALED — Roadmap

Each milestone is done in one fresh session. Status values: Not started / In progress / Done / Blocked.

**Platform priority (owner, 2026-12-07):** the vertical slice (M0–M7) targets desktop. Mobile testing and optimization move to the MVP and do not block M1–M7. Existing mobile controls are kept. Multiplayer, security and desktop performance testing stay mandatory.

**Multiplayer testing (owner, 2026-12-07):** during slice development the default multiplayer check is a 2-player local Studio test with reduced graphics quality, while CPU, RAM and GPU memory are monitored. A full 4-player test is still required before the vertical slice is release-ready; it runs only in a stable test environment and with the owner's explicit approval. Expeditions stay 1–4 players: this changes how we test, not what we build.

| # | Milestone | Scope | Status |
|---|---|---|---|
| M0 | Foundation | Toolchain, Rojo sync, docs, bootstraps, first-person camera, place checkpoints | **Done** on 2026-12-07: all 13 criteria passed (DEVLOG). The initial commit waits for the owner's approval. |
| M1 | Player and interaction | Crouch/walk/sprint noise tiers (no stamina), replicated flashlight, validated remote pattern, ProximityPrompt→UI pattern, graybox test room | **Done** on 2026-12-07: all blocking criteria passed, 2-player check passed (owner), mobile sprint toggle Deferred to MVP (DEVLOG). |
| M2 | Graybox facility | About 5 handcrafted rooms (corridor, power room, vault chamber, freight elevator) and the lighting/atmosphere baseline from VISUAL_DIRECTION | **Done** on 2026-12-07: built and verified; west-door jamb snag fixed; 2-player regression passed; canonical checkpoint `UNSEALED_M2_AFTER_FIXED.rbxl`. 4-player test **Deferred to M7** (hardware limitations). Owner's visual review **pending** (DEVLOG). |
| M3 | Electrical restoration task | Server-validated wire-routing puzzle and breaker; authorizes the vault | **Done** on 2026-12-08: all 3 criteria passed (solo and 2-player); owner approved. Canonical checkpoint `UNSEALED_M3_AFTER.rbxl`. Truly simultaneous breaker activation is Untested. 4-player test Deferred to M7; mobile Deferred to MVP. Puzzle completion time (30–60 s) is a playtest target, not yet measured with new players (DEVLOG). |
| M4 | Vault and artifact roll | Vault state machine, cinematic opening, loot roll and specs, reveal, pickup | **Done** on 2026-12-08: all 4 criteria passed (solo and 2-player); owner approved, including the 5 custom artifact models. Canonical checkpoint `UNSEALED_M4_AFTER.rbxl`. Artifact effects are not implemented. Late-client sync **Untested**, deferred to M7; 4-player Deferred to M7; mobile Deferred to MVP (DEVLOG). |
| M5 | The Listener | NoiseService, Listener states (Dormant, Listening, Investigating, Hunting, Lost), warning cues, counterplay | Not started |
| M6 | Extraction and round loop | Freight-elevator extraction, results screen, spectate-on-death, round reset. **Vertical slice complete.** | Not started |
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
- The Listener reacts to sprinting and machinery, but not to crouching or standing still.
- A warning cue plays at least 3 s before any hunt.
- It loses its target within the configured time.
- No death happens without a warning first.

### M6
- The full loop works solo and with 2 players: spawn → task → vault → artifact → extraction → results → reset.
- A run takes about 5–8 min.
- 3 rounds in a row run without errors.
