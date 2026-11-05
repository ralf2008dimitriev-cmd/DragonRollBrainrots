-- Gameplay fingerprint for the map remake: one line per category, "<name>=<count>:<checksum>". Run before and after a
-- rebuild (python3 tools/check.py build/fingerprint.luau); equal lines mean nothing the game touches moved, resized or
-- lost a gameplay tag/attribute. Positions are rounded to 0.01 studs, angles to 0.01 degrees, other numbers to 0.0001.
-- Each item is written as a string and hashed; the checksum is the sum of the hashes, so part order does not matter.
-- Set DETAIL to a category name (e.g. "Walls") to get that category's sorted item strings instead, to diff two runs.
local DETAIL = nil
local CS = game:GetService("CollectionService")

local function c(x) return ("%d"):format(math.floor(x * 100 + 0.5)) end
local function v3(v) return c(v.X) .. "," .. c(v.Y) .. "," .. c(v.Z) end
local function ang(a)
	-- +180 and -180 are the same angle: fold both to -180 so rounding noise at the seam can't flip the string
	return ("%d"):format((math.floor(math.deg(a) * 100 + 0.5) + 18000) % 36000 - 18000)
end
local function cf(f)
	local rx, ry, rz = f:ToOrientation()
	return v3(f.Position) .. "@" .. ang(rx) .. "," .. ang(ry) .. "," .. ang(rz)
end
local function val(x)
	local t = typeof(x)
	if t == "number" then return ("%d"):format(math.floor(x * 10000 + 0.5))
	elseif t == "CFrame" then return cf(x)
	elseif t == "Vector3" then return v3(x) end
	return tostring(x)
end
local function attrs(p, names)
	local out = {}
	for _, n in ipairs(names) do out[#out + 1] = n .. "=" .. val(p:GetAttribute(n)) end
	return table.concat(out, ";")
end
local function shape(p) return p:IsA("Part") and p.Shape.Name or p.ClassName end
local function body(p) return shape(p) .. "|" .. cf(p.CFrame) .. "|" .. v3(p.Size) .. "|" .. tostring(p.CanCollide) end

local function hash(s)
	local h = 0
	for i = 1, #s do h = (h * 31 + s:byte(i)) % 2147483647 end
	return h
end
local lines, details = {}, {}
local function emit(name, items)
	local sum = 0
	for _, s in ipairs(items) do sum = (sum + hash(s)) % 4294967296 end
	lines[#lines + 1] = ("%s=%d:%08x"):format(name, #items, sum)
	details[name] = items
end
local function parts(root, keep)
	local out = {}
	if root then
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("BasePart") and (not keep or keep(d)) then out[#out + 1] = d end
		end
	end
	return out
end
local function map(list, f)
	local out = {}
	for _, p in ipairs(list) do out[#out + 1] = f(p) end
	return out
end

local Map = workspace:FindFirstChild("Map")
local function tagged(tag) return map(CS:GetTagged(tag), function(p) return p end) end

emit("Path", map(parts(Map and Map:FindFirstChild("Path")), body))
emit("Gates", map(tagged("Gate"), function(p) return cf(p.CFrame) .. "|" .. v3(p.Size) .. "|" .. attrs(p, { "MinSpeed", "World" }) end))
emit("Obstacles", map(tagged("Obstacle"), function(p)
	local s = body(p) .. "|" .. attrs(p, { "Kind", "Moving" })
	if CS:HasTag(p, "Slider") then s ..= "|slider|" .. attrs(p, { "BaseCF", "Range", "Freq", "Phase", "Glide" }) end
	return s
end))
emit("Eggs", map(tagged("EggPedestal"), function(p)
	local prompt = p:FindFirstChildOfClass("ProximityPrompt")
	local m = p.Parent
	local box = m:IsA("Model") and select(2, m:GetBoundingBox()) or p.Size
	return v3(p.Position) .. "|" .. attrs(p, { "World", "Size" }) .. "|"
		.. (prompt and val(prompt.HoldDuration) .. "," .. val(prompt.MaxActivationDistance) or "noprompt") .. "|" .. v3(box)
end))
-- walls: collidable parts under Map.Wall plus TrackWall-tagged parts anywhere, each once, with its TrackWall flag
local wallSet, walls = {}, {}
for _, p in ipairs(parts(Map and Map:FindFirstChild("Wall"), function(d) return d.CanCollide end)) do wallSet[p] = true end
for _, p in ipairs(CS:GetTagged("TrackWall")) do wallSet[p] = true end
for p in pairs(wallSet) do walls[#walls + 1] = body(p) .. "|" .. tostring(CS:HasTag(p, "TrackWall")) end
emit("Walls", walls)
local hub = {}
for _, p in ipairs(CS:GetTagged("Treadmill")) do hub[#hub + 1] = "Treadmill|" .. body(p) .. "|" .. attrs(p, { "Tier", "SpeedPerSecond" }) end
for _, tag in ipairs({ "ShopStand", "MutationMachine", "MachineCore" }) do
	for _, p in ipairs(CS:GetTagged(tag)) do hub[#hub + 1] = tag .. "|" .. body(p) end
end
for _, p in ipairs(CS:GetTagged("MachineRing")) do hub[#hub + 1] = "MachineRing|" .. attrs(p, { "BaseCF" }) end
local spawn = workspace:FindFirstChild("SpawnLocation")
hub[#hub + 1] = spawn and "SpawnLocation|" .. body(spawn) or "SpawnLocation|missing"
emit("Hub", hub)
-- plots: collidable now, or made collidable by Plots.lua once bought (ShownTransparency), plus spawns and upgrade pads
emit("Plots", map(parts(workspace:FindFirstChild("Plots"), function(d)
	return d.CanCollide or d:GetAttribute("ShownTransparency") ~= nil or d:IsA("SpawnLocation") or CS:HasTag(d, "PlotUpgrade")
end), body))
-- (map remake) every part under Map that collides, is touched or is hit by rays and queries (the egg jump counts any
-- queryable part under the ball), so a decoration built with part() instead of deco() shows up; eggs have their line
local eggsF = Map and Map:FindFirstChild("Eggs")
emit("Solids", map(parts(Map, function(d)
	return (d.CanCollide or d.CanTouch or d.CanQuery) and not (eggsF and d:IsDescendantOf(eggsF))
end), function(p)
	return p.Name .. "|" .. body(p) .. "|" .. tostring(p.CanTouch) .. "|" .. tostring(p.CanQuery) .. "|" .. tostring(p.Anchored)
end))
-- (map remake) how many instances carry each gameplay tag
local tagCounts = {}
for _, tag in ipairs({ "TrackFloor", "TrackWall", "MapWall", "Gate", "Obstacle", "Slider", "EggPedestal", "ShopStand",
	"MutationMachine", "MachineCore", "MachineRing", "Treadmill", "PlotUpgrade" }) do
	tagCounts[#tagCounts + 1] = tag .. "=" .. #CS:GetTagged(tag)
end
emit("Tags", tagCounts)

if DETAIL then
	local items = table.clone(details[DETAIL] or {})
	table.sort(items)
	return table.concat(items, "\n")
end
return table.concat(lines, "\n")
