-- Edit-mode build: mountain, worlds, roll track + obstacles, hub, plots. Safe to re-run (rebuilds Map + Plots).
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local tmp = Instance.new("Folder")
RS.Config:Clone().Parent = tmp
RS.Util:Clone().Parent = tmp
local Config = require(tmp.Config)
local Util = require(tmp.Util)
local M = Config.Map
local NW = #Config.Worlds
local rng = Random.new(7)
local C = Color3.fromRGB
local A = CFrame.Angles
local rad = math.rad

for _, n in ipairs({ "Map", "Plots" }) do
	local old = workspace:FindFirstChild(n)
	if old then old:Destroy() end
end
local map = Instance.new("Folder"); map.Name = "Map"; map.Parent = workspace
local function folder(name, parent)
	local f = Instance.new("Folder"); f.Name = name; f.Parent = parent or map; return f
end
local mountain, track, hub, decor = folder("Mountain"), folder("Track"), folder("Hub"), folder("Decor")
local obstacles, spawns = folder("Obstacles", track), folder("Spawns", track)

local function part(props)
	local p = Instance.new(props.Class or "Part")
	props.Class = nil
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	local parent = props.Parent; props.Parent = nil
	local tags = props.Tags; props.Tags = nil
	local attrs = props.Attrs; props.Attrs = nil
	for k, v in pairs(props) do p[k] = v end
	for _, t in ipairs(tags or {}) do CS:AddTag(p, t) end
	for k, v in pairs(attrs or {}) do p:SetAttribute(k, v) end
	p.Parent = parent
	return p
end

local function surfaceText(p, face, text, color, bg)
	local g = Instance.new("SurfaceGui")
	g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 20
	g.LightInfluence = 0; g.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = bg and 0 or 1; t.BackgroundColor3 = bg or C(0, 0, 0)
	t.Text = text; t.TextScaled = true; t.Font = Enum.Font.FredokaOne; t.TextColor3 = color or C(255, 255, 255)
	t.Name = "Label"; t.Parent = g
	local s = Instance.new("UIStroke"); s.Thickness = 3; s.Parent = t
	return t
end

local function billboard(adornee, size, offset, lines)
	local b = Instance.new("BillboardGui")
	b.Size = size; b.StudsOffset = offset; b.AlwaysOnTop = false; b.MaxDistance = 250; b.LightInfluence = 0
	b.Adornee = adornee; b.Parent = adornee
	local list = Instance.new("UIListLayout"); list.HorizontalAlignment = Enum.HorizontalAlignment.Center; list.Parent = b
	for i, l in ipairs(lines) do
		local t = Instance.new("TextLabel")
		t.LayoutOrder = i; t.Size = UDim2.new(1, 0, l.h or 0.2, 0); t.BackgroundTransparency = 1
		t.Text = l.text; t.TextScaled = true; t.Font = Enum.Font.FredokaOne; t.TextColor3 = l.color or C(255, 255, 255)
		local s = Instance.new("UIStroke"); s.Thickness = 2; s.Parent = t
		t.Parent = b
	end
	return b
end

-- which way does a WedgePart's high side face? measure instead of guessing
local probe = part({ Class = "WedgePart", Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(0, 5000, 0), Parent = workspace })
local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include; params.FilterDescendantsInstances = { probe }
local hitBack = workspace:Raycast(Vector3.new(0, 5010, 1.5), Vector3.new(0, -20, 0), params)
local hitFront = workspace:Raycast(Vector3.new(0, 5010, -1.5), Vector3.new(0, -20, 0), params)
local wedgeHighAtPlusZ = hitBack.Position.Y > hitFront.Position.Y
probe:Destroy()
-- rotate so the high side points to world -Z (uphill)
local wedgeRot = wedgeHighAtPlusZ and A(0, math.pi, 0) or CFrame.identity

---------------------------------------------------------------- MOUNTAIN
local W = M.PlateauMaxX - M.PlateauMinX
local midX = (M.PlateauMaxX + M.PlateauMinX) / 2
local rock = C(115, 105, 95)
local function zFront(k) return M.FootZ - k * M.SlopeLength - (k - 1) * M.PlateauDepth end
local function zBack(k) return zFront(k) - M.PlateauDepth end

