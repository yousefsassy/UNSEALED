# UNSEALED: guide for the 3D artist

For the person who makes the models (decorations, walls, monsters, items, puzzle pieces) and for their Claude. The owner sets the creative direction; you build it.

## 1. What the game is
*Some things were never meant to be opened.* A narrative co-op (1–4 players) first-person survival horror game on Roblox. Former employees return to a sealed 1987 facility under snow-covered mountains. It is psychological and suspense-led, with minimal blood. It is not an SCP clone, not a jumpscare game and not a simulator.

Read, in this order:
1. [GDD](GDD.md) §1–2: vision, creative references, story.
2. [VISUAL_DIRECTION](VISUAL_DIRECTION.md): palette, light, space recipes, monsters, puzzle looks.
3. [assets/README](../assets/README.md): scale, axes, export settings, and how every existing model was made.
4. [M8_DESIGN](M8_DESIGN.md): the chapter being built now. Only entries marked **[CONFIRMED]** are settled.

## 2. Set up your PC
Install [Claude Code](https://claude.com/claude-code) with **your own Claude subscription**, Git, Roblox Studio, Blender 5.3 and [uv](https://docs.astral.sh/uv/).

Get the project, and ask the owner for three things that are not in Git: the current place file (`UNSEALED_M8_C1A2_VOICES.rbxl`, goes in `places/`), the `fwjelaa` folder (goes in `C:\Vaults\fwjelaa`) and the `skills` folder (goes in `%USERPROFILE%\.claude\skills`).

```powershell
git clone https://github.com/yousefsassy/UNSEALED.git "C:\Projects\The Unsealed"
```

Plugins:
```powershell
claude plugin install superpowers@claude-plugins-official
claude plugin marketplace add DietrichGebert/ponytail
claude plugin install ponytail@ponytail
claude plugin marketplace add C:\Vaults\fwjelaa
claude plugin install fwjelaa@fwjelaa
```

Tools Claude connects to:
```powershell
claude mcp add --scope user blender -- uvx mcp-for-blender
uvx mcp-for-blender install-addon
claude mcp add --scope user --transport http context7 https://mcp.context7.com/mcp
```
Then enable the add-on in Blender (Edit → Preferences → Add-ons), and turn on the MCP server in Roblox Studio's Assistant settings.

**Last step, do not skip it.** Create `CLAUDE.local.md` in the project folder with this text, so your Claude knows you are not the owner:

```markdown
I am the 3D artist, not the owner. Follow docs/ARTIST_GUIDE.md.
It replaces CLAUDE.md's "Session workflow" for me. "Owner" in CLAUDE.md means the project owner, never me.
```

Skills for modeling: `fwjelaa:fwjelaa-blender-modeling`, `fwjelaa:make-model` (from a reference picture), `fwjelaa:fwjelaa-asset-import`, `animate-roblox-characters` and `universal-r15-animation-director` for animation. [SKILLS](SKILLS.md) is the full list.

**See the game:** open a **copy** of the place file in Roblox Studio and press **Play**. The Mourner is switched on in it and walks above ground, around the house.

## 3. Art rules
- **Darkness first.** One motivated light per space. Shapes must read as silhouettes.
- **Grounded architecture, impossible phenomena.** Raw concrete, steel, pipes and analog machines that look believable.
- **Underground:** Cold War industrial, cold light. **Residence:** warm and domestic.
- **Monsters are people.** Each has a history that explains how it hunts. Designs are original; **get the silhouette approved before you detail it.**
- Never: simulator colours, cartoon shapes, SCP branding, copies of other games' creatures.
- The images in `references/` are inspiration only. Never trace them or use them as textures.

## 4. Technical rules
- **Scale:** Blender Unit System **None**, 1 unit = 1 stud. Front faces **−Y**, up is Z.
- **Pivot:** bottom centre for floor props. Wall pieces: centre of the mounting face. Ceiling pieces: top centre.
- **Meshes:** one per Roblox material. An item has at most 4. Name them `<Asset>_<Part>`.
- **Triangles:** small item about 2,000; machinery and kit pieces 60 to 2,500; a monster about 9,000.
- **Materials:** Roblox built-in Material + Color first. Textures follow [MATERIAL_STANDARD](MATERIAL_STANDARD.md). Blender shader effects do not transfer.
- **Camera:** wall decoration without collision sticks out **at most 0.19 studs** from the wall or collider. Deeper pieces need the owner's decision. Details: [ARCHITECTURE](ARCHITECTURE.md) §7.
- **Sources:** make your own geometry. No paid generators, no third-party or marketplace meshes. Textures: your own or CC0, recorded in `assets/textures/source/SOURCE_MANIFEST.json`.
- **Export:** FBX with the exact settings in [assets/README](../assets/README.md) "FBX export settings". The default export imports 100× too big.

Reuse before you build: `assets/blender/scripts/kit_lib.py` holds the palette, bevels, UVs, validation and export used for the underground facility, and `kit_build.py` shows a full family build. Running headless:

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" -b --factory-startup --python assets/blender/scripts/kit_build.py -- <family>
```
Give render outputs an absolute path: headless Blender resolves a bare relative path against the drive root. The existing build scripts overwrite their `.blend` and `.fbx` files, so copy a script before you change it for a new asset.

## 5. The Mourner
**Who she is.** The wife of the station's senior listener. He sealed the facility below; the company told her he had deserted, and she still waits where he would come home. The details of this story are proposals, not canon ([M8_DESIGN](M8_DESIGN.md) §3). Two sides of her are approved and built: a demonic one that comes out, and moments when she comes to herself and speaks normally ([HER_VOICE_098](m8_c1a/HER_VOICE_098.md)).

**How she behaves** (the model has to sell it):
- She hunts **by sight**. Players must be able to read, from a distance and in the dark, **where she is looking**: keep a face that reads against the body.
- While she hums she hunts nobody; she falls silent before she can strike.
- She does things by hand, within reach: closes a door, searches, looks into closets.
- She never goes underground. She is a person first, not a creature.

**Her body today** is a placeholder of plain parts, built by `places/recovery/M8_C1A_Patch.luau` (the last block) into `ServerStorage.M8Night.Mourner`. Yours replaces the look, not the rig:

| Keep | Value |
|---|---|
| Size | about 9 studs tall, at most 5 wide and 9 tall, arms and clothes included (still provisional) |
| Eye height | 8 studs above the floor |
| `HumanoidRootPart` | invisible 2 × 4 × 2 box, the PrimaryPart and only collider; `Humanoid` HipHeight 2.5 |
| `Head` | its own mesh, with the face on it, joined by the Motor6D `Neck` from the root. The joint sits 7.5 studs above the floor, 0.5 below the head's centre |
| Everything else | welded to the root, no collision, massless |

Her code turns and tilts **only the head** (and the whole body as she walks). Check that no hair, collar or veil cuts through when the head turns far to either side or tilts. Arms or hands that move would need new code: ask the owner first.

**Order of work:** silhouette sketches or a grey blockout → the owner approves → detail (about 9,000 triangles) → hand over as in §6.

## 6. How to hand work over
1. Work on your own branch (`art/<asset>`). Never push to `main`.
2. Deliver the build script (if any), the `.blend` in `assets/blender/`, the `.fbx` in `assets/export/`, and a render or two in `docs/screenshots/`.
3. In the pull request, list size in studs, triangles, and each mesh's Roblox Material and Color.
4. The owner imports and uploads. **Do not upload** the game's assets under your own account: the game could not use them reliably.

## 7. What not to touch
- `src/`, `tests/`, `docs/CURRENT_MILESTONE.md`, `docs/DEVLOG.md`, `docs/DECISIONS.md`, `docs/ROADMAP.md`, `CLAUDE.md`.
- Existing `.blend` and `.fbx` files that are already uploaded (see the registries in `assets/README.md`). Make a new version instead.
- The place file: look and test in your copy. Two people's `.rbxl` files cannot be merged, so only the owner's counts.
- Never publish the game.
- New puzzle **mechanics** are the owner's call. You model the pieces.

Some sounds and assets are private to the owner's account and may not load for you.
