# Playtest: Between the Coats

For the owner. About 10 minutes, alone. Everything is a graybox, without sound.

## Start
1. Open `places/UNSEALED_M8_WORKING.rbxl`.
2. Press **Ctrl+9** (or **Window → Script → Command Bar**). Paste this line into the bar and press Enter (with the multi-line bar: Ctrl+Enter or **Run**):
   ```lua
   local s=game.ServerStorage s:SetAttribute("MournerEnabled",true) s:SetAttribute("CoatsTest","Stairs") s:SetAttribute("RoundAdmitTime",1) s:SetAttribute("RoundReturnDelay",1)
   ```
3. Studio's network simulator was on "Bad Connection (3G)" when I found it, and I left it like that: everything answers about 0.4 s late. To play without it, run this line too (it stays off until you switch it on again):
   ```lua
   local n=settings().Network for _,k in {"InboundNetworkMinDelayMs","OutboundNetworkMinDelayMs","InboundNetworkJitterMs","OutboundNetworkJitterMs","InboundNetworkLossPercent","OutboundNetworkLossPercent"} do n[k]=0 end
   ```
4. Press **Play**. You stand in front of the closet by the stairs.

In this trial she ignores you in the open. **Whenever you step into a closet, she has seen you do it and comes to look.**

## Play
- **E** into the closet, **E** out again.
- **A / D** slowly along the rail. **+ Shift** fast, but the coats swing and draw her eye.
- **W** your face to the slats: you see more, and so does she.
- She stands at one side and looks in. From the left she sees the right half, from the right the left half, from the middle the middle. **Go where she cannot see.**
- Found once: one last chance to get out of her view.

To play the wide wardrobe: leave through the front door, turn left along the house to the single small building north of it. Or start there: write `TestWide` instead of `Stairs` in the line above.

## What I need from you
1. **Keep it, refine it once, or drop it?** Dropped, a closet she saw you enter is simply no hiding place.
2. **The house's wardrobe or the wide one?**

Worth noticing: is it clear where she looks? Did you know why you were caught? Is it tense, or work? Would you still like it the fifth time?

## The whole ordinary night (optional, 15 minutes)
Same line without `s:SetAttribute("CoatsTest","Stairs")`. You start at the road, she goes about her evening at the house and in the yard, and closets hide you for real. The photograph, objectives and her humming sound are not there yet.

## Afterwards
Close the place **without saving**. The settings above are then gone.