for k, world in ipairs(Config.Worlds) do
	local wf = folder("World" .. k, mountain)
	local y0, y1 = (k - 1) * M.WorldHeight, k * M.WorldHeight
	local zs = k == 1 and M.FootZ or zBack(k - 1)
	local ze = zFront(k)
	local L = zs - ze
	local slopeLen = math.sqrt(L * L + M.WorldHeight ^ 2)
	local phi = math.atan2(M.WorldHeight, L)
	local midTop = Vector3.new(midX, (y0 + y1) / 2, (zs + ze) / 2)
	local slopeCF = CFrame.new(midTop) * A(phi, 0, 0)
	-- walking ramp
	part({ Name = "Slope", Size = Vector3.new(W, 2, slopeLen), CFrame = slopeCF * CFrame.new(0, -1, 0),
		Color = world.Ground, Material = world.Material, Parent = wf })
	-- dirt path down the middle of the ramp
	part({ Name = "Path", Size = Vector3.new(22, 0.2, slopeLen), CFrame = slopeCF * CFrame.new(-10, 0.05, 0),
		Color = C(150, 115, 80), Material = Enum.Material.Ground, CanCollide = false, Parent = wf })
	-- fill under the ramp
	if y0 > 0 then
		part({ Name = "Base", Size = Vector3.new(W, y0, L), CFrame = CFrame.new(midX, y0 / 2, (zs + ze) / 2),
			Color = rock, Material = Enum.Material.Rock, Parent = wf })
	end
	part({ Class = "WedgePart", Name = "Fill", Size = Vector3.new(W, M.WorldHeight - 2.2, L),
		CFrame = CFrame.new(midX, y0 + (M.WorldHeight - 2.2) / 2, (zs + ze) / 2) * wedgeRot,
		Color = rock, Material = Enum.Material.Rock, Parent = wf })
	-- stairs on the left side of the ramp
	local steps = math.floor(L / 5)
	local rise = M.WorldHeight / steps
	for i = 1, steps do
		local top = y0 + i * rise
		local z = zs - (i - 0.5) * (L / steps)
		part({ Name = "Step", Size = Vector3.new(16, rise + 2, L / steps), CFrame = CFrame.new(M.PlateauMinX + 8, top - (rise + 2) / 2, z),
			Color = C(170, 160, 150), Material = Enum.Material.Cobblestone, Parent = wf })
	end
	-- plateau
	part({ Name = "PlateauBody", Size = Vector3.new(W, y1 - 2, M.PlateauDepth), CFrame = CFrame.new(midX, (y1 - 2) / 2, ze - M.PlateauDepth / 2),
		Color = rock, Material = Enum.Material.Rock, Parent = wf })
	local top = part({ Name = "Plateau", Size = Vector3.new(W, 2, M.PlateauDepth), CFrame = CFrame.new(midX, y1 - 1, ze - M.PlateauDepth / 2),
		Color = world.Ground, Material = world.Material, Parent = wf })
	top:SetAttribute("World", k)
	local zc = Util.PlateauCenterZ(k)

	-- egg pedestal
	part({ Name = "PedestalBase", Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 8, 8), CFrame = CFrame.new(-45, y1 + 1.5, zc) * A(0, 0, rad(90)),
		Color = C(240, 240, 240), Material = Enum.Material.Marble, Parent = wf })
	local egg = part({ Name = "PedestalEgg", Shape = Enum.PartType.Ball, Size = Vector3.one * 4.5, CFrame = CFrame.new(-45, y1 + 6, zc),
		Color = world.EggColor, Material = Enum.Material.SmoothPlastic, Parent = wf, Tags = { "EggPedestal" }, Attrs = { World = k } })
	local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.Sphere; mesh.Scale = Vector3.new(1, 1.3, 1); mesh.Parent = egg
	local glow = Instance.new("PointLight"); glow.Color = world.EggColor; glow.Range = 14; glow.Brightness = 2; glow.Parent = egg
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Grab Egg"; prompt.ObjectText = world.Egg; prompt.HoldDuration = 0.3; prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false; prompt.Parent = egg
	local lines = { { text = world.Egg, h = 0.28, color = world.EggColor } }
	for _, r in ipairs(Config.RarityOrder) do
		if world.Odds[r] then
			table.insert(lines, { text = ("%s %d%%"):format(r, world.Odds[r]), h = 0.12, color = Config.Rarities[r].Color })
		end
	end
	billboard(egg, UDim2.fromScale(8, 9), Vector3.new(0, 7.5, 0), lines)

	-- start roll pad, on the track side of the plateau
	local pad = part({ Name = "StartPad", Size = Vector3.new(14, 1, 14), CFrame = CFrame.new(18, y1 + 0.5, zc),
		Color = C(60, 230, 110), Material = Enum.Material.Neon, Parent = wf, Tags = { "StartPad" }, Attrs = { World = k } })
	surfaceText(pad, Enum.NormalId.Top, "START\nROLL", C(255, 255, 255))
	billboard(pad, UDim2.fromScale(10, 3), Vector3.new(0, 5, 0), { { text = "🥚 START ROLL", h = 1, color = C(120, 255, 150) } })

	-- world sign
	local sign = part({ Name = "Sign", Size = Vector3.new(30, 8, 1), CFrame = CFrame.new(-30, y1 + 12, zBack(k) + 2),
		Color = C(60, 40, 30), Material = Enum.Material.Wood, Parent = wf })
	surfaceText(sign, Enum.NormalId.Back, ("WORLD %d\n%s"):format(k, world.Name:upper()), world.EggColor)
	part({ Name = "SignPost", Size = Vector3.new(1, 12, 1), CFrame = CFrame.new(-30, y1 + 4, zBack(k) + 2), Color = C(60, 40, 30), Material = Enum.Material.Wood, Parent = wf })

	-- speed gate at the top of the ramp (world 1 has none)
	if world.MinSpeed > 0 then
		local gate = part({ Name = "Gate", Size = Vector3.new(W, 26, 1.5), CFrame = CFrame.new(midX, y1 + 13, ze - 1),
			Color = C(255, 80, 80), Material = Enum.Material.ForceField, Transparency = 0.2, Parent = wf,
			Tags = { "Gate" }, Attrs = { MinSpeed = world.MinSpeed, World = k } })
		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local t = surfaceText(gate, face, ("🔒 Need %d Speed\n→ %s"):format(world.MinSpeed, world.Name), C(255, 255, 255))
			t.Parent.PixelsPerStud = 8
		end
	end

	-- decoration per world
	local function decorPos()
		local side = rng:NextNumber() < 0.5
		local x = side and rng:NextNumber(M.PlateauMinX + 18, -58) or rng:NextNumber(-5, M.PlateauMaxX - 4)
		local z = rng:NextNumber(zBack(k) + 4, ze - 4)
		return x, z
	end
	for i = 1, 10 do
		local x, z = decorPos()
		if math.abs(x + 45) < 8 and math.abs(z - zc) < 8 then continue end
		if math.abs(x - 18) < 10 and math.abs(z - zc) < 10 then continue end
		local base = Vector3.new(x, y1, z)
		if k == 1 then
			part({ Name = "Bush", Shape = Enum.PartType.Ball, Size = Vector3.one * rng:NextNumber(3, 5), CFrame = CFrame.new(base + Vector3.new(0, 1.2, 0)), Color = C(70, 150, 60), Material = Enum.Material.Grass, Parent = decor })
			part({ Name = "Flower", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.9, CFrame = CFrame.new(base + Vector3.new(1.5, 0.5, 1)), Color = ({ C(255, 90, 120), C(255, 230, 80), C(150, 120, 255) })[i % 3 + 1], Material = Enum.Material.SmoothPlastic, CanCollide = false, Parent = decor })
		elseif k == 2 then
			local h = rng:NextNumber(10, 16)
			part({ Name = "Trunk", Size = Vector3.new(1.5, h * 0.4, 1.5), CFrame = CFrame.new(base + Vector3.new(0, h * 0.2, 0)), Color = C(100, 70, 45), Material = Enum.Material.Wood, Parent = decor })
			for j = 0, 2 do
				local s = (3 - j) * h * 0.18
				part({ Name = "Pine", Size = Vector3.new(s, h * 0.25, s), CFrame = CFrame.new(base + Vector3.new(0, h * (0.4 + j * 0.2), 0)) * A(0, rad(45 * j), 0), Color = C(35, 95, 50), Material = Enum.Material.LeafyGrass, Parent = decor })
			end
		elseif k == 3 then
			local h = rng:NextNumber(5, 11)
			part({ Name = "Crystal", Size = Vector3.new(2, h, 2), CFrame = CFrame.new(base + Vector3.new(0, h / 2 - 0.5, 0)) * A(rad(rng:NextNumber(-15, 15)), rad(45), rad(rng:NextNumber(-15, 15))), Color = C(150, 210, 255), Material = Enum.Material.Ice, Transparency = 0.2, Parent = decor })
			part({ Name = "Snow", Shape = Enum.PartType.Ball, Size = Vector3.one * 4, CFrame = CFrame.new(base + Vector3.new(2, -0.8, 1)), Color = C(250, 250, 255), Material = Enum.Material.Snow, Parent = decor })
		elseif k == 4 then
			local pool = part({ Name = "LavaPool", Size = Vector3.new(rng:NextNumber(4, 8), 0.3, rng:NextNumber(4, 8)), CFrame = CFrame.new(base + Vector3.new(0, 0.1, 0)), Color = C(255, 100, 20), Material = Enum.Material.Neon, CanCollide = false, Parent = decor })
			if i % 3 == 0 then
				local f = Instance.new("Fire"); f.Size = 6; f.Heat = 8; f.Parent = pool
			end
			part({ Name = "VolcanicRock", Size = Vector3.new(3, 3, 3), CFrame = CFrame.new(base + Vector3.new(4, 1, 2)) * A(rad(20), rad(30), 0), Color = C(40, 30, 30), Material = Enum.Material.Basalt, Parent = decor })
		else
			for j = 1, 4 do
				part({ Name = "Cloud", Shape = Enum.PartType.Ball, Size = Vector3.one * rng:NextNumber(4, 7), CFrame = CFrame.new(base + Vector3.new(j * 3 - 6, 14 + rng:NextNumber(0, 2), rng:NextNumber(-2, 2))), Color = C(255, 255, 255), Material = Enum.Material.SmoothPlastic, CanCollide = false, Transparency = 0.1, Parent = decor })
			end
			part({ Name = "GoldPillar", Shape = Enum.PartType.Cylinder, Size = Vector3.new(10, 2, 2), CFrame = CFrame.new(base + Vector3.new(0, 5, 0)) * A(0, 0, rad(90)), Color = C(255, 210, 80), Material = Enum.Material.Foil, Parent = decor })
		end
	end
