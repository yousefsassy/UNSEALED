# Audio (original, procedural): The Listener (M5, #035; implemented #036; owner-accepted 2026-12-09)

**This file covers the Listener only.** Recordings from elsewhere: [external/INVENTORY.md](external/INVENTORY.md), rules in [docs/AUDIO_SOURCING.md](../../docs/AUDIO_SOURCING.md). Listening file for the Creator Store sounds: `soundboard/`.

**Status at M5 closure:** 18 Listener WAVs uploaded (private, owner account) and wired; the owner's manual listening check passed all five points (warning audible, windup distinct from the warning, crouch/walk/sprint distinct, ambience does not mask critical cues, overall volume acceptable for the slice). Machinery (breaker, vault) audio: **rejected, deferred to M7** (below). Backlog: `docs/ROADMAP.md`.

Every sound here is synthesised by `scripts/listener_sfx.py` from sine partials, filtered noise and resonators. No samples, downloads or external generators are used, so the owner holds all rights. **Uploaded 2026-12-09 (#036); IDs in `assets/README.md` and `src/shared/Config/ListenerAudio.luau`.** The runtime is implemented (`docs/ARCHITECTURE.md` "Listener audio").

- **Rebuild** (repo root, about 10 s; needs numpy, scipy, matplotlib): `python assets/audio/scripts/listener_sfx.py`. It is deterministic (one fixed seed per sound; a second run gave byte-identical WAVs). Parameters live in each `s_<sound>()` builder, and the mix volumes in `PLAYBACK`.
- **Output:** `listener/*.wav` (48 kHz, mono, 16-bit PCM), `listener/report.json` (all measurements below), `review/` (demo and spectrograms).
- **Format:** this meets the Roblox import rules (checked 2026-12-09 at create.roblox.com/docs/audio/assets): WAV, 48 kHz or less, mono, under 20 MB and under 7 min. Every file is mono because every creature sound is positional, and the 2D critical cues need no stereo image.

## Sound identity
The palette follows the anatomy:
- **Ribcage:** an inharmonic resonator bank (partials 1, 1.47, 2.09, 2.56, 3.31, 4.18, 5.07) driven by shaped noise.
- **Tendons:** stiff-string partials with a beating detuned twin. Pitch glides carry tension (rising) and release (falling).
- **Bones:** free-bar modes with a hollow tube resonance and a contact click.
- **Industrial texture:** band-limited grit with sparse metallic ticks.

A 35 Hz high-pass on every file keeps sub-bass out. There are no roars, groans, screams, drones or stingers.

## Library (measured; `report.json`)
Every file is levelled to **-18 LUFS momentary max** with a true-peak ceiling of **-1 dBTP**. Where a file hit the ceiling first, it stays quieter (Presence, Wake, Hunt, Footsteps). Takes in a variation family share one level. The mix comes only from the proposed `Volume`, so states are deliberately not equally loud. Bands are the energy fractions <60 / 60–250 / 250–1k / 1k–4k / >4k Hz.

| File | Function | Kind | s | LUFS-M max | dBTP | Lead ms | Bands | Volume | Loop seam* |
|---|---|---|---|---|---|---|---|---|---|
| `Listener_Presence_Loop` | 1 Dormant presence | loop | 8.0 | -18.7 | -1.1 | 0.4 | .03/.30/.47/.19/.01 | 0.18 | 0.16 |
| `Listener_Wake` | 2 Wake | one-shot | 2.5 | -19.1 | -1.1 | 0.1 | .00/.62/.27/.08/.03 | 0.55 | |
| `Listener_Listen_Loop` | 3 Listening resonance | loop | 6.0 | -18.0 | -6.6 | 0.0 | .00/.06/.88/.06/.00 | 0.28 | 0.51 |
| `Listener_Warning` | 4 Detection warning (critical) | one-shot | 1.8 | -18.0 | -5.6 | 0.0 | .00/.00/.74/.25/.01 | 0.90 | |
| `Listener_Retarget` | 4b Retarget warning (critical) | one-shot | 1.4 | -18.0 | -5.9 | 0.1 | .00/.00/.74/.25/.01 | 0.90 | |
| `Listener_Hunt_Loop` | 5 Hunting | loop | 3.2 | -21.8 | -1.1 | 0.7 | .02/.70/.24/.03/.02 | 0.40 | 0.10 |
| `Listener_Footstep_01…06` | 6 Footsteps | 6 variations | 0.32 | -22.1 | -1.1…-1.6 | ≤0.1 | .00/.35–.46/.06/.28–.38/.19–.24 | 0.45 | |
| `Listener_Windup` | 7 Attack windup (critical) | one-shot | **0.80** | -18.0 | -1.2 | 0.2 | .00/.00/.42/.32/.27 | 0.85 | |
| `Listener_Strike_01…03` | 8 Strike | 3 variations | 0.6 | -20.0 | -1.1…-3.7 | ≤0.1 | .00/.22–.28/.66–.72/.05/.00 | 0.75 | |
| `Listener_Lost_Loop` | 9 Lost / searching | loop | 6.0 | -18.0 | -5.0 | 0.1 | .00/.00/.95/.04/.00 | 0.28 | 0.17 |
| `Listener_PostKill` | 10 PostKill resonance | one-shot | 3.0 | -18.0 | -4.2 | 0.0 | .00/.82/.16/.02/.00 | 0.45 | |

\* Loop seam: the sample step across the wrap ÷ the file's 99th-percentile sample step (below 1 means the wrap is smoother than ordinary content). Loops are cross-faded (equal power) from a longer render, filtered as a repeating signal, and Hunt is rotated so the wrap falls in a decay.

Other checks: 0 clipped samples, |DC| ≤ 0.0003, no leading silence (first sample above -30 dB of peak ≤ 0.7 ms). 18 files, 3.4 MB.

### What each sound does
- **Presence (loop):** a low ribcage hum that breathes on a 4 s cycle (the DormantIdle breath), with faint grit and a restrained creak at 2.6 s and 6.6 s (the hand twitch). Low-passed at 3.5 kHz, so it never masks the cue band.
- **Wake:** follows the Wake clip's beats. A stump twitch (0.0 s), a hip-rise creak (0.45 s), the tendons tightening (rising glide, 0.9 s), two chest knocks (1.32 s, 1.52 s) with a ribcage bloom, and the stump snapping (2.28 s).
- **Listen (loop):** a high ribcage shimmer with a 6 Hz tremor in 1.5 s pulses (the Listen clip's tremor), plus a faint sympathetic string. Also for the arrival pause in Investigating.
- **Warning (critical):** *da-da-DAAA*. Two dissonant tendon plucks (a minor second plus a tritone, 0.11 s apart, onset at the first sample), then a taut 13 Hz tremolo swell. A quarter of its energy sits in 1–4 kHz. Its timbre is far from every ambient loop (mel distance 0.54–0.72).
- **Retarget (critical):** the same voice (it means the same danger) with a different motif: three falling plucks, then a shorter swell. It is close to Warning by design (timbre 0.06, rhythm 0.04). The owner should judge by ear whether it needs more contrast.
- **Hunt (loop):** a 3+3+2 pulse on a 0.2 s grid (HuntRun steps every 0.2 s). Each pulse is a ribcage thrum, a tendon pluck and a bone knock, over a faint 9 Hz string agitation. It has no constant noise bed.
- **Footsteps (6 variations):** a hock-spur heel knock (hollow, 150–200 Hz), three knuckled toe clicks 12–24 ms apart, a rear-toe click and a grit scuff. Play them on the clips' `Footstep` / `Footstep2` markers.
- **Windup (critical, exactly 0.8 s = AttackWindup):** a ratchet being wound. Bone clicks accelerate from 14 to 45 per second, rising in pitch, over a tendon pulled up an octave with a tremolo that speeds from 8 to 30 Hz, and air drawn through the ribs. It cuts at 0.8 s, where the strike takes over. It reads from the first frame (first click at 0 ms). Its timbre distance to the ambient loops is 0.80–1.19, and to Warning 0.37.
- **Strike (3 variations):** the tendon snaps free (a pitch drop to 1/3 in 60 ms: the release), then a hollow bone impact, a short 92 Hz thump and debris ticks.
- **Lost (loop):** a faint ribcage bed with irregular, rising "questioning" plucks (never on a grid) and stump clicks between scans.
- **PostKill (3.0 s = PostKillPause):** a low ribcage bloom decaying, slackening tendons sagging about a semitone (release) and a stump twitch at 1.05 s (the clip's listen-down).

## Review package (`review/`)
- `Listener_Audio_Demo.wav` (86 s; `.mp3` copy for phones). Every sound at its proposed volume, with 0.8 s gaps, and loops played twice so the seam can be heard. It ends with a 12 s in-context sequence: presence, warning, hunt with steps every 0.2 s, windup into strike, and PostKill. Times: `Listener_Audio_Demo_cues.json`.
- `Listener_Audio_Spectrograms.png`: one row per sound (first take of each family), 0–8 kHz.
- What a reviewer should listen for: the windup is recognisable inside 0.8 s and is clearly not the warning; nothing reads as a roar, groan or stinger; the presence is felt rather than heard; loops have no click at the wrap.

## Runtime architecture (as designed in #035; implemented in #036, see `docs/ARCHITECTURE.md` "Listener audio" for the final contract)
Where this section and ARCHITECTURE differ, ARCHITECTURE wins (for example, default character sounds are removed by `MovementAudioController`, and the tuned values live in `Config/ListenerAudio.luau`).

### Requirement
The affected player must hear the warning, the retarget cue and the attack telegraph even when the Listener is distant, behind walls, or streamed out of their client.

### Spatial alone cannot do this
- `Workspace.StreamingEnabled` is on with `StreamingMinRadius` 64, and the Listener model uses `ModelStreamingMode.Default`. Beyond 64 studs a client may not have the model, so it gets neither its Sounds nor its `Cue`/`CueId` attributes.
- A positional sound fades to nothing past its max distance. The Audio API's acoustic simulation would also muffle it through walls.
- Attributes are coalesced, so two cues in one tick (telegraph then retarget) collapse into one.

The warning is given ≥3 s before a hunt precisely so the player can react from a distance, so it must not depend on distance.

### Split
**A. Spatial (every client, cosmetic, from replicated state).**
- Presence, Listen, Lost and Hunt loops follow the model's `State` attribute: one loop at a time, 0.3 s crossfade.
- Wake plays on the `wake` cue attribute.
- Footsteps play on the clip markers `Footstep`/`Footstep2`, from `Animator.AnimationPlayed` on the client.
- Strike plays on the AttackStrike `Strike` marker; PostKill plays when the PostKill track plays.
- The spatial windup plays for bystanders from the telegraph.
- All of this lives in a client controller that plays on an `AudioEmitter` under the Listener's root and dies with the model when it streams out.

**B. Critical (only the affected player, 2D, guaranteed).**
- One server→client `RemoteEvent` named `ListenerCue`, fired by `ListenerService.playCue` with `FireClient(cue.player, kind, cueId, serverTime)`, where `serverTime = workspace:GetServerTimeNow()`.
- `kind` is one of `"Warning"` (the investigation warning, sent to the warned player), `"Retarget"` (the newcomer), `"Telegraph"` (the attack target) and `"Cancel"` (an attack in flight was withdrawn before its strike, sent to that target).
- The client plays a 2D AudioPlayer → AudioDeviceOutput through a `Critical` fader.

### Security and fairness
- The event is one-way, with no client→server counterpart. Nothing acknowledges playback, and damage never waits on the client: the windup and strike stay in `ListenerService`, and the 3 s warning record, per-hunt and per-character records, retargeting, cancellation and safe-zone rules are unchanged.
- The payload exposes no hidden AI information: no position, direction, state, target list or timer beyond what the cue itself means. The cue goes only to the player it concerns, and teammates still hear the spatial version when they are close.
- It is rate-limited by the brain itself: one warning per hunt, retargets at least TargetSwitchLock (2 s) apart, and telegraphs at least the windup plus AttackCooldown (3.3 s) apart.

### Timing, loading and permissions
- **Late arrival:** the client computes `late = GetServerTimeNow() - serverTime`. A Telegraph starts at `TimePosition = clamp(late, 0, 0.6)`, so the release still lines up with the server's strike. If `late` > 0.6, it plays only the last 0.2 s.
- **Expiry:** Warning and Retarget play if `late` < 2.5 s; after that the 3 s lead is mostly spent and the hunt sound takes over.
- **Duplicates:** the client keeps the last `cueId` and drops repeats.
- **Preload:** at join, `ContentProvider:PreloadAsync` the three critical assets and the loops. A cue that fires before its asset has loaded falls back to the always-on visual twin (a later UI task).
- **Owner and permissions:** upload under the account that owns the experience. Audio is private by default and must be granted to the experience. Fresh uploads can need moderation and preload time (20–60 s), so check that every id loads (`IsLoaded` / `PreloadAsync` status) in a live 2-client test before acceptance.
- **Streaming:** the critical path is independent of it. For the spatial path, `ModelStreamingMode.Atomic` on the Listener would keep the rig streaming as one unit. That is an observation only, not changed here.

### Concurrency and priority
- **Critical bus:** one voice. Telegraph (3) > Retarget (2) > Warning (1). A newer cue of equal or higher priority replaces the current one with a 50 ms fade; a lower one waits until the current one ends, unless it expires first. `Cancel` stops a Telegraph within 50 ms and never a Warning or Retarget.
- **Ducking:** while a critical cue plays, tween the creature-loop fader by -6 dB (release 0.3 s).
- **Creature:** one loop, at most 2 footstep voices (round-robin over 6 takes, never the same take twice in a row, pitch ±4 %, volume ±1.5 dB, 80 ms per-name cooldown) and at most 3 one-shots. Never randomise the Warning, Retarget or Windup: they are learned signals.

### Initial attenuation and volumes
Uses the AudioEmitter distance curve: full volume to Min, then fading to silent at Max.

| Sound | Volume | Min / Max (studs) | Notes |
|---|---|---|---|
| Presence loop | 0.18 | 6 / 45 | |
| Listen, Lost loops | 0.28 | 8 / 60 | |
| Hunt loop | 0.40 | 10 / 90 | |
| Wake | 0.55 | 10 / 90 | |
| Footsteps | 0.30 patrol, 0.38 investigate, 0.45 hunt | 6 / 55 | By state |
| Windup (spatial, bystanders) | 0.60 | 8 / 70 | |
| Strike | 0.75 | 8 / 80 | |
| PostKill | 0.45 | 8 / 70 | |
| Warning, Retarget (2D, affected player) | 0.90 | – | Critical fader |
| Windup (2D, target) | 0.85 | – | Critical fader; the target gets the 2D version only (no doubling) |

**Accessibility (later UI task):** a caption and visual twin for Warning, Retarget and Telegraph.

## Upload approval request (done in #036: 18 assets, IDs in `assets/README.md`)
18 audio assets: the 18 WAVs in `listener/`. Uploaded once each through Studio (Asset Manager or Explorer), private, under the experience owner (user 9225283024), with no Robux, no distribution on the Creator Store, and no duplicates. Free uploads are capped at 100 per 30 days unverified, or 2,000 if ID-verified. Record the IDs in `assets/README.md`. Smaller alternative: 12 assets, with 3 footstep takes and 1 strike take, plus pitch variation.

## Machinery sounds (#036, #037): REJECTED by the owner. NOT approved for upload. Not uploaded, not wired
**Do not upload `machinery/*.wav`.** They are kept as research and as the source script, not deleted. Deferred to M7: real, licensed recordings picked by the owner.
`scripts/machinery_sfx.py` (reuses `listener_sfx.py`; deterministic; run from the repo root) writes `machinery/Breaker_Activate.wav`, `machinery/Vault_Open.wav`, `machinery_sha256.txt` and `report.json`. **The owner listened to five revisions in #037 and rejected the approach** ("not convincing"): revision 1 was a thin clack and a 3.2 s bolt/scrape/boom; the next revisions were too loud and too noisy, and a bell ring came from my plate-mode partials (removed in rev 4). Rev 5 (breaker 4.2 s, vault 12.6 s laid out on the 11 s door timeline, peak -10 dBFS, damped clanks, no sustained ring) was not approved either: the owner chose **real recordings instead of synthesis**, to be picked or supplied by the owner (licensed or CC0; nothing is downloaded without approval). Nothing was uploaded; the WAVs in `machinery/` are the rejected rev 5 and must not be uploaded. Brief from the owner: heavy Cold War underground research facility; breaker = heavy mechanical switch engagement, powerful electrical contactor clunk, a brief surge, then transformers and machinery coming to life, no electronic beeps; vault = a deep, heavy mechanical unlocking (the owner's list was cut off after this); old-war metal machinery, quiet, nothing that makes the ears pop. Wiring design: `docs/ARCHITECTURE.md` "Listener audio".
