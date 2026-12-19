# #074 handoff: PowerRoom lighting and atmosphere

Start brief, written at the #073 closeout (2026-12-19). **#074 is not started and not authorised.** It links to its sources; if they disagree, the source wins ([INDEX](INDEX.md), "Authority").

## 1. Goal
Lighting quality, atmospheric depth, visual readability, practical illumination, material response and horror atmosphere, informed by the Fanix study and our material standard. It also decides the **final PowerRoom artistic acceptance**, which #073 left pending.

**Closed:** geometry, materials, architectural detailing and the interrupted-maintenance storytelling are approved. No further modelling or composition pass unless a genuine defect is found.

## 2. Starting point
- **Place:** `places/UNSEALED_M7_WORKING.rbxl`, 430,444 B, SHA-256 `e6474e4d7a99781d1f8a809c9dd4716310b4fa01732ac29592430a4e3b041979`, 63 scripts `2648:0a806faf`. Read-only twin: `UNSEALED_M7_P3_COMPOSITION_APPROVED.rbxl`. Recheck both before the first change, and take a BEFORE copy.
- **Global Lighting (read from the checkpoint):** Realistic, PrioritizeLightingQuality on, Ambient and OutdoorAmbient (76,82,94), Exposure 0.35, Brightness 0, EnvironmentDiffuse 0.2, EnvironmentSpecular 0.3, ShadowSoftness 0.2. Effect values: [VISUAL_DIRECTION](VISUAL_DIRECTION.md) §3.
- **PowerRoom lights (read from the checkpoint):**

| Light | Type | Brightness / Range / Angle | Shadow | Colour |
|---|---|---|---|---|
| `Lights.TaskLamp` | Spot | 4 / 26 / 110 | yes | `#E8A64A` |
| `Lights.SwitchgearWorkLamp` | Spot | 1.6 / 20 / 100 | yes | `#E8A64A` |
| `Lights.CeilingTubeDim` | Surface | 0.65 / 36 / 180 | no | `#98B6C6` |
| `Lights.TubeSpillFill` | Point | 0.35 / 20 | no | `#9FB3BF` |
| `Lights.TunnelDoorLamp` | Spot | 1.2 / 18 / 110 | no | `#D6C8B0` |
| `Lights.PassageLamp` | Point | 0.8 / 12 | no | `#E8A64A` |
| `MainBreaker.ReadyLamp.ReadyGlow` | Point, off until ready | 0.8 / 5 | no | `#E8A64A` |

