# M8-C1a Step 1: results

What was checked, how, and what was not. Criteria: [acceptance notes](ACCEPTANCE_NOTES_088B.md). Newest state: 2026-12-25, checkpoints C1a.0 to C1a.5.

**Evidence:** *simulated* unless a line says otherwise: one real client in solo Studio Play, driven by `tests/MournerRun.luau` through Studio hooks. Judged by a person: only the first version of Between the Coats (owner, #089, below).

## C1a.0 and C1a.1: baseline, shared code
The Listener before and after the move of walking and strike code: [LISTENER_BASELINE_088](LISTENER_BASELINE_088.md). All scenarios equal within their spread.

## C1a.2: she walks
| Check | Result |
|---|---|
| Every place and closet front above ground, cellar and upstairs included | 38 of 38 reached, none unreachable |
| Front door, out and back in on her errands | Shut behind her both times. 850 frames: sight, bodies and strikes always gave the same answer, and only "Shut" blocks |
| Front door by a player (real keys) | Opens. With somebody in the opening it stays open and says "SOMETHING IS IN THE WAY" |
| Safe rooms: standing in view, six studs from her, 8 s | Gatehouse and culvert: no hunt |
| She falls out of the world | Back at the front step after 22 studs; before the fix the engine deleted her for the rest of the run |
| Switched off, in Edit and in Play, against the approved B2 file side by side | 45 groups of `Workspace` and `Lighting` equal, part for part. Left over: two Studio hooks and one screen layer that shows nothing |
| 30 minutes unattended, first run (60 FPS) | Every errand visited, 40 door openings, longest stop 7 s, but **4 times put back at the front step** from one corner. Fixed since |
| 30 minutes unattended, final code | No failed path, never put back, no failed tick, longest stop 2 s, 17 door openings. **Studio ran in the background at 6 FPS for 28 of the 30 minutes;** at 60 FPS the final code has the corner test (4 of 4) and the short regression only. Repeat in C1a.7 |

## C1a.3: she sees, warns and strikes
| Check | Result |
|---|---|
| Caught in the open at 15 studs, standing still | Noticed after 0.7 s, hit after 5.6 s, confirmed. On the victim's screen: warning 4.9 s, windup 1.3 s before death |
| **Answers, with 150/180 ms delay, jitter and 0.5 % loss set in Studio** | Below. Every death: the full lead was on the victim's screen |
| Sight from her errands, real eyes, 9-stud grid | At the cabinet 1 of 38 spots indoors, at window 1 none; from the front step 8 of 94 yard spots (3 crouching); at the gate 1. Inside, the danger comes from her walking, not from her errands |
| Server cost per step | 0.081 ms mean, 1.3 ms most, over 30 minutes |

| Answer | In the open | In a closet |
|---|---|---|
| Normal | Hit, confirmed. Screen: warning 5.2 s, windup 1.3 s | Hit, confirmed. Warning 6.9 s, last chance 1.7 s |
| Never | Hit, **unconfirmed**. 5.8 s, 1.9 s | Hit, **unconfirmed**. 8.1 s, 2.0 s |
| 0.6 s late | Hit, confirmed. 6.2 s, 2.0 s | Hit, confirmed. 8.9 s, 2.7 s |
| 1.5 s late | Hit, **unconfirmed**. 6.9 s, 1.9 s | No strike in this run |
| 2.5 s late | Hit, **unconfirmed**. 6.7 s, 1.9 s | No strike in this run |

An unconfirmed death is never counted as a passed fairness test, even though the recorder shows the full lead. **Wrong answers on purpose, live:** with nothing asked, 10 of 10 made-up answers refused. During a real warning in the open and in a closet, 46 wrong ids sent: 45 refused, one happened to guess the next id and was taken as an answer. Both strikes stayed unconfirmed. Guessing gains nothing: a modified client can answer at once anyway.

## C1a.4: closets
| Check | Result |
|---|---|
| Hunted, out of sight, into a closet, still until she gives up | 7 of 7 closets survived. She came within 8 studs of the occupied one and never opened a door |
| She stands right in front of an occupied closet, player still | Found in 0 of 14 |
| The same, face at the slats | Found in 6 of 6 |
| Stepping out while she looks in | Every time the full windup first (1.2 s). A simple sprinting bot dodged the first strike in 5 of 6, and lived for 8 s in 4 of 6; standing still outside is death |
| Way to the nearest closet from 24 places | Median 16 studs, second nearest 45. Longest: garden 88, terrace 50 with no second one, yard 38 |

## C1a.4b: Between the Coats
| Check | Result |
|---|---|
| Real keys: slow, fast, lean, leave | All work. Camera, server body and what others see end at the same spot |
| With about 370 ms of delay | Camera at most 2 studs ahead of the server during a fast move, equal again once it stops |
| A bot that plays only by what its own screen shows, 370 ms delay, 0.3 s reaction | Lived 6 of 6, three in each size |
| Real wardrobe (3.4 inside) against the 6-wide one (5.4 inside), live | Watching her: 6 of 6 in both. Blind habits: 6 of 12 and 3 of 12 |
| Rules alone, hundreds of runs | Watching 100 %. Standing still or at one end about a third. Rhythms 23 % on average |

**Known limit:** changing ends every 3.5 to 4 s without looking lives about 70 %, because the first discovery is forgiven. It was 96 % while her pauses were always 1.1 s; they now vary from 0.6 to 2.6 s. Diagnosis, not a quota: not tuned further.

**Size:** the numbers show no reason to enlarge house wardrobes. How it feels is the owner's to judge.

**Fixed on the way:** near the shut front door without a path her code failed every tick and she would have stood there for the rest of the night; pressed against a corner no path could begin, so she was put back at the front step (4 times in the first 30 minutes); she ran past somebody standing still; she stopped too far from a closet and gave up; the view faced the back wall on entry; the movement keys did nothing inside a closet, because this Studio version keeps the control scripts elsewhere (the code now reads the body's own direction); a long hunt made each look into a closet longer without limit (now two extra looks at most).

## Owner's playtest of the first version (manual, #089, 2026-12-25)
In the owner's words, shortened only where marked:
- "Understanding the mechanic took some time. Left and right movement was initially confusing and needs to feel more intuitive."
- "The encounter somewhat felt like a left-right minigame, although reacting to what the Mourner was doing was enjoyable."
- "The wardrobe was slightly uncomfortable to navigate, but not excessively."
- "I could see the Mourner, but I did not discover much practical benefit from observing her."
- "Surviving was definitely satisfying."
- "When I died, I understood why: I peeked where she was looking and she saw me."
- "I believe the mechanic would add variety and excitement to a real expedition."
- "The wardrobe's presentation and the Mourner's final appearance will significantly influence the finished experience."

**Verdict:** keep as a creative direction, refine once, wardrobe sizes stay. **Not final acceptance.** **Very likely played with about 0.4 s of simulated delay:** the owner's Studio window still held the trial settings and "Bad Connection (3G)" afterwards. That alone makes left and right feel worse.

## The refinement (#089): what was wrong
| Finding | Evidence |
|---|---|
| **The caption was the minigame.** It named the side, early enough to walk out of her view | Rules alone: obeying the caption without ever looking lived 100 %, the same as watching her. In the 3.4 wardrobe even with 1.2 s of reaction |
| **She could not be watched from hiding.** The coats covered nearly everything | Screenshot from the player's eyes: a few slivers of light |
| **Keys changed their meaning with the view.** Turned about 50 degrees to follow her, D also pushed the face to the slats and W slid along the rail | From the old formula. Checked again with real keys on the new one |
| **The blind rhythm (about 60 to 70 %)** keeps time with her looks, and the first discovery is forgiven | About one discovery per run, of which the forgiven one is survived by moving on. The forgiveness is kept on purpose |

## The refinement: results
| Check | Before | Now |
|---|---|---|
| Watching her (rules alone, both sizes, 300 ms delay and 300 ms reaction) | 100 % | 100 %, by her head alone or by the strip alone, always slowly |
| Obeying the caption, never looking | 100 % | 16 % (3.4 wide), 0 % (5.4) |
| Standing still, or at one end | about 33 % | about 33 %: not touched |
| Blind rhythms, mean / best | 23 % / about 70 % | 12 to 14 % / 62 % (3.4) and 53 % (5.4) |
| Unseen and still, she looks round in front of all 14 closets | 0 found | 0 found |
| Face at the slats, unseen, in front of her | found | found, 3 of 3 |
| Live, one client: careful habit | 6 of 6 | 3 of 3 (3.4), 2 of 2 (5.4), 2 of 2 with 150/180 ms, jitter and loss |
| Live: standing still / pacing fast | | 2 of 3 / 0 of 2. All 3 of those deaths confirmed |
| Her visible body against the rule's eye while she looks in | not measured | 0.10 studs at most |
| Camera ahead of the server with that delay | 2 studs at most | 0.6 studs at most, slow movement only |

The best blind rhythm still lives about 60 %. It could only be pushed down by taking away the forgiven first discovery or by punishing calm, slow movement; both were ruled out.

## C1a.5: she notices
| Check | Result |
|---|---|
| Front door left open by a player, first time | Seen after 3.4 s, silent, shut by hand from inside, ground floor searched, chair pushed in and dining lamp out on the way |
| The same a second time | Shut in passing: she goes on humming, no search |
| Photograph taken, first time | She stands at the cabinet in silence, then searches |
| Dining room searched and empty | Chair pushed in, lamp put out at its switch, once a run each |
| Prevention: door shut again; photograph put back | Nothing happens, 2 of 2 |
| Reach of her hands | 1.9 to 5.0 studs (limit 6.5). Beyond it nothing changes |
| Carrier dies | The photograph lies on the floor at their last good ground |
| New expedition | Photograph, chair, lamp and her events are back at the start |
| Photograph with real keys | Taken and put back with E, both announced |
| Her off: B2 | No night objects, no hooks, lamps at their B2 brightness |
| Specs, final code | 289 of 289 |

**Fixed on the way:** after shutting the door she searched the porch, so she opened it again and left it open. After an event she now searches the rooms of the ground floor only.

## Not done
- **Refined coats:** not played by a person. Not run again for the refinement: late, wrong and missing answers inside a closet (that code is unchanged), touch and gamepad, a friend's light.
- **C1a.5 with two players:** two people reaching for the photograph, a disconnecting carrier, somebody hidden in the dining room watching her tidy up.
- A carried photograph cannot be laid down or handed over by choice, only put back; nobody sees who has it except in the notice line.
- **Two clients: not run.** The PC had 9.7 GB of memory left, the test needs about 12.6. So untested: a second player seeing an occupied closet from outside, the wrong closet, a change of target, a friend's light, leaving with a body behind.
- Phone, frame rate in the 26 baseline places, B2 and Listener regression with her on: C1a.7.
- **The night is still bright outside.** `Lighting` is unchanged, only the lamps are dimmer. It matters for the horror test: C1a.8 at the latest.
