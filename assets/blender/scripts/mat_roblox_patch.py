"""Generate places/recovery/M7_PowerRoomMaterials_Patch.luau (material patch v3, #072D + #073 passage pipe and valve).

Run from the repo root (plain Python, no Blender):  python assets/blender/scripts/mat_roblox_patch.py
Inputs: kit layout and mesh manifest (#069), roblox_texture_manifest.json (#072), hero bake reports (tint references).
"""
import json
import os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
OUT = os.path.join(ROOT, "places", "recovery", "M7_PowerRoomMaterials_Patch.luau")


def load(*p):
    return json.load(open(os.path.join(ROOT, *p), encoding="utf-8"))


L = load("assets", "blender", "kit", "powerroom_kit_layout.json")
OLD = {f"{a}_{p}": m["mesh_id"] for a, v in load("assets", "blender", "kit", "roblox_asset_manifest.json")["assets"].items()
       for p, m in v["meshes"].items()}
T = load("assets", "textures", "roblox_texture_manifest.json")
TEX = {k: v["image_id"] for k, v in T["textures"].items()}
NEW = {k: i for f in T["meshes_v072"].values() for k, i in f["meshes"].items()}
assert len(TEX) == 45 and all(TEX.values()) and len(NEW) == 13


def lin(h):
    return [(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4) for c in (int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))]


def hexs(rgb):
    s = [(12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055) for c in rgb]
    assert max(s) <= 1
    return "".join(f"{round(c * 255):02X}" for c in s)


def tint_ref(asset, part):
    return load("assets", "textures", "bakes", f"{asset}_v072", "report.json")["parts"][part]["recipe"]["tint_ref"]


# --- MaterialVariants: name -> base material, StudsPerTile, colour, normal, roughness, metalness (0 = none)
VARIANTS = {
    "UNS_L1_FormworkConcrete": ("Concrete", 8, "L1_FormworkConcrete", None),
    "UNS_L2_PaintedBand": ("Concrete", 8, "L2_PaintedBand", None),
    "UNS_L3_WornFloor": ("Slate", 10, "L3_WornFloor", None),
    "UNS_L4_CeilingConcrete": ("Concrete", 8, "L4_CeilingConcrete", None),
    "UNS_L6_DarkRust": ("CorrodedMetal", 4, "L6_DarkRust", None),
    "UNS_L7_GalvanisedSteel": ("Metal", 4, "L7_GalvanisedSteel", "L7_Steel"),
    "UNS_L7_BareSteel": ("Metal", 4, "L7_BareSteel", "L7_Steel"),
    # #073: galvanised maps on a CorrodedMetal base, so PassagePipe loses the orange rust but keeps its Material
    "UNS_L7_ServicePipe": ("CorrodedMetal", 4, "L7_GalvanisedSteel", "L7_Steel"),
}
var_rows = []
for n, (base, stud, s, shared) in VARIANTS.items():
    nor = TEX[f"{shared or s}_Normal"]
    met = TEX[f"{shared}_Metalness"] if shared else 0
    var_rows.append(f'\t{{ "{n}", "{base}", {stud}, {TEX[s + "_Color"]}, {nor}, {TEX[s + "_Roughness"]}, {met} }},')

# #073: aged painted steel (dielectric) recombined from uploaded maps: neutral steel colour under the painted band's
# normal and roughness, tinted by the part Color. No new texture.
var_rows.append(f'\t{{ "UNS_L7_PaintedSteel", "Metal", 2, {TEX["L7_GalvanisedSteel_Color"]}, '
                f'{TEX["L2_PaintedBand_Normal"]}, {TEX["L2_PaintedBand_Roughness"]}, 0 }},')

# --- parts per variant: (path, old colour) grouped by (variant, new colour, old colour)
groups = {}
# Neutral darkening tuned in engine (#072D, V1b Level 8): full metalness reflects the skybox indoors, so the authored
# steel albedo (0.40-0.50) glowed almost white. These keep the approved #069 brightness.
GALV, GALV_THIN, BARE = "7A7A7A", "606060", "484848"


def put(variant, path, old, new="FFFFFF"):
    groups.setdefault((variant, new, old.lstrip("#").upper()), []).append(path)


SHELL_L1 = ["WallNorth_1", "WallNorth_2", "WallNorth_Lintel1", "WallSouth", "WallEast_1", "WallEast_2", "WallEast_Lintel1",
            "WallWest", "PassageWallNorth", "PassageWallSouth"]
for p in SHELL_L1:
    put("UNS_L1_FormworkConcrete", f"Shell.{p}", "40464A")
for p in ("RoomFloor", "PassageFloor"):
    put("UNS_L3_WornFloor", f"Shell.{p}", "36393A")
for p in ("RoomCeiling", "PassageCeiling"):
    put("UNS_L4_CeilingConcrete", f"Shell.{p}", "282C30")
