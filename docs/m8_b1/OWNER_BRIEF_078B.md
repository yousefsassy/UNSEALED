# Owner brief #078B (frozen record, verbatim)

The owner's requirements for the revised M8-B1 layout, 2026-12-23. Answered by [M8_B1_PLAN_078B](../M8_B1_PLAN_078B.md).

---

#078B — M8-B1: Gameplay-driven and narrative-driven layout revision

I have reviewed your M8-B1 layout proposal with my creative and technical advisor. Your proposal is a strong foundation, but I want one focused revision before approving construction.

The following represents my creative direction. Challenge individual suggestions if you identify a better solution, explain the trade-offs, and distinguish confirmed requirements from provisional spatial decisions.

Continue using M8_DESIGN.md as the authoritative working design, alongside the approved #077B revision 2 and relevant project documentation.

## 1. Fundamental design objective

Remember why we suspended M7.

UNSEALED must become a substantial, memorable, narrative-driven cooperative survival horror experience, not a technically functional collection of puzzle rooms.

The graybox must establish not only whether players can navigate Chapter 1, but whether its architecture supports:

- Psychological horror and suspense.
- Meaningful investigation and exploration.
- Distinct monster counterplay.
- Environmental storytelling.
- Cooperative and solo gameplay.
- Purposeful backtracking.
- Memorable encounters.
- An emotionally coherent finale.
- Long-term replayability.

Do not prioritize geometric connectivity at the expense of gameplay quality.

## 2. Preserve the strong foundations

Retain unless a demonstrated problem requires changing them:

- The six principal surface locations.
- The expanded Listening Gallery.
- The Records Archive.
- The culvert and lane shortcuts.
- The gallery-to-landing shortcut.
- The maintenance stair route from the underground to the sound mirrors.
- Reserved expansion space for the bunkhouse and pump plant.
- Disposable graybox construction.
- Immutable historical checkpoints.
- The prohibition on final art and gameplay implementation during B1.
- Separate approval gates for construction, saving and committing.

Do not restart the strategic planning process or unnecessarily redesign the entire chapter.

## 3. Surface compound and yard

I like the concept of a remote mountain listening station with a dense operational compound surrounded by a convincing sense of isolation.

However, the current surface arrangement risks becoming a central rectangular yard surrounded by individual puzzle buildings.

I do not want players repeatedly crossing the same empty yard to complete errands.

Refine the surface to provide:

- Fast but exposed crossings.
- Slower routes offering intermittent cover.
- Meaningful opportunities to break line of sight.
- Corners, building silhouettes and environmental obstructions that support the Mourner's sight-based hunting.
- Opportunities to observe her safely before making movement decisions.
- Shortcuts that reward exploration and preparation.
- Distinct approaches to important buildings.

Use simple graybox cover elements, such as low walls, industrial equipment, sheds and service structures, where appropriate.

Avoid both extremes: an excessively exposed compound where survival is unfair, and an excessively covered compound where the Mourner becomes harmless.

Identify potential infinite chase loops, but reserve actual chase-balance validation for C1.

The desired experience is that crossing the compound involves decisions about how to travel, not merely where to travel.

## 4. Map scale and spatial depth

The original underground facility felt too small, which was one of the reasons for our strategic pivot.

Ensure the revised Chapter 1 feels like a substantial expedition rather than a small collection of buildings connected to the old map.

However:

- Do not invent arbitrary minimum map dimensions or playtime requirements.
- Do not artificially enlarge corridors or add empty walking distances.
- Prioritize meaningful playable depth within each location.
- Reserve opportunities for expansion after the owner walkthrough and gameplay testing.
- Do not add the bunkhouse or pump plant merely to increase map size.

The residence, generator house and Listening Gallery should feel like meaningful locations, not single-purpose puzzle boxes.

## 5. Residence — emotional and horror centre

The residence must become one of the most memorable locations in Chapter 1.

It is not simply a building containing a piano puzzle. It is the couple's former home, the location of the Mourner's recognition, and a major source of psychological horror.

Plan the architecture around the existing melody sequence:

- The piano and incomplete score.
- A window near the piano where the Mourner can appear.
- A believable exterior approach toward that window.
- Her potential break-in and subsequent search.
- Sufficient space for four players to react, separate, hide or escape.
- Closets accessible without necessarily passing directly through her.
- Distinct interior sightlines and escape decisions.
- Her recognition route through the residence, including the entrance, lamp, workroom and waiting position.
- Positions from which players can observe the recognition sequence while retaining control.

Use placeholder geometry and markers only. Do not implement these events in B1.

