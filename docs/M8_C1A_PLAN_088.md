<!-- Frozen record: the plan the owner approved in #088B (2026-12-24), word for word. Do not edit. Qualifications and corrections: m8_c1a/ACCEPTANCE_NOTES_088B.md, which wins over this file. -->

# M8-C1a, Step 1: An ordinary night (plan for #088, revised by #088A)

**How to read this:** Part 1 is the focused revision you asked for. Part 2 is the #088 plan; only the lines that Part 1 contradicts were changed there. Where they still differ, Part 1 wins.

---

# PART 1. Revision #088A

## What I could measure

Two read-only queries ran in the open Studio window (rays and overlap checks, nothing created or changed). A third, for walking distances, was refused, so **I ran nothing further in Studio and will not until the plan is approved.** Escape distances below are straight lines on paper.

| Measured in the graybox (her eyes at 8 studs, standing player, 110° cone) | Result |
|---|---|
| Longest view inside the house | 23 to 33 studs, on both floors |
| At the dining cabinet, facing it | Sees 2 of 280 ground-floor points: a real turned back |
| At the parlour window | Yard: 15 points within 30 studs, 28 within 45, 54 within 70. Almost nothing in the room behind her |
| On the front step | Yard: 13 / 23 / 38 of 255 points at 30 / 45 / 70 studs |
| In the yard, facing the gate | 5 of 255 yard points: the whole yard is behind her |
| In the garden at window 2 | 39 / 55 / 65 of 280 ground-floor points at 30 / 45 / 70: almost a quarter of the floor |
| Searching the hall, or the upper landing | 22 ground and 10 upper points; 35 of 165 upper points |
| Closets | All 15 are 4×3 outside, **3.4 wide × 2.7 deep inside**. Five of the seven house closets leave her room on both sides; kitchen and memory room on one side only |

Not covered: her walking and turning, the future front door, lamps, the hut (its facing was a guess).

---

## R1. Sight, light, readability: **agree**, and I correct my plan

**Why:** "legible only by flashlight" broke the rule that every required puzzle works with all batteries empty. That was my mistake.

| Question | Amendment |
|---|---|
| **Batteries** | Nothing required needs a flashlight. Every clue can be read in the dark, more slowly: about 6 s against 2 s with a light or beside a lamp. A light buys speed and orientation, never permission |
| **Light against body** | Two separate senses. *Light*: a lamp state or a lit flashlight she can see; result is curiosity only. *Body*: clear rays to head, chest and hip; the visible share sets how fast exposure fills. Only a body can start a hunt |
| **Flashlight aimed toward her** | She sees the lens. Strong attraction, and the person behind it is noticed from farther away (up to 70) |
| **Flashlight aimed away** | The lens does not count. She can still see the lit spot: one extra ray along the player's heading, up to 45 studs. The body uses its ordinary range. *Limit:* the server knows heading, not up or down |
| **Windows** | Glass and open windows let sight through both ways. No strike or reach through glass |
| **Walls, shut doors, closets** | Fully opaque. A door blocks sight only when completely shut |
| **Ranges** | **Credible outdoors, not yet indoors.** No indoor view is longer than about 33 studs, so 30, 45 and 70 are the same thing in a room: she sees all she faces. Indoors the levers are facing, fill time, crouching (12) and darkness, not range. C1a.3 tunes indoor and outdoor fill times separately and repeats this measurement with door and lamps |

**Decision for you:** none.

## R2. Humming and personal warnings: **agree**

**Why:** I called returning humming "an honest all-clear". That would make it permission to move, exactly what you do not want.

**Two separate layers:**

| | Atmosphere (everyone above ground) | Personal warning (one player) |
|---|---|---|
| Says | She is near, far, or not humming | *She is turning toward **you*** |
| Humming means | She is hunting nobody *now*. She can still see you, and may start humming while still in your room | — |
| Silence means | Listening for him (A5), noticed something, searching, or hunting. **Never which** | — |
| Form | Quiet caption and small sign, one neutral style, no alarm colour | Her head and body turn to you, a soft close sound, a slight darkening at the screen edge, one short caption. Same K and V switches as the Listener's |
| Leads to a hunt | Not announced. A hunt can begin without a new silence, and most silences lead to nothing | Not always: she may look and turn away |

**Proving that the victim saw it (replaces the ping formula):**
1. The server sends the warning with an id. The client shows it and answers once: "shown".
2. The 3 s start **when that answer arrives**, so the victim always has at least 3 s on their own screen.
3. A client that never answers gains at most 1 s, so silence cannot buy immunity. The answer is checked for id, player, rate and single use.
4. A new target always needs a new id and its own full 3 s. Earlier warnings never carry over.
5. **Commitment:** once the wind-up starts the target is fixed. It uses the same "shown" rule: at least 0.8 s visible to the victim, with a capped wait.

**Test:** a Studio-only recorder on the victim's client logs the first frame of the warning, the first frame of the wind-up and the death, on the shared server clock. Checked at normal, +150 and +300 ms with jitter in both directions, including a target change during a hunt. **A single death without both entries fails the checkpoint.**

This needs one small client-to-server message. #088 had none; Part 2 is corrected.

**Decision:** none. The A5 comparison is played in C1a.8.

## R3. Hiding and observed memory: **agree**, and I withdraw the two-minute rule

**Why:** it punished the closet instead of remembering a person. I also found a second fault: my temporary closet panel closed only when occupied, which would have **given away every unseen player**. Closet doors now rest closed, always. An occupied closet looks exactly like an empty one, to her and to other players.

**What she remembers:** one *hiding event* = "I saw **this person** go into **this closet**".
- It exists only if she sees the body during the entry itself (about 0.6 s, from the accepted prompt until the door is shut), without a break, for at least 0.25 s.
- Seeing someone run toward a closet is not enough. She then goes to where she last saw them and searches the **room**, not the closet.
- It ends when she has looked, when that search ends, or on death and reset. It has no timer.

