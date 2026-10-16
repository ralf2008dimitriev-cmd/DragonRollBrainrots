-- Edit-mode build: mountain, worlds, stadium dressing, roll track + obstacles, hub, plots. Safe to re-run (rebuilds Map + Plots).
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local tmp = Instance.new("Folder")
RS.Config:Clone().Parent = tmp
RS.Util:Clone().Parent = tmp
RS.BrainrotVisuals:Clone().Parent = tmp
local Config = require(tmp.Config)
local Util = require(tmp.Util)
local Visuals = require(tmp.BrainrotVisuals)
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
-- outside the wall is void: no baseplate, no terrain
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then baseplate:Destroy() end
workspace.Terrain:Clear()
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
	p.Material = Enum.Material.SmoothPlastic -- cartoon default; props can override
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
local function zFront(k) return M.FootZ - k * M.SlopeLength - (k - 1) * M.PlateauDepth end
local function zBack(k) return zFront(k) - M.PlateauDepth end
-- eggs on every plateau: size, X, Z offset from the plateau centre (two of each size, clear of the pad, stairs and showcase)
local EGG_SPOTS = {
	{ "Small", -50, -24 }, { "Small", -12, 26 },
	{ "Medium", -30, -6 }, { "Medium", 2, 8 },
	{ "Large", -50, 24 }, { "Large", -12, -28 },
}

for k, world in ipairs(Config.Worlds) do
	local wf = folder("World" .. k, mountain)
	local theme = Config.Themes[k]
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
		Color = theme.Grass, Parent = wf })
	-- dirt path down the middle of the ramp
	part({ Name = "Path", Size = Vector3.new(22, 0.2, slopeLen), CFrame = slopeCF * CFrame.new(-10, 0.05, 0),
		Color = theme.Soil:Lerp(C(255, 255, 255), 0.25), CanCollide = false, Parent = wf })
	-- fill under the ramp
	if y0 > 0 then
		part({ Name = "Base", Size = Vector3.new(W, y0, L), CFrame = CFrame.new(midX, y0 / 2, (zs + ze) / 2),
			Color = theme.Soil, Parent = wf })
	end
	part({ Class = "WedgePart", Name = "Fill", Size = Vector3.new(W, M.WorldHeight - 2.2, L),
		CFrame = CFrame.new(midX, y0 + (M.WorldHeight - 2.2) / 2, (zs + ze) / 2) * wedgeRot,
		Color = theme.Soil, Parent = wf })
	-- stairs on the left side of the ramp
	local steps = math.floor(L / 5)
	local rise = M.WorldHeight / steps
	for i = 1, steps do
		local top = y0 + i * rise
		local z = zs - (i - 0.5) * (L / steps)
		part({ Name = "Step", Size = Vector3.new(16, rise + 2, L / steps), CFrame = CFrame.new(M.PlateauMinX + 8, top - (rise + 2) / 2, z),
			Color = theme.Soil:Lerp(C(255, 255, 255), 0.15), Parent = wf })
	end
	-- plateau
	part({ Name = "PlateauBody", Size = Vector3.new(W, y1 - 2, M.PlateauDepth), CFrame = CFrame.new(midX, (y1 - 2) / 2, ze - M.PlateauDepth / 2),
		Color = theme.Soil, Parent = wf })
	local top = part({ Name = "Plateau", Size = Vector3.new(W, 2, M.PlateauDepth), CFrame = CFrame.new(midX, y1 - 1, ze - M.PlateauDepth / 2),
		Color = theme.Grass, Parent = wf })
	top:SetAttribute("World", k)
	local zc = Util.PlateauCenterZ(k)

	-- start roll pad, on the track side of the plateau
	local pad = part({ Name = "StartPad", Size = Vector3.new(14, 1, 14), CFrame = CFrame.new(18, y1 + 0.5, zc),
		Color = C(60, 230, 110), Material = Enum.Material.Neon, Parent = wf, Tags = { "StartPad" }, Attrs = { World = k } })
	surfaceText(pad, Enum.NormalId.Top, "START\nROLL", C(255, 255, 255))
	billboard(pad, UDim2.fromScale(10, 3), Vector3.new(0, 5, 0), { { text = "🥚 START ROLL", h = 1, color = C(120, 255, 150) } })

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
		if math.abs(x + 45) < 8 and math.abs(z - zc) < 8 then continue end -- the old pedestal spot; kept so rng draws stay identical
		if math.abs(x - 18) < 10 and math.abs(z - zc) < 10 then continue end
		local base = Vector3.new(x, y1, z)
		-- decor too close to an egg is still drawn from rng (so the obstacle layout stays the same) but never placed
		local place = part
		for _, e in ipairs(EGG_SPOTS) do
			if math.abs(x - e[2]) < 9 and math.abs(z - zc - e[3]) < 9 then place = function() end end
		end
		if k == 1 then
			place({ Name = "Bush", Shape = Enum.PartType.Ball, Size = Vector3.one * rng:NextNumber(3, 5), CFrame = CFrame.new(base + Vector3.new(0, 1.2, 0)), Color = C(80, 185, 70), Parent = decor })
			place({ Name = "Flower", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.9, CFrame = CFrame.new(base + Vector3.new(1.5, 0.5, 1)), Color = ({ C(255, 90, 120), C(255, 230, 80), C(150, 120, 255) })[i % 3 + 1], Material = Enum.Material.SmoothPlastic, CanCollide = false, Parent = decor })
		elseif k == 2 then
			local h = rng:NextNumber(10, 16)
			place({ Name = "Trunk", Size = Vector3.new(1.5, h * 0.4, 1.5), CFrame = CFrame.new(base + Vector3.new(0, h * 0.2, 0)), Color = C(130, 85, 50), Parent = decor })
			for j = 0, 2 do
				local s = (3 - j) * h * 0.18
				place({ Name = "Pine", Shape = Enum.PartType.Ball, Size = Vector3.one * s, CFrame = CFrame.new(base + Vector3.new(0, h * (0.45 + j * 0.2), 0)), Color = C(60, 165, 80), Parent = decor })
			end
		elseif k == 3 then
			local h = rng:NextNumber(5, 11)
			place({ Name = "Crystal", Size = Vector3.new(2, h, 2), CFrame = CFrame.new(base + Vector3.new(0, h / 2 - 0.5, 0)) * A(rad(rng:NextNumber(-15, 15)), rad(45), rad(rng:NextNumber(-15, 15))), Color = C(150, 210, 255), Material = Enum.Material.Glass, Transparency = 0.2, Parent = decor })
			place({ Name = "Snow", Shape = Enum.PartType.Ball, Size = Vector3.one * 4, CFrame = CFrame.new(base + Vector3.new(2, -0.8, 1)), Color = C(250, 250, 255), Parent = decor })
		elseif k == 4 then
			local pool = place({ Name = "LavaPool", Size = Vector3.new(rng:NextNumber(4, 8), 0.3, rng:NextNumber(4, 8)), CFrame = CFrame.new(base + Vector3.new(0, 0.1, 0)), Color = C(255, 100, 20), Material = Enum.Material.Neon, CanCollide = false, Parent = decor })
			if i % 3 == 0 then
				local f = Instance.new("Fire"); f.Size = 6; f.Heat = 8; f.Parent = pool
			end
			place({ Name = "VolcanicRock", Shape = Enum.PartType.Ball, Size = Vector3.one * 3.2, CFrame = CFrame.new(base + Vector3.new(4, 1, 2)), Color = C(75, 58, 58), Parent = decor })
		else
			for j = 1, 4 do
				place({ Name = "Cloud", Shape = Enum.PartType.Ball, Size = Vector3.one * rng:NextNumber(4, 7), CFrame = CFrame.new(base + Vector3.new(j * 3 - 6, 14 + rng:NextNumber(0, 2), rng:NextNumber(-2, 2))), Color = C(255, 255, 255), Material = Enum.Material.SmoothPlastic, CanCollide = false, Transparency = 0.1, Parent = decor })
			end
			place({ Name = "GoldPillar", Shape = Enum.PartType.Cylinder, Size = Vector3.new(10, 2, 2), CFrame = CFrame.new(base + Vector3.new(0, 5, 0)) * A(0, 0, rad(90)), Color = C(255, 210, 80), Parent = decor })
		end
	end