# the two wall pipes share a name: "#<diameter>" selects one
put("UNS_L7_GalvanisedSteel", "Props.WallPipe#1", "5E6468", GALV)
put("UNS_L7_GalvanisedSteel", "Props.WallPipe#0.6", "464A4E", GALV_THIN)  # keeps its darker step next to the main run
put("UNS_L7_ServicePipe", "Props.PassagePipe", "4E3E32", "6E675E")  # #073
put("UNS_L7_PaintedSteel", "Props.ValveWheel", "781E1A", "6A3A32")  # #073: oxide red
for p in L["parts"]:
    if p["name"] == "PipeRun_WallPipe":
        continue
    if p["name"].startswith("Band_"):
        put("UNS_L2_PaintedBand", f"Kit.{p['name']}", p["color"])
    else:
        put("UNS_L7_GalvanisedSteel", f"Kit.{p['name']}", p["color"], GALV)
KIT_RULE = {"Kit_Pilaster_16_Shaft": ("UNS_L1_FormworkConcrete", "FFFFFF"), "Kit_Pilaster_16_Band": ("UNS_L2_PaintedBand", "FFFFFF"),
            "Kit_Transformer_Wear": ("UNS_L6_DarkRust", "FFFFFF")}
# small steel hardware was dark (#2A2D2F): bare steel with a neutral darkening, not bright metal
for k in ("Kit_Pilaster_16_Shoe", "Kit_Pipe_Bracket_Bracket", "Kit_BreakerSurround_Hasp"):
    KIT_RULE[k] = ("UNS_L7_BareSteel", BARE)

# --- hero and label meshes: path, old mesh, new mesh, texture set, tint (None = opaque markings)
JB, JT = tint_ref("JunctionBox", "Body")[1:], tint_ref("JunctionBox", "Trim")[1:]
TX, ST = tint_ref("Transformer", "Body")[1:], tint_ref("Switchgear", "Trim")[1:]
SG_REF, SG_BASE = lin(tint_ref("Switchgear", "Body")), lin("#4C5848")
HERO = {"Kit_JunctionBox_Body": ("JunctionBox_Body", JB), "Kit_JunctionBox_Trim": ("JunctionBox_Trim", JT),
        "Kit_Switchgear_Trim": ("Switchgear_Trim", ST), "Kit_Transformer_Body": ("Transformer_Body", TX),
        "Kit_JunctionBox_Labels": ("L8_Markings", None), "Kit_JunctionBox_Warning": ("L8_Markings", None),
        "Kit_Transformer_Face": ("L8_Markings", None), "Kit_BreakerSurround_Label": ("L8_Markings", None)}
hero_rows = []
for m in L["meshparts"]:
    path, mesh = f"Kit.{m['instance']}.{m['name']}", m["mesh"]
    new = mesh
    if mesh == "Kit_Switchgear_Body":  # keep the 4 approved cabinet tints, relative to the bake reference
        s, tint = "Switchgear_Body", hexs([r * c / b for r, c, b in zip(SG_REF, lin(m["color"]), SG_BASE)])
    elif mesh == "Kit_Switchgear_Face":  # Switchgear_4 = SG-1 ... Switchgear_1 = SG-4
        s, tint, new = "L8_Markings", None, f"Kit_Switchgear_Face_SG{5 - int(m['instance'].split('_')[1])}"
    elif mesh in HERO:
        s, tint = HERO[mesh]
    elif mesh in KIT_RULE or m["color"] == "#5E6468":
        v, c = KIT_RULE.get(mesh, ("UNS_L7_GalvanisedSteel", GALV))
        put(v, path, m["color"], c)
        continue
    else:
        continue  # cables, lamps, painted frames, porcelain: unchanged
    hero_rows.append(f'\t{{ "{path}", {OLD[mesh]}, {NEW[new]}, "{s}", {json.dumps(tint) if tint else "false"} }},')

part_rows = "\n".join(
    f'\t{{ "{v}", "{n}", "{o}", {{\n' + "".join(f'\t\t"{p}",\n' for p in ps) + "\t} }," for (v, n, o), ps in groups.items())
SETS = ["JunctionBox_Body", "JunctionBox_Trim", "Switchgear_Body", "Switchgear_Trim", "Transformer_Body", "L8_Markings"]
set_rows = "\n".join(
    f"\t{s} = {{ {', '.join(str(TEX[f'{s}_{m}']) for m in ('Color', 'Normal', 'Roughness', 'Metalness'))} }}," for s in SETS)
var_text, hero_text = "\n".join(var_rows), "\n".join(hero_rows)
n_parts = sum(map(len, groups.values()))

