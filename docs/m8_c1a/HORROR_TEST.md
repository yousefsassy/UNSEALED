# The horror test of the ordinary night (M8-C1a.8)

For the owner, who runs it. **Only people can pass this test.** Everything here is preparation: no human session has been held. Rules: [plan](../M8_C1A_PLAN_088.md) R7 and R8 and Part 2 §7, [acceptance notes](ACCEPTANCE_NOTES_088B.md) §5 and §6.

## What is tested
Whether an ordinary evening with her is frightening **and** changes what people do. Not her looks, not the house's looks, not the puzzles. The objective is a stand-in ("Another way out"): the gate stays shut, one of three ways out is open, looking at things settles which, one report at the gatehouse board ends the run. Nothing follows after it.

## The build
`places/UNSEALED_M8_C1A_NIGHT_DARK.rbxl`, read-only (#091: darkest step and perch answer 5; the older `NIGHT_CANDIDATE` is the bright one the owner tried first). Open it, press **Play**. The switches are already set in it. Each new run starts by itself about 12 s after the report. The next run changes by itself, in this order, and nobody is told:

| Run | Objective line, notices, signs | She also falls silent on ordinary errands (A5) |
|---|---|---|
| 1 | shown | yes |
| 2 | hidden | yes |
| 3 | hidden | no |
| 4 | shown | no |

The chapter's own steps do not answer in this build (plan R6), so no story and no puzzle gets in the way: map, key, his call, clues, piano, but also the generator and the two bolts. What works beside the test's own plates: flashlight and batteries, front door, closets, the photograph on the cabinet.

Captions and the humming sign always stay: they are the fair warning. **Between the Coats** is on in every closet while your verdict is open; the log counts closet moments apart. To test without it, see "Switches".

## Who
You first, alone; you may stop the test there. Then at least **two people alone and three groups of two to four**, none of whom has seen the project. Real groups on separate computers need a private upload. The project rules forbid that without your own go-ahead, so **until then only the solo part can be done**. Two windows operated by one person are a technical check, never human evidence. Without real groups the result is "incomplete".

## With a group (only after your go-ahead for a private upload)
Everybody at their own computer, headphones on, in a voice call that you hear without speaking. The same words, the same questions, one form for the group; ask question 1 and 2 to **each person alone** before they talk it over. What still has to be made then, about half an hour: one build with both switches in the code (the attributes work in Studio only), a private place only the testers can open, and the log copied from the server's console (F9, Server, lines `[Night]`).

## Before each session (5 minutes)
1. Close other heavy programs. Sound may stay on; the graybox has no sound of hers yet.
2. Two menus at the right above the picture, both kept by the PC: the **network** must say **LAN** (this PC stood on "Bad Connection (3G)": everything answers half a second late), the **graphics** **21**, not Auto. Set Auto again afterwards.
3. Press Play and look at the yard. **It must be night.** Below about graphics level 15 Roblox lights it like a grey day (Auto begins there), and the test is worthless: [four pictures of the same place](../screenshots/M8_C1A/night_brightness.jpg), the last one is wrong.
4. Let them walk about the road for a minute: walk, sprint, crouch, light, E.

**Read this to everybody, the same words, nothing more:**
> "This is an unfinished test of one evening in a game. Everything looks like blocks, on purpose. You are at a gatehouse in the snow and the gate will not open. There is a sheet on the wall that says what to do, and J opens your journal. Somebody lives in the house. Play as you like; you cannot do anything wrong, and I will not answer questions until the end."

## During
- Say nothing. No hints, no "watch out", no laughing at the right moment. Asked something: "What would you do?"
- Write down with the clock: when they stop, whisper, turn back, argue, put out the light, laugh, get bored. One line each.
- Stop after 30 minutes or four runs, or when they want to.
- Something broken (stuck, a death without any warning on screen): stop, write down the time, keep the log.

## Afterwards, in this order. Do not explain anything before the last question
1. "Tell me what happened."
2. "Which moment do you remember?"
3. "What did you do differently because of her?"
4. "Why did you die?" (each death)
5. "Was there a moment when nothing was happening and you were still careful? Why?"
6. "In the first and the last run: did anything about her feel different?" (A5; never say what)
7. "Did you hide in a cupboard? Tell me about it." (kept apart)
8. Only now: "What did you think of the graphics and the sound?"

Do not ask "Was it scary?". If they say it by themselves, write down the exact words.

## The numbers
Right after the session, while its log is still the newest one on this PC:
```powershell
python docs/m8_c1a/night_log.py
```
It prints for each run: length, encounters, silences and how many led to anything, warnings, hunts, closets, what was looked at, how the report came about, what people did within 5 s of a sign from her, and the last 15 seconds before each death. Compare it with what they told you. **The log never decides whether it was frightening.**

## Form (one per session)
| | |
|---|---|
| Date, people, alone or group, have they played horror games | |
| Runs, minutes | |
| Moments named without being asked (question 1 and 2), ordinary / in a closet | |
| Changed plans they told (question 3), and are they in the log | |
| Deaths; could they say what gave them away | |
| Careful while nothing happened (question 5) | |
| Difference between the runs (question 6) | |
| Said about looks or missing sound | |
| Your impression, two sentences | |

## Result (your verdict; the numbers are only signs)
| Result | When |
|---|---|
| **Pass** | Fear and changed decisions, told without being asked, alone and across groups, from **ordinary** moments. Closet moments alone do not pass it |
| **Fail** | She is noticed and understood, but does not matter or bores |
| **Inconclusive** | Decisions change, but the blocks prevent judging fear. **A changed route alone is never a pass.** One smallest refinement, then only that question again |
| **Incomplete** | Too few people, or no real groups |

Signs to look for, not quotas: two thirds name an ordinary moment by themselves; at least two changed plans a session; three quarters of the dead can say what gave them away; on the third meeting half still stop, wait or turn off the light. **Any death without its full warning stops the test.**

## Switches (Command Bar, before Play)
| Line | Effect |
|---|---|
| `game.ServerStorage:SetAttribute("NightRun", 3)` | begin with that row of the table above; `nil` for the first |
| ~~`NightDark`~~ | **Gone from the code since C1a step 2 (S2.0):** the approved dark night (step 2) is now how the game is. The read-only file `UNSEALED_M8_C1A_NIGHT_DARK.rbxl` keeps its own older scripts and its switch, and is not affected |
| `game.ServerStorage:SetAttribute("NightTest", nil)` | no test objective: the ordinary chapter with her in it |
| `game.ServerStorage:SetAttribute("MournerEnabled", nil)` | without her: the accepted B2 game |

## Goes again after the gate
`Config/NightTest`, `src/server/NightTest`, `NightTestService`, `tests/NightTest.spec`, `night_log.py`, and the lines marked "horror test" in `RoundService`, `MournerService`, `Main`, `JournalController` and `Notice`.