The workroom must remain inaccessible before the intended unlock. Ensure its inside-only door, cellar, windows and alternative routes cannot accidentally bypass the melody progression.

The melody reaches her memory. She grants access to the workroom. Preserve that narrative and mechanical relationship.

I want the residence to feel inhabited by remembrance, disturbing to explore and increasingly meaningful as players discover the story.

## 6. Sound mirrors and finale

Treat the sound mirrors as a defining architectural landmark of UNSEALED.

They connect:

- The station's acoustic research.
- Environmental melody clues.
- The Mourner and the Listener.
- The exhaust shaft.
- The Listener's possible emergence.
- The chapter's final emotional sequence.

They must not become an ordinary outdoor clearing with a ventilation opening.

Establish their approximate scale, spatial arrangement and recognizable silhouettes with inexpensive graybox geometry.

Plan the relationships between:

- The sound mirrors.
- The vent house and shaft exit.
- The Signals Hut and broadcast position.
- The Mourner's future recognition position.
- The Listener's potential C3b emergence and movement route.
- Player observation positions.
- The final route toward the gate.

The location should be recognizable during early exploration but gain a different emotional meaning when players return after discovering the truth underground.

Do not implement cinematics, final models, music or monster routines.

## 7. Underground expansion

I support the Listening Gallery's division into the Horn Hall, Silent Room, Workstation and shaft lobby.

Ensure these environments offer distinct spatial experiences.

- **Horn Hall:** a substantial, oppressive acoustic research chamber, not an ordinary room containing horns.
- **Silent Room:** a contrasting environment with an intentional sense of acoustic isolation and refuge.
- **Workstation:** an investigative and personal space connecting the Listener to his wife and the station's research.
- **Maintenance stairwell:** a believable industrial route connecting the underground exhaust infrastructure to the surface.

The existing six underground rooms must be preserved in historical checkpoints, but their geometry in M8_WORKING is not sacred.

If a modification beyond the five proposed cuts materially improves gameplay, navigation or the chapter's structure, propose it and explain its necessity.

Do not preserve an inferior layout merely because we previously invested time in its art.

Equally, do not discard existing work without a demonstrated reason.

## 8. Records Archive and safe-room connections

The second Records Archive entrance is potentially beneficial, but review its consequences.

Ensure:

- Both entrances respect the intended progression and authorization conditions.
- The additional corridor entrance cannot bypass the Security Terminal puzzle.
- The terminal's limited circuit allocation remains meaningful.
- Players cannot become trapped inside because of a power change.
- The safe room cannot automatically trivialize every nearby Listener encounter.
- There is adequate space for four players and checkpoint recovery.

Preserve the second entrance if these requirements can be satisfied.

Record actual monster behavior and safe-room exploitation as later C2 validation requirements rather than claiming B1 proves them.

## 9. Exhaust shaft and vertical separation

I agree with the switchback stair/ramp approach instead of requiring a ladder.

Architecturally, consider it an exhaust shaft with associated maintenance access.

Check:

- Four-player traversal capacity.
- Players passing one another where necessary.
- Monster clearance around turns and ramps.
- Vertical headroom.
- Absence of unintended falls and traps.
- The relationship between the underground damper, upper damper and future emergence position.

The 64-stud elevation difference may be retained provisionally if suitable for architecture and traversal.

However, do not justify zone isolation through the Listener's hearing radius.

The original handoff identifies structural noise that may propagate regardless of distance. Correct zone-aware noise and monster behavior belong to B2 and the subsequent monster phases.

Choose the vertical separation based on physical layout and gameplay, not as a substitute for proper zone isolation.

## 10. Correct the door and progression state table

Review the proposed door-state matrix against M8_DESIGN.md sections 3, 5 and 7.

### Outer gate

The final expedition escape must remain gated by the required broadcast.

Distinguish clearly between:

- Initial compound entry.
- Normal surface exploration.
- The three post-vault escape scenarios.
- Returning to the surface.
- Reaching the Signals Hut.
- Completing the broadcast.
- Authorizing final escape through the gate.

The final gate must not permit premature chapter completion.

If a physical gate is temporarily opened for navigation testing, label that as a test override, not the intended gameplay state.

Resolve how players enter the compound from the road if the arrival-state gate is closed.

### Seal and lift

Distinguish initial authorized descent, the proposed containment closure, return by lift, and return by exhaust shaft.

Ensure the temporary ladder does not establish incorrect future gameplay assumptions.

### Other doors

Review:

- The workroom doors.
- Both Records Archive entrances.
- Gallery access and the landing shortcut.
- The checkpoint shutter.
- The culvert and lane.
- Both shaft dampers.

