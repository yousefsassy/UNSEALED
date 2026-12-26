# tests/

Synced by Rojo to `ServerStorage.Tests`. This README is not synced (Rojo has no rule for `.md`).

- `Run.luau`: minimal local runner (chosen in M1; no framework dependency).
- `<Module>.spec.luau`: one spec per pure-logic module. Each returns `function(t)` and registers cases with
  `t.test(name, fn)`; matchers are `t.expect.equal / truthy / falsy / throws`.

Run during a Studio playtest, from `execute_luau` on the **Server**:

```lua
return require(game.ServerStorage.Tests.Run)()          -- all specs
return require(game.ServerStorage.Tests.Run)("Noise")   -- specs whose name contains "Noise"
```

Results print as `[PASS]` / `[FAIL]` lines and a `[SUMMARY]`; the call returns `{ run, passed, failed }`.

## Client regression check: removed characters are released (MovementAudioController)

Client controllers have no spec (specs run on the server, and no production test hook is added for them). This check
runs during solo Play, without changing the place. Evidence is simulated (reset hook).

1. **Client:** inject a runtime probe that keeps a weak-keyed set of every local character, **in the game's Lua VM**.
   A table kept in `execute_luau`'s own VM does not work: that VM's wrappers are not kept alive by game references.
   ```lua
   local probe = Instance.new("LocalScript")
   probe.Name = "LeakProbe"
   probe.Source = [[
   local reg, seen, P = setmetatable({}, { __mode = "k" }), 0, game.Players.LocalPlayer
   local function add(c) if c and not reg[c] then reg[c] = true; seen += 1 end end
   add(P.Character); P.CharacterAdded:Connect(add)
   local bf = Instance.new("BindableFunction"); bf.Name = "LeakProbeQuery"
   bf.OnInvoke = function()
   	for i = 1, 40 do local junk = table.create(20000, i); junk = nil; task.wait(0.1) end -- let the GC finish cycles
   	local alive, live = 0, 0
   	for c in reg do alive += 1; if c:IsDescendantOf(workspace) then live += 1 end end
   	return { seen = seen, alive = alive, removedRetained = alive - live }
   end
   bf.Parent = game.ReplicatedStorage
   ]]
   probe.Parent = game.Players.LocalPlayer.PlayerScripts
   ```
2. **Server:** 10 times: `ServerStorage.RoundTest:Invoke("Reset")`, then wait until `workspace.Phase == "Expedition"`
   and the player has a character. Include at least one cycle where the character dies (`Humanoid.Health = 0`) first.
3. **Client:** `ReplicatedStorage.LeakProbeQuery:Invoke()` and `ReplicatedStorage.MovementAudioInspect:Invoke()`.
   Pass: `removedRetained` is 0 (right after a death cycle one body can remain until the next cycle, which releases it)
   and `owned` is 1. The unrepaired M6 code kept every removed character (10 of 10).

## The Mourner live: `MournerRun.luau` (M8-C1a)

Solo Play with the `ServerStorage` attribute `MournerEnabled = true` (`RoundAdmitTime` and `RoundReturnDelay` = 1 save time),
Studio in front (check the FPS first). From `execute_luau` on the **Server**; evidence is simulated.

```lua
local R = require(game.ServerStorage.Tests.MournerRun)
R.Places()                      -- she walks to every place and closet front
R.Door("gate", "cabinet")       -- out and in by the front door, one answer in every frame
R.Corners()                     -- she gets away from corners where no path can begin
R.Doorway(5)                    -- into the generator house from the west, past a bad point in the engine's path
R.SafeRooms()                   -- nobody is hunted there
R.Caught(15, 40)                -- standing still in the open
R.Voices()                      -- what she says from the gate to the second catch (3 minutes, in task.spawn); `DuetRun` "voices"
R.Faults({ 0, -1, 0.6, 1.5 })   -- late (seconds) or missing (-1) answers, in the open and in a closet
R.Unseen({ "Stairs" }, Vector3.new(-88, -36, 97), Vector3.new(-88, -36, 84)) -- hunted, hidden unseen, still
R.InFront("still")              -- she stands before every occupied closet; "peeking" must be found
R.Habit("Stairs", "careful", 4) -- confrontations with a fixed habit
R.Disturbed("door", true)       -- she notices: "door", "photograph" or "chair"; false: undone again, nothing happens
R.SightMap(9)                   -- what she notices from her errands (2 minutes)
R.LeftOpen(3)                   -- the front door left open, she comes from the yard: shut every time
R.Evening(1800)                 -- unattended; put it in task.spawn and read the result later
R.DoorInFace(0.15, 30)          -- the front door shut in her face again and again: seconds late, for so long
R.SafeDoor(60)                  -- in and out of the gatehouse in front of her
R.TwoLights(45)                 -- two lights in turn, nobody in view
R.Behind(7, 10)                 -- crouched so far behind her
R.Claim()                       -- a client that says it crouches and runs
```

What the victim's screen showed: `ReplicatedStorage.MournerInspect:Invoke().record` on the **Client**.

- **`PursuitRun.luau`** (C1a.6): a runner on the real body, round the stairs, the hall, the windows, tanks and sheds, and
  somebody standing on each perch. `Batch({ { loop, mode, seconds, settings? } })` runs on by itself and repeats a run
  that lost its frame rate; read it with `Lines()`. `Close("circle", 6, 40)` and `Close("hop", 0, 20)`: at arm's length,
  round her and onto her. `Hide("Parlour", 20)`: hunted, then into a closet. Start: head of the file.
- **`DuetRun.luau`** (C1a step 2): the call, the keys and recognition, one player. On the Server:
  `D = require(game.ServerStorage.Tests.DuetRun)`, `D.Go({ "far", "window", "hunt", "closet" })`, then `D.Lines()` until it
  says `DONE`. Give it cases for about a minute at a time; `alone` takes five. All cases: head of the file. Every line
  shows its frame rate: below about 50 the window was in the background and its times count for nothing. `states` says
  `NOT REACHED` when she killed the body or did something else first; repeat that one. `disconnect` last.
- **`PairRun.luau`** (C1a.7): what needs two people. One server and two clients, never more; about two minutes.
  `Carrier()` last, it disconnects a player. For delay set `settings().Network` in each client while it runs.
- **`PerchTrial.luau`** (C1a.6): not a test. The owner's playable comparison of what a perch should do; runs only in the
  play copy `places/UNSEALED_M8_PERCHES.rbxl`.
- Places nobody can strike: `docs/m8_c1a/safe_spots.luau` (Edit mode, throwaway copy).
