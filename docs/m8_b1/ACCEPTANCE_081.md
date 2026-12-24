# M8-B1 acceptance and closeout (#081, frozen record, 2026-12-24)

**M8-B1 is accepted and closed. The #080 graybox is the spatial baseline of Chapter 1.** Acceptance covers layout, geometry, architectural identity and provisional navigation. It does not certify fairness, multiplayer, performance, final visuals or horror pacing. Open items and their phases: [ROADMAP](../ROADMAP.md) "Open after M8-B1". Next: [M8_B2_HANDOFF_081](../M8_B2_HANDOFF_081.md).

## Files
| File | State | Size | SHA-256 |
|---|---|---|---|
| `places/UNSEALED_M8_B1_GRAYBOX080_APPROVED.rbxl` | Read-only, approved | 477,694 B | `8a92ce14e4ce6a3f3a7acac496f1b9e24f9dbc737f4bf809a8bdea1543d71ef5` |
| `places/UNSEALED_M8_WORKING.rbxl` | Same bytes, start of B2 | 477,694 B | same |
| `places/UNSEALED_M8_B1_GRAYBOX080_BEFORE.rbxl` | Read-only, the #079 layout | 474,359 B | `1198295fc4257807a8f28339d70d1cd6140e2dd7cb546ae9aaec98c03c306464` |

## Closeout checks
| Check | Evidence | Result |
|---|---|---|
| The build in the walked window matches the documented fingerprint `2416 3c57133a` | Direct, before the save | **Passed** |
| The saved file, opened again, equals the build made by the recovery script | Direct: 2,463 rows, tolerance 0.001 stud, 0 missing, 0 extra | **Passed** |
| `M8_Blockout.luau` rebuilds #080 on the saved file, on #079 and on itself | Direct | **Passed**, `2416 3c57133a` each time |
| Revert, then `M8_Blockout_079.luau` from clean | Direct | **Passed**, `1435 0cda4880`, then `2216 85e33773` |
| Underground, #079 against #080 | Direct: 1,510 rows, 0 differences | **Passed** |
| Scripts in the saved file | Direct: 65 equal to the repo (`2730:11768ad2`), plus the graybox's `TestNamesKey` | **Passed** |
| Lighting, storage, scripts, sound and every other service, #079 against #080 | Direct comparison of names and main properties | **Passed**, identical |
| Other place files | Direct: all 47 earlier files keep their hashes, `UNSEALED_M8_BEFORE.rbxl` included | **Passed** |
| Boot and unit specs on a copy of the saved file | Simulated: one client in Studio | **Passed**, 156 of 156, server booted, round reached Expedition |

- **Raw fingerprint of the saved file:** once loaded it reads `2416 adec0935`, not `3c57133a`, because saving rounds numbers. #079 behaved the same way. Compare with a tolerance, or run the script first.
- **Human-tested:** the owner's own walk of #080. No timings or notes were recorded.
- **Not rerun:** the route, climbing and sightline checks of [REVISION_080](REVISION_080.md), because the geometry is unchanged. They remain simulated.
- **Untested:** frame rate, a real second player, fairness, fear, pacing.
- **Known and harmless:** one asset warning in the console (`rbxassetid://203785492`) appears in both the #079 and #080 places.

## The owner's message, word for word
> #081 — M8-B1 acceptance, checkpoint and B2 handoff
> I have completed my walkthrough of #080 and approve the revised Chapter 1 graybox. The residence, compound layout and overall spatial direction are accepted.
> We are ready to close M8-B1. No further graybox redesign is requested.
> 1. Acceptance
> Accept #080 as the official M8-B1 spatial baseline.
> This acceptance covers the layout, geometry, architectural identity and provisional navigation. It does not certify gameplay fairness, multiplayer behavior, performance, final visuals or horror pacing.
> 2. Preserve unresolved issues
> Keep the following explicitly documented and assigned to the appropriate future phases:
>
> * Mourner rooftop and elevated-position exploits.
> * Solid rooftop silhouette geometry deviation.
> * Two-stair pursuit loop and potential infinite kiting.
> * Parlour escape fairness for solo and multiplayer.
> * Piano encounter visibility, warning cues and lantern positioning.
> * Multiplayer piano encounter behavior when players are separated.
> * Intact, broken and traversable window states.
> * Listener corner snagging.
> * Lift rail collision defect.
> * Temporary ladder and catch blocks.
> * Provisional entrance boundary and invisible barriers.
> * Actual door permissions and progression rules.
> * Frame rate, multiplayer testing and chapter pacing.
>
> Do not attempt to fix these during closeout. Do not silently downgrade or remove them.
> The seal closing behind the lift is accepted in principle, subject to reliable reopening, multiplayer synchronization and protection against permanently trapping players.
> 3. Save and checkpoint
> I authorize saving the accepted #080 build into `UNSEALED_M8_WORKING.rbxl`, provided all preservation and verification requirements pass.
>
> * Verify the accepted walkthrough build matches the documented #080 fingerprint.
> * Create a clearly named, immutable M8-B1 approved checkpoint following existing project conventions.
> * Preserve the previous #079 layout and its independent recovery script.
> * Preserve all historical approved checkpoints and M8 backups.
> * Verify the saved working file and approved checkpoint.
> * Confirm that the underground and existing gameplay scripts have not been unintentionally modified.
> * Verify that the final #080 recovery script reconstructs the accepted layout.
>
> 4. Documentation and local commit
> Update the authoritative project documentation to mark M8-B1 complete and accepted.
> Preserve the frozen strategic plan, original approvals and historical reports.
> Record the outstanding risks and their assigned phases. Update the milestone, roadmap, decisions, index, place registry and development log as appropriate.
> I authorize a scoped local commit for the verified M8-B1 closeout. Do not include unrelated changes.
> Do not push, publish or upload anything.
> 5. Prepare the M8-B2 handoff
> Create `docs/M8_B2_HANDOFF_081.md` for a completely fresh standalone Claude session.
> Include:
>
> * Current repository and checkpoint identities.
> * Authoritative documents and required reading order.
> * Accepted spatial baseline.
> * Existing gameplay systems and architectural constraints.
> * Approved Chapter 1 progression and dependencies.
> * M8-B2 scope and boundaries.
> * Known defects, temporary mechanisms and outstanding decisions.
> * Deferred C1, C2, C3 and D responsibilities.
> * Required regression and multiplayer verification.
> * Any genuine contradictions that must be resolved before implementation.
>
> M8-B2 must establish the functional Chapter 1 progression without prematurely implementing the Mourner, final narrative cinematics, environmental art or the complete finale.
> Do not begin M8-B2 implementation.
> 6. Final report
> Provide the checkpoint paths, hashes, local commit identity, verification results, unresolved issues and handoff path.
> Clearly distinguish simulated checks, human-tested results and untested behavior.
> Stop after M8-B1 closure and handoff preparation.
