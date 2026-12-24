# M8-B1 walk guide (for the owner)

A rough grey copy of Chapter 1, made to be walked and then thrown away. Nothing here is final art, and only the doors you set below react. About 10 minutes for one full walk.

## Before you start
1. Open `places/UNSEALED_M8_WORKING.rbxl`. It holds the accepted #080 layout (#081). All doors are open (the TEST state). The owner's walk is done; this guide stays for later walks.
2. Press **Play**. You spawn on the road after about 10 seconds.
3. At the top of the game view, switch from **Client** to **Server**. Open the Command Bar (View → Command Bar) and park the Listener on a roof he cannot leave:
```
game.ServerStorage.ListenerTest:Invoke("Place", Vector3.new(0,-15.5,14))
```
4. Switch back to **Client** and walk. You may still hear him. **After every round reset (death or leaving by the lift lever), paste the line again.**

Keys: Shift sprint, C crouch, F flashlight, Space jump, **N floating building names on or off**. Coloured cubes are notes: blue puzzle, yellow story, red encounter, green safety.

## The walk
1. **Arrival.** Climb the snowbank right of the gate and drop into the forecourt. It is one-way. In the TEST state the gate is open; ignore it on the way in.
2. **Gatehouse** → **yard**. Pick a side: the shed blocks the straight view.
   **Do this twice:** once with the floating names on, once off (key N). Can you still tell the buildings apart?
3. **Residence, ground floor:** front door, dining room on the right, parlour and piano on the left, workroom, kitchen, cellar.
   **At the piano:** stand at the keys. Look left to window 1, then right to window 2 and the garden. Compare with `docs/screenshots/M8_B1/revision_080/07_piano_view_annotated.jpg`.
   **Upstairs:** main stair, gallery window, bedroom, her memory room and its window over the garden. Come down the service stair.
4. **Generator house** (cabin up the ramp), **signals hut**, **sound mirrors** on the terrace, **headworks**.
5. **Down.** At the pit in the headworks, step off beside the yellow TEST ladder. It is a 64-stud drop without damage. The plank blocks climbing down.
6. **Underground:** landing, corridor, Records Archive, antechamber, service tunnel, horn hall, silent room or grated link, his workstation, the passage back to the landing.
7. **Vault.** Stand at the vault door, switch to **Server**, and paste this. It opens in about 11 seconds:
```
local v=game.ServerStorage.VaultTest v:Invoke("Authorize") v:Invoke("Trigger",game.Players:GetPlayers())
```
8. **Return A (lift):** landing → lift car → **jump into** the TEST ladder and hold forward (up to 30 seconds) → headworks → signals hut (broadcast) → yard → gatehouse → gate → road.
9. **Return B (stair):** vault → tunnel → horn hall → lobby → maintenance stair → terrace → signals hut → gatehouse → gate → road. To get back to the vault for B, press Stop and Play, or go down the stair from the terrace.

**The TEST ladder** only stands in for the lift. It says nothing about how the lift will feel, and is removed in B2. The see-through yellow blocks around the car stop you falling behind it.

## See one door state
Do this **before** Play, in Edit mode. Closed doors turn solid red. Replace `Lockdown` with `Exploration`, `Recognition`, `Underground`, `Blackout`, `Venting` or `Test`:
```
for _,d in workspace.M8Blockout.Doors:GetChildren() do local v=d:GetAttribute("Lockdown") if v then local s=(v=="shut")~=(d:GetAttribute("Invert")==true) d.Transparency=s and 0 or .8 d.CanCollide=s d.CanQuery=s end end
```
For the final escape, run it with `Blackout`, `Lockdown` or `Venting`, then again with `Broadcast`: the gate opens.
Doors labelled with a bolt, circuit or "from inside" stay passable here; the real rule comes in B2. **Set `Test` again when you are done.**

## Known, still unresolved or provisional
- **Doors have no real rules yet:** bolts, circuits, key, card and "from inside" are only labels.
- **Temporary:** the yellow ladder and the see-through blocks around the lift car.
- **Entry:** the snowbank, raised walls and an invisible wall above the gatehouse are a first solution, not a final one.
- **Existing lift defect:** players can squeeze through the car's rails. The see-through blocks hide it here.
- **Both parlour windows are open** for testing. Real glass, the break-in and climbing through come in C1.
- **Perches:** roofs and other places she cannot reach are listed in [REVISION_080](REVISION_080.md).
- **Listener:** he can snag on corners. You won't see it while he is parked.
- Another player watching you, and dropped items, can misbehave in the new areas until B2.
- The surface is lit only so you can see.

## What I need from you
- Does the compound feel isolated? Are the yard crossings a real choice?
- Does the residence feel like a home now, and is it the right size?
- Can you tell the buildings apart without the floating names?
- Does the garden give her approach enough distance and shape? In the pictures she stands almost in front of the lantern post.
- Do the two stairs feel natural? Try the loop: up one, down the other.
- Try the porch roof (fuel tank, pipe rack, porch). She cannot reach you there. It is recorded for C1.
- Do the mirrors read as a landmark?
- Is the 72-stud stair too long (calculated: 20 seconds walking, 12 sprinting)?
- Is the taller arrival wall and drop (24 studs) acceptable?
- The seal rule (it shuts behind the lift, and opens again for the way up): accepted in principle, with conditions (#081).
