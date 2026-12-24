# M8-B2 playtest guide (for the owner)

Chapter 1 from the road to the outer gate, playable alone or with a second player. About 10 to 20 minutes per run. No monsters, no final art, no final texts: grey rooms, coloured panels and plain prompts are intended.

## Before you start
1. Close every open Studio window of this project **without saving**. A window that was open before the last save holds an older state.
2. Open `places/UNSEALED_M8_WORKING.rbxl`. Do not save it afterwards, and do not publish.
3. Press **Play**. You appear on the road after about 10 seconds.

**Keys:** Shift sprint, C crouch, Space jump, E use, F flashlight, J journal, G set the evidence down, H hand it over. The line at the top always says what to do next.

**Play the first run without reading the walkthrough.** The line and the journal should be enough. Where you get lost is the most useful finding. If the team finds nothing new for four minutes, a hint appears.

## Which return you get
The vault always ends in **Blackout** unless you choose another state (the random choice belongs to C3a). Do this at the start of a run: switch the game view from Client to **Server**, open the Command Bar and paste one line, then switch back to Client.
```
game.ServerStorage:SetAttribute("EscapeState","Lockdown") game.ServerStorage.RoundTest:Invoke("Reset")
```
```
game.ServerStorage:SetAttribute("EscapeState","Venting") game.ServerStorage.RoundTest:Invoke("Reset")
```

| State | What changes after you take the evidence |
|---|---|
| Blackout | Corridor lights go out; back the way you came, up by the lift |
| Lockdown | The checkpoint shutter is down; around it through the service tunnel, up by the lift |
| Venting | The lift is dead; up the maintenance stair behind the gallery |

## The whole chapter (spoilers)
1. **Road:** climb the snow to the right of the gate. One way only.
2. **Gatehouse, lockers:** map, keeper's key, flashlight, one battery.
3. **Generator house**, east of the yard: up into the cabin, start the generator.
4. **Signals hut**, north-west: play his call. A battery lies beside it.
5. **Residence:** cellar (repair ticket, piano hammers, battery); parlour (photograph); upstairs (songbook). A third clue is at the sound mirrors. You need two of the three.
6. **Piano**, parlour: opens his workroom next door. Take the release card and the music box.
7. **Headworks**, north: pull the seal levers, step into the car, pull the lift lever. It goes down once. Everyone must be aboard.
8. **Power room**, west of the main corridor: wiring first, then the breaker.
9. **Security terminal**, antechamber: two of three circuits at a time. Records on: read the case file in the archive. Gallery on: listen at horn 3. *This terminal is a prototype; its design review comes in C2.*
10. **Vault:** open it (about 11 seconds) and take the evidence case. The artifact beside it is optional.
11. **Up**, by the way the state leaves you, then to the **signals hut**: start the broadcast (10 seconds) and take the case back.
12. **Outer gate:** everyone on the road with the evidence for 5 seconds.

## Try these on purpose
| Try | Expected |
|---|---|
| Die (below) at different places | Back after 10 seconds alone, 40 in a group, at the last checkpoint. Three returns for the team |
| Die while carrying the evidence | It lies where you fell; the line says so |
| Step out of the lift while it counts down | The ride is cancelled and says who is missing |
| Leave the light on | About 2 minutes from the first battery, 5 from a full one; then F loads a spare |
| Let your three returns run out | Mission failed, results, a new expedition |
| Journal: look for something you did in the wrong order | It lists every open lead, not only the headline |

To die, on the Server as above:
```
game.ServerStorage.RoundTest:Invoke("Kill", game.Players:GetPlayers())
```

## Two players on this PC
Test tab → Clients and Servers → 2 players → Start. Set the graphics quality low first; it needs about 7.5 GB of free memory. The window you are not using runs at 5 frames a second. That is Studio, not the game: a prompt you press right after switching windows can be ignored, press it again.

## What I would like you to judge
1. Did you always know what to do next, without being told an answer?
2. Is the line at the top in the right place and size? Is the journal worth opening?
3. Battery: is the light scarce in a good way, or a chore?
4. Is waiting for everyone (lift, gate) fine, or annoying?
5. Is carrying the evidence tense or tedious? Did you see who carries it?
6. Walking: where is it too long or too empty?
7. The three returns: do they feel different enough?
8. Which three corridor lights should go out in Blackout? Now all working ceiling lamps do.

## Known and intended
- No monsters: the Listener is switched off during B2, the Mourner does not exist yet.
- No lift sound. It needs a real recording.
- All texts are provisional.
- One player who refuses to board or leave can hold up the team. The rule comes before C3a.
- Whoever joins late waits for the next expedition.