end

-- wall between the mountain and the track so players can't wander onto it
local tLen = math.sqrt((M.FootZ - Util.TopZ) ^ 2 + Util.TopY ^ 2)
local tMidZ = (M.FootZ + Util.TopZ) / 2
local hw = M.TrackWidth / 2

---------------------------------------------------------------- TRACK
local stone = C(120, 120, 130)
part({ Name = "Floor", Size = Vector3.new(M.TrackWidth + 6, 2, tLen), CFrame = Util.TrackFrame(M.TrackX, tMidZ) * CFrame.new(0, -1, 0),
	Color = stone, Material = Enum.Material.Slate, Parent = track, Tags = { "TrackFloor" } })
part({ Name = "WallLeft", Size = Vector3.new(2, 34, tLen), CFrame = Util.TrackFrame(M.TrackX - hw - 1, tMidZ) * CFrame.new(0, 17, 0),
	Color = C(95, 90, 85), Material = Enum.Material.Rock, Parent = track, Tags = { "TrackWall" } })
part({ Name = "WallRight", Size = Vector3.new(2, 12, tLen), CFrame = Util.TrackFrame(M.TrackX + hw + 1, tMidZ) * CFrame.new(0, 6, 0),
	Color = C(95, 90, 85), Material = Enum.Material.Rock, Parent = track, Tags = { "TrackWall" } })
