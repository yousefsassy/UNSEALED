# UNSEALED: M8 strategic plan (#077B), revision 2, for approval

## Context
The owner reset the direction on 2026-12-22: gameplay before graphics, and a complete playable Chapter 1 before more art. Session #077A audited the project and drafted parts of a plan. Session #077B finished it from handoff section 12.4, using eight new owner answers. The owner reviewed revision 1, broadly agreed, and asked for eight refinements plus preservation rules. **This is revision 2 with all of them included.** It is written to be read on its own, without the project files or any chat history.

**The handoff file was never created.** `docs/M8_STRATEGIC_HANDOFF_077A.md` does not exist, because #077A's documentation-only plan was never approved. Its full text survives in that session's plan file and was read in full, with the owner's three source texts. Nothing is lost; step 1 in section 10.5 creates the file.

**Baseline re-checked, unchanged:** Git HEAD `0cd8f51`, no change in `src/` or `tests/`, seven place hashes and six document hashes equal to the handoff. The audit was not repeated.

### Labels
| Label | Meaning |
|---|---|
| **[CONFIRMED]** | The owner decided it |
| **[DIRECTION]** | The owner's preferred creative direction; not canon |
| **[PROPOSAL]** | A narrative idea from Claude; not canon |
| **[DEFAULT]** | An untested mechanical starting point; expected to change in playtests |
| **[OPEN]** | Undecided |

Approving this plan accepts [DEFAULT] items as places to start testing. It does not make them, or any [PROPOSAL], final.

### What approving this plan does
| Authorises (M8-A only) | Does not authorise |
|---|---|
| Creating and preserving the documents in section 10.5, including one copy on the owner's Desktop | Any gameplay code or graybox (M8-B needs its own go-ahead) |
| The #076 closeout already accepted: checkpoint, promotion to `M7_WORKING`, backup | Push, publish, upload, cloud save |
| Creating the two M8 place checkpoints | Narrative canon |
| Two local commits and two verified backups on D: | Anything in M8-B or later |

### What changed in revision 2
| # | Refinement | Where |
|---|---|---|
| 1 | One fixed duet; only missing parts, clue places and paths vary | 5, 6.1, 6.2 |
| 2 | Evidence: team ownership compared with protected carrying; artifacts must gain real value | 7.2, 7.3 |
| 3 | All numbers are playtest parameters; recovery exploits evaluated | 8.2, 8.3 |
| 4 | One active hunter is a first step, not a permanent rule | 7.6 |
| 5 | A small cosmetic set is considered before the first public release | 10.4 |
| 6 | Story never depends on hearing, chat, timing or being present | 6.8 |
| 7 | Route checks are preliminary until the real graybox | 7.5 |
| 8 | A second backup covers the final documents and new checkpoints | 10.5 |

---

## 1. Honest assessment
- **What exists is a strong technical slice, not yet a game:** six rooms, one puzzle, one monster, about one minute of play. The wire puzzle has only 6 possible answers once its two given pairs are used, the security terminal is a stub, and artifacts are only labels.
- **What is valuable:** server-authoritative code, tested pure rules, seeded randomness, the Listener's brain and fair warnings, spectating, checkpoint discipline.
- **What is missing:** the surface, items, batteries, clues, objectives, checkpoints, hiding, catches, a second monster, story delivery, lobby, saving.
- **The owner's friends were right.** Since M6 closed, 5 code files changed and 730 documentation, asset and place files did.

### Where Claude pushes back
1. **M8 is large.** The melody sequence, a new monster, the vault act and a changing escape are each a feature set. The surface act (M8-C1) is the real test. If friends do not enjoy it, stop and fix it before building underground.
2. **The reunion needs quiet, and four friends on a call are not quiet.** Keep it short (first guess under 60 seconds), and let the exit open while it plays, so watching is a choice.
3. **A collection only works if its items mean something.** Artifacts have no effect today. Section 7.3 sets a rule for that.
4. **Each inspiration should give one lesson, not one system.**
5. **A fixed tune can be remembered.** Keeping the duet the same is right for the story, but returning players will know it. Section 6.2 keeps the act worth playing.

---

## 2. Decision register

### 2.1 Confirmed in #077A
1. Gameplay before polish; complete expeditions before perfect rooms; graybox before art; human playtests before expensive work; reusable systems.
2. M7's remaining art and vault polish are suspended, not completed. All useful work and approved checkpoints are kept.
3. Identity: an original narrative-driven cooperative survival horror game for 1 to 4 players. Not primarily an extraction shooter.
4. Inspirations are principles only (The Mimic, Outlast Trials, Resident Evil, Silent Hill). Never copy worlds, characters, maps or assets.
5. Structure: safe social lobby, surface, seal, descent, expanded facility, finale, escape, lobby, later expeditions.
6. The surface is a substantial playable area. The existing facility is one sector of a larger chapter.
7. Players arrive almost unequipped. A flashlight does not guarantee working batteries.
8. Content: logical keys, locked areas, wall riddles, documents, investigation, mechanical and electrical puzzles, connected chains, hidden discoveries, co-op problem solving, monsters throughout. Difficulty comes from reasoning, never arbitrary answers or fetch quests.
9. A minimal objective overlay that never reveals solutions.
10. The protagonists are former employees investigating the company.
11. Each monster has an identity, history and purpose. Players should feel fear and understanding together.
12. A distinct surface monster that cannot follow underground. The Listener stays an important underground threat.
13. Catches are instantly lethal, with a unique face-reveal screamer per monster. Otherwise no constant jump scares or event spam.
14. Shared team reserve as the first death prototype; numbers provisional.
15. The vault always holds guaranteed evidence. Story progress never depends on random loot. The random artifact system is kept.
16. Opening the vault starts a distinct final act. The map is never randomly rearranged as a whole.
17. Every escape scenario must be solvable, navigable and fair for 1 to 4 players.
18. #076 is accepted; its closeout follows approval of this plan.
19. Never sell recovery credits or revives.
20. No invented map size or playtime target. The full economy, final audio, animation and cinematics come later.
21. The mythology is not final.

### 2.2 Confirmed in #077B
1. Story foundation: **The Undelivered Message**. Details stay provisional.
2. The Mourner hunts by **sight and disturbed things**. M8 builds sight, movement, flashlight exposure, search, hiding and melody counterplay, plus one or two disturbances. Ordinary noise belongs to the Listener.
3. **Closets are the primary reliable survival tool.** Sprinting helps reach safety but never allows endless loops. She cannot be permanently defeated.
4. The melody is a **duet**, essential to surface progress but **not a password**: it works through her. The seal still needs power, access and a release procedure.
5. **The duet stays the same in every expedition.** Missing portions, clue locations and investigation paths vary.
6. **M8 must contain:** the underground investigation and vault, a changed escape, the return to the surface, the broadcast of his message, a recognisable response from her, and a final escape. The Listener's surface arrival is prototyped after successful playtests of the earlier acts.
7. **The full four-phase finale stays the goal for the finished Chapter 1.** No killing either monster. Their fate stays ambiguous.
8. **Space:** six surface places, the Records Archive and a substantial Listening Gallery. Connections are reserved for a bunkhouse and a pump plant. No permanent size limit.
9. **Artifacts:** optional physical carrying is kept. One shared complication is enough for M8; eventual artifacts must have meaningful narrative, collection or gameplay value.
10. **All balancing numbers are provisional playtest parameters.**
11. **One active hunter** is acceptable for the first dual-monster prototype only.
12. **Story progress never depends** on hearing alone, mandatory chat, precise musical timing or witnessing every scripted event.
13. **Route checks are preliminary** until validated in the graybox. Lethal encounters are revalidated under realistic latency.
14. **After M8:** small lobby, parties and saving first; then chapter art and audio; then release readiness.
15. **Devices:** M8 is accepted on desktop, with touch-ready design and light phone-simulator checks for each new interaction type. Mobile is required for release.
16. **Standing priority:** a replayable game with three loops, earned progress and optional cosmetics. No paid survival advantages, revives or random rewards. A small set of earned and optional premium cosmetics may come before the first public release; the complete economy and extensive shop come later.

**Two directions pull against each other; the reading used here [DEFAULT]:** "she stays outside the house" and "she enters the room and notices something is different". She never enters on her normal patrol. She enters only for a reason: the first wrong melody, a disturbance she has actually seen, or the recognition scene.

---

## 3. Narrative foundation: The Undelivered Message
**[DIRECTION] for the premise; every detail below is a [PROPOSAL].**

**One sentence:** *he listens for her, she watches for him, and the company kept from each of them what the other had said.*

1. He was the station's senior listener. Whenever he set off home, he sent his half of their tune over the station line. She answered on the piano, lit the lamp and unlocked his workroom.
2. The substance below began changing the staff. He objected in writing three times. **The company ordered the work to continue.**
3. He sealed the facility from inside and destroyed the lower release, so nothing below could ever open it. That was his sacrifice: he gave up his own way out.
4. He recorded a full account and locked it in the vault, then sent one short message up the line: where the reel was, that the surface release must be destroyed, and a goodbye to her.
5. **The company erased the message from the log,** told her he had deserted, and left the line open because her nights listening to it were useful data. Through that line, the substance reached her too.
6. She still waits where he would come home. He still listens for her voice, and every sound that is not hers is an intruder.

### Why the seal can be reopened without making him foolish (the owner's concern)
| Question | Answer |
|---|---|
| Why does a surface release exist? | It is a rescue barrier. Regulations require one release on each side. He could only destroy his own. |
| Why was it never destroyed? | He asked for exactly that. The company hid the request. |
| Why could the company not open it? | It needs station power, the keeper's key **and his release card**. The card is locked in his workroom, and only she has that key. They told her he deserted, hoping she would hand over his papers. She refused, and no recovery team since has returned. |
| What does the melody do? | It is not in the seal at all. She hears him coming home and does what she always did: she unlocks his door. |
| Why would the players open it? | The card itself says to leave it shut. But a second facility is running the same experiment now, and only his reel proves it. They break one containment to stop another. |
| Why does opening it not free him at once? | There are two barriers. The lift closes the seal behind the players. Only opening the **vault** breaks the inner one, and its exhaust dampers open automatically. A sign says so early on. |

So his sacrifice held for as long as nobody came. The players undo it knowingly, and the finale is the price. *Some things were never meant to be opened.*

- **Why she never goes below:** she does not know he is there. The company told her he left by the road, so she never leaves the sight of house and road. A lie holds her, not a magic wall.
- **The evidence:** the reel (his message) and the case file (his objections, the refusals, dead staff listed as "transferred", and an equipment transfer to a **second facility**). That is the link to Chapter 2.
- **The melody's meaning [DIRECTION]:** hope on the surface; grief, memory and danger underground; truth, recognition and reunion in the finale.
- **Alternatives kept on record:** *The Abandoned Shift* (the company seals the night shift in alive and records what happens). *The First Subject* (she was the first test subject, he signed the approval, and what walks above may only be a recording of her).
- **[OPEN]** names, dates, how the substance works, whether the players once helped in the cover-up, what answers from the second facility, the couple's final fate (deliberately unresolved).

---

## 4. World graph
**[CONFIRMED] places; [DEFAULT] layout and connections.**
```
SURFACE (night, snow): the Mourner
  Road and gate -- GATEHOUSE (start, safe room, staff lockers, keeper's key)
                      |          \
      culvert* -------+         YARD (hub, exposed) --- links to every place except the mirrors
        |                        |
  GENERATOR HOUSE          RESIDENCE (piano, bedroom, parlour, locked workroom; front, back, cellar ways)
  (plant, workshop)              |
        |                        |
      lane*                SIGNALS HUT (tone sender, logs, loudspeakers)
        |                        |
  LIFT HEADWORKS: SEAL --- SOUND MIRRORS (inscription, exposed; exhaust shaft comes up here)
        |
UNDERGROUND: the Listener
  LANDING [exists] ---- CORRIDOR [exists] ---- RECORDS ARCHIVE (new, safe room)
     |                   |        \
     | passage*     POWER ROOM     ANTECHAMBER [exists, terminal] ---- VAULT [exists]
     |               [exists]            |
  LISTENING GALLERY (new) ---- SERVICE TUNNEL [exists] (also joins the Power Room)
     '-- exhaust shaft up to the sound mirrors
* = shortcut the players open.   Reserved: bunkhouse off the gatehouse, pump plant off the tunnel.
```
- Each place needs a job in gameplay, story, threat or progress, more than one way in where possible, and hiding places. No long empty walks, no identical puzzle rooms.
- **The Listening Gallery** is a substantial place: his workstation, large listening horns with bearings, a silent room that swallows sound (a brief refuge from the Listener), a horn hall that amplifies it, and the exhaust shaft.
- **Preliminary paper check:** once the shortcuts are open, a monster holding any single surface place does not block the way out or the final return. Before the culvert opens, the generator house can only be reached across the yard, so **the culvert should open early**. See 7.5 for what this check does not prove.