Ensure no unintended route bypasses the approved progression, while preserving the fail-open emergency conditions required during the final act.

Do not implement gameplay logic in B1. Establish an accurate spatial and logical state specification for B2.

## 11. Do not treat two exits per room as an absolute rule

Multiple routes are useful, but not every physical room needs two doors.

Horror benefits from a mixture of:

- Interconnected spaces.
- Exposed routes.
- Intimidating narrow passages.
- Optional dead ends.
- High-risk rooms containing worthwhile discoveries.
- Deliberate choke points.

The requirement is that no mandatory progression route becomes unfairly or permanently blocked.

Do not sacrifice suspense or architectural believability simply to maximize graph connectivity.

Where a route is intentionally unavoidable, identify the future encounter restrictions or counterplay that will make it fair.

Also distinguish the lift and shaft as alternative surface-return routes, both leading into the mandatory surface finale and final expedition escape.

## 12. Spatial gameplay and narrative markers

Add inexpensive placeholder markers showing where major future interactions and encounters will occur.

Surface markers:

- Station introduction, lockers and initial equipment.
- Generator controls.
- Signals Hut equipment and broadcast position.
- Piano.
- Incomplete score and potential clue locations.
- Repair investigation.
- Mourner window encounter.
- Recognition route.
- Workroom unlock.
- Music box and release card.
- Hiding places.
- Seal mechanism.
- Shaft emergence.
- Finale observation positions.

Underground markers:

- Landing checkpoint.
- Existing wiring puzzle.
- Security Terminal.
- Records Archive investigation.
- Horn and bearing puzzle.
- Silent Room.
- Listener workstation.
- Vault evidence.
- Optional artifact.
- Shaft dampers.
- Safe checkpoint and hiding positions.
- Future Listener movement and emergence route.

These are spatial markers, not implemented gameplay or finalized narrative details.

Their purpose is to allow me to experience and evaluate the chapter's proposed flow during the owner walkthrough.

## 13. Technical verification refinements

Retain your verification discipline, with these refinements:

- Reconcile the diagrams, room coordinates, connection list, door positions and state table.
- Treat the 450-new-part allowance as a provisional budget, not a reason to compromise important spatial design.
- Validate route permissions separately for players, the Listener and the future Mourner.
- Do not demand monster navigation through intentionally player-only routes or safe rooms.
- Mark temporary ladder traversal separately from actual future lift behavior.
- Validate clearance using appropriate physical bodies as well as PathfindingService where applicable.
- Distinguish physical navigation tests from actual monster AI, chase fairness and multiplayer validation.
- Test the state-specific routes with the actual relevant gates and shutters configured.
- Distinguish intentionally unavoidable destinations from rooms that can meaningfully be bypassed.
- Check unreachable floors, drop risks, tight turns and traversal bottlenecks.
- Ensure the recovery script is safely repeatable, including modifications to existing geometry and hidden dressing.
- Verify all historical checkpoints and M8_BEFORE remain untouched.
- Confirm M8_WORKING is writable.
- Keep temporary graybox lighting readable while documenting deferred per-zone lighting and performance budgets.

Do not claim that geometry checks establish gameplay quality or multiplayer fairness.

## 14. Scope discipline

This remains M8-B1.

No:

- Final environment art.
- Blender production work.
- Final textures or materials.
- New production audio or music.
- Cinematics.
- Final animations.
- Gameplay code changes.
- Monster implementation.
- New gameplay systems.
- Publishing, uploading or pushing.
- Unauthorized saving or committing.

Do not reopen settled strategic decisions or expand the milestone unnecessarily.

## 15. Required revised proposal

Return one focused revised plan containing:

1. The revised surface layout diagram.
2. The revised underground layout diagram.
3. Important internal spatial arrangements, particularly the residence.
4. The intended gameplay purpose of each location.
5. Surface sightlines, exposed routes, cover routes and hiding opportunities.
6. Placeholder interaction, encounter and narrative positions.
7. A corrected door and escape-state table.
8. Any revised geometry cuts, with justification.
9. Updated navigation and validation criteria.
10. A concise list of changes from your previous proposal.
11. Remaining uncertainties that require the actual graybox walkthrough or later playtests.

Use your independent judgment. If any of my suggestions are contradictory, impractical or harmful to the game, explain why and recommend a better alternative.

The aim is to reach a sufficiently strong plan for construction, not to achieve theoretical perfection through endless revisions.

Remain in Plan mode. Do not begin construction until I approve the revised proposal.
