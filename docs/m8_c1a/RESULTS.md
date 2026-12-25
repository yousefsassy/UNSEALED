# M8-C1a Step 1: results

What was checked, how, and what was not. Criteria: [acceptance notes](ACCEPTANCE_NOTES_088B.md). Newest state: 2026-12-25, step 1 closed technically (#094). **No horror validation by people has passed.**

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

## C1a.6: chases, perches, reach (2026-12-25)
At 60 FPS in the real graybox; a series whose frame rate dropped was thrown away and repeated. Drivers: `tests/PursuitRun.luau`, `MournerRun.luau`; map of places she cannot reach: `safe_spots.luau`. All approved starting values are unchanged.

### Chases
A scripted runner steers a real body at sprint speed and starts with her 12 studs behind, the least lead anybody has. *Human-like* loses 0.3 s at every sharp corner and keeps going round without looking for her. *Perfect* loses no time anywhere and is better than any person. At most 45 s a run, all at 60 FPS. **The same run ends differently every time**, so the human-like one was repeated (61 runs, three to five for each way); the perfect column is one run each.

| Round what | Way once round | Human-like: caught | after | Perfect |
|---|---|---|---|---|
| Hall, parlour, passage | 70 | 5 of 5 | 2 to 19 s | still running |
| Hall, dining room, passage | 94 | 4 of 4 | 5 to 26 s | still running |
| Low wall in the yard | 56 | 4 of 4 | 4 to 42 s | still running |
| Truck | 62 | 4 of 4 | 8 to 27 s | caught after 9 s |
| Garden window and front door | 112 | 4 of 4 | 9 to 39 s | still running |
| **Up one staircase, down the other** | 136 | 4 of 5 | 10 to 42 s | still running |
| One machine | 46 | 4 of 5 | 8 to 29 s | caught after 16 s |
| Dining table | 42 | 3 of 4 | 14 to 29 s | caught after 41 s |
| Both doors of the generator workshop | 63 | 3 of 3 | 11 s | still running |
| Through both doors of the store shed | 99 | 2 of 4 | 8 and 35 s | still running |
| Both parlour windows | 82 | 2 of 5 | 10 and 32 s | still running |
| Two machines close together | 42 | 2 of 5 | 16 and 38 s | caught after 8 s |
| **Fuel tank** | 48 | **1 of 5** | 19 s; once shaken off after 20 s | shakes her off after 15 s |
| **Round the store shed** | 106 | **0 of 4** | seven rounds in 45 s; let run on: 17 rounds in two minutes, not caught, and once caught after 76 s | caught after 11 s |

- **What works as planned:** a corner alone saves nobody, she keeps her speed; breaking sight is worth something. Inside the house a runner without a plan dies within seconds.
- **Somebody who watches her** and keeps the thing between them (one run each, 45 s) was never caught round the fuel tank, one machine, two machines or the dining table, 9 to 12 rounds each. She sees them all the time and hardly gets to strike: no blow at the machines, one at the tank. Through both parlour windows she had this runner after 7 s.
- **Approved rule "a sprint never loops forever" (M8_DESIGN §6.5): not met yet.** Without a plan most people die going round, but the store shed and the fuel tank are safe more often than not, and with a look over the shoulder so are the machines and the table. By the plan's own measure (more than three rounds without risk, R5) these are exploits. Options below; furniture, openings and new behaviour are the owner's.
- **She waits and looks back** once a hunt after two rounds before her eyes (approved experiment). Against the runner who never looks ahead she was right 24 of 27 times; the plan calls more than about 70 % too good, but a person looks. Against the one who watches her she waited once in five runs, wrongly: she hardly loses sight of them. So the experiment helps against panic and not against skill.
- **Parlour windows** (data for Step 2, nothing decided): with both open they are the safest loop of the house, because she does not fit through and has to go round. With the garden window alone every run ended.
- **What she sees through them** (calculated): from the garden 37 of 68 spots in the parlour, from outside the yard window 56, from inside at the yard window 65 of 170 spots in the yard. Glass or an empty frame makes no difference to her eyes; boarded up, all three are 0, and her errand at the parlour window has no point.
- **Wind-up, moving against standing:** standing still, as the Listener does, never hit anybody in 45 s (16 of 16 blows out of range, in the hall and on the stairs). Moving stays. Steering harder during it (90 to 180 degrees a second instead of 45) did not help reliably.
- **Speed after losing sight:** resetting it at a corner changes little for a human runner, but makes the first corner free for a good one. Fading stays. A higher top speed (29 instead of 23) did not end the tight loops.
- **Trigger distance 7 or 5:** with 5 her first blow usually kills, with 7 it usually misses once and warns. 7 stays.

### At arm's length
| Trick | Before | Now |
|---|---|---|
| Running round her in the open without a mistake, 4.5 to 9 studs away, 45 s | From 4.5 studs outwards safe for good (40 s, 6 blows, all missed) | Caught in 8 of 10 runs, after 6 to 40 s; the other two lived with 8 and 3 blows out of range |
| Jumping at her with the key held | Up on her shoulders, out of her reach, and from there onto an upstairs window sill | Never higher than a jump from the ground (7.5); hit after 3.2 and 3.3 s |
| Front door shut in her face, late by 0.15 and 0.3 s, five tries | - | She is in after 0.9 to 7.0 s |
| In and out of the gatehouse for a minute | - | She is busy with it for 1 % of the time |
| Two flashlights in turn, 45 s, twice | - | Busy 56 and 63 %, hunting 2 to 4 s: a lure, at a price, as planned |
| Crouching 7 behind her for 10 s; 4 behind her | - | Not noticed; noticed |
| Client says it crouches and runs | Seen as crouching | Seen as running |

### Into a closet in the middle of a hunt
The runner turns and runs the shortest way into a closet, she is 12 or 20 studs behind (10 runs, 5 closets: parlour, kitchen, bedroom, store shed, hut). In 9 she had lost sight of them: she searched, opened nothing, they lived. In one (hut, 12 behind) she saw them go in, looked into that closet and found somebody standing still. Both as intended.

### Body and reach
- 5 wide and 9 tall is the largest body that still reaches every place. 5 × 10 loses seven rooms to low doors, 6 × 9 the hall, cellar, store, cabinet and dining room.
- Reach 5 up and 6 across. Seven up would add only the lowest perches.

### Raised places
**Corrected:** all earlier notes, B1's included, took 7.2 studs for the highest jump. Measured with the jump key held against a wall, the body steps up onto ledges of **10.5**. So today one player alone gets onto **every roof**: 85 groups of places where she can never strike (82 with reach 7). The snowbank, fence and outer walls were tested up to 22.8, which is what four stacked players really reach: still closed.

| What if | Groups of places left |
|---|---|
| As it is | 85 |
| Reach 7 instead of 5 | 82 |
| Jump height 2.5 (ledges under 6) | 18 |
| That and reach 7 | 15 |
| That, the low wall 5 studs shorter, winder 3 taller, fallen dish 4 lower | **6, none of them raised** |
| The same three edits with today's jump | 78 |

The six left are cracks: behind the relay racks and the winder (up to 1.5 wide), beside the hut ramp (4), at the stove (3), a bed corner, two spots on the upper floor. The large ground area in the raw list is the forecourt and the lane, which she never enters.
What she does today about somebody up there: warns once, stands below, looks for 8 s, goes, and leaves them alone until they come down. Playable comparison of five answers: [PLAYTEST_PERCHES](PLAYTEST_PERCHES.md).

### Fixed on the way
1. Somebody unseen in the gatehouse or culvert ended her hunt.
2. She gave up with "no way there" while running after somebody.
3. She walked into a standing player and ended inside them; her blows missed.
4. A client's word for its stance was believed.
5. A reset could lose against a door leaf or the chair still moving.
6. Looking at somebody in a safe place she noticed nobody else for 8 s.
7. Whoever climbed down beside their perch was still ignored within 6 studs (now 3).
8. **The front door left open and seen from the yard:** she stopped in the opening, was in her own way and stood there for the rest of the night. The C1a.5 test had only ever placed her inside.
9. **Somebody who slipped past her stood behind a frozen monster:** she stared at the last place she had seen them. Now she looks the way they were going.
10. One could stand on her. The first repair still came too late with a slow connection, and somebody hopping about inside her could not be hit from any side. Both closed; decided on the player's own screen.

### Options for the weak loops (owner's decision, not built)
| Option | Effect | Price |
|---|---|---|
| **Furniture and openings** (Step 2 geometry): table to the wall, the gap between the machines closed, one parlour window that does not open | Takes the loops away inside the buildings; the tank and the store shed stand free in the yard and stay | Three edits; the house stays believable |
| Wind-up 0.8 s instead of 1.2 | Circling at arm's length ends sooner; at 6 studs no difference measured | Less time to read the blow |
| Reach 9 instead of 6 | Catches wide circles, not tight ones | A longer arm than the body suggests |
| After two rounds in her sight she turns round and comes the other way | Uses only what she sees; meant for the tank, the shed and the machines. **Untested:** somebody who watches her can turn as well | New behaviour, needs your word |
| Leave it to the horror test | The log shows whether anybody does it | None |

## C1a.7: robustness and regression (2026-12-25)
On the final code of this session. **To be repeated after your decision on perches or geometry:** the chases, the 30 minutes, the two-client scenes. Everything else does not depend on it.

| Check | Result |
|---|---|
| Specs, lint | 305 of 305 in the build session and again in the saved file itself (`UNSEALED_M8_WORKING.rbxl`, same bytes as the checkpoint, scripts equal to the repo); `selene` and `stylua` clean |
| **B2 without her** (all her switches off) | Nothing of hers in the world, no remote of hers. 13 chapter states: 12 doors and 171 pairs of places each, 0 differences. Evidence set down on 39 floors, 0 failed. A scripted player walks the whole chapter by itself (Blackout), road to gate in 280 s: success, every step in order, no return used. **Again in the saved file, after the last changes to `Carry`, `EvidenceService` and `EquipmentService`:** 279 s, success, every step in order, no return used, no error; 60 FPS in every place, one single frame of 35.6 ms on the road, all others 20.3 ms at most |
| **The whole chapter with her in the house** | The same walk, she takes no notice of people: 280 s, every step within 0.3 s of the run without her, success. She goes about her evening, passes within 3 studs, shuts the front door they left open, is gone while everybody is below and for good once the evidence is taken. Then the surface part with her awake, a player who only runs: twelve steps in 120 s; she turned to them twice, hunted once, killed them; back at the road they went on, nothing lost |
| The Listener | His code, rules and values are unchanged since the accepted comparison. His eleven one-player reference scenarios (seed 11): the same events in the same order as recorded before C1a.1, times within 0.2 s. With two clients: change of target and a target who leaves (seeds 11 and 23) as his rules ask |
| Unseen into every closet above ground, hunted | 13 of 13 lived, she opened nothing. In the stairs closet she came within 3 studs |
| She looks round in front of every occupied closet | Still: found in 0 of 14. Face at the slats: found in 14 of 14 |
| Death, lost connection, new expedition, each in a hunt and in a closet | She is after nobody, no warning stays, the closet is empty and shut, the player is back and can move. What somebody carried in there, photograph or evidence case, lies in front of the door (13 closets and 3), where the others can take it |
| Everybody dead for good (four deaths in hunts) | Results, then a new expedition: door shut, photograph on the cabinet, she hunts again as usual |
| Twelve times into a closet, then killed there, killed outside or a new expedition | Old bodies do not pile up in the player's memory: only the last one is still held, as before C1a |
| New expedition while the front door or her hand is moving | Door shut 3 of 3, every part of the chair back in place |
| Late, missing answers of the victim's client | 0.6 and 1.5 s late, in the open and in a closet: the blow comes at least 4.7 s after the answer to the warning and 0.9 s after the answer to the last cue, confirmed. Missing: the blow comes later still and is logged as unconfirmed, both places. Wrong and repeated answers: refused (C1a.3) |
| What she notices in the house | Each as the first event of a run: door left open noticed after 3.4 s, photograph after 3.0 s, dining room searched and nobody there after 10.1 s; every hand within 5 studs of its thing. Door shut again or photograph put back: nothing. Left open three more times in one run: shut 3 of 3, she goes on with her evening |
| Safe rooms; the tricks under "At arm's length" again on the final code | Never hunted in the gatehouse or the culvert; the tricks as in that table |
| Surface and underground | Somebody below: she is not in the world, no sign, no cue. A spectator's screen goes by the camera: sign above ground, none below |
| Phone (iPhone 17 Pro in the device simulator) | In a closet everything can be read and pressed: LEAVE, help, state, captions, humming sign, RUN, DUCK, LIGHT, none on top of another |
| Gamepad (simulated input) | X hides and leaves. The stick could not be simulated here: a person must try it |
| She walks to every place and in front of every closet once | 38 of 38; caught at a corner four times, free again by herself each time |
| **30 minutes unattended, normal speed** (60 FPS) | 108 stops on her errands: cabinet and front step 14 each, gate and parlour window 12 each, hut 11, garden round 9 times. Front door opened 35 times. Never without a way, never put back, no failed step, no error or warning. Seven times she stood at a corner for up to 3 s (porch, front door) and went on by herself. Her step 0.10 ms on average, 1.47 ms at most; memory of the scripts 9.7 MB before, 9.4 MB after |

### Performance
This PC, Studio window in front, graphics level 21, one real client. The same scripted walk of the whole chapter without her and with her:

| | Without her | With her |
|---|---|---|
| Frames per second | 60 in every place | 60 in every place |
| Worst frame | 20.6 ms | 21.2 ms |
| Render CPU, mean per place | 2.3 to 2.9 ms | 2.5 to 2.9 ms |
| GPU, mean per place; worst | 2.7 to 3.8 ms; 8.1 ms | 2.6 to 4.0 ms; 9.5 ms |

Inside a closet, with her standing in front of it, the picture costs nothing extra: 60 FPS, GPU 3.8 ms on average, worst frame 19.5 ms.

Her own cost on the server: 0.09 ms a step on average while she is on the surface, 0.98 ms at most, ten steps a second. In a hunt 0.15 ms, 0.98 ms at most.

### Two clients (*real networked*)
One server and two clients on this PC at the lowest graphics quality. The first attempt in C1a.4 had failed for lack of memory. Now: nothing else of this project open but one Studio, 15.5 GB free before, never less than 8.2 GB with two clients (5.9 GB for half a minute, while one was being replaced); a guard would have ended only the test's own windows below 4 GB. Driver: `tests/PairRun.luau`. Every scene ran with no added delay, and with one player at 365 ms and the other at 187 ms (measured ping, with jitter and 0.5 % loss).

| Check | Result |
|---|---|
| One in the yard, one upstairs in the house | Only the one she turns to is warned. The other sees nothing personal, both read the same quiet sign |
| One closet, two people in the same moment | The first has it, the other is told and sees somebody in it, hides next door. She stands before both: nobody found |
| She saw A go in; A slips out, B in, both unseen | She stops before it, leaves it shut, searches the room. B stays hidden |
| A friend's light beside the closet she looks into | One look longer there, still after the same person |
| A on a tank as a decoy, B comes close | She turns to B within 1 s. B has a full warning of their own, A's warning is gone. When B's screen never answers, the blow comes 5.9 s after B's warning was sent, logged as unconfirmed; when it answers 1.5 s late, 4.9 s after that answer |
| A gets away, B stands there instead | A hunt of its own with its own full warning |
| Both stand still in the open, side by side | She kills one, then turns to the other at once: a full warning again, the second blow 5.6 s after the first (3 of 3) |
| Both reach for the photograph; the carrier, hunted, loses the connection | One has it. It lies where they stood, she is after nobody, the other takes it up and puts it back |
| The same inside a closet, with two spare batteries (repaired code, no added delay) | The photograph lies in front of the door and the other takes it; the batteries stay with the one who left |
| Somebody joins late, while she is about, a teammate sits in a closet and holds the photograph | Finds everything as it is: her, all closets shut, the photograph taken. Watches, plays from the next expedition on (B2's rule) |
| Dead, watching a teammate who hides | Sees the inside of the shut door and the humming sign, nothing of the room: no unfair help, but no view either |

A teammate's light reaches her view from nearly every spot in every room with a closet (1,890 of 1,907 spots, calculated).

### Found by the audit and repaired
1. **Two players, never a blow:** while she hunted one, the other could go in and out of a closet in her sight. Every entry took her off the hunted one for a moment, and their three-second warning began anew each time: in the rules' own simulation nobody was struck in 60 s, standing in the open five studs before her. Now whoever she hunts comes first; the closet is next once she has lost them. *Real networked:* four times in and out, blow after 4.2 s, one warning. Two players who draw her off each other in turn without a closet gain no such thing (simulated on an open field, 60 of 60 runs ended with a hit, half of them within 14 s).
2. **Things carried into a closet:** when the carrier of the evidence case or the photograph was killed or lost the connection in there, the thing lay behind the shut door where nobody could reach it: the case until it went back to the checkpoint after 90 s, the photograph until the next expedition. The case could also be set down in there. Now the last ground outside counts, and the case answers NO ROOM TO SET IT DOWN HERE. Checked in 13 closets with the photograph, in 3 with the case.
3. **Spare batteries** of somebody who dies or leaves in a closet: the same. Now they are kept or lie in front.
4. **The horror-test build still offered the story:** map, keeper's key, his call, the clues and the piano answered in it, against plan R6 and R7 ("B2 fact prompts hidden", "no story, names, melody or final puzzle"). Now none of the chapter's prompts does; flashlight and batteries stay.
5. **An account name in the horror test's log** when somebody left while she was after them. The log now knows only P1, P2, also for people who have gone.

## C1a.7b: perch answer 5 built (#091, 2026-12-25)
The owner chose answer 5. Built: jump 2.5 instead of 7.2 for every player everywhere (`Config/Movement`), her reach 7 up instead of 5, players pass through one another, three geometry edits (`places/recovery/M8_Perch_Patch.luau`). *Simulated*, one client, 60 FPS, in the saved file.

| Check | Result |
|---|---|
| Specs | 305 of 305 |
| Jump key held against fuel tank, truck, pipe rack, porch, store shed, machine, winder, six sides each | Nobody gets onto any of them. The low wall (3.5) can still be climbed |
| Dropped onto another player's body | Falls through to the ground; onto an ordinary solid body (control) it comes to rest 4 studs up |
| The whole chapter without her, with the low jump | 279 s, success, every step in order. Walked before the path repair below, which only concerns her |
| Jumping at her, three times | Hit after 3.2 to 3.3 s, feet never above 2.8 |
| Round her at 6 studs, 40 s, three times | Caught after 15 and 26 s; once alive with 5 blows out of range |
| Standing on a cabinet or a machine (put there by hook) | Dead after 5 s. On the tank's edge and the truck the roof edge still blocks her blow; nobody gets there |
| Chases, human-like | Window and front door 3 of 3 caught, low wall 3 of 3, stairs 3 of 3, tank 1 of 2, shed 1 of 2. **Both parlour windows: 0 of 3**, still the safest loop |
| Every place and closet front | 38 of 38 after the repair; stuck once instead of four times |
| 30 minutes unattended, final code | 102 stops on her errands, front door opened 29 times. Never without a way, never put back, no failed step, longest stop on the way 2 s, no error. Her step 0.11 ms on average, 1.48 ms at most. 60 FPS |

**Found and repaired:** with the shorter low wall she came to the generator house from the west, and there the engine's own path has a point inside the thin wall beside the doorway: she walked against it and gave up (0 of 8; with the old geometry 3 of 3, because she came another way). The fault was older than the edit. Now such a point is left out when the way through it is blocked and the way past it is clear (20 of 17,000 points on 552 paths). 5 of 5 afterwards; the check stays as `MournerRun.Doorway`.

**Not run:** the scenes with two real clients. 9.1 GB of memory were left with the owner's own window open; they need about 13. The calculated map of places she cannot reach (6 cracks, none raised) is from C1a.6 and was not calculated again. Other chases, closets and the Listener's scenarios were not repeated.

## Step 1 closeout (#094, 2026-12-25)
What #091 had not repeated, on a throwaway copy of `UNSEALED_M8_C1A7B_CHECKPOINT.rbxl` (hash checked). *Simulated*, one real client, solo Play, the Mourner off. No game code and no place file changed; the game needed no repair. One test driver did: at 5 FPS the gate leaves before the last two steps are walked, and `tests/ChapterRun.luau` took the frozen body for a stuck one.

| Check | Result |
|---|---|
| Specs | 305 of 305 |
| The Listener's eleven one-player scenarios, seed 11 | All as in the [reference](LISTENER_BASELINE_088.md): one hit, one miss out of range, one out of arc, one blocked by cover; the unreachable noise given up, a point beside the solid block taken, stuck and back on his round, hunt lost at the safe room, both resets clean, hunt dropped on a death. Investigation leg of the patrol 42.2 s (window in the background, 5 FPS, like the reference; the four strikes at 60 FPS) |
| The whole chapter, **Lockdown** (`ChapterRun`, real prompts through hooks) | **Passed**, 1061 s at a walk, window in the background at 5 FPS. The server's own record: escaped, evidence carried, one agent out. The driver called it stuck at the exit; repaired as described above |
| The whole chapter, **Venting** | **Passed**, 371 s at a walk, 60 FPS: the dead lift refuses, the stair counts as the way up, success, no return used. Walked with the repaired functions pasted into the running test, not yet from the synced file |
| Protected files | B2_APPROVED, C1A7B_CHECKPOINT and M8_WORKING have their recorded hashes; `M8_B2_Patch` and `M8_Blockout` unchanged since the B2 commit |

**Not run: A1, two real clients** (`PairRun.All`, `Carrier`, two players in a one-way door, one lift ride together, the Listener's `retarget` and `leaves`). 7.6 GB of commit memory were free at the start and 3.7 at the end with one test Studio open (about 7.4 without it); two clients need about 13. It stays open by name in [ROADMAP](../ROADMAP.md) (items 1 and 15). **S2.3 does not begin before it has passed.** Since #091 every player passes through every other: whether two real players still get through a door and up in the lift together is **unproven**.

## C1a step 2: the duet, S2.0 and S2.1 (#094 and #095, 2026-12-25)
*Simulated*, one real client on this PC, window in front at 60 FPS, network at zero, unless a line says otherwise. The body is put in place (`MournerTest`); prompts and keys go through `PianoTest`, which runs every server check, or come from real key input where it says so. **Nothing here says anything about tension or feeling.**

### The failing spec (`MournerBrain`, recognition and its four seconds)
The spec was right and is unchanged. **A defect in the order of transitions:** `Recognise` only marks recognition as due; the scene begins with the next tick, and the service lets her look round before that tick. In that one tick she still noticed people and could warn somebody of a hunt that never came. Now she is blind from the moment nothing holds recognition back.

**A second defect, found on the same way, which no spec could see:** in a closet a missed "She has found you" left her committed until her next look was announced, 0.6 to 2.6 s later. Until then recognition waited, and **she could begin a second blow**. Now the blow counts as over once it has been judged.

| A blow already committed when the right answer sounds | Result |
|---|---|
| In the open, she reaches for them, they stay | Hit, once, when it was due; recognition 0.1 s after it |
| The same, they step away | Miss (out of range); recognition 0.1 s after it, no second blow |
| In a closet, "She has found you", they stay | Hit; recognition 0.1 s after it |
| The same, they slip to the other end | Miss; recognition 0.1 s after it, no second blow |
| Hunting or looking in, no last cue yet | Dropped at once, the warning goes from the screen |

### The duet live (`tests/DuetRun.luau`)
| Case | Result |
|---|---|
| Recognition with her far away, at the window, in a hunt, at a closet | Begins within 0.1 s, she hums two, three, four notes; the workroom opens **by her hand** after 37.5, 25.3, 22.2 and 24.5 s; over after 51.5, 39.3, 36.1 and 38.6 s. The time limit (60 s) never opened it |
| From her other states: errand, search, alerted, coming closer, setting something right, watching a safe room | Each reached live at least once; begins within 0.12 s |
| Somebody stands in the doorway she needs | She gets past; door by her hand after 21.7 s |
| The only player dies, or a new expedition begins, in the middle | Scene over, nothing held, no call waiting, keys free |
| The only player's connection is cut (`Kick`) while sitting at the keys during recognition | Within 0.8 s the expedition is given up; nothing held, keys free. **With somebody left behind it is untested** (two clients) |
| A new expedition while she waits at the window with the repeat switch on | Nothing left of either |
| Wrong answer | The call ends, the workroom stays shut; she stands 1.9 studs from the stool after 8.5 s |
| Called again by hand after waiting in vain | She goes to the hut, switches the repeat off by hand, looks round, leaves |
| Repeat switch on, nobody answers, five minutes | She waits at the window **once** (33 s of 300) and visits all six errands afterwards; the call goes on waiting |
| The sender hammered for 10 s | 17 sends accepted, 584 refused, one scene. After the right answer sender and switch refuse on the server as well (new; before, only the hidden prompt stood in the way) |
| Keys: from afar, half an answer and walking away, an old session number | Refused; dropped; refused |
| Without the hammers | 4 and 7 dead, the right answer refused, the call goes on waiting |
| What the team has read (`Clues`) | Nothing at first, then exactly the places read, gone with the next expedition |
| A flashlight at the window while she waits | She turns round and hunts, as intended |

**Real key input** (keyboard events, not a hook): E opens the keys by the real prompt; W and E take them off the screen with the picture drawn right after the key press, in the same frame, and the server has dropped the half answer; the E that leaves does not sit down again; 2, 4, 7, 5 lead to recognition.

**Hum and tune.** At first they **overlapped at the end of every recognition** (475 frames in four runs), an older tune could run into the next expedition, and one voice sang up to four notes at once. All three repaired: 0 frames of 8,969 with both, on screen or in sound.

**Seen in the pictures and repaired in the place:** the prompt's block covered the last place of the score; the workroom door still carried the blockout's note "she unlocks it at recognition". Pictures: [the wait from the keys](../screenshots/M8_C1A2/S21_window_wait_from_the_keys.jpg), [keys and score](../screenshots/M8_C1A2/S21_keys_and_score.jpg), [the fourth note](../screenshots/M8_C1A2/S21_recognition_fourth_note.jpg), [she passes](../screenshots/M8_C1A2/S21_recognition_passes.jpg).

### The night on the way down and up (safeguard 5)
| | |
|---|---|
| Lift, both ways, a real ride | **A defect:** the ride moves a body 64 studs in one frame, so the light jumped from 76 to 18 in the middle of it, uncovered. Now it changes over 2.5 s in the shut car, 0.43 of 255 per frame at most, and is done 1.5 s before the door opens |
| Maintenance stair, up, down and up again, walked | Follows the height exactly; 2.3 of 255 per frame at most |
| Below | 76,82,94 at 0.350, the accepted values, unchanged and never written |
| Above | 18,20,25 at 0.100 |
| Spectator camera, **simulated**: one screen, its camera put on bodies at three heights | Takes the light of the watched height at once: 76/0.350 below, 18/0.100 above, 47/0.225 on the stair. A real dead player watching a real rider: untested |

S2.0 before that: patch run twice, reverted, run again; light at eleven heights; `PursuitRun` round the table dead after 2.4, 2.3 and 5.6 s, windows 2.1, 2.1, 2.2 s, window and door 2.2 s each: no loop left; `MournerRun`: chair and lamp by hand in the new corner, seven places reached, none stuck.

### Regression
| Check, final code | Result |
|---|---|
| Specs | **330 of 330** |
| `stylua --check`, `selene` over `src` and `tests` | Clean |
| Startup, server (20 modules) and client (17) | No error, no waiting for anything; only the engine's known asset warning |
| **The whole chapter without her, Venting**, from the synced `ChapterRun` | **Passed**, 372 s at a walk, 60 FPS: the dead lift refuses, the stair counts as the way up, evidence out, no return used |
| **The whole chapter with her, Blackout** | **Passed**, 373 s at a walk, 60 FPS: his call, the keys, recognition, the workroom by her hand 33 s after the answer, both lift rides, evidence out, no return used. **She was made blind for it** (hook: sees and hears nobody), because the scripted walker neither hides nor flees. So it proves that the chapter goes through with her in it, not that it can be survived with her hunting |
| **The saved Pause 1 file,** closed and opened again from disk, without Rojo and without test switches | 141 of 141 scripts as in the repo; starts without an error, she is on her errands; the wait at the window with recognition (door by her hand after 25.1 s) and recognition out of a hunt (22.3 s) pass |
| Phone in the simulator (iPhone 16, 852 by 393) | All eight keys on the screen, thumb-sized ([picture](../screenshots/M8_C1A2/S21_phone_keys.jpg)). 2, 4, 7, 5 by taps lead to recognition; the thumbstick closes the keys and walks away, the half answer is dropped. The keys lie over the RUN button while they are open. No real phone |

**Not repeated,** because nothing of it was touched: Lockdown (passed in #094), the Listener's eleven scenarios, 30 minutes with her unattended, the closets, the horror-test build.

### Not done
- **Two real clients (A1): not run.** 2.9 to 3.6 GB of commit memory were free all session with two Studio windows open, one of them the owner's; about 13 are needed, and this PC has no pagefile. **S2.3 does not begin before it has passed.** With it stay unproven: the teammate who is told that the piano is taken, a teammate's right answer while somebody sits in the closet, a connection lost while others play on, the shared clues on a second screen, a real spectator through a lift ride.
- A real phone, a real gamepad (the keys have none beyond leaving with B), other delays than zero.
- **The sounds: nobody has accepted them.** Without that Pause 1 proves nothing about hum and tune.
- Any judgement by a person.

## C1a.8: the horror test is prepared, not held
**First solo try by the owner (manual, #091):** two runs. Not a pass; the verdict on the test is still open.

| | |
|---|---|
| Moment they remember | "I just played, that's it. Hide and nothing else" |
| What they did differently because of her | "I don't know" |
| Why they died | "She caught me" |
| Dark enough | "No. I don't see the use of the flashlight if it's too bright" |
| From the log | Run 1: 1.1 min, a guess at the board, nothing looked at, she was never met. Run 2 (this one hides the objective line): 5.1 min, 3 encounters, 5 warnings, 3 hunts, 4 times into a closet, 2 deaths (one in a closet, one in the open), both fully warned |

What it suggests (mine, not proven): she was met, but only as something to hide from; nothing pulled the player on. The night was too bright, and the run with the encounters was the one that shows no objective.
*Simulated*: one real client at 60 FPS, a scripted player holds the real prompts. This shows that the build works, nothing about fear.

| Check | Result |
|---|---|
| Six runs one after another without a restart | Order, notices and ordinary silences as in the [guide](HORROR_TEST.md); the next run begins by itself 14 s after the report; notes empty again |
| All nine things to look at | Each can be made out, in the dark too (6 s), and is written once into the shared journal |
| Reports | Right, wrong and partly guessed: each ends the run and says so |
| The log | Two deaths by her with everything before them; positions never run from one run into the next; read back by `night_log.py` |
| Off | Nothing in the world, on screen or in the log |

**Darkness (#091):** step 2, the darkest prepared, is set in the new test file. As built, everything can be seen without a light; with step 2 walls and unlit rooms are black until the flashlight reaches them ([pictures](../screenshots/M8_C1A/night_flashlight.jpg)). For the test only; the chapter's own light is unchanged.

Open, for you: whether step 2 is right, a hum, a private upload for groups. The candidate file: [places/README](../../places/README.md).

## Not done
- **No person has played** the refined coats, the perch comparison or the ordinary night. The horror gate is open.
- **Refined coats with two clients:** only from outside (occupied closet, wrong closet, a friend's light).
- Three and four players, separate computers, real phones, a real gamepad, a real rejoin of the same user.
- A carried photograph cannot be laid down or handed over by choice, only put back; nobody sees who has it except in the notice line.
- Whoever is dead and watches somebody in a closet looks at a plank door until they come out. What they should see instead is a design question.
- The ways to the first and second closet (C1a.4) were not walked again: house, doors and speeds are the same.
- **On low graphics the night looks like a grey day** ([pictures](../screenshots/M8_C1A/night_brightness.jpg)). Roblox drops the shadows below about level 15. Not C1a's to solve: ROADMAP, open items.