---

## 5. Puzzle dependency graph [DEFAULT]
```
Gatehouse -> flashlight, first battery, station map, keeper's key (roster + locker inscription)
 |-- POWER   Generator house: read the gauge plate, set valves, then the breaker -> powers signals and headworks
 |-- HIS CALL (4 notes)   Signals hut, needs POWER: his line is blacked out in the official log,
 |                        but the punched tape in the machine still holds it. Set the line to the residence
 |-- PIANO HAMMERS        two keys are dead; a repair ticket in the house says where the hammers went
 '-- HER ANSWER (4 notes) the score shows two; the other two are found in two of three places:
                          sound mirror inscription | back of a photograph in his bedroom cabinet | her songbook
DUET -> she recognises it -> she opens his WORKROOM -> RELEASE CARD + MUSIC BOX
SEAL = station power + keeper's key + the card's lever order          -> CHECKPOINT, descent
Landing -> Power Room wiring (its two known pairs become documents)   -> loud, wakes the Listener
Terminal: two circuits for three uses (Records door, Gallery door, corridor lights)
 |-- RECORDS ARCHIVE  staff number -> index card -> case file: clearance A + his refused objections. CHECKPOINT
 '-- LISTENING GALLERY  match the station map's bearing to the right horn -> hear her through the line -> clearance B
VAULT = power + A + B -> evidence (guaranteed) + one optional artifact -> FINAL ACT
Altered facility -> surface -> broadcast at the Signals hut -> gate opens -> escape
```
- **Preliminary paper check:** every step can be reached, there are no loops, and the flashlight, batteries and music box are never required, so losing them cannot end a run.
- **The two circuits** make a real decision (dark corridor, or one door at a time) and never force half the team to wait. Doors always open from inside.
- **Fixed in every run:** the duet, the map, all essential story.
- **Varies by seed:** which two of her notes are missing, which two of three places hold them, where the hammers are, codes, lockers, item and battery spots, escape state, optional artifact and discoveries. The melody part alone has 108 layouts, none of them circular.

---

## 6. The melody sequence and the Mourner
**[DIRECTION] for the sequence; [DEFAULT] for its rules.**

### 6.1 Sequence
1. Her humming is heard across the compound. It is the players' distance gauge: near, far, or **stopped**. A small on-screen sign and caption say the same.
2. They find the piano, the incomplete score, an empty music-box case and a locked door without a handle on their side. She visibly wears its key.
3. They can try the piano at any time. Eight keys, each with a shape and a number. Fewer than four notes only makes her humming falter, which teaches safely that she hears it.
4. They rebuild his call at the Signals hut. From then on the call can be sent to the house receiver, which draws her to the window. That is the **first music tool: a lure**, with a cooldown.
5. They restore the piano and complete her answer. With his call set to repeat, one player can perform the whole duet alone; two can split it between hut and house. **Only the order of notes counts, never rhythm or speed.**
6. **Recognition.** She stops and comes in by the front door, slowly, as his wife. She lights the lamp, unlocks the workroom, waits at the window, then leaves humming the whole tune. She cannot hunt during it, and players keep full control.
7. The workroom holds the card and the music box, **already repaired: it was to be her present** [PROPOSAL].

### 6.2 One duet, many investigations
The tune, its notes and its symbols never change, so players recognise it on the piano, in her humming, underground, in the music box and in the finale. That means returning players may know the answer by heart. The rules for that:
- **Knowing it is earned mastery, not cheating.** The piano never refuses a correct duet because a clue was not read.
- **Memory cannot replace physical work.** Each run still needs power, the line set to the house, and the missing hammers, whose place changes. The dead keys make no sound, so the duet cannot be played without them.
- **Skipped places still pay.** Unread clue spots keep optional documents, batteries and archive discoveries.
- **To test:** does the surface act stay tense on a third run by the same group? If not, vary the investigation more, never the tune.

### 6.3 What a wrong attempt does
| Situation | Response |
|---|---|
| First wrong attempt (or her half without his call) | **Authored, once per run:** the piano closes itself, silence, a pause, her figure at the window, she breaks in and searches |
| Again soon after | Her humming stops for a few seconds. Nothing more |
| She is far away | Walks over, listens at the wall, leaves |
| She is near | Looks in at the window; enters only if she sees someone or a light |
| Repeated failures | She stays closer to the house for a while. Break-ins are always spaced apart |

The piano says in text which bar broke the tune. If a group gets it right first time, the break-in never happens and recognition is their memorable moment. Do not force it.

### 6.4 Her rules
- **Seeing:** an exposure meter fills only with a clear line of sight. Crouching in the dark fills it slowly from close by; walking, sprinting and above all a lit flashlight fill it from further away. The server decides everything. She never knows what she has not seen.
- **Always a warning:** silence comes before she can strike, with a caption and a visual sign.
- **Chase:** she starts slower than a sprint and grows faster while she keeps you in sight, so a run reaches a closet but cannot loop forever. No stamina bar, so that existing decision stands. Breaking sight resets it.
- **States:** Routine, Alerted (silent), Approach, Search, Hunt, Return, and Recognition as an ordered routine.
- **Two disturbances in M8:** (1) the front door left open: she sees it, closes it and searches; (2) the photograph missing: she stands at the cabinet, then searches. **Closing the door and putting the photograph back prevents both.** Respect is the counterplay.

### 6.5 Hiding
- One player per closet, tracked by the server. Entering unseen always works, and she never checks closets at random.
- Entering while she watches does not hide you, and a caption says so. Your flashlight goes out inside.
- The residence has more closets than players, other places have one or two, and every room has two ways out.
- Closets do nothing against hearing: a slammed door is a sound the Listener can follow.

### 6.6 The music box: one object, two meanings
| | The Mourner | The Listener |
|---|---|---|
| Meaning [PROPOSAL] | The present he never gave her | Her tune, but played by a machine |
| Effect | Stops hunting for a while and follows it calmly | Comes to it and stands listening |
| Price | It rewinds slowly | He now knows where you are, then turns agitated (settings that already exist) |

One per team, reusable, rewound by hand (noisy). If lost, it returns to the workroom.

### 6.7 Walkthroughs
- **Solo:** set his call to repeat, cross the yard while she answers at the window, use a closet if it goes wrong. Nothing needs a second person.
- **Four players:** power, hut, mirrors and residence in parallel, with one lookout. More hands also mean more light and more open doors.

### 6.8 Nobody can miss the story [CONFIRMED principle, DEFAULT methods]
**Rule: every essential fact leaves a permanent trace that any player can find later, in text or image.** A scene makes it memorable; the trace makes it certain.

| Moment | If you missed it, could not hear it, or were dead |
|---|---|
| Humming, silence, approach | Caption and visual sign |
| Recognition | The workroom stands open, the lamp is lit, the journal notes that she opened his door |
| His erased message | The altered log and the punched tape can be read side by side |
| His line to the house, underground | Printed on the recorder's paper strip |
| The broadcast | Full captions live, then the whole transcript in the journal and on the results screen |
| The reunion | Captions name whose half is sounding; the results screen records that both halves were answered |

- Notes are shapes and numbers. No pitch, rhythm or timing is ever tested.
- No step depends on chat or voice. Shared journal, shared puzzle state and a simple point-here signal replace it.
- Spectators and late rejoiners see the same journal.

---

## 7. Vault, evidence, escape and finale

### 7.1 Vault comparison
| Design | Reuses | Solo / four players | Verdict |
|---|---|---|---|
| **V1 Clearance vault + the reel** | Door, opening, roll, carrying | Equal | **Recommended for M8** |
| V2 Quarantine cells, each a separate risk | Partly | Favours groups | Best later expansion |
| V3 Recording played inside the vault | Little | Waiting under threat | Its strength moves to the broadcast |

### 7.2 Primary evidence: how it is carried
| | A. Automatic team ownership | B. Plain carrying (as artifacts today) | **C. Protected carrying** |
|---|---|---|---|
| What players do | Touch it once; it is theirs | One carrier; drops where they fall | One carrier, visible to all, can hand it over or set it down |
| Physical meaning | None; it becomes a checkbox | Full | Full |
| Softlock risk | None | Real: lost in snow, or gone with a disconnect | None by rule, see below |
| Reuse | New flag | Existing code | Existing carrying and drop code, plus one safe-return rule that the music box needs anyway |
| Solo | Fine | Blocks the artifact, which needs the same hands | Fine: the case hangs on a strap, so hands stay free for the artifact |

**Recommended [DEFAULT]: C.** Protections:
1. Taking the case records a permanent fact. What the team **learned** and the final act can never be undone.
2. **Carrier dies or disconnects:** the case drops at the last valid floor, as artifacts do now.
3. **No valid floor, or nobody can reach it, or it lies untouched too long:** it returns to the last secured checkpoint. Nobody has to search for it.
4. **Full wipe:** the case returns to the checkpoint with the team.
5. **Lift and gate** do not leave without it. This is today's tested extraction rule, reused.
6. **During the broadcast** it sits in the machine; afterwards it returns to a carrier or waits beside the machine, always reachable.
7. No speed or noise penalty in M8, so it is a responsibility, not a punishment.

If playtests show it is a chore, switch to A; the rest of the chapter does not change.

### 7.3 Optional artifacts
- **M8:** today's roll, tiers and one-carrier system, unchanged. **One shared complication:** it gives off a sound at intervals, more often for rarer ones. Taking it is always a choice, and leaving it never costs story.
- **Rule for later [CONFIRMED]:** no artifact reaches a public release as only a label. Each must have at least one of these:

| Value | Example of what it could be [PROPOSAL] |
|---|---|
| Narrative | The Whispering Radio carries a fragment of the station line |
| Collection | Sets in the Evidence Archive that complete a case or unlock an earned cosmetic |
| Gameplay | A benefit with a cost, as the design document already lists for Blind Eye or Broken Clock |

Never a paid roll, never a required grind, never a gate to the story.

### 7.4 Three escape states [DEFAULT], chosen by seed when the evidence is taken
| State | What changes | Exit | Routes from the vault (paper) |
|---|---|---|---|
| **Blackout** | Main lights fail; emergency lights only | Lift | 4 routes, no unavoidable room |
| **Lockdown** | Antechamber-corridor shutter closes | Lift | 2 routes; the tunnel is unavoidable, so the Listener never patrols it in this state |
| **Venting** | Lift is dead; exhaust shaft opens | Shaft, up to the sound mirrors | 4 routes, no unavoidable room |

- On paper no room is cut off, and the evidence case can reach the exit from every room, in every state. **This holds only if, when the final act starts, every powered door fails open and every shortcut (gallery passage, culvert, lane) is forced open,** whether or not the players had opened it.
- An earlier draft failed this check: one monster could block the only way out in Lockdown. The passage from the gallery to the landing fixes it.
- On the surface, the link between mirrors and signals hut must never be the one that is blocked.
- States are plain data. No general Event Director in M8; this data is its foundation.

### 7.5 What the route checks do not prove
**All route results in this plan are preliminary.** They come from a simple graph on paper: no walls, no navigation, no monsters that move, no time. They count as validated only after these checks in the real graybox:

| Check | When |
|---|---|
| Navigation: both monsters and players can walk every route; no gaps, traps or unreachable floors | B1 |
| Every state with doors, shutters and shortcuts actually set, driven by an automated run | B2, C3a |
| Occupied rooms: a monster patrolling, searching or hunting in each room of each route | C1, C2, C3a |
| Split parties: players on both sides of every shutter; one below while others surface | C3a |
| Deaths, wipes, returns, disconnects and rejoins at every step, including the evidence carrier | B2, C3a, D |
| Lethal encounters under realistic latency: normal, +150 ms, +300 ms, with jitter. Every catch must still give its full warning on the victim's screen | C1, C2, D |
| Real people, uncoached, solo to four | C1 onward |

A route that fails is changed in the layout or the escape data, not excused.

