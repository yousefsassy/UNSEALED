# M8-C1 handoff: from the functional chapter to the surface act

Technical start brief for the C1 session, written 2026-12-24 at the end of M8-B2 (#085). **C1 is not authorised.** It starts only after the owner has played and accepted B2, and with their own go-ahead and brief.

## 1. Gate
1. Read `CLAUDE.md`, [CURRENT_MILESTONE](CURRENT_MILESTONE.md), [INDEX](INDEX.md), then this file.
2. Check the owner's B2 playtest result ([guide](m8_b2/PLAYTEST_GUIDE.md)). Corrections from it come before C1.
3. Read by heading: [M8_DESIGN](M8_DESIGN.md) §3 (houses), §6 (melody, Mourner, hiding, music box), §7.5 (checks); [M8_B2_PLAN_083](M8_B2_PLAN_083.md) §4.3 (what may be replaced); [ARCHITECTURE](ARCHITECTURE.md) "Chapter 1 state" to "Equipment, objective and journal"; [m8_b1/REVISION_080](m8_b1/REVISION_080.md) (perches, piano view, C1 questions); [SKILLS](SKILLS.md) row for this phase.
4. Give the owner a plan with the open decisions below. Build nothing before it is approved.

## 2. What C1 is
Surface act: the melody in full, the Mourner, hiding, readable clues. Gate: friends play it uncoached, solo and together ([ROADMAP](ROADMAP.md) "Phases"). Out: archive, gallery and terminal puzzles, Listener changes (C2); broadcast scene, random escape state (C3a).

## 3. What stays and what C1 replaces
The contract is one call: **`ChapterService.Complete(fact, player)`**. It checks phase, player, and the fact's permanent needs, and is the only writer. Doors, objective, journal, checkpoints and the softlock search follow the facts by themselves.

| Stand-in (`M8Chapter.StandIns`) | Fact | C1 replaces it with |
|---|---|---|
| Lockers | `map`, `keepersKey` | Real lockers; the seal needs both, so neither may move below ground |
| Signals hut | `hisCall` | His call, playable |
| Cellar | `hammers`, `clueTicket` | Found objects |
| House, mirrors | `cluePhotograph`, `clueSongbook`, `clueInscription` | Readable clue places |
| Piano | `duet` | The melody puzzle. Permanent needs: only `hisCall` and `hammers`. The clue requirement belongs to the stand-in: a correct duet is never refused because a clue was not read |
| Workroom | `card`, `musicBox` | Found objects; the music box gets its effect |

To replace one: build the real thing, let it call `Complete`, delete the stand-in part from `places/recovery/M8_B2_Patch.luau` and the place. Leave the fact's name and needs alone. If they must change, run the softlock search (`tests/Chapter.spec.luau`) and `tests/SiteCheck.luau` again. The objective texts are data in `Config/Journal`.

**Do not touch without a reason:** generator, seal levers, bolts, circuits, lift, gate, evidence, returns, equipment.

## 4. Decisions C1 needs from the owner
All kept open on purpose ([ROADMAP](ROADMAP.md) "Open after M8-B1", items 1 to 7 and 17).
1. Raised places she cannot reach: porch roof alone, house roof as two, tower and stacks (items 1, 2).
2. The loop over the two house stairs (3).
3. Parlour: is an escape fair, alone and in a group (4); what players see and hear at the piano (5); what happens when they are separated (6).
4. Parlour windows: intact, broken, climbable or not (7).
5. Her body size (17).
6. Narrative wording: everything on screen is provisional and much of [M8_DESIGN](M8_DESIGN.md) is still a proposal.

## 5. Technical notes
- **Spare the Listener.** `ListenerBrain` is his alone. Share movement and strike checks with her, not his senses; she hunts by sight. He is off (`Config/Listener.Enabled`) and stays underground; his changes belong to C2.
- **An ordered routine** (walk to markers, hold, ignore senses, cannot strike) is built for the recognition scene here, because C3 needs it again.
- **Paths.** The navigation mesh ignores a `PathfindingModifier` on a part with `CanQuery` off (measured in B2.6). A monster that refuses paths through a safe place also needs a cost there, or its shortest path is refused again and again.
- **Sounds cross the levels.** 64 studs lie between them. A surface monster with sounds that carry further must be muted for players below, as `ListenerSpatial` does.
- **New walkable floors** need their name in `DropSpot`, or the evidence cannot be set down there. Run `SiteCheck.floors()`.
- **Returns** use an earlier checkpoint when the Listener is within 40 studs. She needs the same rule.
- **Flashlight:** `Player.Light`, character attribute `Flashlight`. Her sight will read the lit state on the server.

## 6. Tools
| Tool | Use |
|---|---|
| `tests/Run.luau` | All specs, on the Server during Play |
| `tests/ClientRun.luau` | Plays the chapter on the client from road to gate with real prompts; `Zones()` gives the frame cost per place. Focused window. With two clients set `C.Pause = 2` |
| `tests/ChapterRun.luau`, `tests/SiteCheck.luau` | Server helpers; doors against rules in 13 states; `floors()`, `recover(player)` |
| `ServerStorage` hooks | `RoundTest`, `ChapterTest`, `StepTest`, `EvidenceTest`, `TransportTest`, `EquipmentTest`, `VaultTest`, `ListenerTest` |
| Attributes on `ServerStorage` | `EscapeState`, `ListenerEnabled`, `RoundAdmitTime`, `RoundReturnDelay`, `RoundTestLoadFail`, `RoundTestLoadDelay` |

`ClientRun` walks the stand-ins by fact name. When C1 replaces one, teach the driver the new interaction, so the run from road to gate stays a regression test.

## 7. Never proven so far
Four players; the same user really rejoining (needs a published test place); real phones; real latency; anybody playing without the developer.
