# M8-B2 acceptance and closeout (#087, frozen record, 2026-12-24)

**M8-B2 is technically accepted and closed.** The owner finished the Chapter 1 expedition by hand and accepted B2 as a technical foundation, on condition that this final regression passed. **It is not creative acceptance of the current Chapter 1 experience.** What the feedback asks of the next phases: [ROADMAP](../ROADMAP.md) "Creative quality requirements".

## Files
| File | State | Size | SHA-256 |
|---|---|---|---|
| `places/UNSEALED_M8_B2_APPROVED.rbxl` | Read-only, approved | 533,088 B | `b060412acec4682d56f07beb3eb2ad5af5d54b177476924109693ed711599d96` |
| `places/UNSEALED_M8_B2_CANDIDATE.rbxl` | Read-only, kept | 533,088 B | same |
| `places/UNSEALED_M8_WORKING.rbxl` | Same bytes, start of C1a | 533,088 B | same |

## The owner's playtest feedback (manual, one human run of the B2 candidate)
- The owner completed the expedition.
- Without the explanatory notices, they struggled to understand how to progress. The **station map bearing** and the **Listening Room clearance** were the confusing places.
- Gameplay depends too much on collecting items, carrying them, activating prompts and unlocking the next area.
- It feels lifeless. Meaningful investigation, deduction, anticipation and environmental events are missing.
- The owner knows that B2 has temporary puzzles, inactive threats and grey rooms, likes the foundation and wants to move forward. **The current gameplay must not become the final design.**
- Adding monsters, atmosphere and final art to the current interaction loop would not be enough.

These are creative requirements and risks for the coming phases, not reasons to rebuild B2. **Not reported, so not recorded:** completion time, escape state, number of players, anything about multiplayer.

## Final regression (2026-12-24)
Run on a byte copy of the candidate in a second Studio, never more than two clients, so neither the candidate nor the working file was opened by the test. The request names an outstanding "#085A" regression. No document of that number exists in the repository, so the scope was taken from the #087 request itself.

**Evidence words.** *Driver:* `tests/ClientRun.luau` steers one real client and holds the real prompts by script (`InputHoldBegin`); wiring and terminal go through the same requests as their buttons. *Direct input:* key presses and mouse clicks sent to the game window. *Hook:* a Studio-only server command. None of these is a human.

| Check | Evidence | Result |
|---|---|---|
| Candidate and working place are identical; 101 scripts equal the repo (`4130:a2e450cd`) plus the graybox's `TestNamesKey` | Read from the files | **Passed** |
| Every older checkpoint | 47 hashes equal the list of 2026-12-23; the M8-B1 and B2_BEFORE files equal [places/README](../../places/README.md) | **Passed** |
| Specs | Simulated | **Passed**, 219 of 219 |
| `selene` / `stylua --check` | Direct | 0 errors, 0 warnings / the six known line-ending files only |
| Doors and places against the rules: 13 states, 12 doors and 171 pairs of places each | Hooks, navigation mesh | **Passed**, 0 differences |
| **Road to gate, Blackout** | Driver, nothing skipped, one real client | **Passed**, 293.9 s, the right objective at every step |
| **Road to gate, Lockdown** | Same | **Passed**, 299.5 s |
| **Road to gate, Venting** | Same | **Passed**, 301.7 s |
| Resets: after three successes and one failure (natural), three in a row, one during a ride | Driver and hooks | **Passed:** no facts, full reserve, lift up, case in the vault, no gear left over |
| Refused too early: his call, duet, seal, vault, lift up, gate without the evidence, dead lift in Venting | Driver, real prompts | **Passed**, each with its reason. Before the seal is released the lift's prompt is off |
| Death and return, real 10 s wait: road, gatehouse, landing, archive, headworks, stair house | Death by hook, one real client | **Passed:** right pad, one charge each, facts and light kept |
| Reserve empty | Same | **Passed:** the fourth death ends the expedition as Failed |
| Evidence: carrier dies below, dies above, dies during the broadcast; case taken back each time and carried out | Same, then driver | **Passed:** fact and escape state kept, broadcast finishes, success with three returns used |
| Gate: stepping back cancels the countdown | Driver | **Passed** |
| Ride: death on the way down | Hooks | **Passed:** nobody stranded, next ride works |
| The Listener within 40 studs of the checkpoint | Hooks, Listener held in place | **Passed:** the return uses the landing instead of the archive |
| Evidence on every floor | Hooks, one real body | **Passed**, 39 of 39 |
| Failed return body (the rule changed last) | Injected failure, one real client | **Passed:** Dead and owed, not Failed; the next return is free |
| Failed first body, alone | Injected failure | **Passed:** the expedition starts over, as documented |
| Flashlight, battery key, journal key, terminal opened, circuit switched, third circuit refused, closed | **Direct input** | **Passed** |
| **The exact case the last change was made for:** a first body fails in a group, the second try works, the same player dies later and the return's body fails too | **Two real local clients**, injected failures, deaths by hook, real delays | **Passed:** second try after 5.6 s, free; after 40.6 s Dead and owed, *not* Failed; the next return after 41 s is free. One charge in total |
| First body fails twice in a group | Same | **Passed:** Failed, waits; the teammate plays on |
| Wipe of two | Two real local clients, delay shortened to 3 s by hook | **Passed:** one charge brings both back |
| Carrier dies, the teammate takes the case, the first returns | Two real local clients, hooks | **Passed** |
| Three resets in a row with two players | Same | **Passed** |

The only warnings in the console were the injected load failures and the refused third circuit.

**Not rerun, unchanged since B2.6:** the Listener's hunts, two players through the whole chapter, two players on the lift and at the gate, phone simulator, frame rate, snowbank, place patch rebuild ([M8_PHASE_LOG](../archive/M8_PHASE_LOG.md)).

**Not validated by anything so far:** four players, real network conditions, physical phones, the same user really rejoining, horror and fairness, and anybody who does not know the chapter.

## The owner's words
> I accept B2 in principle as a technical foundation, conditional on the final regression checks passing. This is not creative acceptance of the current Chapter 1 experience.

> I completed the expedition. Without the explanatory notices, I struggled to understand how to progress. In particular, the station map bearing and Listening Room clearance were confusing. The current gameplay feels excessively dependent on collecting items, transporting them, activating interactions and unlocking the next area. The experience feels lifeless and lacks meaningful investigation, deduction, anticipation and environmental events. I understand that B2 contains temporary puzzles, inactive threats and graybox environments. I like the overall foundation and want to move forward, but the current gameplay must not become the final design. Simply adding monsters, atmosphere and final artwork to the current interaction loop would not satisfy my expectations.