### 7.6 The finale
| Phase | Finished Chapter 1 [DIRECTION] | Required in M8 | Added after playtests pass (C3b) |
|---|---|---|---|
| 1 The Return | Changed compound, her silence, a sound from the shaft, he emerges | Everything except his body. She stands silent, facing the shaft: she hears something below | He climbs out |
| 2 Two Threats | Both monsters, opposite rules | Reach the hut past her alone | Both, with one active hunter at a time |
| 3 The Message | His reel plays over the whole compound | Yes, with captions. She stops hunting | He goes still too |
| 4 One Last Response | Silence, her half, his half, the duet, the escape | **She hums her half, and his answer comes up the shaft from below** | He answers on the surface |

- **M8 therefore keeps the emotional centre without the riskiest scene.** His voice from below costs one sound and one caption.
- **Agency:** the broadcast also powers the gate, which takes about as long to open as the message lasts. Players can stay and watch, or leave. A memory appears as light and silhouettes on the sound mirrors; nobody's camera is taken.
- **Foreshadowing him:** her humming comes faintly down the shaft into the gallery; a sign explains the automatic dampers; warm air and a tapping sound rise at the mirrors early on.
- **Ending [PROPOSAL]:** the gate closes, two voices, then silence. Nothing explained. The station line rings: another facility is calling.

**One active hunter is only the first step.** It is a setting, not a law in the code. After C3b works, compare these with real players:
| Step | Threat | Allowed only if |
|---|---|---|
| 1 (first prototype) | One hunts; the other may investigate but not strike | Always the starting point |
| 2 | Both hunt, but different players | Each hunted player has a clear counter: a closet from her, silence from him |
| 3 | Both pressure the same area, coordinated | A route or tool answers both rules, solo and with four, and testers call their deaths fair |

Keep the highest step that testers find frightening and fair.

---

## 8. Death and recovery
**[CONFIRMED] shared reserve prototype; [DEFAULT] everything below.**

### 8.1 The rule
- A catch is lethal, then the screamer, then spectating. After a delay, **one charge brings back everyone who is waiting** at the last secured checkpoint. When the reserve is empty, death is final, and a wipe then fails the expedition.
- **A full wipe is the same rule with the same delay.** It can never be charged twice.
- **Never beside a monster:** checkpoint rooms are closed to monsters. If one is close outside, the return waits, then uses an older checkpoint.
- **Checkpoints:** gatehouse, seal and landing, Records Archive, then the point where the team surfaces.
- **Consequences:** time, a charge, and your spare batteries stay where you fell. Key items belong to the team; evidence follows 7.2; the artifact drops at the last valid floor.
- **Nightmare** later could mean an empty reserve from the start.

### 8.2 Can players exploit shared recovery?
| Exploit | Finding | Rule |
|---|---|---|
| Dying together to save charges | Charging per person **rewards** it: with three dead, a deliberate wipe would save two charges. One charge for everyone waiting removes that reward | Group charge |
| Last survivor dies to end the wait | Revision 1 gave wipes a shorter wait, which rewarded this. **Corrected** | Same delay for a wipe |
| Second player dies just before the return to ride along free | Possible. Gain: a free trip to the checkpoint. Cost: spare batteries and position | Accept, record how often, then decide |
| Dying to be carried **forward** when one runner secures the next checkpoint | Possible, and most tempting in the escape | A checkpoint is secured only when all living, unhunted players are there. Test for it |
| Disconnecting to escape a catch | Revision 1 allowed one free rejoin each, so four players could turn 3 returns into 7. **Corrected** | Leaving while hunted counts as a death; leaving safely gives a free rejoin at the checkpoint |
| Griefing by repeated deaths | With a limit of two triggered returns, one player can still burn two of three charges | Limit is a parameter (1 or 2) and the wait grows each time. Solo is not limited. Matters more once strangers can join (M9) |

M8 tests **group charge** against **per-person charge** with real groups before this is settled.

### 8.3 Playtest parameters
Nothing here is a design decision. Every value sits in a config file, and each playtest records what the last column asks.

| Parameter | First guess | What would change it |
|---|---|---|
| Reserve size | 3 for every party size (in a rough simulation, scaling by party size hurt solo players) | Share of groups failing, by party size |
| Return delay | About 40 s | Whether dead players stop watching or leave |
| Triggered returns per player | 2 in a group | Griefing, or weak players left out |
| Mourner chase | Starts below sprint speed (17 against 20), rises to 23 in about 10 s; a caught sprinter lasts 12 to 18 s by calculation | Whether players reach closets; whether loops appear |
| Warning before a strike | At least 3 s, as the Listener has now | Deaths that testers call unfair, at each latency |
| Lethal strike wind-up | Longer than today's 0.8 s | Same, at +300 ms |
| Pause before the break-in | About 8 s | Whether players reach a closet |
| Music box on her / on him | About 10 s / about 8 s | Whether it feels like a stun gun |
| Rewind and lure cooldown | About 60 to 90 s | Whether it becomes the only tactic |
| Battery life and number | Set in B2 | Whether batteries feel like pressure or errands |
| Artifact sound interval by tier | Set in C2 | Whether anyone takes the risk |
| Broadcast and gate time | Under 60 s, equal | Whether players stay for the reunion |

---

## 9. Architecture, systems, risks

### 9.1 What must be right now, so the reunion never forces a rebuild
1. **Acts are chapter facts, not round phases.** The phase graph in `src/server/Expedition.luau` stays as it is. The finale becomes facts such as `evidence`, `surfaced`, `broadcast`, `answered`, `gate`. Adding him later adds a fact and a routine.
2. **The lift becomes transport; the gate becomes the exit.** Both reuse today's tested eligibility rule: ready, the case with a living carrier, everyone living aboard.
3. **Dead is no longer final.** One new allowed step, Dead to Alive, only through a return. `Outcome` reports failure only when the reserve is empty.
4. **Monsters accept an ordered routine** (walk to markers, hold, ignore senses, cannot strike). Built for the recognition scene in C1, so it is proven long before the finale needs it.
5. **No monster is tied to a zone in code.** The Listener's single `SafeZoneRoom` and fixed room list become data. Each brain starts a hunt in one place, where the hunter limit is a setting that can be raised later (7.6).
6. **The melody is stored once, as two separate halves,** each with a sound, a caption and a visual sign.
7. **Results carry a unique run id and the facts found.** M9 saves from that one record, which prevents duplicate rewards.

### 9.2 Existing systems
| Reuse as is | Extend | Split or replace |
|---|---|---|
| Boot, Remote, RateLimit, RoundState, CharacterService, seeds, ArtifactRoll, ListenerCueTwin, CriticalCues, AudioBus | InteractionService, VaultService (evidence case), NoiseService (zones, quiet and loud rooms), DropSpot (surface floors), RoundService and Expedition, flashlight (ownership, charge), spectating (stream around the watched player), Results | ListenerService: share movement and strike checks with the Mourner. TaskService: share its panel pattern when the piano is built. The terminal's `Activate` stub: replace |

### 9.3 Minimum new systems for M8
Chapter facts and nodes (doors, objective, checkpoints and the softlock test all read one data file) · items in three classes (team, one-carrier with safe return, personal), no grid inventory · locks · shared journal · objective line that gets more specific after a long stall but never gives the answer · panels · zones · the Mourner · hiding · returns and checkpoints · escape states · playtest log (time of each fact, deaths, returns and who triggered them, idle time).

**Out of M8:** lobby, saving, archive, shop, cosmetics, difficulty modes, procedural maps, instability meter, general director, final audio, animation, cinematics and models, mobile optimisation, new Roblox input or audio frameworks.

### 9.4 Softlock and fairness list
| Case | Rule |
|---|---|
| Piano player dies or leaves | Panel frees itself; progress belongs to the team |
| Hammers, key or card holder leaves | Team items; never held by one person |
| She gets stuck on the way to the workroom | After a time, unseen, she is placed at the porch; the door opens in any case |
| Wipe during recognition or broadcast | The fact is already recorded; it is not repeated or lost |
| Player leaves inside a closet, or with the photograph | Closet freed; photograph returns to the cabinet |
| Evidence case dropped anywhere | Section 7.2 |
| Terminal power switched while someone is inside | Doors always open from inside |
| All batteries used | Every required puzzle has its own light |
| One player refuses to board the lift or gate | Blocks the team today; test, and add a long final countdown if it happens |
| Someone cannot hear, or chat is off | Section 6.8 |

### 9.5 Risks
| Risk | Answer |
|---|---|
| **Technical:** returns and rejoin touch the most delicate tested code | Build first (M8-B2), pure rules and specs before content |
| **Technical:** 31 of 32 lights already used; night exterior and interior need different lighting | Budgets per zone; only the current zone is lit on each client |
| **Technical:** the paper routes fail in real space | Section 7.5, early and coarse |
| **Multiplayer:** this PC cannot run four clients | The owner and friends in a private place; each upload separately authorised, scripts checked first |
| **Latency:** at +300 ms the Listener's strike warning shrinks to about 0.47 s, now lethal | Longer wind-up, revalidated at three latency levels |
| **Narrative:** players never understand the couple | Testers must say who they were. Fix with clearer clues, not more text |
| **Narrative:** the reunion feels like a stun | Test it as sound and simple figures first. If it does not move people then, animation will not save it |
| **Replay:** a fixed tune makes the surface act routine | Section 6.2; test with a group on its third run |
| **Scope:** M8 grows without end | Cut in this order: second disturbance, artifact complication, Lockdown state. **Never cut:** the melody sequence, returns, the broadcast |

### 9.6 M7 obligations: suspended, not done
Vault room art and the older vault polish list; machinery audio (needs real licensed recordings, synthesised ones were rejected) and soundscape; final validation with 3 to 4 players, real two-way latency and jitter, switching between two living agents while spectating, cold asset cache, client memory and a full spec rerun; hunts and vault on the final lighting; the conduit strip visible to spectators (G6); the flashlight at low graphics quality; teammates' flashlights staying level; a hunt that once failed to start; unexplained memory growth of about 7 MB over five resets; the owner's visual reviews of M2 and M3; mobile.

---

## 10. Milestones, acceptance, documentation

### 10.1 M8 phases (one or more fresh sessions each)
| Phase | Content | Gate |
|---|---|---|
| **M8-A** | Documentation and #076 closeout (10.5) | This approval |
| **M8-B1** | Coarse, disposable blockout of the whole chapter, both exits; navigation checks | The owner walks it end to end |
| **M8-B2** | Chapter facts, items, locks, journal, objective, checkpoints and returns, zones | Chapter completable without monsters; graph, return and evidence specs pass |
| **M8-C1** | Surface act: full melody sequence, the Mourner, hiding | Friends play it uncoached, solo and together |
| **M8-C2** | Underground act: Archive, Gallery, terminal, vault, Listener changes | Same |
| **M8-C3a** | Three escape states, return, broadcast, her response, gate | Same; M8's mandatory content is complete |
| **M8-C3b** | The Listener on the surface, two threats, the full reunion in placeholders | Only if C1 to C3a pass; not required for M8 |
| **M8-D** | Whole chapter: solo, real 2 and 4 players, latency, softlocks, unfamiliar groups | M8 exit |

This replaces "whole graybox, then all systems, then testing". People play from C1 on. After uncoached playtests, decide whether the map needs more places, and expand only for a demonstrated purpose.

### 10.2 M8 acceptance criteria
1. Unassisted people finish arrival to escape, solo and co-op, without debug tools.
2. An automated test in the real graybox finds no softlock in any allowed order or escape state, including deaths, lost carriers, split parties and disconnects.
3. The Mourner's and the Listener's rules are clearly different, and she never goes below.
4. Returns, wipes, an empty reserve, rejoin and three resets in a row behave correctly, with one charge per return.
5. The melody and every essential story fact can be completed and understood with the sound off, without chat, and after missing a scripted scene.
6. The message is broadcast, she responds recognisably, and the players escape with the evidence.
7. A real four-player run is completed.
8. Several unfamiliar groups play uncoached; time, confusion, idle time, deaths and returns are recorded as diagnosis, not targets.
9. Testers can say who the Mourner and the Listener were.
10. Lethal encounters keep their full warning at realistic latency.
11. Existing specs pass, desktop frame rate holds in the worst view, and the piano, journal, items, hiding and terminal each pass one phone-simulator check.