part({ Name = "TopCap", Size = Vector3.new(M.TrackWidth, 14, 2), CFrame = Util.TrackFrame(M.TrackX, Util.TopZ + 1) * CFrame.new(0, 7, 0),
	Color = C(95, 90, 85), Material = Enum.Material.Rock, Parent = track, Tags = { "TrackWall" } })
-- glowing rails on the wall tops
for _, x in ipairs({ -hw - 1, hw + 1 }) do
	local h = x < 0 and 34 or 12
	part({ Name = "Rail", Size = Vector3.new(2.2, 0.6, tLen), CFrame = Util.TrackFrame(M.TrackX + x, tMidZ) * CFrame.new(0, h, 0),
		Color = C(255, 200, 60), Material = Enum.Material.Neon, CanCollide = false, Parent = track })
end
-- run-out at the bottom
local runLen = M.RunoutEndZ - M.FootZ
part({ Name = "Runout", Size = Vector3.new(M.TrackWidth + 6, 2, runLen), CFrame = CFrame.new(M.TrackX, -1, (M.FootZ + M.RunoutEndZ) / 2),
	Color = stone, Material = Enum.Material.Slate, Parent = track, Tags = { "TrackFloor" } })
for _, x in ipairs({ -hw - 1, hw + 1 }) do
	part({ Name = "RunoutWall", Size = Vector3.new(2, 10, runLen), CFrame = CFrame.new(M.TrackX + x, 5, (M.FootZ + M.RunoutEndZ) / 2),
		Color = C(95, 90, 85), Material = Enum.Material.Rock, Parent = track, Tags = { "TrackWall" } })
