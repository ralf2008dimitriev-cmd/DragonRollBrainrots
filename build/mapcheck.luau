-- Map check: structural invariants of the built map. Run in edit mode; returns PASS or the first failure.
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local tmp = Instance.new("Folder")
RS.Config:Clone().Parent = tmp
RS.Util:Clone().Parent = tmp
local Config = require(tmp.Config)
local Util = require(tmp.Util)
tmp:Destroy()
local M = Config.Map
local NW = #Config.Worlds
local hw = M.TrackWidth / 2
local function zoneStart(k) return M.FootZ - (k - 1) * M.ZoneLength end
-- the map remake's rollout (Config.Map.PlazaAreas): a Plaza area skips its old look checks and gets the Plaza ones
local PLAZA = M.PlazaAreas or {}
local function isPlaza(k) return PLAZA[k] == true end
local anyPlaza = false
for k = 0, NW do anyPlaza = anyPlaza or isPlaza(k) end

local failure
local function check(name, ok, detail)
	if not ok and not failure then failure = ("FAIL %s: %s"):format(name, tostring(detail)) end
end
local function flat(v) return Vector3.new(v.X, 0, v.Z).Magnitude end

local map = workspace:FindFirstChild("Map")
if not map then return "FAIL map: workspace.Map missing" end