### 10.3 After M8 [CONFIRMED order, numbering subject to approval]
| # | Milestone | Content |
|---|---|---|
| M9 | Game infrastructure | Plain safe lobby, parties to four, expedition selection, travel both ways, saved progress, unlocks, basic Evidence Archive, extensible reward records. Player data already has room for owned cosmetics. No shop |
| M10 | Chapter 1 production | Suspended M7 art in the new layout, entities, animation, cinematics, original music, sound, full finale. Also the first few cosmetics, if approved |
| M11 | Release readiness | Mobile, four players, latency, performance, progress integrity, accessibility, maturity rating, permissions, uncoached playtests. **Decision point: the cosmetic set for the first public release** |
| M12+ | Growth | Chapter 2 production, wider customisation, the complete economy and shop, mastery and challenge modes, further replay features |

- **Kept only during a run:** keys, batteries, music box, puzzle state, reserve, checkpoint. **Saved to the account:** chapters finished, evidence and artifacts found, documents read, unlocks, cosmetics. Rewards are granted once per run id.
- **Chapter pipeline:** concept and story, graybox, gameplay, human playtests, art, integration and release checks. Chapter 2 gets a story outline early and no map work until Chapter 1 and M9 are validated.
- Whether Chapter 1 is released before Chapter 2 is finished stays a later decision.

### 10.4 The long-term game [CONFIRMED vision; contents PROPOSAL]
**UNSEALED is not a one-time story.** Three loops support each other:
1. **Moment:** explore, solve, survive, discover.
2. **Expedition:** prepare, investigate, recover evidence and artifacts, escape, be rewarded.
3. **Long-term:** collect, progress, master, customise, play with friends, open new chapters.

| Area | Vision | When |
|---|---|---|
| Replay | New clue paths, encounters, events, discoveries and escape states on a map players learn to master | Foundations in M8, more in M12+ |
| Collection | Artifact sets, documents and employee histories in the Evidence Archive | Basic in M9, grows with content |
| Earned rewards | Titles, archive displays, flashlight skins for finishing, exploring and mastering | First few in M10 |
| Optional premium cosmetics | Flashlight and equipment skins, outfits, emotes, inspection animations, archive decoration | **A small set may come before the first public release**, decided in M11 |
| Complete economy and extensive shop | Wider catalogue, seasonal items | M12+ |

- **For the first public release [DEFAULT]:** a handful of cosmetics, most earned by playing and a few bought directly with their contents shown. Included only if the game itself is already good and it delays nothing essential.
- **Never sold:** revives, reserve charges, survival advantages, random rewards, story.
- **Cosmetics never change play or mood:** a flashlight skin changes the object, never the beam, because the beam decides what the Mourner sees.
- Roblox's rules for purchases are checked against the official documentation at that time.

### 10.5 Steps after approval (M8-A only)
1. **Handoff.** Create `docs/M8_STRATEGIC_HANDOFF_077A.md` by script: the full text between the HANDOFF markers of the #077A plan file, plus its three original appendices word for word: the owner's direction file, the #077 brief, the owner's #077A answers.
2. **Strategic plan.** Save this approved plan as `docs/M8_STRATEGIC_PLAN_077B.md`, word for word, nothing shortened. Then add these appendices, also word for word: (A) the owner's eight #077B answers; (B) the owner's revision request; (C) **revision 1 exactly as first presented**, marked as superseded. Revision 1 is already fingerprinted: 352 lines, SHA-256 `807fd24e7b21ff25af47df7a7afa0ac4559fee79451bd70287cdd6f4547343c0`, and it was rebuilt exactly from the session log as a test.
3. **Desktop copy.** `UNSEALED_M8_STRATEGIC_PLAN_077B.md` on the owner's Desktop, byte for byte the same file. The plan contains no relative links, so it reads correctly anywhere.
4. **#076 closeout.** Verify the candidate (`b9db07a2e6f58532567b83a91ddcf07ac37ef830f7738525cf8b08099dccf2f4`, 65 scripts `2730:11768ad2`) and that `M7_WORKING` is not open in Studio. Copy it to read-only `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl` and promote the same bytes to `UNSEALED_M7_WORKING.rbxl`, whose current bytes stay safe in the read-only #075B checkpoint. Update the records. **Commit 1** (local).
5. **Backup 1** on D:, verified: #076 closeout.
6. **M8 checkpoints.** Create read-only `UNSEALED_M8_BEFORE.rbxl` and `UNSEALED_M8_WORKING.rbxl` from the approved #076 file.
7. **Design document.** Create `docs/M8_DESIGN.md` from sections 3 to 9: the authoritative working design. Every entry carries its label, so confirmed decisions, proposals and untested defaults stay apart. The strategic plan stays a frozen record; later changes go into M8_DESIGN and DECISIONS only. If they differ, M8_DESIGN wins.
8. **Documentation changes** in 10.6, with INDEX and CURRENT_MILESTONE pointing to all three M8 documents. **Commit 2** (local): all project documentation, including the three M8 documents.
9. **Backup 2** on D:, verified, made **after** commit 2: a Git bundle with both commits, every place file including the new M8 checkpoints, the three M8 documents, the Desktop copy, and `SHA256SUMS.txt`.
10. **Stop.** Report the results and a short M8-B1 brief, then wait for the go-ahead.

If the old #077A session still shows a pending approval, decline or ignore it, so the handoff is not written twice.

### 10.6 Exact documentation changes
| File | Change |
|---|---|
| `GDD.md` §1 | **Genre:** "Narrative-driven cooperative survival horror for 1–4 players: investigate, solve, survive, uncover the truth, escape. Optional randomized artifact recovery. Not primarily an extraction shooter." **Session length:** "No target. Duration follows from content." New pillar: "Monsters are people. Each has a history that explains how it hunts." |
| `GDD.md` §2 | Players are "former employees investigating the company's wrongdoing". Add a summary of section 3 marked "Proposed", linking to M8_DESIGN |
| `GDD.md` §3 | The three loops; chapter flow: lobby, surface, seal, descent, facility, vault, altered escape, lobby |
| `GDD.md` §4, §5 | Add the chapter's puzzles. Vault: "always holds the guaranteed primary evidence; the artifact is optional and never gates the story". Artifact rule: "no artifact reaches a public release without narrative, collection or gameplay value" |
| `GDD.md` §7 | Add **The Mourner** (sight and disturbance, surface, closets, melody). Listener: "a catch is lethal; the 3 s warning stays guaranteed". The face reveal appears only on a catch |
| `GDD.md` §6, §8, §9, §10 | Instability, Director, generated sectors and the intro move to [Later]; add the chapter world graph |
| `GDD.md` §11 | Replace "Death means spectating until the round ends" and "Downed/rescue" with the shared reserve; add rejoin and the long-term vision of 10.4 |
| `ROADMAP.md` | M7: "**Suspended** on 2026-12-22 by the owner; P1 to P2 done, P3 rooms accepted up to #076, vault art, P4 and P5 **not done**", with the list in 9.6. M8+ row replaced by 10.1 and 10.3; old MVP items kept under "Later ideas"; 10.2 as acceptance criteria; 7.5 as the graybox validation list |
| `DECISIONS.md` | One line per confirmed decision (2.1 and 2.2), dated 2026-12-22. Mark Superseded: slice death rule, freight-lift extraction as the ending, platform priority wording for M8 |
| `ARCHITECTURE.md` | Sections 9.1 and 9.2 as "Planned for M8 (not implemented)"; budgets per zone |
| `CLAUDE.md` | Line 3 "Cinematic co-op (1–4) first-person horror extraction game" becomes "Narrative-driven co-op (1–4) first-person survival horror game". Platform: add "M8 is accepted on desktop; new interactions are touch-ready and get one phone-simulator check. Mobile is required for release." Canonical place: the approved #076 file and `UNSEALED_M8_WORKING.rbxl`. Add M8_DESIGN to the document list |
| `SKILLS.md` | M8 row: `fwjelaa-system-builder`, `fwjelaa-secure-remotes`, `rbx-unit-test`; B1 `fwjelaa-worldbuilding`; panels `fwjelaa-ui-builder`, `rbx-device-simulator-lua`; D `rbx-network-simulator`, `fwjelaa-anti-exploit-review` |
| `places/README`, `INDEX`, `CURRENT_MILESTONE`, `DEVLOG` | New checkpoints, pointers to the three M8 documents, M8 as the active milestone, entries for #076 and #077 |

---

## 11. Verification of M8-A
| Check | How |
|---|---|
| Handoff complete | Every section 1 to 14 and all three appendices present; text equals its sources character for character |
| Plan complete | The body of `M8_STRATEGIC_PLAN_077B.md` equals the approved plan file; appendix C matches the fingerprint in 10.5; the Desktop copy has the same SHA-256 as the project copy |
| M8_DESIGN complete | Every item of sections 3 to 9 is present with a label; nothing labelled proposal or default appears as confirmed |
| Links | A script resolves every relative link in new and changed documents |
| Places | The approved #076 file, `M7_WORKING`, `M8_BEFORE` and `M8_WORKING` share `b9db07a2…`; earlier read-only checkpoints keep their hashes |
| Git | Two local commits; no change in `src/` or `tests/`; size of new files checked before committing; nothing pushed |
| Backups | Both verified with `git bundle verify` and `SHA256SUMS.txt`; backup 2 contains commit 2, the M8 checkpoints and the documents |

No specs or playtests are run in M8-A, because no code changes. They will be reported as Untested, not Passed.

## 12. What most deserves the owner's eye in this revision
1. **Evidence is a physical case, protected by rules** (7.2), instead of an automatic team item.
2. **The piano's missing hammers** (6.2) keep a fixed tune from making later runs automatic.
3. **Leaving while hunted counts as a death** (8.2). A real connection loss during a chase would cost a charge too.
4. **The seal's logic, the workroom key she wears and the already repaired music box** (3, 6.1) remain proposals.
5. **In M8, his answer rises from the shaft** before he ever appears in person (7.6).

Still open and not needed for M8-B: names, dates, the substance, the players' own past, the second facility.

---

<!-- END OF PLAN. Everything above is revision 2, word for word (LF line endings, SHA-256 02a42c75c5c22b0544155a565356f9a1de0f78668cf23fbc19bc2540efaf0660). -->

**Approved by the owner on 2026-12-23. This file is a frozen record:** later changes go into the working design (`docs/M8_DESIGN.md`) and the decision register (`docs/DECISIONS.md`) only. The appendices are word for word, inside text blocks.

## Appendix A: the owner's eight #077B answers (2026-12-22)
Claude's questions and the owner's answers.

### Question 1
~~~~~~text
The Mourner: the project files only record that she is female, hums, stays on the surface, was married to the Listener, and shares a melody with him. Your notes also mention an earlier "stun ability" discussion I never saw. Was anything else already decided about her (appearance, senses, why she mourns, why she cannot go underground)?
~~~~~~

**Answer**
~~~~~~text
The following are our preferred gameplay directions for the Mourner:
- She hums while patrolling and searching the surface compound.
- Her humming is connected to a personal melody shared with her husband, the Listener.
- Hiding in closets is the primary reliable survival mechanic. Sprinting helps players reach safety but should not allow endless pursuit loops.
- Players must be able to temporarily interrupt, stun or distract her through music-related interactions.
- Explore a repaired music box, cassette recorder or completed melody as limited countermeasures.
- The residence contains a piano and an incomplete melody that players reconstruct through interconnected puzzles.
- Attempting the melody may attract her, including a memorable window intrusion and subsequent room search.
- Completing the melody produces a different emotional and mechanical response.
- She remains dangerous and cannot be permanently defeated through these mechanics.
- She stays outside the house lets say during normal gameplay. The Listener may reach the surface during the final containment breach.
~~~~~~

### Question 2
~~~~~~text
How should the Mourner find players on the surface? The Listener already hunts by sound, so her rule should feel clearly different.
~~~~~~

**Answer**
~~~~~~text
Choose Sight plus disturbed things as the Mourner's intended long-term behavior.

For the initial M8 prototype, prioritize visual detection, movement, flashlight exposure, searching, hiding and melody-based counterplay.

Explore environmental disturbances as a limited extension, particularly in the couple's former residence. Start with one or two meaningful interactions rather than a generalized system tracking every moved object.

Distinguish ordinary sound, which belongs primarily to the Listener's hunting mechanics, from the shared melody, which produces a unique emotional response in the Mourner.

