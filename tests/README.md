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