end
part({ Name = "RunoutEnd", Size = Vector3.new(M.TrackWidth, 10, 4), CFrame = CFrame.new(M.TrackX, 5, M.RunoutEndZ + 2),
	Color = C(255, 230, 120), Material = Enum.Material.SmoothPlastic, Parent = track })
-- finish line + arch
local finishCF = Util.TrackFrame(M.TrackX, M.FinishZ)
local fl = part({ Name = "FinishLine", Size = Vector3.new(M.TrackWidth, 0.2, 3), CFrame = finishCF * CFrame.new(0, 0.1, 0),
	Color = C(255, 255, 255), Material = Enum.Material.Neon, CanCollide = false, Parent = track })
for _, x in ipairs({ -hw - 2, hw + 2 }) do
	part({ Name = "ArchPost", Size = Vector3.new(2, 24, 2), CFrame = CFrame.new(M.TrackX + x, 12 + finishCF.Position.Y, M.FinishZ),
		Color = C(40, 40, 40), Material = Enum.Material.Metal, Parent = track })
end
local banner = part({ Name = "FinishBanner", Size = Vector3.new(M.TrackWidth + 6, 6, 1), CFrame = CFrame.new(M.TrackX, 25 + finishCF.Position.Y, M.FinishZ),
	Color = C(20, 20, 20), Material = Enum.Material.SmoothPlastic, Parent = track })
surfaceText(banner, Enum.NormalId.Back, "🏁 FINISH — HATCH! 🏁", C(255, 230, 80))
surfaceText(banner, Enum.NormalId.Front, "🏁 FINISH 🏁", C(255, 230, 80))

-- ball spawn points
for k = 1, NW do
	part({ Name = "World" .. k, Size = Vector3.new(2, 2, 2), CFrame = Util.TrackFrame(M.TrackX, Util.PlateauCenterZ(k)) * CFrame.new(0, Config.Egg.BallSize / 2 + 1, 0),
		Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, Parent = spawns })
end

---------------------------------------------------------------- OBSTACLES
local function obstacleTags(p, kind, moving)
	CS:AddTag(p, "Obstacle"); p:SetAttribute("Kind", kind)
	if moving then p:SetAttribute("Moving", true) end
end
local builders = {}
function builders.Rock(z)
	local x = rng:NextNumber(-hw + 5, hw - 5)
	local s = rng:NextNumber(5, 8)
	local p = part({ Name = "Rock", Size = Vector3.new(s, s * 0.8, s), CFrame = Util.TrackFrame(M.TrackX + x, z) * CFrame.new(0, s * 0.3, 0) * A(rad(rng:NextNumber(0, 40)), rad(rng:NextNumber(0, 90)), rad(rng:NextNumber(0, 40))),
		Color = C(110, 105, 100), Material = Enum.Material.Slate, Parent = obstacles })
	obstacleTags(p, "Rock")
end
function builders.Log(z)
	local len = M.TrackWidth * 0.55
	local side = rng:NextNumber() < 0.5 and -1 or 1
	local p = part({ Name = "Log", Shape = Enum.PartType.Cylinder, Size = Vector3.new(len, 3.2, 3.2), CFrame = Util.TrackFrame(M.TrackX + side * (hw - len / 2), z) * CFrame.new(0, 1.6, 0),
		Color = C(120, 80, 45), Material = Enum.Material.Wood, Parent = obstacles })
	obstacleTags(p, "Log")
end
function builders.SpinningBar(z)
	local base = Util.TrackFrame(M.TrackX, z)
	local post = part({ Name = "SpinPost", Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 2.5, 2.5), CFrame = base * CFrame.new(0, 2.5, 0) * A(0, 0, rad(90)),
		Color = C(60, 60, 60), Material = Enum.Material.Metal, Parent = obstacles })
	obstacleTags(post, "SpinningBar")
	local barCF = base * CFrame.new(0, 2.6, 0)
	local bar = part({ Name = "SpinBar", Size = Vector3.new(M.TrackWidth * 0.85, 1.6, 1.6), CFrame = barCF,
		Color = C(230, 50, 50), Material = Enum.Material.SmoothPlastic, Parent = obstacles, Tags = { "Spinner" },
		Attrs = { BaseCF = barCF, SpinSpeed = rng:NextNumber(1.2, 2.2) * (rng:NextNumber() < 0.5 and -1 or 1) } })
	obstacleTags(bar, "SpinningBar", true)