She must physically discover disturbances and communicate her changing behavior through humming, silence, movement and other readable cues. Avoid omniscient detection.

The intention is to create a psychologically unsettling entity whose behavior reflects her history, rather than simply another monster with a different detection radius.
What I particularly like is the possibility that players unintentionally disturb the remains of her former life.

For example, you enter her husband's bedroom, open a cabinet and retrieve a photograph. Later, she enters the room and notices something is different.
Player action	Mourner's response
Sprinting across the courtyard	She detects movement more easily
Using a flashlight near a window	She investigates the visible light
Leaving the residential door open	She notices the disturbance and investigates
Searching her personal belongings	Certain meaningful disturbances attract her attention
Entering a closet unseen	She loses track of the player and searches
Playing her melody	She temporarily interrupts her normal hunting behavior
~~~~~~

### Question 3
~~~~~~text
Which story direction should Chapter 1 explore for the couple, the incident and the vault evidence? In all three, he listens for her and she watches for him, which explains how each one hunts. All are proposals, not canon.
~~~~~~

**Answer**
~~~~~~text
hoose A, The Undelivered Message, as the preferred narrative foundation.

Strengthen the company's responsibility by establishing that it knowingly continued dangerous experiments despite the husband's warnings, concealed his final message and misled his wife to protect itself.

Connect the piano, melody, Mourner's behavior, Listener's hearing, seal, vault evidence and final broadcast into one coherent narrative.

Explore the reunion as an emotionally meaningful survival opportunity rather than a conventional boss fight. Keep their ultimate fate unresolved for potential future storytelling.

Ensure the vault evidence both reveals the couple's tragedy and establishes a natural connection to a subsequent company facility.

One important concern: explain why the seal can be reopened using the melody without making the husband's original sacrifice or the containment procedure illogical.

Keep exact names, experimental mechanisms, dates and detailed story events provisional until the complete narrative proposal is approved.
~~~~~~

### Question 4
~~~~~~text
What should completing the full melody do for progression? The seal is the barrier between the surface and the underground facility, and players need several things to open it.
~~~~~~

**Answer**
~~~~~~text
Choose a refined alternative combining options A and B.

The melody must be essential to Chapter 1's surface progression, emotional storytelling and monster counterplay. However, I do not want it to be merely a musical password that directly opens a mechanical security door.

Explore a shared musical duet between the Mourner and the Listener from their former human lives.

The husband transmitted one part of their melody through the communications system whenever he was returning home, and his wife played the response on the piano. It was their personal promise to one another.

After the incident, she continued repeating her part while waiting for him.

Players must reconstruct both halves through interconnected investigations, physical objects, environmental riddles, musical fragments, relevant documents and communications equipment.

An incomplete attempt can disturb the Mourner and trigger a memorable intrusion and search sequence.

The completed duet should create a distinct emotional recognition state, potentially causing her to follow an old human routine and reveal a previously inaccessible location, personal belongings, emergency credentials or information required to open the underground seal.

The physical seal should still require logically justified power, access and release procedures. The melody enables progression through the Mourner and the information players uncover rather than functioning as an arbitrary company security password.

Completing the melody should also enable the recovery or repair of a portable musical countermeasure, such as the music box.

Explore how its behavior differs between the Mourner and the Listener, including meaningful risks when playing it underground.

The vault contains the husband's undelivered final message, evidence of the company's wrongdoing and information connecting to subsequent expeditions.

During the final escape, the melody and the genuine message may create an emotional recognition moment between both monsters, giving players a survival opportunity.

Evaluate the complete narrative and gameplay dependency chain, accessibility, replayability, repeatable recovery opportunities, monster behavior, multiplayer synchronization and prevention of softlocks.

The duet, hidden room, credentials, music box and exact interactions remain creative proposals. Recommend the most coherent and feasible implementation for M8 without unnecessarily multiplying systems.

Remain in Plan Mode.
~~~~~~

### Question 5
~~~~~~text
Finale scope for M8. Broadcasting the husband's real message to the Mourner works with her alone, so the emotional payoff can be tested before the riskier scene where the Listener also reaches the surface. What must exist for M8 to be accepted?
~~~~~~

**Answer**
~~~~~~text
Choose “Her first, him if it works” for the M8 acceptance criteria.

However, I strongly approve the reunion between the Mourner and the Listener as the intended creative direction for the completed Chapter 1 finale.

I want the finale to be one of the most emotionally powerful and memorable sequences in UNSEALED.

Develop it around the following four phases.

## Phase 1 — The Return

After opening the vault, recovering the mandatory evidence and discovering the husband's undelivered message, the players must survive the altered underground facility and return to the surface.

The surface compound should feel different from when they first explored it.

Emergency lighting has activated. Previously familiar locations have changed. Some doors are open, some routes are blocked, and the atmosphere suggests that something has gone terribly wrong.

Most importantly, the Mourner's familiar humming has stopped.

The players initially expect to encounter her again, but the silence creates uncertainty.

They then hear an unfamiliar sound coming from a ventilation structure or another logically established underground access route.

The Listener has reached the surface following the containment breach.

His emergence should be foreshadowed during earlier exploration rather than appearing without explanation.

## Phase 2 — Two Conflicting Threats

The players must reach the communications building while both entities occupy the surface compound.

This should combine the survival mechanics they have learned throughout Chapter 1:

- The Mourner searches primarily through vision, light, movement and meaningful environmental disturbances.
- The Listener hunts through sound.
- Sprinting away from the Mourner can attract the Listener.
- Hiding from one entity does not necessarily eliminate the danger posed by the other.
- Playing the repaired music box may distract the Mourner while attracting the Listener.
- Players must use their knowledge of the environment, hiding places, equipment, shortcuts and each monster's behavior.

This is the culmination of the chapter's gameplay lessons.

Avoid unfair simultaneous pursuit, unavoidable deaths or encounters that only work with four players. Test threat coordination and escalation instead of simply placing two independently aggressive monsters in the same environment.

## Phase 3 — The Undelivered Message

The players reach the communications building and use the original recording recovered from the vault.

They restore or activate the station's emergency broadcast system.

The husband's final message, deliberately concealed by the company after the incident, begins playing throughout the compound.

For the first time, the Mourner hears the truth.

She discovers that her husband never abandoned her. He sealed the underground facility to protect the people above, including her.

As the message plays, both monsters begin showing a different behavioral response.

The Mourner stops searching for players.

The Listener becomes still and attentive.

The transition should feel emotional and unsettling rather than functioning like an ordinary gameplay stun.

## Phase 4 — One Last Response

This is the emotional centerpiece of the intended finale.

After the husband's message finishes, allow a moment of silence.

The Mourner begins humming her half of their original melody.

The Listener recognizes it.

After a brief pause, he responds with his half.

For the first time since the incident, the couple completes their shared musical duet.

Earlier in the chapter, players reconstructed and reproduced that melody themselves to progress. Now they hear it performed by the two people to whom it originally belonged.

This should bring the entire chapter's narrative and musical progression together.

Explore a short animated memory or visual transition showing fragments of their former human lives, without unnecessarily removing player agency or exposing players to unavoidable danger.

The entities become temporarily disengaged from the hunt, providing the players with their final opportunity to escape.

Do not require players to kill either monster.

Do not conclusively explain whether the couple has been cured, released, reunited permanently or remains trapped.

Leave their ultimate fate ambiguous.

The survivors escape with the company's evidence, including information that establishes the next expedition.

## Musical continuity

The melody should have evolving significance throughout Chapter 1:

- On the surface, it represents hope and the Mourner's search for her husband.
- Underground, it represents grief, memory and danger.
- During the finale, it represents truth, recognition and reunion.

The same original melody must connect the musical puzzles, monster behaviors, personal documents, vault revelation and final escape.

## M8 implementation boundary

The mandatory M8 acceptance criteria are:

- A complete underground investigation and vault objective.
- A functional dynamically altered escape state.
- Return to the surface.
- Recovery and broadcast of the husband's message.
- A recognizable emotional response from the Mourner.
- A successful final escape.

Prototype the Listener's surface arrival and the two-monster encounter after successful playtests of the earlier acts.

Evaluate the full reunion using placeholders if feasible, but do not make completion of M8 dependent on polished cinematics, complex animations, final music or voice acting.

The intended completed Chapter 1 should retain the full four-phase finale. Do not quietly discard that creative objective when simplifying the prototype.

Identify the necessary architectural support now so that adding the complete reunion later does not require rebuilding the expedition lifecycle.

Keep the exact dialogue, transformation mechanisms, visual details and scene choreography provisional until narrative production.

Integrate this direction into the strategic plan and remain in Plan Mode.
~~~~~~

### Question 6
~~~~~~text
How much new space should the first graybox contain? This excludes your six existing rooms. The surface places are the gatehouse, the residence, the generator house, the signals hut, the lift headworks and the outdoor sound mirror.
~~~~~~

**Answer**
~~~~~~text
Choose 6 surface locations + 2 new underground locations for the initial graybox.

However, treat these as meaningful interconnected locations rather than simple single-room buildings.

The surface compound should contain:

- Gatehouse with an appropriately integrated staff duty/locker area.
- Residence with the piano, personal belongings, hiding opportunities and interconnected domestic spaces.
- Generator house with mechanical equipment and maintenance space.
- Signals hut with communications equipment and recordings.
- Outdoor sound mirrors with environmental clues and exposed traversal.
- Lift headworks containing the final surface access requirements.

Design the compound around interconnected exploration, alternative entrances, hiding opportunities, progressively unlocked shortcuts and meaningful outdoor routes.

Avoid a simplistic linear sequence of six buildings, large empty walking distances or identical puzzle rooms.

Each location must contribute to gameplay, narrative, threat management or progression.

For the underground expansion, approve the Records Archive and Listening Gallery.

The Listening Gallery should be a substantial gameplay location containing meaningful acoustic research infrastructure, the husband's former workstation, investigation opportunities, alternative navigation routes and the foreshadowed shaft or infrastructure relevant to the finale.

Preserve useful connections to the six existing underground rooms.

Reserve logical expansion connections for a possible separate bunkhouse and pump plant, but do not require building them immediately.

After uncoached human playtests, evaluate whether the map needs additional exploration, puzzles, alternate routes or larger sectors. Expand where there is a demonstrated gameplay purpose.

Do not impose an arbitrary permanent map-size or room-count limit.

Prioritize a connected, dense, playable chapter over a physically enormous but repetitive environment.

All architectural details remain graybox proposals until gameplay validation.

Remain in Plan Mode.
~~~~~~

### Question 7
~~~~~~text
After M8 proves the chapter is fun, what comes first? Lobby and saving let friends return and keep progress. Chapter art and audio make it look and sound like the game you want to show.
~~~~~~

**Answer**
~~~~~~text
Choose Small lobby and saving first.

I want UNSEALED to become a complete, expandable cooperative horror game supporting multiple substantial chapters, not a collection of disconnected maps.

After M8 validates Chapter 1's entire gameplay experience, prioritize a minimal functional game infrastructure milestone before the expensive artistic production pass.

This milestone should establish:

- A basic safe social lobby.
- Party formation for up to four players.
- Expedition selection and reliable transitions between the lobby and expeditions.
- Persistent player progression.
- Chapter completion and unlock tracking.
- A minimal Evidence Archive for recovered documents, artifacts and narrative discoveries.
- Reliable recording of expedition rewards and outcomes.
- Extensible support for future chapters.

Keep this milestone gameplay- and infrastructure-focused. Do not turn it into an elaborate lobby art project, premature economy, shop or cosmetic production phase.

Distinguish temporary expedition state from persistent account progression. Define what equipment, evidence, rewards and unlocks carry between expeditions. Protect against duplicated rewards, lost progress and invalid chapter unlocks.

After the basic game infrastructure works, resume Chapter 1 production, including environment art, entity design, animations, cinematics, original music, sound design and narrative presentation.

Then complete release-readiness validation, including multiplayer, latency, performance, relevant device support, progression integrity, accessibility and uncoached human playtesting.

Plan the narrative connection to Chapter 2 early because Chapter 1's vault evidence should establish a meaningful reason to continue investigating. However, do not begin full Chapter 2 map production before Chapter 1 and the shared expedition framework are validated.

Whether Chapter 1 is publicly released before Chapter 2 is completed remains a later release-strategy decision.

Propose a repeatable development pipeline for future chapters:

Concept and narrative → graybox → gameplay systems → human playtesting → artistic production → integration and release validation.

