# Playtest: Between the Coats, first version against refined version (#089)

For the owner. About 10 minutes, alone. Everything is a graybox, without sound. Both files are play copies with the trial already switched on: open, press Play. You stand in front of the closet by the stairs. In this trial she ignores you in the open; **whenever you step into a closet, she has seen you do it and comes to look.**

## Start
1. Optional, once: Studio's network simulator on this PC stands on "Bad Connection (3G)" and makes everything answer about 0.4 s late. To play without it, press **Ctrl+9** (Command Bar), paste this and press Enter:
   ```lua
   local n=settings().Network for _,k in {"InboundNetworkMinDelayMs","OutboundNetworkMinDelayMs","InboundNetworkJitterMs","OutboundNetworkJitterMs","InboundNetworkLossPercent","OutboundNetworkLossPercent"} do n[k]=0 end
   ```
2. Open `places/UNSEALED_M8_COATS_FIRST.rbxl`, press **Play**, hide two or three times. That is the version you know.
3. Close it, open `places/UNSEALED_M8_COATS_REFINED.rbxl`, press **Play**, hide four or five times.
4. Close both **without saving**.

## Play
- **E** in and out. **A / D** slowly, **+ Shift** fast (the coats swing). **W** your face to the slats.
- **New: look at her.** The coats give a finger's width where you look. The words no longer say from which side she looks in; only she shows it.

## What to try in the refined version
| Try | What should happen |
|---|---|
| Turn your head to follow her, then press A or D | You go left or right as you see it. You never lean or slide by accident |
| Watch her head between two looks | It turns first, to the place she will look at next. Then she walks, bends down and opens |
| Stand just beside the lit strip | She sees a piece of you, turns her head to it, and the strip slowly follows. A slow step gets away |
| Push the coats at one end with Shift, then go slowly to the other | She goes to look where the coats moved |
| Peek while she walks away from you, then while she stands in front of you | Safe the first time, seen the second |

## What I need from you
1. **Does watching her help you now?** Do you decide by her, or still by left and right?
2. **Do left and right feel natural?**
3. Anything you liked before and miss now?

It is not final acceptance: her appearance, the wardrobe's look and all sound come later.

## Optional: what she notices in the house (C1a.5)
Open `COATS_REFINED`, and before Play run this in the Command Bar: `game.ServerStorage:SetAttribute("CoatsTest",nil)`. You start on the road, she goes about her evening. Leave the front door open while she is about, or take the photograph from his cabinet in the dining room, hide, and watch.
