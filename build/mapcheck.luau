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
	if d:IsA("BasePart") and d ~= workspace.Terrain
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

-- eggs: 6 per world (2 of each size), on their plateau, clear of the START ROLL pad, the showcase pads and anything solid
local function flat(v) return Vector3.new(v.X, 0, v.Z).Magnitude end
for k = 1, #Config.Worlds do
	local plateau = map.Mountain:FindFirstChild("World" .. k) and map.Mountain["World" .. k]:FindFirstChild("Plateau")
	local pad
	for _, sp in ipairs(CS:GetTagged("StartPad")) do if sp:GetAttribute("World") == k then pad = sp end end
	local showcase = stadium and stadium:FindFirstChild("World" .. k)
	local count, sizes = 0, {}
	for _, egg in ipairs(CS:GetTagged("EggPedestal")) do
		if egg:GetAttribute("World") ~= k then continue end
		count += 1
		local size = tostring(egg:GetAttribute("Size"))
		sizes[size] = (sizes[size] or 0) + 1
		local p, r = egg.Position, egg.Size.X / 2
		check("egg on plateau " .. k, plateau and math.abs(p.X - plateau.Position.X) <= plateau.Size.X / 2 - r
			and math.abs(p.Z - plateau.Position.Z) <= plateau.Size.Z / 2 - r, egg:GetFullName())
		check("egg vs start pad " .. k, pad and flat(p - pad.Position) >= 12, egg:GetFullName())
		for _, d in ipairs(showcase and showcase:GetDescendants() or {}) do
			if d.Name == "ItemPad" then check("egg vs showcase " .. k, flat(p - d.Position) >= 10, egg:GetFullName() .. " near " .. d:GetFullName()) end
		end
		for _, hit in ipairs(workspace:GetPartsInPart(egg)) do
			check("egg overlap " .. k, not hit.CanCollide, egg:GetFullName() .. " inside " .. hit:GetFullName())
		end
	end
	check("eggs world " .. k, count == 6 and sizes.Small == 2 and sizes.Medium == 2 and sizes.Large == 2, count)
end
-- the single pedestal and its hero pad are gone
for _, d in ipairs(map:GetDescendants()) do
	check("pedestal gone", d.Name ~= "PedestalBase" and d.Name ~= "PedestalEgg", d:GetFullName())
	if d.Name == "ItemPad" then
		for k = 1, #Config.Worlds do
			local old = Vector3.new(-45, k * M.WorldHeight, Util.PlateauCenterZ(k))
			check("hero pad gone", (d.Position - old).Magnitude > 3, d:GetFullName())
		end
	end
end

-- plots: 8 bases 72 apart, 30 spots over 3 floors, upper floors ready to show, an upgrade sign, smooth materials
local plotList = workspace:FindFirstChild("Plots") and workspace.Plots:GetChildren() or {}
check("plots", #plotList == 8, #plotList .. " plots")
local function px(plot) return plot.PrimaryPart and plot.PrimaryPart.Position.X or math.huge end
table.sort(plotList, function(a, b) return px(a) < px(b) end)
for i, plot in ipairs(plotList) do
	if i > 1 then check("plot spacing", math.abs(px(plot) - px(plotList[i - 1]) - 72) < 0.01, plot.Name) end
	for n = 1, Config.Slots.Max do
		local pad = plot:FindFirstChild("Slots") and plot.Slots:FindFirstChild(tostring(n))
		check("plot slot floor", pad and pad:GetAttribute("Floor") == math.ceil(n / Config.Floors.SlotsPerFloor), plot.Name .. " slot " .. n)
		-- unowned plots never refresh, so upper floors (and their spots) must start hidden
		check("upper spot hidden", not pad or n <= Config.Floors.SlotsPerFloor or pad.Transparency == 1, plot.Name .. " slot " .. n)
	end
	for f = 2, Config.Floors.Max do
		local fl = plot:FindFirstChild("Floors") and plot.Floors:FindFirstChild("Floor" .. f)
		check("plot floors", fl and #fl:GetChildren() > 0, plot.Name .. " Floors/Floor" .. f)
		for _, d in ipairs(fl and fl:GetDescendants() or {}) do
			if d:IsA("BasePart") then
				check("floor ShownTransparency", type(d:GetAttribute("ShownTransparency")) == "number", d:GetFullName())
				check("floor starts hidden", d.Transparency == 1 and not d.CanCollide, d:GetFullName())
			end
		end
	end
	local sign = plot:FindFirstChild("UpgradeSign")
	check("upgrade sign", sign and CS:HasTag(sign, "PlotUpgrade") and sign:FindFirstChildOfClass("ProximityPrompt") and sign:FindFirstChild("Label", true), plot.Name)
	for _, d in ipairs(plot:GetDescendants()) do
		if d:IsA("BasePart") and not smooth[d.Material] then check("plot material", false, d:GetFullName() .. " is " .. d.Material.Name) end
	end
end

return failure or "PASS"