Retain optional cosmetic monetization and appropriate progression rewards as long-term goals, without premature monetization or paid survival advantages.

Treat the proposed milestone numbering and detailed post-M8 scope as recommendations requiring final roadmap approval.

Do not implement these systems now. Integrate this direction into the strategic plan and remain in Plan Mode.
~~~~~~

### Question 8
~~~~~~text
Which devices must M8 support? Existing touch controls stay in either case. Many Roblox players are on phones, and new screens such as the piano are cheaper to lay out for touch now than to rebuild later.
~~~~~~

**Answer**
~~~~~~text
Choose Desktop + one phone check as the M8 acceptance approach.

Desktop remains the primary gameplay validation platform, but design all new interaction systems and interfaces with touch compatibility from the beginning.

Perform lightweight phone-simulator checks when introducing major new interaction types, particularly the piano, inventory, documents, hiding and security terminal.

Avoid desktop-exclusive puzzle requirements, excessive interface complexity and interactions requiring unreasonable precision.

Preserve existing touch support and flag mobile-specific risks as they are discovered.

Do not undertake full mobile performance optimization or require complete mobile expedition validation during M8. These belong to later production and release-readiness milestones.

Mobile is a required platform for the intended released game, not an optional feature to consider only after desktop development is complete.

One important long-term requirement must remain explicit throughout the roadmap.

UNSEALED is not intended to be a one-time narrative horror experience. It must also be a compelling, replayable Roblox game with strong social, collection, customization and progression systems.

I want players to return to completed expeditions with different friends, discover additional secrets, recover randomized artifacts, improve their mastery, complete collections and unlock rewards.

Preserve three complementary gameplay loops:

1. Moment-to-moment exploration, puzzles, survival and discovery.
2. Expedition preparation, investigation, evidence and artifact recovery, escape and rewards.
3. Long-term collection, progression, mastery, customization, social play and future chapter access.

## Artifact collection

Preserve and develop the existing artifact rarity and randomization foundations into a meaningful optional collection and recovery system.

Artifacts may reveal additional narrative fragments, contribute to permanent archive collections, unlock cosmetic rewards or future equipment blueprints, and introduce optional recovery challenges.

Mandatory story progression must remain guaranteed and independent of randomized loot.

## Replayability

Design reusable foundations for variable puzzle solutions, logical item placement, dynamic monster encounters, environmental events, optional discoveries and validated escape-state variations.

Players should learn and master each chapter while still experiencing meaningful differences between expeditions.

Avoid artificial grind and repetitive objectives that exist only to increase playtime.

## Roblox customization and monetization

Long-term systems should support earned and optional Robux-purchased cosmetics, potentially including flashlight skins, equipment skins, outfits, emotes, titles, inspection animations and personal archive customization.

Maintain satisfying free progression.

Avoid paid survival advantages, paid revives and paid randomized rewards. Cosmetic choices must not undermine gameplay readability, balance or the horror atmosphere.

## Roadmap implications

Do not implement an elaborate economy, cosmetics shop or monetization pipeline in M8.

M8 proves the core expedition and replayability foundations.

M9 should establish reliable persistence, parties, lobby infrastructure, evidence collection and extensible reward architecture.

Production-quality cosmetics, monetization, advanced mastery challenges and additional replay features should be introduced at appropriate later milestones after the core experience has been validated.

Evaluate future systems for multi-chapter extensibility so we do not have to redesign progression, inventories or player data when Chapter 2 arrives.

Record these as standing owner priorities, with particular implementations and economy decisions subject to later approval.

Remain in Plan Mode.
~~~~~~

## Appendix B: the owner's revision request (2026-12-22)
~~~~~~text
I have reviewed the strategic plan and broadly agree with its direction, milestone sequencing and proposed architecture.

Before final approval, incorporate the following refinements:

1. Keep the couple's original duet musically consistent across expeditions. Randomize missing portions, clue locations and investigation paths instead of replacing the signature melody.

2. Preserve meaningful physical artifact recovery. For primary evidence, compare automatic team ownership against protected physical carrying, ensuring death, disconnection and recovery cannot create softlocks. Keep the existing optional artifact carrying system. One shared artifact complication is sufficient for M8, but eventual artifacts must have meaningful narrative, collection or gameplay value.

3. Treat all balancing numbers, particularly recovery delays, reserve size, chase acceleration and musical interruption duration, as provisional playtest parameters. Evaluate simultaneous recovery for potential intentional-death or resource-saving exploits.

4. The one-active-hunter restriction is acceptable for the initial dual-monster prototype, but must not become an unquestioned permanent rule. Later evaluate coordinated simultaneous threats with fair counterplay.

5. Preserve the full long-term Roblox progression and monetization vision. Consider a small set of earned and optional premium cosmetics before the first public release if appropriate. Do not automatically defer all cosmetic monetization until Chapter 2. The complete economy and extensive shop remain later work.

6. Ensure progress through the narrative does not depend on hearing alone, mandatory chat, precise musical timing or witnessing every temporary scripted event.

7. Treat route-solvability checks as preliminary until validated in the actual graybox with navigation, monster behavior, occupied rooms, split parties, deaths and disconnects. Revalidate lethal encounters under realistic latency.

8. After the two authorized local commits, make sure a verified backup also covers the final M8 documentation and new checkpoints, not only the #076 closeout. Do not push or publish.

Preserve the rest of the strategic plan, including the four-phase finale, signature duet, expanded surface compound, staged human playtests, mobile-compatible architecture and post-M8 infrastructure-first roadmap.

Keep narrative proposals and untested mechanical defaults explicitly identified as such.

Present the revised plan for approval. Do not begin M8-B or any gameplay implementation.

Add the following preservation AND THIS PLAN THAT YOU DID WORD BY WORD AND THIS REVISION requirements to the M8-A execution plan:

- Save the complete final approved strategic plan as `docs/M8_STRATEGIC_PLAN_077B.md`, without shortening or omitting sections.
- Preserve `docs/M8_STRATEGIC_HANDOFF_077A.md` with all its original appendices.
- Create `docs/M8_DESIGN.md` as the authoritative working design document, distinguishing confirmed decisions from provisional proposals.
- Update INDEX.md and CURRENT_MILESTONE.md with appropriate references.
- Export a standalone copy of the complete strategic plan to my Desktop, named `UNSEALED_M8_STRATEGIC_PLAN_077B.md`, so I can share it with ChatGPT and other development sessions.
- Include these documents and the new M8 checkpoints in the verified final D: backup.
- Include the project documentation in the authorized local documentation commit.
- Verify that all files exist, their content is complete and their relative documentation links resolve.

Do not rely on Claude's conversation history or temporary plan files as the sole source of project knowledge.

Do not push, publish or upload anything without separate authorization.

These preservation requirements apply after strategic plan approval.
~~~~~~

## Appendix C: revision 1 as first presented (SUPERSEDED by the plan above)
Kept as history only. The text inside the block plus the final line break has the SHA-256 `807fd24e7b21ff25af47df7a7afa0ac4559fee79451bd70287cdd6f4547343c0` (352 lines).

~~~~~~markdown
# UNSEALED: M8 strategic plan (#077B), for approval

## Context
The owner reset the direction on 2026-12-22: gameplay before graphics, and a complete playable Chapter 1 before more art. Session #077A audited the project and drafted parts of a plan. This session finished it from handoff section 12.4, using eight new owner answers.

**The handoff file was never created.** `docs/M8_STRATEGIC_HANDOFF_077A.md` does not exist, because #077A's documentation-only plan was never approved. Its full text survives in that session's plan file. I read all of it, plus the owner's three source texts. Nothing is lost; step 1 below creates the file.

**Baseline re-checked today, unchanged:** HEAD `0cd8f51`, no change in `src/` or `tests/`, seven place hashes and six document hashes equal to the handoff. The audit was not repeated.

**Labels:** [CONFIRMED] owner decision · [DIRECTION] owner's preferred direction, not canon · [REC] my recommendation, becomes the default if you approve · [OPEN] still undecided. All numbers are first guesses for playtests.

