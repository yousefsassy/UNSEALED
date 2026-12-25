# Where UNSEALED's sounds come from

Permanent rules for every sound of the game (owner, 2026-12-25, #096). The Listener's own sounds stay as accepted ([assets/audio/README](../assets/audio/README.md)); machinery sounds follow these rules when their turn comes.

## Rules
1. **Real recordings before generated sound**, in this order:
   1. professional sound effects: the licensed partner catalogue of the Creator Store first (no upload), then professional libraries such as Sonniss GDC;
   2. licensed field recordings (Freesound and others);
   3. original recordings and performances made for UNSEALED;
   4. generated or synthesised sound **only with the owner's explicit yes for that sound**. ElevenLabs credits are never spent without asking.
2. **Licence first.** Before a file is prepared, its own page is read: author, licence, commercial use, credit. No page, no licence, no sound. Nothing ripped from games, films or records; no "NonCommercial" licence; nothing registered with Content ID.
3. **Every external sound has a row** in [INVENTORY](../assets/audio/external/INVENTORY.md): name, author, link, licence, credit, use, original format, changes, approval. It is written by the script; do not edit it by hand.
4. **The owner decides by ear.** Claude cannot hear: it chooses by name, description, pitch, level and noise. "Measured" never means "listened to".
5. **Upload only after the owner's yes** to that sound: private, by the owner's account, through Studio, never offered on the Creator Store. Then the id goes into the inventory and [assets/README](../assets/README.md).
6. **Never pass a recording on as a recording.** Originals, prepared copies and the listening page stay on this PC, out of Git, out of every shared place file and never published.
7. The Mourner: a grown, exhausted human woman. No choir, no child, no scream, no known song. Her ordinary hum has no tune, so that the tune keeps its meaning. **The final melody is the owner's; no sourcing work chooses it.** One exception, by the owner (#097): at the moment of a catch she speaks, deepened and devilish.

## Sources
| Source | Licence | Upload needed | Notes |
|---|---|---|---|
| **Creator Store, partner catalogue** (Pro Sound Effects, APM Music) | free inside Roblox | no | Search with `AssetService:SearchAudioAsync` and `Artist`; the general search returns mostly community uploads, whose rights cannot be checked: not used. Names can mislead (the present snow step is "Dragon Footsteps 27") |
| **[Sonniss GDC bundles](https://sonniss.com/gameaudiogdc/)** | [licence 2.0](https://sonniss.com/gdc-bundle-license/): commercial games, royalty-free, no credit. No passing on, not even edited; no AI training | yes | Professional files, 2015 to 2020 searched by track list; only single files were fetched, from the mirror Sonniss links for 2015 to 2019. The 2020 bundle came from the same mirror, which Sonniss does not itself link for that year. Newer bundles: the owner can download them in a browser |
| **[Freesound](https://freesound.org)** | per sound. Used: CC0 (free) and CC BY (free with credit). Not used: BY-NC, Sampling+ | yes | **Their site asks automated readers to stay away, so Claude does not crawl it:** the owner names a sound or opens the page. Without signing in there is only a lossy preview: for listening only. The original needs the owner's free account |
| **[FreePats](https://freepats.zenvoid.org)**, [VSCO 2 CE](https://github.com/sgossner/VSCO-2-CE), [Salamander](https://github.com/sfzinstruments/SalamanderGrandPiano) | CC0; CC0; CC BY 3.0 | yes | Single piano notes in full quality |
| **[Pixabay](https://pixabay.com/service/license-summary/)** | free, commercial, no credit | yes | Many entries are copies from Freesound: take the original. Some are registered with Content ID: not used |
| **[Free Sound Library by Alesia-Davina](https://alesiadavina.com)** | [own licence 1.0](https://alesiadavina.com/license/): commercial games, editing, pitching and layering, no credit. No passing on, no Content ID, no AI training or voice cloning | yes | One performer, 1,886 spoken horror lines with their words, no AI. Files are only given out through the site's own button: the owner clicks and saves |

OpenGameArt asks AI tools to stay away: not searched by Claude.

## Workflow
1. Fetch single files, not whole bundles, into `assets/audio/external/originals/<source>/`. They are data: nothing in them is executed, and they are never changed.
2. Describe source and cuts in `assets/audio/external/sounds.json` (the only file to edit by hand), or the reason why a recording was refused.
3. `python assets/audio/scripts/prepare_external.py` (about 35 s; needs numpy, scipy, ffmpeg) cuts, cleans low rumble, fades, levels, closes loops, measures and writes:
   - `external/prepared/*.wav`: 48 kHz, 16 bit; mono for anything with a place in the world, stereo for ambience only. One file holds all takes of a sound, so **one sound is one upload**; the game plays parts of it, as `Config/DuetAudio` already does.
   - `external/prepared/AUDITION.html`: the listening page. Opens in any browser, needs no network.
   - `external/INVENTORY.md` and `external/report.json` (levels, takes, checksums of originals and copies).
4. It fails if a file clips, peaks above -1 dBTP, starts or ends with a click, or if a loop's seam is rougher than its content. Level: -18 LUFS momentary at most (loops -20, ambience -24); hard sounds such as steps and relays reach the peak limit first and stay lower. The balance is made in the game.
5. The owner listens and chooses. A chosen preview is replaced by its original and prepared again; then upload, id, one line in the config, test in the game.

## Credits the game owes
Only if the sound is used. Where: an in-game credits page and the experience description, in the wording of the inventory.
- "Buzzing Relay" by iainmccurdy (Freesound), CC BY 4.0, edited.
- "Stactic_003_Ethereal.wav" by AlienXXX (Freesound), CC BY 4.0, edited.
- "Salamander Grand Piano" by Alexander Holm, CC BY 3.0, edited.

## A human voice for the Mourner (recommended, not decided)
No library offers what the duet needs: one woman, one state of mind, the same voice for hum, single notes and breath, stopping where the scene stops. A short session does.
- **Who:** one adult woman with an untrained, slightly low voice. Not a singer's performance. Someone the owner knows, or a voice actor.
- **How:** a quiet, soft-furnished room, 15 to 20 cm from the microphone, a little to the side; mouth closed; 48 kHz, 24 bit WAV; no effects, no noise reduction; 20 seconds of the empty room.
- **State:** late, tired, waiting, not performing sadness. As if nobody could hear.
- **What** (about 30 minutes, everything three times): 1) two minutes of absent-minded humming without a tune, with breath and pauses; 2) eight single held notes at the piano's own height (188, 211, 237, 251, 282, 316, 355, 376 Hz; the piano plays each one first), 2 to 3 seconds, let go rather than ended; 3) breaths in and out, a swallowed start, a hum that breaks off; 4) two notes, then silence.
- **All eight notes,** so that the owner can still choose any melody afterwards.
- **Paper:** a written permission to use, edit and publish the recording in the game, without a time limit. No imitation of the voice by AI.