| Situation | Behaviour |
|---|---|
| Observed occupant leaves, and she sees it | Event ends, the closet is clean, normal sight rules |
| Observed occupant leaves unseen | She does not know. She examines an empty closet, is fooled, and searches from what she last saw |
| Another player enters that closet unseen | **Protected.** She stops before it, does not open it, and searches the room. The server uses its knowledge only in the player's favour here |
| Two try to enter together | The server accepts the first. The second is told "occupied" at once and stays outside, visible as normal |
| Occupant dies | Closet freed, event ends |
| Occupant disconnects | Counts as death if hunted, as today. Closet freed; she may still examine it and find nothing |
| Occupant returns with a new body | No memory of the old one |
| Someone leaves during her search | Seen: normal pursuit, still behind that player's own warning. Unseen: she does not know |

**Decision:** none.

## R4. E3 and physical reactions: **agree**

**Front door, works without any animation**

| Aspect | Rule |
|---|---|
| Form | Two leaves of 4 studs in the existing 8-wide opening, swinging inward. Leaves are only visual and never push anyone |
| Collision and sight | One separate blocker, solid and opaque **only when fully shut** |
| Navigation | The blocker is marked passable for paths, so a shut door never breaks her route |
| Her passage | Walks to about 3 studs, stops, turns to the door, opens it (about 0.6 s), walks through. Also in a hunt: a shut door costs her about a second. She never passes through a closed leaf |
| Someone in the doorway | It cannot shut while a player or she stands within about 3 studs of the line. A player gets "something is in the way". She waits up to 3 s, then leaves it open. This also ends slamming it in her face |
| Locking | Never |

**Events against ordinary reactions**

| | First time (the E3 event, **once per run each**) | Afterwards |
|---|---|---|
| Open door she has *seen* | Walks there, silence, shuts it, searches | Shuts it in passing. No silence, no search |
| Missing photograph she has *seen* | Stands at the cabinet, silence, searches | A short pause during her errand |
| Chair, dining lamp | She walks to each and does it by hand, once per run, only while **she** sees nobody in that room | Nothing |

A player hidden in a closet may therefore watch her do it. That is intended: no change is instant or remote.

**Photograph:** one team object, always in exactly one place: cabinet, one carrier, or the floor. It reuses `Carry` and `DropSpot`, as the evidence case does. On death or disconnect it lies where the carrier last stood on good ground; without such a spot it returns to the cabinet. Anyone may pick it up. It exists only in the night build and sets no fact. The B2 `cluePhotograph` prompt is separate and untouched.

**Decision 1:** `M8_DESIGN` §9.4 (default) returns the photograph to the cabinet when its carrier leaves. I recommend the floor, because an object that travels home by itself is the unexplained change you want to avoid. **I will use the floor unless you object.**

## R5. Pursuit and loops: **agree**

| Experiment (C1a.6, each behind a switch) | Compared | Bound |
|---|---|---|
| Speed after losing sight | Instant reset against fading after about 2 s | — |
| Wind-up | Standing against moving with little turning | Minimum visible time from R2 |
| Stair anticipation | Off against on | Only stairs she **saw** you take in this hunt. Waits at most about 12 s, once per hunt, never at a safe-room door |

- She must be wrong sometimes. I log right and wrong guesses. If she is right in more than about 70 %, she is too good.
- **What counts as an exploit:** the same evasion repeated for more than about three circuits or a minute with no risk and no loss of position. **One clever escape is not a bug and is left alone.**
- **On paper:** in 3 s a player walks 36 studs and sprints 60. From each main room the nearest closet is about 4 to 14 studs away in a straight line; from the middle of the yard, shed closet or gatehouse are 30 to 40. So the warning is probably long enough, *if the first closet is free*.
- **To measure in C1a.3 and again in C1a.7:** real walking distance to the first **and second** closet, with the first occupied, doors shut, two players apart, a target change on the way, and at each latency.

**Decision:** none.

## R6. Protecting B2 and the Listener: **agree**, with a smaller extraction

**Why smaller:** his `navigate` and `resolve` are tied to his own brain states. They stay where they are.

- **Moved:** path computation with alternatives, path following, end-of-path test, clear-line test, strike range and arc geometry.
- **Stays in `ListenerService`:** when to move, give up, warn, strike and reset. She gets her own short version.

**Baseline first, three seeded runs each, to learn the natural variation:** patrol round; noise to warning to hunt; retarget between two bodies; strike that hits; strike that misses by range, by arc and behind cover; unreachable goal with alternatives; stuck recovery; safe room; target dies or leaves; reset during a hunt and during a path request.

**Accepted if** order of states, targets, warnings and strike results are identical and times stay within the spread recorded *before* the change. **Otherwise I revert the extraction** and give her a small separate implementation, without asking again.

**Off means off (replaces the lamp patch in Part 2):**
- Door, closet doors, chair, photograph and test objects are stored in `ServerStorage.M8Night`. They enter the world only when the server starts with the feature on. Lamps are dimmed at that moment too, not in the saved place.
- Two separate switches, both off by default: `Mourner.Enabled` (she exists) and `NightTest.Enabled` (temporary objectives; B2 fact prompts hidden).
- **Proof:** with both off, the fingerprint of `Workspace` equals `UNSEALED_M8_B2_APPROVED`, in Edit and in Play. Chapter regression always runs with both off. One extra run has her on and the night test off.

**Bedroom lamp and `stationPower`:**
- The lamp has its own state, burning or not. In Step 2 the existing `stationPower` prompt lights it **once, at the moment that fact is set**. The lamp is never *equal* to `stationPower`: E11 must be able to put it out while power stays on. E11 asks only "is it burning?".
- Step 1 leaves that contract unbuilt: in the night build the bedroom lamp is off, is not one of the lamps she puts out, and `stationPower` is not touched.
- What Step 2 inherits is one neutral ability: walk to a lamp, put it out, and remember its state. The dining lamp proves it.