### What approving this plan does
| Authorises (M8-A only) | Does not authorise |
|---|---|
| Creating the handoff and the M8 design doc; the documentation changes in section 10 | Any gameplay code or graybox (M8-B needs its own go-ahead) |
| The #076 closeout you already accepted: checkpoint, promotion to `M7_WORKING`, backup to D: | Push, publish, upload, cloud save |
| Two local commits (#076 closeout; M8 documentation) | Narrative canon: section 3 stays a proposal |

---

## 1. Honest assessment
- **What exists is a strong technical slice, not yet a game:** six rooms, one puzzle, one monster, about one minute of play. The wire puzzle has only 6 possible answers once its two given pairs are used, the security terminal is a stub, and artifacts are only labels.
- **What is valuable:** server-authoritative code, tested pure rules, seeded randomness, the Listener's brain and fair warnings, spectating, checkpoint discipline.
- **What is missing:** the surface, items, batteries, clues, objectives, checkpoints, hiding, catches, a second monster, story delivery, lobby, saving.
- **Your friends were right.** Since M6 closed, 5 code files changed and 730 documentation, asset and place files did.

### Where I push back
1. **M8 is large.** The melody sequence, a new monster, the vault act and a changing escape are each a feature set. The surface act (M8-C1) is the real test. If friends do not enjoy it, stop and fix it before building underground.
2. **The reunion needs quiet, and four friends on a call are not quiet.** Keep it under about 60 seconds, and let the exit open while it plays, so watching is a choice.
3. **A collection only works if its items mean something.** Artifacts have no effect today. M8 gives them one shared complication; real benefits come later.
4. **Each inspiration should give one lesson, not one system.**

## 2. Decision register
Decisions 1 to 21 in handoff section 2.1 stand unchanged. New in this session:

**[CONFIRMED]**
1. Story foundation: **The Undelivered Message**. Details stay provisional.
2. The Mourner hunts by **sight and disturbed things**. M8 builds sight, movement, flashlight exposure, search, hiding and melody counterplay, plus one or two disturbances. Ordinary noise belongs to the Listener.
3. **Closets are the primary reliable survival tool.** Sprinting helps you reach safety but never allows endless loops. She cannot be permanently defeated.
4. The melody is a **duet**. It is essential to surface progress but is **not a password**: it works through her. The seal still needs power, access and a release procedure.
5. **M8 must contain:** the underground investigation and vault, a changed escape, the return to the surface, the broadcast of his message, a recognisable response from her, and a final escape. The Listener's surface arrival is prototyped after successful playtests of the earlier acts.
6. **The full four-phase finale stays the goal for the finished Chapter 1.** No killing either monster. Their fate stays ambiguous.
7. **Space:** six surface places plus the Records Archive and a substantial Listening Gallery. Connections are reserved for a bunkhouse and a pump plant. No permanent size limit; expand where playtests show a purpose.
8. **After M8:** small lobby, parties and saving first; then chapter art and audio; then release readiness.
9. **Devices:** M8 is accepted on desktop, with touch-ready design and light phone-simulator checks for each new interaction type. Mobile is required for release.
10. **Standing priority:** a replayable game with three loops (moment, expedition, long-term). Earned progress plus optional cosmetics. No paid advantages, revives or random rewards.

**Two of your directions pull against each other; my reading [REC]:** "she stays outside the house" and "she enters the room and notices something is different". She never enters on her normal patrol. She enters for a reason only: the first wrong melody, a disturbance she has actually seen, or the recognition scene.

---

## 3. Narrative proposal: The Undelivered Message [DIRECTION, details REC]
**One sentence:** *he listens for her, she watches for him, and the company kept from each of them what the other had said.*

1. He was the station's senior listener. Whenever he set off home, he sent his half of their tune over the station line. She answered on the piano, lit the lamp and unlocked his workroom.
2. The substance below began changing the staff. He objected in writing three times. **The company ordered the work to continue.**
3. He sealed the facility from inside and destroyed the lower release, so nothing below could ever open it. That was his sacrifice: he gave up his own way out.
4. He recorded a full account and locked it in the vault, then sent one short message up the line: where the reel was, that the surface release must be destroyed, and a goodbye to her.
5. **The company erased the message from the log,** told her he had deserted, and left the line open because her nights listening to it were useful data. Through that line, the substance reached her too.
6. She still waits where he would come home. He still listens for her voice, and every sound that is not hers is an intruder.

### Why the seal can be reopened without making him foolish (your concern)
| Question | Answer |
|---|---|
| Why does a surface release exist? | It is a rescue barrier. Regulations require one release on each side. He could only destroy his own. |
| Why was it never destroyed? | He asked for exactly that. The company hid the request. |
| Why could the company not open it? | It needs station power, the keeper's key **and his release card**. The card is locked in his workroom, and only she has that key. They told her he deserted, hoping she would hand over his papers. She refused, and no recovery team since has returned. |
| What does the melody do? | It is not in the seal at all. She hears him coming home and does what she always did: she unlocks his door. |
| Why would the players open it? | The card itself says to leave it shut. But a second facility is running the same experiment now, and only his reel proves it. They break one containment to stop another. |
| Why does opening it not free him at once? | There are two barriers. The lift closes the seal behind the players. Only opening the **vault** breaks the inner one, and its exhaust dampers open automatically. A sign says so early on. |

So his sacrifice held for as long as nobody came. The players undo it knowingly, and the finale is the price. *Some things were never meant to be opened.*

- **Why she never goes below:** she does not know he is there. The company told her he left by the road, so she never leaves the sight of house and road. A lie holds her, not a magic wall.
- **The evidence:** the reel (his message) and the case file (his objections, the refusals, dead staff listed as "transferred", and an equipment transfer to a **second facility**). That is the link to Chapter 2.
- **Kept as alternatives:** The Abandoned Shift; The First Subject.
- **[OPEN]** names, dates, how the substance works, whether the players once helped in the cover-up, what answers from the second facility.

---

## 4. World graph [CONFIRMED scope, REC layout]
```
SURFACE (night, snow): the Mourner
  Road and gate -- GATEHOUSE (start, safe room, staff lockers, keeper's key)
                      |          \
      culvert* -------+         YARD (hub, exposed) --- links to every place except the mirror
        |                        |
  GENERATOR HOUSE          RESIDENCE (piano, bedroom, parlour, locked workroom; front, back, cellar ways)
        |                        |
      lane*                SIGNALS HUT (tone sender, logs, loudspeakers)
        |                        |
  LIFT HEADWORKS: SEAL --- SOUND MIRROR (inscription, exposed; exhaust shaft comes up here)
        |
UNDERGROUND: the Listener
  LANDING [exists] ---- CORRIDOR [exists] ---- RECORDS ARCHIVE (new, safe room)
     |                   |        \
     | passage*     POWER ROOM     ANTECHAMBER [exists, terminal] ---- VAULT [exists]
     |               [exists]            |
  LISTENING GALLERY (new) ---- SERVICE TUNNEL [exists] (also joins the Power Room)
     '-- exhaust shaft up to the sound mirror
* = shortcut the players open.   Reserved: bunkhouse off the gatehouse, pump plant off the tunnel.
```
**Checked on this graph today** (paper check, not a playtest): once the shortcuts are open, a monster holding any single surface place never blocks the way out or the final return. Before the culvert opens, the generator house can only be reached across the yard, so **the culvert should open early**.

## 5. Puzzle dependency graph [REC]
```
Gatehouse -> flashlight, first battery, station map, keeper's key (roster + locker inscription)
 |-- POWER   Generator house: read the gauge plate, set valves, then the breaker -> powers signals and headworks
 |-- HIS CALL (4 notes)   Signals hut, needs POWER: his line is blacked out in the official log,
 |                        but the punched tape in the machine still holds it. Shape and number = note
 '-- HER ANSWER (4 notes) Residence score has two; the other two come from
                          (a) the sound mirror inscription, which the score's dedication points to
                          (b) the back of a photograph in his bedroom cabinet (a disturbance!)
DUET -> she recognises it -> she opens his WORKROOM -> RELEASE CARD + MUSIC BOX
SEAL = station power + keeper's key + the card's lever order          -> CHECKPOINT, descent
Landing -> Power Room wiring (its two known pairs become documents)   -> loud, wakes the Listener
Terminal: two circuits for three uses (Records door, Gallery door, corridor lights)
 |-- RECORDS ARCHIVE  staff number -> index card -> case file: clearance A + his refused objections. CHECKPOINT
 '-- LISTENING GALLERY  match the station map's bearing to the right horn -> hear her through the line -> clearance B
VAULT = power + A + B -> evidence (guaranteed) + one optional artifact -> FINAL ACT
Altered facility -> surface -> broadcast at the Signals hut -> gate opens -> escape
```
- **Checked:** every step can be reached, there are no loops, and the flashlight, batteries and music box are never required, so losing them can never end a run.
- **The two circuits** make a real decision (dark corridor, or one door at a time) and never force half the team to wait. Doors always open from inside.
- **What changes between runs:** which of about three melody variants, which notes are missing, codes, lockers, item spots, escape state, artifact. Never the layout, never essential story.

---

## 6. The melody sequence and the Mourner

### 6.1 Sequence
1. Her humming is heard across the compound. It is the players' distance gauge: near, far, or **stopped**.
2. They find the piano, the incomplete score, an empty music-box case and a locked door without a handle on their side. She visibly wears its key.
3. They can try the piano at any time. Eight keys, each with a shape and a number. Fewer than four notes only makes her humming falter, which teaches safely that she hears it.
4. They rebuild his call at the Signals hut. From then on the call can be sent to the house receiver, which draws her to the window. That is the **first music tool: a lure**, with a cooldown.
5. They complete her answer. With his call set to repeat, one player can perform the whole duet alone; two can split it between hut and house.
6. **Recognition.** She stops and comes in by the front door, slowly, as his wife. She lights the lamp, unlocks the workroom, waits at the window, then leaves humming the whole tune. She cannot hunt during it, and players keep full control.
7. The workroom holds the card and the music box, **already repaired: it was to be her present**. Recovering it replaces a repair puzzle and saves a system.

### 6.2 What a wrong attempt does
| Situation | Response |
|---|---|
| First wrong attempt (or her half without his call) | **Authored, once per run:** the piano closes itself, silence, about 8 s, her figure at the window, she breaks in and searches |
| Again within 60 s | Her humming stops for a few seconds. Nothing more |
| She is far away | Walks over, listens at the wall, leaves |
| She is near | Looks in at the window; enters only if she sees someone or a light |
| Repeated failures | She stays closer to the house for two minutes. Never two break-ins within three minutes |

The piano says which bar broke the tune, in text. If a group gets it right first time, the break-in never happens and recognition is their memorable moment. That is acceptable; do not force it.

### 6.3 Her rules
- **Seeing:** an exposure meter fills only with a clear line of sight. Crouching in the dark fills it slowly from close by; walking, sprinting and above all a lit flashlight fill it from further away. The server decides everything.
- **Always a warning:** silence comes at least 3 s before she can strike, with a caption and a visual sign.
- **Chase:** she starts slower than a sprint and grows faster while she keeps you in sight. By my calculation she catches a sprinter after about 12 to 18 s, so a run reaches a closet but cannot loop forever. No stamina bar, so that existing decision stands. Breaking sight resets it.
- **States:** Routine, Alerted (silent), Approach, Search, Hunt, Return, and Recognition as an ordered routine.
- **Two disturbances in M8:** (1) the front door left open: she sees it, closes it and searches; (2) the photograph missing: she stands at the cabinet, then searches. **Closing the door and putting the photograph back prevents both.** Respect is the counterplay.

### 6.4 Hiding
- One player per closet, tracked by the server. Entering unseen always works, and she never checks closets at random.
- Entering while she watches does not hide you, and a caption says so. Your flashlight goes out inside.
- At least five closets in the residence (four players plus one spare), one or two elsewhere, and two exits per room.
- Closets do nothing against hearing: a slammed door is a sound the Listener can follow.

### 6.5 The music box: one object, two meanings
| | The Mourner | The Listener |
|---|---|---|
| Meaning | The present he never gave her | Her tune, but played by a machine |
| Effect | Stops hunting for about 10 s and follows it calmly | Comes to it, stands listening about 8 s |
| Price | It rewinds slowly | He now knows where you are, then turns agitated (settings that already exist) |

One per team, reusable, rewound by hand (noisy). If lost, it returns to the workroom.

### 6.6 Walkthroughs
- **Solo:** set his call to repeat, cross the yard while she answers at the window, use a closet if it goes wrong. Nothing needs a second person.
- **Four players:** power, hut, mirror and residence in parallel, with one lookout. More hands also mean more light and more open doors.

---

## 7. Vault, escape and finale

### 7.1 Vault comparison
| Design | Reuses | Solo / four players | Verdict |
|---|---|---|---|
| **V1 Clearance vault + the reel** | Door, opening, roll, carrying | Equal | **Recommended for M8** |
| V2 Quarantine cells, each a separate risk | Partly | Favours groups | Best later expansion |
| V3 Recording played inside the vault | Little | Waiting under threat | Its strength moves to the broadcast |

- **Evidence** belongs to the team once taken. It cannot be dropped, lost or left with someone who disconnects.
- **Optional artifact:** today's roll, tiers and carrying, unchanged. One shared complication: it gives off a sound at intervals, more often for rarer ones. Taking it is always a choice.

### 7.2 Three escape states, chosen by seed when the evidence is taken
| State | What changes | Exit | Routes from the vault (checked) |
|---|---|---|---|
| **Blackout** | Main lights fail; emergency lights only | Lift | 4 routes, no unavoidable room |
| **Lockdown** | Antechamber-corridor shutter closes | Lift | 2 routes; the tunnel is unavoidable, so the Listener never patrols it in this state |
| **Venting** | Lift is dead; exhaust shaft opens | Shaft, up to the sound mirror | 4 routes, no unavoidable room |

No room is ever cut off in any state. **This holds only if, when the final act starts, every powered door fails open and every shortcut (gallery passage, culvert, lane) is forced open,** whether or not the players had opened it; the escape data must include that. My earlier draft failed this check: one monster could block the only way out in Lockdown. The passage from the gallery to the landing fixes it. States are plain data and a unit test repeats the proof. No general Event Director in M8; this data is its foundation. On the surface, the link between mirror and signals hut must never be the one that is blocked.

### 7.3 The finale
| Phase | Finished Chapter 1 [DIRECTION] | Required in M8 | Added after playtests pass (C3b) |
|---|---|---|---|
| 1 The Return | Changed compound, her silence, a sound from the shaft, he emerges | Everything except his body. She stands silent, facing the shaft: she hears something below | He climbs out |
| 2 Two Threats | Both monsters, opposite rules | Reach the hut past her alone | Both, with **one active hunter at a time**: the other may investigate but not strike |
| 3 The Message | His reel plays over the whole compound | Yes, with captions. She stops hunting | He goes still too |
| 4 One Last Response | Silence, her half, his half, the duet, the escape | **She hums her half, and his answer comes up the shaft from below** | He answers on the surface |

- **M8 therefore keeps the emotional centre without the riskiest scene.** His voice from below costs one sound and one caption.
- **Agency:** the broadcast also powers the gate, which takes as long to open as the message lasts. Players can stay and watch, or leave. A memory appears as light and silhouettes on the sound mirror; nobody's camera is taken.
- **Foreshadowing him:** her humming comes faintly down the shaft into the gallery; a sign explains the automatic dampers; warm air and a tapping sound rise at the mirror early on.
- **Ending:** the gate closes, two voices, then silence. Nothing explained. The station line rings: another facility is calling.

---

## 8. Death and recovery [CONFIRMED prototype, numbers REC]
- **One rule:** a catch is lethal, then the screamer, then spectating. After about 40 s, **one charge brings back everyone who is waiting** at the last secured checkpoint. A full wipe is the same rule with a shorter wait, so it can never be charged twice, and dying on purpose together gains nothing.
- **Reserve: 3 for every party size.** In a rough simulation, scaling with party size helped groups of four and hurt solo players; a flat 3 came out most even. A model, not a playtest.
- **Griefing:** a player can trigger at most two returns in a group and waits longer each time; after that they return only with others. Solo is not limited.
- **Never beside a monster:** checkpoint rooms are closed to monsters. If one is close outside, the return waits, then uses an older checkpoint.
- **Checkpoints:** gatehouse, seal and landing, Records Archive, then the point where the team surfaces.
- **Consequences:** time, a charge, and your spare batteries stay where you fell. Key items belong to the team; the artifact drops at the last valid floor.
- **Rejoin:** the same player may rejoin the same run, once free, at the checkpoint. Nightmare later means a reserve of 0.

---

## 9. Architecture, systems, risks

### 9.1 What must be right now, so the reunion never forces a rebuild
1. **Acts are chapter facts, not round phases.** The phase graph in `src/server/Expedition.luau` stays as it is. The finale becomes facts such as `evidence`, `surfaced`, `broadcast`, `answered`, `gate`. Adding him later adds a fact and a routine.
2. **The lift becomes transport; the gate becomes the exit.** `Eligibility` stops asking about the vault and carrier and asks: is the exit ready, is everyone living inside.
3. **Dead is no longer final.** One new allowed step, Dead to Alive, only through a return. `Outcome` reports failure only when the reserve is empty.
4. **Monsters accept an ordered routine** (walk to markers, hold, ignore senses, cannot strike). Built for the recognition scene in C1, so it is proven long before the finale needs it.
5. **No monster is tied to a zone in code.** The Listener's single `SafeZoneRoom` and fixed room list become data. Each brain starts a hunt in one place, where the one-hunter rule can be added later.
6. **The melody is stored as two separate halves,** each with a sound, a caption and a visual sign.
7. **Results carry a unique run id and the facts found.** M9 saves from that one record, which prevents duplicate rewards.

### 9.2 Existing systems
| Reuse as is | Extend | Split or replace |
|---|---|---|
| Boot, Remote, RateLimit, RoundState, CharacterService, seeds, ArtifactRoll, ListenerCueTwin, CriticalCues, AudioBus | InteractionService, VaultService, NoiseService (zones), RoundService and Expedition, flashlight (ownership, charge), spectating (stream around the watched player), Results | ListenerService: share movement and strike checks with the Mourner. TaskService: share its panel pattern when the piano is built. The terminal's `Activate` stub: replace |

### 9.3 Minimum new systems for M8
Chapter facts and nodes (doors, objective, checkpoints and the softlock test all read one data file) · items in three classes (team, one-carrier, personal), no grid inventory · locks · shared journal · objective line that gets more specific after a long stall but never gives the answer · panels · zones · the Mourner · hiding · returns and checkpoints · escape states · playtest log.

**Out of M8:** lobby, saving, archive, shop, cosmetics, difficulty modes, procedural maps, instability meter, general director, final audio, animation, cinematics and models, mobile optimisation, new Roblox input or audio frameworks.

### 9.4 Softlock and fairness list
| Case | Rule |
|---|---|
| Piano player dies or leaves | Panel frees itself; progress belongs to the team |
| She gets stuck on the way to the workroom | After 30 s, unseen, she is placed at the porch; the door opens in any case |
| Wipe during recognition or broadcast | The fact is already recorded; it is not repeated or lost |
| Player leaves inside a closet, or with the photograph | Closet freed; photograph returns to the cabinet |
| Terminal power switched while someone is inside | Doors always open from inside |
| All batteries used | Every required puzzle has its own light |
| Someone cannot hear, or chat is off | Shapes, numbers, captions, shared journal; no step depends on chat |

### 9.5 Risks
| Risk | Answer |
|---|---|
| **Technical:** returns and rejoin touch the most delicate tested code | Build first (M8-B2), pure rules and specs before content |
| **Technical:** 31 of 32 lights already used; night exterior and interior need different lighting | Budgets per zone; only the current zone is lit on each client |
| **Multiplayer:** this PC cannot run four clients | You and friends in a private place; each upload separately authorised, scripts checked first |
| **Latency:** at +300 ms the Listener's strike warning shrinks to about 0.47 s, now lethal | Longer wind-up for lethal strikes, tested under simulated latency |
| **Narrative:** players never understand the couple | Testers must say who they were. Fix with clearer clues, not more text |
| **Narrative:** the reunion feels like a stun | Test it as sound and simple figures first. If it does not move people then, animation will not save it |
| **Scope:** M8 grows without end | Cut in this order: second disturbance, artifact complication, Lockdown state. **Never cut:** the melody sequence, returns, the broadcast |

---

## 10. Milestones, acceptance, documentation

### 10.1 M8 phases (one or more fresh sessions each)
| Phase | Content | Gate |
|---|---|---|
| **M8-A** | Documentation and #076 closeout (steps below) | This approval |
| **M8-B1** | Coarse, disposable blockout of the whole chapter, both exits | You walk it end to end |
| **M8-B2** | Chapter facts, items, locks, journal, objective, checkpoints and returns, zones | Chapter completable without monsters; graph and return specs pass |
| **M8-C1** | Surface act: full melody sequence, the Mourner, hiding | Friends play it uncoached, solo and together |
| **M8-C2** | Underground act: Archive, Gallery, terminal, vault, Listener changes | Same |
| **M8-C3a** | Three escape states, return, broadcast, her response, gate | Same; M8's mandatory content is complete |
| **M8-C3b** | The Listener on the surface, two threats, the full reunion in placeholders | Only if C1 to C3a pass; not required for M8 |
| **M8-D** | Whole chapter: solo, real 2 and 4 players, latency, softlocks, unfamiliar groups | M8 exit |

This replaces "whole graybox, then all systems, then testing". People play from C1 on.

### 10.2 M8 acceptance criteria
1. Unassisted people finish arrival to escape, solo and co-op, without debug tools.
2. An automated test finds no softlock in any allowed order or escape state, including deaths, lost carriers and disconnects.
3. The Mourner's and the Listener's rules are clearly different, and she never goes below.
4. Returns, wipes, an empty reserve, rejoin and three resets in a row behave correctly, with one charge per return.
5. The melody can be solved with the sound off.
6. The message is broadcast, she responds recognisably, and the players escape.
7. A real four-player run is completed.
8. Several unfamiliar groups play uncoached; time, confusion, idle time and deaths are recorded as diagnosis, not targets.
9. Testers can say who the Mourner and the Listener were.
10. Existing specs pass, desktop frame rate holds in the worst view, and the piano, journal, items, hiding and terminal each pass one phone-simulator check.

### 10.3 After M8 [CONFIRMED order, numbering REC]
| # | Milestone | Content |
|---|---|---|
| M9 | Game infrastructure | Plain safe lobby, parties to four, expedition selection, travel both ways, saved progress, unlocks, basic Evidence Archive. No shop |
| M10 | Chapter 1 production | Suspended M7 art in the new layout, entities, animation, music, sound, full finale |
| M11 | Release readiness | Mobile, four players, latency, performance, progress integrity, accessibility, maturity rating, permissions |
| M12+ | Growth | Chapter 2 production, cosmetics, mastery and challenge modes, further replay features |

- **Kept only during a run:** keys, batteries, music box, puzzle state, reserve, checkpoint. **Saved to the account:** chapters finished, evidence and artifacts found, documents read, unlocks, cosmetics. Rewards are granted once per run id.
- **Chapter pipeline:** concept and story, graybox, gameplay, human playtests, art, integration and release checks. Chapter 2 gets a story outline early and no map work until Chapter 1 and M9 are validated.

### 10.4 Steps after approval (M8-A only)
1. Create `docs/M8_STRATEGIC_HANDOFF_077A.md` by script: the text between the HANDOFF markers of the #077A plan file (`~/.claude/plans/c-users-alpha-desktop-unseale-rippling-sunbeam-of-30fbf6f7-…md`), plus verbatim appendices: the Desktop direction file, the #077 brief and answers (log `30fbf6f7…`, lines 10 and 373), and this session's two answer sets (log `4f2ae81e…`, lines 326 and 367). The old #077A session still shows a pending approval for the same file: decline it or leave it, so the file is not written twice.
2. **#076 closeout,** in the order of handoff 8.2: verify the candidate (`b9db07a2…`, 65 scripts `2730:11768ad2`) and that `M7_WORKING` is not open in Studio; copy to read-only `UNSEALED_M7_P3_LIFTSA076_APPROVED.rbxl`; promote the same bytes to `UNSEALED_M7_WORKING.rbxl` (its current bytes stay safe in the read-only #075B checkpoint); update the records; local commit; verified backup on D: (231 GB free).
3. Create `UNSEALED_M8_BEFORE.rbxl` (read-only) and `UNSEALED_M8_WORKING.rbxl` from it.
4. Create `docs/M8_DESIGN.md` from sections 3 to 9 of this plan, and apply the changes in 10.5. Second local commit.
5. Stop. Give a short M8-B1 brief and wait for the go-ahead.

### 10.5 Exact documentation changes
| File | Change |
|---|---|
| `GDD.md` §1 | **Genre:** "Narrative-driven cooperative survival horror for 1–4 players: investigate, solve, survive, uncover the truth, escape. Optional randomized artifact recovery. Not primarily an extraction shooter." **Session length:** "No target. Duration follows from content." New pillar: "Monsters are people. Each has a history that explains how it hunts." |
| `GDD.md` §2 | Players are "former employees investigating the company's wrongdoing". Add a summary of section 3 marked "Proposed", linking to M8_DESIGN |
| `GDD.md` §3 | The three loops; chapter flow: lobby, surface, seal, descent, facility, vault, altered escape, lobby |
| `GDD.md` §4, §5 | Add the chapter's puzzles. Vault: "always holds the guaranteed primary evidence; the artifact is optional and never gates the story" |
| `GDD.md` §7 | Add **The Mourner** (sight and disturbance, surface, closets, melody). Listener: "a catch is lethal; the 3 s warning stays guaranteed". The face reveal appears only on a catch |
| `GDD.md` §6, §8, §9, §10 | Instability, Director, generated sectors and the intro move to [Later]; add the chapter world graph |
| `GDD.md` §11 | Replace "Death means spectating until the round ends" and "Downed/rescue" with the shared reserve; add rejoin, long-term loop and cosmetics-only monetisation |
| `ROADMAP.md` | M7: "**Suspended** on 2026-12-22 by the owner; P1 to P2 done, P3 rooms accepted up to #076, vault art, P4 and P5 **not done**", with the list from handoff 8.3. M8+ row replaced by 10.1 to 10.3; old MVP items kept under "Later ideas"; section 10.2 as acceptance criteria |
| `DECISIONS.md` | One line per confirmed decision (handoff 2.1 and section 2 here), dated 2026-12-22. Mark Superseded: slice death rule, freight-lift extraction as the ending, platform priority wording for M8 |
| `ARCHITECTURE.md` | Section 9.1 and 9.2 as "Planned for M8 (not implemented)"; budgets per zone |
| `CLAUDE.md` | Line 3 "Cinematic co-op (1–4) first-person horror extraction game" becomes "Narrative-driven co-op (1–4) first-person survival horror game". Platform: add "M8 is accepted on desktop; new interactions are touch-ready and get one phone-simulator check. Mobile is required for release." Canonical place: the approved #076 file and `UNSEALED_M8_WORKING.rbxl` |
| `SKILLS.md` | M8 row: `fwjelaa-system-builder`, `fwjelaa-secure-remotes`, `rbx-unit-test`; B1 `fwjelaa-worldbuilding`; panels `fwjelaa-ui-builder`, `rbx-device-simulator-lua`; D `rbx-network-simulator`, `fwjelaa-anti-exploit-review` |
| `places/README`, `INDEX`, `CURRENT_MILESTONE`, `DEVLOG` | New checkpoints, pointers, M8 as the active milestone, entries for #076 and #077 |

---

## 11. Verification of M8-A
- The handoff has all sections and every appendix at full length; all new relative links resolve.
- The approved #076 file and `M7_WORKING` have the hash `b9db07a2…`; `M8_BEFORE` and `M8_WORKING` match them; the earlier read-only checkpoints keep their hashes.
- `git diff` shows no change in `src/` or `tests/`; two local commits; the size of the new files is checked before committing; nothing pushed.
- The D: backup is confirmed with its `SHA256SUMS.txt` and `git bundle verify`.
- No specs or playtests are run in M8-A, because no code changes; this will be reported as Untested, not Passed.

## 12. The choices in this plan that most deserve your eye
Approving accepts these as working defaults; name any you want changed.
1. **The seal's logic** (section 3): two releases, his hidden request to destroy the upper one, and players who open it knowingly.
2. **She holds the workroom key,** and the music box is found already repaired instead of being rebuilt.
3. **Put things back** as the way to avoid her noticing a disturbance.
4. **M8's finale:** his answer rises from the shaft before he ever appears in person.
5. **One charge returns everyone; a flat reserve of 3.**
6. **One active hunter at a time** when both monsters share the surface.

Still open and not needed for M8-B: names, dates, the substance, the players' own past, the second facility.
~~~~~~