end

---------------------------------------------------------------- STADIUM DRESSING (visual only)
-- Each world becomes a stadium level (Config.Themes): an arch with a LEVEL banner over the speed gate,
-- grandstands with a crowd, floodlights, field lines, props and particles. Every part here has
-- CanCollide, CanTouch and CanQuery off, so walking, gates and egg physics behave exactly as before.
local stadium = folder("Stadium")
local drng = Random.new(11) -- decoration only: obstacles are laid out from rng, so never draw from rng here
local PARTICLES = {
	Pollen    = { Rate = 6,  Life = NumberRange.new(6, 10), Speed = NumberRange.new(0.4, 1.2), Size = 0.35, Height = 6,  Dir = Enum.NormalId.Top,    Accel = Vector3.new(0, 0.15, 0), Light = 0.6, Colors = { C(150, 210, 255), C(255, 170, 220) } },
	Fireflies = { Rate = 10, Life = NumberRange.new(4, 7),  Speed = NumberRange.new(0.3, 1),   Size = 0.3,  Height = 6,  Dir = Enum.NormalId.Top,    Accel = Vector3.zero,            Light = 1,   Colors = { C(230, 255, 120), C(255, 220, 90) } },
	Snow      = { Rate = 70, Life = NumberRange.new(7, 10), Speed = NumberRange.new(5, 8),     Size = 0.4,  Height = 45, Dir = Enum.NormalId.Bottom, Accel = Vector3.new(0, -1, 0),   Light = 0.3, Colors = { C(255, 255, 255), C(220, 240, 255) } },
	Embers    = { Rate = 30, Life = NumberRange.new(3, 5),  Speed = NumberRange.new(3, 7),     Size = 0.3,  Height = 1,  Dir = Enum.NormalId.Top,    Accel = Vector3.new(0, 2, 0),    Light = 1,   Colors = { C(255, 200, 60), C(255, 70, 20) }, Texture = "rbxasset://textures/particles/fire_sparks_main.dds" },
	Sparkles  = { Rate = 14, Life = NumberRange.new(4, 7),  Speed = NumberRange.new(0.5, 2),   Size = 0.4,  Height = 4,  Dir = Enum.NormalId.Top,    Accel = Vector3.new(0, 0.5, 0),  Light = 1,   Colors = { C(255, 240, 170), C(255, 200, 60) } },
}

local function deco(props)
	props.CanCollide = false
	local p = part(props)
	p.CanTouch = false; p.CanQuery = false -- CanQuery can only go off once CanCollide is off
	return p
end
local function with(base, extra)
	local t = table.clone(base)
	for key, v in pairs(extra) do t[key] = v end
	return deco(t)
end
local function fontOf(name)
	local ok, f = pcall(function() return Enum.Font[name] end)
	return ok and f or Enum.Font.FredokaOne
end
local function skyBeam(holder, from, to, color, width)
	local a0 = Instance.new("Attachment"); a0.Parent = holder; a0.WorldPosition = from
	local a1 = Instance.new("Attachment"); a1.Parent = holder; a1.WorldPosition = to
	local b = Instance.new("Beam")
	b.Attachment0 = a0; b.Attachment1 = a1; b.Segments = 1; b.FaceCamera = true
	b.Width0 = width; b.Width1 = width * 4; b.LightEmission = 1; b.LightInfluence = 0
	b.Color = ColorSequence.new(color)
	b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
	b.Parent = holder
end

-- Arch across the plateau front edge.
local function buildArch(sf, theme, z, y1)
	local look = { Name = "Arch", Color = theme.ArchColor, Material = theme.ArchMaterial, Transparency = theme.ArchMaterial == Enum.Material.Glass and 0.15 or 0, Parent = sf }
	local glow = { Name = "ArchGlow", Color = theme.Neon, Material = Enum.Material.Neon, CastShadow = false, Parent = sf }
	if theme.Arch == "Ring" then
		local center, n = Vector3.new(midX, y1, z), 16
		local rc, rGlow = W / 2 - 2.5, W / 2 - 5.3
		local chord = 2 * math.sin(math.pi / n / 2)
		for i = 0, n - 1 do
			local a = math.pi * (i + 0.5) / n
			local radial, tangent = Vector3.new(math.cos(a), math.sin(a), 0), Vector3.new(-math.sin(a), math.cos(a), 0)
			with(look, { Size = Vector3.new(rc * chord + 0.8, 5, 4), CFrame = CFrame.fromMatrix(center + radial * rc, tangent, radial) })
			with(glow, { Size = Vector3.new(rGlow * chord + 0.4, 0.7, 4.6), CFrame = CFrame.fromMatrix(center + radial * rGlow, tangent, radial) })
		end
		return
	end
	-- "Frame" (goal posts) or "Log": two posts and a crossbar, neon on the inside
	local top, log = y1 + 48, theme.Arch == "Log"
	local postH = top - y1 + 2
	for _, x in ipairs({ M.PlateauMinX + 2.5, M.PlateauMaxX - 2.5 }) do
		if log then
			with(look, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(postH, 5, 5), CFrame = CFrame.new(x, y1 - 2 + postH / 2, z) * A(0, 0, rad(90)) })
		else
			with(look, { Size = Vector3.new(5, postH, 4), CFrame = CFrame.new(x, y1 - 2 + postH / 2, z) })
		end
		with(glow, { Size = Vector3.new(0.7, top - y1 - 2.5, 4.6), CFrame = CFrame.new(x + (x < midX and 2.7 or -2.7), y1 + (top - y1 - 2.5) / 2, z) })
	end
	if log then
		with(look, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(W, 5, 5), CFrame = CFrame.new(midX, top, z) })
	else
		with(look, { Size = Vector3.new(W, 4, 4), CFrame = CFrame.new(midX, top, z) })
	end
	with(glow, { Size = Vector3.new(W - 10, 0.7, 4.6), CFrame = CFrame.new(midX, top - 2.7, z) })