**Decision:** none.

## R7. The temporary objective: **agree**, five symbols are replaced

**"Another way out."** A sheet in the gatehouse, repeated in the journal: *the gate will not open tonight. One other way out of the house grounds is usable. Find out which.*

| Way | Can be judged from any of |
|---|---|
| Garden | Back door (kitchen), snow outside (garden), tool board (shed) |
| Cellar | Cellar door from inside, ramp from outside (yard), key tags (hut) |
| Upper floor | Window frame (memory room), porch roof seen from the bedroom, or from the yard |

- Seeded: one way is good, two are blocked. **Any one place settles its own way**, so no room is compulsory and two or three observations are enough. Careful groups can confirm more.
- **Choices:** quick places are exposed or lit, slow ones are dark and sheltered; near or far; alone or together; light or time.
- Looking at an object writes a plain line into the shared notes: "Back door: bolt rusted through." Nothing to remember, nothing lost on death, nothing to carry.
- At the board you choose one of three ways. The run ends whether you are right or wrong; the answer is only recorded.
- No story, names, melody or final puzzle. Works with empty batteries (R1) and with notices hidden. Plain signs on simple parts, removed after the gate.

**Decision:** none.

## R8. Acceptance: **agree**

- Percentages in Part 2 become **diagnostic targets**. Your verdict decides.
- Every report starts with plain numbers: testers, groups, runs, encounters per run, hunts, deaths, silences and how many led to anything.
- A run without a third encounter is "not observed", neither good nor bad. It is not stretched.

| Result | When |
|---|---|
| **Pass** | Fear and changed decisions, told by players without prompting, across groups and solo |
| **Fail** | She is noticed and understood, but does not matter or bores |
| **Inconclusive** | She changes decisions, but the placeholder prevents judging fear. **A changed route alone is never a pass.** I name the smallest refinement (silhouette, light, one sound) and repeat only that question |
| **Incomplete** | Too few testers, or no real co-op |

One caution of mine: "inconclusive" must not become a comfortable excuse. After a second inconclusive round I bring you the options instead of a third refinement.

---

## R9. "Between the Coats": **agree with building it, with four reservations**

**Why it fits:** it uses her sense, sight, at one metre. It turns the weakest part of my plan (a watched closet simply fails) into the most intimate situation in the house. Nothing in it needs cloth physics.

### My reservations

| Problem | Consequence | Answer |
|---|---|---|
| **The wardrobe is very small.** 3.4 studs inside leaves about 2.4 studs of sideways movement | May feel cramped, and it is hard to believe she misses you | Build it in the real size first and compare with **one 6-wide wardrobe in a separate test corner**, not in the house. A size change is your decision afterwards |
| **It can shrink to "stand on the correct side"**, a quick-time event in disguise | Solved after three times | Her looks follow what she noticed. An automated check looks for any blind sequence that works (below) |
| **She saw you go in and then leaves.** Too easy makes her look foolish and makes being seen harmless | Weakens every chase | Clearly riskier than an unseen entry. In the same hunt, a second watched entry gives her one more thing to examine |
| **It could hide a weak ordinary night** | False pass | Counted separately; the gate must pass on moments *outside* closets |

### How it plays
1. **Trigger, only by sight:** she saw the entry (R3); or, while looking at the closet, she saw the coats move or a face at the slats. The door closing behind an unseen player never counts as evidence. An unseen player who keeps still is always safe.
2. **She comes.** You get the personal warning. Until she arrives you may still slip out.
3. **She looks.** Your view: door slats, a strip of light, coats on both sides. She stops at one side, bends down, and opens one leaf a hand's width. **From the left she sees the right half of the inside, from the right the left half**, from the centre the middle. The side nearest to her is the safest place, and the most frightening.
4. **You move** along the rail, slowly or fast. Fast sets the coats swinging for about a second. If she is looking in, she sees that and changes side.
5. **You may lean to the slats** to see where she goes. She can see your face there.
6. **She decides from evidence:** first the side where she noticed something, then the other, then anything that moved. Two to four looks. A step back between looks is her changing place, not a trick. With nothing left to examine she goes.
7. **Discovered:** your body clearly in her view for about 0.7 s. She freezes and her head comes closer: **one final chance**, at least 1.2 s on your screen, to get out of her view. If you fail, the catch.

A length of 8 to 15 s follows from two to four looks. It is a result, not a timer.

### The evaluation you asked for

| Topic | Finding |
|---|---|
| Enjoyable? | Unknown until played. Its strength is that hiding costs sight: behind the coats you hear her but hardly see her. Its risk is awkwardness in 2.4 studs |
| Controls | Existing movement only: left and right along the rail, gently for slow; forward to lean to the slats; leave by the prompt. On phones the thumbstick. No new buttons, no meter |
| Camera and collision | The body is held still by the server and only the camera slides, so nobody collides or gets stuck. About 0.5 stud of wall margin on paper. To be checked for clipping |
| Concealment | Simple geometry in plan view: her eye, the opening, coats as flat screens, your position. Same input, same result |
| Authority | The client sends its position on the rail. The server limits range and speed, decides what is visible and decides the outcome. The client never reports "hidden" |
| Delay | Each look is announced ahead, at least 0.8 s, with an id. It becomes dangerous only once your client has shown it (R2 rule, capped) |
| Death, leaving, reset | As R3. The confrontation is one of her activities, so ending it frees everything |
| Friends | A **light** makes her raise her head and lose one look, once per confrontation. A **body** she really sees follows the normal rules: that player gets their own 3 s, she leaves the closet, and the event ends. Each distraction costs real exposure, so it cannot loop for free. I log how long groups hold her this way |
| Sight identity | Kept. No sound, breath or chance is involved |
| Placeholder | Enough to judge tension and fairness: slats, flat coats, a head that turns and bends. **Not** enough to judge the final jumpscare |