-- tags the game scripts rely on
for _, tag in ipairs({ "Gate", "EggPedestal", "Obstacle", "TrackFloor", "TrackWall", "ShopStand", "MutationMachine", "MachineCore", "MachineRing",
	"Treadmill", "PlotUpgrade" }) do
	check("tag " .. tag, #CS:GetTagged(tag) >= 1, "no instances")
end
check("start pads gone", #CS:GetTagged("StartPad") == 0, #CS:GetTagged("StartPad") .. " START ROLL pads")

-- decoration must never touch gameplay
local stadium = map:FindFirstChild("Stadium")
for _, d in ipairs(stadium and stadium:GetDescendants() or {}) do
	if d:IsA("BasePart") then check("decor flags", not (d.CanCollide or d.CanTouch or d.CanQuery), d:GetFullName()) end
end

-- one straight path: every piece of ground lies on the one slope, the ground is unbroken from the foot to the summit,
-- and soil fills each area underneath
local pathFolder = map:FindFirstChild("Path")
check("path", pathFolder ~= nil, "Map/Path missing")
check("mountain gone", map:FindFirstChild("Mountain") == nil, "Map/Mountain still exists")
for k = 1, NW do
	local zf = pathFolder and pathFolder:FindFirstChild("World" .. k)
	check("path zone " .. k, zf and zf:FindFirstChild("Floor") ~= nil, "Map/Path/World" .. k .. "/Floor missing")
	for _, d in ipairs(zf and zf:GetChildren() or {}) do
		if d.Name == "Floor" then
			local want = Util.TrackFrame(d.Position.X, d.Position.Z) * CFrame.new(0, -1, 0)
			check("path line " .. k, math.abs(d.Position.Y - want.Position.Y) < 0.1 and d.CFrame.LookVector:Dot(want.LookVector) > 0.9999, d:GetFullName())
		end
		if d.Name == "Base" or d.Name == "Fill" then check("soil " .. k, d.Color == Config.Themes[k].Soil, d:GetFullName()) end
	end
end
do
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { pathFolder or Instance.new("Folder") }
	for z = M.FootZ - 1, Util.TopZ + 6, -5 do -- (the summit cap leans over the last few studs)
		local hit = workspace:Raycast(Vector3.new(M.TrackX, Util.TrackY(z) + 20, z), Vector3.new(0, -40, 0), params)
		check("path unbroken", hit and CS:HasTag(hit.Instance, "TrackFloor") and math.abs(hit.Position.Y - Util.TrackY(z)) < 0.3, "z " .. z)
	end
end
-- no flat stops, START ROLL pads, pedestals or egg rings left anywhere
local leftovers = { Plateau = true, PlateauBody = true, Slope = true, Step = true, StartPad = true, PedestalBase = true, PedestalEgg = true, ItemPad = true, ItemRing = true }
for _, d in ipairs(map:GetDescendants()) do
	if leftovers[d.Name] then check("leftovers gone", false, d:GetFullName()) end
end
-- speed gates on the zone borders, never solid on the server (eggs roll through; Movement.client closes them per player)
local gates = CS:GetTagged("Gate")
check("gates", #gates == NW - 1, #gates)
for _, g in ipairs(gates) do
	local k = g:GetAttribute("World")
	check("gate border", k and math.abs(g.Position.Z - zoneStart(k)) < 1, g:GetFullName())
	check("gate passable on server", not g.CanCollide, g:GetFullName())
end

-- obstacles: natural kinds only, all on the path
local allowed = {}
for _, kind in ipairs(Config.ObstacleKinds) do allowed[kind] = true end
for _, o in ipairs(CS:GetTagged("Obstacle")) do
	local kind = o:GetAttribute("Kind")
	check("obstacle kind", allowed[kind], kind)
	check("obstacle on path", math.abs(o.Position.X - M.TrackX) <= hw, o:GetFullName())
end

-- cartoon look: smooth materials or classic studded Plastic, on the map and on the plots
local smooth = { [Enum.Material.SmoothPlastic] = true, [Enum.Material.Plastic] = true, [Enum.Material.Neon] = true, [Enum.Material.Glass] = true, [Enum.Material.ForceField] = true }
for _, root in ipairs({ map, workspace:FindFirstChild("Plots") }) do
	for _, d in ipairs(root and root:GetDescendants() or {}) do
		if d:IsA("BasePart") and not smooth[d.Material] then check("material", false, d:GetFullName() .. " is " .. d.Material.Name) end
	end
end

-- eggs: 6 per zone (2 of each size), on that zone's stretch of path, clear of gates and obstacles, half an avatar tall
local nearParams = OverlapParams.new()
-- the egg itself (the tagged body), not what sits on it (sprout, halo, wings)
local function eggHeight(body)
	local mesh = body:FindFirstChildOfClass("SpecialMesh")
	return body.Size.Y * (mesh and mesh.Scale.Y or 1)
end
-- the top of an egg and whatever sits on it (sprout, halo), above the body's centre
local function eggTop(body)
	local m = body.Parent
	if m:IsA("Model") then
		local cf, size = m:GetBoundingBox()
		return cf.Position.Y + size.Y / 2 - body.Position.Y
	end
	return eggHeight(body) / 2
end
for k = 1, NW do
	local count, sizes = 0, {}
	for _, egg in ipairs(CS:GetTagged("EggPedestal")) do
		if egg:GetAttribute("World") ~= k then continue end
		count += 1
		local size = tostring(egg:GetAttribute("Size"))
		sizes[size] = (sizes[size] or 0) + 1
		local p = egg.Position
		check("egg in zone " .. k, p.Z <= zoneStart(k) and p.Z >= zoneStart(k + 1), egg:GetFullName())
		check("egg on path " .. k, math.abs(p.X - M.TrackX) <= hw - 3 and math.abs(p.Y - Util.TrackY(p.Z)) < 6, egg:GetFullName())
		check("egg clear of gate " .. k, math.abs(p.Z - zoneStart(k)) >= 12 and math.abs(p.Z - zoneStart(k + 1)) >= 12, egg:GetFullName())
		check("egg never blocks " .. k, not egg.CanCollide, egg:GetFullName())
		check("egg has a prompt " .. k, egg:FindFirstChildOfClass("ProximityPrompt") ~= nil, egg:GetFullName())
		-- the label's bottom edge sits on its anchor (SizeOffset), above the egg, so the egg never covers it at any distance
		local label = egg:FindFirstChildOfClass("BillboardGui")
		check("egg label above the egg " .. k, label and label.SizeOffset.Y >= 0.5 and label.StudsOffsetWorldSpace.Y >= eggTop(egg),
			egg:GetFullName())
		for _, q in ipairs(workspace:GetPartBoundsInRadius(p, 4, nearParams)) do
			if CS:HasTag(q, "Obstacle") then check("egg clear of obstacles " .. k, false, egg:GetFullName() .. " near " .. q:GetFullName()) end
		end
		-- the ball a grab spawns (Rolling startRoll: R + 1 above the path, kept off the side walls) starts clear of
		-- every obstacle and of every boulder's sweep, so a roll never begins inside a collider
		local R = Util.EggBallSize(size) / 2
		local bx = math.clamp(p.X, M.TrackX - hw + R + 1, M.TrackX + hw - R - 1)
		local ballAt = (Util.TrackFrame(bx, p.Z) * CFrame.new(0, R + 1, 0)).Position
		for _, q in ipairs(workspace:GetPartBoundsInRadius(ballAt, R + 0.5, nearParams)) do
			if CS:HasTag(q, "Obstacle") then
				check("egg ball clear of obstacles " .. k, false, ("%s's %g-stud ball overlaps %s"):format(egg:GetFullName(), R * 2, q:GetFullName()))
			end
		end
		for _, b in ipairs(CS:GetTagged("Slider")) do
			local lp = b:GetAttribute("BaseCF"):PointToObjectSpace(ballAt)
			local range = b:GetAttribute("Range")
			local gap = (lp - Vector3.new(math.clamp(lp.X, -range, range), 0, 0)).Magnitude - R - b.Size.X / 2
			check("egg ball clear of boulders " .. k, gap >= 0.5, ("%s's %g-stud ball is %.1f from %s's sweep"):format(egg:GetFullName(), R * 2, gap, b:GetFullName()))
		end
		if size == "Medium" then
			local h = eggHeight(egg)
			check("egg half an avatar " .. k, h >= 2.3 and h <= 2.9, ("%s is %.2f tall"):format(egg:GetFullName(), h))
		end
	end
	check("eggs zone " .. k, count == 6 and sizes.Small == 2 and sizes.Medium == 2 and sizes.Large == 2, count)
end

-- no arches anywhere: no area arch (part-built or Blender model), no finish arch, no flags that stood on them; the
-- hub shop wears the Shop model over its counter, which keeps the prompt and still blocks
local props = RS:FindFirstChild("Models") and RS.Models:FindFirstChild("Props")
local ARCHY = { Arch = true, ArchGlow = true, FinishPost = true, FinishGlow = true, FinishBar = true, Checker = true, FinishBanner = true,
	FlagPole = true, Flag = true }
for _, d in ipairs(map:GetDescendants()) do
	check("no arches", not ARCHY[d.Name] and not d.Name:match("^Arch_"), d:GetFullName())
end
-- the shop: a hand-built timber kiosk (no Blender stall, no dark sign); the counter stays the collider and prompt
-- holder; a SHOP board on the ridge and one on the side wall; an iron weathervane swinging about the vertical
do
	local hubM = map:FindFirstChild("Hub")
	local kiosk, counter = hubM and hubM:FindFirstChild("ShopKiosk"), hubM and hubM:FindFirstChild("ShopCounter")
	check("shop kiosk", kiosk and not hubM:FindFirstChild("Shop") and not hubM:FindFirstChild("ShopSign"), "Map.Hub.ShopKiosk")
	local prompt = counter and counter:FindFirstChildOfClass("ProximityPrompt")
	check("shop counter", counter and CS:HasTag(counter, "ShopStand") and counter.CanCollide and math.abs(counter.Size.X - 14) < 0.1
		and math.abs(counter.Size.Z - 5) < 0.1 and Vector3.new(counter.Position.X - 62, 0, counter.Position.Z + 25).Magnitude < 0.1
		and prompt and prompt.ActionText == "Open Shop" and prompt.MaxActivationDistance == 12, "Map.Hub.ShopCounter")
	local boards = 0
	for _, d in ipairs(kiosk and kiosk:GetDescendants() or {}) do
		local l = d.Name == "ShopBoard" and d:FindFirstChildWhichIsA("TextLabel", true)
		if l and l.Text == "SHOP" then boards += 1 end
	end
	check("shop boards", boards == 2, boards .. " SHOP boards")
	local vane = kiosk and kiosk:FindFirstChild("Weathervane", true)
	local pivot = vane and vane:GetAttribute("Pivot")
	check("weathervane swings", vane and CS:HasTag(vane, "Lively") and vane:GetAttribute("Motion") == "Swing" and typeof(pivot) == "CFrame"
		and math.abs(pivot.XVector.Y) > 0.99, "Weathervane")
end

-- every cliff wears a flat layer of grass over its whole top: straight down onto any cliff, the first thing hit is
-- a WallGrass slab lying flat; no round tufts are left
local wallParams = RaycastParams.new()
wallParams.FilterType = Enum.RaycastFilterType.Include
wallParams.FilterDescendantsInstances = { map.Wall }
local cliffs, grass = 0, 0
for _, d in ipairs(map.Wall:GetChildren()) do
	check("no tufts", d.Name ~= "CliffTuft", d:GetFullName())
	if d.Name == "WallGrass" then grass += 1 end
	if d.Name == "Cliff" then
		cliffs += 1
		local hit = workspace:Raycast(Vector3.new(d.Position.X, 2000, d.Position.Z), Vector3.new(0, -2100, 0), wallParams)
		check("flat grass top", hit and hit.Instance.Name == "WallGrass" and hit.Normal.Y > math.cos(math.rad(2)),
			d:GetFullName() .. " at " .. tostring(d.Position) .. " first hit " .. tostring(hit and hit.Instance.Name))
	end
end
check("wall grass", grass > 0 and cliffs > 0, grass .. " grass slabs over " .. cliffs .. " cliffs")

-- obstacles look natural: most logs lie at an angle across the path (a Log collider is a cylinder along its own X axis)
local logs, angled = 0, 0
for _, o in ipairs(CS:GetTagged("Obstacle")) do
	if o:GetAttribute("Kind") == "Log" then
		logs += 1
		if math.abs(o.CFrame.RightVector:Dot(Vector3.xAxis)) < math.cos(math.rad(8)) then angled += 1 end
	end
end
check("logs at angles", logs == 0 or angled >= logs * 0.6, ("%d of %d logs angled"):format(angled, logs))

-- the canyon takes each zone's colours: beside zone k the cliffs lean to its soil and their grass tops wear its grass
local HUB_ROCK = Color3.fromRGB(150, 120, 95)
local function rgbDist(a, b) return Vector3.new(a.R - b.R, a.G - b.G, a.B - b.B).Magnitude end
for _, d in ipairs(map.Wall:GetChildren()) do
	local k = Util.WorldAt(d.Position)
	if k > 1 then
		local theme = Config.Themes[k]
		if d.Name == "WallGrass" or d.Name == "WallGrassEdge" then
			check("wall grass in zone colours", d.Color == theme.Grass, d:GetFullName() .. " in zone " .. k)
		end
		if d.Name == "Cliff" then
			check("cliffs in zone colours", rgbDist(d.Color, theme.Soil) < rgbDist(HUB_ROCK, theme.Soil), d:GetFullName() .. " in zone " .. k)
		end
	end
end

-- flying never uses a prompt's key: holding a fly key by an egg or a kiosk must not grab it or buy
local promptKey = {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("ProximityPrompt") then promptKey[d.KeyboardKeyCode] = d:GetFullName() end
end
for _, keys in ipairs({ { Config.Fly.Toggle }, Config.Fly.Up, Config.Fly.Down }) do
	for _, k in ipairs(keys) do
		check("fly keys clear of prompts", not promptKey[k], ("%s is also the key of %s"):format(k.Name, tostring(promptKey[k])))
	end
end

-- brainrot rigs: each wing pivot sits by the meshes it moves, not by the other wing's (a mirrored import swaps them)
for _, m in ipairs(RS.Brainrots:GetChildren()) do
	local wing = {}
	for _, side in ipairs({ "WingL", "WingR" }) do
		local pv = m:FindFirstChild("Pivot_" .. side)
		local sum, n = Vector3.zero, 0
		for _, w in ipairs(m:GetDescendants()) do
			if pv and w:IsA("WeldConstraint") and w.Part0 == pv then sum += w.Part1.Position; n += 1 end
		end
		wing[side] = n > 0 and { pv = pv.Position, mesh = sum / n }
	end
	local L, R = wing.WingL, wing.WingR
	if L and R then
		check("wing pivots by their wings", (L.pv - L.mesh).Magnitude < (L.pv - R.mesh).Magnitude
			and (R.pv - R.mesh).Magnitude < (R.pv - L.mesh).Magnitude, m.Name)
	end
end

-- the map is walled in: no baseplate, nothing outside the wall loop, and walls in every escape direction
check("baseplate", workspace:FindFirstChild("Baseplate") == nil, "workspace.Baseplate still exists")
check("wall loop in Config", typeof(M.WallLoop) == "table" and #M.WallLoop >= 4, "Config.Map.WallLoop")
-- no terrace: the path starts right at the base's front edge (the loop's step from the base into the canyon)
check("no terrace", M.TerraceZ == nil and M.FootZ == M.WallLoop[4].Y, ("FootZ %s, base edge %s"):format(tostring(M.FootZ), tostring(M.WallLoop[4].Y)))
if failure then return failure end
local LOOP = {}
for _, v in ipairs(M.WallLoop) do table.insert(LOOP, { v.X, v.Y }) end
local function inside(x, z)
	local hit, j = false, #LOOP
	for i = 1, #LOOP do
		local xi, zi, xj, zj = LOOP[i][1], LOOP[i][2], LOOP[j][1], LOOP[j][2]
		if (zi > z) ~= (zj > z) and x < (xj - xi) * (z - zi) / (zj - zi) + xi then hit = not hit end
		j = i
	end
	return hit
end
-- (the wall's own dressing sits on its rock, so a band on a corner chunk may poke past the line like the chunk does)
local wallFolder, groundFolder, designFolder = map:FindFirstChild("Wall"), map:FindFirstChild("Ground"), map:FindFirstChild("WallDesign")
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") and d ~= workspace.Terrain and not (designFolder and d:IsDescendantOf(designFolder))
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
for k = 1, NW do
	for _, z in ipairs({ Util.ZoneCenterZ(k), zoneStart(k) - 40 }) do
		table.insert(samples, { Vector3.new(M.TrackX, Util.TrackY(z) + 5, z), { X, -X } })
	end
end
for _, p in ipairs({ Vector3.new(0, 5, M.FootZ + 30), Vector3.new(-115, 5, M.FootZ + 90), Vector3.new(115, 5, M.FootZ + 90) }) do
	table.insert(samples, { p, { X, -X, Z, -Z } })
end
for _, s in ipairs(samples) do
	for _, dir in ipairs(s[2]) do check("wall ray", wallHit(s[1], dir), tostring(s[1]) .. " toward " .. tostring(dir)) end
end
-- at the summit the side and back walls must top out >= 40 above where a player stands
local summitZ = Util.TopZ + 20
local stand = Util.TrackY(summitZ)
for _, dir in ipairs({ -Z, X, -X }) do
	local hit = wallHit(Vector3.new(M.TrackX, stand + 5, summitZ), dir)
	local down = hit and workspace:Raycast(Vector3.new(hit.Position.X, 1000, hit.Position.Z) + dir * 3, Vector3.new(0, -1000, 0), params)
	check("summit wall", down and down.Position.Y >= stand + 40, tostring(dir) .. " top " .. tostring(down and math.floor(down.Position.Y)))
end

-- the base ends at the plots: from each outer plot's side and back the wall is 4-10 studs away, and no wall part comes
-- within 4 studs of any plot part (ramps and landings included)
local plotParts, minX, maxX, minZ, maxZ = {}, math.huge, -math.huge, math.huge, -math.huge
for _, plot in ipairs(workspace.Plots:GetChildren()) do
	for _, d in ipairs(plot:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "Spawn" then
			table.insert(plotParts, d)
			minX = math.min(minX, d.Position.X - d.Size.X / 2); maxX = math.max(maxX, d.Position.X + d.Size.X / 2)
			minZ = math.min(minZ, d.Position.Z - d.Size.Z / 2); maxZ = math.max(maxZ, d.Position.Z + d.Size.Z / 2)
		end
	end
end
local midZ = (minZ + maxZ) / 2
for _, ray in ipairs({ { Vector3.new(minX, 5, midZ), -X }, { Vector3.new(maxX, 5, midZ), X }, { Vector3.new(-115, 5, maxZ), Z }, { Vector3.new(115, 5, maxZ), Z } }) do
	local hit = workspace:Raycast(ray[1], ray[2] * 40, params)
	local d = hit and (hit.Position - ray[1]).Magnitude
	check("base wall hugs the plots", d and d >= 4 and d <= 10, tostring(ray[1]) .. " toward " .. tostring(ray[2]) .. ": " .. tostring(d and math.floor(d * 10) / 10))
end
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { wallFolder or Instance.new("Folder") }
for _, d in ipairs(plotParts) do
	local near = workspace:GetPartBoundsInBox(d.CFrame, d.Size + Vector3.one * 8, op)
	check("wall clear of plots", #near == 0, d:GetFullName())
end

-- classic studs on everything: plain parts get stud surfaces, meshes a stud texture; see-through, glowing and
-- force-field parts are left alone; the texture count stays bounded
local SEE = { [Enum.Material.Glass] = true, [Enum.Material.ForceField] = true, [Enum.Material.Neon] = true }
check("stud texture in Config", Config.Look and type(Config.Look.StudTexture) == "string" and Config.Look.StudTexture:match("^rbxassetid://%d+$"),
	tostring(Config.Look and Config.Look.StudTexture))
local studTextures = 0
for _, root in ipairs({ map, workspace.Plots }) do
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("Texture") and d.Name == "Studs" then studTextures += 1 end
		if d:IsA("BasePart") and d.Transparency < 1 and not CS:HasTag(d, "NoStuds") then
			if SEE[d.Material] then
				check("see-through untouched", d.TopSurface ~= Enum.SurfaceType.Studs and not d:FindFirstChild("Studs"), d:GetFullName())
			elseif d:IsA("MeshPart") then
				local t = d:FindFirstChild("Studs")
				check("stud textures", t and t:IsA("Texture") and t.Texture == Config.Look.StudTexture, d:GetFullName())
			else
				check("studs", d.TopSurface == Enum.SurfaceType.Studs, d:GetFullName())
			end
		end
	end
end
check("stud budget", studTextures < 6000, studTextures .. " stud textures")

-- voxel obstacles: every prop the path uses is a voxel model, each themed variant shows up somewhere, and a rock,
-- boulder or log's look covers its collider's footprint within 25%
local props = RS:FindFirstChild("Models") and RS.Models:FindFirstChild("Props")
local VOXEL = { "Rock", "Rock_Meatball", "Rock_CoffeeCup", "Boulder", "Boulder_Pizza", "Log", "Log_Baguette",
	"Tree_Grassy", "Tree_Forest", "Tree_Ice", "Tree_Lava", "Tree_Sky",
	"Giant_Mushroom", "Giant_Stump", "Giant_Iceberg", "Giant_Volcano", "Giant_Cloud" }
for k = 1, NW do
	for _, n in ipairs(Config.Themes[k].Landmarks or {}) do if not table.find(VOXEL, n) then table.insert(VOXEL, n) end end
end
for _, n in ipairs(VOXEL) do
	local m = props and props:FindFirstChild(n)
	local mesh = m and m:FindFirstChildWhichIsA("MeshPart", true)
	check("voxel props", mesh and mesh:GetAttribute("Voxel") == true, "ReplicatedStorage.Models.Props." .. n)
end
if not anyPlaza then
	local used = {}
	for _, d in ipairs(map:GetDescendants()) do if d:IsA("Model") then used[d.Name] = true end end
	for _, n in ipairs({ "Rock_Meatball", "Rock_CoffeeCup", "Boulder_Pizza", "Log_Baguette" }) do check("themed variants used", used[n], n) end
end
local function footprint(cf, size) -- width x depth in the object's own frame (a turned rock is no bigger)
	return size.X * size.Z
end
for _, o in ipairs(CS:GetTagged("Obstacle")) do
	if isPlaza(Util.WorldAt(o.Position)) then continue end
	local kind = o:GetAttribute("Kind")
	if o.Transparency == 1 and (kind == "Rock" or kind == "RollingBoulder" or kind == "Log" or kind == "Giant" or kind == "Landmark") then
		local best, nearest = nil, math.huge -- the look whose middle is nearest the collider's (not a pebble beside it)
		for _, m in ipairs(map:GetDescendants()) do
			if m:IsA("Model") and table.find(VOXEL, m.Name) then
				local cf, size = m:GetBoundingBox()
				local d = (cf.Position - o.Position).Magnitude
				if d < nearest then best, nearest = footprint(cf, size), d end
			end
		end
		local want = footprint(o.CFrame, o.Size)
		check("obstacle looks", best and best >= want * 0.75 and best <= want * 1.25,
			("%s %s: look %s, collider %.1f"):format(kind, o:GetFullName(), tostring(best and math.floor(best)), want))
	end
end

-- each area dresses up in its own set (Config.Themes[k].Decor): at least 25 pieces, some along the path's edges and
-- some up on the wall tops, none in the middle of the path, and nothing a player or a rolling egg can bump into
for k = 1, NW do
	if isPlaza(k) then continue end
	local set = Config.Themes[k].Decor
	check("decor set", type(set) == "table" and #set.Edge > 0 and #set.Top > 0, "Config.Themes[" .. k .. "].Decor")
	if failure then break end
	local all = {}
	for _, n in ipairs(set.Edge) do all[n] = true end
	for _, n in ipairs(set.Top) do all[n] = true end
	for _, n in ipairs(set.Big or {}) do all[n] = true end
	local zf = map.Stadium:FindFirstChild("World" .. k)
	local count, edge, top = 0, 0, 0
	for _, m in ipairs(zf and zf:GetChildren() or {}) do
		if m:IsA("Model") and m:GetAttribute("Decor") then
			count += 1
			check("decor in its area's set", all[m.Name], m:GetFullName() .. " in area " .. k)
			local pos = m:GetPivot().Position
			local off = math.abs(pos.X - M.TrackX)
			check("decor clear of the path's middle", off >= hw - 10, m:GetFullName() .. (" %.1f from the centre line"):format(off))
			if off <= hw then edge += 1 else top += 1 end
			check("decor is big", m:GetScale() >= 1.5, m:GetFullName() .. (" at scale %.2f"):format(m:GetScale()))
			for _, d in ipairs(m:GetDescendants()) do
				if d:IsA("BasePart") then check("decor is untouchable", not d.CanCollide and not d.CanTouch and not d.CanQuery, d:GetFullName()) end
			end
		end
	end
	check("decor count", count >= 25 and edge > 0 and top > 0, ("area %d: %d pieces (%d edge, %d top)"):format(k, count, edge, top))
end

-- one look for the whole map: no area carries its own lighting mood (Mood.client.lua uses Config.HubMood everywhere)
for k = 1, NW do check("no area filters", Config.Themes[k].Mood == nil, "Config.Themes[" .. k .. "].Mood") end

-- natural lava in the lava area: winding streams (no straight cracks), each turning as it goes, with crusted edges
local lavaK
for k = 1, NW do if Config.Themes[k].Props == "Lava" then lavaK = k end end
check("lava area", lavaK ~= nil, "a theme with Props = \"Lava\"")
if not isPlaza(lavaK) then
	local flows = {}
	for _, d in ipairs(map:GetDescendants()) do
		check("no straight cracks", d.Name ~= "LavaCrack", d:GetFullName())
		if d.Name == "LavaFlow" then
			local f = d:GetAttribute("Flow")
			flows[f] = flows[f] or {}
			table.insert(flows[f], d)
			check("lava has a crust", d:FindFirstChild("Crust") or (d.Parent and d.Parent:FindFirstChild("Crust")), d:GetFullName())
		end
	end
	local nFlows, segs = 0, 0
	for _, list in pairs(flows) do
		nFlows += 1; segs += #list
		local turns = 0
		for i = 2, #list do
			if math.abs(list[i].CFrame.LookVector:Dot(list[i - 1].CFrame.LookVector)) < 0.995 then turns += 1 end
		end
		check("lava winds", #list < 3 or turns >= 1, ("flow of %d segments never turns"):format(#list))
	end
	check("lava flows", nFlows >= 6 and segs >= 40, nFlows .. " flows, " .. segs .. " segments")
end

-- giant themed obstacles: every area has at least one, built as its own theme's giant
local giants = {}
for _, o in ipairs(CS:GetTagged("Obstacle")) do
	if o:GetAttribute("Kind") == "Giant" then
		local k = Util.WorldAt(o.Position)
		giants[k] = (giants[k] or 0) + 1
		check("giant size", math.max(o.Size.X, o.Size.Z) >= 14, o:GetFullName())
		if not isPlaza(k) then
			local look = o.Parent and o.Parent:FindFirstChild(Config.Themes[k].Giant or "?")
			check("giant in its theme", look ~= nil, o:GetFullName() .. " in area " .. k)
		end
	end
end
for k = 1, NW do check("giant per area", (giants[k] or 0) >= 1, "area " .. k) end

-- an open mountain: no low walls or middle stripe; the ground runs cliff to cliff, the canyon cliffs are the walls,
-- and the speed gates span the whole canyon so nobody slips past one at the side
for _, d in ipairs(map.Path:GetDescendants()) do
	check("no low path walls", not (d.Name == "Wall" and CS:HasTag(d, "TrackWall")), d:GetFullName())
end
for _, d in ipairs(map:GetDescendants()) do check("no middle stripe", d.Name ~= "PathStripe", d:GetFullName()) end
local floorParams = RaycastParams.new()
floorParams.FilterType = Enum.RaycastFilterType.Include
floorParams.FilterDescendantsInstances = CS:GetTagged("TrackFloor") -- the ground only (not the gates on it)
local function floorAt(x, z) return workspace:Raycast(Vector3.new(x, Util.TrackY(z) + 40, z), Vector3.new(0, -80, 0), floorParams) end
for k = 1, NW do
	for _, side in ipairs({ -1, 1 }) do
		local hit = floorAt(M.TrackX + side * (hw + 1), Util.ZoneCenterZ(k))
		check("ground reaches the cliffs", hit and CS:HasTag(hit.Instance, "TrackFloor"), ("area %d side %d"):format(k, side))
	end
end
local canyonW = M.WallLoop[4].X - M.WallLoop[7].X
local cliffWalls = 0
for _, d in ipairs(map.Wall:GetChildren()) do
	if d.Name == "Cliff" and d.Position.Z < M.FootZ and CS:HasTag(d, "TrackWall") then cliffWalls += 1 end
end
check("canyon cliffs are walls", cliffWalls > 50, cliffWalls .. " canyon cliffs tagged TrackWall")
for _, g in ipairs(CS:GetTagged("Gate")) do check("gates span the canyon", g.Size.X >= canyonW, g:GetFullName() .. " " .. g.Size.X) end

-- each area's ground is one colour: every strip of ground spans the canyon in one piece, wears exactly its area's
-- colour away from the borders, and within 40 studs of a border fades smoothly from one area's colour to the next
local function cdist(a, b) return Vector3.new(a.R - b.R, a.G - b.G, a.B - b.B).Magnitude end
for _, d in ipairs(map.Path:GetDescendants()) do
	if d.Name == "Floor" then check("ground in one piece across", d.Size.X >= canyonW - 0.1, d:GetFullName() .. " " .. d.Size.X) end
end
for k = 1, NW do
	local hit = floorAt(M.TrackX + 3, Util.ZoneCenterZ(k))
	check("area ground colour", hit and cdist(hit.Instance.Color, Config.Themes[k].Grass) < 0.01, "area " .. k)
end
for k = 1, NW - 1 do
	local from, last = Config.Themes[k].Grass, -1
	for z = Util.ZoneCenterZ(k), Util.ZoneCenterZ(k + 1), -5 do
		local hit = floorAt(M.TrackX, z)
		local d = hit and cdist(hit.Instance.Color, from) or -1
		check("smooth fade", d >= last - 0.001, ("area %d to %d at z %d"):format(k, k + 1, z))
		last = d
	end
end

-- natural grass on the wall tops: ragged edges hang over the cliffs
local edges, columns = 0, 0
for _, d in ipairs(map.Wall:GetChildren()) do
	if d.Name == "WallGrassEdge" then edges += 1 end
	if d.Name == "WallGrass" then columns += 1 end
end
check("ragged wall grass", edges >= columns * 2, edges .. " edge pieces over " .. columns .. " grass tops")

-- realistic lava: every stream has a glowing core over a red flow on a crust, cooled plates float on it, embers rise
if not isPlaza(lavaK) then
	local plates, embers, cores = 0, 0, 0
	for _, d in ipairs(map:GetDescendants()) do
		if d.Name == "LavaFlow" then
			check("lava core", d:FindFirstChild("Core") and d.Core.Material == Enum.Material.Neon, d:GetFullName())
			if d:FindFirstChild("Core") then cores += 1 end
		end
		if d.Name == "CrustPlate" then plates += 1 end
		if d:IsA("ParticleEmitter") and d.Name == "Embers" then embers += 1 end
	end
	check("lava plates and embers", plates >= 8 and embers >= 3, ("%d plates, %d ember emitters, %d cores"):format(plates, embers, cores))
end

-- the big level signs hang high between the canyon walls from a beam in their area's style, on a board in their
-- area's colours (no black), and their top line gives the Speed the area needs; the gates under the arches carry no
-- text, and the egg-odds boards aren't black either
local function lum(c) return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B end
for k = 1, NW do
	if isPlaza(k) then continue end
	local zf = map.Stadium:FindFirstChild("World" .. k)
	local banner = zf and zf:FindFirstChild("Banner", true)
	check("level sign", banner ~= nil, "area " .. k)
	if banner then
		check("sign up high", banner.Position.Y >= Util.TrackY(banner.Position.Z) + 50, banner:GetFullName() .. " y " .. math.floor(banner.Position.Y))
		check("sign board themed", lum(banner.Color) > 0.15, banner:GetFullName())
		local beam = zf:FindFirstChild("SignBeam")
		check("sign beam reaches the walls", beam and beam.Size.X >= canyonW - 10 and beam.Position.Y > banner.Position.Y, "area " .. k)
		local hangers = 0
		for _, d in ipairs(zf:GetDescendants()) do if d.Name == "SignHanger" then hangers += 1 end end
		check("sign hangs from the beam", hangers >= 2, ("area %d: %d hangers"):format(k, hangers))
		if k > 1 then
			local says = false
			for _, t in ipairs(banner:GetDescendants()) do
				if t:IsA("TextLabel") and t.Text:find(Util.Format(Config.Worlds[k].MinSpeed), 1, true) then says = true end
			end
			check("sign gives the speed", says, "area " .. k)
		end
	end
end
for _, g in ipairs(CS:GetTagged("Gate")) do check("no text in the arches", g:FindFirstChildWhichIsA("SurfaceGui", true) == nil, g:GetFullName()) end
for _, d in ipairs(map:GetDescendants()) do
	if d.Name == "OddsSign" then check("odds board themed", lum(d.Color) > 0.15, d:GetFullName()) end
end

-- treadmills: one per tier in a single evenly spaced row inside the base, between the plots and the path; no kiosks
-- (the one SHOP stand at the row's end sells them all); the spawn and the mutation machine stand in the open space
-- between the row and the path; no arena; and the plots are a short walk from the path
local tiers, belts = {}, {}
for _, t in ipairs(Config.Treadmills) do tiers[t.Name] = 0 end
for _, b in ipairs(CS:GetTagged("Treadmill")) do
	local name = b:GetAttribute("Tier") or ""
	check("treadmill tier", tiers[name] ~= nil, b:GetFullName())
	tiers[name] = (tiers[name] or 0) + 1
	table.insert(belts, b)
end
for name, n in pairs(tiers) do check("one treadmill per tier", n == 1, ("%s: %d"):format(name, n)) end
table.sort(belts, function(a, b) return a.Position.X < b.Position.X end)
local plotFront = math.huge
for _, plot in ipairs(workspace.Plots:GetChildren()) do
	local f = plot:FindFirstChild("Floor")
	if f then plotFront = math.min(plotFront, f.Position.Z - f.Size.Z / 2) end
end
local rowZ = belts[1] and belts[1].Position.Z
for i, b in ipairs(belts) do
	check("treadmills in one row", math.abs(b.Position.Z - rowZ) < 0.5 and b.Position.Y < 4, b:GetFullName())
	check("treadmills between the plots and the path", b.Position.Z + b.Size.Z / 2 < plotFront - 8 and b.Position.Z > M.FootZ + 40, b:GetFullName())
	if i > 2 then
		check("treadmills evenly spaced", math.abs((b.Position.X - belts[i - 1].Position.X) - (belts[2].Position.X - belts[1].Position.X)) < 0.5, b:GetFullName())
	end
end
check("no kiosks", #CS:GetTagged("TreadmillShop") == 0, #CS:GetTagged("TreadmillShop") .. " treadmill kiosks")
local stands = CS:GetTagged("ShopStand")
check("one shop", #stands == 1, #stands .. " shop stands")
if stands[1] and rowZ then
	local st = stands[1].Position
	local past = st.X < belts[1].Position.X - 6 or st.X > belts[#belts].Position.X + 6
	local near = math.min(math.abs(st.X - belts[1].Position.X), math.abs(st.X - belts[#belts].Position.X)) < 30
	check("shop at the row's end", past and near and math.abs(st.Z - rowZ) < 10, stands[1]:GetFullName() .. " at " .. tostring(st))
end
for _, x in ipairs({ workspace:FindFirstChild("SpawnLocation"), CS:GetTagged("MutationMachine")[1] }) do
	check("between the row and the path", rowZ and x.Position.Z < rowZ - 5 and x.Position.Z > M.FootZ, x:GetFullName() .. " at z " .. math.floor(x.Position.Z))
end
check("no arena", map:FindFirstChild("Arena") == nil and not (map:FindFirstChild("Stadium") and map.Stadium:FindFirstChild("Arena")), "Map.Arena")
check("plots near the path", plotFront - M.FootZ <= 75, ("%.0f studs from the plots to the path"):format(plotFront - M.FootZ))

-- the hub (Plaza): nothing stands where players walk (flat paving under a zone's floor is fine), a part budget for
-- phones, a round spawn plaza and five stone walks. Zones: name, x0, x1, z0, z1, y0, y1, on the slope
local HUB_ZONES = {
	{ "spawn pad", -7, 7, -57, -43, 1.2, 12 },
	{ "spawn to the path", -30, 30, -70, -43, 1.2, 14 },
	{ "canyon mouth", -100, 100, -140, -67, 0.6, 30, true },
	{ "plot-front lane", -140, 140, -11, 0, 0.6, 14 },
	{ "shop counter front", 52, 72, -36, -28, 0.6, 9 },
	{ "machine panel front", -68, -52, -68, -60.5, 0.6, 10 },
}
for i, t in ipairs(Config.Treadmills) do
	local x = (i - (#Config.Treadmills + 1) / 2) * 16
	table.insert(HUB_ZONES, { t.Name .. " belt", x - 3.2, x + 3.2, -29.5, -12, 1.6, 7.5 })
end
local function worldBox(p)
	local lo, hi, h = Vector3.one * math.huge, -Vector3.one * math.huge, p.Size / 2
	for _, c in ipairs({ Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(1, -1, -1),
		Vector3.new(-1, 1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, -1, -1) }) do
		local w = p.CFrame:PointToWorldSpace(c * h)
		lo, hi = lo:Min(w), hi:Max(w)
	end
	return lo, hi
end
-- the first walk zone a part's world box enters, or nil
local function inZone(p)
	local lo, hi = worldBox(p)
	for _, z in ipairs(HUB_ZONES) do
		local g = z[8] and Util.TrackY((lo.Z + hi.Z) / 2) or 0
		if hi.X > z[2] and lo.X < z[3] and hi.Z > z[4] and lo.Z < z[5] and hi.Y > z[6] + g and lo.Y < z[7] + g then return z[1] end
	end
	return nil
end
local hubParts = {}
for _, root in ipairs({ map:FindFirstChild("Hub") or tmp, map:FindFirstChild("Treadmills") or tmp,
	map:FindFirstChild("Stadium") and map.Stadium:FindFirstChild("Hub") or tmp }) do
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then table.insert(hubParts, d) end
	end
end
check("hub part budget", #hubParts <= 800, #hubParts .. " parts")
for _, p in ipairs(hubParts) do
	local motion = p:GetAttribute("Motion") or (p.Parent:IsA("Model") and p.Parent:GetAttribute("Motion"))
	-- a treadmill's own parts are the treadmill (its checks are below); the zones keep everything else off the belts
	local tm = map:FindFirstChild("Treadmills")
	local own = tm and p:IsDescendantOf(tm) and p.Parent ~= tm and not p:FindFirstAncestor("Pergola")
	if motion ~= "Fall" and not own then
		local zone = inZone(p)
		check("hub walk zones clear", zone == nil, p:GetFullName() .. " in " .. tostring(zone))
	end
end
local hubF = map:FindFirstChild("Hub")
local plaza = hubF and hubF:FindFirstChild("SpawnPlaza")
local paving, ring = plaza and plaza:FindFirstChild("Paving"), plaza and plaza:FindFirstChild("GlowRing")
-- discs are cylinders lying on their side turned up: Size.X is the height, Size.Y the diameter
check("spawn plaza", paving and Vector3.new(paving.Position.X, 0, paving.Position.Z + 50).Magnitude < 0.5 and paving.Size.Y / 2 >= 12
	and paving.Position.Y + paving.Size.X / 2 <= 0.45 and ring and CS:HasTag(ring, "Glow"), "Map.Hub.SpawnPlaza")
local sl = workspace:FindFirstChild("SpawnLocation")
check("spawn pad", sl and sl.Size.X == 12 and sl.Size.Z == 12 and Vector3.new(sl.Position.X, 0, sl.Position.Z + 50).Magnitude < 0.1
	and math.abs(sl.Size.Y - 1) < 0.01 and sl.Neutral and sl.Position.Y + sl.Size.Y / 2 <= 1.15, "workspace.SpawnLocation")
local WALKS = { { -50, 73, -38.6, -34.4 }, { -71, 33.8, -66.2, -61.8 }, { -4, 4, -71, -66.2 }, { -71, -49, -61.8, -59.8 }, { 53, 71, -34.4, -27.6 }, { -35, -28, -61.8, -59.6 } }
local walkFolder, walksFound = hubF and hubF:FindFirstChild("Walks"), 0
for _, w in ipairs(WALKS) do
	for _, p in ipairs(walkFolder and walkFolder:GetChildren() or {}) do
		if p.Name == "Walk" and math.abs(p.Position.X - (w[1] + w[2]) / 2) < 0.1 and math.abs(p.Position.Z - (w[3] + w[4]) / 2) < 0.1
			and math.abs(p.Size.X - (w[2] - w[1])) < 0.1 and math.abs(p.Size.Z - (w[4] - w[3])) < 0.1 and p.Position.Y + p.Size.Y / 2 <= 0.3 then
			walksFound += 1; break
		end
	end
end
check("hub walks", walksFound == #WALKS, walksFound .. " of " .. #WALKS .. " walks")
-- the machine: hand-built (no Blender mesh), the core where it was (MachineCore, Neon, a light), two rings round it
-- (MachineRing; Hud.client spins them from BaseCF), the panel the prompt holder, a low stone dais ringed by planters,
-- its sign facing the spawn
do
	local mmM = hubF and hubF:FindFirstChild("MutationMachine")
	local core = mmM and mmM:FindFirstChild("Core")
	check("hand-built machine", mmM and not mmM:FindFirstChildWhichIsA("MeshPart", true) and core and CS:HasTag(core, "MachineCore")
		and (core.Position - Vector3.new(-60, 7.6, -50)).Magnitude < 0.3 and core:FindFirstChildOfClass("PointLight"), "Map.Hub.MutationMachine")
	-- the core's light stays a soft glow: it must not wash the panel (about 10.5 away) and the walks pink
	local coreL = core and core:FindFirstChildOfClass("PointLight")
	check("machine light soft", coreL and coreL.Range <= 10 and coreL.Brightness <= 1, coreL and ("Range %g Brightness %g"):format(coreL.Range, coreL.Brightness) or "no light")
	local rings = 0
	for _, r in ipairs(CS:GetTagged("MachineRing")) do
		local b = r:GetAttribute("BaseCF")
		-- a hoop whose axis is vertical turns in its own plane and looks still: each must stand or tilt
		if core and typeof(b) == "CFrame" and (b.Position - core.Position).Magnitude < 0.1 and math.abs(b.LookVector.Y) < 0.99 then rings += 1 end
	end
	check("machine rings", rings == 2, rings .. " rings round the core")
	local body = mmM and mmM:FindFirstChild("Body")
	local mp = body and body:FindFirstChildOfClass("ProximityPrompt")
	check("machine panel", body and CS:HasTag(body, "MutationMachine") and (body.Size - Vector3.new(16, 3, 4)).Magnitude < 0.1
		and (body.Position - Vector3.new(-60, 4.5, -58)).Magnitude < 0.1 and mp and mp.ActionText == "Use Machine" and mp.MaxActivationDistance == 14, "Body")
	local dais = mmM and mmM:FindFirstChild("Dais")
	check("machine dais", dais and dais.Size.Y / 2 >= 11.39 and dais.Position.Y + dais.Size.X / 2 <= 0.55
		and Vector3.new(dais.Position.X + 60, 0, dais.Position.Z + 50).Magnitude < 0.3, "Dais")
	local board = mmM and mmM:FindFirstChild("MachineBoard", true)
	local label = board and board:FindFirstChildWhichIsA("TextLabel", true)
	local toSpawn = board and (Vector3.new(0, 0, -50) - board.Position) * Vector3.new(1, 0, 1)
	check("machine sign", label and label.Text == "MUTATION MACHINE"
		and (board.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit:Dot(toSpawn.Unit) > math.cos(math.rad(15)), "MachineBoard")
	for _, f in ipairs(mmM and mmM:FindFirstChild("MachineSign") and mmM.MachineSign:GetChildren() or {}) do
		if f.Name == "Footing" then check("machine sign off the dais", Vector3.new(f.Position.X + 60, 0, f.Position.Z + 50).Magnitude > 12.5, f:GetFullName()) end
	end
end
-- the path gate: two stone pillars either side of the spawn-to-path walk, a timber lintel above the walk zone, a board
-- on it reading THE PATH toward the hub and WELCOME BACK toward the canyon; the old dark signs gone; eight trees that
-- sway and four lamps that glow
do
	local gate = hubF and hubF:FindFirstChild("PathGate")
	local pillars = 0
	for _, p in ipairs(gate and gate:GetChildren() or {}) do
		if p.Name == "GatePillar" and math.abs(math.abs(p.Position.X) - 31.4) < 0.1 and math.abs(p.Position.Z + 64) < 0.1 then pillars += 1 end
	end
	local lintel, board = gate and gate:FindFirstChild("Lintel"), gate and gate:FindFirstChild("PathBoard")
	local toward = {} -- label text -> world z of its face's normal
	for _, g in ipairs(board and board:GetChildren() or {}) do
		local l = g:IsA("SurfaceGui") and g:FindFirstChildWhichIsA("TextLabel", true)
		if l then toward[l.Text] = (g.Face == Enum.NormalId.Front and board.CFrame.LookVector or -board.CFrame.LookVector).Z end
	end
	check("path gate", pillars == 2 and lintel and lintel.Position.Y - lintel.Size.Y / 2 >= 14 and (toward["THE PATH"] or 0) > 0.9
		and (toward["WELCOME BACK"] or 0) < -0.9, ("%d pillars, faces %s"):format(pillars, game:GetService("HttpService"):JSONEncode(toward)))
	check("old hub signs gone", hubF and not hubF:FindFirstChild("PathSign") and not hubF:FindFirstChild("PathSignPost") and not hubF:FindFirstChild("ShopSign"), "Map.Hub")
	local trees, lamps = 0, 0
	for _, d in ipairs(hubF and hubF:GetDescendants() or {}) do
		if d.Name == "HubTree" and CS:HasTag(d, "Lively") and d:GetAttribute("Motion") == "Sway" then trees += 1 end
		if d.Name == "Globe" and d.Parent.Name == "HubLamp" and CS:HasTag(d, "Glow") then lamps += 1 end
	end
	check("hub greenery", trees == 8 and lamps == 4, ("%d trees, %d lamps"):format(trees, lamps))
end
-- treadmills: hand-built timber frames (no Blender mesh), the belt top at 1.35, the label on both faces of the console
-- (+z toward the runner, -z toward the spawn); one long pergola over the row
local tmFolder = map:FindFirstChild("Treadmills")
for _, def in ipairs(Config.Treadmills) do
	local m = tmFolder and tmFolder:FindFirstChild(def.Name)
	local frame, belt, console = m and m:FindFirstChild("Frame"), m and m:FindFirstChild("Belt"), m and m:FindFirstChild("Console")
	check("treadmill frames", frame and (frame.Size - Vector3.new(8, 0.8, 14)).Magnitude < 0.05 and belt
		and math.abs(belt.Position.Y + belt.Size.Y / 2 - 1.35) < 0.05 and not m:FindFirstChildWhichIsA("MeshPart", true), def.Name)
	local want, faces = def.Name:gsub(" Treadmill", "") .. "  +" .. def.SpeedPerSecond .. " Speed/s", {}
	for _, g in ipairs(console and console:GetChildren() or {}) do
		local l = g:IsA("SurfaceGui") and g:FindFirstChildWhichIsA("TextLabel", true)
		if l and l.Text == want then faces[g.Face] = true end
	end
	check("treadmill labels", faces[Enum.NormalId.Front] and faces[Enum.NormalId.Back], def.Name .. ": " .. want)
end
local pergola, posts = tmFolder and tmFolder:FindFirstChild("Pergola"), 0
for _, p in ipairs(pergola and pergola:GetChildren() or {}) do
	for _, x in ipairs(p.Name == "Post" and { -48, -16, 16, 48 } or {}) do
		for _, z in ipairs({ -33.5, -14.5 }) do
			if math.abs(p.Position.X - x) < 0.1 and math.abs(p.Position.Z - z) < 0.1 then posts += 1 end
		end
	end
end
local boardLabel = pergola and pergola:FindFirstChild("TreadmillsBoard") and pergola.TreadmillsBoard:FindFirstChildWhichIsA("TextLabel", true)
check("pergola", posts == 8 and boardLabel and boardLabel.Text == "TREADMILLS", ("%d posts, board %s"):format(posts, tostring(boardLabel and boardLabel.Text)))

-- plots: 6 bases 46 apart, each 30 x 35 (a quarter of the old 60 x 70), 10 spots per floor in two columns of five
-- running front to back, upper floors and their spots hidden until bought, an upgrade sign, no treadmills
local plotList = workspace:FindFirstChild("Plots") and workspace.Plots:GetChildren() or {}
check("plots", #plotList == 6, #plotList .. " plots")
local function px(plot) return plot.PrimaryPart and plot.PrimaryPart.Position.X or math.huge end
table.sort(plotList, function(a, b) return px(a) < px(b) end)
for i, plot in ipairs(plotList) do
	local floor = plot.PrimaryPart
	check("plot size", floor and math.abs(floor.Size.X - 30) < 0.01 and math.abs(floor.Size.Z - 35) < 0.01, plot.Name)
	if i > 1 then check("plot spacing", math.abs(px(plot) - px(plotList[i - 1]) - 46) < 0.01, plot.Name) end
	check("plot treadmills gone", plot:FindFirstChild("TreadmillSpots") == nil and plot:FindFirstChild("Treadmills") == nil, plot.Name)
	local xs, zs = {}, {}
	for n = 1, Config.Slots.Max do
		local pad = plot:FindFirstChild("Slots") and plot.Slots:FindFirstChild(tostring(n))
		local f = math.ceil(n / Config.Floors.SlotsPerFloor)
		check("plot slot floor", pad and pad:GetAttribute("Floor") == f, plot.Name .. " slot " .. n)
		-- unowned plots never refresh, so upper floors (and their spots) must start hidden
		check("upper spot hidden", not pad or f == 1 or pad.Transparency == 1, plot.Name .. " slot " .. n)
		if pad then
			xs[f] = xs[f] or {}; zs[f] = zs[f] or {}
			xs[f][math.round(pad.Position.X * 10)] = true; zs[f][math.round(pad.Position.Z * 10)] = true
			check("spot on plot", math.abs(pad.Position.X - floor.Position.X) <= 15 - 2.8 and math.abs(pad.Position.Z - floor.Position.Z) <= 17.5 - 2.8, pad:GetFullName())
		end
	end
	for f = 1, Config.Floors.Max do
		local nx, nz = 0, 0
		for _ in pairs(xs[f] or {}) do nx += 1 end
		for _ in pairs(zs[f] or {}) do nz += 1 end
		check("spots two columns of five", nx == 2 and nz == 5, ("%s floor %d: %d columns x %d rows"):format(plot.Name, f, nx, nz))
	end
	-- Garden Cottage: a stone path runs down the middle from the front edge to the back, the spots 5.5 either side of it
	for _, pad in ipairs(plot:FindFirstChild("Slots") and plot.Slots:GetChildren() or {}) do
		check("spot column beside the path", math.abs(math.abs(pad.Position.X - floor.Position.X) - 5.5) < 0.01, pad:GetFullName())
	end
	local walk = plot:FindFirstChild("Path")
	check("plot path", walk and math.abs(walk.Position.X - floor.Position.X) < 0.01 and walk.Size.X >= 3.4
		and walk.Position.Z - walk.Size.Z / 2 <= floor.Position.Z - floor.Size.Z / 2 + 0.5 and walk.Position.Z + walk.Size.Z / 2 >= floor.Position.Z + floor.Size.Z / 2 - 0.5
		and walk.Position.Y + walk.Size.Y / 2 >= floor.Position.Y + floor.Size.Y / 2, plot.Name)
	for _, pad in ipairs(walk and plot.Slots:GetChildren() or {}) do
		check("spots clear of the path", math.abs(pad.Position.X - walk.Position.X) - pad.Size.Z / 2 >= walk.Size.X / 2, pad:GetFullName())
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
	-- upper floors: wooden decks with a rug, the ramps sloped walkways (a Part climbing 14 over 21, not a wedge), and the
	-- deck string lights never Glow (Life's glow would fight Plots hiding and showing the floor)
	for f = 2, Config.Floors.Max do
		local fl = plot:FindFirstChild("Floors") and plot.Floors:FindFirstChild("Floor" .. f)
		local ramp = fl and fl:FindFirstChild("Ramp")
		local tilt = ramp and math.deg(math.asin(math.abs(ramp.CFrame.LookVector.Y)))
		check("ramp is a walkway", ramp and ramp.ClassName == "Part" and math.abs(tilt - math.deg(math.atan2(14, 21))) < 0.5
			and math.abs(ramp.Size.Z - math.sqrt(14 ^ 2 + 21 ^ 2)) < 0.05, plot.Name .. " Floor" .. f)
		check("deck rug", fl and fl:FindFirstChild("Rug") ~= nil, plot.Name .. " Floor" .. f)
		local bulbs = 0
		for _, d in ipairs(fl and fl:GetDescendants() or {}) do
			if d.Name == "Bulb" then bulbs += 1; check("deck lights don't glow", not CS:HasTag(d, "Glow"), d:GetFullName()) end
			-- both ramps run beside the decks, not over them, so their stilts go down to the lawn
			if d.Name == "Stilt" then
				check("ramp stilts stand on the plot floor", math.abs(d.Position.Y - d.Size.Y / 2 - (floor.Position.Y + floor.Size.Y / 2)) < 0.05, d:GetFullName())
			end
		end
		check("deck string lights", bulbs >= 20, plot.Name .. " Floor" .. f .. ": " .. bulbs)
	end
	-- upgrades sell from a market stall in front of the plot, right of the way in, a gold arrow spinning over the board;
	-- the board stays a direct child of the plot (Economy finds the plot as the sign's first Model ancestor)
	local plotFrontZ = floor.Position.Z - floor.Size.Z / 2
	check("upgrade stall", sign and sign.Parent == plot and sign.Position.Z < plotFrontZ
		and Vector3.new(sign.Position.X - floor.Position.X - 11, 0, sign.Position.Z - plotFrontZ + 4.6).Magnitude <= 3, plot.Name)
	local arrow = plot:FindFirstChild("Stall") and plot.Stall:FindFirstChild("Arrow")
	check("stall arrow spins", arrow and CS:HasTag(arrow, "Lively") and arrow:GetAttribute("Motion") == "Spin" and sign
		and arrow:GetPivot().Position.Y > sign.Position.Y, plot.Name)
	-- Garden Cottage front: an arch over the way in, the owner's sign hanging from it on ropes (it swings), a pinwheel
	-- turning on top, and a picket fence on three sides plus the front either side of the way in
	local owner = plot:FindFirstChild("Sign")
	check("owner sign swings", owner and owner:IsA("Model") and CS:HasTag(owner, "Lively") and owner:GetAttribute("Motion") == "Swing"
		and typeof(owner:GetAttribute("Pivot")) == "CFrame", plot.Name)
	check("owner sign lines", owner and owner:FindFirstChild("Label", true) and owner:FindFirstChild("Income", true), plot.Name)
	check("entrance arch", plot:FindFirstChild("Arch") ~= nil, plot.Name)
	local wheel = plot:FindFirstChild("Pinwheel")
	check("pinwheel turns", wheel and CS:HasTag(wheel, "Lively") and wheel:GetAttribute("Motion") == "Turn", plot.Name)
	local sides = { left = 0, right = 0, back = 0, front = 0 }
	for _, d in ipairs(plot:FindFirstChild("Garden") and plot.Garden:GetChildren() or {}) do
		if d.Name == "Picket" then
			local lx, lz = d.Position.X - floor.Position.X, d.Position.Z - (floor.Position.Z - floor.Size.Z / 2)
			if lx < -15 then sides.left += 1 elseif lx > 15 then sides.right += 1 elseif lz > 35 then sides.back += 1
			elseif lz < 0 then
				sides.front += 1
				check("fence clear of the way in", math.abs(lx) >= 6, d:GetFullName())
			end
			check("pickets are solid", d.CanCollide, d:GetFullName())
		end
	end
	check("picket fence", sides.left >= 20 and sides.right >= 20 and sides.back >= 15 and sides.front >= 8,
		("%s left %d right %d back %d front %d"):format(plot.Name, sides.left, sides.right, sides.back, sides.front))
end

-- landmarks: every third obstacle is a big piece of its area's scenery (Config.Themes[k].Landmarks) on a solid
-- collider the size of its look; at least two per area, all inside the path
local marks = {}
for k = 1, NW do
	local set = Config.Themes[k].Landmarks
	check("landmark set", type(set) == "table" and #set >= 2, "Config.Themes[" .. k .. "].Landmarks")
	for _, n in ipairs(set or {}) do check("landmark prop", props and props:FindFirstChild(n) ~= nil, n) end
end
for _, o in ipairs(CS:GetTagged("Obstacle")) do
	if o:GetAttribute("Kind") == "Landmark" then
		local k = Util.WorldAt(o.Position)
		marks[k] = (marks[k] or 0) + 1
		check("landmark is big", math.max(o.Size.X, o.Size.Z) >= 13, o:GetFullName())
		check("landmark is solid", o.CanCollide and o.Anchored, o:GetFullName())
		check("landmark inside the path", math.abs(o.Position.X - M.TrackX) + math.max(o.Size.X, o.Size.Z) / 2 <= hw, o:GetFullName())
		check("landmark in its theme", table.find(Config.Themes[k].Landmarks or {}, o:GetAttribute("Look")) ~= nil,
			o:GetFullName() .. " in area " .. k .. ": " .. tostring(o:GetAttribute("Look")))
	end
end
for k = 1, NW do check("landmarks per area", (marks[k] or 0) >= 2, ("area %d: %d"):format(k, marks[k] or 0)) end

-- wall design: rock strata on every cliff, and each area's own feature on its canyon walls (Config.Themes[k].Wall);
-- all of it visual only, and in the canyon it hugs the cliffs instead of floating over the path
local FEATURE = { Vines = "WallVine", Roots = "WallRoot", Crystals = "WallCrystal", Veins = "WallVein", Pillars = "WallPillar" }
local design = map:FindFirstChild("WallDesign")
check("wall design", design ~= nil, "Map/WallDesign missing")
local strata, feat = {}, {}
for _, d in ipairs(design and design:GetDescendants() or {}) do
	if d:IsA("BasePart") then
		check("wall design is visual", not d.CanCollide and not d.CanTouch and not d.CanQuery, d:GetFullName())
		local canyon = d.Position.Z < -70
		-- (a fall's pool, rim and splash lie on the ground at the path's edge: the cascade checks below cover them)
		if canyon and d.Position.Z > Util.TopZ and not d:FindFirstAncestor("Cascade") then
			-- (a wall build's pieces up the face, 14+ over the ground, may reach a little further over the path)
			local high = d:FindFirstAncestor("WallBuild") and d.Position.Y > Util.TrackY(d.Position.Z) + 14
			check("wall design hugs the cliffs", math.abs(d.Position.X - M.TrackX) >= hw - (high and 12 or 6), d:GetFullName() .. (" at x %.1f"):format(d.Position.X))
		end
		local k = canyon and Util.WorldAt(d.Position) or 0
		if d.Name == "Strata" then strata[k] = (strata[k] or 0) + 1 end
		feat[k .. d.Name] = (feat[k .. d.Name] or 0) + 1
	end
end
for k = 0, NW do check("wall strata", (strata[k] or 0) >= 20, ("area %d: %d bands"):format(k, strata[k] or 0)) end
for k = 1, NW do
	if not isPlaza(k) then
		local w = Config.Themes[k].Wall
		local name = w and FEATURE[w.Feature]
		check("wall feature", name ~= nil and (feat[k .. name] or 0) >= 20, ("area %d: %s x%d"):format(k, tostring(name), name and feat[k .. name] or 0))
	end
end

-- obstacles stand in even rows: each zone's rows are exactly its Spacing apart, and a row holds two obstacles at
-- least a lane apart, or one that sweeps the whole width (a rolling boulder, or sliding ice) alone; across the map
-- the five lanes get even shares; no rock rows anywhere; the snow area has sliding ice, and only it does
local SWEEP = { RollingBoulder = true, IceBlock = true }
local LANE_W = (2 * hw - 16) / 5
local rowsAt, lanes, ice = {}, { 0, 0, 0, 0, 0 }, {}
for _, o in ipairs(CS:GetTagged("Obstacle")) do
	local kind, id = o:GetAttribute("Kind"), o:GetAttribute("Row")
	check("no rock rows", kind ~= "RockRow", o:GetFullName())
	check("obstacle in a row", id ~= nil and o:GetAttribute("RowZ") ~= nil, o:GetFullName())
	if id then
		rowsAt[id] = rowsAt[id] or { z = o:GetAttribute("RowZ"), items = {} }
		table.insert(rowsAt[id].items, o)
	end
	if kind == "IceBlock" then
		local k = Util.WorldAt(o.Position)
		ice[k] = (ice[k] or 0) + 1
		check("ice slides", CS:HasTag(o, "Slider") and o:GetAttribute("Moving") == true and o:GetAttribute("Glide") == true, o:GetFullName())
	elseif not SWEEP[kind] then
		local lane = math.clamp(math.floor((o.Position.X - (M.TrackX - hw + 8)) / LANE_W) + 1, 1, 5)
		lanes[lane] += 1
	end
end
local byZone = {}
for id, r in pairs(rowsAt) do
	local n = #r.items
	if SWEEP[r.items[1]:GetAttribute("Kind")] then
		check("sweeper alone", n == 1, ("row %d: %d"):format(id, n))
	else
		check("two per row", n == 2, ("row %d: %d obstacles"):format(id, n))
		if n == 2 then check("a lane apart", math.abs(r.items[1].Position.X - r.items[2].Position.X) >= LANE_W, ("row %d"):format(id)) end
	end
	local k = Util.WorldAt(Vector3.new(0, 0, r.z))
	byZone[k] = byZone[k] or {}
	table.insert(byZone[k], r.z)
end
for k = 1, NW do
	local zs = byZone[k] or {}
	table.sort(zs)
	check("rows per area", #zs >= 4, ("area %d: %d rows"):format(k, #zs))
	for i = 2, #zs do
		check("rows evenly spaced", math.abs(zs[i] - zs[i - 1] - Config.Worlds[k].Spacing) < 0.5, ("area %d: %.1f apart"):format(k, zs[i] - zs[i - 1]))
	end
end
local mean = (lanes[1] + lanes[2] + lanes[3] + lanes[4] + lanes[5]) / 5
for i, n in ipairs(lanes) do check("lanes evenly used", n >= mean * 0.6 and n <= mean * 1.4, ("lane %d: %d (mean %.1f)"):format(i, n, mean)) end
for k = 1, NW do
	local snow = Config.Themes[k].Particles == "Snow"
	check("sliding ice in the snow area", (ice[k] or 0) >= (snow and 2 or 0) and (snow or (ice[k] or 0) == 0), ("area %d: %d ice blocks"):format(k, ice[k] or 0))
end

-- more wall design: rock ledges with their area's tops on every stretch of wall, and one cascade down each canyon
-- wall per area in its style (Config.Themes[k].Wall.Cascade), from the wall's top down to the ground
local ledges, falls = {}, {}
for _, d in ipairs(design and design:GetDescendants() or {}) do
	if d:IsA("BasePart") and d.Name == "WallLedge" then
		local k = d.Position.Z < M.FootZ and Util.WorldAt(d.Position) or 0
		ledges[k] = (ledges[k] or 0) + 1
	elseif d:IsA("Model") and d.Name == "Cascade" then
		-- measured over its parts (a model's bounding box follows its pivot, which may be tilted)
		local lo, hi, sx, sz, n = math.huge, -math.huge, 0, 0, 0
		for _, q in ipairs(d:GetDescendants()) do
			if q:IsA("BasePart") then
				lo = math.min(lo, q.Position.Y - q.Size.Y / 2); hi = math.max(hi, q.Position.Y + q.Size.Y / 2)
				sx += q.Position.X; sz += q.Position.Z; n += 1
			end
		end
		local x, z = sx / math.max(n, 1), sz / math.max(n, 1)
		local k, g = Util.WorldAt(Vector3.new(x, 0, z)), Util.TrackY(z)
		falls[k] = falls[k] or { left = 0, right = 0 }
		if x < M.TrackX then falls[k].left += 1 else falls[k].right += 1 end
		check("cascade top to bottom", n > 0 and lo <= g + 3 and hi >= g + 60, d:GetFullName() .. (" in area %d: %.0f..%.0f over ground %.0f"):format(k, lo, hi, g))
		check("cascade in its style", k > 0 and (isPlaza(k) or d:GetAttribute("Style") == Config.Themes[k].Wall.Cascade), d:GetFullName() .. (" in area %d"):format(k))
		-- it flows into a pool: drops stream down it (unless frozen), and it lands inside a stone-rimmed pool
		local low, pool, rim, flow = nil, nil, 0, false
		for _, q in ipairs(d:GetDescendants()) do
			if q.Name == "CascadeSheet" and (not low or q.Position.Y < low.Position.Y) then low = q
			elseif q.Name == "CascadePool" then pool = q
			elseif q.Name == "PoolRim" then rim += 1
			elseif q:IsA("ParticleEmitter") and q.Name == "Flow" then flow = true end
		end
		local gap = low and pool and Vector3.new(low.Position.X - pool.Position.X, 0, low.Position.Z - pool.Position.Z).Magnitude
		check("fall lands in its pool", gap and gap <= pool.Size.Y / 2 and pool.Size.Y >= 14, d:GetFullName() .. (" in area %d: %s"):format(k, tostring(gap)))
		check("pool has a rim", rim >= 8, d:GetFullName() .. (" in area %d: %d rim stones"):format(k, rim))
		check("fall flows", flow == (d:GetAttribute("Style") ~= "Frozen"), d:GetFullName() .. (" in area %d"):format(k))
		-- connected: one straight sheet from the cliff's top right down into the pool; and animated: streaks that slide
		-- down it and ripples that spread over the pool (tags Falls.client.lua moves, with their settings)
		local sheets, streaks, ripples = 0, 0, 0
		for _, q in ipairs(d:GetDescendants()) do
			if q.Name == "CascadeSheet" then sheets += 1 end
			if CS:HasTag(q, "FallStreak") and typeof(q:GetAttribute("Top")) == "CFrame" and q:GetAttribute("Length") and q:GetAttribute("Speed") and q:GetAttribute("Phase") then
				streaks += 1
			end
			if CS:HasTag(q, "PoolRipple") and q:GetAttribute("MaxSize") and q:GetAttribute("Period") and q:GetAttribute("BaseTransparency") then ripples += 1 end
		end
		check("fall is one sheet", sheets == 1, d:GetFullName() .. (" in area %d: %d sheets"):format(k, sheets))
		if low and pool then
			local bottom, topY = low.Position.Y - low.Size.Y / 2, low.Position.Y + low.Size.Y / 2
			check("fall connected to its pool", bottom <= pool.Position.Y + 0.6 and bottom >= pool.Position.Y - 2 and gap <= pool.Size.Y / 2 - 1 and topY >= g + 69,
				d:GetFullName() .. (" in area %d: bottom %.1f, pool %.1f, top %.1f over ground %.1f"):format(k, bottom, pool.Position.Y, topY, g))
		end
		check("fall animated", streaks >= 4 and ripples >= 2, d:GetFullName() .. (" in area %d: %d streaks, %d ripples"):format(k, streaks, ripples))
	end
end
for k = 0, NW do if not isPlaza(k) then check("wall ledges", (ledges[k] or 0) >= 6, ("area %d: %d ledges"):format(k, ledges[k] or 0)) end end
for k = 1, NW do
	if not isPlaza(k) then
		local f = falls[k] or { left = 0, right = 0 }
		check("a cascade down each wall", f.left == 1 and f.right == 1, ("area %d: %d left, %d right"):format(k, f.left, f.right))
	end
end

-- polish: no edge decoration stands in a fall's pool, and wall-top decorations stand on the grass right under them
-- (each cliff column's top is level, so the top steps up the slope; clouds, stars and islands hover their Lift above)
local wallRay = RaycastParams.new()
wallRay.FilterType = Enum.RaycastFilterType.Include
wallRay.FilterDescendantsInstances = { map.Wall }
local pools, onWall, onWallIn = {}, 0, {}
for _, d in ipairs(design and design:GetDescendants() or {}) do if d.Name == "CascadePool" then table.insert(pools, d) end end
for _, m in ipairs(map.Stadium:GetDescendants()) do
	if m:IsA("Model") and m:GetAttribute("Decor") then
		local p = m:GetPivot()
		if m:GetAttribute("OnWall") then
			onWall += 1
			local wk = Util.WorldAt(p.Position); onWallIn[wk] = (onWallIn[wk] or 0) + 1
			local r = workspace:Raycast(Vector3.new(p.X, p.Y + 60, p.Z), Vector3.new(0, -120, 0), wallRay)
			local want = r and r.Position.Y + (m:GetAttribute("Lift") or 0)
			check("wall-top decor on the grass", want and math.abs(p.Y - want) < 0.3, m:GetFullName() .. (" %.1f off"):format(want and p.Y - want or 999))
		else
			local cf, size = m:GetBoundingBox()
			for _, pl in ipairs(pools) do
				local d = Vector3.new(cf.X - pl.Position.X, 0, cf.Z - pl.Position.Z).Magnitude
				check("no decor in a pool", d >= pl.Size.Y / 2 + 2 + math.max(size.X, size.Z) / 2,
					m:GetFullName() .. (" at (%.0f, %.0f)"):format(cf.X, cf.Z))
			end
		end
	end
end
if not anyPlaza then
	check("wall-top decor", onWall >= 30, onWall .. " wall-top decorations marked OnWall")
else
	for k = 1, NW do
		if not isPlaza(k) then check("wall-top decor", (onWallIn[k] or 0) >= 6, ("area %d: %d"):format(k, onWallIn[k] or 0)) end
	end
end

-- every platform: a visual-only mesh (nothing collides with, touches or rays it) keeps just a box for collision, and
-- the dressing (signs, decorations, particles holders, wall design) casts no shadows
for _, root in ipairs({ map, workspace:FindFirstChild("Plots") }) do
	for _, d in ipairs(root and root:GetDescendants() or {}) do
		if d:IsA("MeshPart") and not d.CanCollide and not d.CanTouch and not d.CanQuery then
			check("visual meshes use box collision", d.CollisionFidelity == Enum.CollisionFidelity.Box, d:GetFullName())
		end
	end
end
for _, folder in ipairs({ map:FindFirstChild("Stadium"), map:FindFirstChild("WallDesign") }) do
	for _, d in ipairs(folder and folder:GetDescendants() or {}) do
		if d:IsA("BasePart") then check("decorations cast no shadow", not d.CastShadow, d:GetFullName()) end
	end
end

-- an egg rolling down against either cliff still hatches: wherever a ball of any size fits beside the finish, the
-- finish line (Util.AtFinish) counts it
do
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { map.Wall }
	for z = M.FinishZ, M.FinishZ + 15 do
		for _, r in ipairs({ 2.5, 4, 6.5 }) do
			for _, side in ipairs({ -1, 1 }) do
				local hit = workspace:Raycast(Vector3.new(M.TrackX, Util.TrackY(z) + r, z), Vector3.new(side * 200, 0, 0), rp)
				local x = hit and hit.Position.X - side * r or M.TrackX + side * 200
				check("finish reaches the cliffs", Util.AtFinish and Util.AtFinish(Vector3.new(x, 0, z)), ("ball %.1f at x %.1f, z %d"):format(r, x, z))
			end
		end
	end
end

-- obstacles sit in the ground: every upright look (a tree, giant or landmark) has the downhill edge of its bottom just
-- under the slope, never floating and never sunk past half a stud there; every standing obstacle has worn ground under
-- it and its area's cover round it (a log, cover along it); every sweeper runs on a track across the path
local obstacleFolder = map.Track.Obstacles
local upright = {}
for k = 1, NW do
	local t = Config.Themes[k]
	upright[t.Tree], upright[t.Giant] = true, true
	for _, n in ipairs(t.Landmarks) do upright[n] = true end
end
for _, m in ipairs(obstacleFolder:GetChildren()) do
	if m:IsA("Model") and upright[m.Name] then
		local corners, low, gap = {}, math.huge, -math.huge
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				for i = 0, 7 do
					local c = d.CFrame * (d.Size / 2 * Vector3.new(i % 2 * 2 - 1, i // 2 % 2 * 2 - 1, i // 4 * 2 - 1))
					table.insert(corners, c)
					low = math.min(low, c.Y)
				end
			end
		end
		for _, c in ipairs(corners) do
			if c.Y < low + 1 then gap = math.max(gap, c.Y - Util.TrackY(c.Z)) end
		end
		check("obstacle planted", gap <= 0 and gap >= -0.5, m:GetFullName() .. (" bottom edge %.2f off the slope"):format(gap))
	end
end
local pieces = {}
for _, d in ipairs(obstacleFolder:GetChildren()) do
	if d:IsA("BasePart") and (d.Name == "Footing" or d.Name == "Cover" or d.Name == "SweepTrack") then
		check("footing is decoration", not (d.CanCollide or d.CanTouch or d.CanQuery), d:GetFullName())
		table.insert(pieces, d)
	end
end
for _, o in ipairs(CS:GetTagged("Obstacle")) do
	local kind = o:GetAttribute("Kind")
	local at = o:GetAttribute("BaseCF") and o:GetAttribute("BaseCF").Position or o.Position
	local reach = math.max(o.Size.X, o.Size.Y, o.Size.Z) / 2 + 3
	local n = { Footing = 0, Cover = 0, SweepTrack = 0 }
	for _, d in ipairs(pieces) do
		-- (a track lies across the path at its sweeper's row)
		local off = d.Name == "SweepTrack" and math.abs(d.Position.Z - (o:GetAttribute("RowZ") or math.huge)) or Vector3.new(d.Position.X - at.X, 0, d.Position.Z - at.Z).Magnitude
		if off < (d.Name == "SweepTrack" and 0.5 or reach) then n[d.Name] += 1 end
	end
	if o:GetAttribute("Moving") then
		check("sweeper on a track", n.SweepTrack == 1, o:GetFullName())
	else
		if isPlaza(Util.WorldAt(at)) then -- (a Plaza area: footing under every standing obstacle; `plaza cover` checks the rest)
			check("obstacle in the ground", kind == "Log" or n.Footing >= 1, ("%s: %d footing"):format(o:GetFullName(), n.Footing))
		else
			check("obstacle in the ground", n.Cover >= 4 and (kind == "Log" or n.Footing >= 1), ("%s: %d footing, %d cover"):format(o:GetFullName(), n.Footing, n.Cover))
		end
	end
end

-- a lively map (Life.client.lua): everything tagged Lively has a motion the client knows and a period, and a model of
-- them streams in whole; in every area at least eight things sway, bob, spin, smoke or spark, its six eggs hover and its
-- level sign swings, clouds
-- drift over every area and the hub, petals, leaves or ash fall where the area has them (Config.Themes[k].Fall) and
-- nowhere else, and glows breathe in every area
local MOTIONS = { Sway = true, Swing = true, Bob = true, Spin = true, Hover = true, Drift = true, Turn = true, Fall = true }
local life, glowing = {}, {}
for _, x in ipairs(CS:GetTagged("Lively")) do
	local motion = x:GetAttribute("Motion")
	check("lively motion", MOTIONS[motion] and (x:GetAttribute("Period") or 0) > 0, x:GetFullName() .. " " .. tostring(motion))
	if x:IsA("Model") then check("lively models stream whole", x.ModelStreamingMode == Enum.ModelStreamingMode.Atomic, x:GetFullName()) end
	if x.Name == "GateBanner" then continue end -- (a gate's banners hang just downhill of the border; the Plaza block checks them)
	local at = x:GetAttribute("Pivot") or (x:IsA("Model") and x:GetPivot() or x.CFrame)
	local k = Util.WorldAt(at.Position)
	life[k] = life[k] or {}
	life[k][motion or "?"] = (life[k][motion or "?"] or 0) + 1
end
for _, p in ipairs(CS:GetTagged("Glow")) do
	check("glow", p:IsA("BasePart") and (p:GetAttribute("Period") or 0) > 0 and (p:GetAttribute("Depth") or 0) > 0, p:GetFullName())
	local k = Util.WorldAt(p.Position)
	glowing[k] = (glowing[k] or 0) + 1
end
local puffs = {}
for _, a in ipairs(map:GetDescendants()) do
	if a:IsA("Attachment") and (a.Name == "Smoke" or a.Name == "Flames" or a.Name == "Sparks") and a:FindFirstChildOfClass("ParticleEmitter") then
		local k = Util.WorldAt(a.WorldPosition)
		puffs[k] = (puffs[k] or 0) + 1
	end
end
for k = 0, NW do
	local l = life[k] or {}
	check("clouds drift", (l.Drift or 0) >= 2, ("area %d: %d clouds"):format(k, l.Drift or 0))
	if k > 0 then
		local moving = (l.Sway or 0) + (l.Bob or 0) + (l.Spin or 0) + (puffs[k] or 0)
		check("lively area", moving >= 8 and l.Hover == 6 and l.Swing == 1,
			("area %d: %d sway/bob/spin/smoke/sparks, %d eggs hover, %d signs swing"):format(k, moving, l.Hover or 0, l.Swing or 0))
		if not isPlaza(k) then
			local fall = Config.Themes[k].Fall
			check("falling", fall and (l.Fall or 0) >= 30 or not fall and l.Fall == nil, ("area %d: %d falling"):format(k, l.Fall or 0))
			check("glows", (glowing[k] or 0) >= 4, ("area %d: %d glows"):format(k, glowing[k] or 0))
		end
	end
end

-- the map's own sounds: every water or lava fall's pool, lava pool, fire bowl and campfire loops its sound from
-- Config.Sounds, heard nearby, tagged WorldSound so the Sound Effects switch can silence it
local loops, sources = {}, { Waterfall = 0, LavaFall = 0, LavaPool = 0, Fire = 0 }
for _, s in ipairs(CS:GetTagged("WorldSound")) do
	-- built silent so Studio's edit mode stays quiet; the client turns it up from the Volume attribute
	check("world sound quiet in Studio", s.Volume == 0 and (s:GetAttribute("Volume") or 0) > 0, s:GetFullName())
	check("world sound", s:IsA("Sound") and s.Looped and s.Playing and s.SoundId == Config.Sounds[s.Name] and s:GetAttribute("Volume")
		and s.RollOffMaxDistance > 0, s:GetFullName())
	loops[s.Name] = (loops[s.Name] or 0) + 1
end
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("Model") and d.Name == "Cascade" then
		local style = d:GetAttribute("Style")
		if style == "Water" then sources.Waterfall += 1 elseif style == "Lava" then sources.LavaFall += 1 end
	elseif d.Name == "LavaPool" and d:IsA("BasePart") then sources.LavaPool += 1
	elseif d.Name == "Brazier" or d:IsA("Model") and d.Name == "Deco_Campfire" then sources.Fire += 1 end
end
local needs = {} -- the source kinds an old (legacy) area still has to provide
for k = 1, NW do
	local t = Config.Themes[k]
	if not isPlaza(k) then
		if t.Wall.Cascade == "Water" then needs.Waterfall = true end
		if t.Wall.Cascade == "Lava" then needs.LavaFall = true end
		if t.Props == "Lava" then needs.LavaPool = true end
		if table.find(t.Decor.Big or {}, "Deco_Campfire") or table.find(t.Wall.Builds, "LairGate") then needs.Fire = true end
	end
end
for name, n in pairs(sources) do
	check("world sounds", (n > 0 or not needs[name]) and (loops[name] or 0) == n, ("%s: %d sounds for %d sources"):format(name, loops[name] or 0, n))
end

-- themed builds set into the canyon walls: at least four per area, in its own two kinds (Config.Themes[k].Wall.Builds),
-- both kinds and both walls in every area, each on its slab of rock
local builds = {}
for _, m in ipairs(design and design:GetChildren() or {}) do
	if m:IsA("Model") and m.Name == "WallBuild" then
		local cf = m:GetBoundingBox()
		local k = Util.WorldAt(cf.Position)
		local style = m:GetAttribute("Style")
		if not isPlaza(k) then check("wall build in its theme", k > 0 and table.find(Config.Themes[k].Wall.Builds, style) ~= nil, m:GetFullName() .. (" in area %d: %s"):format(k, tostring(style))) end
		check("wall build on its rock", m:FindFirstChild("BuildRock") ~= nil, m:GetFullName())
		builds[k] = builds[k] or { n = 0, kinds = {}, sides = {} }
		builds[k].n += 1
		builds[k].kinds[style or "?"] = true
		builds[k].sides[cf.X < M.TrackX and "left" or "right"] = true
	end
end
for k = 1, NW do
	if not isPlaza(k) then
		local b = builds[k] or { n = 0, kinds = {}, sides = {} }
		local kinds = 0
		for _, n in ipairs(Config.Themes[k].Wall.Builds or {}) do if b.kinds[n] then kinds += 1 end end
		check("wall builds", b.n >= 4 and kinds == 2 and b.sides.left and b.sides.right, ("area %d: %d builds, %d kinds"):format(k, b.n, kinds))
	end
end

-- the map remake (.superpowers/sdd/2026-10-30-worlds-plaza/design/shared.md section 7): the checks of every area built
-- the Plaza way (Config.Map.PlazaAreas); world tasks add their two wall build styles to PLAZA_BUILDS, their cascade's
-- style to PLAZA_FALLS and their own checks to WORLD
local plazaReport = {} -- one line of part counts per Plaza area, printed above PASS
do
	local PLAZA_BUILDS = { {}, {}, {}, {}, {} } -- [k] = { "<ground build style>", "<face build style>" }
	local PLAZA_FALLS = {} -- [k] = "<the kit's cascade style>": "Water", "Frozen" or "Lava"
	local WORLD = {} -- [k] = function(k, roots) ... end
	local BAN = {} -- creature words (the owner's rule: no animals, figures, remains, wings)
	for w in ("skull bone bones skeleton wing wings feather feathers snowman snowmen nostril fang fangs horn horns eye eyes"
		.. " tooth teeth claw claws tail beak paw paws brainrot dragon statue figure mascot animal bird fish bunny rabbit cat"
		.. " dog bear fox deer owl bee butterfly frog duck squirrel creature monster ghost face head mouth nose ear ears halo"
		.. " wolf bat phoenix penguin yeti angel cherub dove swan pegasus unicorn insect firefly fireflies spider snail snake"
		.. " worm crab shark whale turtle lizard mouse pig cow sheep horse lion tiger monkey"):gmatch("%a+") do
		BAN[w] = true
	end
	for _, b in ipairs(Config.Brainrots) do BAN[b.Name:lower()] = true end -- (a brainrot's model keeps its name when cloned)
	local function creature(name) -- by whole words: "GateLantern" is gate + lantern, so "Thorn" never matches "horn"
		if BAN[name:lower()] then return true end
		for w in name:gsub("(%l)(%u)", "%1 %2"):gsub("[^%a]+", " "):lower():gmatch("%a+") do
			if BAN[w] then return true end
		end
		return false
	end
	local function areaOf(x) -- a slider by its BaseCF, a Model by its box, a part by its position
		local base = x:GetAttribute("BaseCF")
		return Util.WorldAt(base and base.Position or x:IsA("Model") and x:GetBoundingBox().Position or x.Position)
	end
	local slope, up = Util.TrackFrame(0, M.FootZ).Position, Util.TrackFrame(0, M.FootZ).UpVector
	-- does a part's box reach the roll zone: over the floor at |x| <= 95, 0.6 to 30 studs over the slope (measured
	-- square to the slope, so a flat slab lying on it never counts)?
	local function inRollZone(p)
		local x0, x1, h0, h1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
		local s = p.Size / 2
		for i = 0, 7 do
			local c = p.CFrame * Vector3.new((i % 2 * 2 - 1) * s.X, (i // 2 % 2 * 2 - 1) * s.Y, (i // 4 * 2 - 1) * s.Z)
			local h = (c - slope):Dot(up)
			x0, x1, h0, h1 = math.min(x0, c.X), math.max(x1, c.X), math.min(h0, h), math.max(h1, h)
			z0, z1 = math.min(z0, c.Z), math.max(z1, c.Z)
		end
		return x1 > M.TrackX - hw and x0 < M.TrackX + hw and h1 > 0.6 and h0 < 30 and z0 < M.FootZ and z1 > Util.TopZ
	end
	-- does a part's box (its whole XZ footprint, not its centre) reach a gate band, the hatch band or an egg ring?
	local function inBand(p)
		local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
		local s = p.Size / 2
		for i = 0, 7 do
			local c = p.CFrame * Vector3.new((i % 2 * 2 - 1) * s.X, (i // 2 % 2 * 2 - 1) * s.Y, (i // 4 * 2 - 1) * s.Z)
			x0, x1, z0, z1 = math.min(x0, c.X), math.max(x1, c.X), math.min(z0, c.Z), math.max(z1, c.Z)
		end
		if z1 > M.FootZ - 45 then return true end
		for j = 2, NW do if z1 > zoneStart(j) - 15 and z0 < zoneStart(j) + 15 then return true end end
		for _, e in ipairs(CS:GetTagged("EggPedestal")) do
			local dx = math.max(x0 - e.Position.X, 0, e.Position.X - x1)
			local dz = math.max(z0 - e.Position.Z, 0, e.Position.Z - z1)
			if dx * dx + dz * dz < 16 then return true end
		end
		return false
	end
	local function partsOf(list) -- every BasePart in or under the given roots
		local out = {}
		for _, r in ipairs(list) do
			if r:IsA("BasePart") then table.insert(out, r) end
			for _, d in ipairs(r:GetDescendants()) do if d:IsA("BasePart") then table.insert(out, d) end end
		end
		return out
	end
	local function named(root, name, class) -- the descendants of root with that name (and class, if given)
		local out = {}
		for _, d in ipairs(root and root:GetDescendants() or {}) do
			if d.Name == name and (not class or d:IsA(class)) then table.insert(out, d) end
		end
		return out
	end
	local function swings(m) return CS:HasTag(m, "Lively") and m:GetAttribute("Motion") == "Swing" and typeof(m:GetAttribute("Pivot")) == "CFrame" end
	local CAP = { Rock = 15, Tree = 15, Giant = 19, Landmark = 19, Log = 10, RollingBoulder = 11, IceBlock = 11 }
	local PIECES = { Footing = true, Cover = true, SweepTrack = true }
	for k = 0, NW do
		if not isPlaza(k) then continue end
		local W = k > 0 and map.Stadium:FindFirstChild("World" .. k) or nil
		local roots = { dressing = W and W:GetChildren() or {}, obstacles = {}, walls = {}, kept = {} }
		local colliders, capObstacles = {}, 0
		if k > 0 then
			for _, o in ipairs(CS:GetTagged("Obstacle")) do
				if areaOf(o) == k then
					table.insert(colliders, o)
					capObstacles += CAP[o:GetAttribute("Kind")] or 0
					for _, c in ipairs(o:GetChildren()) do if c:IsA("Model") and c.Name == "Look" then table.insert(roots.obstacles, c) end end
				end
			end
			for _, d in ipairs(obstacleFolder:GetChildren()) do
				if d:IsA("BasePart") and PIECES[d.Name] and areaOf(d) == k then table.insert(roots.obstacles, d) end
			end
		end
		for _, d in ipairs(design and design:GetChildren() or {}) do
			if areaOf(d) == k then table.insert(d.Name == "Strata" and roots.kept or roots.walls, d) end
		end
		for _, d in ipairs(map.Wall:GetDescendants()) do
			if d.Name == "WallGrassEdge" and d:IsA("BasePart") and areaOf(d) == k then table.insert(roots.kept, d) end
		end
		local dressingP, obstacleP, wallP, keptP = partsOf(roots.dressing), partsOf(roots.obstacles), partsOf(roots.walls), partsOf(roots.kept)
		local all = {}
		for _, list in ipairs({ dressingP, obstacleP, wallP, keptP }) do for _, p in ipairs(list) do table.insert(all, p) end end
		local nDressing, nObstacles, nWalls, nKept = #dressingP, #obstacleP, #wallP, #keptP

		-- every area: decoration only, muted colours, small lights, no creatures, within budget and phone limits
		for _, p in ipairs(all) do
			check("plaza decor flags", not (p.CanCollide or p.CanTouch or p.CanQuery), p:GetFullName())
			if p.Material ~= Enum.Material.Neon then
				check("plaza palette", select(2, p.Color:ToHSV()) <= 0.75, p:GetFullName() .. (" saturation %.2f"):format(select(2, p.Color:ToHSV())))
			elseif not p:FindFirstAncestor("Cascade") then
				check("plaza small lights", math.max(p.Size.X, p.Size.Y, p.Size.Z) <= 2.5, p:GetFullName())
			end
		end
		local neon, glass, lights, emitters, lively = 0, 0, 0, 0, 0
		for _, list in ipairs({ roots.dressing, roots.obstacles, roots.walls, roots.kept }) do
			for _, r in ipairs(list) do
				local xs = r:GetDescendants()
				table.insert(xs, r)
				for _, x in ipairs(xs) do
					if (x:IsA("BasePart") or x:IsA("Model")) and x.Name ~= "" then check("no creatures", not creature(x.Name), x:GetFullName()) end
					if x:IsA("BasePart") and x.Material == Enum.Material.Neon then neon += 1 end
					if x:IsA("BasePart") and x.Material == Enum.Material.Glass then glass += 1 end
					if x:IsA("PointLight") then
						lights += 1
						check("plaza phone limits", x.Range <= 16 and x.Brightness <= 1, x:GetFullName() .. " too strong")
					end
					if x:IsA("ParticleEmitter") then emitters += 1 end
					if CS:HasTag(x, "Lively") then lively += 1 end
					check("plaza phone limits", not (x:IsA("MeshPart") or x:IsA("Texture") or x:IsA("Decal")), x:GetFullName())
					check("plaza phone limits", not x:IsA("Sound") or x:FindFirstAncestor("Cascade") ~= nil, x:GetFullName())
				end
			end
		end
		check("plaza phone limits", neon <= 24 and glass <= 40 and lights <= 2 and emitters <= 4 and lively <= 60,
			("area %d: %d neon, %d glass, %d lights, %d emitters, %d lively"):format(k, neon, glass, lights, emitters, lively))
		local capWalls = k == 5 and 310 or k == 0 and 130 or 240
		check("plaza budget", nDressing <= 260 and nObstacles <= capObstacles and nWalls <= capWalls,
			("area %d: dressing %d/260, obstacles %d/%d, walls %d/%d"):format(k, nDressing, nObstacles, capObstacles, nWalls, capWalls))

		if k > 0 then
			-- nothing stands where players walk or eggs roll but an obstacle's own look, footing and cover, the fallers and the fall
			for _, list in ipairs({ dressingP, wallP }) do
				for _, p in ipairs(list) do
					local skip = p:FindFirstAncestor("Cascade") or p.Transparency >= 1 or (CS:HasTag(p, "Lively") and p:GetAttribute("Motion") == "Fall")
					if not skip then check("plaza roll zone clear", not inRollZone(p), p:GetFullName()) end
				end
			end
			for _, p in ipairs(obstacleP) do
				if p.Name == "Footing" or p.Name == "SweepTrack" then check("plaza roll zone clear", not inRollZone(p), p:GetFullName()) end
			end
			-- cover: 0-2 pieces at a standing obstacle, clear of the gate, hatch and egg bands
			local covers = {}
			for _, p in ipairs(obstacleP) do
				if p.Name == "Cover" then
					check("plaza cover", not inBand(p), p:GetFullName() .. " in a gate, hatch or egg band")
					local best, bd = nil, math.huge
					for _, o in ipairs(CS:GetTagged("Obstacle")) do
						local at = o:GetAttribute("BaseCF") and o:GetAttribute("BaseCF").Position or o.Position
						local d = Vector3.new(p.Position.X - at.X, 0, p.Position.Z - at.Z).Magnitude
						if d < bd then best, bd = o, d end
					end
					local standing = best and best:GetAttribute("Kind") ~= "Log" and not CS:HasTag(best, "Slider") and not best:GetAttribute("Moving")
					check("plaza cover", standing and bd <= math.max(best.Size.X, best.Size.Z) / 2 + 3, p:GetFullName() .. (" %.1f from %s"):format(bd, best and best:GetFullName() or "?"))
					if best then covers[best] = (covers[best] or 0) + 1 end
				end
			end
			for o, n in pairs(covers) do check("plaza cover", n <= 4, ("%s: %d cover parts"):format(o:GetFullName(), n)) end
			-- obstacle looks: one Look Model each, welded to a slider, covering the collider, planted when upright
			for _, o in ipairs(colliders) do
				local kind = o:GetAttribute("Kind")
				local looks = {}
				for _, c in ipairs(o:GetChildren()) do if c:IsA("Model") and c.Name == "Look" then table.insert(looks, c) end end
				local lp = looks[1] and partsOf({ looks[1] }) or {}
				local most = (kind == "Giant" or kind == "Landmark") and 14 or 10
				check("plaza look", #looks == 1 and #lp >= 1 and #lp <= most, ("%s: %d looks, %d parts"):format(o:GetFullName(), #looks, #lp))
				if #looks ~= 1 or #lp == 0 then continue end
				if CS:HasTag(o, "Slider") then
					check("plaza slider look welded", not CS:HasTag(looks[1], "Lively"), looks[1]:GetFullName())
					for _, p in ipairs(lp) do
						local welded = false
						for _, w in ipairs(p:GetChildren()) do if w:IsA("WeldConstraint") and w.Part0 == o then welded = true end end
						for _, w in ipairs(o:GetChildren()) do if w:IsA("WeldConstraint") and w.Part0 == o and w.Part1 == p then welded = true end end
						check("plaza slider look welded", not p.Anchored and p.Massless and welded and not CS:HasTag(p, "Lively"), p:GetFullName())
					end
				end
				if kind == "Rock" or kind == "RollingBoulder" or kind == "Log" or kind == "Giant" or kind == "Landmark" then
					local frame = o:GetAttribute("BaseCF") or o.CFrame
					local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
					for _, p in ipairs(lp) do
						for i = 0, 7 do
							local c = frame:PointToObjectSpace(p.CFrame * (p.Size / 2 * Vector3.new(i % 2 * 2 - 1, i // 2 % 2 * 2 - 1, i // 4 * 2 - 1)))
							x0, x1, z0, z1 = math.min(x0, c.X), math.max(x1, c.X), math.min(z0, c.Z), math.max(z1, c.Z)
						end
					end
					local want, got = o.Size.X * o.Size.Z, (x1 - x0) * (z1 - z0)
					check("plaza look covers its collider", got >= want * 0.75 and got <= want * 1.25, ("%s: look %.1f, collider %.1f"):format(o:GetFullName(), got, want))
				end
				if kind == "Tree" or kind == "Giant" or kind == "Landmark" then -- (old "obstacle planted" test, on the Look)
					local corners, low, gap = {}, math.huge, -math.huge
					for _, p in ipairs(lp) do
						for i = 0, 7 do
							local c = p.CFrame * (p.Size / 2 * Vector3.new(i % 2 * 2 - 1, i // 2 % 2 * 2 - 1, i // 4 * 2 - 1))
							table.insert(corners, c)
							low = math.min(low, c.Y)
						end
					end
					for _, c in ipairs(corners) do if c.Y < low + 1 then gap = math.max(gap, c.Y - Util.TrackY(c.Z)) end end
					check("plaza look planted", gap <= 0 and gap >= -0.5, ("%s: bottom edge %.2f off the slope"):format(o:GetFullName(), gap))
				end
			end
			-- the LEVEL sign: a beam across the wall tops, the board hanging from it, swinging
			local world = Config.Worlds[k]
			local sign = W and W:FindFirstChild("LevelSign")
			local beam = sign and sign:FindFirstChild("SignBeam", true)
			local board = sign and sign:FindFirstChild("LevelBoard", true)
			local hang = sign and sign:FindFirstChild("SignHang", true)
			check("plaza level sign", sign and sign:IsA("Model") and beam and board and hang and hang:IsA("Model"), ("area %d: LevelSign, SignBeam, LevelBoard, SignHang"):format(k))
			if sign and beam and board and hang then
				local says, speed = false, k < 2
				for _, t in ipairs(board:GetDescendants()) do
					if t:IsA("TextLabel") then
						if t.Text == "LEVEL " .. k then says = true end
						if t.Text:find(Util.Format(world.MinSpeed), 1, true) then speed = true end
					end
				end
				check("plaza level sign", beam.Size.X >= canyonW - 10 and beam.Position.Y > board.Position.Y
					and board.Position.Y >= Util.TrackY(board.Position.Z) + 40 and says and speed and swings(hang),
					("area %d: beam %.0f, board %.0f over the slope, says %s, speed %s, swings %s"):format(k, beam.Size.X,
						board.Position.Y - Util.TrackY(board.Position.Z), tostring(says), tostring(speed), tostring(swings(hang))))
			end
			-- the egg-odds board: timber on the left wall, the egg's name and one share per rarity
			local odds = W and W:FindFirstChild("OddsSign", true)
			check("plaza odds board", odds and odds:IsA("BasePart") and odds.Position.X < -95, ("area %d: OddsSign at x < -95"):format(k))
			if odds then
				local egg, shares, want = false, 0, 0
				for _ in pairs(world.Odds) do want += 1 end
				for _, t in ipairs(odds:GetDescendants()) do
					if t:IsA("TextLabel") then
						if t.Text:find(world.Egg:upper(), 1, true) then egg = true end
						if t.Text:find("%d+%%") then shares += 1 end
					end
				end
				check("plaza odds board", egg and shares == want, ("area %d: egg name %s, %d of %d shares"):format(k, tostring(egg), shares, want))
			end
			-- the speed gate's pillars, lanterns and banners (k >= 2), or the finish (k = 1)
			if k >= 2 then
				local pillars, lanterns, banners = named(W, "GatePillar", "BasePart"), named(W, "GateLantern", "BasePart"), named(W, "GateBanner", "Model")
				local ok = #pillars == 2 and #lanterns == 2 and #banners == 2
				for _, list in ipairs({ pillars, lanterns }) do
					for _, p in ipairs(list) do ok = ok and math.abs(p.Position.X) >= 96 and math.abs(p.Position.Z - zoneStart(k)) <= 0.01 end
				end
				for _, p in ipairs(lanterns) do ok = ok and CS:HasTag(p, "Glow") end
				for _, b in ipairs(banners) do ok = ok and swings(b) end
				check("plaza gate pillars", ok, ("area %d: %d pillars, %d lanterns, %d banners"):format(k, #pillars, #lanterns, #banners))
			else
				local line = map.Track:FindFirstChild("FinishLine")
				local kerbs, lamps = named(W, "FinishKerb", "BasePart"), named(W, "FinishLamp", "BasePart")
				local ok = line and (line.Size - Vector3.new(190, 0.2, 3)).Magnitude < 0.01 and math.abs(line.Position.Z + 85) < 0.01
					and line.Material ~= Enum.Material.Neon and #kerbs == 2 and #lamps == 2
				for _, p in ipairs(lamps) do ok = ok and CS:HasTag(p, "Glow") end
				check("plaza finish", ok, ("%d kerbs, %d lamps, line %s"):format(#kerbs, #lamps, line and tostring(line.Size) or "missing"))
			end
			-- one cascade, in the kit's style, its pool clear of every collider, slider row and egg, its rim flat
			local falls = {}
			for _, x in ipairs(roots.walls) do if x:IsA("Model") and x.Name == "Cascade" then table.insert(falls, x) end end
			local fall = falls[1]
			check("plaza cascade", #falls == 1 and fall:GetAttribute("Style") == PLAZA_FALLS[k] and fall:GetAttribute("Style") ~= "Light",
				("area %d: %d cascades, style %s, want %s"):format(k, #falls, tostring(fall and fall:GetAttribute("Style")), tostring(PLAZA_FALLS[k])))
			local pool = fall and fall:FindFirstChild("CascadePool", true)
			if pool then
				local r = pool.Size.Y / 2
				for _, p in ipairs(workspace:GetPartBoundsInRadius(pool.Position, r + 4)) do
					check("plaza cascade", not CS:HasTag(p, "Obstacle"), p:GetFullName() .. " by the pool")
				end
				for _, s in ipairs(CS:GetTagged("Slider")) do
					check("plaza cascade", math.abs((s:GetAttribute("RowZ") or math.huge) - pool.Position.Z) >= r + 10.5, s:GetFullName() .. "'s row by the pool")
				end
				for _, e in ipairs(CS:GetTagged("EggPedestal")) do
					check("plaza cascade", flat(e.Position - pool.Position) >= r + 9, e:GetFullName() .. " by the pool")
				end
				for _, p in ipairs(named(fall, "PoolRim", "BasePart")) do check("plaza cascade", not inRollZone(p), p:GetFullName() .. " stands up") end
			end
			-- two wall builds, one on each wall, each on its rock, in the area's two styles
			local builds, sides = {}, {}
			for _, x in ipairs(roots.walls) do if x:IsA("Model") and x.Name == "WallBuild" then table.insert(builds, x) end end
			for _, b in ipairs(builds) do
				local n = #partsOf({ b })
				sides[b:GetBoundingBox().X < 0 and "left" or "right"] = true
				check("plaza wall builds", b:FindFirstChild("BuildRock") and n >= 20 and n <= 40 and table.find(PLAZA_BUILDS[k], b:GetAttribute("Style")) ~= nil,
					("%s: %d parts, style %s"):format(b:GetFullName(), n, tostring(b:GetAttribute("Style"))))
			end
			check("plaza wall builds", #builds == 2 and sides.left and sides.right, ("area %d: %d builds"):format(k, #builds))
			-- nooks along the path's edges and wall tops on the grass
			local nooks, tops = 0, 0
			for _, x in ipairs(roots.dressing) do
				if x:IsA("Model") and x.Name == "Nook" then
					nooks += 1
					check("plaza nooks and wall tops", #partsOf({ x }) <= 12, x:GetFullName() .. (" %d parts"):format(#partsOf({ x })))
				elseif x:IsA("Model") and x.Name == "WallTop" then
					tops += 1
					check("plaza nooks and wall tops", #partsOf({ x }) <= 12, x:GetFullName() .. (" %d parts"):format(#partsOf({ x })))
					local p = x:GetPivot()
					local hit = workspace:Raycast(Vector3.new(p.X, p.Y + 60, p.Z), Vector3.new(0, -120, 0), wallRay)
					check("plaza nooks and wall tops", hit and math.abs(p.Y - hit.Position.Y) <= 0.3, x:GetFullName() .. (" %.1f off the grass"):format(hit and p.Y - hit.Position.Y or 999))
				end
			end
			check("plaza nooks and wall tops", nooks >= 4 and nooks <= 8 and tops >= 3 and tops <= 6, ("area %d: %d nooks, %d wall tops"):format(k, nooks, tops))
			-- life: fallers where the theme has them, and a few glows
			local l = life[k] or {}
			if Config.Themes[k].Fall then
				check("plaza falling", (l.Fall or 0) >= 20, ("area %d: %d falling"):format(k, l.Fall or 0))
			else
				check("plaza falling", l.Fall == nil, ("area %d: %d falling"):format(k, l.Fall or 0))
			end
			check("plaza glows", (glowing[k] or 0) >= 2 and (glowing[k] or 0) <= 12, ("area %d: %d glows"):format(k, glowing[k] or 0))
		end
		table.insert(plazaReport, ("plaza %d: dressing %d, obstacles %d (cap %d), walls %d, kept %d, new %d")
			:format(k, nDressing, nObstacles, capObstacles, nWalls, nKept, nDressing + nObstacles + nWalls))
		if WORLD[k] then WORLD[k](k, roots) end
	end
end
return failure or ((#plazaReport > 0 and table.concat(plazaReport, "\n") .. "\n" or "") .. "PASS")