end

-- Small line on top, big title below, in the theme's font and colours. Also used for the finish and hub signs.
local function bannerFace(panel, face, top, title, theme, pxPerStud)
	local g = Instance.new("SurfaceGui")
	g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pxPerStud or 10 -- text caps at 100px, so fewer px per stud = bigger letters on big panels
	g.LightInfluence = 0; g.Brightness = 1.5; g.Parent = panel
	local function text(name, str, pos, size, strokePx)
		local t = Instance.new("TextLabel")
		t.Name = name; t.BackgroundTransparency = 1; t.Position = pos; t.Size = size
		t.Font = fontOf(theme.Font); t.TextScaled = true; t.Text = str; t.TextColor3 = theme.Title
		local s = Instance.new("UIStroke"); s.Color = theme.TitleStroke; s.Thickness = strokePx; s.Parent = t
		if theme.TitleGradient then
			t.TextColor3 = C(255, 255, 255) -- the gradient tints white text
			local gr = Instance.new("UIGradient"); gr.Rotation = 90
			gr.Color = ColorSequence.new(theme.TitleGradient[1], theme.TitleGradient[2]); gr.Parent = t
		end
		t.Parent = g
	end
	text("Level", top, UDim2.fromScale(0, 0.06), UDim2.fromScale(1, 0.26), 4)
	text("Title", title, UDim2.fromScale(0.03, 0.34), UDim2.fromScale(0.94, 0.6), 7)
end

-- Big panel mounted on the front of the arch's top, above the 26-stud speed gate.
local function buildBanner(sf, k, world, theme, z, y1)
	local panel = deco({ Name = "Banner", Size = Vector3.new(78, 17, 1), CFrame = CFrame.new(midX, y1 + 41, z), Color = C(14, 14, 24),
		Material = Enum.Material.SmoothPlastic, CastShadow = false, Parent = sf })
	local title = (theme.Icon and theme.Icon .. " " or "") .. world.Name:upper()
	bannerFace(panel, Enum.NormalId.Back, "LEVEL " .. k, title, theme) -- faces the ramp you walk up
	bannerFace(panel, Enum.NormalId.Front, "LEVEL " .. k, title, theme)
end

-- Pitch markings: border, halfway line, centre circle. Returns the border box x0, x1, zf, zb.
local function buildLines(sf, world, theme, y1, zF)
	local look = { Name = "FieldLine", Color = theme.Lines, Material = theme.LinesNeon and Enum.Material.Neon or Enum.Material.SmoothPlastic, CastShadow = false, Parent = sf }
	local x0, x1 = M.PlateauMinX + 3, M.PlateauMaxX - 3
	local zf, zb = zF - 3, zF - M.PlateauDepth + 3
	local zm, y = (zf + zb) / 2, y1 + 0.05
	for _, z in ipairs({ zf, zb }) do with(look, { Size = Vector3.new(x1 - x0 + 0.8, 0.1, 0.8), CFrame = CFrame.new(midX, y, z) }) end
	for _, x in ipairs({ x0, x1 }) do with(look, { Size = Vector3.new(0.8, 0.1, zf - zb), CFrame = CFrame.new(x, y, zm) }) end
	-- centre circle: a line-coloured disc under a ground-coloured one; the halfway line sits on top of both
	with(look, { Name = "CentreCircle", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.1, 29.6, 29.6), CFrame = CFrame.new(midX, y, zm) * A(0, 0, rad(90)) })
	deco({ Name = "CentreFill", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.12, 28, 28), CFrame = CFrame.new(midX, y1 + 0.06, zm) * A(0, 0, rad(90)),
		Color = theme.Grass, CastShadow = false, Parent = sf })
	with(look, { Size = Vector3.new(x1 - x0 + 0.8, 0.1, 0.8), CFrame = CFrame.new(midX, y1 + 0.09, zm) })
	return x0, x1, zf, zb
end

local function buildProps(sf, theme, y1, zF, x0, x1, zf, zb)
	if theme.Props == "Flags" then
		for _, c in ipairs({ { x0, zf - 4, -1 }, { x1, zf - 4, -1 }, { x0, zb, 1 }, { x1, zb, 1 } }) do
			deco({ Name = "FlagPole", Size = Vector3.new(0.3, 5, 0.3), CFrame = CFrame.new(c[1], y1 + 2.5, c[2]), Color = C(250, 250, 250), Material = Enum.Material.SmoothPlastic, Parent = sf })
			deco({ Name = "CornerFlag", Size = Vector3.new(0.1, 1.4, 2), CFrame = CFrame.new(c[1], y1 + 4.2, c[2] + c[3]), Color = C(255, 120, 40), Material = Enum.Material.Neon, CastShadow = false, Parent = sf })
		end
	elseif theme.Props == "Lanterns" then
		for i = 0, 4 do
			local z = zF - 12 - i * 14
			deco({ Name = "LanternPost", Size = Vector3.new(0.6, 7, 0.6), CFrame = CFrame.new(x0 - 1, y1 + 3.5, z), Color = C(120, 80, 45), Parent = sf })
			local lamp = deco({ Name = "Lantern", Size = Vector3.one * 1.4, CFrame = CFrame.new(x0 - 1, y1 + 7.6, z), Color = C(255, 200, 110), Material = Enum.Material.Neon, CastShadow = false, Parent = sf })
			local l = Instance.new("PointLight"); l.Range = 16; l.Brightness = 1.2; l.Color = C(255, 190, 110); l.Parent = lamp
		end
	elseif theme.Props == "Cracks" then
		for _ = 1, 8 do
			local x = drng:NextNumber() < 0.5 and drng:NextNumber(x0 + 2, x0 + 20) or drng:NextNumber(x1 - 20, x1 - 2)
			deco({ Name = "LavaCrack", Size = Vector3.new(0.5, 0.06, drng:NextNumber(5, 10)), CFrame = CFrame.new(x, y1 + 0.03, drng:NextNumber(zb + 4, zf - 4)) * A(0, drng:NextNumber(0, math.pi), 0),
				Color = theme.Lines, Material = Enum.Material.Neon, CastShadow = false, Parent = sf })
		end
	elseif theme.Props == "SkyBeams" then
		for _, x in ipairs({ M.PlateauMinX + 2.5, M.PlateauMaxX - 2.5 }) do
			local holder = deco({ Name = "SkyBeam", Size = Vector3.one, CFrame = CFrame.new(x, y1 + 1, zF - 3), Transparency = 1, Parent = sf })
			skyBeam(holder, holder.Position, holder.Position + Vector3.new(x < midX and -45 or 45, 230, -30), theme.Beam, 6)
		end
	end
