-- Read-only check: does a saved place hold the same Rojo-managed scripts as the repo? Run from the repo root:
--   lune run places/placecheck.luau places/UNSEALED_M8_WORKING.rbxl
-- Exit code 1 if a repo file differs or is missing. A script that is only in the place shows only in the total.
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local path = process.args[1]
assert(path, "usage: lune run places/placecheck.luau <place.rbxl>")
local place = roblox.deserializePlace(fs.readFile(path))

local total = 0
for _, d in place:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		total += 1
	end
end

local function lf(text)
	return (string.gsub(text, "\r\n", "\n"))
end

local same, wrong = 0, {}
local function walk(dir, parent)
	for _, name in fs.readDir(dir) do
		local file = `{dir}/{name}`
		if fs.isDir(file) then
			walk(file, parent and parent:FindFirstChild(name))
		elseif string.match(name, "%.luau$") then
			local scriptName = string.gsub(string.gsub(name, "%.luau$", ""), "%.server$", "")
			scriptName = string.gsub(scriptName, "%.client$", "")
			local found = parent and parent:FindFirstChild(scriptName)
			if not found then
				table.insert(wrong, `missing {file}`)
			elseif lf(found.Source) == lf(fs.readFile(file)) then
				same += 1
			else
				table.insert(wrong, `differs {file}`)
			end
		end
	end
end

-- The mapping of default.project.json.
local scripts = place:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
walk("src/shared", place:GetService("ReplicatedStorage"):FindFirstChild("Shared"))
walk("src/server", place:GetService("ServerScriptService"):FindFirstChild("Server"))
walk("src/client", scripts and scripts:FindFirstChild("Client"))
walk("tests", place:GetService("ServerStorage"):FindFirstChild("Tests"))

for _, line in wrong do
	print(line)
end
print(`scripts in place: {total}; repo files equal: {same}; differ or missing: {#wrong}`)
process.exit(if #wrong == 0 then 0 else 1)
