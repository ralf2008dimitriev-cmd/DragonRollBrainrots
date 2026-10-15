-- Map check: structural invariants of the built map. Run in edit mode; returns PASS or the first failure.
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local tmp = Instance.new("Folder")
RS.Config:Clone().Parent = tmp
RS.Util:Clone().Parent = tmp
local Config = require(tmp.Config)
local Util = require(tmp.Util)
tmp:Destroy()

local failure
local function check(name, ok, detail)
	if not ok and not failure then failure = ("FAIL %s: %s"):format(name, tostring(detail)) end
end

local map = workspace:FindFirstChild("Map")
if not map then return "FAIL map: workspace.Map missing" end

-- tags the game scripts rely on (Treadmill and Slider can legitimately be absent in edit mode)
for _, tag in ipairs({ "Gate", "EggPedestal", "StartPad", "Obstacle", "TrackFloor", "TrackWall", "ShopStand", "MutationMachine", "MachineCore", "MachineRing" }) do
	check("tag " .. tag, #CS:GetTagged(tag) >= 1, "no instances")
end

local spawns = map:FindFirstChild("Track") and map.Track:FindFirstChild("Spawns")
for k = 1, #Config.Worlds do
	check("spawn " .. k, spawns and spawns:FindFirstChild("World" .. k), "Map/Track/Spawns/World" .. k .. " missing")
end

-- decoration must never touch gameplay
local stadium = map:FindFirstChild("Stadium")
if stadium then
	for _, d in ipairs(stadium:GetDescendants()) do
		if d:IsA("BasePart") then
			check("decor flags", not (d.CanCollide or d.CanTouch or d.CanQuery), d:GetFullName())
		end
	end
end

-- obstacles: natural kinds only, nothing spinning or swinging, and every rock row leaves room for a Large egg
local allowed = {}
for _, kind in ipairs(Config.ObstacleKinds) do allowed[kind] = true end
local rows = {}
for _, o in ipairs(CS:GetTagged("Obstacle")) do
	local kind = o:GetAttribute("Kind")
	check("obstacle kind", allowed[kind], kind)
	if kind == "RockRow" then
		local row = o:GetAttribute("Row")
		check("rock row id", row ~= nil, o:GetFullName())
		rows[row or 0] = rows[row or 0] or {}
		table.insert(rows[row or 0], o)
	end
end
check("spinners", #CS:GetTagged("Spinner") == 0, #CS:GetTagged("Spinner"))
check("swingers", #CS:GetTagged("Swinger") == 0, #CS:GetTagged("Swinger"))
local M = Config.Map
for row, rocks in pairs(rows) do
	table.sort(rocks, function(a, b) return a.Position.X < b.Position.X end)
	local edge, widest = M.TrackX - M.TrackWidth / 2, 0
	for _, r in ipairs(rocks) do
		widest = math.max(widest, r.Position.X - r.Size.X / 2 - edge)
		edge = math.max(edge, r.Position.X + r.Size.X / 2)
	end
	widest = math.max(widest, M.TrackX + M.TrackWidth / 2 - edge)
	check("rock row gap", widest >= 16, ("row %s widest clear span %.1f"):format(tostring(row), widest))
end

-- cartoon look: smooth materials only (brainrot models on showcase pads are character art and keep theirs)
local smooth = { [Enum.Material.SmoothPlastic] = true, [Enum.Material.Neon] = true, [Enum.Material.Glass] = true, [Enum.Material.ForceField] = true }
local brainrotNames = {}
for _, b in ipairs(Config.Brainrots) do brainrotNames[b.Name] = true end
local function isBrainrotArt(d)
	local m = d:FindFirstAncestorWhichIsA("Model")
	while m do
		if brainrotNames[m.Name] then return true end
		m = m.Parent and m.Parent:FindFirstAncestorWhichIsA("Model")
	end
	return false
end
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("BasePart") and not smooth[d.Material] and not isBrainrotArt(d) then
		check("material", false, d:GetFullName() .. " is " .. d.Material.Name)
	end
end
-- grandstands, crowd and floodlight towers are gone
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("BasePart") and ({ StandRow = true, StandBase = true, StandBack = true, Fan = true, LightPole = true, Floodlight = true })[d.Name] then
		check("stands gone", false, d:GetFullName())
	end
end
-- the mountain is biome soil with grass on every walkable top
for k = 1, #Config.Worlds do
	local wf = map.Mountain:FindFirstChild("World" .. k)
	local theme = Config.Themes[k]
	for _, d in ipairs(wf and wf:GetChildren() or {}) do
		if d.Name == "Slope" or d.Name == "Plateau" then
			check("grass " .. k, d.Color == theme.Grass, d:GetFullName())
		elseif d.Name == "Base" or d.Name == "Fill" or d.Name == "PlateauBody" then
			check("soil " .. k, d.Color == theme.Soil, d:GetFullName())
		end
	end
end

-- the map is walled in: no baseplate, nothing outside the wall loop, and walls in every escape direction
check("baseplate", workspace:FindFirstChild("Baseplate") == nil, "workspace.Baseplate still exists")
local LOOP = { { -310, 196 }, { 310, 196 }, { 310, -70 }, { 95, -70 }, { 95, -1505 }, { -105, -1505 }, { -105, -70 }, { -310, -70 } }
local function inside(x, z)
	local hit, j = false, #LOOP
	for i = 1, #LOOP do
		local xi, zi, xj, zj = LOOP[i][1], LOOP[i][2], LOOP[j][1], LOOP[j][2]
		if (zi > z) ~= (zj > z) and x < (xj - xi) * (z - zi) / (zj - zi) + xi then hit = not hit end
		j = i
	end
	return hit
end
local wallFolder, groundFolder = map:FindFirstChild("Wall"), map:FindFirstChild("Ground")
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") and d ~= workspace.Terrain and not d:IsDescendantOf(workspace.Plots) -- plots move inside in Task 11
		and not (wallFolder and d:IsDescendantOf(wallFolder)) and not (groundFolder and d:IsDescendantOf(groundFolder)) then
		check("inside wall", inside(d.Position.X, d.Position.Z), d:GetFullName())
	end
end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { wallFolder or Instance.new("Folder") }
local function wallHit(origin, dir) return workspace:Raycast(origin, dir * 2000, params) end
local X, Z = Vector3.xAxis, Vector3.zAxis
local samples = {}
for k = 1, #Config.Worlds do table.insert(samples, { Vector3.new(-25, k * M.WorldHeight + 5, Util.PlateauCenterZ(k)), { X, -X } }) end
for _, z in ipairs({ -200, -600, -1000, -1400 }) do table.insert(samples, { Vector3.new(M.TrackX, Util.TrackY(z) + 5, z), { X, -X } }) end
for _, p in ipairs({ Vector3.new(0, 5, 85), Vector3.new(-250, 5, 150), Vector3.new(250, 5, 150) }) do table.insert(samples, { p, { X, -X, Z, -Z } }) end
for _, s in ipairs(samples) do
	for _, dir in ipairs(s[2]) do check("wall ray", wallHit(s[1], dir), tostring(s[1]) .. " toward " .. tostring(dir)) end
end
-- from Sky Peak (y 300) the side and back walls must top out at >= 340 (40 above the highest walkable surface)
local peak = Vector3.new(-25, 5 * M.WorldHeight + 5, Util.PlateauCenterZ(5))
for _, dir in ipairs({ -Z, X, -X }) do
	local hit = wallHit(peak, dir)
	local down = hit and workspace:Raycast(Vector3.new(hit.Position.X, 1000, hit.Position.Z) + dir * 3, Vector3.new(0, -1000, 0), params)
	check("sky peak wall", down and down.Position.Y >= 340, tostring(dir) .. " top " .. tostring(down and math.floor(down.Position.Y)))
end

local _ = Util -- later checks use Util
return failure or "PASS"