end

local function buildParticles(sf, theme, y1, zF)
	local d = PARTICLES[theme.Particles]
	if not d then return end
	local box = deco({ Name = "Particles", Size = Vector3.new(W - 10, 1, M.PlateauDepth - 10), CFrame = CFrame.new(midX, y1 + d.Height, zF - M.PlateauDepth / 2),
		Transparency = 1, CastShadow = false, Parent = sf })
	local pe = Instance.new("ParticleEmitter")
	pe.Shape = Enum.ParticleEmitterShape.Box; pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	pe.EmissionDirection = d.Dir; pe.Rate = d.Rate; pe.Lifetime = d.Life; pe.Speed = d.Speed
	pe.SpreadAngle = Vector2.new(30, 30); pe.Acceleration = d.Accel; pe.LightEmission = d.Light; pe.LightInfluence = 0
	pe.Color = ColorSequence.new(d.Colors[1], d.Colors[2])
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, d.Size), NumberSequenceKeypoint.new(1, d.Size * 0.4) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(0.8, 0.2), NumberSequenceKeypoint.new(1, 1) })
	pe.Texture = d.Texture or "rbxasset://textures/particles/sparkles_main.dds"
	pe.Parent = box
end

local function disc(sf, name, pos, diameter, thick, color, material)
	return deco({ Name = name, Shape = Enum.PartType.Cylinder, Size = Vector3.new(thick, diameter, diameter), CFrame = CFrame.new(pos) * A(0, 0, rad(90)),
		Color = color, Material = material, CastShadow = false, Parent = sf })
end

-- Glowing item pad: dark disc with a neon rim in the rarity colour (the rim is a slightly bigger disc underneath).
local function itemPad(sf, pos, diameter, color)
	disc(sf, "ItemPad", pos + Vector3.new(0, 0.1, 0), diameter, 0.2, C(25, 25, 35), Enum.Material.SmoothPlastic)
	return disc(sf, "ItemRing", pos + Vector3.new(0, 0.09, 0), diameter + 1.4, 0.16, color, Enum.Material.Neon)
end

-- Six eggs per plateau (EGG_SPOTS): an egg-shaped ball on a pad ringed in its size colour, with a grab prompt and a label.
local eggsFolder = folder("Eggs")
local EGG_RING = { Small = C(200, 200, 200), Medium = C(80, 200, 255), Large = C(255, 200, 40) }
local function buildEggs(k, world)
	local ef = folder("World" .. k, eggsFolder)
	local y1, zc = k * M.WorldHeight, Util.PlateauCenterZ(k)
	for _, e in ipairs(EGG_SPOTS) do
		local size, def = e[1], Config.EggSizes[e[1]]
		local d = 4.5 * def.Scale
		local luck = ("+%d%%"):format(math.round(def.Luck * 100))
		local pos = Vector3.new(e[2], y1, zc + e[3])
		itemPad(ef, pos, d + 3, EGG_RING[size])
		-- the sphere mesh stretches the egg 1.3x tall; its bottom rests on the pad
		local egg = part({ Name = size .. "Egg", Shape = Enum.PartType.Ball, Size = Vector3.one * d, CFrame = CFrame.new(pos + Vector3.new(0, 0.2 + d * 0.65, 0)),
			Color = world.EggColor, Parent = ef, Tags = { "EggPedestal" }, Attrs = { World = k, Size = size } })
		local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.Sphere; mesh.Scale = Vector3.new(1, 1.3, 1); mesh.Parent = egg
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Grab Egg"; prompt.ObjectText = ("%s %s (%s luck)"):format(size, world.Egg, luck)
		prompt.HoldDuration = 0.3; prompt.MaxActivationDistance = 10; prompt.RequiresLineOfSight = false; prompt.Parent = egg
		billboard(egg, UDim2.fromScale(7, 2.4), Vector3.new(0, d * 0.65 + 2, 0), {
			{ text = (size .. " " .. world.Egg):upper(), h = 0.6, color = world.EggColor },
			{ text = luck .. " LUCK", h = 0.4, color = EGG_RING[size] },
		})
	end
end

-- Display only: one pad per rarity this world's egg can hatch, showing the first brainrot of that rarity,
-- in a column along the plateau's open side (clear of the pedestal, START ROLL pad, stairs and track).
local function buildShowcase(sf, world, y1, zF)
	local slot = 0
	for _, r in ipairs(Config.RarityOrder) do
		local chance = world.Odds[r]
		local def
		for _, b in ipairs(Config.Brainrots) do if b.Rarity == r then def = b; break end end
		local template = chance and def and RS.Brainrots:FindFirstChild(def.Name)
		if not template then continue end
		local pos = Vector3.new(-70, y1, zF - 16 - slot * 16)
		slot += 1
		itemPad(sf, pos, 9, Config.Rarities[r].Color)
		local m = template:Clone()
		for _, p in ipairs(m:GetDescendants()) do
			if p:IsA("BasePart") then p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false end
		end
		m:PivotTo(CFrame.new(pos + Vector3.new(0, 0.3, 0)) * A(0, math.pi / 2, 0)) -- facing the plateau (+X)
		Visuals.Billboard(m, def.Name, { { Util.Money(Config.Rarities[r].Income) .. "/s", C(110, 255, 110) }, { chance .. "% chance", C(235, 235, 235) } }, 150)
		m.Parent = sf
	end
end