end
function builders.SwingingAxe(z)
	local base = Util.TrackFrame(M.TrackX, z)
	for _, x in ipairs({ -hw + 1, hw - 1 }) do
		part({ Name = "AxePost", Size = Vector3.new(1.5, 22, 1.5), CFrame = base * CFrame.new(x, 11, 0), Color = C(70, 50, 35), Material = Enum.Material.Wood, Parent = obstacles })
	end
	part({ Name = "AxeBeam", Size = Vector3.new(M.TrackWidth, 1.5, 1.5), CFrame = base * CFrame.new(0, 22, 0), Color = C(70, 50, 35), Material = Enum.Material.Wood, Parent = obstacles })
	local hinge = base * CFrame.new(0, 21, 0)
	local model = Instance.new("Model"); model.Name = "SwingingAxe"
	local arm = part({ Name = "AxeArm", Size = Vector3.new(0.8, 15, 0.8), CFrame = hinge * CFrame.new(0, -7.5, 0), Color = C(60, 60, 60), Material = Enum.Material.Metal, Parent = model })
	local blade = part({ Name = "AxeBlade", Size = Vector3.new(7, 5, 0.8), CFrame = hinge * CFrame.new(0, -16, 0), Color = C(200, 200, 210), Material = Enum.Material.Metal, Reflectance = 0.3, Parent = model })
	obstacleTags(arm, "SwingingAxe", true); obstacleTags(blade, "SwingingAxe", true)
	model.WorldPivot = hinge
	model:SetAttribute("BaseCF", hinge); model:SetAttribute("Amp", rad(rng:NextNumber(50, 70)))
	model:SetAttribute("Freq", rng:NextNumber(1.4, 2.2)); model:SetAttribute("Phase", rng:NextNumber(0, 6.28))
	CS:AddTag(model, "Swinger")
	model.Parent = obstacles
end
function builders.IceSpikes(z)
	local gapCenter = rng:NextNumber(-hw + 7, hw - 7)
	for x = -hw + 2.5, hw - 2.5, 5 do
		if math.abs(x - gapCenter) < 7 then continue end
		local base = Util.TrackFrame(M.TrackX + x, z + rng:NextNumber(-2, 2))
		for i = 0, 2 do
			local s = 3 - i * 0.9
			local p = part({ Name = "IceSpike", Size = Vector3.new(s, 2.2, s), CFrame = base * CFrame.new(0, 1.1 + i * 2, 0) * A(0, rad(45), 0),
				Color = C(170, 225, 255), Material = Enum.Material.Ice, Transparency = 0.1, Parent = obstacles })
			obstacleTags(p, "IceSpikes")
		end
	end
end
function builders.LavaPit(z)
	local side = rng:NextNumber() < 0.5 and -1 or 1
	local w = M.TrackWidth * 0.55
	local p = part({ Name = "LavaPit", Size = Vector3.new(w, 0.4, 12), CFrame = Util.TrackFrame(M.TrackX + side * (hw - w / 2), z) * CFrame.new(0, 0.15, 0),
		Color = C(255, 90, 10), Material = Enum.Material.Neon, CanCollide = false, Parent = obstacles })
	obstacleTags(p, "Lava")
	local f = Instance.new("Fire"); f.Size = 7; f.Heat = 6; f.Parent = p
end
function builders.RollingBoulder(z)
	local cf = Util.TrackFrame(M.TrackX, z) * CFrame.new(0, 4.5, 0)
	local p = part({ Name = "Boulder", Shape = Enum.PartType.Ball, Size = Vector3.one * 9, CFrame = cf, Color = C(90, 80, 75), Material = Enum.Material.Slate,
		Parent = obstacles, Tags = { "Slider" }, Attrs = { BaseCF = cf, Range = hw - 5, Freq = rng:NextNumber(0.8, 1.4), Phase = rng:NextNumber(0, 6.28) } })
	obstacleTags(p, "RollingBoulder", true)
end

