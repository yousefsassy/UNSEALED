# The Listener before and after the shared extraction (C1a.1)

**What changed:** path computing, waypoint following (`src/server/Walker.luau`) and strike geometry (`src/server/Strike.luau`) moved out of `ListenerService`, so that the Mourner can use the same code. His brain, values and states were not edited.
**Result: accepted, no revert.** Date: 2026-12-24.

**How:** `tests/ListenerBaseline.luau`, seeded scenarios with one player in Studio Play. All of it is **simulated** (hooks and moved bodies). The Studio window was unfocused, 5 to 8 FPS, so walking times are not real playing times; they only compare with each other.

| Check | Result |
|---|---|
| Recorded with the original code: seeds 11, 11, 23 | Order of events stable |
| Same scenarios with the extracted code | States, targets, warnings, cues and strike results (hit, out of arc, blocked, out of range) identical |
| One time outside the recorded spread | Seed 23, one patrol leg 33.2 s against 38.5 to 44.8 s, and another search goal in `safeRoom`. Cause: 8 FPS in that run instead of 5 to 6 |
| Repeats at 5 FPS, extracted code (23 three times, 11 once) | 44.8, 44.8, 44.8, 44.6 s |
| Original code again, seed 23, 5 FPS | 45.0 s, and the same `safeRoom` events and goal as the extracted code |
| Old against moved functions on the same inputs (Edit mode) | 0 differences in 20,000 strikes, 3,000 sight rays, 60 paths (53 reached, 7 unreachable) |
| All specs | 275 of 275 (219 before this phase, 56 new) |

**Not tested:** the scenarios `retarget` and `leaves` need two clients. They run in C1a.7 with the B2 regression.