src = f'''--!strict
-- M7-P3 PowerRoom materials, patch v3 (#073). GENERATED by assets/blender/scripts/mat_roblox_patch.py: regenerate,
-- do not edit by hand.
-- Edit mode only (command bar or Studio MCP execute_luau), on a place with the #069 kit (M7_PowerRoomKit_Patch.luau,
-- for example UNSEALED_M7_P3_KIT_INTEGRATED.rbxl). Needs access to the owner's private assets (user 9225283024).
-- Idempotent and in place: only MeshId, Color, MaterialVariant and SurfaceAppearance change. Material (physics,
-- footsteps, Listener noise), Size, CFrame, colliders, prompts and lights are untouched.
-- REVERT = true restores the #069 state exactly. Revert this patch before rebuilding or reverting the kit patch.
local REVERT = false

local AssetService = game:GetService("AssetService")
local MaterialService = game:GetService("MaterialService")
local room = workspace.Facility.Rooms.PowerRoom

-- MaterialVariant: name, BaseMaterial, StudsPerTile, colour, normal, roughness, metalness (0 = none)
local VARIANTS = {{
{var_text}
}}
-- variant, new Color, #069 Color, parts ("#n" = the child whose Size.Y is n)
local PARTS = {{
{part_rows}
}}
-- texture set: colour, normal, roughness, metalness
local SETS = {{
{set_rows}
}}
-- part, #069 mesh, v072 mesh, texture set, TintMask colour (false = opaque markings)
local HERO: {{ {{ any }} }} = {{
{hero_text}
}}

local function uri(id: number): string
	return `rbxassetid://{{id}}`
end

-- Names may contain dots ("TrayBracket_-50.5_Bracket"), so match names against the rest of the path, never split on ".".
local function walk(parent: Instance, rest: string, diameter: number?): BasePart?
	for _, c in parent:GetChildren() do
		if c.Name == rest and c:IsA("BasePart") and (not diameter or math.abs(c.Size.Y - diameter) < 1e-3) then
			return c
		elseif string.sub(rest, 1, #c.Name + 1) == c.Name .. "." then
			local hit = walk(c, string.sub(rest, #c.Name + 2), diameter)
			if hit then
				return hit
			end
		end
	end
	return nil
end

local function find(path: string): BasePart
	local bits = string.split(path, "#")
	local part = walk(room, bits[1], tonumber(bits[2]))
	assert(part, `M7_PowerRoomMaterials_Patch: missing {{path}}`)
	return part
end

for _, v in VARIANTS do -- ours only, by name
	local old = MaterialService:FindFirstChild(v[1] :: string)
	if old then
		old:Destroy()
	end
	if not REVERT then
		local mv = Instance.new("MaterialVariant")
		mv.Name = v[1] :: string
		mv.BaseMaterial = (Enum.Material :: any)[v[2]]
		mv.StudsPerTile = v[3] :: number
		mv.ColorMap = uri(v[4] :: number)
		mv.NormalMap = uri(v[5] :: number)
		mv.RoughnessMap = uri(v[6] :: number)
		mv.MetalnessMap = if v[7] ~= 0 then uri(v[7] :: number) else ""
		mv.Parent = MaterialService
	end
end

local base: {{ [string]: string }} = {{}}
for _, v in VARIANTS do
	base[v[1] :: string] = v[2] :: string
end
local painted = 0
for _, g in PARTS :: {{ {{ any }} }} do
	for _, path in g[4] do
		local p = find(path)
		assert(p.Material.Name == base[g[1]], `{{path}}: Material {{p.Material.Name}}, expected {{base[g[1]]}}`)
		p.MaterialVariant = if REVERT then "" else g[1]
		p.Color = Color3.fromHex(if REVERT then g[3] else g[2])
		painted += 1
	end
end

local templates: {{ [number]: MeshPart }} = {{}}
for _, h in HERO do
	local p = find(h[1]) :: MeshPart
	local id = if REVERT then h[2] else h[3]
	if p.MeshId ~= uri(id) then
		if not templates[id] then
			templates[id] = AssetService:CreateMeshPartAsync(uri(id), {{
				CollisionFidelity = Enum.CollisionFidelity.Box, -- visual only: never collides or queries
				RenderFidelity = Enum.RenderFidelity.Automatic,
			}})
		end
		local size = p.Size
		p:ApplyMesh(templates[id])
		p.Size = size
	end
	for _, c in p:GetChildren() do
		if c:IsA("SurfaceAppearance") then
			c:Destroy()
		end
	end
	if not REVERT then
		local set = SETS[h[4]]
		local sa = Instance.new("SurfaceAppearance")
		sa.AlphaMode = if h[5] then Enum.AlphaMode.TintMask else Enum.AlphaMode.Overlay
		sa.Color = if h[5] then Color3.fromHex(h[5]) else Color3.new(1, 1, 1)
		sa.ColorMap, sa.NormalMap, sa.RoughnessMap, sa.MetalnessMap = uri(set[1]), uri(set[2]), uri(set[3]), uri(set[4])
		sa.Parent = p
	end
end
assert(painted == {n_parts} and #HERO == {len(hero_rows)}, "M7_PowerRoomMaterials_Patch: incomplete")
return {{ reverted = REVERT, variants = #VARIANTS, parts = painted, hero = #HERO }}
'''
open(OUT, "w", encoding="utf-8", newline="\n").write(src)
print(json.dumps({"OK": True, "bytes": len(src), "variants": len(VARIANTS), "parts": n_parts, "hero": len(hero_rows)}))