local count = {}
for k, world in ipairs(Config.Worlds) do
	local z = Util.PlateauCenterZ(k) + 30
	local stop = Util.PlateauCenterZ(k - 1) - 12
	count[k] = 0
	while z < stop do
		local kind = world.Obstacles[rng:NextInteger(1, #world.Obstacles)]
		builders[kind](z)
		count[k] += 1
		z += world.Spacing * rng:NextNumber(0.85, 1.15)
	end
end

---------------------------------------------------------------- HUB
local spawn = workspace:FindFirstChild("SpawnLocation")
if spawn then
	spawn.CFrame = CFrame.new(0, 0.5, 85); spawn.Neutral = true
end
-- treadmill shop
local shop = part({ Name = "ShopCounter", Size = Vector3.new(14, 4, 5), CFrame = CFrame.new(80, 2, 80), Color = C(140, 90, 50), Material = Enum.Material.WoodPlanks, Parent = hub, Tags = { "ShopStand" } })
part({ Name = "ShopRoof", Size = Vector3.new(16, 1, 9), CFrame = CFrame.new(80, 11, 82), Color = C(230, 70, 70), Material = Enum.Material.Fabric, Parent = hub })
for _, x in ipairs({ 73, 87 }) do
	part({ Name = "ShopPost", Size = Vector3.new(1, 10, 1), CFrame = CFrame.new(x, 5.5, 85), Color = C(140, 90, 50), Material = Enum.Material.Wood, Parent = hub })
end
local shopSign = part({ Name = "ShopSign", Size = Vector3.new(14, 3, 0.5), CFrame = CFrame.new(80, 13, 78), Color = C(40, 30, 20), Parent = hub })
surfaceText(shopSign, Enum.NormalId.Front, "🏃 TREADMILL SHOP", C(255, 220, 90))
surfaceText(shopSign, Enum.NormalId.Back, "🏃 TREADMILL SHOP", C(255, 220, 90))
local sp = Instance.new("ProximityPrompt"); sp.ActionText = "Open Shop"; sp.ObjectText = "Treadmills & Slots"; sp.MaxActivationDistance = 12; sp.RequiresLineOfSight = false; sp.Parent = shop

-- mutation machine
local mm = Instance.new("Model"); mm.Name = "MutationMachine"; mm.Parent = hub
part({ Name = "MachineBase", Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 16, 16), CFrame = CFrame.new(-80, 1.5, 80) * A(0, 0, rad(90)), Color = C(50, 50, 70), Material = Enum.Material.Metal, Parent = mm })
part({ Name = "Dome", Shape = Enum.PartType.Ball, Size = Vector3.one * 12, CFrame = CFrame.new(-80, 8, 80), Color = C(180, 220, 255), Material = Enum.Material.Glass, Transparency = 0.6, CanCollide = false, Parent = mm })
local core = part({ Name = "Core", Shape = Enum.PartType.Ball, Size = Vector3.one * 3.5, CFrame = CFrame.new(-80, 8, 80), Color = C(200, 100, 255), Material = Enum.Material.Neon, CanCollide = false, Parent = mm, Tags = { "MachineCore" } })
for i = 1, 2 do
	part({ Name = "Ring" .. i, Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 9, 9), CFrame = CFrame.new(-80, 8, 80) * A(0, 0, rad(i == 1 and 90 or 0)),
		Color = i == 1 and C(255, 200, 60) or C(80, 220, 255), Material = Enum.Material.Neon, Transparency = 0.3, CanCollide = false, Parent = mm, Tags = { "MachineRing" },
		Attrs = { BaseCF = CFrame.new(-80, 8, 80) * A(0, 0, rad(i == 1 and 90 or 0)) } })
end
local mmBody = part({ Name = "Body", Size = Vector3.new(16, 3, 4), CFrame = CFrame.new(-80, 4.5, 72), Color = C(60, 60, 80), Material = Enum.Material.Metal, Parent = mm, Tags = { "MutationMachine" } })
local mmSign = part({ Name = "Sign", Size = Vector3.new(18, 3.5, 0.5), CFrame = CFrame.new(-80, 16, 80), Color = C(30, 20, 40), Parent = mm })
surfaceText(mmSign, Enum.NormalId.Front, "🧬 MUTATION MACHINE", C(220, 150, 255))
surfaceText(mmSign, Enum.NormalId.Back, "🧬 MUTATION MACHINE", C(220, 150, 255))
local mp = Instance.new("ProximityPrompt"); mp.ActionText = "Use Machine"; mp.ObjectText = "Mutation Machine"; mp.MaxActivationDistance = 14; mp.RequiresLineOfSight = false; mp.Parent = mmBody
local glowL = Instance.new("PointLight"); glowL.Color = C(200, 100, 255); glowL.Range = 20; glowL.Brightness = 3; glowL.Parent = core

-- mountain signpost
local mtn = part({ Name = "MountainSign", Size = Vector3.new(16, 4, 0.5), CFrame = CFrame.new(-25, 8, -70), Color = C(60, 40, 30), Material = Enum.Material.Wood, Parent = hub })
surfaceText(mtn, Enum.NormalId.Back, "⛰️ RUN UP THE MOUNTAIN ⬆", C(255, 255, 255))
surfaceText(mtn, Enum.NormalId.Front, "⛰️ MOUNTAIN", C(255, 255, 255))
part({ Name = "MountainSignPost", Size = Vector3.new(1, 6, 1), CFrame = CFrame.new(-25, 3, -70), Color = C(60, 40, 30), Material = Enum.Material.Wood, Parent = hub })