-- Finish: a stadium arch over the track (posts just outside the walls) with a checkered bar and a FINISH banner.
local FINISH_LOOK = { Font = "LuckiestGuy", Title = C(255, 220, 80), TitleStroke = C(70, 30, 0), TitleGradient = { C(255, 250, 200), C(255, 160, 30) } }
local function buildFinishArch(finishCF)
	local sf = folder("Finish", stadium)
	local y0, z = finishCF.Position.Y, M.FinishZ
	local half = M.TrackWidth / 2 + 3.5
	local top = y0 + 34
	for _, x in ipairs({ M.TrackX - half, M.TrackX + half }) do
		deco({ Name = "FinishPost", Size = Vector3.new(3, top - y0 + 2, 3), CFrame = CFrame.new(x, (top + y0 - 2) / 2, z), Color = C(245, 245, 250), Material = Enum.Material.SmoothPlastic, Parent = sf })
		deco({ Name = "FinishGlow", Size = Vector3.new(0.6, top - y0 - 3, 3.4), CFrame = CFrame.new(x + (x < M.TrackX and 1.8 or -1.8), y0 + (top - y0 - 3) / 2, z),
			Color = C(255, 200, 40), Material = Enum.Material.Neon, CastShadow = false, Parent = sf })
	end
	local len = half * 2 + 3
	deco({ Name = "FinishBar", Size = Vector3.new(len, 3, 3), CFrame = CFrame.new(M.TrackX, top, z), Color = C(245, 245, 250), Material = Enum.Material.SmoothPlastic, Parent = sf })
	for i = 0, 15 do -- two-row checkerboard on the bar
		deco({ Name = "Checker", Size = Vector3.new(len / 16, 1.5, 3.2), CFrame = CFrame.new(M.TrackX - len / 2 + (i + 0.5) * len / 16, top + (i % 2 == 0 and 0.75 or -0.75), z),
			Color = C(20, 20, 24), Material = Enum.Material.SmoothPlastic, CastShadow = false, Parent = sf })
	end
	local panel = deco({ Name = "FinishBanner", Size = Vector3.new(38, 10, 1), CFrame = CFrame.new(M.TrackX, top - 7.5, z - 2.2), Color = C(14, 14, 24),
		Material = Enum.Material.SmoothPlastic, CastShadow = false, Parent = sf })
	bannerFace(panel, Enum.NormalId.Front, "🏁 🏁 🏁", "FINISH", FINISH_LOOK) -- faces the rolling egg
	bannerFace(panel, Enum.NormalId.Back, "🏁 FINISH 🏁", "HATCH!", FINISH_LOOK) -- faces the hatch camera
end

for k, world in ipairs(Config.Worlds) do
	local theme = Config.Themes[k]
	local sf = folder("World" .. k, stadium)
	local y1, zF = k * M.WorldHeight, zFront(k)
	buildArch(sf, theme, zF - 3, y1) -- just behind the speed gate, clear of the stairs that end at the plateau edge
	buildBanner(sf, k, world, theme, zF + 0.5, y1)
	buildProps(sf, theme, y1, zF, buildLines(sf, world, theme, y1, zF))
	buildParticles(sf, theme, y1, zF)
	buildEggs(k, world)
	buildShowcase(sf, world, y1, zF)
end

-- wall between the mountain and the track so players can't wander onto it
local tLen = math.sqrt((M.FootZ - Util.TopZ) ^ 2 + Util.TopY ^ 2)
local tMidZ = (M.FootZ + Util.TopZ) / 2
local hw = M.TrackWidth / 2

---------------------------------------------------------------- TRACK
local stone = C(235, 205, 150) -- sandy cartoon track
part({ Name = "Floor", Size = Vector3.new(M.TrackWidth + 6, 2, tLen), CFrame = Util.TrackFrame(M.TrackX, tMidZ) * CFrame.new(0, -1, 0),
	Color = stone, Parent = track, Tags = { "TrackFloor" } })
part({ Name = "WallLeft", Size = Vector3.new(2, 34, tLen), CFrame = Util.TrackFrame(M.TrackX - hw - 1, tMidZ) * CFrame.new(0, 17, 0),
	Color = C(150, 125, 105), Parent = track, Tags = { "TrackWall" } })
part({ Name = "WallRight", Size = Vector3.new(2, 12, tLen), CFrame = Util.TrackFrame(M.TrackX + hw + 1, tMidZ) * CFrame.new(0, 6, 0),
	Color = C(150, 125, 105), Parent = track, Tags = { "TrackWall" } })
part({ Name = "TopCap", Size = Vector3.new(M.TrackWidth, 14, 2), CFrame = Util.TrackFrame(M.TrackX, Util.TopZ + 1) * CFrame.new(0, 7, 0),
	Color = C(150, 125, 105), Parent = track, Tags = { "TrackWall" } })
-- glowing rails on the wall tops
for _, x in ipairs({ -hw - 1, hw + 1 }) do
	local h = x < 0 and 34 or 12
	part({ Name = "Rail", Size = Vector3.new(2.2, 0.6, tLen), CFrame = Util.TrackFrame(M.TrackX + x, tMidZ) * CFrame.new(0, h, 0),
		Color = C(255, 200, 60), Material = Enum.Material.Neon, CanCollide = false, Parent = track })
end
-- run-out at the bottom
local runLen = M.RunoutEndZ - M.FootZ
part({ Name = "Runout", Size = Vector3.new(M.TrackWidth + 6, 2, runLen), CFrame = CFrame.new(M.TrackX, -1, (M.FootZ + M.RunoutEndZ) / 2),
	Color = stone, Parent = track, Tags = { "TrackFloor" } })
for _, x in ipairs({ -hw - 1, hw + 1 }) do
	part({ Name = "RunoutWall", Size = Vector3.new(2, 10, runLen), CFrame = CFrame.new(M.TrackX + x, 5, (M.FootZ + M.RunoutEndZ) / 2),
		Color = C(150, 125, 105), Parent = track, Tags = { "TrackWall" } })
end
part({ Name = "RunoutEnd", Size = Vector3.new(M.TrackWidth, 10, 4), CFrame = CFrame.new(M.TrackX, 5, M.RunoutEndZ + 2),
	Color = C(255, 230, 120), Material = Enum.Material.SmoothPlastic, Parent = track })
-- finish line; the arch over it is stadium dressing (buildFinishArch)
local finishCF = Util.TrackFrame(M.TrackX, M.FinishZ)
local fl = part({ Name = "FinishLine", Size = Vector3.new(M.TrackWidth, 0.2, 3), CFrame = finishCF * CFrame.new(0, 0.1, 0),
	Color = C(255, 255, 255), Material = Enum.Material.Neon, CanCollide = false, Parent = track })
