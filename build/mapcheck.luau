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

local _ = Util -- later checks use Util
return failure or "PASS"