---------------------------------------------------------------- PLOTS
local plots = Instance.new("Folder"); plots.Name = "Plots"; plots.Parent = workspace
local plotColors = { C(255, 220, 220), C(220, 240, 255), C(220, 255, 225), C(255, 245, 210), C(240, 225, 255), C(255, 230, 245), C(225, 255, 250), C(245, 245, 230) }
local PW, PD, PZ0 = 96, 120, 100
for i = 1, 8 do
	local cx = (i - 4.5) * 104
	local plot = Instance.new("Model"); plot.Name = "Plot" .. i
	local floor = part({ Name = "Floor", Size = Vector3.new(PW, 1, PD), CFrame = CFrame.new(cx, 0.5, PZ0 + PD / 2), Color = plotColors[i], Material = Enum.Material.SmoothPlastic, Parent = plot })
	for _, s in ipairs({ { Vector3.new(PW, 1.6, 1), Vector3.new(0, 0.8, -PD / 2) }, { Vector3.new(PW, 1.6, 1), Vector3.new(0, 0.8, PD / 2) },
		{ Vector3.new(1, 1.6, PD), Vector3.new(-PW / 2, 0.8, 0) }, { Vector3.new(1, 1.6, PD), Vector3.new(PW / 2, 0.8, 0) } }) do
		part({ Name = "Trim", Size = s[1], CFrame = floor.CFrame * CFrame.new(s[2]), Color = C(90, 70, 60), Material = Enum.Material.Wood, Parent = plot })
	end
	local sign = part({ Name = "Sign", Size = Vector3.new(24, 5, 0.6), CFrame = CFrame.new(cx, 9, PZ0 - 1), Color = C(50, 35, 25), Material = Enum.Material.Wood, Parent = plot })
	surfaceText(sign, Enum.NormalId.Front, "Empty Base", C(255, 255, 255))
	part({ Name = "SignPost", Size = Vector3.new(1, 7, 1), CFrame = CFrame.new(cx, 3.5, PZ0 - 1), Color = C(50, 35, 25), Material = Enum.Material.Wood, Parent = plot })
	local slots = Instance.new("Folder"); slots.Name = "Slots"; slots.Parent = plot
	for s = 1, Config.Slots.Max do
		local col = (s - 1) % 6
		local row = math.floor((s - 1) / 6)
		part({ Name = tostring(s), Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 9, 9),
			CFrame = CFrame.new(cx + (col - 2.5) * 13, 1.1, PZ0 + 14 + row * 15) * A(0, 0, rad(90)),
			Color = C(255, 255, 255), Material = Enum.Material.SmoothPlastic, Transparency = 0.6, CanCollide = false, Parent = slots })
	end
	local spots = Instance.new("Folder"); spots.Name = "TreadmillSpots"; spots.Parent = plot
	for t = 1, #Config.Treadmills do
		part({ Name = tostring(t), Size = Vector3.new(8, 0.2, 14), CFrame = CFrame.new(cx + (t - 3.5) * 14, 1.1, PZ0 + PD - 16),
			Color = C(200, 200, 200), Transparency = 0.7, CanCollide = false, Parent = spots })
	end
	local home = part({ Class = "SpawnLocation", Name = "Spawn", Size = Vector3.new(8, 1, 8), CFrame = CFrame.new(cx, 1.1, PZ0 + 5),
		Neutral = true, Enabled = true, Transparency = 0.5, Color = C(255, 255, 255), CanCollide = false, Duration = 0, Parent = plot })
	home.TopSurface = Enum.SurfaceType.Smooth
	for _, d in ipairs(home:GetChildren()) do if d:IsA("Decal") then d:Destroy() end end
	Instance.new("Folder", plot).Name = "Brainrots"
	Instance.new("Folder", plot).Name = "Treadmills"
	plot.PrimaryPart = floor
	plot.Parent = plots
end

tmp:Destroy()
local parts = 0
for _, d in ipairs(map:GetDescendants()) do if d:IsA("BasePart") then parts += 1 end end
return ("map parts=%d wedgeHighAtPlusZ=%s obstacles/world=%s topY=%.0f topZ=%.0f"):format(parts, tostring(wedgeHighAtPlusZ), table.concat(count, ","), Util.TopY, Util.TopZ)