buildFinishArch(finishCF)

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
-- cartoon rocks and trees; layout randomness stays on rng (obstacle layout), colours only vary between greys
local ROCK = { C(150, 145, 140), C(132, 128, 126), C(165, 155, 145) }
local function rockColor() return ROCK[rng:NextInteger(1, #ROCK)] end
local function stone(name, size, cf)
	return part({ Name = name, Shape = Enum.PartType.Ball, Size = Vector3.one * size, CFrame = cf, Color = rockColor(), Material = Enum.Material.SmoothPlastic, Parent = obstacles })
end
function builders.Rock(z)
	local s = rng:NextNumber(5, 8)
	local p = stone("Rock", s, Util.TrackFrame(M.TrackX + rng:NextNumber(-hw + 5, hw - 5), z) * CFrame.new(0, s * 0.35, 0))
	obstacleTags(p, "Rock")
end
function builders.Log(z)
	local len = M.TrackWidth * 0.55
	local side = rng:NextNumber() < 0.5 and -1 or 1
	local p = part({ Name = "Log", Shape = Enum.PartType.Cylinder, Size = Vector3.new(len, 3.2, 3.2), CFrame = Util.TrackFrame(M.TrackX + side * (hw - len / 2), z) * CFrame.new(0, 1.6, 0),
		Color = C(150, 95, 55), Material = Enum.Material.SmoothPlastic, Parent = obstacles })
	obstacleTags(p, "Log")
end
-- only the trunk is an obstacle; the canopy is decoration (no collide/touch/query) tinted like the world's grass
function builders.Tree(z, k)
	local base = Util.TrackFrame(M.TrackX + rng:NextNumber(-hw + 4, hw - 4), z).Position
	local trunk = part({ Name = "TreeTrunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(10, 3, 3), CFrame = CFrame.new(base + Vector3.new(0, 5, 0)) * A(0, 0, rad(90)),
		Color = C(130, 85, 50), Material = Enum.Material.SmoothPlastic, Parent = obstacles })
	obstacleTags(trunk, "Tree")
	local leaf = Config.Themes[k].Grass:Lerp(C(0, 0, 0), 0.15)
	for i, off in ipairs({ Vector3.new(0, 11.5, 0), Vector3.new(2.4, 9.8, 1), Vector3.new(-2.2, 10, -1.2) }) do
		local ball = part({ Name = "TreeCanopy", Shape = Enum.PartType.Ball, Size = Vector3.one * (i == 1 and 7.5 or 5.5), CFrame = CFrame.new(base + off),
			Color = leaf, Material = Enum.Material.SmoothPlastic, CanCollide = false, CastShadow = false, Parent = obstacles })
		ball.CanTouch = false; ball.CanQuery = false
	end
end
-- a line of round rocks with one gap; skipping every rock within 11 studs of the gap centre leaves >= 16 studs clear
local rowId = 0
function builders.RockRow(z)
	rowId += 1
	local gapCenter = rng:NextNumber(-hw + 9, hw - 9)
	for x = -hw + 2.5, hw - 2.5, 5 do
		if math.abs(x - gapCenter) < 11 then continue end
		local s = rng:NextNumber(4.5, 5.5)
		local p = stone("RowRock", s, Util.TrackFrame(M.TrackX + x, z) * CFrame.new(0, s * 0.35, 0))
		obstacleTags(p, "RockRow")
		p:SetAttribute("Row", rowId)
	end
end
function builders.RollingBoulder(z)
	local cf = Util.TrackFrame(M.TrackX, z) * CFrame.new(0, 4.5, 0)
	local p = stone("Boulder", 9, cf)
	p:SetAttribute("BaseCF", cf); p:SetAttribute("Range", hw - 5); p:SetAttribute("Freq", rng:NextNumber(0.8, 1.4)); p:SetAttribute("Phase", rng:NextNumber(0, 6.28))
	CS:AddTag(p, "Slider")
	obstacleTags(p, "RollingBoulder", true)
end

local count = {}
for k, world in ipairs(Config.Worlds) do
	local z = Util.PlateauCenterZ(k) + 30
	local stop = Util.PlateauCenterZ(k - 1) - 12
	count[k] = 0
	while z < stop do
		local kind = world.Obstacles[rng:NextInteger(1, #world.Obstacles)]
		builders[kind](z, k)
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
local shop = part({ Name = "ShopCounter", Size = Vector3.new(14, 4, 5), CFrame = CFrame.new(80, 2, 80), Color = C(200, 130, 75), Parent = hub, Tags = { "ShopStand" } })
part({ Name = "ShopRoof", Size = Vector3.new(16, 1, 9), CFrame = CFrame.new(80, 11, 82), Color = C(240, 85, 85), Parent = hub })
for _, x in ipairs({ 73, 87 }) do
	part({ Name = "ShopPost", Size = Vector3.new(1, 10, 1), CFrame = CFrame.new(x, 5.5, 85), Color = C(200, 130, 75), Parent = hub })
end
local shopSign = part({ Name = "ShopSign", Size = Vector3.new(14, 3, 0.5), CFrame = CFrame.new(80, 13, 78), Color = C(14, 14, 24), Parent = hub })
local SHOP_LOOK = { Font = "FredokaOne", Title = C(255, 220, 90), TitleStroke = C(70, 35, 0) }
bannerFace(shopSign, Enum.NormalId.Front, "🏃 TRAIN YOUR SPEED", "TREADMILL SHOP", SHOP_LOOK, 20)
bannerFace(shopSign, Enum.NormalId.Back, "🏃 TRAIN YOUR SPEED", "TREADMILL SHOP", SHOP_LOOK, 20)
deco({ Name = "RoofGlow", Size = Vector3.new(16.2, 0.4, 0.4), CFrame = CFrame.new(80, 10.6, 77.4), Color = C(255, 200, 40), Material = Enum.Material.Neon, CastShadow = false, Parent = folder("Hub", stadium) })
local sp = Instance.new("ProximityPrompt"); sp.ActionText = "Open Shop"; sp.ObjectText = "Treadmills & Slots"; sp.MaxActivationDistance = 12; sp.RequiresLineOfSight = false; sp.Parent = shop

-- mutation machine
local mm = Instance.new("Model"); mm.Name = "MutationMachine"; mm.Parent = hub
part({ Name = "MachineBase", Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 16, 16), CFrame = CFrame.new(-80, 1.5, 80) * A(0, 0, rad(90)), Color = C(90, 90, 130), Parent = mm })
part({ Name = "Dome", Shape = Enum.PartType.Ball, Size = Vector3.one * 12, CFrame = CFrame.new(-80, 8, 80), Color = C(180, 220, 255), Material = Enum.Material.Glass, Transparency = 0.6, CanCollide = false, Parent = mm })
local core = part({ Name = "Core", Shape = Enum.PartType.Ball, Size = Vector3.one * 3.5, CFrame = CFrame.new(-80, 8, 80), Color = C(200, 100, 255), Material = Enum.Material.Neon, CanCollide = false, Parent = mm, Tags = { "MachineCore" } })
for i = 1, 2 do
	part({ Name = "Ring" .. i, Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 9, 9), CFrame = CFrame.new(-80, 8, 80) * A(0, 0, rad(i == 1 and 90 or 0)),
		Color = i == 1 and C(255, 200, 60) or C(80, 220, 255), Material = Enum.Material.Neon, Transparency = 0.3, CanCollide = false, Parent = mm, Tags = { "MachineRing" },
		Attrs = { BaseCF = CFrame.new(-80, 8, 80) * A(0, 0, rad(i == 1 and 90 or 0)) } })
end
local mmBody = part({ Name = "Body", Size = Vector3.new(16, 3, 4), CFrame = CFrame.new(-80, 4.5, 72), Color = C(100, 100, 140), Parent = mm, Tags = { "MutationMachine" } })
local mmSign = part({ Name = "Sign", Size = Vector3.new(18, 3.5, 0.5), CFrame = CFrame.new(-80, 16, 80), Color = C(14, 14, 24), Parent = mm })
local MACHINE_LOOK = { Font = "FredokaOne", Title = C(225, 160, 255), TitleStroke = C(45, 0, 80) }
bannerFace(mmSign, Enum.NormalId.Front, "🧬 SPIN TO MUTATE", "MUTATION MACHINE", MACHINE_LOOK, 20)
bannerFace(mmSign, Enum.NormalId.Back, "🧬 SPIN TO MUTATE", "MUTATION MACHINE", MACHINE_LOOK, 20)
local mp = Instance.new("ProximityPrompt"); mp.ActionText = "Use Machine"; mp.ObjectText = "Mutation Machine"; mp.MaxActivationDistance = 14; mp.RequiresLineOfSight = false; mp.Parent = mmBody
local glowL = Instance.new("PointLight"); glowL.Color = C(200, 100, 255); glowL.Range = 20; glowL.Brightness = 3; glowL.Parent = core

-- mountain signpost
local mtn = part({ Name = "MountainSign", Size = Vector3.new(16, 4, 0.5), CFrame = CFrame.new(-25, 8, -70), Color = C(14, 14, 24), Material = Enum.Material.SmoothPlastic, Parent = hub })
bannerFace(mtn, Enum.NormalId.Back, "⛰️ LEVELS 1–5", "RUN UP THE MOUNTAIN ⬆", Config.Themes[1], 20)
bannerFace(mtn, Enum.NormalId.Front, "⛰️", "MOUNTAIN", Config.Themes[1], 20)
part({ Name = "MountainSignPost", Size = Vector3.new(1, 6, 1), CFrame = CFrame.new(-25, 3, -70), Color = C(120, 80, 45), Parent = hub })

---------------------------------------------------------------- WALL & GROUND
-- One cliff wall around hub, plots, mountain and track. Inside gets its own grass ground; outside is void.
local WALL_LOOP = { Vector2.new(-310, 196), Vector2.new(310, 196), Vector2.new(310, -70), Vector2.new(95, -70),
	Vector2.new(95, -1505), Vector2.new(-105, -1505), Vector2.new(-105, -70), Vector2.new(-310, -70) }
local CLIFF = { C(150, 120, 95), C(130, 105, 85), C(165, 135, 105), C(120, 100, 90) }
local wall, ground = folder("Wall"), folder("Ground")
-- 70 around the hub; along the mountain 70 above the track, which keeps it >= 40 above any walkable surface beside it
local function wallHeight(z) return z > -70 and 70 or math.max(70, Util.TrackY(z) + 70) end
local function cliffColumn(pos, along)
	local H, y, top = wallHeight(pos.Y), 0, 0
	repeat
		local h = drng:NextNumber(70, 80)
		local cf = CFrame.fromMatrix(Vector3.new(pos.X, y + h / 2, pos.Y), Vector3.new(along.X, 0, along.Y), Vector3.yAxis)
			* A(rad(drng:NextNumber(-8, 8)), rad(drng:NextNumber(-8, 8)), rad(drng:NextNumber(-8, 8)))
		part({ Name = "Cliff", Size = Vector3.new(drng:NextNumber(26, 34), h, drng:NextNumber(18, 26)), CFrame = cf,
			Color = CLIFF[drng:NextInteger(1, #CLIFF)], Parent = wall, Tags = { "MapWall" } })
		top = y + h
		y += h * 0.92 -- stacked chunks overlap, so the face has no cracks
	until top >= H
	deco({ Name = "CliffTuft", Shape = Enum.PartType.Ball, Size = Vector3.one * drng:NextNumber(14, 20), CFrame = CFrame.new(pos.X, top, pos.Y),
		Color = C(110, 210, 80), CastShadow = false, Parent = wall })
end
-- columns every 24 studs; chunks are >= 26 wide, so neighbours always overlap
for i, a in ipairs(WALL_LOOP) do
	local b = WALL_LOOP[i % #WALL_LOOP + 1]
	local steps = math.ceil((b - a).Magnitude / 24)
	for s = 0, steps - 1 do cliffColumn(a:Lerp(b, s / steps), (b - a).Unit) end
end
for _, g in ipairs({ { Vector3.new(620, 2, 266), Vector3.new(0, -1.05, 63) }, { Vector3.new(200, 2, 1435), Vector3.new(-5, -1.05, -787.5) } }) do
	part({ Name = "Ground", Size = g[1], CFrame = CFrame.new(g[2]), Color = C(110, 210, 80), Parent = ground })
end

---------------------------------------------------------------- PLOTS
-- Each plot: a ground floor with 10 spots, treadmills and a spawn, plus floors 2 and 3 (10 spots each) above the
-- back half. Upper floors are built hidden; Plots.Refresh shows the ones the owner bought (ShownTransparency).
-- A ramp on the right strip climbs to a landing beside each floor: ramp 2 from the ground, ramp 3 from landing 2.
local plots = Instance.new("Folder"); plots.Name = "Plots"; plots.Parent = workspace
local plotColors = { C(255, 220, 220), C(220, 240, 255), C(220, 255, 225), C(255, 245, 210), C(240, 225, 255), C(255, 230, 245), C(225, 255, 250), C(245, 245, 230) }
local PW, PD, PZ0 = 60, 70, 100
local FLOOR_Y = { 16, 32 } -- platform centres of floors 2 and 3 (tops at +0.5)
local SLOT_Y = { 1.1, 16.6, 32.6 }
local wedgeUpPlusZ = wedgeHighAtPlusZ and CFrame.identity or A(0, math.pi, 0) -- plot ramps climb toward +Z
local brown, white = C(120, 85, 60), C(250, 250, 250)
local function floorPart(props)
	local p = part(props)
	p:SetAttribute("ShownTransparency", p.Transparency)
	p.Transparency = 1; p.CanCollide = false; p.CanQuery = false
	return p
end
for i = 1, 8 do
	local cx = (i - 4.5) * 72
	local plot = Instance.new("Model"); plot.Name = "Plot" .. i
	local floor = part({ Name = "Floor", Size = Vector3.new(PW, 1, PD), CFrame = CFrame.new(cx, 0.5, PZ0 + PD / 2), Color = plotColors[i], Parent = plot })
	for _, t in ipairs({ { Vector3.new(PW, 1.6, 1), Vector3.new(0, 0.8, -PD / 2) }, { Vector3.new(PW, 1.6, 1), Vector3.new(0, 0.8, PD / 2) },
		{ Vector3.new(1, 1.6, PD), Vector3.new(-PW / 2, 0.8, 0) }, { Vector3.new(1, 1.6, PD), Vector3.new(PW / 2, 0.8, 0) } }) do
		part({ Name = "Trim", Size = t[1], CFrame = floor.CFrame * CFrame.new(t[2]), Color = brown, Parent = plot })
	end
	local sign = part({ Name = "Sign", Size = Vector3.new(24, 5, 0.6), CFrame = CFrame.new(cx, 9, PZ0 - 1), Color = C(50, 35, 25), Parent = plot })
	surfaceText(sign, Enum.NormalId.Front, "Empty Base", C(255, 255, 255))
	part({ Name = "SignPost", Size = Vector3.new(1, 7, 1), CFrame = CFrame.new(cx, 3.5, PZ0 - 1), Color = C(50, 35, 25), Parent = plot })
	local up = part({ Name = "UpgradeSign", Size = Vector3.new(12, 4, 0.5), CFrame = CFrame.new(cx + 22, 6, PZ0 - 1), Color = C(40, 120, 60), Parent = plot, Tags = { "PlotUpgrade" } })
	surfaceText(up, Enum.NormalId.Front, "UPGRADE PLOT", C(255, 255, 255))
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Upgrade Plot"; prompt.ObjectText = "UPGRADE PLOT"; prompt.HoldDuration = 0.3
	prompt.MaxActivationDistance = 10; prompt.RequiresLineOfSight = false; prompt.Parent = up
	part({ Name = "UpgradePost", Size = Vector3.new(0.8, 4, 0.8), CFrame = CFrame.new(cx + 22, 2, PZ0 - 1), Color = C(50, 35, 25), Parent = plot })

	local slots = Instance.new("Folder"); slots.Name = "Slots"; slots.Parent = plot
	for n = 1, Config.Slots.Max do
		local f = math.ceil(n / Config.Floors.SlotsPerFloor)
		local j = (n - 1) % Config.Floors.SlotsPerFloor
		part({ Name = tostring(n), Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 9, 9),
			CFrame = CFrame.new(cx - 25.5 + (j % 5) * 11, SLOT_Y[f], PZ0 + 50 + math.floor(j / 5) * 11) * A(0, 0, rad(90)),
			Color = C(255, 255, 255), Transparency = f == 1 and 0.6 or 1, CanCollide = false, Parent = slots, Attrs = { Floor = f } }) -- upper spots hidden until bought
	end
	local spots = Instance.new("Folder"); spots.Name = "TreadmillSpots"; spots.Parent = plot
	for t = 1, #Config.Treadmills do
		local col, row = (t - 1) % 3, math.floor((t - 1) / 3)
		part({ Name = tostring(t), Size = Vector3.new(8, 0.2, 14), CFrame = CFrame.new(cx - 18 + col * 18, 1.1, PZ0 + 18 + row * 16),
			Color = C(200, 200, 200), Transparency = 0.7, CanCollide = false, Parent = spots })
	end
	local home = part({ Class = "SpawnLocation", Name = "Spawn", Size = Vector3.new(8, 1, 8), CFrame = CFrame.new(cx, 1.1, PZ0 + 5),
		Neutral = true, Enabled = true, Transparency = 0.5, Color = C(255, 255, 255), CanCollide = false, Duration = 0, Parent = plot })
	home.TopSurface = Enum.SurfaceType.Smooth
	for _, d in ipairs(home:GetChildren()) do if d:IsA("Decal") then d:Destroy() end end

	local floors = Instance.new("Folder"); floors.Name = "Floors"; floors.Parent = plot
	local deck = plotColors[i]:Lerp(C(0, 0, 0), 0.1)
	for f = 2, Config.Floors.Max do
		local fl = Instance.new("Folder"); fl.Name = "Floor" .. f; fl.Parent = floors
		local y = FLOOR_Y[f - 1]
		local below = f == 2 and 1 or FLOOR_Y[f - 2] + 0.5 -- top of the level underneath
		floorPart({ Name = "Platform", Size = Vector3.new(53, 1, 26), CFrame = CFrame.new(cx - 3.5, y, PZ0 + 55), Color = deck, Parent = fl })
		for _, c in ipairs({ { -29.5, 42.5 }, { 22.5, 42.5 }, { -29.5, 67.5 }, { 22.5, 67.5 } }) do
			local h = y - 0.5 - below
			floorPart({ Name = "Post", Size = Vector3.new(1, h, 1), CFrame = CFrame.new(cx + c[1], below + h / 2, PZ0 + c[2]), Color = brown, Parent = fl })
		end
		local ry = y + 1.5
		floorPart({ Name = "Railing", Size = Vector3.new(53, 2, 0.5), CFrame = CFrame.new(cx - 3.5, ry, PZ0 + 67.75), Color = white, Parent = fl })
		floorPart({ Name = "Railing", Size = Vector3.new(0.5, 2, 26), CFrame = CFrame.new(cx - 29.75, ry, PZ0 + 55), Color = white, Parent = fl })
		floorPart({ Name = "Railing", Size = Vector3.new(45, 2, 0.5), CFrame = CFrame.new(cx - 7.5, ry, PZ0 + 42.25), Color = white, Parent = fl })
		-- ramp 2 runs Z +18..+42 from the ground; ramp 3 runs Z +44..+62 starting on landing 2; each ends at its landing
		local z0, z1 = f == 2 and 18 or 44, f == 2 and 42 or 62
		local rise = y + 0.5 - below
		floorPart({ Class = "WedgePart", Name = "Ramp", Size = Vector3.new(6, rise, z1 - z0), CFrame = CFrame.new(cx + 26.5, below + rise / 2, PZ0 + (z0 + z1) / 2) * wedgeUpPlusZ,
			Color = deck, Parent = fl })
		floorPart({ Name = "Landing", Size = Vector3.new(6, 1, 6), CFrame = CFrame.new(cx + 26.5, y, PZ0 + z1 + 3), Color = deck, Parent = fl })
	end
	Instance.new("Folder", plot).Name = "Brainrots"
	Instance.new("Folder", plot).Name = "Treadmills"
	plot.PrimaryPart = floor
	plot.Parent = plots
end

tmp:Destroy()
local parts = 0
for _, d in ipairs(map:GetDescendants()) do if d:IsA("BasePart") then parts += 1 end end
local dressed = {}
for k = 1, NW do
	dressed[k] = 0
	for _, d in ipairs(stadium["World" .. k]:GetDescendants()) do if d:IsA("BasePart") then dressed[k] += 1 end end
end
return ("map parts=%d stadium parts/world=%s wedgeHighAtPlusZ=%s obstacles/world=%s topY=%.0f topZ=%.0f"):format(parts, table.concat(dressed, ","), tostring(wedgeHighAtPlusZ), table.concat(count, ","), Util.TopY, Util.TopZ)