## 3. Constraints
- **Budget room left:** PowerRoom has 7 of 8 lights and **2 of 2 shadows**; the facility has 30 of 32 and 7 of 8. A new shadow means moving one or an approved budget change.
- **Code-driven lights:** TaskService looks lights up by name and raises the tube to 1.4 at power-on. Don't rename or move them, and keep the tube's Studio brightness below 1.4 ([M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §4.1).
- **Flashlight is code:** `src/shared/Config/Flashlight.luau` (1.8 / 45 / 50°), edited in Git and synced by Rojo, never through Studio MCP. Earlier decision Q6 keeps its values unchanged, so changing them needs an explicit go-ahead.
- **Global Lighting affects all six rooms**, including the approved #067 lighting.
- **Colour code:** cyan for circulation, amber for task, red for vault and alarms only. Never use exposure from concept images or Fanix renders as a target.
- All 81 composition parts have `CastShadow = false`. Turning on beam shadows is a #074 choice with a cost to measure.

## 4. What the room needs (evidence: `docs/screenshots/M7_P3_composition_073/final/BOARD_after_matrix.jpg`)
1. **T2's story is nearly invisible** at Level 21 without the flashlight: cables and taped ends disappear.
2. **Ceiling and beams** fall to black at Level 21. They read at Level 8.
3. **Passage valve** is high and dim; the passage lost its one clear accent.
4. **No contact shadow** under cabinets, transformers and along the skirting.
5. **Level 8 and Level 21 look like two different rooms.** Level 8 is evenly lifted and flat; Level 21 has contrast but crushes the corners. Flashlight-only cabinet luma is 0.58 at Level 8, 7.71 at 10 and 30.14 at 21. The cause is inferred (coarse light voxels at low levels), not proven.
6. **Metal** reads evenly grey at Level 8 and better at 21; metalness mostly reflects the night sky indoors.

More inputs: [M7_P3_COMPOSITION_073](M7_P3_COMPOSITION_073.md) §7.

## 5. Reference study and material standard
- **From Fanix (reference only, no files in the game):** dark neutral surfaces, saturation only in small functional accents, sparse motivated sources with real falloff, one accent at the end of a sightline ([M7_P3_MATERIAL_STUDY](M7_P3_MATERIAL_STUDY.md) §3).
- **Why Roblox looks flatter, and what each technique can do here:** study §4.3 and §5A. Roblox has no ambient occlusion or bounce from local lights; contact shadow must come from bakes or decals, bounce from a dim fill light.
- **Method already proposed:** study §5A.1. Candidate global A/B: Ambient −15 to −30 %, Exposure 0.15–0.25, EnvironmentSpecular 0.5, ShadowSoftness.
- **Material response:** [MATERIAL_STANDARD](MATERIAL_STANDARD.md) and [M7_P3_MATERIAL_LIBRARY](M7_P3_MATERIAL_LIBRARY.md) §9–10. Change light before materials, which are approved.

## 6. Carried forward from #073 (unresolved)
| Item | What is known | What would close it |
|---|---|---|
| **Two movement waypoint timeouts** | Scripted walk right after closing the JB-2 panel: from (−62, −91), targets (−65.5, −86) and (−66.6, −82) each missed the 9 s limit; the character ended at (−66.3, −82.8) and the breaker still worked. No collider overlaps those spots, and composition parts don't collide. Cause unknown | Repeat with and without the composition, and with and without opening the panel first; log WalkSpeed and position |
| **Spectator camera while jumping** | Offline replay: it can touch the valve, flanges and other ceiling-level pieces. Standing: no contact in 45,000 simulated poses | See it on a real second client, then the owner accepts or asks for a fix |
| **Powered-room captures** | None exist for the composed room; a script error lost them | Capture B, C, D, E (below) after power-on at Levels 8 and 21. **Needed as #074's BEFORE** |
| **Human and multiplayer spectator validation** | Never done on this room | Owner walk, plus a 2-client test |
| **Level 8 vs 21 lighting and flashlight** | §4 item 5 | Decide which level is the art target and the minimum acceptable read at the other |

Also open: the tunnel beyond the N doorway rendered lit in some Level 8 captures and dark in others from the same camera. Check this before trusting any Level 8 A/B.

## 7. Capture and measurement setup
Play mode, 1475×764, focused Studio window, FOV 70, Levels 8 and 21, flashlight off and on, unpowered and powered. Position → target:

| View | Camera | Target |
|---|---|---|
| A passage | −24, −95.4, −84.6 | −52, −94.2, −86 |
| B room entry | −35, −95.4, −84 | −62, −95.5, −89 |
| C T1 feeds | −55.5, −95.4, −92 | −61, −92.6, −79 |
| D T2 maintenance | −57.5, −95.4, −92.5 | −46, −92.6, −99.5 |
| E looking back | −66.3, −95.4, −92 | −43, −93.6, −91 |
| F valve | −25.2, −95.4, −85.6 | −31, −91.6, −79.6 |

- Helpers: `places/recovery/M7_KitCaptureHelpers.luau`. Unpowered sources: `docs/screenshots/M7_P3_composition_073/final/raw/`.
- **Performance baseline (#073):** 16.67 ms at both levels; GPU 1.50–1.74 ms at Level 8 and 2.00–4.01 ms at Level 21, single noisy samples. Repeat samples in #074, because lighting is mostly GPU cost.
- Judge with the criteria in [M7_P3_PROPOSAL](M7_P3_PROPOSAL.md) §4.5. The owner judges the art.
- Skills: the M7 row of [SKILLS](SKILLS.md) (lighting passes and performance checks).

## 8. Decisions needed in the #074 brief
1. **Scope:** PowerRoom lights only, or also the facility-wide global Lighting A/B that the study planned as #074 (§8)? The two differ: the global one changes all six rooms. Proposed: PowerRoom lights first, then global settings as captures only.
2. **Flashlight:** may `Config/Flashlight.luau` change, or is it evaluation only?
3. **Target level:** is Level 21 the art target, with Level 8 as the minimum readable version?
4. **Shadows:** keep 2 per room, or allow a third for this room?
5. **Contact shadow:** are soft decals allowed (a new texture), or light placement only?