**Of your supporting ideas:** physical concealment **yes**; friends **yes**, through the normal rules; composure **only as "still or moving"**; holding the door **no** for now, because it becomes a strength contest and is itself visible evidence.

**The catch, for now:** her placeholder face fills the opening and the existing signal-lost cut follows. No flash, no synthesised scream. The final version stays in M10 and matches the confirmed face reveal (#077A).

### Smallest prototype and proof
- **Code:** one pure rule file (`src/server/Coats.luau`: what is visible, what she examines next) with a spec, one activity in her brain, one small message for the rail position. No new service.
- **Automated check:** thousands of seeded confrontations against fixed blind strategies (never move, always left, always switch, alternate). *Target:* no blind strategy survives more than about half; a player who watches her, reacts in 300 ms and has 300 ms of delay survives about nine in ten.
- **You play it** in both wardrobe sizes. *Good signs:* you talk about her, not about the controls; you can say why you lived or died; you act differently the third time.
- **If it is not good:** it is switched off. She then opens the door fully after the warning and you can still run. I return with alternatives, for example a wardrobe with a second way out, or leaving one's coat behind as a decoy. **No breathing meter.**

---

## R10. Checkpoints after this revision

| # | Change |
|---|---|
| C1a.1 | Smaller extraction, baseline scenarios, automatic fallback (R6) |
| C1a.2 | Night objects stored off-world; fingerprint proof; door passage |
| C1a.3 | Two warning layers, "shown" answer, victim-side recorder; sight measured again with door and lamps |
| **C1a.4** | **Reliable hiding only.** Accepted on its own: 100 % of unseen, still occupants survive every search |
| **C1a.4b (new, size M to L)** | **Between the Coats**, behind its own switch, after C1a.4 passes. You play it and decide: keep, refine once, or drop |
| C1a.5 | Once-per-run events, photograph as team object |
| C1a.6 | Three pursuit experiments as comparisons |
| C1a.8 | "Another way out" replaces the symbols |
| Horror test | Reports ordinary moments and closet moments separately |

C1a.4b does not block C1a.5 to C1a.7.

**Your message ended at "without weakening the requirement that ordinary Mourner gameplay must".** I read the rest as "be frightening on its own", and planned it that way: if only the closets frighten, the gate is not passed.

## R11. Decisions

| When | Decision | My recommendation |
|---|---|---|
| **With this approval** | 1. Photograph lies on the floor when its carrier dies or leaves, instead of returning to the cabinet | Yes |
| After playing C1a.4b | Keep, refine or drop Between the Coats, and the wardrobe size | After you have played it |
| After C1a.6 | Perch solution; any consequential geometry | As in #088 |
| Before C1a.8 | The hum | As in #088 |
| At the gate | Private upload, testers, verdict | As in #088 |

**Recorded as decided by you:** A1 with safeguards, A2, A3, A4 as revised here, A5 as a comparison, A6; the four Option 2 answers in principle, with no permission to build Step 2.

---

# PART 2. The #088 plan (amended where Part 1 requires it)

## Context

The B2 playtest showed that the chapter works but feels lifeless: collect, carry, activate, unlock. C1a must change how players move, look and decide, through one inhabitant: a woman at home at night, waiting for her husband. Step 1 builds her ordinary behaviour with no scenes at all, then puts it in front of real people. Step 2 (the duet) starts only if that test passes.

**One approval of this plan covers checkpoints C1a.0 to C1a.8.** You are asked again only for Between the Coats and the perch solution (each after you have played it), the hum, any consequential geometry, and the horror test (verdict and any private upload).

### Starting point

| Check (read only, this session) | Result |
|---|---|
| `UNSEALED_M8_WORKING`, `_B2_APPROVED` and `_B2_CANDIDATE.rbxl` | **Passed:** all three SHA-256 `b060412a…599d96`, 533,088 B, as in ACCEPTANCE_087 |
| Git | **Passed:** `main`, clean, `f28f721` (#087) |
| Open Studio window | M8_WORKING, Edit mode, contains the B2.6 objects. Not changed |
| Specs, Play sessions, navigation, latency, phone, performance | **Not run.** C1a.0 reruns the baseline |

---

## 1. Problems found that the design does not cover yet

| # | Finding | Proposed answer |
|---|---|---|
| 1 | E3 depends on the front door, but the graybox has only an opening | Temporary door panel (decision A2) |
| 2 | Closets are open-fronted boxes, so anyone could see in | Temporary closet doors that rest shut always, occupied or not (R3) |
| 3 | Always-on lamps light the whole house and yard. There is no darkness, so a flashlight is never needed and sight means nothing | Dim named graybox lamps at run time, only while the feature is on (R6) |
| 4 | "Humming stopped" and "too far to hear" would both be silence | She is faintly audible over the whole surface. Silence then always means *she stopped* |
| 5 | "Breaking sight resets her speed" contradicts "a sprint never loops forever": every corner of every building would reset her | Speed fades only after about 2 s unseen (A4) |
| 6 | A strike made standing still, like the Listener's, never hits a sprinter: 1.2 s of wind-up gives away 24 studs | She keeps moving during the wind-up but can hardly turn. Turning a corner dodges it |
| 7 | #086 calls her walking through the house a once-per-run event (E11, off in this test), yet testers search that house | Ordinary errands enter the ground floor. Upstairs only for a hunt, a search or a light (A3) |
| 8 | `AudioBus` mutes the whole Creature group when camera and Listener are on different levels, so he would mute her | Her own sound group and her own level rule |
| 9 | Kitchen, dining and upstairs windows are solid glass, which would block her sight | Sight rays pass glass. Strike rays do not |
| 10 | "The Listener stays unchanged" against "reuse movement and strike validation" | Move that code without changing its behaviour, with proof (A1) |

---

## 2. The ordinary night

### Who she is, as behaviour
She is not searching for players. She is waiting for him, and she looks where he would be. Each errand has a reason, a place, a facing, a duration and **a turned back**, which is the players' opening.

| Errand | What players see | Opening it creates |
|---|---|---|
| Gate | Stands in the yard facing the gate. Listens | House is empty, yard is not |
| Signals hut | Looks in at his window. Listens | House and gate side free |
| Front step | Looks over the yard, checks her door | Back door and garden |
| Dining cabinet | Stands before the photograph, back to both doors | Pass behind her, or go upstairs |
| Parlour window | Looks out from inside | Kitchen side, service stair |
| Kitchen, back door, garden | Walks through, passes window 2 | Front of the house |
| A light she has seen (reactive) | Comes and looks up at that window | A lure, at a price |

- **Choice:** weighted by time since the last visit and by what she has *seen* (an open door, a light). Never the same errand twice running. Seeded by `Expedition.Derive(seed, "mourner")`. She never uses a position she did not see. Learnable set, unpredictable order.
- **Kept apart from the switched-off scenes:** the gate errand stays in the yard, never at the gatehouse glass (E1). She looks up at a bedroom light from outside and does not climb for the lamp (E11).

### States (one activity at a time)
`Routine → Alerted → Approach → Search → Hunt → Return`. Reset beats hunt, hunt beats errand; a beaten activity is dropped, not queued. All Step 1 routines are breakable.

### Sight and light (starting values, all in `Config/Mourner`)
- **Light and person are separate.** Seeing *light* makes her curious (Alerted, then Approach). Only seeing a *person* fills the exposure meter and can start a hunt.
- Person seen at up to: crouched in the dark 12 studs, walking 30, sprinting 45, flashlight on 70. Lit areas ×1.6. Front cone about 110°. Within 5 studs she notices in any direction.
- Time to fill: about 0.5 s at arm's length, 2 s at half range, 4 s at the edge. It fades when sight is lost.
- **Light must be worth its risk:** everything can be read in the dark, but more slowly (R1). A light also works as a lure. The first time she looks from outside; the same place again within a minute, she comes in.
- **Limit:** the server knows body heading but not look pitch, so light is judged from the player, not from the beam's spot on a wall.

### Humming and its absence
- **Three signs: near, far, stopped.** Sound, caption and on-screen sign always agree. None gives direction, room or name.
- She breaks off **mid-phrase** the moment something catches her attention. Humming means only that she is hunting nobody now. She can still see you (R2).
- **Proposal A5:** she also falls silent for 4 to 6 s at the gate and the hut, listening for him. Silence then means "she noticed something, *or* she is listening". It stays fair, because silence still comes before every strike, and it keeps uncertainty once players know the rules.
- When she turns to a particular player, that player alone gets a personal cue, so a second victim is never surprised by a hunt that began for someone else.

### Pursuit, search and catching
- **At least 3 s from the personal warning to the earliest possible strike**, separately for each player, counted from the moment that player's own client has shown it (R2).
- Speed 17, rising to 23 over 10 s in sight. Player sprint is 20. *On paper* a straight sprint with a 10 to 20 stud lead lasts about 230 to 300 studs before she reaches you: enough for a closet or safe room, never endless. To be measured.
- Wind-up starts at 1.2 s, moving, with little turning. A catch is instantly lethal and uses the existing death path.
- Sight lost: she goes to where she **last saw** you, checks two or three places nearby (seeded, not your real position), for about 25 s, then returns to an errand.

### Closets and safe places
- One player per closet, decided by the server. Entering unseen always works. She never checks at random. The flashlight goes out.
- Entering watched is a compromised hiding place, and a caption says so at once. "Watched" means she saw the entry itself, not the approach (R3).
- She remembers *who* she saw go in *where*, until she has looked or the search ends. The closet itself is never marked. A watched entry leads to "Between the Coats" (R9).
- **Meant to be safe:** gatehouse, culvert, and a closet entered unseen. She cannot enter the first two. If she sees someone inside she stands outside for about 8 s, then leaves.

### Environmental reactions (E3 only)
| Cause | What she does | What stays | Prevented by |
|---|---|---|---|
| Front door left open, and she sees it | Goes silent, closes it, searches the ground floor | Door shut, never locked | Closing it behind you |
| Photograph taken, and she sees the empty place | Stands at the cabinet in silence, then searches | Place stays empty until returned | Putting it back |
| She has searched a room and sees nobody in it | Walks over, pushes the chair in, puts the dining lamp out | **Permanent for the run:** that room is now darker. Better for hiding, worse for reading | Not disturbing her |

Each disturbance is a full event once per run (R4). Taking the photograph is a real choice: look at it on the spot, exposed; or take it to safety and disturb her. The B2 fact `cluePhotograph` stays exactly as it is.

### Situations this should produce, none scripted
- You are reading by flashlight at the dining cabinet. The humming, which was far, simply stops.
- You left the door open to escape quickly. That is why she comes in.
- You hide in time. She stands in the room, does not check the closet, and does not hum. You must decide when it is over.
- A friend shows a light in the hut so you can cross. It works once. The second time she goes inside to look.
- You return to a room you know, and the chair is pushed in and the lamp is out.

---

## 3. The seven questions, challenged

| Question | Weakness found | Options (creative value / cost / multiplayer risk) | Recommendation |
|---|---|---|---|
| **1. Errands** | Waypoints with a pause look the same as any patrol | Random weights (low / S / none). **State-driven errands (high / M / low).** Hidden director steering her to players (medium / M / feels omniscient) | State-driven. #086 rules out a director. If encounters are rare, move errands, never cheat |
| **2. Light** | If light only punishes, the best play is permanent darkness | Light = hunt (low / S / low). **Light = curiosity, person = danger (high / S / two players luring her back and forth)** | The second, with escalation for the same place |
| **3. Humming** | A perfect all-clear removes fear | Direction in the caption (reveals too much). Random silence (unfair noise). **Coarse bands plus silence with a reason (high / S / none)** | The third. Test with and without A5 |
| **4. Closets** | "Reach box, press key, safe" becomes routine | Random checks (contradicts the design). Breath minigame (new mechanic). **Memory of the person she saw enter, judging when to leave (high / S / closets run short with four), and Between the Coats for a watched entry (R9)** | The third |
| **5. Changes** | Unnoticed changes are wasted; constant ones become noise | **Few and permanent, seen on return (high / S / low)** | Three signs only. If fewer than half the testers notice, enlarge the sign, do not add more |
| **6. Once understood** | Fixed order and fixed counters get solved | **Same rules, different night: seeded order, lamps she has put out, doors players forget** | Judge by the third encounter (section 7) |
| **7. Four players** | Four lights and open doors overload her; one player can distract her forever | Several targets at once (chaotic). **One target, real switching rules, decoys that wear out** | More players mean more mistakes and more help. Solo has no extra rule and needs no second person |

**Exploits to attack on purpose:** corner kiting; door opened and shut in her face; stepping in and out of a safe doorway; two flashlights in turn; crouching behind her for a whole round; camping in a closet (safe, but no progress, which is acceptable); a decoy on a perch.

**Target rule:** she keeps her target while she sees it and for 2 s after. She switches only to somebody she sees who is clearly closer, not within 2 s of the last switch, and only after that player's own 3 s warning.

---

## 4. Architecture

### Reused as is
`Expedition.Derive`, `RoundState.CanAct/Active`, `CharacterService.GetAlive` and the attributes `Stance` and `Flashlight`, `InteractionService.CanReach`, `RateLimit`, `Tell`, `Notice`, `Zones.Underground`, `CriticalCues` (id and expiry), `ReturnPad`, `tests/Run.luau`, `ClientRun`, `ChapterRun`, `SiteCheck`, `docs/m8_b1/route_check.luau`.

### New and changed code
| File | Responsibility |
|---|---|
| `src/server/Walker.luau` (moved) | Path computation with alternatives, following, end of path. Taken from `ListenerService` unchanged (A1, R6) |
| `src/server/Strike.luau` (moved) | Range, arc and clear-line geometry (A1, R6) |
| `src/server/Coats.luau` | Pure rules of the closet confrontation: what is visible, what she examines next. Spec (R9) |
| `src/server/Sight.luau` | Pure rules: distance, angle, stance, light → exposure. Spec |
| `src/server/MournerBrain.luau` | Pure state machine: errands, attention, hunt, memory of what she saw. Spec. **Shares nothing with `ListenerBrain`, which is not touched** |
| `Services/MournerService.luau` | Body, senses, movement, strike. API `Near`, `Hunting`, `Reset`, `Watching(player)` |
| `Services/HidingService.luau` | Closet occupancy; frees on death, disconnect and reset |
| `Services/HouseService.luau` | Front door, photograph, tidy signs. Night state, not chapter facts |
| `Config/Mourner.luau` | All values above. `Enabled = false`, Studio override `MournerEnabled`, as for the Listener |
| `Controllers/MournerController.luau` | Humming, steps, caption, sign |
| `Controllers/HidingController.luau` | View from inside a closet |
| `Services/NightTestService.luau`, `Config/NightTest.luau` | **Temporary:** objectives and playtest log. Removed after the gate |

Small edits: `RoundService` asks both monsters for `Near`, `Hunting` and `Reset`; `EquipmentService` gains `PutOut(player)`; `AudioBus` gains her group; both `Main` lists. **`ChapterService`, its facts and B2 progression do not change.**

### Required topics
| Topic | Design |
|---|---|
| Authority and sync | The server decides everything. Clients receive the model, one voice state and personal cues. Doors, photograph and closets are proximity prompts, so touch works without extra controls. Two small validated client-to-server messages are needed: "warning shown" (R2) and the rail position inside a closet (R9) |
| Death, return, disconnect | Existing paths. Leaving while hunted counts as death, as now. Returns keep the 40-stud clearance, now from her too |
| Reset | `Reset(seed)` does not yield: drops the activity, frees closets, restores door, photograph, chair and lamp |
| When she exists | Only while a living player is on the surface, and not from `evidence` onward, so the accepted B2 finale stays as it is |
| Navigation recovery | `Walker` retries, alternative goals and stuck window. An unreachable errand is skipped; repeated failure returns her to the front step while unseen. The door part uses `PathfindingModifier.PassThrough`, so a shut door never breaks a path |
| Surface and underground | Server ignores everyone below. Client mutes her group and hides sign and caption below ground, following the camera, so spectators match |
| Phone | Prompts only; one simulator check of prompts, sign and caption |
| Performance | Tick 0.1 s; three sight rays per player in her cone; lit-area test twice a second. Record server step time, rays and paths per second. Proposed limits: under 1 ms average step, 60 FPS on your PC in the 26 baseline places |

### The six contracts of #086
| Contract | Step 1 |
|---|---|
| One activity at a time | **Yes** |
| Breakable and protected routines | Breakable only. Protected waits for recognition |
| Melody data, signal state, device sessions, bedroom lamp state | **Wait for Step 2.** Nothing is built in advance |

### Place changes (WORKING copy only)
A new repeatable script `places/recovery/M8_C1A_Patch.luau` creates `ServerStorage.M8Night`: front door, 15 closet volumes with doors, chair, photograph, errand points, test objects, and the list of lamps to dim. The server copies them into the world, and dims those lamps, only when the feature is on (R6). Nothing in `Workspace` is edited. The rebuild scripts for `M8Blockout` and `M8Chapter` never touch this folder. Placeholder body: a tall dark figure of simple parts whose **head turns to what she attends to**. No animation, no final art.

---

## 5. Checkpoints

Each ends with specs, lint, format, its own checks, one verified save of M8_WORKING, one local commit and an updated `CURRENT_MILESTONE.md`.

| # | Content | Done when | Size |
|---|---|---|---|
| **C1a.0** Baseline | Read-only copy `UNSEALED_M8_C1A_BEFORE.rbxl`; load the listed skills; rerun specs; record a live Listener run (seeded) as reference | Hash equal; 219/219 | S |
| **C1a.1** Shared movement | Record the baseline scenarios, then move the reusable path and strike geometry out of `ListenerService` (R6) | Listener specs untouched and green; all scenarios equal within the recorded spread. **Otherwise revert and isolate** | M, risky |
| **C1a.2** She walks | Patch script, body, errands, door passage, reset | 30 min unattended without getting stuck; every place meant for her reached, cellar and upstairs included; safe rooms not reached; with everything off, `Workspace` equals B2 (R6) | M |
| **C1a.3** She sees | Sight, light, voice, warning, hunt, strike | No strike before the full warning in the log; first latency pass | L |
| **C1a.4** She can be survived | Reliable closets, search, hiding events (R3) | Unseen, still occupants survive every search. **Smallest useful prototype:** you are invited to play 15 minutes | M |
| **C1a.4b** Between the Coats | Closet confrontation behind its own switch (R9) | Automated check for blind strategies; two-client delay test. **You play it and decide: keep, refine once, or drop** | M to L |
| **C1a.5** She notices | Door, photograph, tidy signs | Each cause and each prevention works; nothing changes in view of a player | M |
| **C1a.6** Experiments | Perches, stairs, corners, windows (section 6) | Results table. **You choose the perch solution** | M |
| **C1a.7** Robustness | Two clients, lifecycle, latency, phone, performance, B2 regression | Section 8 | M |
| **C1a.8** Test build | Temporary objectives, log, chosen hum, notices switch, dry run | `UNSEALED_M8_C1A_NIGHT_CANDIDATE.rbxl`. **Stop: horror test** | M |

C1a.2 to C1a.4 together are the smallest version worth judging: a hunt without closets cannot be judged. I suggest a fresh session after C1a.4.

---

## 6. Experiments (results decide, not this plan)

| Question | Method | Measured |
|---|---|---|
| **Body and reach** | 5×9 first, against 4×8 and 5×10 | Doors, stairs, clipping, highest place she can strike |
| **Perches** | List every perch solo and with two. (a) Her reach: may solve those up to about 8 studs (tanks, truck, machines, cabinet). For pipe rack, porch roof and roofs, build (b) sliding snow and (c) shaking side by side, each with at least 3 s of warning | Longest safe time; whether it feels like the world or like a punishment |
| **Two-stair loop** | She remembers only which stair she saw you take. After a second circuit she stops and waits where she last saw you, and may be wrong. Same rule tried around the generator house and shed | Circuits before the loop ends; does it feel like cheating? |
| **Windows** | Switch: open, solid, only window 2 passable | Kiting routes and sightlines. Data for Step 2; nothing is settled |
| **Separated players** | Two clients: hall and upstairs, house and yard | Who is chosen, warning per player, how long a decoy works |

My expectation to test, not a decision: reach for low perches, snow for snowy roofs, shaking only where there is no snow.

---

## 7. The horror test

### Build
- **Off:** piano, recognition, break-in, E1, E11, Listener.
- **Temporary objective:** "Another way out" (R7). Observations go into shared notes; the run ends with one choice at the gatehouse board, and is never stretched.
- **Comparisons:** A5 on and off between runs; Between the Coats only if you kept it.
- **Notices:** each group plays part of the run with developer notices and objective line hidden. Captions and the humming sign always stay on: they are the fair warning.
- **Log:** errands, silences and causes, hunts, closets, light changes, door and photograph, deaths with the last 15 s, positions once a second. It says *what happened*. **It never judges whether the game is frightening.**

### Procedure
1. You play first and can stop the test there.
2. At least **two solo players and three groups**, uncoached, with the same introduction read to all.
3. Afterwards, in this order: "Tell me what happened." "Which moment do you remember?" "What did you do differently because of her?" "Why did you die?" Only then ask about the graphics and sound.
4. Compare the answers with the log. I prepare guide and forms; people play and speak.

**Practical limit:** solo tests run locally on your PC. Real co-op with separate people needs a private upload, which project rules forbid without your separate authorisation at the gate. Two windows run by one person are a technical test, not human evidence. Without co-op the gate stays open.

### Acceptance (diagnostic targets only; result classes in R8, your verdict decides)
| Criterion | Evidence |
|---|---|
| Independent frightening moments | At least two thirds of testers name one unprompted, from ordinary behaviour |
| She changes decisions | At least two changed plans per session, told by the player and visible in the log |
| Learnable, still uncertain | Fewer careless deaths later in the run; players still disagree about what she will do next |
| Fair deaths | At least three quarters of victims can say what gave them away. **No death without its full warning, ever** |
| Repeated encounters hold | On the third encounter at least half still stop, wait, reroute or put out the light |
| Exploration is tense | Named without being asked, in stretches where the log shows no hunt |

### Weak design, or only graybox?
| What we see | Meaning | Next |
|---|---|---|
| Did not notice silence, sign or change | Readability | Fix the signal and retest; not a verdict on the design |
| Noticed, changed plan, "but she looks like blocks" | Graybox limit | Passes; note for the art phase |
| Tense while unseen, flat once visible | Placeholder body | Repeat with her in shadow or at a distance |
| Noticed and understood, but nothing changed | **Design problem** | Change errands, openings or cost |
| First time good, third time routine | **Design problem** | Vary order, memory or consequences |
| Fear only from sudden death | **Fairness problem** | Stop and fix the warning |

If it stays ambiguous: the same tester plays five minutes with her absent and only the humming playing. If behaviour is the same with and without her, she does not matter yet.

### Stopping conditions
- Any strike without its full warning, or any B2 regression: stop and fix before going on. Any changed Listener result: revert the extraction (R6).
- An experiment without a good answer after two attempts: report options to you, do not invent a third mechanic.
- Horror test not passed: improve Step 1 and repeat. After two failed rounds I return with a diagnosis and options. **Step 2 does not start.**

---

## 8. Verification

| Area | Test | Evidence |
|---|---|---|
| Pure rules | New specs: sight, brain (states, warning before strike, no knowledge of unseen positions, target switch, hiding events, stair memory), closet occupancy, errand choice, Between the Coats with blind strategies | Automated |
| Existing behaviour | All 219 specs; `ChapterRun` and `ClientRun` with her off (identical to B2) and once with her on; one Listener run with him on | Automated, simulated input |
| Occupied rooms | Patrol, search and hunt in each room of each route (ROADMAP) | Simulated |
| Lifecycle | Death, disconnect and reset in every state and inside a closet; two players for one closet; everyone dead; new expedition during a hunt; late join | Two-client, networked |
| Latency | Normal, +150 and +300 ms with jitter through Studio's network settings, restored afterwards. Warning and wind-up measured **on the victim's screen** | Two-client, networked |
| Levels | Nothing seen, heard or captioned across surface and underground, spectators included | Simulated |
| Phone and performance | One simulator pass; 26 baseline places plus a hunt in the house | Simulated and measured |
| Four players | **Not tested in C1a.** Needs your approval, planned for phase D | — |

Never more than two clients. Every result is labelled simulated, networked or manual.

---

## 9. Risks

| Risk | Level | Mitigation |
|---|---|---|
| Moving Listener code changes him | High impact, low chance | Done first and alone, compared with a recorded run; revert and duplicate if it differs |
| Encounters too rare for a solo player on a large surface | Medium | Half of the errands are in or beside the house; log encounter rate; move errands |
| Placeholder body is funny instead of frightening | Medium | Darkness, slow head turn, silhouette; table in section 7 |
| Moving wind-up feels unfair under delay | Medium | Tested at C1a.3, before anything depends on it |
| No suitable hum | **Blocks the gate**, not the building | Captions and sign during development |
| No testers, or no co-op authorisation | Blocks the gate | Agree at C1a.4 at the latest |

---

## 10. How Step 2 follows (outline only, not authorised)

| Step 2 part | Builds on | Still needs |
|---|---|---|
| Recognition | State machine, errands, front door | Protected routine; decision on interrupting a hunt |
| Break-in | Search, closets, warning, window data | Separated-player rule, window 2 |
| E1, E11, garden sightings | Errands, head turn, light rules | Once-per-run conditions, bedroom lamp state |
| E4 | "Change only when unseen" from tidy signs | Cup props |
| Piano, hammers, duet, clues | `ChapterService` as it is | Melody data, device sessions, signal state, your melody |
| House playtest | Log, guide and method of section 7 | Notices hidden, new objectives |

No rework expected, because Step 1 has no temporary behaviour inside her brain: only `NightTestService` is thrown away.

---

## 11. Decisions

### A. Answered by you in #088A (A1 conditional, A4 revised, A5 as a comparison)
| # | Decision | Recommendation | If you say no |
|---|---|---|---|
| A1 | Move navigation and strike test out of `ListenerService`. His behaviour, brain and values stay the same and he stays disabled | **Yes** | I copy the code instead: his file stays untouched, but every later fix must be made twice |
| A2 | Temporary, reversible props in the working copy: front door, closet panels, chair, photograph; named lamps off | **Yes** | E3 and closets cannot be tested, and light has no meaning |
| A3 | Ordinary errands may enter the ground floor | **Yes** | She stays outside unless provoked, and the house feels empty |
| A4 | Revised: speed fading, moving wind-up and stair anticipation are compared experiments (R5); she remembers a person she saw hide, never a closet (R3) | **Yes, as revised** | Corner kiting stays open |
| A5 | She also falls silent while listening for him at gate and hut | **Yes, with a switch** | Silence always means danger: clearer, less uncertain |
| A6 | One verified save and one local commit per passed checkpoint. No push, publish or upload | **Yes**, as in B2 | I ask each time |

### B. The four open design questions (Option 2 agreed in principle in #088A; no permission to build Step 2)
| Question | Option 1: `M8_DESIGN` today | Option 2: #086 | Recommendation |
|---|---|---|---|
| What the piano reveals after a wrong attempt | Names the wrong bar. Clear, but the tune can be guessed note by note, so clues lose their value | Points only at a note the team already found but misplayed | **Option 2** |
| Her response to repeated mistakes | Her humming only stops. Safe, soon meaningless | She comes to see who is playing, with the full warning and a minimum gap between visits | **Option 2** |
| Repeated musical signals | A slow rewind limits them. Feels like a cooldown | The repeated signal leads her to whoever operates it. Risk: a lone operator at the hut needs a way out | **Option 2** for her in Step 2; for him in C2a |
| Piano diagnosis and `hammers` | A ticket says where they are; collecting completes it. Another fetch task | The piano shows *which* are missing, the ticket says where; the fact completes when they are **fitted**. Name and requirements unchanged | **Option 2** |

In C1a.0 I update `M8_DESIGN.md` §5, §6.3 to §6.6 and §9.4, marked "agreed in principle, #088A", with your conditions: fairness, no omniscience, progression contracts.

### C. Asked later, each once
1. **The temporary hum, before C1a.8.** Requirements: one real human voice, no words; one or two slowly drifting notes, clearly no tune and unlike any planned melody; mono, 8 to 20 s, seamless loop; can break off mid-phrase in about 0.15 s; recognisable when quiet, far away and in wind; free of rights problems. Easiest source: you or a friend hum into a phone. I will not synthesise it. Uploading it needs your go-ahead. Steps, door and closet reuse existing approved sounds where they fit; anything missing goes in the same request.
2. **The perch solution,** after playing C1a.6.
3. **The horror test:** testers, any private upload, and your verdict.

---

## 12. Out of scope
New rooms, final art, animation, melody, voices, cinematics; generator, locker, tape and seal redesign (C1b); underground and terminal; any change to how the Listener behaves; new input or audio frameworks; difficulty settings; a hidden director; more than two clients; push, publish, upload or cloud save.
