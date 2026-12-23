-- Edit-mode build: the path (walk up it, roll down it), level dressing, obstacles, eggs, hub, running arena, plots, wall.
-- Safe to re-run (rebuilds Map + Plots).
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
local drng = Random.new(11) -- decoration only: obstacles are laid out from rng, so never draw from rng here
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
local path, track, hub = folder("Path"), folder("Track"), folder("Hub")
local obstacles = folder("Obstacles", track)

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

-- Blender props (ReplicatedStorage.Models.Props, made by build/models.luau): visual only, pivot at the bottom centre.
-- Gameplay keeps its own collider parts; when a prop exists the collider turns invisible and the prop shows instead.
local propModels = RS:FindFirstChild("Models") and RS.Models:FindFirstChild("Props")
local function prop(name) return propModels and propModels:FindFirstChild(name) end
local function placeProp(template, cf, s, parent, colours)
	local m = template:Clone()
	if s and s ~= 1 then m:ScaleTo(m:GetScale() * s) end
	m:PivotTo(cf)
	for region, colour in pairs(colours or {}) do
		local p = m:FindFirstChild(region)
		if p then p.Color = colour end
	end
	m.Parent = parent
	return m
end

-- which way does a WedgePart's high side face? measure instead of guessing
local probe = part({ Class = "WedgePart", Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(0, 5000, 0), Parent = workspace })
local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include; params.FilterDescendantsInstances = { probe }
local hitBack = workspace:Raycast(Vector3.new(0, 5010, 1.5), Vector3.new(0, -20, 0), params)
local hitFront = workspace:Raycast(Vector3.new(0, 5010, -1.5), Vector3.new(0, -20, 0), params)
local wedgeHighAtPlusZ = hitBack.Position.Y > hitFront.Position.Y
probe:Destroy()
local wedgeRot = wedgeHighAtPlusZ and A(0, math.pi, 0) or CFrame.identity -- high side toward -Z (uphill / plot front)

---------------------------------------------------------------- PATH
-- One straight path from the hub up to the summit: players walk up it and their eggs roll down it.
-- Five zones of M.ZoneLength, one per world, in that world's grass with soil underneath. Speed gates sit on the
-- zone borders; they never collide on the server (eggs roll through) and Movement.client closes them for
-- players who lack the speed.
local hw = M.TrackWidth / 2
local CANYON_W = M.WallLoop[4].X - M.WallLoop[7].X -- the canyon between its cliffs' lines (the ground runs under them)
local zoneLen = M.ZoneLength / math.cos(Util.TrackAngle) -- length along the slope
local function zoneStart(k) return M.FootZ - (k - 1) * M.ZoneLength end -- downhill edge of zone k
for k, world in ipairs(Config.Worlds) do
	local theme = Config.Themes[k]
	local zf = folder("World" .. k, path)
	local z0, zc = zoneStart(k), Util.ZoneCenterZ(k)
	local y0 = Util.TrackY(z0)
	-- soil under the ground, so the mountain rises out of the canyon instead of floating
	if y0 > 0 then
		part({ Name = "Base", Size = Vector3.new(CANYON_W, y0, M.ZoneLength), CFrame = CFrame.new(M.TrackX, y0 / 2, zc), Color = theme.Soil, Parent = zf })
	end
	part({ Class = "WedgePart", Name = "Fill", Size = Vector3.new(CANYON_W, M.WorldHeight - 2.2, M.ZoneLength),
		CFrame = CFrame.new(M.TrackX, y0 + (M.WorldHeight - 2.2) / 2, zc) * wedgeRot, Color = theme.Soil, Parent = zf })
	if k > 1 then
		-- the whole canyon wide, under the cliffs, so nobody slips past at the side
		part({ Name = "Gate", Size = Vector3.new(CANYON_W, 26, 1.5), CFrame = CFrame.new(M.TrackX, Util.TrackY(z0) + 13, z0),
			Color = C(255, 80, 80), Material = Enum.Material.ForceField, Transparency = 0.2, CanCollide = false, Parent = zf,
			Tags = { "Gate" }, Attrs = { MinSpeed = world.MinSpeed, World = k } })
	end
end
-- the ground: one floor up the whole canyon, cliff to cliff, in strips, each in one piece and one colour: its area's
-- own, except within BLEND studs of a border, where the strips fade smoothly from one area's colour to the next
local BLEND, STRIP = 40, 10
local stripLen = STRIP / math.cos(Util.TrackAngle) + 0.05
for zc = M.FootZ - STRIP / 2, Util.TopZ + STRIP / 2, -STRIP do
	local k = math.clamp(math.floor((M.FootZ - zc) / M.ZoneLength) + 1, 1, NW)
	local colour = Config.Themes[k].Grass
	local dDown, dUp = zoneStart(k) - zc, zc - zoneStart(k + 1)
	if k > 1 and dDown < BLEND then colour = colour:Lerp(Config.Themes[k - 1].Grass, 0.5 * (1 - dDown / BLEND))
	elseif k < NW and dUp < BLEND then colour = colour:Lerp(Config.Themes[k + 1].Grass, 0.5 * (1 - dUp / BLEND)) end
	part({ Name = "Floor", Size = Vector3.new(CANYON_W, 2, stripLen), CFrame = Util.TrackFrame(M.TrackX, zc) * CFrame.new(0, -1, 0),
		Color = colour, Parent = path:FindFirstChild("World" .. k), Tags = { "TrackFloor" }, Attrs = { World = k } })
end
part({ Name = "TopCap", Size = Vector3.new(CANYON_W, 14, 2), CFrame = Util.TrackFrame(M.TrackX, Util.TopZ + 1) * CFrame.new(0, 7, 0),
	Color = Config.Themes[NW].Soil, Parent = path, Tags = { "TrackWall" } })

---------------------------------------------------------------- LEVEL DRESSING (visual only)
-- Each zone gets its LEVEL sign hung across the canyon, an egg-odds board, props, decorations and particles.
-- Every part here has CanCollide, CanTouch and CanQuery off, so walking and egg physics never notice it.
local stadium = folder("Stadium")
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
-- What moves on each client (Life.client.lua, with Util.Motion and Util.Glow; see LIFE below): a "Lively" thing carries
-- its Motion, Amp, Period and Phase (and a Pivot or Reach where it needs one) and a model of them streams in whole; a
-- "Glow" part carries its Period, Phase and how far it dims (Depth). Its own random stream, so nothing else moves.
local lrng = Random.new(29)
local function lively(x, motion, amp, period, attrs, r)
	r = r or lrng
	CS:AddTag(x, "Lively")
	x:SetAttribute("Motion", motion); x:SetAttribute("Amp", amp)
	x:SetAttribute("Period", period * r:NextNumber(0.85, 1.15)); x:SetAttribute("Phase", r:NextNumber(0, period))
	for key, v in pairs(attrs or {}) do x:SetAttribute(key, v) end
	if x:IsA("Model") then x.ModelStreamingMode = Enum.ModelStreamingMode.Atomic end
	return x
end
local function glow(p, period, depth, r)
	r = r or lrng
	CS:AddTag(p, "Glow")
	p:SetAttribute("Period", period * r:NextNumber(0.8, 1.2)); p:SetAttribute("Phase", r:NextNumber(0, period)); p:SetAttribute("Depth", depth)
end
-- The Plaza way's shared pieces (docs/superpowers/specs/2026-10-29-map-plaza-design.md): its palette, discs, signs and
-- sticks, used by the hub and by every area built the Plaza way (PLAZA AREAS). One table, because this chunk is close
-- to Luau's 200-local limit: the hub block borrows these as its own locals, and new builders live in it as fields.
local Plaza = {}
do
	local PZ = { pave = C(207, 192, 162), kerb = C(177, 157, 124), stone = C(221, 209, 187), stoneDk = C(188, 172, 144),
		wood = C(201, 143, 85), woodLt = C(220, 174, 120), woodDk = C(125, 80, 48), white = C(250, 247, 238), red = C(217, 71, 60),
		redDk = C(182, 58, 49), leaf = C(90, 165, 79), leaf2 = C(114, 185, 96), leaf3 = C(74, 146, 70), iron = C(74, 67, 60),
		brass = C(201, 162, 90), belt = C(60, 61, 66), glow = C(255, 239, 196), soil = C(107, 79, 55) }
	-- a flat round slab with its top at `top`: a cylinder part turned up, so Size = (height, diameter, diameter)
	local function disc(make, props, r, h, x, top, z)
		props.Shape = Enum.PartType.Cylinder; props.Size = Vector3.new(h, r * 2, r * 2)
		props.CFrame = CFrame.new(x, top - h / 2, z) * A(0, 0, rad(90))
		return make(props)
	end
	-- a Plaza sign: a timber-coloured board whose sides carry a cream panel with a fine rule and walnut letters.
	-- sides = { { face = NormalId, lines = { { text, size (share of the panel height), y (centre 0..1), "body"?, colour? } },
	-- dash = y of a short red dash or nil } }
	local INK, SUB = C(59, 42, 29), C(110, 90, 68)
	local function plazaFaces(b, sides)
		for _, side in ipairs(sides) do
			local g = Instance.new("SurfaceGui")
			g.Face = side.face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 40; g.LightInfluence = 0; g.Parent = b
			local panel = Instance.new("Frame")
			panel.AnchorPoint = Vector2.new(0.5, 0.5); panel.Position = UDim2.fromScale(0.5, 0.5); panel.Size = UDim2.new(1, -24, 1, -24)
			panel.BackgroundColor3 = C(247, 240, 225); panel.BorderSizePixel = 0; panel.Parent = g
			Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
			local rule = Instance.new("UIStroke"); rule.Color = C(201, 174, 132); rule.Thickness = 3; rule.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; rule.Parent = panel
			for _, l in ipairs(side.lines) do
				local t = Instance.new("TextLabel")
				t.Name = "Label"; t.BackgroundTransparency = 1; t.TextScaled = true; t.Text = l[1]
				t.Font = l[4] == "body" and Enum.Font.FredokaOne or Enum.Font.LuckiestGuy; t.TextColor3 = l[5] or INK
				t.AnchorPoint = Vector2.new(0.5, 0.5); t.Position = UDim2.fromScale(0.5, l[3]); t.Size = UDim2.fromScale(0.9, l[2]); t.Parent = panel
			end
			if side.dash then
				local d = Instance.new("Frame")
				d.BackgroundColor3 = PZ.red; d.BorderSizePixel = 0; d.AnchorPoint = Vector2.new(0.5, 0.5)
				d.Position = UDim2.fromScale(0.5, side.dash); d.Size = UDim2.fromScale(0.12, 0.035); d.Parent = panel
				Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
			end
		end
		return b
	end
	-- a straight stick from a to b (a block whose Z runs along it)
	local function stick(make, props, a, b, thick)
		props.Size = Vector3.new(thick, thick, (b - a).Magnitude); props.CFrame = CFrame.lookAt((a + b) / 2, b)
		return make(props)
	end
	Plaza.PZ, Plaza.disc, Plaza.INK, Plaza.SUB = PZ, disc, INK, SUB
	Plaza.plazaFaces, Plaza.stick = plazaFaces, stick
	-- a Plaza sign in the areas: a board made with deco (nothing collides with it, touches it or rays it), its sides
	-- drawn by plazaFaces; give it its Color (the area's pal.wood). The hub's plazaBoard builds with part and stays there.
	function Plaza.board(props, sides) return plazaFaces(deco(props), sides) end
	-- an area's own random stream for one purpose, so no area's look ever moves another's: 1 dressing (signs, gate, edges,
	-- wall tops, sky, fallers), 2 life (Period and Phase of every lively/glow), 3 obstacle looks and their footing, 4 walls
	function Plaza.rng(k, purpose) return Random.new(1000 + 100 * k + purpose) end
	Plaza.build = {}
end
-- a looping sound heard within `reach` studs of part p (Config.Sounds[name]); Music.client.lua silences the "WorldSound"
-- ones when Sound Effects is off in Settings, and restores their Volume attribute. Built at Volume 0 so Studio's edit
-- mode stays quiet (the owner asked); in game the client sets the real volume from the attribute.
local function loopSound(p, name, volume, reach)
	local s = Instance.new("Sound")
	s.Name = name; s.SoundId = Config.Sounds[name]; s.Looped = true; s.Playing = true; s.Volume = 0
	s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = reach / 8; s.RollOffMaxDistance = reach
	s:SetAttribute("Volume", volume); CS:AddTag(s, "WorldSound"); s.Parent = p
	return s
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

-- where the sky beams rise, just inside the canyon walls
local beamHalf = hw + 3.5

-- Small line on top, big title below, in the theme's font and colours.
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

-- LEVEL sign hung high over the path from a beam across the canyon, its ends set into the cliffs, all in the area's
-- style (Config.Themes[k].Sign): a board with a trim, Rope or Chain hangers, a Block or Log beam and an Extra touch.
-- Its top line gives the Speed the area needs (the gates carry no text).
local function buildBanner(sf, k, world, theme, z, y1)
	local st = theme.Sign
	local y, beamY = y1 + 50, y1 + 66 -- the beam sits just under the wall tops (y1 + 71), with ~5 studs of hangers
	if st.Beam == "Log" then
		deco({ Name = "SignBeam", Shape = Enum.PartType.Cylinder, Size = Vector3.new(CANYON_W + 10, 4, 4), CFrame = CFrame.new(M.TrackX, beamY, z),
			Color = st.BeamColor, Parent = sf })
	else
		deco({ Name = "SignBeam", Size = Vector3.new(CANYON_W + 10, 3, 3), CFrame = CFrame.new(M.TrackX, beamY, z), Color = st.BeamColor, Parent = sf })
	end
	-- the board, its trim, hangers and drips swing together from the beam (Life.client.lua)
	local board = Instance.new("Model"); board.Name = "SignBoard"; board.Parent = sf
	local panel = deco({ Name = "Banner", Size = Vector3.new(90, 16, 1.2), CFrame = CFrame.new(M.TrackX, y, z), Color = st.Board, CastShadow = false, Parent = board })
	local trim = { Name = "SignTrim", Color = st.Trim, Material = st.TrimNeon and Enum.Material.Neon or nil, CastShadow = false, Parent = board }
	for _, t in ipairs({ { 92, 1.2, 0, 8.6 }, { 92, 1.2, 0, -8.6 }, { 1.2, 18.4, 45.6, 0 }, { 1.2, 18.4, -45.6, 0 } }) do
		with(trim, { Size = Vector3.new(t[1], t[2], 1.6), CFrame = CFrame.new(M.TrackX + t[3], y + t[4], z) })
	end
	-- two hangers from the beam to the board's top corners
	local top, bottom = beamY - (st.Beam == "Log" and 2 or 1.5), y + 9.2
	for _, x in ipairs({ -36, 36 }) do
		if st.Hanger == "Chain" then
			local n = math.ceil((top - bottom) / 1.6)
			for i = 0, n - 1 do -- links turned alternately
				deco({ Name = "SignHanger", Size = Vector3.new(0.5, 1.9, 1.1), CFrame = CFrame.new(M.TrackX + x, bottom + (i + 0.5) * (top - bottom) / n, z) * A(0, i % 2 * math.pi / 2, 0),
					Color = st.HangerColor, Parent = board })
			end
		else
			deco({ Name = "SignHanger", Size = Vector3.new(0.5, top - bottom, 0.5), CFrame = CFrame.new(M.TrackX + x, (top + bottom) / 2, z), Color = st.HangerColor, Parent = board })
		end
	end
	-- the area's own touch
	local function bit(props) return with({ Name = "SignDecor", Color = st.ExtraColor, CastShadow = false, Parent = sf }, props) end
	if st.Extra == "Vines" or st.Extra == "Moss" then
		for _ = 1, st.Extra == "Vines" and 14 or 10 do
			local x = M.TrackX + drng:NextNumber(-CANYON_W / 2 + 8, CANYON_W / 2 - 8)
			if st.Extra == "Vines" then
				local h = drng:NextNumber(3, 9)
				bit({ Size = Vector3.new(0.8, h, 0.8), CFrame = CFrame.new(x, beamY - 1.5 - h / 2, z + drng:NextNumber(-1, 1)) })
				bit({ Shape = Enum.PartType.Ball, Size = Vector3.one * 1.6, CFrame = CFrame.new(x, beamY - 1.5 - h, z) })
			else
				bit({ Shape = Enum.PartType.Ball, Size = Vector3.new(drng:NextNumber(3, 6), 1.6, 3), CFrame = CFrame.new(x, beamY + 1.8, z) })
			end
		end
	elseif st.Extra == "Icicles" then
		for i = 0, 28 do
			local x, h = M.TrackX - CANYON_W / 2 + 6 + i * (CANYON_W - 12) / 28, drng:NextNumber(1.5, 5)
			bit({ Size = Vector3.new(0.9, h, 0.9), CFrame = CFrame.new(x, beamY - 1.5 - h / 2, z) })
			bit({ Size = Vector3.new(0.5, 0.8, 0.5), CFrame = CFrame.new(x, beamY - 1.5 - h - 0.4, z) })
		end
		bit({ Size = Vector3.new(CANYON_W + 10, 0.8, 3.6), CFrame = CFrame.new(M.TrackX, beamY + 1.9, z), Color = C(250, 252, 255) }) -- snow on the beam
	elseif st.Extra == "Drips" then
		for _ = 1, 8 do
			local x, h = M.TrackX + drng:NextNumber(-42, 42), drng:NextNumber(1.2, 3.2)
			bit({ Size = Vector3.new(0.6, h, 0.6), CFrame = CFrame.new(x, y - 9.2 - h / 2, z), Material = Enum.Material.Neon, Parent = board })
		end
	elseif st.Extra == "Clouds" then
		for _, side in ipairs({ -1, 1 }) do
			for i = 0, 3 do
				bit({ Shape = Enum.PartType.Ball, Size = Vector3.one * drng:NextNumber(6, 10),
					CFrame = CFrame.new(M.TrackX + side * (CANYON_W / 2 - 4 - i * 6), beamY + drng:NextNumber(-2, 2), z + drng:NextNumber(-2, 2)) })
			end
		end
	end
	local title = (theme.Icon and theme.Icon .. " " or "") .. world.Name:upper()
	local line = k > 1 and ("LEVEL %d · %s SPEED"):format(k, Util.Format(world.MinSpeed)) or "LEVEL 1"
	local look = theme
	if st.Title then -- dark lettering on a light board
		look = table.clone(theme)
		look.Title, look.TitleStroke, look.TitleGradient = st.Title, st.TitleStroke, nil
	end
	bannerFace(panel, Enum.NormalId.Back, line, title, look)
	bannerFace(panel, Enum.NormalId.Front, line, title, look)
	lively(board, "Swing", rad(1.5), 5.5, { Pivot = CFrame.new(M.TrackX, top, z) })
end

-- Egg-odds board standing on the left wall just past the sign, facing the path.
local function buildOdds(sf, world, theme, z)
	local y = Util.TrackY(z) + 10
	local board = deco({ Name = "OddsSign", Size = Vector3.new(0.6, 9, 13), CFrame = CFrame.new(M.TrackX - hw - 1, y + 4.5, z), Color = theme.Sign.Board,
		CastShadow = false, Parent = sf })
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Right; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 20
	g.LightInfluence = 0; g.Parent = board
	local list = Instance.new("UIListLayout"); list.HorizontalAlignment = Enum.HorizontalAlignment.Center; list.SortOrder = Enum.SortOrder.LayoutOrder; list.Parent = g
	local function line(order, text, color, h)
		local t = Instance.new("TextLabel")
		t.LayoutOrder = order; t.Size = UDim2.new(1, 0, h, 0); t.BackgroundTransparency = 1; t.Font = fontOf(theme.Font)
		t.TextScaled = true; t.Text = text; t.TextColor3 = color
		local s = Instance.new("UIStroke"); s.Thickness = 3; s.Parent = t
		t.Parent = g
	end
	line(0, "🥚 " .. world.Egg:upper(), world.EggColor, 0.22)
	local order = 1
	for _, r in ipairs(Config.RarityOrder) do
		if world.Odds[r] then
			line(order, ("%s  %d%%"):format(r:upper(), world.Odds[r]), Config.Rarities[r].Color, 0.13)
			order += 1
		end
	end
end

local function buildProps(sf, theme, k, z, y1)
	local zTop, zBottom = zoneStart(k + 1), zoneStart(k)
	if theme.Props == "Lanterns" then
		for zz = zBottom - 20, zTop + 20, -40 do
			for _, side in ipairs({ -1, 1 }) do
				local base = Util.TrackFrame(M.TrackX + side * (hw + 1), zz).Position + Vector3.new(0, 10, 0)
				deco({ Name = "LanternPost", Size = Vector3.new(0.6, 6, 0.6), CFrame = CFrame.new(base + Vector3.new(0, 3, 0)), Color = C(120, 80, 45), Parent = sf })
				local lamp = deco({ Name = "Lantern", Size = Vector3.one * 1.4, CFrame = CFrame.new(base + Vector3.new(0, 6.6, 0)), Color = C(255, 200, 110), Material = Enum.Material.Neon, CastShadow = false, Parent = sf })
				local l = Instance.new("PointLight"); l.Range = 18; l.Brightness = 1.2; l.Color = C(255, 190, 110); l.Parent = lamp
			end
		end
	elseif theme.Props == "Lava" then
		-- realistic lava: streams wind over the ash, each piece a red-orange flow with a bright yellow core on a dark,
		-- wider crust; it turns a little at every step and swells and thins as it goes. Streams end in pools with
		-- cooled crust plates floating on them and embers rising off them.
		local CRUST, FLOW, CORE, PLATE = C(38, 26, 24), C(225, 70, 20), C(255, 185, 70), C(55, 38, 34)
		local function layers(name, cf, w, len, shape)
			local flow = deco({ Name = name, Shape = shape, Size = shape and Vector3.new(0.12, w, len) or Vector3.new(w, 0.12, len), CFrame = cf,
				Color = FLOW, Material = Enum.Material.Neon, CastShadow = false, Parent = sf })
			deco({ Name = "Core", Shape = shape, Size = shape and Vector3.new(0.12, w * 0.45, len * 0.6) or Vector3.new(w * 0.4, 0.12, len),
				CFrame = cf * (shape and CFrame.new(0.03, 0, 0) or CFrame.new(0, 0.03, 0)), Color = CORE, Material = Enum.Material.Neon, CastShadow = false, Parent = flow })
			deco({ Name = "Crust", Shape = shape, Size = shape and Vector3.new(0.1, w + 2, len + 2) or Vector3.new(w + 1.8, 0.1, len + 0.6),
				CFrame = cf * (shape and CFrame.new(-0.04, 0, 0) or CFrame.new(0, -0.04, 0)), Color = CRUST, CastShadow = false, Parent = flow })
			return flow
		end
		local function plate(cf, s)
			deco({ Name = "CrustPlate", Size = Vector3.new(s, 0.25, s * drng:NextNumber(0.6, 1)), CFrame = cf * A(0, drng:NextNumber(0, math.pi), 0),
				Color = PLATE, CastShadow = false, Parent = sf })
		end
		for f = 1, 9 do
			local x, z = M.TrackX + drng:NextNumber(-hw + 12, hw - 12), drng:NextNumber(zTop + 20, zBottom - 20)
			local heading = drng:NextNumber(0, math.pi * 2)
			local w = drng:NextNumber(1.6, 3)
			for _ = 1, drng:NextInteger(6, 11) do
				heading += drng:NextNumber(0.12, 0.45) * (drng:NextNumber() < 0.5 and -1 or 1)
				w = math.clamp(w + drng:NextNumber(-0.5, 0.5), 1.2, 3.6)
				local len = drng:NextNumber(3, 6)
				local dx, dz = math.sin(heading) * len, math.cos(heading) * len
				if math.abs(x + dx - M.TrackX) > hw - 6 then heading = -heading; dx = -dx end -- bend back off the cliffs
				if z + dz > zBottom - 8 or z + dz < zTop + 8 then heading = math.pi - heading; dz = -dz end
				local cf = Util.TrackFrame(x + dx / 2, z + dz / 2) * CFrame.new(0, 0.08, 0) * A(0, heading, 0)
				layers("LavaFlow", cf, w, len + 0.6):SetAttribute("Flow", k * 100 + f)
				if drng:NextNumber() < 0.15 then plate(cf * CFrame.new(0, 0.1, 0), w * 0.6) end
				x, z = x + dx, z + dz
			end
			if f <= 4 or drng:NextNumber() < 0.5 then -- a pool where the stream ends
				local r = drng:NextNumber(3.5, 5.5)
				local cf = Util.TrackFrame(x, z) * CFrame.new(0, 0.09, 0)
				local pool = layers("LavaPool", cf * A(0, 0, rad(90)), r * 2, r * 1.6, Enum.PartType.Cylinder)
				loopSound(pool, "LavaPool", 0.5, 60)
				for _ = 1, drng:NextInteger(2, 4) do
					local a, d = drng:NextNumber(0, math.pi * 2), drng:NextNumber(0, r * 0.6)
					plate(cf * CFrame.new(math.cos(a) * d, 0.12, math.sin(a) * d * 0.8), drng:NextNumber(0.8, 1.8))
				end
				local e = Instance.new("ParticleEmitter")
				e.Name = "Embers"; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Rate = 6; e.LightEmission = 1; e.LightInfluence = 0
				e.Color = ColorSequence.new(CORE, FLOW); e.Size = NumberSequence.new(0.35, 0); e.Lifetime = NumberRange.new(1.5, 3)
				e.Speed = NumberRange.new(2, 5); e.SpreadAngle = Vector2.new(25, 25); e.EmissionDirection = Enum.NormalId.Right
				e.Acceleration = Vector3.new(0, 1.5, 0); e.Parent = pool
				local glow = Instance.new("PointLight"); glow.Color = FLOW; glow.Range = r * 3; glow.Brightness = 1.5; glow.Parent = pool
			end
		end
	elseif theme.Props == "SkyBeams" then
		for _, x in ipairs({ M.TrackX - beamHalf, M.TrackX + beamHalf }) do
			local holder = deco({ Name = "SkyBeam", Size = Vector3.one, CFrame = CFrame.new(x, y1 + 1, z), Transparency = 1, Parent = sf })
			skyBeam(holder, holder.Position, holder.Position + Vector3.new(x < M.TrackX and -45 or 45, 230, -30), theme.Beam, 6)
		end
	end
end

local function buildParticles(sf, theme, k)
	local d = PARTICLES[theme.Particles]
	if not d then return end
	local box = deco({ Name = "Particles", Size = Vector3.new(M.TrackWidth - 6, 1, zoneLen - 20), CFrame = Util.TrackFrame(M.TrackX, Util.ZoneCenterZ(k)) * CFrame.new(0, d.Height, 0),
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

-- Each area's own voxel decorations (Config.Themes[k].Decor, Blender props from assets/blender/decor.py): small ones
-- along both edges of the path, more on the flat wall tops above the canyon, and a landmark or two up there. Visual
-- only (the props never collide, touch or get hit by rays), on drng so the obstacle layout never changes.
local FLOATS = { Deco_Cloud = true, Deco_Star = true, Deco_Island = true }
local function wallTop(z) return (z > -70 and 70 or math.max(70, Util.TrackY(z) + 70)) + 1 end
local function buildDecor(sf, theme, k)
	local set = theme.Decor
	if not set then return end
	local zTop, zBottom = zoneStart(k + 1), zoneStart(k)
	-- (a wall-top piece is marked OnWall and dropped onto the grass under it once the walls stand, see WALL & GROUND;
	-- a floating one keeps its Lift above it)
	local function put(name, cf, s, onWall)
		local t = prop(name)
		if not t then return end
		local lift = FLOATS[name] and drng:NextNumber(4, 12) or 0
		local m = placeProp(t, (cf + Vector3.new(0, lift, 0)) * A(0, drng:NextNumber(0, math.pi * 2), 0), s, sf)
		m:SetAttribute("Decor", true)
		if onWall then m:SetAttribute("OnWall", true); m:SetAttribute("Lift", lift) end
	end
	local z = zBottom - 12
	while z > zTop + 12 do -- along the path's edges, at the foot of the cliffs
		for _, side in ipairs({ -1, 1 }) do
			if drng:NextNumber() < 0.75 then
				put(set.Edge[drng:NextInteger(1, #set.Edge)], Util.TrackFrame(M.TrackX + side * (hw - drng:NextNumber(6, 9)), z), drng:NextNumber(1.6, 2.4))
			end
		end
		z -= 14 * drng:NextNumber(0.8, 1.3)
	end
	z = zBottom - 10
	while z > zTop + 10 do -- up on the wall tops, on the inner half of the grass
		for _, side in ipairs({ -1, 1 }) do
			put(set.Top[drng:NextInteger(1, #set.Top)], CFrame.new(M.TrackX + side * drng:NextNumber(101, 107), wallTop(z), z), drng:NextNumber(2.2, 3.2), true)
		end
		z -= 26 * drng:NextNumber(0.8, 1.2)
	end
	for i, name in ipairs(set.Big or {}) do -- landmarks, one per side
		local bz = zBottom - (zBottom - zTop) * (0.3 + 0.4 * (i - 1)) + drng:NextNumber(-15, 15)
		local side = i % 2 == 1 and -1 or 1
		put(name, CFrame.new(M.TrackX + side * 104, wallTop(bz), bz), 1.8, true)
	end
end


local function signZ(k) return k == 1 and M.FootZ - 32 or zoneStart(k) - 4 end -- level 1's sign hangs just past the finish
for k, world in ipairs(Config.Worlds) do
	local theme = Config.Themes[k]
	local sf = folder("World" .. k, stadium)
	local z = signZ(k)
	local y = Util.TrackY(z)
	buildBanner(sf, k, world, theme, z + 3.5, y)
	buildOdds(sf, world, theme, z - 14)
	buildProps(sf, theme, k, z, y)
	buildParticles(sf, theme, k)
	buildDecor(sf, theme, k)
end
local finishCF = Util.TrackFrame(M.TrackX, M.FinishZ)
part({ Name = "FinishLine", Size = Vector3.new(M.TrackWidth, 0.2, 3), CFrame = finishCF * CFrame.new(0, 0.1, 0),
	Color = C(255, 255, 255), Material = Enum.Material.Neon, CanCollide = false, Parent = track })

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
	return part({ Name = name, Shape = Enum.PartType.Ball, Size = Vector3.one * size, CFrame = cf, Color = rockColor(), Parent = obstacles })
end
-- every 4th obstacle of a kind (from the 2nd) wears a brainrot-world look instead, the variants taking turns, so each
-- shows up even on a short run of boulders; counting, not drawing, keeps the obstacle layout unchanged
local themedCount = {}
local function themed(name, variants)
	local n = (themedCount[name] or 0) + 1
	themedCount[name] = n
	if n % 4 == 2 then
		local v = prop(variants[(n // 4) % #variants + 1])
		if v then return v end
	end
	return prop(name)
end
-- a Blender rock (2 studs across, flat bottom) on the collider's spot, its moss/snow cap in the zone's grass colour
local function dressRock(p, ground, s, k)
	local t = themed("Rock", { "Rock_Meatball", "Rock_CoffeeCup" })
	if not t then return end
	p.Transparency = 1
	placeProp(t, ground * A(0, drng:NextNumber(0, math.pi * 2), 0), s / 2, obstacles, { Cap = Config.Themes[k].Grass })
end
-- a few loose stones around an obstacle, so it sits in the ground rather than on it (decoration only)
local function pebbles(ground, reach, k)
	local t = prop("Rock")
	if not t then return end
	for _ = 1, drng:NextInteger(2, 4) do
		local a, d = drng:NextNumber(0, math.pi * 2), reach * drng:NextNumber(0.7, 1.2)
		placeProp(t, ground * CFrame.new(math.cos(a) * d, -0.15, math.sin(a) * d) * A(0, drng:NextNumber(0, math.pi * 2), 0),
			drng:NextNumber(0.35, 0.75), obstacles, { Cap = Config.Themes[k].Grass })
	end
end
-- Obstacles sit in the ground instead of on it: an upright look (tree, giant, landmark) moves down or up until the
-- downhill edge of its bottom is just under the slope, and each one stands on a patch of worn ground with its area's
-- cover round its foot (Config.Themes[k].Cover). Its own random stream, so the layout and the walls never move.
local grng = Random.new(19)
-- returns the bottom's width and depth in the look's own frame; the bottom is every part reaching within a stud of it
local function plant(m)
	local corners, low = {}, math.huge
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			for i = 0, 7 do
				local c = d.CFrame * (d.Size / 2 * Vector3.new(i % 2 * 2 - 1, i // 2 % 2 * 2 - 1, i // 4 * 2 - 1))
				table.insert(corners, c)
				low = math.min(low, c.Y)
			end
		end
	end
	local pivot, gap, lo, hi = m:GetPivot(), -math.huge, Vector3.one * math.huge, -Vector3.one * math.huge
	for _, c in ipairs(corners) do
		if c.Y < low + 1 then
			gap = math.max(gap, c.Y - Util.TrackY(c.Z))
			local l = pivot:PointToObjectSpace(c)
			lo, hi = lo:Min(l), hi:Max(l)
		end
	end
	m:PivotTo(pivot - Vector3.new(0, gap + 0.15, 0))
	return hi.X - lo.X, hi.Z - lo.Z
end
-- the worn ground under an area's obstacles: muddy grass, trodden snow, scorched ash or a cloud floor
local function patchColour(k)
	local theme = Config.Themes[k]
	return ({ Drifts = theme.Soil:Lerp(theme.Grass, 0.75), Ash = C(42, 32, 30), Puffs = C(255, 255, 255) })[theme.Cover]
		or theme.Soil:Lerp(theme.Grass, 0.35)
end
-- one piece of the area's cover at `at`, a frame on the slope
local function cover(at, k)
	local theme = Config.Themes[k]
	local turn = A(0, grng:NextNumber(0, math.pi * 2), 0)
	local function piece(props)
		props.Name = "Cover"; props.CastShadow = false; props.Parent = obstacles
		return deco(props)
	end
	if theme.Cover == "Drifts" then
		piece({ Shape = Enum.PartType.Ball, Size = Vector3.new(grng:NextNumber(2.4, 3.8), grng:NextNumber(0.9, 1.4), grng:NextNumber(1.8, 2.6)),
			CFrame = at * CFrame.new(0, 0.1, 0) * turn, Color = C(250, 252, 255) })
	elseif theme.Cover == "Puffs" then
		local s = grng:NextNumber(1.8, 3.2)
		piece({ Shape = Enum.PartType.Ball, Size = Vector3.one * s, CFrame = at * CFrame.new(0, s * 0.15, 0), Color = C(255, 255, 255) })
	elseif theme.Cover == "Ash" then -- dark chunks, some with an ember glowing beside them
		local s = grng:NextNumber(0.8, 1.5)
		piece({ Size = Vector3.one * s, CFrame = at * CFrame.new(0, s * 0.2, 0) * turn * A(grng:NextNumber(-0.5, 0.5), 0, grng:NextNumber(-0.5, 0.5)),
			Color = grng:NextNumber() < 0.5 and C(40, 32, 30) or C(28, 22, 24) })
		if grng:NextNumber() < 0.4 then
			piece({ Size = Vector3.new(grng:NextNumber(0.8, 1.6), 0.12, 0.35), CFrame = at * CFrame.new(grng:NextNumber(-1, 1), 0.08, grng:NextNumber(-1, 1)) * turn,
				Color = C(255, 120, 30), Material = Enum.Material.Neon })
		end
	else -- Tufts: a clump of blades standing straight up out of the slope
		local h = grng:NextNumber(1.1, 2)
		local base = CFrame.new(at.Position) * turn
		local blade = theme.Grass:Lerp(C(0, 0, 0), grng:NextNumber(0.12, 0.25))
		piece({ Size = Vector3.new(1.1, h, 0.45), CFrame = base * CFrame.new(0, h / 2 - 0.35, 0), Color = blade })
		piece({ Size = Vector3.new(0.45, h * 0.75, 1), CFrame = base * CFrame.new(0.25, h * 0.375 - 0.35, 0.1), Color = blade })
	end
end
-- worn ground under an obstacle whose bottom is `w` x `d` in the frame `cf` on the slope (two blocks, one turned, so
-- its edge is ragged), and cover round it
local function footing(cf, w, d, k)
	for i, s in ipairs({ 1, 0.8 }) do
		deco({ Name = "Footing", Size = Vector3.new((w + 2.5) * s, 0.3, (d + 2.5) * s + (i - 1) * 1.5),
			CFrame = cf * CFrame.new(0, i * 0.07 - 0.02, 0) * A(0, (i - 1) * grng:NextNumber(0.5, 1.1), 0), Color = patchColour(k), CastShadow = false, Parent = obstacles })
	end
	local n = math.clamp(math.round((w + d) * 0.6), 5, 12)
	for i = 1, n do
		local a = (i - 1 + grng:NextNumber(0, 0.6)) / n * math.pi * 2
		cover(cf * CFrame.new(math.cos(a) * (w / 2 + 1), 0, math.sin(a) * (d / 2 + 1)), k)
	end
end
function builders.Rock(z, k, x)
	local s = rng:NextNumber(4, 9)
	local ground = Util.TrackFrame(x or M.TrackX + rng:NextNumber(-hw + 5, hw - 5), z)
	local p = stone("Rock", s, ground * CFrame.new(0, s * 0.3, 0))
	obstacleTags(p, "Rock")
	dressRock(p, ground, s, k)
	pebbles(ground, s * 0.6 + 1, k)
	footing(ground, s * 1.1, s * 0.95, k)
	return p
end
-- a fallen log lying at an angle across part of the path
function builders.Log(z, k, x)
	local len = 36
	local yaw = rad(rng:NextNumber(12, 32)) * (rng:NextNumber() < 0.5 and -1 or 1)
	local reach = math.cos(yaw) * len / 2 + 2
	local cx = x and math.clamp(x, M.TrackX - hw + reach, M.TrackX + hw - reach) or M.TrackX + rng:NextNumber(-hw + reach, hw - reach)
	local ground = Util.TrackFrame(cx, z) * A(0, yaw, 0)
	local p = part({ Name = "Log", Shape = Enum.PartType.Cylinder, Size = Vector3.new(len, 3.4, 3.4), CFrame = ground * CFrame.new(0, 1.7, 0),
		Color = C(150, 95, 55), Parent = obstacles })
	obstacleTags(p, "Log")
	local look = themed("Log", { "Log_Baguette" })
	if look then
		p.Transparency = 1
		local _, size = look:GetBoundingBox()
		placeProp(look, ground, len / size.X, obstacles)
	end
	for i = 1, 6 do -- the area's cover grown up along both sides of it
		cover(ground * CFrame.new(grng:NextNumber(-0.45, 0.45) * len, 0, (i % 2 * 2 - 1) * grng:NextNumber(2, 2.6)), k)
	end
	return p
end
-- only the trunk is an obstacle; the canopy is decoration (no collide/touch/query) tinted like the world's grass
function builders.Tree(z, k, x)
	local s = rng:NextNumber(0.85, 1.3) -- trees of different sizes
	local base = Util.TrackFrame(x or M.TrackX + rng:NextNumber(-hw + 4, hw - 4), z).Position
	local trunk = part({ Name = "TreeTrunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(10 * s, 3 * s, 3 * s),
		CFrame = CFrame.new(base + Vector3.new(0, 5 * s, 0)) * A(0, 0, rad(90)), Color = C(130, 85, 50), Parent = obstacles })
	obstacleTags(trunk, "Tree")
	local model = prop(Config.Themes[k].Tree)
	if model then
		trunk.Transparency = 1
		local yaw = drng:NextNumber(0, math.pi * 2)
		local w, d = plant(placeProp(model, CFrame.new(base) * A(0, yaw, 0), s, obstacles))
		footing(Util.TrackFrame(base.X, base.Z) * A(0, yaw, 0), w, d, k)
		return trunk
	end
	local leaf = Config.Themes[k].Grass:Lerp(C(0, 0, 0), 0.15)
	for i, off in ipairs({ Vector3.new(0, 11.5, 0), Vector3.new(2.4, 9.8, 1), Vector3.new(-2.2, 10, -1.2) }) do
		local ball = part({ Name = "TreeCanopy", Shape = Enum.PartType.Ball, Size = Vector3.one * (i == 1 and 7.5 or 5.5), CFrame = CFrame.new(base + off),
			Color = leaf, CanCollide = false, CastShadow = false, Parent = obstacles })
		ball.CanTouch = false; ball.CanQuery = false
	end
	footing(Util.TrackFrame(base.X, base.Z), 3 * s, 3 * s, k)
	return trunk
end
-- a giant obstacle in the area's own theme (Config.Themes[k].Giant): a big collider ball half sunk into the path, its
-- look standing upright and planted in the slope
function builders.Giant(z, k, x)
	local s = rng:NextNumber(14, 18)
	local lim = hw - s / 2 - 4
	local ground = Util.TrackFrame(M.TrackX + math.clamp(x and x - M.TrackX or rng:NextNumber(-lim, lim), -lim, lim), z)
	local p = stone("Giant", s, ground * CFrame.new(0, s * 0.3, 0))
	obstacleTags(p, "Giant")
	local look = prop(Config.Themes[k].Giant)
	if look then
		p.Transparency = 1
		local yaw = drng:NextNumber(0, math.pi * 2)
		local w, d = plant(placeProp(look, CFrame.new(ground.Position) * A(0, yaw, 0), s / 2, obstacles))
		footing(ground * A(0, yaw, 0), w, d, k)
	else
		footing(ground, s, s, k)
	end
	return p
end
-- a big piece of the area's scenery standing on the path (Config.Themes[k].Landmarks, taking turns), 14-20 studs
-- across and upright, planted in the slope; a solid block 92% of its footprint and as tall as it is takes the hits
local landmarkCount = {}
function builders.Landmark(z, k, at)
	local set = Config.Themes[k].Landmarks
	landmarkCount[k] = (landmarkCount[k] or 0) + 1
	local name = set[(landmarkCount[k] - 1) % #set + 1]
	local s = rng:NextNumber(14, 20)
	local lim = hw - s / 2 - 4
	local x = M.TrackX + math.clamp(at and at - M.TrackX or rng:NextNumber(-lim, lim), -lim, lim)
	local yaw = rng:NextNumber(0, math.pi * 2)
	local foot = CFrame.new(Util.TrackFrame(x, z).Position) * A(0, yaw, 0)
	local t = prop(name)
	local p
	if t then
		local _, size = t:GetBoundingBox()
		local m = placeProp(t, foot, s / math.max(size.X, size.Z), obstacles)
		local w, d = plant(m)
		local cf, look = m:GetBoundingBox()
		p = part({ Name = "Landmark", Size = Vector3.new(look.X * 0.92, look.Y, look.Z * 0.92), CFrame = cf, Transparency = 1, Parent = obstacles })
		footing(Util.TrackFrame(x, z) * A(0, yaw, 0), w, d, k)
	else -- not imported: a plain rock of its size stands in
		p = stone("Landmark", s, foot * CFrame.new(0, s * 0.3, 0))
		footing(Util.TrackFrame(x, z), s, s, k)
	end
	obstacleTags(p, "Landmark")
	p:SetAttribute("Look", name)
	return p
end
-- the ground a sweeper runs on, across the whole path: worn into the area's ground, or a strip of ice under sliding ice
local function sweepTrack(z, k, ice)
	deco({ Name = "SweepTrack", Size = Vector3.new(2 * hw - 2, 0.3, ice and 14 or 10), CFrame = Util.TrackFrame(M.TrackX, z) * CFrame.new(0, 0.05, 0),
		Color = ice and C(190, 232, 255) or Config.Themes[k].Grass:Lerp(patchColour(k), 0.6), Material = ice and Enum.Material.Glass or nil,
		Transparency = ice and 0.25 or 0,
		CastShadow = false, Parent = obstacles })
end
function builders.RollingBoulder(z, k)
	sweepTrack(z, k)
	local cf = Util.TrackFrame(M.TrackX, z) * CFrame.new(0, 4.5, 0)
	local p = stone("Boulder", 9, cf)
	p:SetAttribute("BaseCF", cf); p:SetAttribute("Range", hw - 5); p:SetAttribute("Freq", rng:NextNumber(0.8, 1.4) * 25 / (hw - 5)); p:SetAttribute("Phase", rng:NextNumber(0, 6.28))
	-- (Freq is scaled so a boulder crosses the 120-wide path as fast as it crossed the old 60-wide one)
	CS:AddTag(p, "Slider")
	obstacleTags(p, "RollingBoulder", true)
	-- the boulder is moved by Obstacles.lua, so its look is welded on (unanchored) and rides along
	local look = themed("Boulder", { "Boulder_Pizza" })
	if look then
		p.Transparency = 1
		local m = placeProp(look, cf * CFrame.new(0, -4.5, 0), 4.5, p)
		for _, q in ipairs(m:GetDescendants()) do
			if q:IsA("BasePart") then
				q.Anchored = false; q.Massless = true
				local w = Instance.new("WeldConstraint"); w.Part0 = p; w.Part1 = q; w.Parent = q
			end
		end
	end
	return p
end
-- a big block of ice gliding back and forth across the whole path (moved by Obstacles.lua like a boulder, but it
-- glides instead of rolling), with a cap of snow riding on it
function builders.IceBlock(z, k)
	sweepTrack(z, k, true)
	local s = rng:NextNumber(9, 12)
	local cf = Util.TrackFrame(M.TrackX, z) * CFrame.new(0, s / 2, 0)
	local p = part({ Name = "IceBlock", Size = Vector3.one * s, CFrame = cf, Color = C(165, 220, 255), Material = Enum.Material.Glass,
		Transparency = 0.15, Parent = obstacles })
	p:SetAttribute("BaseCF", cf); p:SetAttribute("Range", hw - s / 2 - 2); p:SetAttribute("Freq", rng:NextNumber(0.8, 1.4) * 25 / (hw - 5))
	p:SetAttribute("Phase", rng:NextNumber(0, 6.28)); p:SetAttribute("Glide", true)
	CS:AddTag(p, "Slider")
	obstacleTags(p, "IceBlock", true)
	local cap = part({ Name = "IceBlockSnow", Size = Vector3.new(s + 0.6, 1.4, s + 0.6), CFrame = cf * CFrame.new(0, s / 2 + 0.3, 0),
		Color = C(250, 252, 255), Anchored = false, CanCollide = false, Massless = true, Parent = p })
	cap.CanTouch = false; cap.CanQuery = false
	local w = Instance.new("WeldConstraint"); w.Part0 = p; w.Part1 = cap; w.Parent = cap
	return p
end

-- each zone's own stretch, kept clear near its gates (and level 1's bottom, where eggs hatch), in rows exactly its
-- Spacing apart. A row holds two obstacles in two of five lanes, at least a lane apart and taking turns, so the whole
-- width gets even shares. In an area with a sweeper (a rolling boulder, or sliding ice) every third row is one, alone,
-- since it sweeps the whole width. Every third obstacle is a landmark, and each area gets a giant past its middle.
local LANES, SWEEP = 5, { RollingBoulder = true, IceBlock = true }
local laneW = (2 * hw - 16) / LANES
local count, rows = {}, 0
for k, world in ipairs(Config.Worlds) do
	local singles, sweeper = {}, nil
	for _, kind in ipairs(world.Obstacles) do
		if SWEEP[kind] then sweeper = kind elseif kind ~= "Giant" then table.insert(singles, kind) end -- one giant per area, below
	end
	local zoneRow = 0
	local z = zoneStart(k + 1) + 15
	local stop = zoneStart(k) - (k == 1 and 45 or 15)
	count[k] = 0
	local giant, middle, owed = false, (z + stop) / 2, 0
	while z < stop do
		rows += 1; zoneRow += 1
		local placed = {}
		if sweeper and zoneRow % 3 == 0 then
			placed[1] = builders[sweeper](z, k)
			count[k] += 1
		else
			for i, lane in ipairs({ rows % LANES + 1, (rows + 2) % LANES + 1 }) do
				local kind = singles[rng:NextInteger(1, #singles)]
				if count[k] % 3 == 1 then owed += 1 end -- every third obstacle is a landmark (the next one, if a giant took its slot)
				if not giant and z > middle and table.find(world.Obstacles, "Giant") then kind = "Giant"
				elseif owed > 0 then kind = "Landmark"; owed -= 1 end
				if kind == "Giant" then giant = true end
				placed[i] = builders[kind](z, k, M.TrackX - hw + 8 + (lane - 0.5) * laneW + rng:NextNumber(-4, 4))
				count[k] += 1
			end
		end
		for _, p in ipairs(placed) do p:SetAttribute("Row", rows); p:SetAttribute("RowZ", z) end
		z += world.Spacing
	end
end

---------------------------------------------------------------- EGGS
-- Six eggs per zone (2 Small, 2 Medium, 2 Large) scattered over its stretch, clear of obstacles, gates and each other.
-- Grabbing one starts the roll right there (Rolling). The themed Blender egg (ReplicatedStorage.Models.Eggs, pivot at
-- the bottom, Medium size) is used when imported; until then a plain egg-shaped ball stands in. A Medium egg is
-- half an avatar tall; eggs never collide, so nobody trips over one and rolling eggs pass through.
local eggsFolder = folder("Eggs")
local erng = Random.new(13) -- eggs have their own stream, so moving eggs never moves obstacles
local EGG_H = 2.6
local eggModels = RS:FindFirstChild("Models") and RS.Models:FindFirstChild("Eggs")
local nearParams = OverlapParams.new()
-- clear for the egg and for the ball a grab spawns there (Rolling: R + 1 above the path, kept off the side walls)
local function clearSpot(x, z, placed, size)
	for _, q in ipairs(placed) do
		if (q - Vector2.new(x, z)).Magnitude < 10 then return false end
	end
	local R = Util.EggBallSize(size) / 2
	local ball = (Util.TrackFrame(math.clamp(x, M.TrackX - hw + R + 1, M.TrackX + hw - R - 1), z) * CFrame.new(0, R + 1, 0)).Position
	for _, b in ipairs(CS:GetTagged("Slider")) do -- boulders sweep the whole width
		local lp = b:GetAttribute("BaseCF"):PointToObjectSpace(ball)
		local range = b:GetAttribute("Range")
		if (lp - Vector3.new(math.clamp(lp.X, -range, range), 0, 0)).Magnitude < R + b.Size.X / 2 + 1 then return false end
	end
	for _, at in ipairs({ { Util.TrackFrame(x, z).Position, 5 }, { ball, R + 1 } }) do
		for _, p in ipairs(workspace:GetPartBoundsInRadius(at[1], at[2], nearParams)) do
			if CS:HasTag(p, "Obstacle") then return false end
		end
	end
	return true
end
local SIZE_COLOR = { Small = C(220, 220, 220), Medium = C(90, 210, 255), Large = C(255, 205, 50) }
for k, world in ipairs(Config.Worlds) do
	local ef = folder("World" .. k, eggsFolder)
	local placed = {}
	for _, size in ipairs({ "Small", "Small", "Medium", "Medium", "Large", "Large" }) do
		local x, z
		for _ = 1, 400 do
			x = erng:NextNumber(M.TrackX - hw + 5, M.TrackX + hw - 5)
			z = erng:NextNumber(zoneStart(k + 1) + 14, zoneStart(k) - (k == 1 and 45 or 14))
			if clearSpot(x, z, placed, size) then break end
		end
		table.insert(placed, Vector2.new(x, z))
		local def = Config.EggSizes[size]
		local h = EGG_H * def.Scale
		local cf = Util.TrackFrame(x, z) * A(0, erng:NextNumber(0, math.pi * 2), 0)
		local body
		local top = h / 2 -- the egg's highest point (sprout, halo) above its body's centre
		local template = eggModels and eggModels:FindFirstChild(world.EggModel)
		if template then
			local m = template:Clone()
			m:ScaleTo(m:GetScale() * def.Scale)
			m:PivotTo(cf)
			for _, p in ipairs(m:GetDescendants()) do
				if p:IsA("BasePart") then p.Anchored = true; p.CanCollide = false; p.CanTouch = false end
			end
			m.Name = size .. "Egg"; m.Parent = ef
			body = m.PrimaryPart
			local mcf, msize = m:GetBoundingBox()
			top = mcf.Position.Y + msize.Y / 2 - body.Position.Y
		else
			body = part({ Name = size .. "Egg", Shape = Enum.PartType.Ball, Size = Vector3.one * (h / 1.3), CFrame = cf * CFrame.new(0, h / 2, 0),
				Color = world.EggColor, CanCollide = false, CanTouch = false, Parent = ef })
			local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.Sphere; mesh.Scale = Vector3.new(1, 1.3, 1); mesh.Parent = body
		end
		CS:AddTag(body, "EggPedestal")
		body:SetAttribute("World", k); body:SetAttribute("Size", size)
		local luck = ("+%d%%"):format(math.round(def.Luck * 100))
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Grab & Roll"; prompt.ObjectText = ("%s %s (%s luck)"):format(size, world.Egg, luck)
		prompt.HoldDuration = 0.3; prompt.MaxActivationDistance = 8; prompt.RequiresLineOfSight = false; prompt.Parent = body
		local b = Instance.new("BillboardGui")
		b.Size = UDim2.fromOffset(210, 44); b.StudsOffsetWorldSpace = Vector3.new(0, top + 0.3, 0); b.MaxDistance = 60; b.LightInfluence = 0
		b.SizeOffset = Vector2.new(0, 0.5) -- bottom edge on the anchor: at any distance the label clears the egg
		b.Adornee = body; b.Parent = body
		local list = Instance.new("UIListLayout"); list.HorizontalAlignment = Enum.HorizontalAlignment.Center; list.Parent = b
		for i, l in ipairs({ { (size .. " " .. world.Egg):upper(), world.EggColor, 22 }, { luck .. " LUCK", SIZE_COLOR[size], 18 } }) do
			local t = Instance.new("TextLabel")
			t.LayoutOrder = i; t.Size = UDim2.new(1, 0, 0, l[3]); t.BackgroundTransparency = 1; t.Font = Enum.Font.FredokaOne
			t.TextScaled = true; t.TextWrapped = false; t.Text = l[1]; t.TextColor3 = l[2] -- one line, shrunk to fit
			local s = Instance.new("UIStroke"); s.Thickness = 2; s.Parent = t
			t.Parent = b
		end
	end
end

---------------------------------------------------------------- HUB
-- Plaza (docs/superpowers/specs/2026-10-29-map-plaza-design.md): a calm village green. Light stone walks join a round
-- spawn plaza to the treadmills, the shop, the machine and the canyon mouth; everything else stays grass.
do -- the hub and its treadmills in one block: their locals give back their registers when it ends (see Plaza)
local PZ, disc, INK, SUB = Plaza.PZ, Plaza.disc, Plaza.INK, Plaza.SUB
local plazaFaces, stick = Plaza.plazaFaces, Plaza.stick
local function plazaBoard(props, sides)
	props.Color = props.Color or PZ.wood
	return plazaFaces(part(props), sides)
end
local spawn = workspace:FindFirstChild("SpawnLocation")
if spawn then
	-- the spawn pad: light stone, 12 x 12 with its top at 1; its stock decal gives way to the plaza's star inlay
	spawn.CFrame = CFrame.new(0, 0.5, -50); spawn.Neutral = true
	spawn.Color = PZ.stone; spawn.Material = Enum.Material.Plastic
	local stock = spawn:FindFirstChildOfClass("Decal")
	if stock then stock.Transparency = 1 end
end
-- the spawn plaza: light paving inside a darker kerb ring, fine inlaid rings (stacked discs, each a hair higher, so a
-- ring shows between two) and rays, a softly glowing ring; the pad on a darker plinth with a simple star inlay whose
-- long point faces the path (-z)
local plaza = Instance.new("Model"); plaza.Name = "SpawnPlaza"; plaza.Parent = hub
disc(part, { Name = "Kerb", Color = PZ.kerb, Parent = plaza }, 13, 0.34, 0, 0.34, -50)
disc(part, { Name = "Paving", Color = PZ.pave, Parent = plaza }, 12.3, 0.4, 0, 0.4, -50)
glow(disc(deco, { Name = "GlowRing", Color = PZ.glow, Material = Enum.Material.Neon, Parent = plaza }, 11.95, 0.02, 0, 0.405, -50), 5, 0.45)
for i, r in ipairs({ 11.75, 11.5, 11.15, 9.65, 9.4 }) do
	disc(deco, { Name = "Inlay", Color = i % 2 == 1 and PZ.pave or PZ.kerb, Parent = plaza }, r, 0.02, 0, 0.405 + i * 0.005, -50)
end
for i = 0, 23 do -- rays between the inner rings, longer on the eight main points
	local a, len = i / 24 * 2 * math.pi, i % 3 == 0 and 0.9 or 0.5
	local mid = 9.95 + len / 2
	deco({ Name = "Inlay", Size = Vector3.new(len, 0.02, 0.14), CFrame = CFrame.new(math.cos(a) * mid, 0.425, -50 + math.sin(a) * mid) * A(0, -a, 0),
		Color = PZ.kerb, Parent = plaza })
end
part({ Name = "SpawnPlinth", Size = Vector3.new(12.8, 0.3, 12.8), CFrame = CFrame.new(0, 0.55, -50), Color = PZ.stoneDk, Parent = plaza })
disc(deco, { Name = "Inlay", Color = C(143, 178, 124), Parent = plaza }, 4.7, 0.02, 0, 1.01, -50)
disc(deco, { Name = "Inlay", Color = C(255, 252, 242), Parent = plaza }, 4.45, 0.02, 0, 1.015, -50)
for _, d in ipairs({ { 45, 4 }, { -45, 4 } }) do -- the small diagonal star
	deco({ Name = "Inlay", Size = Vector3.new(0.4, 0.02, d[2]), CFrame = CFrame.new(0, 1.02, -50) * A(0, rad(d[1]), 0), Color = C(169, 196, 151), Parent = plaza })
end
deco({ Name = "Inlay", Size = Vector3.new(0.55, 0.02, 6.7), CFrame = CFrame.new(0, 1.025, -50.35), Color = C(196, 164, 118), Parent = plaza })
deco({ Name = "Inlay", Size = Vector3.new(6, 0.02, 0.55), CFrame = CFrame.new(0, 1.025, -50), Color = C(196, 164, 118), Parent = plaza })
disc(deco, { Name = "Inlay", Color = PZ.red, Parent = plaza }, 0.38, 0.02, 0, 1.03, -50)
-- the walks: light paving (top 0.25) between darker kerbs a touch higher
local walks = folder("Walks", hub)
local function walk(x0, x1, z0, z1, kerbs)
	part({ Name = "Walk", Size = Vector3.new(x1 - x0, 0.25, z1 - z0), CFrame = CFrame.new((x0 + x1) / 2, 0.125, (z0 + z1) / 2), Color = PZ.pave, Parent = walks })
	if kerbs == "x" then
		for _, x in ipairs({ x0, x1 }) do
			part({ Name = "Kerb", Size = Vector3.new(0.45, 0.32, z1 - z0), CFrame = CFrame.new(x, 0.16, (z0 + z1) / 2), Color = PZ.kerb, Parent = walks })
		end
	end
end
local function kerbZ(x0, x1, z) -- a kerb along a z edge, over x0..x1
	part({ Name = "Kerb", Size = Vector3.new(x1 - x0, 0.32, 0.45), CFrame = CFrame.new((x0 + x1) / 2, 0.16, z), Color = PZ.kerb, Parent = walks })
end
walk(-50, 73, -38.6, -34.4)        -- the promenade along the treadmills to the shop (kerbs open to the forecourt)
kerbZ(-50.225, 73.225, -38.6); kerbZ(-50.225, 53, -34.4); kerbZ(71, 73.225, -34.4)
walk(-71, 33.8, -66.2, -61.8)      -- the cross walk: the machine, the plaza and the path gate (kerbs open to the apron and bypass)
kerbZ(-71.225, 34.025, -66.2); kerbZ(-49, -35, -61.8); kerbZ(-28, 34.025, -61.8)
walk(-4, 4, -71, -66.2, "x")       -- a short step into the canyon mouth
walk(-71, -49, -61.8, -59.8)       -- the machine apron
walk(53, 71, -34.4, -27.6)         -- the shop forecourt
walk(-35, -28, -61.8, -59.6)       -- a step round the west gate plinth, on the hub side
for _, k in ipairs({ { -50, -36.5, 4.2 }, { -71, -64, 4.4 } }) do -- end kerbs
	part({ Name = "Kerb", Size = Vector3.new(0.45, 0.32, k[3]), CFrame = CFrame.new(k[1], 0.16, k[2]), Color = PZ.kerb, Parent = walks })
end
-- the one shop (plot upgrades + treadmills from the menu), just past the end of the treadmill row (see TREADMILLS)
local ROW_Z, ROW_GAP = -25, 16
local SX, SZ = (#Config.Treadmills - 1) / 2 * ROW_GAP + 22, ROW_Z
-- a small timber kiosk with a red roof: the white-boarded counter (the collider and prompt holder) faces the path (-z);
-- a SHOP board stands on the ridge, another hangs on the side wall toward the treadmills; a weathervane swings
local kiosk = Instance.new("Model"); kiosk.Name = "ShopKiosk"; kiosk.Parent = hub
local KF, KB = SZ - 2.2, SZ + 10.2 -- front and back post lines
local KM = (KF + KB) / 2
local pitch, ridgeY, roofT = math.atan2(3.8, 6.2), 12.6, 0.45
part({ Name = "Deck", Size = Vector3.new(18.8, 0.4, 13.6), CFrame = CFrame.new(SX, 0.2, KM), Color = PZ.wood, Parent = kiosk })
local shop = part({ Name = "ShopCounter", Size = Vector3.new(14, 3.4, 5), CFrame = CFrame.new(SX, 2.1, SZ), Color = PZ.white, Parent = hub, Tags = { "ShopStand" } })
part({ Name = "CounterTop", Size = Vector3.new(14.6, 0.3, 5.6), CFrame = CFrame.new(SX, 3.95, SZ), Color = PZ.wood, Parent = kiosk })
for _, sx in ipairs({ -1, 1 }) do
	for _, pz in ipairs({ KF, KB }) do
		part({ Name = "Post", Size = Vector3.new(0.8, 8.4, 0.8), CFrame = CFrame.new(SX + sx * 8.7, 4.6, pz), Color = PZ.wood, Parent = kiosk })
	end
end
part({ Name = "Wall", Size = Vector3.new(17.4, 8.4, 0.4), CFrame = CFrame.new(SX, 4.6, KB), Color = PZ.white, Parent = kiosk })
part({ Name = "Wall", Size = Vector3.new(0.4, 8.4, 12.4), CFrame = CFrame.new(SX - 8.7, 4.6, KM), Color = PZ.white, Parent = kiosk })
part({ Name = "Wall", Size = Vector3.new(0.4, 3.4, 12.4), CFrame = CFrame.new(SX + 8.7, 2.1, KM), Color = PZ.white, Parent = kiosk })
part({ Name = "WallCap", Size = Vector3.new(0.7, 0.25, 12.8), CFrame = CFrame.new(SX + 8.7, 3.92, KM), Color = PZ.wood, Parent = kiosk })
part({ Name = "Header", Size = Vector3.new(18.2, 0.6, 0.7), CFrame = CFrame.new(SX, 8.5, KF), Color = PZ.wood, Parent = kiosk })
for _, sx in ipairs({ -1, 1 }) do
	part({ Name = "Header", Size = Vector3.new(0.7, 0.6, 12.4), CFrame = CFrame.new(SX + sx * 8.7, 8.5, KM), Color = PZ.wood, Parent = kiosk })
end
for _, s in ipairs({ -1, 1 }) do -- the roof planes; the front one (toward the path) has the shorter eave, out of the counter-front walk zone
	local run = s < 0 and 6.9 or 7.6
	local L = run / math.cos(pitch)
	local cy = ridgeY - run / 2 * math.tan(pitch) - roofT / 2 * math.cos(pitch)
	local cz = KM + s * (run / 2 - roofT / 2 * math.sin(pitch))
	local tilt = A(s * pitch, 0, 0)
	part({ Name = "Roof", Size = Vector3.new(20.2, roofT, L), CFrame = CFrame.new(SX, cy, cz) * tilt, Color = PZ.red, Parent = kiosk })
	for _, sx in ipairs({ -1, 1 }) do
		deco({ Name = "BargeBoard", Size = Vector3.new(0.25, 0.6, L), CFrame = CFrame.new(SX + sx * 10.2, cy - 0.12, cz) * tilt, Color = PZ.white, Parent = kiosk })
	end
end
part({ Name = "Ridge", Size = Vector3.new(20.5, 0.42, 0.9), CFrame = CFrame.new(SX, ridgeY + 0.05, KM), Color = PZ.redDk, Parent = kiosk })
for _, sx in ipairs({ -1, 1 }) do -- white gable ends: two wedges each, rising to the ridge
	for _, s in ipairs({ -1, 1 }) do
		part({ Class = "WedgePart", Name = "Gable", Size = Vector3.new(0.3, 3.8, 6.2), CFrame = CFrame.new(SX + sx * 8.7, 8.55 + 1.9, KM + s * 3.1) * A(0, s < 0 and 0 or math.pi, 0),
			Color = PZ.white, Parent = kiosk })
	end
end
local shopLines = { { "SHOP", 0.5, 0.38 }, { "PLOTS & TREADMILLS", 0.19, 0.79, "body", SUB } }
for _, sx in ipairs({ -1, 1 }) do
	part({ Name = "BoardPost", Size = Vector3.new(0.5, 1.4, 0.5), CFrame = CFrame.new(SX + sx * 4, ridgeY + 0.5, KM), Color = PZ.woodDk, Parent = kiosk })
end
plazaBoard({ Name = "ShopBoard", Size = Vector3.new(12.6, 4.2, 0.45), CFrame = CFrame.new(SX, ridgeY + 2.9, KM), Parent = kiosk },
	{ { face = Enum.NormalId.Front, lines = shopLines, dash = 0.6 }, { face = Enum.NormalId.Back, lines = shopLines, dash = 0.6 } })
plazaBoard({ Name = "ShopBoard", Size = Vector3.new(10.2, 3.3, 0.45), CFrame = CFrame.new(SX - 8.7 - 0.45, 5.9, KM) * A(0, rad(90), 0), Parent = kiosk },
	{ { face = Enum.NormalId.Front, lines = shopLines, dash = 0.6 } })
-- the weathervane on the ridge's near end: the iron arrow swings gently about the pole (Swing about the pivot's X, turned up)
local vaneBase = Vector3.new(SX - 8.4, ridgeY + 0.25, KM)
deco({ Name = "VanePole", Shape = Enum.PartType.Cylinder, Size = Vector3.new(3.4, 0.18, 0.18), CFrame = CFrame.new(vaneBase + Vector3.new(0, 1.7, 0)) * A(0, 0, rad(90)), Color = PZ.iron, Parent = kiosk })
deco({ Name = "VaneBall", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.6, CFrame = CFrame.new(vaneBase + Vector3.new(0, 1.2, 0)), Color = PZ.brass, Parent = kiosk })
for _, r in ipairs({ 0, 90 }) do
	deco({ Name = "VaneCross", Size = Vector3.new(1.9, 0.08, 0.08), CFrame = CFrame.new(vaneBase + Vector3.new(0, 2.2, 0)) * A(0, rad(r), 0), Color = PZ.iron, Parent = kiosk })
end
local vaneAt = CFrame.new(vaneBase + Vector3.new(0, 3.05, 0))
local vane = Instance.new("Model"); vane.Name = "Weathervane"
deco({ Name = "Arrow", Size = Vector3.new(2.8, 0.12, 0.12), CFrame = vaneAt, Color = PZ.iron, Parent = vane })
deco({ Class = "WedgePart", Name = "ArrowHead", Size = Vector3.new(0.08, 0.5, 0.6), CFrame = vaneAt * CFrame.new(1.65, 0, 0) * A(0, rad(-90), 0), Color = PZ.iron, Parent = vane })
deco({ Name = "ArrowTail", Size = Vector3.new(0.9, 0.7, 0.06), CFrame = vaneAt * CFrame.new(-1.2, 0.12, 0), Color = PZ.iron, Parent = vane })
vane.WorldPivot = vaneAt; vane.Parent = kiosk
lively(vane, "Swing", 0.6, 20, { Pivot = vaneAt * A(0, 0, rad(90)) })
-- inside, a shelf of potted plants; outside, two big pots with round shrubs at the forecourt corners
part({ Name = "Shelf", Size = Vector3.new(15, 0.25, 1.3), CFrame = CFrame.new(SX, 6.3, KB - 0.85), Color = PZ.wood, Parent = kiosk })
for _, dx in ipairs({ -4.5, 0, 4.5 }) do
	deco({ Name = "Pot", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.8, 1, 1), CFrame = CFrame.new(SX + dx, 6.83, KB - 0.85) * A(0, 0, rad(90)), Color = C(194, 122, 78), Parent = kiosk })
	deco({ Name = "Plant", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.24, CFrame = CFrame.new(SX + dx, 7.62, KB - 0.85), Color = PZ.leaf2, Parent = kiosk })
end
for _, px in ipairs({ SX - 11.8, SX + 11.8 }) do
	part({ Name = "Pot", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.6, 2.7, 2.7), CFrame = CFrame.new(px, 0.8, SZ - 4.8) * A(0, 0, rad(90)), Color = C(194, 122, 78), Parent = kiosk })
	local foot = CFrame.new(px, 1.6, SZ - 4.8)
	local shrub = Instance.new("Model"); shrub.Name = "Shrub"
	deco({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.one * 3.1, CFrame = foot * CFrame.new(0, 1.1, 0), Color = PZ.leaf, Parent = shrub })
	shrub.WorldPivot = foot; shrub.Parent = kiosk
	lively(shrub, "Sway", 0.03, 7, { Pivot = foot })
end
local sp = Instance.new("ProximityPrompt"); sp.ActionText = "Open Shop"; sp.ObjectText = "Plot upgrades & treadmills"; sp.MaxActivationDistance = 12; sp.RequiresLineOfSight = false; sp.Parent = shop

-- mutation machine
-- the machine on a low round stone dais ringed by planters (the south open for its panel): a stepped stone plinth, a
-- glass case and dome on white ribs, a stone crown with a brass finial; the core on a brass stem breathes, two glowing
-- rings turn round it (Hud.client spins each ring's hub; the segments are welded to it); its sign faces the spawn
local MX, MZ = -60, -50
local mm = Instance.new("Model"); mm.Name = "MutationMachine"; mm.Parent = hub
disc(part, { Name = "DaisKerb", Color = PZ.kerb, Parent = mm }, 12, 0.4, MX, 0.4, MZ)
disc(part, { Name = "Dais", Color = PZ.pave, Parent = mm }, 11.4, 0.5, MX, 0.5, MZ)
local FLOWERS = { C(255, 255, 255), C(255, 199, 214), C(255, 224, 138) }
for i, deg in ipairs({ -15, 20, 55, 90, 125, 160, 195 }) do
	local a = rad(deg)
	local at = CFrame.new(MX + math.cos(a) * 10.2, 0, MZ + math.sin(a) * 10.2) * A(0, rad(90 - deg), 0)
	part({ Name = "Planter", Size = Vector3.new(4.4, 1.1, 1.5), CFrame = at * CFrame.new(0, 1.05, 0), Color = PZ.stone, Parent = mm })
	deco({ Name = "PlanterTop", Size = Vector3.new(4, 0.5, 1.15), CFrame = at * CFrame.new(0, 1.75, 0), Color = i % 2 == 0 and PZ.leaf or PZ.leaf3, Parent = mm })
	local foot = at * CFrame.new(0, 1.95, 0)
	local bunch = Instance.new("Model"); bunch.Name = "Flowers"
	for k = 1, 3 do
		deco({ Name = "Flower", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.76, CFrame = foot * CFrame.new((k - 2) * 1.25, 0.3 + (k % 2) * 0.15, 0),
			Color = FLOWERS[(i + k) % 3 + 1], Parent = bunch })
	end
	bunch.WorldPivot = foot; bunch.Parent = mm
	lively(bunch, "Sway", 0.05, 6, { Pivot = foot })
end
disc(part, { Name = "Plinth", Color = PZ.stoneDk, Parent = mm }, 8, 1.4, MX, 1.9, MZ)
disc(part, { Name = "Plinth", Color = PZ.stone, Parent = mm }, 7.1, 1, MX, 2.9, MZ)
disc(deco, { Name = "BrassRing", Color = PZ.brass, Parent = mm }, 5.95, 0.12, MX, 3.0, MZ)
for k = 0, 11 do -- the glass case: twelve panes round the core, white ribs at four of the joins
	local a = (k + 0.5) / 12 * 2 * math.pi
	part({ Name = "Glass", Size = Vector3.new(3.0, 5.4, 0.1), CFrame = CFrame.new(MX + math.cos(a) * 5.6, 5.6, MZ + math.sin(a) * 5.6) * A(0, -a + math.pi / 2, 0),
		Color = C(214, 238, 255), Material = Enum.Material.Glass, Transparency = 0.75, Parent = mm })
end
for k = 0, 3 do
	local a = k / 4 * 2 * math.pi
	deco({ Name = "Rib", Size = Vector3.new(0.3, 5.4, 0.3), CFrame = CFrame.new(MX + math.cos(a) * 5.66, 5.6, MZ + math.sin(a) * 5.66), Color = PZ.white, Parent = mm })
end
deco({ Name = "Dome", Shape = Enum.PartType.Ball, Size = Vector3.one * 11.2, CFrame = CFrame.new(MX, 8.3, MZ), Color = C(214, 238, 255),
	Material = Enum.Material.Glass, Transparency = 0.75, Parent = mm })
disc(part, { Name = "Crown", Color = PZ.stone, Parent = mm }, 1.6, 0.6, MX, 14.4, MZ)
deco({ Name = "Finial", Shape = Enum.PartType.Ball, Size = Vector3.one, CFrame = CFrame.new(MX, 14.85, MZ), Color = PZ.brass, Parent = mm })
disc(deco, { Name = "Stem", Color = PZ.brass, Parent = mm }, 1.25, 0.6, MX, 3.5, MZ)
deco({ Name = "Stem", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2.6, 0.7, 0.7), CFrame = CFrame.new(MX, 4.8, MZ) * A(0, 0, rad(90)), Color = PZ.brass, Parent = mm })
local CORE_AT = CFrame.new(MX, 7.6, MZ)
local core = part({ Name = "Core", Shape = Enum.PartType.Ball, Size = Vector3.one * 3.5, CFrame = CORE_AT, Color = C(199, 125, 255), Material = Enum.Material.Neon,
	CanCollide = false, Parent = mm, Tags = { "MachineCore" } })
glow(core, 4.5, 0.25)
local glowL = Instance.new("PointLight"); glowL.Color = C(200, 100, 255); glowL.Range = 9; glowL.Brightness = 0.8; glowL.Parent = core
deco({ Name = "Aura", Shape = Enum.PartType.Ball, Size = Vector3.one * 5, CFrame = CORE_AT, Color = C(217, 166, 255), Material = Enum.Material.Neon, Transparency = 0.8, Parent = mm })
for i, ring in ipairs({ { 3.8, C(255, 210, 122), A(rad(90 - 17), 0, 0) }, { 3.25, C(159, 232, 255), CFrame.identity } }) do
	local base = CORE_AT * ring[3] -- the hoop lies in its hub's XY plane
	local ringHub = deco({ Name = "Ring" .. i, Size = Vector3.one * 0.2, CFrame = base, Transparency = 1, Parent = mm, Tags = { "MachineRing" }, Attrs = { BaseCF = base } })
	for k = 0, 15 do
		local seg = deco({ Name = "RingSegment", Size = Vector3.new(0.22, 2 * math.pi * ring[1] / 16 + 0.06, 0.22), CFrame = base * A(0, 0, k / 16 * 2 * math.pi) * CFrame.new(ring[1], 0, 0),
			Color = ring[2], Material = Enum.Material.Neon, Parent = ringHub })
		seg.Anchored = false; seg.Massless = true
		local w = Instance.new("WeldConstraint"); w.Part0 = ringHub; w.Part1 = seg; w.Parent = seg
	end
end
-- the panel (the prompt holder, used from -z) on a stone pedestal: SPIN TO MUTATE on its face, one softly glowing red button
local PZ_PANEL = MZ - 8
part({ Name = "Pedestal", Size = Vector3.new(14.4, 2.5, 3.2), CFrame = CFrame.new(MX, 1.75, PZ_PANEL + 0.2), Color = PZ.stoneDk, Parent = mm })
local mmBody = part({ Name = "Body", Size = Vector3.new(16, 3, 4), CFrame = CFrame.new(MX, 4.5, PZ_PANEL), Color = PZ.wood, Parent = mm, Tags = { "MutationMachine" } })
plazaFaces(mmBody, { { face = Enum.NormalId.Front, lines = { { "SPIN TO MUTATE", 0.44, 0.44 } }, dash = 0.76 } })
part({ Name = "PanelCap", Size = Vector3.new(16.4, 0.3, 4.4), CFrame = CFrame.new(MX, 6.15, PZ_PANEL), Color = PZ.woodDk, Parent = mm })
disc(deco, { Name = "ButtonCollar", Color = PZ.iron, Parent = mm }, 1.25, 0.2, MX, 6.45, PZ_PANEL - 0.5)
glow(disc(deco, { Name = "Button", Color = PZ.red, Material = Enum.Material.Neon, Parent = mm }, 0.95, 0.4, MX, 6.7, PZ_PANEL - 0.5), 3, 0.35)
for _, s in ipairs({ -1, 1 }) do
	disc(deco, { Name = "Knob", Color = PZ.brass, Parent = mm }, 0.35, 0.3, MX + s * 4, 6.6, PZ_PANEL - 0.9)
end
local mp = Instance.new("ProximityPrompt"); mp.ActionText = "Use Machine"; mp.ObjectText = "Mutation Machine"; mp.MaxActivationDistance = 14; mp.RequiresLineOfSight = false; mp.Parent = mmBody
-- the sign: a board between two tall timber posts with a lintel, behind the machine, facing the spawn
local signAt = CFrame.lookAt(Vector3.new(MX - 15, 0, MZ + 9.2), Vector3.new(0, 0, -50))
local signM = Instance.new("Model"); signM.Name = "MachineSign"; signM.Parent = mm
for _, s in ipairs({ -1, 1 }) do
	part({ Name = "Footing", Size = Vector3.new(1.9, 0.9, 1.9), CFrame = signAt * CFrame.new(s * 10.8, 0.45, 0), Color = PZ.stoneDk, Parent = signM })
	part({ Name = "SignPost", Size = Vector3.new(0.9, 21.6, 0.9), CFrame = signAt * CFrame.new(s * 10.8, 11.7, 0), Color = PZ.wood, Parent = signM })
end
part({ Name = "Lintel", Size = Vector3.new(23.6, 0.7, 1.1), CFrame = signAt * CFrame.new(0, 22.85, 0), Color = PZ.wood, Parent = signM })
local machineLines = { { "MUTATION MACHINE", 0.36, 0.38 }, { "SPIN TO MUTATE", 0.2, 0.78, "body", SUB } }
plazaBoard({ Name = "MachineBoard", Size = Vector3.new(20.6, 6.2, 0.45), CFrame = signAt * CFrame.new(0, 18.6, 0), Parent = signM },
	{ { face = Enum.NormalId.Front, lines = machineLines, dash = 0.6 }, { face = Enum.NormalId.Back, lines = machineLines, dash = 0.6 } })

-- the path gate at the canyon mouth: two stone pillars just outside the spawn-to-path walk, a lantern on each, a low
-- timber lintel over the walk with the board standing on it (THE PATH toward the hub, WELCOME BACK toward the canyon),
-- two green cloth banners swinging on the pillars' hub faces
local gate = Instance.new("Model"); gate.Name = "PathGate"; gate.Parent = hub
local GZ, GX, GLY = -64, 31.4, 15.7
for _, s in ipairs({ -1, 1 }) do
	local x = s * GX
	part({ Name = "Plinth", Size = Vector3.new(4.4, 1.1, 4.4), CFrame = CFrame.new(x, 0.55, GZ), Color = PZ.stoneDk, Parent = gate })
	part({ Name = "GatePillar", Size = Vector3.new(2.6, 12.95, 2.6), CFrame = CFrame.new(x, 7.575, GZ), Color = PZ.stone, Parent = gate })
	part({ Name = "Capital", Size = Vector3.new(3.8, 0.9, 3.8), CFrame = CFrame.new(x, 14.5, GZ), Color = PZ.stoneDk, Parent = gate })
	deco({ Name = "LanternBase", Size = Vector3.new(1.5, 0.3, 1.5), CFrame = CFrame.new(x, 16.9, GZ), Color = PZ.iron, Parent = gate })
	glow(deco({ Name = "GateLantern", Size = Vector3.new(1, 1.3, 1), CFrame = CFrame.new(x, 17.7, GZ), Color = PZ.glow, Material = Enum.Material.Neon, Parent = gate }), 5, 0.3)
	deco({ Name = "LanternCap", Size = Vector3.new(1.4, 0.4, 1.4), CFrame = CFrame.new(x, 18.55, GZ), Color = PZ.iron, Parent = gate })
	deco({ Name = "LanternTop", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.4, CFrame = CFrame.new(x, 18.95, GZ), Color = PZ.brass, Parent = gate })
	-- the banner hangs from an iron bar and swings about its top edge
	deco({ Name = "BannerBar", Size = Vector3.new(2.8, 0.18, 0.18), CFrame = CFrame.new(x, 13.9, GZ + 1.65), Color = PZ.iron, Parent = gate })
	local top = CFrame.new(x, 13.85, GZ + 1.75)
	local banner = Instance.new("Model"); banner.Name = "Banner"
	local cloth = deco({ Name = "Cloth", Size = Vector3.new(2.3, 7.3, 0.1), CFrame = top * CFrame.new(0, -3.65, 0), Color = C(134, 178, 116), Parent = banner })
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Back; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 40; g.LightInfluence = 0; g.Parent = cloth
	local leaf = Instance.new("Frame") -- a simple cream leaf
	leaf.AnchorPoint = Vector2.new(0.5, 0.5); leaf.Position = UDim2.fromScale(0.5, 0.42); leaf.Size = UDim2.fromScale(0.5, 0.22)
	leaf.BackgroundColor3 = C(247, 240, 225); leaf.BorderSizePixel = 0; leaf.Rotation = 90; leaf.Parent = g
	Instance.new("UICorner", leaf).CornerRadius = UDim.new(1, 0)
	local vein = Instance.new("Frame")
	vein.AnchorPoint = Vector2.new(0.5, 0.5); vein.Position = UDim2.fromScale(0.5, 0.46); vein.Size = UDim2.fromScale(0.04, 0.26)
	vein.BackgroundColor3 = C(134, 178, 116); vein.BorderSizePixel = 0; vein.Parent = g
	banner.WorldPivot = top; banner.Parent = gate
	lively(banner, "Swing", 0.12, 4.5, { Pivot = top })
end
part({ Name = "Lintel", Size = Vector3.new(67.4, 1.4, 1.8), CFrame = CFrame.new(0, GLY, GZ), Color = PZ.wood, Parent = gate })
part({ Name = "LintelCap", Size = Vector3.new(68.2, 0.35, 2.3), CFrame = CFrame.new(0, GLY + 0.87, GZ), Color = PZ.woodDk, Parent = gate })
plazaBoard({ Name = "PathBoard", Size = Vector3.new(28.6, 7, 0.45), CFrame = CFrame.new(0, GLY + 1.05 + 3.5, GZ), Parent = gate }, {
	{ face = Enum.NormalId.Back, dash = 0.46, lines = { { "THE PATH", 0.33, 0.28 }, { "⬆ LEVELS 1–5", 0.17, 0.6, nil, C(79, 127, 64) },
		{ "WALK UP, ROLL DOWN", 0.13, 0.8, "body", SUB } } },
	{ face = Enum.NormalId.Front, dash = 0.55, lines = { { "WELCOME BACK", 0.3, 0.36 }, { "SHOP  ·  TREADMILLS  ·  MACHINE", 0.17, 0.72, "body", SUB } } },
})
-- a few trees in stone planters toward the side walls (they sway from the foot), lamp posts along the promenade, benches
local function hubTree(x, z, s)
	part({ Name = "Planter", Size = Vector3.new(4.4, 1.35, 4.4), CFrame = CFrame.new(x, 0.675, z), Color = PZ.stone, Parent = hub })
	part({ Name = "Coping", Size = Vector3.new(4.8, 0.3, 4.8), CFrame = CFrame.new(x, 1.5, z), Color = PZ.stoneDk, Parent = hub })
	deco({ Name = "Soil", Size = Vector3.new(3.9, 0.14, 3.9), CFrame = CFrame.new(x, 1.69, z), Color = PZ.soil, Parent = hub })
	local foot = CFrame.new(x, 1.6, z)
	local tree = Instance.new("Model"); tree.Name = "HubTree"
	part({ Name = "Trunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(5.6 * s, 0.84 * s, 0.84 * s), CFrame = foot * CFrame.new(0, 2.8 * s, 0) * A(0, 0, rad(90)),
		Color = PZ.woodDk, Parent = tree })
	for _, b in ipairs({ { 3, 0, 6.7, 0, PZ.leaf }, { 2.3, 1.6, 5.7, 0.6, PZ.leaf2 }, { 2.1, -1.4, 6, -0.9, PZ.leaf3 } }) do
		deco({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.one * 2 * b[1] * s, CFrame = foot * CFrame.new(b[2] * s, b[3] * s, b[4] * s), Color = b[5], Parent = tree })
	end
	tree.WorldPivot = foot; tree.Parent = hub
	lively(tree, "Sway", 0.022, 8, { Pivot = foot })
end
for _, t in ipairs({ { -92, -46, 1.1 }, { -106, -26, 1 }, { -124, -44, 1.2 }, { -64, -20, 1.05 }, { 92, -48, 1 }, { 106, -27, 1.15 }, { 124, -45, 1.05 }, { 84, -20, 1.1 } }) do
	hubTree(t[1], t[2], t[3])
end
for _, x in ipairs({ -34, -12, 12, 34 }) do
	local lamp = Instance.new("Model"); lamp.Name = "HubLamp"; lamp.Parent = hub
	disc(part, { Name = "Foot", Color = PZ.stoneDk, Parent = lamp }, 0.75, 0.5, x, 0.5, -40.6)
	part({ Name = "Post", Shape = Enum.PartType.Cylinder, Size = Vector3.new(7.2, 0.4, 0.4), CFrame = CFrame.new(x, 4.1, -40.6) * A(0, 0, rad(90)), Color = PZ.iron, Parent = lamp })
	disc(deco, { Name = "Collar", Color = PZ.iron, Parent = lamp }, 0.45, 0.25, x, 7.93, -40.6)
	glow(deco({ Name = "Globe", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.44, CFrame = CFrame.new(x, 8.55, -40.6), Color = PZ.glow, Material = Enum.Material.Neon, Parent = lamp }), 5, 0.3)
	disc(deco, { Name = "Hat", Color = PZ.iron, Parent = lamp }, 0.6, 0.35, x, 9.62, -40.6)
end
for _, b in ipairs({ { -23, -41.4, math.pi }, { 23, -41.4, math.pi }, { -99, -36, -math.pi / 2 }, { 99, -38, math.pi / 2 } }) do
	local at = CFrame.new(b[1], 0, b[2]) * A(0, b[3], 0)
	local bench = Instance.new("Model"); bench.Name = "Bench"; bench.Parent = hub
	for _, s in ipairs({ -1, 1 }) do
		part({ Name = "Leg", Size = Vector3.new(0.55, 1, 1.4), CFrame = at * CFrame.new(s * 1.75, 0.5, 0), Color = PZ.stoneDk, Parent = bench })
	end
	part({ Name = "Seat", Size = Vector3.new(4.6, 0.3, 1.6), CFrame = at * CFrame.new(0, 1.15, 0), Color = PZ.wood, Parent = bench })
	part({ Name = "Back", Size = Vector3.new(4.6, 1, 0.25), CFrame = at * CFrame.new(0, 1.8, 0.7), Color = PZ.wood, Parent = bench })
end

---------------------------------------------------------------- TREADMILLS
-- Speed training is its own minigame: one treadmill per tier in a single row in front of the plots, all bought at the
-- one SHOP stand at the row's end. Economy gives Speed while you run on a treadmill you own (more the longer you keep
-- going); the belt pushes you back toward the plots, so you have to keep running toward the console.
local arena = folder("Treadmills")
-- the console's face: a cream board, the tier's colour as a stripe along the bottom and a dot before the label
local function consoleFace(console, face, colour, text)
	local g = Instance.new("SurfaceGui")
	g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 40; g.LightInfluence = 0; g.Parent = console
	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromScale(1, 1); panel.BackgroundColor3 = C(247, 240, 225); panel.BorderSizePixel = 0; panel.Parent = g
	local stripe = Instance.new("Frame")
	stripe.Position = UDim2.fromScale(0, 0.86); stripe.Size = UDim2.fromScale(1, 0.14); stripe.BackgroundColor3 = colour; stripe.BorderSizePixel = 0; stripe.Parent = panel
	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0.5, 0.5); dot.Position = UDim2.fromScale(0.06, 0.45); dot.Size = UDim2.fromScale(0.34, 0.34)
	dot.SizeConstraint = Enum.SizeConstraint.RelativeYY; dot.BackgroundColor3 = colour; dot.BorderSizePixel = 0; dot.Parent = panel
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	local t = Instance.new("TextLabel")
	t.Name = "Label"; t.BackgroundTransparency = 1; t.TextScaled = true; t.Font = Enum.Font.FredokaOne; t.TextColor3 = INK; t.Text = text
	t.AnchorPoint = Vector2.new(0.5, 0.5); t.Position = UDim2.fromScale(0.53, 0.44); t.Size = UDim2.fromScale(0.84, 0.46); t.Parent = panel
end
-- a treadmill in a clean timber frame: the belt (top 1.35) carries runners toward +z (the plots), so they run toward
-- the console over the -z end; the label faces both ways (+z the runner, -z the spawn)
local function treadmill(def, x, z)
	local m = Instance.new("Model"); m.Name = def.Name
	part({ Name = "Frame", Size = Vector3.new(8, 0.8, 14), CFrame = CFrame.new(x, 0.4, z), Color = PZ.wood, Parent = m })
	for _, s in ipairs({ -1, 1 }) do
		part({ Name = "SideRail", Size = Vector3.new(0.9, 0.5, 14.2), CFrame = CFrame.new(x + s * 3.55, 1.05, z), Color = PZ.woodLt, Parent = m })
	end
	part({ Name = "Belt", Size = Vector3.new(6.1, 0.35, 12), CFrame = CFrame.new(x, 1.175, z), Color = PZ.belt, Parent = m,
		Tags = { "Treadmill" }, Attrs = { Tier = def.Name, SpeedPerSecond = def.SpeedPerSecond } })
	part({ Name = "Hood", Size = Vector3.new(7.8, 1.4, 1.8), CFrame = CFrame.new(x, 1.5, z - 6.9), Color = PZ.woodLt, Parent = m })
	local cz = z - 5.6
	for _, s in ipairs({ -1, 1 }) do
		part({ Name = "ConsolePost", Size = Vector3.new(0.5, 4.6, 0.5), CFrame = CFrame.new(x + s * 3.55, 3.1, cz), Color = PZ.wood, Parent = m })
	end
	local console = part({ Name = "Console", Size = Vector3.new(7.6, 1.8, 0.5), CFrame = CFrame.new(x, 5.3, cz) * A(rad(-8), 0, 0), Color = PZ.wood, Parent = m })
	local label = def.Name:gsub(" Treadmill", "") .. "  +" .. def.SpeedPerSecond .. " Speed/s"
	for _, face in ipairs({ Enum.NormalId.Back, Enum.NormalId.Front }) do consoleFace(console, face, def.Color, label) end
	part({ Name = "ConsoleCap", Size = Vector3.new(8.2, 0.28, 1), CFrame = CFrame.new(x, 6.36, cz - 0.08), Color = PZ.woodDk, Parent = m })
	for _, s in ipairs({ -1, 1 }) do -- hand rails along the sides, out of the belt
		stick(part, { Name = "HandRail", Color = PZ.woodDk, Parent = m }, Vector3.new(x + s * 3.62, 4.3, cz + 0.2), Vector3.new(x + s * 3.62, 3.7, z - 1.6), 0.28)
		part({ Name = "RailPost", Size = Vector3.new(0.28, 2.4, 0.28), CFrame = CFrame.new(x + s * 3.62, 2.5, z - 1.6), Color = PZ.woodDk, Parent = m })
	end
	m.Parent = arena
end
for t, def in ipairs(Config.Treadmills) do
	treadmill(def, (t - (#Config.Treadmills + 1) / 2) * ROW_GAP, ROW_Z)
end
-- one long timber pergola over the row: posts on stone footings only in the gaps between treadmills, knee braces, two
-- main beams, rafters and slats, the TREADMILLS board on the front beam, vines with nodding blossoms on the back posts
local pergola = Instance.new("Model"); pergola.Name = "Pergola"; pergola.Parent = arena
local PF, PB, PTOP = -33.5, -14.5, 10.5
for _, x in ipairs({ -48, -16, 16, 48 }) do
	for _, z in ipairs({ PF, PB }) do
		part({ Name = "Footing", Size = Vector3.new(1.8, 0.9, 1.8), CFrame = CFrame.new(x, 0.45, z), Color = PZ.stoneDk, Parent = pergola })
		part({ Name = "Post", Size = Vector3.new(1, PTOP - 0.9, 1), CFrame = CFrame.new(x, 0.9 + (PTOP - 0.9) / 2, z), Color = PZ.wood, Parent = pergola })
		for _, s in ipairs({ -1, 1 }) do
			if math.abs(x + s * 3) < 50 then
				stick(part, { Name = "Brace", Color = PZ.wood, Parent = pergola }, Vector3.new(x, PTOP - 2.6, z), Vector3.new(x + s * 2.8, PTOP + 0.1, z), 0.42)
			end
		end
	end
end
for _, z in ipairs({ PF, PB }) do
	part({ Name = "Beam", Size = Vector3.new(98.4, 1.3, 0.9), CFrame = CFrame.new(0, PTOP + 0.65, z), Color = PZ.wood, Parent = pergola })
end
for x = -48, 48, 8 do
	part({ Name = "Rafter", Size = Vector3.new(0.6, 1, 24), CFrame = CFrame.new(x, PTOP + 1.8, (PF + PB) / 2), Color = PZ.woodLt, Parent = pergola })
end
for k = 0, 5 do
	part({ Name = "Slat", Size = Vector3.new(97.6, 0.35, 0.5), CFrame = CFrame.new(0, PTOP + 2.47, PF - 1.2 + k * (PB - PF + 2.4) / 5), Color = PZ.wood, Parent = pergola })
end
plazaBoard({ Name = "TreadmillsBoard", Size = Vector3.new(13.6, 2.5, 0.45), CFrame = CFrame.new(0, PTOP + 0.65, PF - 0.68), Parent = pergola },
	{ { face = Enum.NormalId.Front, lines = { { "TREADMILLS", 0.62, 0.54 } } } })
for _, x in ipairs({ -48, -16, 16, 48 }) do
	local out, fz = x > 0 and 1 or -1, PB + 0.6
	deco({ Name = "Vine", Size = Vector3.new(0.3, PTOP - 1.2, 0.2), CFrame = CFrame.new(x, 0.9 + (PTOP - 1.2) / 2, fz), Color = PZ.leaf3, Parent = pergola })
	deco({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.5, CFrame = CFrame.new(x + 0.3, 3.6, fz + 0.2), Color = PZ.leaf2, Parent = pergola })
	deco({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.4, CFrame = CFrame.new(x - 0.3, 6.8, fz + 0.2), Color = PZ.leaf, Parent = pergola })
	deco({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.one * 3.2, CFrame = CFrame.new(x, PTOP + 2.6, PB - 1.4), Color = PZ.leaf, Parent = pergola })
	deco({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.one * 2.4, CFrame = CFrame.new(x + out * 2.2, PTOP + 2.6, PB - 2.6), Color = PZ.leaf2, Parent = pergola })
	local hang = CFrame.new(x + out * 4, PTOP, PB)
	local blossoms = Instance.new("Model"); blossoms.Name = "Blossoms"
	for k, d in ipairs({ { -0.45, -0.75, 0 }, { 0.35, -0.95, 0.2 }, { 0, -0.65, -0.3 } }) do
		deco({ Name = "Blossom", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.7, CFrame = hang * CFrame.new(d[1], d[2], d[3]),
			Color = k % 2 == 0 and C(246, 239, 228) or C(255, 255, 255), Parent = blossoms })
	end
	blossoms.WorldPivot = hang; blossoms.Parent = pergola
	lively(blossoms, "Sway", 0.08, 6, { Pivot = hang })
end
end -- (the hub and treadmills block)

---------------------------------------------------------------- WALL & GROUND
-- One cliff wall around the map (Config.Map.WallLoop): the base's walls stand right beside the plots and from the
-- hub's back edge the canyon cliffs are the map's edge. Inside gets its own grass ground; outside is void.
local WALL_LOOP = M.WallLoop
local CLIFF = { C(150, 120, 95), C(130, 105, 85), C(165, 135, 105), C(120, 100, 90) }
local wall, ground, design = folder("Wall"), folder("Ground"), folder("WallDesign")
-- 70 around the hub; along the path 70 above it, which keeps it >= 40 above anywhere a player can stand
local function wallHeight(z) return z > -70 and 70 or math.max(70, Util.TrackY(z) + 70) end
-- beside the path the cliffs lean to that zone's soil and their grass wears its colour; the hub keeps brown and green
local function zoneTheme(x, z) return Config.Themes[Util.WorldAt(Vector3.new(x, 0, z))] end
-- rock strata: level bands across a chunk's inner face (its front faces the map's inside) at set heights over the
-- ground in front of it, in its area's Wall.Bands colours; each band follows its chunk's tilt, so neighbouring chunks
-- break the layers like real rock. Visual only, and no random draws, so nothing else moves.
local BANDS = { { 12, 3 }, { 27, 1.6 }, { 46, 4 } } -- height over the ground, thickness
local function strata(c, colours, g)
	local face = c.CFrame * CFrame.new(0, 0, -c.Size.Z / 2)
	for i, b in ipairs(BANDS) do
		local t = (g + b[1] - face.Y) / c.CFrame.UpVector.Y
		if math.abs(t) <= c.Size.Y / 2 - b[2] / 2 then
			deco({ Name = "Strata", Size = Vector3.new(c.Size.X * 0.98, b[2], 0.5), CFrame = face * CFrame.new(0, t, -0.15),
				Color = colours[(i - 1) % #colours + 1], CastShadow = false, Parent = design })
		end
	end
end
-- chunks stacked with 8% overlap (no cracks) to exactly the wall's height; the top one barely tilts, so the top is level
local function cliffColumn(pos, along)
	local H = wallHeight(pos.Y)
	local theme = zoneTheme(pos.X, pos.Y)
	local bands = (theme or Config.Themes[1]).Wall.Bands
	local function tint(c) return theme and c:Lerp(theme.Soil, 0.6) or c end
	local n = math.max(1, math.ceil(H / 75))
	local h = H / (n - (n - 1) * 0.08)
	for i = 0, n - 1 do
		-- around the base the walls stand a set distance off the plots, so they vary less there
		local base = pos.Y > -70
		local tilt = i == n - 1 and 1.5 or (base and 4 or 8)
		local turn = base and 4 or 8
		local cf = CFrame.fromMatrix(Vector3.new(pos.X, i * h * 0.92 + h / 2, pos.Y), Vector3.new(along.X, 0, along.Y), Vector3.yAxis)
			* A(rad(drng:NextNumber(-tilt, tilt)), rad(drng:NextNumber(-turn, turn)), rad(drng:NextNumber(-tilt, tilt)))
		local c = part({ Name = "Cliff", Size = Vector3.new(drng:NextNumber(26, 34), h, base and drng:NextNumber(20, 24) or drng:NextNumber(18, 26)), CFrame = cf,
			-- beside the mountain the cliffs are the path's walls: a rolling egg takes wall damage off them
			Color = tint(CLIFF[drng:NextInteger(1, #CLIFF)]), Parent = wall, Tags = base and { "MapWall" } or { "MapWall", "TrackWall" } })
		strata(c, bands, Util.TrackY(pos.Y))
	end
	-- a flat slab of grass over the whole top, a little wider than any chunk, so the top reads as one lawn; ragged
	-- tongues of it hang over both edges, so it grows over the cliff instead of sitting on it like a lid
	local grass = theme and theme.Grass or C(110, 210, 80)
	local top = CFrame.fromMatrix(Vector3.new(pos.X, H, pos.Y), Vector3.new(along.X, 0, along.Y), Vector3.yAxis)
	part({ Name = "WallGrass", Size = Vector3.new(drng:NextNumber(36, 40), 2, drng:NextNumber(31, 33)), CFrame = top,
		Color = grass, Parent = wall, Tags = { "MapWall" } })
	for _, side in ipairs({ -1, 1 }) do
		for _ = 1, 2 do
			local h, w = drng:NextNumber(1.2, 3.4), drng:NextNumber(4, 9)
			local cf = top * CFrame.new(drng:NextNumber(-14, 14), 1 - h / 2, side * drng:NextNumber(15.8, 16.6))
			local here = zoneTheme(cf.Position.X, cf.Position.Z) -- an edge that hangs over a border takes that area's grass
			deco({ Name = "WallGrassEdge", Size = Vector3.new(w, h, 1.2), CFrame = cf,
				Color = here and here.Grass or C(110, 210, 80), CastShadow = false, Parent = wall })
		end
	end
end
-- columns every 24 studs; chunks are >= 26 wide, so neighbours always overlap
for i, a in ipairs(WALL_LOOP) do
	local b = WALL_LOOP[i % #WALL_LOOP + 1]
	local steps = math.ceil((b - a).Magnitude / 24)
	for s = 0, steps - 1 do cliffColumn(a:Lerp(b, s / steps), (b - a).Unit) end
end
-- one slab under the base, one under the terrace and the canyon (to the loop's lines, under the cliff columns)
local L = WALL_LOOP
local baseW, baseD = L[2].X - L[1].X, L[1].Y - L[3].Y
local canyonW, canyonD = L[4].X - L[7].X, L[4].Y - L[5].Y
part({ Name = "Ground", Size = Vector3.new(baseW, 2, baseD), CFrame = CFrame.new((L[1].X + L[2].X) / 2, -1.05, (L[1].Y + L[3].Y) / 2),
	Color = C(110, 210, 80), Parent = ground })
part({ Name = "Ground", Size = Vector3.new(canyonW, 2, canyonD), CFrame = CFrame.new((L[4].X + L[7].X) / 2, -1.05, (L[4].Y + L[5].Y) / 2),
	Color = C(110, 210, 80), Parent = ground })
-- wall-top decorations onto the grass of the column right under them: each column's top is level, so the top steps
-- up the slope where buildDecor placed them on a smooth one
local wallOnly = RaycastParams.new()
wallOnly.FilterType = Enum.RaycastFilterType.Include
wallOnly.FilterDescendantsInstances = { wall }
for _, m in ipairs(stadium:GetDescendants()) do
	if m:IsA("Model") and m:GetAttribute("OnWall") then
		local at = m:GetPivot()
		local r = workspace:Raycast(Vector3.new(at.X, at.Y + 60, at.Z), Vector3.new(0, -120, 0), wallOnly)
		if r then m:PivotTo(at + Vector3.new(0, r.Position.Y + m:GetAttribute("Lift") - at.Y, 0)) end
	end
end

---------------------------------------------------------------- WALL DESIGN (visual only)
-- All along the wall loop each area's own feature is stuck onto the rock faces with rays (Config.Themes[k].Wall; the
-- base and terrace wear Grassy Base's): Vines hang from the top, Roots snake down past shelf fungi, Crystals jut out
-- in clusters, Veins of lava glow in zigzags, marble Pillars stand against the rock under gold veins. Its own random
-- stream, so nothing else on the map moves.
local wrng = Random.new(17)
local rayWall = RaycastParams.new()
rayWall.FilterType = Enum.RaycastFilterType.Include
rayWall.FilterDescendantsInstances = { wall }
local SPACING = { Vines = 18, Roots = 22, Crystals = 20, Veins = 18, Pillars = 40 }
local FEATURES = {}
-- a strand hanging down the rock from `top`, `length` long, wandering up to `sway` studs along the wall per step
local function hang(on, d, top, length, width, colour, sway, name, leaf, bloom)
	for y = top - 1.75, top - length, -3.2 do
		on.stick({ Name = name, Size = Vector3.new(width, 3.5, width * 0.7), Color = colour }, d, y, width * 0.3)
		if leaf and wrng:NextNumber() < 0.5 then
			on.stick({ Name = name .. "Leaf", Shape = Enum.PartType.Ball, Size = Vector3.one * wrng:NextNumber(1.3, 2.1), Color = leaf }, d + wrng:NextNumber(-1, 1), y, 0.5)
		end
		if bloom and wrng:NextNumber() < 0.15 then
			on.stick({ Name = name .. "Flower", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.1, Color = bloom }, d + wrng:NextNumber(-1.2, 1.2), y, 0.9)
		end
		d += wrng:NextNumber(-sway, sway)
	end
end
-- a crack running down the rock in zigzags from (d, y), `steps` pieces long, with glowing pockets at some bends
local function zigzag(on, d, y, steps, colour, neon, pocket, name)
	local p0 = on.rock(d, y)
	for _ = 1, steps do
		local d2, y2 = d + wrng:NextNumber(-4, 4), y - wrng:NextNumber(3, 5)
		local p1, n = on.rock(d2, y2)
		if not (p0 and p1) then return end
		local mid, dir = (p0 + p1) / 2 + n * 0.15, p1 - p0
		deco({ Name = name, Size = Vector3.new(0.6, dir.Magnitude + 0.5, 0.3), CFrame = CFrame.lookAt(mid, mid + n, dir.Unit), Color = colour,
			Material = neon and Enum.Material.Neon or nil, CastShadow = false, Parent = design })
		if pocket and wrng:NextNumber() < 0.3 then
			deco({ Name = name .. "Glow", Shape = Enum.PartType.Ball, Size = Vector3.one * wrng:NextNumber(1, 1.6), CFrame = CFrame.new(p1 + n * 0.2),
				Color = pocket, Material = Enum.Material.Neon, CastShadow = false, Parent = design })
		end
		p0, d, y = p1, d2, y2
	end
end
function FEATURES.Vines(on, d, g, top, w, theme)
	hang(on, d, top, wrng:NextNumber(10, 28), 0.7, w.FeatureColor, 0.5, "WallVine", theme.Grass, w.Accent)
end
function FEATURES.Roots(on, d, g, top, w)
	hang(on, d, top, wrng:NextNumber(20, 46), 1.5, w.FeatureColor, 1.2, "WallRoot")
	for _ = 1, 2 do -- shelf fungi on the rock beside it, half sunk in
		local s = wrng:NextNumber(3, 5)
		on.stick({ Name = "WallShelf", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.7, s, s), Color = w.Accent },
			d + wrng:NextNumber(-8, 8), g + wrng:NextNumber(10, 55), 0, A(0, 0, rad(90)))
	end
end
function FEATURES.Crystals(on, d, g, top, w)
	local y = g + wrng:NextNumber(10, 58)
	for _ = 1, wrng:NextInteger(3, 5) do -- a cluster jutting out of the rock, long axis outward
		local len, s = wrng:NextNumber(3, 6), wrng:NextNumber(1.1, 2)
		on.stick({ Name = "WallCrystal", Size = Vector3.new(s, s, len), Color = w.FeatureColor:Lerp(C(255, 255, 255), wrng:NextNumber(0, 0.5)),
			Material = Enum.Material.Glass, Transparency = 0.15 }, d + wrng:NextNumber(-2.5, 2.5), y + wrng:NextNumber(-2.5, 2.5), 0,
			A(rad(wrng:NextNumber(-30, 40)), rad(wrng:NextNumber(-30, 30)), 0) * CFrame.new(0, 0, -len / 2 + 0.6))
	end
	on.stick({ Name = "WallFrost", Size = Vector3.new(wrng:NextNumber(4, 8), wrng:NextNumber(2, 4), 0.3), Color = w.Accent },
		d + wrng:NextNumber(-6, 6), g + wrng:NextNumber(8, 60), 0.1)
end
function FEATURES.Veins(on, d, g, top, w)
	zigzag(on, d, g + wrng:NextNumber(24, 64), wrng:NextInteger(6, 11), w.FeatureColor, true, w.Accent, "WallVein")
end
function FEATURES.Pillars(on, d, g, top, w)
	local h = 34
	local pos, n = on.rock(d, g + h / 2)
	if pos then -- a marble column against the rock, gold foot and capital
		local foot = Vector3.new(pos.X, g - 0.6, pos.Z) + n * 0.6
		deco({ Name = "WallPillar", Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, 4.4, 4.4), CFrame = CFrame.new(foot + Vector3.new(0, h / 2, 0)) * A(0, 0, rad(90)),
			Color = w.FeatureColor, CastShadow = false, Parent = design })
		for _, t in ipairs({ { 0.8, 1.6 }, { h - 1, 2 } }) do
			local at = foot + Vector3.new(0, t[1], 0)
			deco({ Name = "WallPillar", Size = Vector3.new(5.6, t[2], 5.6), CFrame = CFrame.lookAt(at, at + Vector3.new(n.X, 0, n.Z)), Color = w.Accent,
				CastShadow = false, Parent = design })
		end
	end
	zigzag(on, d + wrng:NextNumber(10, 20), g + wrng:NextNumber(44, 64), wrng:NextInteger(3, 6), w.Accent, false, nil, "WallGoldVein")
end
-- a rock ledge jutting out of the face above egg height, topped in the area's Ledge colour (grass, moss, snow, ash or
-- cloud) with a few tufts
local function ledge(on, d, g, w)
	local len, deep = wrng:NextNumber(10, 16), wrng:NextNumber(4, 6)
	local body = on.stick({ Name = "WallLedge", Size = Vector3.new(len, 3, deep), Color = w.Bands[2] }, d, g + wrng:NextNumber(22, 56), deep / 2 - 1)
	if not body then return end
	deco({ Name = "WallLedgeTop", Size = Vector3.new(len + 0.6, 0.8, deep + 0.6), CFrame = body.CFrame * CFrame.new(0, 1.9, 0), Color = w.Ledge,
		CastShadow = false, Parent = design })
	for _ = 1, wrng:NextInteger(1, 3) do
		deco({ Name = "WallLedgeTuft", Shape = Enum.PartType.Ball, Size = Vector3.one * wrng:NextNumber(1.2, 2.2),
			CFrame = body.CFrame * CFrame.new(wrng:NextNumber(-len / 2 + 1, len / 2 - 1), 2.6, wrng:NextNumber(-deep / 2 + 1, deep / 2 - 1)),
			Color = w.Ledge:Lerp(C(0, 0, 0), 0.15), CastShadow = false, Parent = design })
	end
end
-- one cascade down a canyon wall from its top to the ground, following the rock in 6-stud steps, into a pool on the
-- path's edge: Water (mist), Frozen (still ice), Lava (glowing, dark crust edges, embers) or Light (sparkles)
local CASCADE = {
	Water = { Material = Enum.Material.Glass, Transparency = 0.25, Particles = "Mist", Flow = C(225, 245, 255), Splash = "Foam" },
	Frozen = { Material = Enum.Material.Glass, Transparency = 0.1, Splash = "Ice" },
	Lava = { Material = Enum.Material.Neon, Crust = C(60, 30, 25), Particles = "Embers", Flow = C(255, 170, 60), Splash = "Crust" },
	Light = { Material = Enum.Material.Neon, Transparency = 0.45, Particles = "Sparkles", Flow = C(255, 245, 200), Splash = "Orbs" },
}
local STREAK = { -- how each fall's streaks look and move, and how its pool ripples
	Water = { Color = C(240, 250, 255), Transparency = 0.35, Speed = 22, Period = 2.4, Ripple = 0.3 },
	Frozen = { Color = C(255, 255, 255), Transparency = 0.5, Neon = true, Speed = 3, Period = 6, Ripple = 0.6 },
	Lava = { Color = C(255, 220, 90), Neon = true, Speed = 9, Period = 3.5, Ripple = 0.2 },
	Light = { Color = C(255, 255, 235), Transparency = 0.3, Neon = true, Speed = 14, Period = 2, Ripple = 0.3 },
}
local function cascade(on, d, g, top, w, rs)
	rs = rs or wrng
	local style, motion = CASCADE[w.Cascade], STREAK[w.Cascade]
	local q, inward = on.at(d), on.inward
	-- the fall drops straight down from the cliff's lip: its sheet stands in front of the rock's outermost point and of
	-- the grass overhang on top (~16.6 in from the wall's line), from just above the top into its pool
	local depth = 16.8
	for y = g + 2, top - 2, 6 do
		local pos = on.rock(d, y)
		if pos then depth = math.max(depth, Vector3.new(pos.X - q.X, 0, pos.Z - q.Y):Dot(inward) + 0.5) end
	end
	local m = Instance.new("Model"); m.Name = "Cascade"; m:SetAttribute("Style", w.Cascade); m.Parent = design
	local width = rs:NextNumber(8, 11)
	local r = width / 2 + 3
	local foot = Vector3.new(q.X, 0, q.Y) + inward * depth
	local surface = Util.TrackY(foot.Z) + 0.4 -- the pool's surface; the sheet reaches 1.2 below it (the slope dips across its width)
	local h = top + 0.6 - (surface - 1.2)
	local mid = foot + Vector3.new(0, surface - 1.2 + h / 2, 0)
	local face = CFrame.lookAt(mid, mid + inward)
	local look = { Name = "CascadeSheet", Color = w.CascadeColor, Material = style.Material, Transparency = style.Transparency or 0, CastShadow = false, Parent = m }
	local sheet = with(look, { Size = Vector3.new(width, h, 0.6), CFrame = face })
	-- it pours over the lip: a short stream on the grass running to the drop
	with(look, { Name = "CascadeSpout", Size = Vector3.new(width, 0.4, 6), CFrame = face * CFrame.new(0, h / 2 + 0.4, 3) })
	for _, side in ipairs(style.Crust and { -1, 1 } or {}) do
		deco({ Name = "CascadeEdge", Size = Vector3.new(1.2, h, 0.8), CFrame = face * CFrame.new(side * (width / 2 + 0.3), 0, 0), Color = style.Crust,
			CastShadow = false, Parent = m })
	end
	-- drops streaming down it (a frozen fall stands still)
	if style.Flow then
		local e = Instance.new("ParticleEmitter")
		e.Name = "Flow"; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.LightInfluence = 0
		e.LightEmission = w.Cascade == "Water" and 0.3 or 1; e.Color = ColorSequence.new(style.Flow); e.Size = NumberSequence.new(0.6, 0.3)
		e.Rate = 25; e.Speed = NumberRange.new(6, 9); e.Acceleration = Vector3.new(0, -14, 0); e.Lifetime = NumberRange.new(2.4, 2.9)
		e.EmissionDirection = Enum.NormalId.Bottom; e.SpreadAngle = Vector2.new(4, 4); e.Parent = sheet
	end
	-- streaks sliding down its face and wrapping to the top (Falls.client.lua moves them): flowing water, lava or light,
	-- or slow glints on ice
	for i = 1, 6 do
		local len = rs:NextNumber(6, 9)
		local topCF = face * CFrame.new(-width / 2 + (i - 0.5) * width / 6, h / 2 - len / 2, -0.45)
		local travel, phase = h - len, rs:NextNumber(0, h - len)
		deco({ Name = "FallStreak", Size = Vector3.new(rs:NextNumber(0.5, 0.9), len, 0.2), CFrame = Util.StreakCFrame(topCF, travel, motion.Speed, phase, 0),
			Color = motion.Color, Material = motion.Neon and Enum.Material.Neon or nil, Transparency = motion.Transparency or 0, CastShadow = false,
			Parent = m, Tags = { "FallStreak" }, Attrs = { Top = topCF, Length = travel, Speed = motion.Speed, Phase = phase } })
	end
	-- the pool it lands in: a disc of its own stuff, centred so the fall comes down 2 studs inside its back edge,
	-- ringed with stones, with a splash where the fall meets it and rings rippling out over it
	local base = Util.TrackFrame(foot.X + inward.X * (r - 2), foot.Z + inward.Z * (r - 2))
	local pool = with(look, { Name = "CascadePool", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, r * 2, r * 2),
		CFrame = base * CFrame.new(0, 0.2, 0) * A(0, 0, rad(90)), Transparency = math.min(style.Transparency or 0, 0.1),
		Color = (w.Cascade == "Water" or w.Cascade == "Frozen") and w.CascadeColor:Lerp(C(30, 90, 200), 0.4) or w.CascadeColor })
	for i = 0, 13 do
		local a = i / 14 * math.pi * 2
		deco({ Name = "PoolRim", Size = Vector3.new(rs:NextNumber(2.2, 3.2), rs:NextNumber(1.2, 2), rs:NextNumber(2.2, 3.2)),
			CFrame = base * CFrame.new(math.cos(a) * (r + 0.8), 0.5, math.sin(a) * (r + 0.8)) * A(0, rs:NextNumber(0, math.pi * 2), 0),
			Color = w.Bands[2], CastShadow = false, Parent = m })
	end
	-- the edge decorations its pool and rim landed on make way
	for _, dm in ipairs(stadium:GetDescendants()) do
		if dm:IsA("Model") and dm:GetAttribute("Decor") and not dm:GetAttribute("OnWall") then
			local cf, size = dm:GetBoundingBox()
			if Vector3.new(cf.X - base.X, 0, cf.Z - base.Z).Magnitude < r + 2 + math.max(size.X, size.Z) / 2 then dm:Destroy() end
		end
	end
	for i = 0, 1 do
		deco({ Name = "PoolRipple", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.06, 2, 2), CFrame = base * CFrame.new(0, 0.43, 0) * A(0, 0, rad(90)),
			Color = motion.Color, Material = motion.Neon and Enum.Material.Neon or nil, Transparency = motion.Ripple, CastShadow = false, Parent = m,
			Tags = { "PoolRipple" }, Attrs = { MinSize = 2, MaxSize = r * 2 - 1.5, Period = motion.Period, Phase = i * motion.Period / 2, BaseTransparency = motion.Ripple } })
	end
	local splash = Vector3.new(foot.X, surface, foot.Z)
	for _ = 1, 5 do
		local at = splash + inward * rs:NextNumber(0, 2.5) + face.RightVector * rs:NextNumber(-width / 3, width / 3)
		if style.Splash == "Foam" then
			deco({ Name = "PoolSplash", Shape = Enum.PartType.Ball, Size = Vector3.one * rs:NextNumber(1.4, 2.4), CFrame = CFrame.new(at), Color = C(245, 252, 255), CastShadow = false, Parent = m })
		elseif style.Splash == "Ice" then
			local s = rs:NextNumber(1.5, 3)
			deco({ Name = "PoolSplash", Size = Vector3.one * s, CFrame = CFrame.new(at + Vector3.new(0, s / 4, 0)) * A(rs:NextNumber(0, 1), rs:NextNumber(0, 6), rs:NextNumber(0, 1)),
				Color = C(215, 245, 255), Material = Enum.Material.Glass, Transparency = 0.1, CastShadow = false, Parent = m })
		elseif style.Splash == "Crust" then
			deco({ Name = "PoolSplash", Size = Vector3.new(rs:NextNumber(1.5, 3), 0.3, rs:NextNumber(1.5, 3)), CFrame = CFrame.new(at) * A(0, rs:NextNumber(0, 6), 0),
				Color = C(55, 38, 34), CastShadow = false, Parent = m })
		else
			deco({ Name = "PoolSplash", Shape = Enum.PartType.Ball, Size = Vector3.one * rs:NextNumber(1, 1.6), CFrame = CFrame.new(at + Vector3.new(0, 1.5, 0)),
				Color = w.CascadeColor, Material = Enum.Material.Neon, CastShadow = false, Parent = m })
		end
	end
	if w.Cascade == "Water" or w.Cascade == "Lava" then loopSound(pool, w.Cascade == "Water" and "Waterfall" or "LavaFall", 0.7, 140) end
	if style.Particles then
		local e = Instance.new("ParticleEmitter")
		e.Name = style.Particles; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.LightInfluence = 0
		e.Rate = 10; e.Lifetime = NumberRange.new(1, 2.5); e.Speed = NumberRange.new(2, 5); e.SpreadAngle = Vector2.new(40, 40)
		e.Size = NumberSequence.new(style.Particles == "Mist" and 1.2 or 0.4, 0)
		e.Color = ColorSequence.new(style.Particles == "Mist" and C(240, 250, 255) or w.CascadeColor)
		e.LightEmission = style.Particles == "Mist" and 0 or 1
		e.Acceleration = Vector3.new(0, style.Particles == "Mist" and 0.5 or 2, 0); e.EmissionDirection = Enum.NormalId.Right
		e.Parent = pool
	end
	return m
end

-- Each area's two builds set into its canyon walls (Config.Themes[k].Wall.Builds: the first stands on the ground, the
-- second up the face), taking turns along each wall and across from each other: hobbit doors and cottage balconies,
-- mine entrances and log cabins, ice caves and brainrots frozen in ice, dragon-lair gates and dragon skulls, temple
-- fronts and golden wings. Each stands on a slab of the rock it is set into, faces the path, keeps clear of the falls
-- and the odds boards, and no piece's middle passes the wall design's line (hw - 6); the wall dressing it lands on
-- makes way. Pieces are given in the build's own frame: x along the wall, y up from its foot, z out of the rock.
-- Its own random stream, so nothing else on the map moves.
local brng = Random.new(23)
local V = Vector3.new
local WOOD, DARK, STONE, WARM = C(150, 100, 60), C(95, 62, 38), C(165, 160, 150), C(255, 220, 140)
local GOLD, SNOW, ICE = C(255, 205, 90), C(248, 251, 255), C(225, 245, 255)
local ROUND = A(0, rad(90), 0) -- a cylinder's axis (its X) out of the rock
local function mix(base, extra)
	local t = table.clone(base)
	for key, v in pairs(extra) do t[key] = v end
	return t
end
local function smoke(p)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Smoke"; e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Rate = 1.5; e.Lifetime = NumberRange.new(3, 5)
	e.Speed = NumberRange.new(1.5, 2.5); e.SpreadAngle = Vector2.new(12, 12); e.EmissionDirection = Enum.NormalId.Top
	e.Size = NumberSequence.new(1, 3.5); e.Transparency = NumberSequence.new(0.35, 1); e.Color = ColorSequence.new(C(215, 215, 215)); e.Parent = p
end
-- width along the wall, height, foot over the ground, and how far out of the rock its pieces' middles reach; builders
-- draw at these sizes and every build stands S times as big (the foot's height over the ground is not scaled)
local S = 1.5
local BUILD = {
	HobbitDoor = { 13, 13, 0, 1.5 }, Balcony = { 15, 11, 24, 6.2 },
	MineEntrance = { 12, 11, 0, 5 }, LogCabin = { 15, 10, 24, 5.4 },
	IceCave = { 13, 11, 0, 2.6 }, FrozenBrainrot = { 10, 10, 22, 5.3 },
	LairGate = { 15, 13, 0, 1.6 }, DragonSkull = { 12, 12, 24, 6.7 },
	TempleFront = { 16, 15, 0, 3.3 }, GoldWings = { 22, 12, 26, 0.8 },
}
local BUILDS = {}
-- a round green door under a turf overhang, two lit round windows over flower boxes, a chimney puffing smoke
function BUILDS.HobbitDoor(b, w, theme)
	b.put({ Name = "DoorStep", Size = V(9, 3, 3), At = V(0, -1.2, 1.5), Color = STONE })
	b.put({ Name = "DoorStep", Size = V(7, 1, 1.8), At = V(0, 0.8, 0.9), Color = STONE })
	b.put({ Name = "DoorFrame", Shape = Enum.PartType.Cylinder, Size = V(0.8, 8.6, 8.6), At = V(0, 4.8, 0.4), Turn = ROUND, Color = WOOD })
	b.put({ Name = "Door", Shape = Enum.PartType.Cylinder, Size = V(0.6, 7, 7), At = V(0, 4.8, 0.9), Turn = ROUND, Color = C(70, 150, 60) })
	for _, x in ipairs({ -1.6, 1.6 }) do b.put({ Name = "DoorPlank", Size = V(0.25, 6.2, 0.2), At = V(x, 4.8, 1.25), Color = C(50, 115, 45) }) end
	b.put({ Name = "DoorKnob", Shape = Enum.PartType.Ball, Size = V(0.8, 0.8, 0.8), At = V(2.4, 4.8, 1.4), Color = GOLD })
	for _, x in ipairs({ -5, 5 }) do
		b.put({ Name = "WindowFrame", Shape = Enum.PartType.Cylinder, Size = V(0.6, 3.4, 3.4), At = V(x, 8.6, 0.3), Turn = ROUND, Color = WOOD })
		b.put({ Name = "Window", Shape = Enum.PartType.Cylinder, Size = V(0.4, 2.6, 2.6), At = V(x, 8.6, 0.55), Turn = ROUND, Color = WARM, Material = Enum.Material.Neon })
		b.put({ Name = "FlowerBox", Size = V(3.4, 0.9, 1.4), At = V(x, 6.4, 0.7), Color = DARK })
		for i, c in ipairs({ w.Accent, C(255, 220, 80), C(255, 90, 90) }) do
			b.put({ Name = "Flower", Shape = Enum.PartType.Ball, Size = V(0.9, 0.9, 0.9), At = V(x + (i - 2) * 1.05, 7.1, 0.8), Color = c })
		end
	end
	b.put({ Name = "Turf", Size = V(13, 1.2, 2.6), At = V(0, 11.6, 1.1), Color = theme.Grass })
	b.put({ Name = "Chimney", Size = V(1.6, 3.6, 1.6), At = V(3.6, 13.4, 0.6), Color = STONE })
	smoke(b.put({ Name = "ChimneyTop", Size = V(1.9, 0.5, 1.9), At = V(3.6, 15.4, 0.6), Color = C(90, 85, 80) }))
end
-- a cottage on a wooden balcony up the face: struts under it, a railing, a lit window, a red roof, flower pots, and a
-- rope ladder hanging down the rock to the ground
function BUILDS.Balcony(b, w, theme)
	b.put({ Name = "Deck", Size = V(15, 1, 6.6), At = V(0, 0, 3.3), Color = WOOD })
	for _, x in ipairs({ -5.5, 5.5 }) do b.span({ Name = "Strut", Size = V(0.9, 0.9, 0), Color = DARK }, V(x, -6, 0), V(x, -0.5, 5.8)) end
	b.put({ Name = "Rail", Size = V(15, 0.4, 0.4), At = V(0, 2.6, 6.2), Color = DARK })
	for _, x in ipairs({ -7.3, -2.4, 2.4, 7.3 }) do b.put({ Name = "RailPost", Size = V(0.45, 2.2, 0.45), At = V(x, 1.5, 6.2), Color = DARK }) end
	for _, x in ipairs({ -7.3, 7.3 }) do b.put({ Name = "Rail", Size = V(0.4, 0.4, 6.2), At = V(x, 2.6, 3.1), Color = DARK }) end
	b.put({ Name = "Cottage", Size = V(9, 5.6, 3.8), At = V(-1.5, 3.3, 1.9), Color = C(245, 235, 210) })
	b.span({ Name = "Roof", Size = V(10.6, 0.7, 0), Color = C(200, 75, 60) }, V(-1.5, 8.2, -0.4), V(-1.5, 6.3, 4.8))
	b.put({ Name = "CottageDoor", Size = V(1.8, 3.3, 0.3), At = V(-4.4, 2.15, 3.9), Color = DARK })
	b.put({ Name = "Window", Size = V(2.2, 1.8, 0.3), At = V(0.6, 3.7, 3.9), Color = WARM, Material = Enum.Material.Neon })
	for i, x in ipairs({ 4.4, 6 }) do
		b.put({ Name = "Pot", Size = V(1, 0.9, 1), At = V(x, 0.95, 5.2), Color = C(190, 100, 60) })
		b.put({ Name = "Flower", Shape = Enum.PartType.Ball, Size = V(1.2, 1.2, 1.2), At = V(x, 1.9, 5.2), Color = i == 1 and w.Accent or C(255, 220, 80) })
	end
	local bottom = b.floor(6.8)
	for _, x in ipairs({ 6.2, 7.4 }) do b.put({ Name = "LadderRope", Size = V(0.25, -0.5 - bottom, 0.25), At = V(x, (bottom - 0.5) / 2, 0.7), Color = C(190, 165, 120) }) end
	for y = -1.7, bottom + 1, -2.4 do b.put({ Name = "LadderRung", Size = V(1.5, 0.3, 0.3), At = V(6.8, y, 0.7), Color = WOOD }) end
end
-- a timber-framed mine shaft into the rock under a MINE board and a lantern, rails running out of it under a cart of
-- gold ore
function BUILDS.MineEntrance(b, w, theme)
	b.put({ Name = "MineShaft", Size = V(6.6, 7.8, 0.4), At = V(0, 3.4, 0.2), Color = C(20, 14, 10) })
	for _, x in ipairs({ -3.9, 3.9 }) do
		b.put({ Name = "MinePost", Size = V(1.3, 9.4, 1.3), At = V(x, 3.5, 0.9), Color = DARK })
		b.span({ Name = "MineBrace", Size = V(0.7, 0.7, 0), Color = DARK }, V(x, 5.8, 1.1), V(x * 0.5, 7.9, 1.1))
	end
	b.put({ Name = "MineBeam", Size = V(10.6, 1.4, 1.6), At = V(0, 8.6, 1), Color = DARK })
	surfaceText(b.put({ Name = "MineBoard", Size = V(4.6, 1.6, 0.3), At = V(0, 10.1, 1.1), Color = WOOD }), Enum.NormalId.Front, "MINE", C(255, 225, 150))
	b.put({ Name = "LanternRope", Size = V(0.2, 1.1, 0.2), At = V(2.6, 7.35, 1.6), Color = C(60, 50, 40) })
	b.put({ Name = "Lantern", Size = V(0.9, 1.1, 0.9), At = V(2.6, 6.25, 1.6), Color = C(255, 190, 90), Material = Enum.Material.Neon })
	for _, x in ipairs({ -1.2, 1.2 }) do b.put({ Name = "Rail", Size = V(0.3, 0.3, 5.4), At = V(x, 0.15, 2.7), Color = C(125, 125, 130) }) end
	for _, z in ipairs({ 0.7, 2.2, 3.7, 5 }) do b.put({ Name = "Sleeper", Size = V(3.4, 0.25, 0.6), At = V(0, 0.02, z), Color = DARK }) end
	b.put({ Name = "Cart", Size = V(3.2, 1.7, 2.6), At = V(0, 1.45, 3.4), Color = C(100, 100, 105) })
	b.put({ Name = "CartRim", Size = V(3.5, 0.35, 2.9), At = V(0, 2.4, 3.4), Color = C(70, 70, 75) })
	for i, c in ipairs({ GOLD, C(255, 235, 130), C(150, 150, 155) }) do
		b.put({ Name = "Ore", Shape = Enum.PartType.Ball, Size = V(1.2, 1.2, 1.2), At = V((i - 2) * 0.9, 2.7, 3.4 + (i % 2 - 0.5) * 0.6), Color = c })
	end
	for _, x in ipairs({ -1.25, 1.25 }) do
		for _, z in ipairs({ 2.6, 4.2 }) do b.put({ Name = "Wheel", Shape = Enum.PartType.Cylinder, Size = V(0.4, 1, 1), At = V(x, 0.6, z), Color = C(50, 50, 55) }) end
	end
end
-- a log cabin on a plank deck up the face: stacked log walls, a lit window, a mossy roof, a stone chimney puffing
-- smoke, and a crate hanging from a hoist
function BUILDS.LogCabin(b, w, theme)
	b.put({ Name = "Deck", Size = V(14, 1, 5.6), At = V(0, 0, 2.8), Color = WOOD })
	for _, x in ipairs({ -5, 5 }) do b.span({ Name = "Strut", Size = V(0.9, 0.9, 0), Color = DARK }, V(x, -5.5, 0), V(x, -0.5, 4.8)) end
	for i = 0, 2 do -- the front wall and both ends in stacked logs
		local y = 1.35 + i * 1.6
		b.put({ Name = "CabinLog", Shape = Enum.PartType.Cylinder, Size = V(9.6, 1.7, 1.7), At = V(0, y, 3.4), Color = C(125, 82, 48) })
		for _, x in ipairs({ -4.4, 4.4 }) do
			b.put({ Name = "CabinLog", Shape = Enum.PartType.Cylinder, Size = V(3.6, 1.6, 1.6), At = V(x, y + 0.15, 1.6), Turn = ROUND, Color = C(115, 75, 44) })
		end
	end
	b.put({ Name = "CabinDoor", Size = V(1.8, 3.3, 0.3), At = V(-2.2, 2.15, 4.35), Color = DARK })
	b.put({ Name = "Window", Size = V(1.9, 1.5, 0.3), At = V(2, 3.3, 4.35), Color = WARM, Material = Enum.Material.Neon })
	b.span({ Name = "Roof", Size = V(11, 0.8, 0), Color = C(85, 58, 38) }, V(0, 7.6, -0.4), V(0, 5.6, 5))
	b.span({ Name = "RoofMoss", Size = V(10.2, 0.4, 0), Color = w.Ledge }, V(0, 8.1, -0.2), V(0, 6.15, 4.6))
	b.put({ Name = "Chimney", Size = V(1.4, 4, 1.4), At = V(3.2, 7.4, 1), Color = STONE })
	smoke(b.put({ Name = "ChimneyTop", Size = V(1.7, 0.5, 1.7), At = V(3.2, 9.5, 1), Color = C(90, 85, 80) }))
	b.span({ Name = "HoistArm", Size = V(0.6, 0.6, 0), Color = DARK }, V(-7.6, 3.6, 0), V(-7.6, 3.6, 5.4))
	b.put({ Name = "HoistRope", Size = V(0.2, 6, 0.2), At = V(-7.6, 0.6, 5.1), Color = C(190, 165, 120) })
	b.put({ Name = "Crate", Size = V(1.8, 1.8, 1.8), At = V(-7.6, -3.2, 5.1), Color = WOOD })
end
-- a cave mouth glowing deep blue, framed in chunky ice under a row of icicles, snow drifted at its foot and piled on top
function BUILDS.IceCave(b, w, theme)
	b.put({ Name = "CaveMouth", Size = V(7.4, 7.6, 0.4), At = V(0, 3.2, 0.2), Color = C(20, 40, 75) })
	b.put({ Name = "CaveGlow", Size = V(4.2, 4.6, 0.3), At = V(0, 2.6, 0.35), Color = C(110, 210, 255), Material = Enum.Material.Neon, Transparency = 0.25 })
	local ice = { Name = "CaveIce", Material = Enum.Material.Glass, Transparency = 0.15 }
	for _, s in ipairs({ -1, 1 }) do
		for _, c in ipairs({ { 4.6, 1.2, 2.4, 3.6 }, { 4.5, 4.4, 2.6, 3.2 }, { 3.7, 7.2, 2.8, 2.8 } }) do
			b.put(mix(ice, { Size = V(c[3], c[4], 2.2), At = V(s * c[1], c[2], 0.9), Turn = A(0, 0, rad(brng:NextNumber(-12, 12))),
				Color = w.FeatureColor:Lerp(C(255, 255, 255), brng:NextNumber(0.2, 0.5)) }))
		end
	end
	for _, c in ipairs({ { -1.4, 3.6 }, { 1.7, 3.8 } }) do
		b.put(mix(ice, { Size = V(c[2], 2.4, 2.4), At = V(c[1], 8.6, 0.9), Turn = A(0, 0, rad(brng:NextNumber(-8, 8))), Color = w.FeatureColor:Lerp(C(255, 255, 255), 0.35) }))
	end
	for _, x in ipairs({ -2.5, -0.8, 0.9, 2.6 }) do
		local h = brng:NextNumber(1.6, 3)
		b.put(mix(ice, { Name = "Icicle", Size = V(0.8, h, 0.8), At = V(x, 7.4 - h / 2, 1.4), Color = ICE }))
		b.put(mix(ice, { Name = "Icicle", Size = V(0.4, 0.8, 0.4), At = V(x, 7 - h, 1.4), Color = ICE }))
	end
	for _, c in ipairs({ { -3.6, 0.1, 1.8, 4.2 }, { 3.8, 0, 1.6, 3.6 }, { 0.2, -0.3, 2.6, 4.8 } }) do -- drifts at its foot
		b.put({ Name = "Drift", Shape = Enum.PartType.Ball, Size = V(c[4], 1.6, c[4] * 0.7), At = V(c[1], b.floor(c[1]) + c[2], c[3]), Color = SNOW })
	end
	b.put({ Name = "SnowCap", Size = V(10.5, 1.2, 2.8), At = V(0, 10.2, 1), Color = SNOW })
end
-- a brainrot frozen solid in a block of ice half sunk into the rock, snow on top and icicles under it
function BUILDS.FrozenBrainrot(b, w, theme)
	b.put({ Name = "IceBlock", Size = V(9, 9, 6.6), At = V(0, 4.5, 2.3), Color = C(175, 225, 255), Material = Enum.Material.Glass, Transparency = 0.45 })
	b.put({ Name = "SnowCap", Size = V(9.6, 1, 7.2), At = V(0, 9.3, 2.3), Color = SNOW })
	for _, x in ipairs({ -3, -0.6, 2.2 }) do
		local h = brng:NextNumber(1.4, 2.6)
		b.put({ Name = "Icicle", Size = V(0.8, h, 0.8), At = V(x, -h / 2, 5.2), Color = ICE, Material = Enum.Material.Glass, Transparency = 0.1 })
	end
	local all = RS:FindFirstChild("Brainrots") and RS.Brainrots:GetChildren() or {}
	if #all == 0 then return end
	local r = all[brng:NextInteger(1, #all)]:Clone()
	local _, size = r:GetBoundingBox()
	r:ScaleTo(r:GetScale() * 5.5 * S / math.max(size.X, size.Y, size.Z))
	-- its middle in the block's, its front (+Z, as on the plots) toward the path, a little askew: frozen mid-pose
	local cf = r:GetBoundingBox()
	local offset = r:GetPivot():ToObjectSpace(cf)
	r:PivotTo(b.at(0, 4.5, 2.3, A(0, math.pi + rad(brng:NextNumber(-20, 20)), rad(brng:NextNumber(-12, 12)))) * offset:Inverse())
	for _, d in ipairs(r:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true; d.CanCollide = false; d.CanTouch = false; d.CanQuery = false; d.CastShadow = false
			if d.Material ~= Enum.Material.Neon then d.Material = Enum.Material.SmoothPlastic end -- (a foil shine is lost in the ice)
			CS:AddTag(d, "NoStuds") -- its pixel face stays readable
		end
	end
	r.Parent = b.m
end
-- an iron gate into the dragon's lair with a glowing seam, an obsidian frame crowned with glowing-tipped spikes, and a
-- fire bowl on each side
function BUILDS.LairGate(b, w, theme)
	local IRON, OBSIDIAN = C(45, 40, 42), C(30, 24, 28)
	for _, x in ipairs({ -1.75, 1.75 }) do b.put({ Name = "GateDoor", Size = V(3.4, 8.4, 0.6), At = V(x, 4.2, 0.4), Color = IRON }) end
	b.put({ Name = "GateSeam", Size = V(0.3, 8.4, 0.2), At = V(0, 4.2, 0.8), Color = w.FeatureColor, Material = Enum.Material.Neon })
	for _, y in ipairs({ 2.2, 6.2 }) do b.put({ Name = "GateBand", Size = V(7.2, 0.5, 0.3), At = V(0, y, 0.85), Color = C(75, 70, 72) }) end
	for _, x in ipairs({ -4.4, 4.4 }) do b.put({ Name = "GatePillar", Size = V(1.8, 11, 1.8), At = V(x, 4.5, 0.7), Color = OBSIDIAN }) end
	b.put({ Name = "GateLintel", Size = V(10.8, 1.8, 2), At = V(0, 9.9, 0.8), Color = OBSIDIAN })
	for _, s in ipairs({ { -3.2, -0.8, 3.2 }, { 0, 0, 4.2 }, { 3.2, 0.8, 3.2 } }) do
		local tip = V(s[1] + s[2], 10.6 + s[3], 0.8)
		b.span({ Name = "Spike", Size = V(1, 1, 0), Color = OBSIDIAN }, V(s[1], 10.6, 0.8), tip)
		b.put({ Name = "SpikeTip", Shape = Enum.PartType.Ball, Size = V(0.8, 0.8, 0.8), At = tip, Color = w.FeatureColor, Material = Enum.Material.Neon })
	end
	for _, x in ipairs({ -6.4, 6.4 }) do
		local f = b.floor(x) - 0.3
		b.put({ Name = "BrazierStand", Size = V(1.2, 3.2 - f, 1.2), At = V(x, (3.2 + f) / 2, 1.2), Color = OBSIDIAN })
		b.put({ Name = "Brazier", Size = V(2.2, 0.7, 2.2), At = V(x, 3.4, 1.2), Color = IRON })
		b.put({ Name = "Flame", Shape = Enum.PartType.Ball, Size = V(1.5, 1.5, 1.5), At = V(x, 4.1, 1.2), Color = w.FeatureColor, Material = Enum.Material.Neon })
		b.put({ Name = "Flame", Shape = Enum.PartType.Ball, Size = V(0.8, 0.8, 0.8), At = V(x, 4.8, 1.2), Color = w.Accent, Material = Enum.Material.Neon })
	end
end
-- a dragon's skull bursting out of the rock: bone cranium and snout, glowing eyes, curling horns, and fangs in an open
-- jaw drooling lava
function BUILDS.DragonSkull(b, w, theme)
	local BONE, SHADE, HOLE = C(228, 218, 195), C(200, 188, 165), C(35, 22, 22)
	b.put({ Name = "Skull", Size = V(8, 6, 5), At = V(0, 6, 0.5), Color = BONE })
	b.put({ Name = "Brow", Size = V(8.4, 1.2, 1.4), At = V(0, 7.6, 3.2), Color = SHADE })
	for _, x in ipairs({ -2, 2 }) do
		b.put({ Name = "EyeSocket", Size = V(2, 1.6, 0.4), At = V(x, 6.4, 3.05), Color = HOLE })
		b.put({ Name = "Eye", Size = V(1, 0.8, 0.3), At = V(x, 6.4, 3.25), Color = w.FeatureColor, Material = Enum.Material.Neon })
	end
	b.put({ Name = "Snout", Size = V(5, 2.6, 4), At = V(0, 4.6, 4.6), Color = BONE })
	for _, x in ipairs({ -1, 1 }) do b.put({ Name = "Nostril", Size = V(0.7, 0.5, 0.3), At = V(x, 5.3, 6.65), Color = HOLE }) end
	b.span({ Name = "Jaw", Size = V(4.6, 1.2, 0), Color = SHADE }, V(0, 2.6, 2.4), V(0, 1.6, 6.4))
	for _, x in ipairs({ -1.7, -0.6, 0.6, 1.7 }) do b.put({ Name = "Fang", Size = V(0.6, 1.3, 0.6), At = V(x, 2.85, 6.1), Color = C(250, 248, 240) }) end
	for _, s in ipairs({ -1, 1 }) do -- horns curling up and back into the rock
		local pts = { V(s * 3.4, 8.6, 1.6), V(s * 4.6, 10.6, 0.8), V(s * 5.3, 12.2, -0.4), V(s * 5, 13.4, -1.6) }
		for i = 1, 3 do b.span({ Name = "Horn", Size = V(1.5 - i * 0.3, 1.5 - i * 0.3, 0), Color = C(70, 58, 55) }, pts[i], pts[i + 1]) end
	end
	for _, x in ipairs({ -1.2, 0.3, 1.5 }) do
		local h = brng:NextNumber(1.2, 2.6)
		b.put({ Name = "Drool", Size = V(0.5, h, 0.5), At = V(x, 1.5 - h / 2, 5.6), Color = w.FeatureColor, Material = Enum.Material.Neon })
	end
end
-- a temple front cut into the cliff: marble steps, four columns with gold bases and capitals, a golden door with a
-- glowing seam, and a stepped pediment around a golden sun
function BUILDS.TempleFront(b, w, theme)
	local MARBLE = w.FeatureColor
	b.put({ Name = "TempleStep", Size = V(16, 4, 5.2), At = V(0, -1.5, 2.6), Color = MARBLE })
	b.put({ Name = "TempleStep", Size = V(14, 1, 3.8), At = V(0, 1, 1.9), Color = MARBLE })
	b.put({ Name = "TempleStep", Size = V(12, 1, 2.6), At = V(0, 2, 1.3), Color = MARBLE })
	b.put({ Name = "TempleWall", Size = V(11.5, 9.5, 0.6), At = V(0, 7.25, 0.3), Color = MARBLE:Lerp(C(0, 0, 0), 0.08) })
	b.put({ Name = "TempleDoor", Size = V(3.6, 6, 0.3), At = V(0, 5.5, 0.7), Color = GOLD })
	b.put({ Name = "TempleSeam", Size = V(0.2, 6, 0.2), At = V(0, 5.5, 0.9), Color = w.CascadeColor, Material = Enum.Material.Neon })
	for _, x in ipairs({ -6, -2.8, 2.8, 6 }) do
		b.put({ Name = "Column", Shape = Enum.PartType.Cylinder, Size = V(8.4, 1.6, 1.6), At = V(x, 7.3, 2.4), Turn = A(0, 0, rad(90)), Color = MARBLE })
		for _, y in ipairs({ 2.8, 11.8 }) do b.put({ Name = "ColumnGold", Size = V(2.1, 0.6, 2.1), At = V(x, y, 2.4), Color = GOLD }) end
	end
	b.put({ Name = "Entablature", Size = V(14.6, 1.4, 3.4), At = V(0, 12.8, 1.7), Color = MARBLE })
	b.put({ Name = "Frieze", Size = V(14.7, 0.4, 0.2), At = V(0, 12.6, 3.45), Color = GOLD })
	for i, s in ipairs({ { 13, 3.2 }, { 9, 3 }, { 5, 2.8 } }) do
		b.put({ Name = "Pediment", Size = V(s[1], 1, s[2]), At = V(0, 13 + i, s[2] / 2), Color = MARBLE })
	end
	b.put({ Name = "TempleSun", Shape = Enum.PartType.Cylinder, Size = V(0.3, 1.8, 1.8), At = V(0, 14.6, 3.3), Turn = ROUND, Color = GOLD })
end
-- golden wings spread across the face from a glowing halo round a gold sun, three rows of feathers a side, gold tips
function BUILDS.GoldWings(b, w, theme)
	b.put({ Name = "Halo", Shape = Enum.PartType.Cylinder, Size = V(0.3, 6, 6), At = V(0, 6, 0.2), Turn = ROUND, Color = GOLD, Material = Enum.Material.Neon })
	b.put({ Name = "HaloInner", Shape = Enum.PartType.Cylinder, Size = V(0.3, 4.4, 4.4), At = V(0, 6, 0.4), Turn = ROUND, Color = w.FeatureColor })
	b.put({ Name = "Sun", Shape = Enum.PartType.Cylinder, Size = V(0.4, 2.4, 2.4), At = V(0, 6, 0.65), Turn = ROUND, Color = GOLD })
	for _, s in ipairs({ -1, 1 }) do
		for row = 0, 2 do -- the top row lifts, the lower ones droop
			for f = 0, 2 do
				local len, ang = 6.5 - row * 1.4 - f * 0.3, rad(28 - row * 22 - f * 7)
				local base = V(s * (3 + f * 1.6), 7.2 - row * 1.9, 0.5)
				local tip = base + V(s * math.cos(ang) * len, math.sin(ang) * len, 0)
				b.span({ Name = "Feather", Size = V(0.5, 2, 0), Color = w.FeatureColor }, base, tip)
				b.put({ Name = "FeatherTip", Size = V(2, 2, 0.55), At = tip, Turn = A(0, 0, s * ang), Color = GOLD })
			end
		end
	end
end
-- the build `name` near distance d along a canyon wall (`on`, see the loop below), in area k; `avoid(z, width)` says
-- where it must not stand. One up the face may reach further over the path (hw - 12) than one on the ground (hw - 6).
local function build(on, d, k, name, avoid)
	local W, H, up, out = table.unpack(BUILD[name])
	W, H, out = W * S, H * S, out * S
	-- the spot within 12 studs where the rock stands furthest back over the build's face
	local best, back
	for _, s in ipairs({ 0, -6, 6, -12, 12 }) do
		if avoid(on.at(d + s).Y, W) then continue end
		local most = -math.huge
		for _, fx in ipairs({ -0.45, 0, 0.45 }) do
			for _, fy in ipairs({ 0.05, 0.5, 0.95 }) do
				local q = on.at(d + s + fx * W)
				local pos = on.rock(d + s + fx * W, Util.TrackY(q.Y) + up + fy * H)
				if pos then most = math.max(most, Vector3.new(pos.X - q.X, 0, pos.Z - q.Y):Dot(on.inward)) end
			end
		end
		if most > -math.huge and (not back or most < back) then best, back = s, most end
	end
	if not best then return end
	-- set just in front of that rock, unless that would bring a piece's middle past its line: then into the rock
	local q = on.at(d + best)
	local reach = up > 0 and hw - 12 or hw - 6
	local P = Vector3.new(q.X, Util.TrackY(q.Y) + up, q.Y) + on.inward * math.min(back + 0.3, math.abs(q.X - M.TrackX) - (reach + 0.3) - out)
	local F = CFrame.lookAt(P, P + on.inward)
	local foot = up > 0 and -7 or -3 -- (builder units) the slab reaches under a build up the face, for its struts
	local function inside(p, pad, front)
		local l = F:PointToObjectSpace(p)
		return math.abs(l.X) < W / 2 + pad and l.Y > foot * S - 1 and l.Y < H + 3 + pad and l.Z > -(front or out + 5) and l.Z < 14
	end
	for _, x in ipairs(design:GetDescendants()) do -- (rock strata stay: its slab covers them)
		if x:IsA("BasePart") and x.Name ~= "Strata" and not x:FindFirstAncestor("Cascade") and not x:FindFirstAncestor("WallBuild") and inside(x.Position, 1) then
			x:Destroy()
		end
	end
	for _, x in ipairs(stadium:GetDescendants()) do -- (nothing stands in front of a door or a gate either)
		if x:IsA("Model") and x:GetAttribute("Decor") and not x:GetAttribute("OnWall") and inside(x:GetPivot().Position, 3, up > 0 and out + 5 or 16) then
			x:Destroy()
		elseif x:IsA("BasePart") and (x.Name == "Lantern" or x.Name == "LanternPost") and inside(x.Position, 1) then
			x:Destroy()
		end
	end
	local m = Instance.new("Model"); m.Name = "WallBuild"; m:SetAttribute("Style", name); m.Parent = design
	local b = { m = m }
	function b.at(x, y, z, turn) return F * CFrame.new(x * S, y * S, -z * S) * (turn or CFrame.identity) end
	function b.put(props) -- a piece at At, turned by Turn
		local at = props.At
		props.CFrame, props.Size = b.at(at.X, at.Y, at.Z, props.Turn), props.Size * S
		props.At, props.Turn, props.CastShadow, props.Parent = nil, nil, false, m
		return deco(props)
	end
	function b.span(props, p0, p1) -- a piece from p0 to p1, Size.Z long
		local w0, w1 = b.at(p0.X, p0.Y, p0.Z).Position, b.at(p1.X, p1.Y, p1.Z).Position
		props.Size = Vector3.new(props.Size.X * S, props.Size.Y * S, (w1 - w0).Magnitude)
		props.CFrame, props.CastShadow, props.Parent = CFrame.lookAt((w0 + w1) / 2, w1), false, m
		return deco(props)
	end
	function b.floor(x) return (Util.TrackY(b.at(x, 0, 0).Z) - P.Y) / S end -- the ground's height at x along the wall
	-- the slab of rock it is set into, in that rock's colour, with a chunk on top so it doesn't read as a box
	local _, _, rock = on.rock(d + best, P.Y + H / 2)
	local colour = rock and rock.Color or Config.Themes[k].Wall.Bands[2]
	W, H = W / S, H / S -- (back to builder units)
	b.put({ Name = "BuildRock", Size = V(W + 2, H + 1 - foot, 8), At = V(0, (H + 1 + foot) / 2, -4), Color = colour })
	b.put({ Name = "BuildRock", Size = V(W * 0.45, 3, 6), At = V(brng:NextNumber(-0.25, 0.25) * W, H + 1.5, -3), Turn = A(0, 0, rad(brng:NextNumber(-8, 8))), Color = colour })
	BUILDS[name](b, Config.Themes[k].Wall, Config.Themes[k])
end
for i, a in ipairs(WALL_LOOP) do
	local b = WALL_LOOP[i % #WALL_LOOP + 1]
	local len = (b - a).Magnitude
	local inward = Vector3.new((b - a).Unit.Y, 0, -(b - a).Unit.X)
	local on = { inward = inward }
	function on.at(d) return a:Lerp(b, math.clamp(d, 0, len) / len) end -- the wall's line at distance d (x, z)
	-- the rock face at distance d along this stretch of wall, height y (nil where a ray finds no cliff)
	function on.rock(d, y)
		local q = a:Lerp(b, math.clamp(d, 0, len) / len)
		local r = workspace:Raycast(Vector3.new(q.X, y, q.Y) + inward * 30, -inward * 45, rayWall)
		if r and r.Instance.Name == "Cliff" then return r.Position, r.Normal, r.Instance end
	end
	-- a piece set on the rock at (d, y), its front facing out of the cliff `out` studs off it, then turned by `extra`
	function on.stick(props, d, y, out, extra)
		local pos, n = on.rock(d, y)
		if not pos then return end
		props.CFrame = CFrame.lookAt(pos + n * out, pos + n * (out + 1)) * (extra or CFrame.identity)
		props.CastShadow = false; props.Parent = design
		return deco(props)
	end
	local d = wrng:NextNumber(3, 8)
	while d < len - 3 do
		local q = a:Lerp(b, d / len)
		local theme = zoneTheme(q.X, q.Y) or Config.Themes[1]
		local w = theme.Wall
		FEATURES[w.Feature](on, d, Util.TrackY(q.Y), wallHeight(q.Y), w, theme)
		d += SPACING[w.Feature] * wrng:NextNumber(0.7, 1.3)
	end
	d = wrng:NextNumber(10, 20)
	while d < len - 6 do
		local q = a:Lerp(b, d / len)
		ledge(on, d, Util.TrackY(q.Y), (zoneTheme(q.X, q.Y) or Config.Themes[1]).Wall)
		d += 36 * wrng:NextNumber(0.75, 1.25)
	end
	-- a canyon side (it runs up the mountain): one cascade per area, somewhere near the middle of its stretch, then four
	-- spots per area taking turns between its two builds, the ground one across from the one up the face
	local along = (b - a).Unit
	if math.abs(along.X) < 1e-3 and math.min(a.Y, b.Y) < M.FootZ - M.ZoneLength then
		local falls = {}
		for k = 1, NW do
			local z = Util.ZoneCenterZ(k) + wrng:NextNumber(-40, 40)
			local dk = (Vector2.new(a.X, z) - a):Dot(along)
			if dk > 0 and dk < len then
				cascade(on, dk, Util.TrackY(z), wallHeight(z), Config.Themes[k].Wall)
				table.insert(falls, z)
			end
		end
		local left = inward.X > 0 -- (the odds boards hang on the left wall)
		local function avoid(z, width)
			for _, f in ipairs(falls) do
				if math.abs(z - f) < width / 2 + 14 then return true end
			end
			local k = Util.WorldAt(Vector3.new(0, 0, z))
			return left and k > 0 and math.abs(z - (signZ(k) - 14)) < width / 2 + 9
		end
		for k = 1, NW do
			local set = Config.Themes[k].Wall.Builds
			for s = 1, 4 do
				local z = zoneStart(k) - (s - 0.5) * M.ZoneLength / 4 + brng:NextNumber(-6, 6)
				build(on, (Vector2.new(a.X, z) - a):Dot(along), k, set[(s + (left and 0 or 1)) % 2 + 1], avoid)
			end
		end
	end
end

---------------------------------------------------------------- PLOTS
-- Six 30 x 35 plots. Each floor holds 10 spots in two columns of five running front to back. Floors 2 and 3 stand
-- over the spots and are built hidden; Plots.Refresh shows the ones the owner bought (ShownTransparency).
-- Ramp 2 climbs the right strip from the front to landing 2 at the back; from there floor 2 is one step left.
-- Floor 3 adds a landing on the left strip at the back and ramp 3, which climbs it toward the front to landing 3.
local plots = Instance.new("Folder"); plots.Name = "Plots"; plots.Parent = workspace
local plotColors = { C(255, 220, 220), C(220, 240, 255), C(220, 255, 225), C(255, 245, 210), C(240, 225, 255), C(255, 230, 245) }
local PW, PD, PZ0 = 30, 35, 0
local DECK = { 14.5, 28.5 } -- platform centres of floors 2 and 3 (tops at +0.5)
local SLOT_Y = { 1.1, 15.1, 29.1 }
local brown, white = C(120, 85, 60), C(250, 250, 250)
-- Garden Cottage colours (the 3D mockup's)
local STONE, PATH, WOOD, WOOD_DARK = C(185, 182, 173), C(201, 196, 184), C(201, 143, 85), C(125, 80, 48)
local PICKET = C(253, 253, 247)
local BULBS = { C(255, 241, 168), C(255, 158, 196), C(158, 231, 255), C(198, 255, 158) }
local FLOWERS = { C(255, 107, 154), C(255, 210, 63), C(255, 255, 255), C(181, 123, 255), C(255, 138, 61) }
local function floorPart(props)
	local p = part(props)
	p:SetAttribute("ShownTransparency", p.Transparency)
	p.Transparency = 1; p.CanCollide = false; p.CanQuery = false
	return p
end
for i = 1, #plotColors do
	local cx = (i - (#plotColors + 1) / 2) * 46
	local plot = Instance.new("Model"); plot.Name = "Plot" .. i
	local floor = part({ Name = "Floor", Size = Vector3.new(PW, 1, PD), CFrame = CFrame.new(cx, 0.5, PZ0 + PD / 2), Color = plotColors[i], Parent = plot })
	for _, t in ipairs({ { Vector3.new(PW, 1.6, 1), Vector3.new(0, 0.8, -PD / 2) }, { Vector3.new(PW, 1.6, 1), Vector3.new(0, 0.8, PD / 2) },
		{ Vector3.new(1, 1.6, PD), Vector3.new(-PW / 2, 0.8, 0) }, { Vector3.new(1, 1.6, PD), Vector3.new(PW / 2, 0.8, 0) } }) do
		part({ Name = "Trim", Size = t[1], CFrame = floor.CFrame * CFrame.new(t[2]), Color = brown, Parent = plot })
	end
	-- entrance arch over the path: two posts with climbing leaves, a beam and a red two-tier cap, a pinwheel on top.
	-- The owner's sign hangs from the beam on two ropes and swings (Life); Plots writes the title into Label and the
	-- income into Income. High enough that walkers pass under the board.
	local AH, AZ = 12, PZ0 - 0.7
	local arch = Instance.new("Model"); arch.Name = "Arch"
	for _, s in ipairs({ -1, 1 }) do
		part({ Name = "ArchPost", Size = Vector3.new(1.2, AH, 1.2), CFrame = CFrame.new(cx + s * 5.8, AH / 2, AZ), Color = WOOD_DARK, Parent = arch })
		part({ Name = "ArchFoot", Size = Vector3.new(1.8, 0.6, 1.8), CFrame = CFrame.new(cx + s * 5.8, 0.3, AZ), Color = STONE, Parent = arch })
		for k = 0, 6 do
			deco({ Name = "Vine", Shape = Enum.PartType.Ball, Size = Vector3.one, Color = k % 3 == 2 and C(255, 143, 177) or C(73, 173, 76),
				CFrame = CFrame.new(cx + s * 5.8 + (k % 2 == 0 and -0.5 or 0.5), 1.6 + k * 1.5, AZ - 0.65), Parent = arch })
		end
	end
	part({ Name = "ArchBeam", Size = Vector3.new(13.6, 1.1, 1.6), CFrame = CFrame.new(cx, AH + 0.55, AZ), Color = WOOD_DARK, Parent = arch })
	part({ Name = "ArchRoof", Size = Vector3.new(14.4, 0.5, 2.4), CFrame = CFrame.new(cx, AH + 1.35, AZ), Color = C(232, 72, 63), Parent = arch })
	part({ Name = "ArchRoof", Size = Vector3.new(12.6, 0.5, 1.6), CFrame = CFrame.new(cx, AH + 1.85, AZ), Color = C(255, 107, 94), Parent = arch })
	deco({ Name = "PinwheelStick", Size = Vector3.new(0.25, 1.6, 0.25), CFrame = CFrame.new(cx, AH + 2.9, AZ), Color = WOOD_DARK, Parent = arch })
	arch.Parent = plot
	local hubCF = CFrame.new(cx, AH + 3.6, AZ - 0.25)
	local wheel = Instance.new("Model"); wheel.Name = "Pinwheel"
	for k, col in ipairs({ C(255, 107, 154), C(255, 210, 63), C(82, 214, 201), C(169, 139, 255) }) do
		deco({ Name = "Blade", Size = Vector3.new(0.55, 1.5, 0.08), CFrame = hubCF * A(0, 0, (k - 1) * math.pi / 2) * CFrame.new(0.25, 0.75, 0), Color = col, Parent = wheel })
	end
	deco({ Name = "Hub", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.4, CFrame = hubCF * CFrame.new(0, 0, -0.1), Color = C(255, 255, 255), Parent = wheel })
	wheel.WorldPivot = hubCF; wheel.Parent = plot
	lively(wheel, "Turn", 0, 2.2, { Pivot = hubCF })
	local hangCF = CFrame.new(cx, AH - 0.05, AZ)
	local sign = Instance.new("Model"); sign.Name = "Sign"
	for _, s in ipairs({ -1, 1 }) do
		deco({ Name = "Rope", Size = Vector3.new(0.14, 1.3, 0.14), CFrame = hangCF * CFrame.new(s * 3.2, -0.65, 0), Color = C(107, 74, 42), Parent = sign })
	end
	local board = deco({ Name = "Board", Size = Vector3.new(8.8, 3.4, 0.45), CFrame = hangCF * CFrame.new(0, -2.95, 0), Color = WOOD, Parent = sign })
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 50; g.LightInfluence = 0; g.Parent = board
	local panel = Instance.new("Frame"); panel.Size = UDim2.fromScale(1, 1); panel.BackgroundColor3 = C(247, 230, 198); panel.Parent = g
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0.14, 0)
	local edge = Instance.new("UIStroke"); edge.Color = C(255, 143, 177); edge.Thickness = 10; edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; edge.Parent = panel
	for _, l in ipairs({ { "Label", "Empty Base", 0.4, 0.52, C(255, 92, 147), C(90, 42, 18) }, { "Income", "", 0.79, 0.3, C(255, 201, 60), C(90, 58, 0) } }) do
		local t = Instance.new("TextLabel")
		t.Name = l[1]; t.Text = l[2]; t.BackgroundTransparency = 1; t.TextScaled = true; t.Font = Enum.Font.LuckiestGuy; t.TextColor3 = l[5]
		t.AnchorPoint = Vector2.new(0.5, 0.5); t.Position = UDim2.fromScale(0.5, l[3]); t.Size = UDim2.fromScale(0.9, l[4]); t.Parent = panel
		local st = Instance.new("UIStroke"); st.Color = l[6]; st.Thickness = 3; st.Parent = t
	end
	sign.WorldPivot = hangCF; sign.Parent = plot
	lively(sign, "Swing", 0.07, 3.2, { Pivot = hangCF })
	-- upgrades: a market stall in front of the plot, right of the way in: counter, posts, a red and white striped awning,
	-- the green board (UpgradeSign: Plots writes the next floor over its price) and a gold arrow spinning above it.
	-- UpgradeSign stays a direct child of the plot: Economy finds the plot as the sign's first Model ancestor.
	local stall = Instance.new("Folder"); stall.Name = "Stall"; stall.Parent = plot
	local SX, SZ = cx + 11, PZ0 - 4.6
	part({ Name = "Counter", Size = Vector3.new(4.8, 2.2, 2.2), CFrame = CFrame.new(SX, 1.1, SZ), Color = WOOD, Parent = stall })
	part({ Name = "CounterTop", Size = Vector3.new(5.2, 0.3, 2.6), CFrame = CFrame.new(SX, 2.35, SZ), Color = WOOD_DARK, Parent = stall })
	for _, dx in ipairs({ -2.3, 2.3 }) do
		for _, dz in ipairs({ -1, 1 }) do
			deco({ Name = "StallPost", Size = Vector3.new(0.3, 4.2, 0.3), CFrame = CFrame.new(SX + dx, 4.6, SZ + dz), Color = WOOD_DARK, Parent = stall })
		end
	end
	for k = 0, 5 do
		deco({ Name = "Awning", Size = Vector3.new(0.9, 0.25, 3.2), CFrame = CFrame.new(SX - 2.25 + k * 0.9, 6.85, SZ) * A(rad(-10), 0, 0),
			Color = k % 2 == 0 and C(255, 92, 122) or C(255, 255, 255), Parent = stall })
	end
	local up = part({ Name = "UpgradeSign", Size = Vector3.new(4.8, 1.7, 0.3), CFrame = CFrame.new(SX, 8.1, SZ + 0.4), Color = C(47, 158, 90),
		CanCollide = false, Parent = plot, Tags = { "PlotUpgrade" } })
	local upLabel = surfaceText(up, Enum.NormalId.Front, "UPGRADE PLOT", C(255, 255, 255))
	upLabel.RichText = true; upLabel.Font = Enum.Font.LuckiestGuy
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Upgrade Plot"; prompt.ObjectText = "UPGRADE PLOT"; prompt.HoldDuration = 0.3
	prompt.MaxActivationDistance = 10; prompt.RequiresLineOfSight = false; prompt.Parent = up
	local arrowCF = CFrame.new(SX, 9.9, SZ + 0.4)
	local arrow = Instance.new("Model"); arrow.Name = "Arrow"
	deco({ Name = "Head", Size = Vector3.new(1.1, 1.1, 0.3), CFrame = arrowCF * CFrame.new(0, 0.45, 0) * A(0, 0, math.pi / 4), Color = C(255, 210, 63),
		Material = Enum.Material.Neon, CastShadow = false, Parent = arrow })
	deco({ Name = "Shaft", Size = Vector3.new(0.4, 0.9, 0.3), CFrame = arrowCF * CFrame.new(0, -0.35, 0), Color = C(255, 210, 63),
		Material = Enum.Material.Neon, CastShadow = false, Parent = arrow })
	arrow.WorldPivot = arrowCF; arrow.Parent = stall
	lively(arrow, "Spin", 0.3, 2.4, { Pivot = arrowCF })

	-- spots: stone pedestals in two rows 5.5 either side of the middle path; upper ones hidden until bought
	-- (Plots shows a bought floor's pads at their ShownTransparency)
	local slots = Instance.new("Folder"); slots.Name = "Slots"; slots.Parent = plot
	for n = 1, Config.Slots.Max do
		local f = math.ceil(n / Config.Floors.SlotsPerFloor)
		local j = (n - 1) % Config.Floors.SlotsPerFloor
		local col, row = math.floor(j / 5), j % 5
		part({ Name = tostring(n), Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.6, 5.6, 5.6),
			CFrame = CFrame.new(cx - 5.5 + col * 11, SLOT_Y[f], PZ0 + 5.5 + row * 6.4) * A(0, 0, rad(90)),
			Color = STONE, Transparency = f == 1 and 0 or 1, CanCollide = false, Parent = slots, Attrs = { Floor = f, ShownTransparency = 0 } })
	end
	-- the middle path: a step up under the entrance arch, then stone to the back edge, curbed, with little lamps
	-- glowing between the brainrots
	part({ Name = "Path", Size = Vector3.new(3.6, 0.4, 35.6), CFrame = CFrame.new(cx, 1.22, PZ0 + 17.3), Color = PATH, Parent = plot })
	part({ Name = "PathStep", Size = Vector3.new(3.6, 0.5, 1.4), CFrame = CFrame.new(cx, 0.25, PZ0 - 1.2), Color = PATH, Parent = plot })
	for _, s in ipairs({ -1, 1 }) do
		deco({ Name = "PathCurb", Size = Vector3.new(0.35, 0.55, 35.6), CFrame = CFrame.new(cx + s * 1.97, 1.27, PZ0 + 17.3), Color = C(233, 228, 216), Parent = plot })
	end
	local garden = Instance.new("Folder"); garden.Name = "Garden"; garden.Parent = plot
	for _, z in ipairs({ 8.7, 15.1, 21.5, 27.9 }) do
		for _, s in ipairs({ -1, 1 }) do
			local x = cx + s * 2.4
			deco({ Name = "LampPost", Size = Vector3.new(0.3, 1.2, 0.3), CFrame = CFrame.new(x, 1.6, PZ0 + z), Color = WOOD_DARK, Parent = garden })
			deco({ Name = "LampCap", Size = Vector3.new(0.62, 0.15, 0.62), CFrame = CFrame.new(x, 2.55, PZ0 + z), Color = C(43, 43, 43), Parent = garden })
			glow(deco({ Name = "LampGlow", Size = Vector3.new(0.44, 0.44, 0.44), CFrame = CFrame.new(x, 2.25, PZ0 + z), Color = C(255, 210, 122),
				Material = Enum.Material.Neon, CastShadow = false, Parent = garden }), 2.2, 0.45)
		end
	end
	-- a solid picket fence (low enough to jump) on the left, right and back, and the front either side of the way in
	local function fence(a, b)
		local d = b - a
		local n = math.max(1, math.round(d.Magnitude / 1.25))
		for k = 0, n do part({ Name = "Picket", Size = Vector3.new(0.45, 2.3, 0.3), CFrame = CFrame.new(a:Lerp(b, k / n) + Vector3.new(0, 1.15, 0)), Color = PICKET, Parent = garden }) end
		local along = math.abs(d.X) > math.abs(d.Z)
		for _, y in ipairs({ 0.8, 1.8 }) do
			part({ Name = "FenceRail", Size = along and Vector3.new(d.Magnitude, 0.28, 0.18) or Vector3.new(0.18, 0.28, d.Magnitude),
				CFrame = CFrame.new((a + b) / 2 + Vector3.new(0, y, 0)), Color = PICKET, Parent = garden })
		end
	end
	local fx0, fx1, fzf, fzb = cx - 15.7, cx + 15.7, PZ0 - 0.7, PZ0 + 35.7
	fence(Vector3.new(fx0, 0, fzf), Vector3.new(fx0, 0, fzb)); fence(Vector3.new(fx1, 0, fzf), Vector3.new(fx1, 0, fzb))
	fence(Vector3.new(fx0, 0, fzb), Vector3.new(fx1, 0, fzb))
	fence(Vector3.new(fx0, 0, fzf), Vector3.new(cx - 6.4, 0, fzf)); fence(Vector3.new(cx + 6.4, 0, fzf), Vector3.new(fx1, 0, fzf))
	-- lanterns on the two front corners of the fence (the back ones would crowd the cliff), flickering
	for _, x in ipairs({ fx0, fx1 }) do
		part({ Name = "LanternPost", Size = Vector3.new(0.7, 6.2, 0.7), CFrame = CFrame.new(x, 3.1, fzf), Color = WOOD_DARK, Parent = garden })
		deco({ Name = "LanternCap", Size = Vector3.new(1.4, 0.3, 1.4), CFrame = CFrame.new(x, 7.75, fzf), Color = C(43, 43, 43), Parent = garden })
		deco({ Name = "LanternCage", Size = Vector3.new(1.2, 1.4, 1.2), CFrame = CFrame.new(x, 6.9, fzf), Color = C(43, 43, 43), Transparency = 0.55, Parent = garden })
		glow(deco({ Name = "LanternGlow", Size = Vector3.new(0.8, 1.0, 0.8), CFrame = CFrame.new(x, 6.9, fzf), Color = C(255, 210, 122),
			Material = Enum.Material.Neon, CastShadow = false, Parent = garden }), 1.6, 0.35)
	end
	-- a flower box left of the way in, its flowers nodding in the breeze
	deco({ Name = "FlowerBox", Size = Vector3.new(8.8, 1.2, 1.8), CFrame = CFrame.new(cx - 10.9, 0.6, PZ0 - 2.4), Color = WOOD, Parent = garden })
	deco({ Name = "Soil", Size = Vector3.new(8.4, 0.2, 1.4), CFrame = CFrame.new(cx - 10.9, 1.25, PZ0 - 2.4), Color = C(91, 58, 34), Parent = garden })
	for k = 1, 8 do
		local base = CFrame.new(cx - 15 + (k - 0.5) * 8.2 / 8, 1.3, PZ0 - 2.4 + (k % 2 == 0 and 0.3 or -0.3))
		local flower = Instance.new("Model"); flower.Name = "Flower"
		deco({ Name = "Stem", Size = Vector3.new(0.14, 1.2, 0.14), CFrame = base * CFrame.new(0, 0.6, 0), Color = C(63, 154, 58), Parent = flower })
		deco({ Name = "Bloom", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.85, CFrame = base * CFrame.new(0, 1.3, 0), Color = FLOWERS[(k - 1) % #FLOWERS + 1], Parent = flower })
		flower.WorldPivot = base; flower.Parent = garden
		lively(flower, "Sway", 0.16, 2.6, { Pivot = base })
	end
	-- bushes in the gaps between plots (the outer plots' outer sides are too close to the cliff)
	for _, s in ipairs({ -1, 1 }) do
		if (s < 0 and i > 1) or (s > 0 and i < #plotColors) then
			for _, z in ipairs({ 5, 12, 19, 26, 33 }) do
				local base = CFrame.new(cx + s * 16.9, 0, PZ0 + z)
				local bush = Instance.new("Model"); bush.Name = "Bush"
				for _, b in ipairs({ { 1.0, 1.0, 0 }, { 0.8, 1.6, 0.6 }, { 0.7, 1.4, -0.6 } }) do
					deco({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.one * b[1] * 2, CFrame = base * CFrame.new(0, b[2], b[3]), Color = C(73, 173, 76), Parent = bush })
				end
				bush.WorldPivot = base; bush.Parent = garden
				lively(bush, "Sway", 0.05, 3.5, { Pivot = base })
			end
		end
	end
	local home = part({ Class = "SpawnLocation", Name = "Spawn", Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(cx + 12, 1.1, PZ0 + 4),
		Neutral = true, Enabled = true, Transparency = 0.5, Color = C(255, 255, 255), CanCollide = false, Duration = 0, Parent = plot })
	home.TopSurface = Enum.SurfaceType.Smooth
	for _, d in ipairs(home:GetChildren()) do if d:IsA("Decal") then d:Destroy() end end

	local floors = Instance.new("Folder"); floors.Name = "Floors"; floors.Parent = plot
	-- upper floors: wooden decks with a rug down the middle (the plot's colour, deeper), wooden railings strung with
	-- lights (steady: a Glow on a floor Plots hides would fight its hide/show), and sloped walkways on stilts with
	-- hand-rails where the solid wedges were (same climb, same ends)
	local hue, sat = plotColors[i]:ToHSV()
	local RUG = Color3.fromHSV(hue, math.min(1, sat + 0.35), 0.95)
	local function rail(fl, a, b, top, attrs) -- along an axis-aligned line: posts every ~2.6, rails at +1.0 and +1.85
		local d = b - a
		local n = math.max(1, math.round(d.Magnitude / 2.6))
		for k = 0, n do
			floorPart({ Name = "RailPost", Size = Vector3.new(0.38, 1.9, 0.38), CFrame = CFrame.new(a:Lerp(b, k / n) + Vector3.new(0, top + 0.95, 0)), Color = WOOD_DARK, Parent = fl, Attrs = attrs })
		end
		local along = math.abs(d.X) > math.abs(d.Z)
		for _, r in ipairs({ { 1.85, 0.42, 0.32 }, { 1.0, 0.3, 0.24 } }) do
			floorPart({ Name = "Rail", Size = along and Vector3.new(d.Magnitude, r[3], r[2]) or Vector3.new(r[2], r[3], d.Magnitude),
				CFrame = CFrame.new((a + b) / 2 + Vector3.new(0, top + r[1], 0)), Color = WOOD, Parent = fl, Attrs = attrs })
		end
		if along then -- string lights sagging between the posts
			local m = math.max(1, math.round(d.Magnitude / 1.3))
			for k = 0, m do
				local sag = 0.55 * math.sin(math.pi * ((k / m * n) % 1))
				floorPart({ Name = "Bulb", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.4, CFrame = CFrame.new(a:Lerp(b, k / m) + Vector3.new(0, top + 1.6 - sag, 0)),
					Color = BULBS[k % #BULBS + 1], Material = Enum.Material.Neon, CastShadow = false, Parent = fl })
			end
		end
	end
	-- rises 14 over 21 toward +z (dir 1) or -z (dir -1); y0 = bottom, z = middle; the stilts stand on `foot` (default y0)
	local function walkway(fl, x, y0, z, dir, foot)
		local ang = math.atan2(14, 21)
		floorPart({ Name = "Ramp", Size = Vector3.new(6, 0.8, math.sqrt(14 ^ 2 + 21 ^ 2)), CFrame = CFrame.new(x, y0 + 7 - 0.48, z) * A(-dir * ang, 0, 0), Color = WOOD, Parent = fl })
		foot = foot or y0
		for _, k in ipairs({ 0.35, 0.7 }) do
			for _, s in ipairs({ -1, 1 }) do
				local h = y0 - foot + 14 * k - 0.5
				floorPart({ Name = "Stilt", Size = Vector3.new(0.6, h, 0.6), CFrame = CFrame.new(x + s * 2.6, foot + h / 2, z + dir * (k - 0.5) * 21), Color = WOOD_DARK, Parent = fl })
			end
		end
		for _, s in ipairs({ -1, 1 }) do
			local a, b = Vector3.new(x + s * 2.85, y0 + 1.7, z - 10.5 * dir), Vector3.new(x + s * 2.85, y0 + 15.7, z + 10.5 * dir)
			floorPart({ Name = "RampRail", Size = Vector3.new(0.3, 0.3, (b - a).Magnitude), CFrame = CFrame.lookAt((a + b) / 2, b), Color = WOOD, Parent = fl })
			for _, k in ipairs({ 0.08, 0.5, 0.92 }) do
				local at = a:Lerp(b, k)
				floorPart({ Name = "RampPost", Size = Vector3.new(0.3, 1.7, 0.3), CFrame = CFrame.new(at - Vector3.new(0, 0.85, 0)), Color = WOOD_DARK, Parent = fl })
			end
		end
	end
	for f = 2, Config.Floors.Max do
		local fl = Instance.new("Folder"); fl.Name = "Floor" .. f; fl.Parent = floors
		local y = DECK[f - 1]
		local below = f == 2 and 1 or DECK[f - 2] + 0.5 -- top of the level underneath
		local top = y + 0.5
		floorPart({ Name = "Platform", Size = Vector3.new(18, 1, 34), CFrame = CFrame.new(cx, y, PZ0 + 18), Color = WOOD, Parent = fl })
		floorPart({ Name = "Rug", Size = Vector3.new(3.6, 0.12, 33.4), CFrame = CFrame.new(cx, top + 0.06, PZ0 + 18), Color = RUG, Parent = fl })
		for _, c in ipairs({ { -8.5, 1.5 }, { 8.5, 1.5 }, { -8.5, 34.5 }, { 8.5, 34.5 } }) do
			local h = y - 0.5 - below
			floorPart({ Name = "Post", Size = Vector3.new(1, h, 1), CFrame = CFrame.new(cx + c[1], below + h / 2, PZ0 + c[2]), Color = WOOD_DARK, Parent = fl })
		end
		local function at(x, z) return Vector3.new(cx + x, 0, PZ0 + z) end
		rail(fl, at(-9, 1.2), at(9, 1.2), top); rail(fl, at(-9, 34.8), at(9, 34.8), top)
		-- side railings leave a gap beside each landing: floor 2 at the back of both sides, floor 3 at the front-left
		if f == 2 then
			rail(fl, at(8.8, 1), at(8.8, 29), top); rail(fl, at(-8.8, 1), at(-8.8, 29), top)
			-- the back-left gap leads to floor 3's landing: closed until floor 3 is bought (Plots hides it from then on)
			rail(fl, at(-8.8, 29), at(-8.8, 35), top, { HideFrom = 3 })
			walkway(fl, cx + 12, below, PZ0 + 18.5, 1)
			floorPart({ Name = "Landing", Size = Vector3.new(6, 1, 6), CFrame = CFrame.new(cx + 12, y, PZ0 + 32), Color = WOOD, Parent = fl })
		else
			rail(fl, at(8.8, 1), at(8.8, 35), top); rail(fl, at(-8.8, 8), at(-8.8, 35), top)
			floorPart({ Name = "Landing", Size = Vector3.new(6, 1, 6), CFrame = CFrame.new(cx - 12, below - 0.5, PZ0 + 32), Color = WOOD, Parent = fl })
			walkway(fl, cx - 12, below, PZ0 + 18.5, -1, 1) -- beside the floor-2 deck, not on it: its stilts reach the lawn
			floorPart({ Name = "Landing", Size = Vector3.new(6, 1, 6), CFrame = CFrame.new(cx - 12, y, PZ0 + 5), Color = WOOD, Parent = fl })
		end
	end
	Instance.new("Folder", plot).Name = "Brainrots"
	plot.PrimaryPart = floor
	plot.Parent = plots
end

---------------------------------------------------------------- LIFE (visual only)
-- The map comes alive on each client (Life.client.lua): trees, bushes, flowers and mushrooms sway, floating clouds,
-- islands and stars bob and turn, the windmill's sails turn, eggs hover, clouds drift high over every area and the hub,
-- petals, leaves or ash fall where the area has them (Config.Themes[k].Fall), windows, eyes, flames and lava breathe or
-- flicker, and vents, volcanoes, campfires, fire bowls and dragon skulls smoke or spark. A floating look that is an
-- obstacle keeps its feet on the path: it only sways or turns in place.
local MOVES = { -- motion, amp, period
	Tree_Grassy = { "Sway", 0.03, 4.5 }, Tree_Forest = { "Sway", 0.03, 5 }, Tree_Ice = { "Sway", 0.02, 5.5 }, Tree_Lava = { "Sway", 0.015, 6 },
	Tree_Sky = { "Sway", 0.035, 4 }, Deco_Bush = { "Sway", 0.05, 3.2 }, Deco_Flowers = { "Sway", 0.09, 2.6 }, Deco_Mushroom = { "Sway", 0.05, 3.4 },
	Deco_Pine = { "Sway", 0.035, 4.2 }, Deco_Snowman = { "Sway", 0.04, 3 }, Giant_Mushroom = { "Sway", 0.02, 5 }, Giant_Cloud = { "Sway", 0.025, 6 },
	Deco_IceCrystal = { "Spin", 0, 14 }, Deco_Star = { "Spin", 0.6, 6 }, Deco_Cloud = { "Bob", 0.8, 6 }, Deco_Island = { "Bob", 1, 7 },
}
local GROUNDED = { Deco_Star = { "Spin", 0, 8 }, Deco_Cloud = { "Sway", 0.03, 6 }, Deco_Island = { "Sway", 0.02, 7 } }
for _, root in ipairs({ stadium, obstacles }) do
	for _, m in ipairs(root:GetDescendants()) do
		local move = m:IsA("Model") and (root == obstacles and GROUNDED[m.Name] or MOVES[m.Name])
		if move then lively(m, move[1], move[2], move[3]) end
	end
end
for _, m in ipairs(stadium:GetDescendants()) do -- the windmill's sails (and hub) turn about the hub
	if m:IsA("Model") and m.Name == "Deco_Windmill" then
		local sails, hub, sail = Instance.new("Model"), nil, nil
		sails.Name = "Sails"
		for _, p in ipairs(m:GetChildren()) do
			if p:IsA("BasePart") and (p.Name:match("^Sail") or p.Name:match("^Hub")) then
				if p.Name:match("^Hub") and (not hub or p.Size.Magnitude > hub.Size.Magnitude) then hub = p end
				if p.Name:match("^Sail") and (not sail or p.Size.Magnitude > sail.Size.Magnitude) then sail = p end
				p.Parent = sails
			end
		end
		sails.Parent = m
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		if hub and sail then lively(sails, "Turn", 0, 8, { Pivot = CFrame.new(hub.Position) * sail.CFrame.Rotation }) end
	end
end
for _, e in ipairs(CS:GetTagged("EggPedestal")) do lively(e.Parent:IsA("Model") and e.Parent or e, "Hover", 0.5, 2.8) end
local GLOWS = { -- period, how far it dims
	Window = { 3, 0.3 }, Lantern = { 0.7, 0.45 }, CaveGlow = { 2.5, 0.5 }, Eye = { 1.8, 0.6 }, GateSeam = { 2, 0.5 }, SpikeTip = { 1.5, 0.6 },
	Flame = { 0.45, 0.5 }, Halo = { 3, 0.4 }, TempleSeam = { 2.5, 0.5 }, LavaPool = { 3, 0.3 }, Glow = { 2, 0.4 },
}
for _, root in ipairs({ stadium, design, obstacles }) do
	for _, p in ipairs(root:GetDescendants()) do
		local g = p:IsA("BasePart") and GLOWS[p.Name]
		if g then glow(p, g[1], g[2]) end
	end
end
-- smoke and sparks, from an attachment standing upright at `at` on part p
local function puff(p, at, kind)
	local a = Instance.new("Attachment"); a.Name = kind; a.Parent = p; a.WorldCFrame = CFrame.new(at)
	local e = Instance.new("ParticleEmitter")
	e.Name = kind; e.EmissionDirection = Enum.NormalId.Top; e.LightInfluence = kind == "Smoke" and 1 or 0
	if kind == "Smoke" then
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(C(90, 85, 85)); e.Rate = 2
		e.Lifetime = NumberRange.new(3, 5); e.Speed = NumberRange.new(2, 4); e.SpreadAngle = Vector2.new(12, 12)
		e.Size = NumberSequence.new(1.5, 5); e.Transparency = NumberSequence.new(0.35, 1)
	elseif kind == "Flames" then
		e.Texture = "rbxasset://textures/particles/fire_main.dds"; e.Color = ColorSequence.new(C(255, 200, 80), C(255, 80, 20)); e.Rate = 12
		e.Lifetime = NumberRange.new(0.5, 0.9); e.Speed = NumberRange.new(2, 4); e.SpreadAngle = Vector2.new(10, 10)
		e.Size = NumberSequence.new(1.6, 0.3); e.LightEmission = 1
	else -- Sparks
		e.Texture = "rbxasset://textures/particles/fire_sparks_main.dds"; e.Color = ColorSequence.new(C(255, 210, 90), C(255, 90, 20)); e.Rate = 3
		e.Lifetime = NumberRange.new(1.5, 3); e.Speed = NumberRange.new(2, 4); e.SpreadAngle = Vector2.new(30, 30)
		e.Size = NumberSequence.new(0.3, 0); e.LightEmission = 1; e.Acceleration = Vector3.new(0, 1, 0)
	end
	e.Parent = a
end
local function top(m)
	local cf, size = m:GetBoundingBox()
	return cf.Position + Vector3.new(0, size.Y / 2 - 0.3, 0)
end
for _, root in ipairs({ stadium, obstacles, design }) do
	for _, x in ipairs(root:GetDescendants()) do
		if x:IsA("Model") and (x.Name == "Deco_Vent" or x.Name == "Giant_Volcano") then
			puff(x:FindFirstChildWhichIsA("BasePart"), top(x), "Smoke")
			if x.Name == "Giant_Volcano" then puff(x:FindFirstChildWhichIsA("BasePart"), top(x), "Sparks") end
		elseif x:IsA("Model") and x.Name == "Deco_Campfire" then
			local fire = x:FindFirstChild("Glow") or x:FindFirstChildWhichIsA("BasePart")
			puff(fire, fire.Position, "Flames"); puff(fire, top(x) + Vector3.new(0, 2, 0), "Smoke")
			loopSound(fire, "Fire", 0.5, 60)
		elseif x:IsA("BasePart") and x.Name == "Embers" and x.Parent.Name == "Tree_Lava" then
			puff(x, x.Position, "Sparks")
		elseif x:IsA("BasePart") and x.Name == "Brazier" then
			puff(x, x.Position + Vector3.new(0, x.Size.Y / 2, 0), "Flames")
			loopSound(x, "Fire", 0.45, 50)
		elseif x:IsA("BasePart") and x.Name == "Nostril" and x.CFrame:PointToObjectSpace(x.Parent:GetBoundingBox().Position).X > 0 then
			puff(x, x.Position, "Smoke") -- one nostril a skull
		end
	end
end
-- clouds drifting high over every area and the hub: a cluster of big puffs sliding slowly back and forth
local function skyCloud(parent, at, r)
	r = r or lrng
	local m = Instance.new("Model"); m.Name = "SkyCloud"
	local n = r:NextInteger(4, 6)
	for i = 1, n do
		deco({ Name = "Puff", Shape = Enum.PartType.Ball, Size = Vector3.one * r:NextNumber(9, 16), Color = C(255, 255, 255), CastShadow = false, Parent = m,
			CFrame = CFrame.new(at + Vector3.new((i - n / 2) * r:NextNumber(5, 8), r:NextNumber(-2, 3), r:NextNumber(-4, 4))) })
	end
	m.WorldPivot = CFrame.new(at); m.Parent = parent
	lively(m, "Drift", r:NextNumber(15, 30), 120, { Reach = 1500 }, r)
end
-- petals, leaves or ash drifting down from their own spots in the air to the ground, over and over
local function fallers(parent, colours, n, x0, x1, z0, z1, r)
	r = r or lrng
	for _ = 1, n do
		local x, z, h = r:NextNumber(x0, x1), r:NextNumber(z0, z1), r:NextNumber(16, 28)
		local g = z <= M.FootZ and Util.TrackY(z) or 0
		lively(deco({ Name = "Faller", Size = Vector3.new(0.9, 0.12, 0.7), CFrame = CFrame.new(x, g + h, z), Color = colours[r:NextInteger(1, #colours)],
			CastShadow = false, Parent = parent }), "Fall", h + 1, r:NextNumber(8, 13), nil, r)
	end
end
for k = 1, NW do
	local sf, z0, z1 = stadium:FindFirstChild("World" .. k), zoneStart(k + 1), zoneStart(k)
	for i = 1, 3 do
		local z = z1 - (i - 0.5) * M.ZoneLength / 3 + lrng:NextNumber(-20, 20)
		skyCloud(sf, Vector3.new(M.TrackX + lrng:NextNumber(-75, 75), Util.TrackY(z) + lrng:NextNumber(95, 130), z))
	end
	if Config.Themes[k].Fall then fallers(sf, Config.Themes[k].Fall, 50, M.TrackX - hw + 5, M.TrackX + hw - 5, z0 + 5, z1 - 5) end
end
local hubLife = folder("Hub", stadium) -- the base wears Grassy Base's petals
for _, x in ipairs({ -95, 90 }) do skyCloud(hubLife, Vector3.new(x, lrng:NextNumber(95, 120), lrng:NextNumber(-50, 30))) end
fallers(hubLife, Config.Themes[1].Fall, 16, -135, 135, -65, 45) -- a few, calm

---------------------------------------------------------------- PLAZA AREAS (visual only)
-- The whole-map remake, one area at a time (Config.Map.PlazaAreas: 0 = the base's walls, 1-5 the worlds; design in
-- .superpowers/sdd/2026-10-30-worlds-plaza/design/). Every builder above still runs for every area, so every random
-- stream, obstacle collider, egg spot and canyon wall is exactly what it was. Here the old looks of each switched area
-- are taken away and its Plaza look is built from the area's own random streams (Plaza.rng). After LIFE, so its
-- by-name passes never touch a Plaza part; before STUDS, so Plaza parts get studs and lose their shadows too.
do
	local AREAS = M.PlazaAreas or {}
	local function areaOf(x) -- 0 = the base, else the world under it
		local pos = x:IsA("Model") and x:GetBoundingBox().Position or x.Position
		return Util.WorldAt(pos)
	end
	-- 1. strip: the old looks of every switched area go; no gameplay part is ever touched (see 2.4)
	for k = 0, NW do
		if not AREAS[k] then continue end
		local sf = k > 0 and stadium:FindFirstChild("World" .. k)
		for _, x in ipairs(sf and sf:GetChildren() or {}) do x:Destroy() end
		for _, x in ipairs(k > 0 and obstacles:GetChildren() or {}) do
			if areaOf(x) ~= k then continue end
			if CS:HasTag(x, "Obstacle") then -- the collider stays; the look riding on it (boulder look, ice cap) goes
				for _, c in ipairs(x:GetChildren()) do if c:IsA("Model") or c:IsA("BasePart") then c:Destroy() end end
			else
				x:Destroy() -- props, pebbles, Footing, Cover, SweepTrack, fallback canopies
			end
		end
		for _, x in ipairs(design:GetChildren()) do -- features, ledges, cascades, builds; the strata stay
			if x.Name ~= "Strata" and areaOf(x) == k then x:Destroy() end
		end
	end
	-- 2. the area palettes (section 5.2), then the shared Plaza builders (section 4) and each area's own builder
	-- (Plaza.build[k], its task), each in its own do ... end block: palettes, shared, 1, 0, 2, 3, 4, 5
	do -- the area palettes (design/shared.md section 5.2)
		-- the areas' own muted colours (design/shared.md section 5); 0 = the base's walls, which wear the hub's
		local PZ = Plaza.PZ
		Plaza.palette = {
			[0] = { stone = PZ.stone, stoneDk = PZ.stoneDk, kerb = PZ.kerb, wood = PZ.wood, woodDk = PZ.woodDk, rope = C(190, 165, 120),
				metal = PZ.iron, brass = PZ.brass, glow = PZ.glow, cloth = C(134, 178, 116), leaf = PZ.leaf, leaf2 = PZ.leaf2, leaf3 = PZ.leaf3,
				bloom = { C(255, 255, 255), C(255, 199, 214), C(255, 224, 138) } },
			{ -- 1 Grassy Base: grass and flowers (the hub's own colours)
				stone = PZ.stone, stoneDk = PZ.stoneDk, kerb = PZ.kerb, wood = PZ.wood, woodDk = PZ.woodDk, rope = C(190, 165, 120),
				metal = PZ.iron, brass = PZ.brass, glow = PZ.glow, cloth = C(134, 178, 116), patch = C(136, 139, 67), track = C(124, 180, 74),
				rock = C(150, 145, 140), rockDk = C(124, 120, 116), bark = PZ.woodDk, cut = C(222, 186, 132),
				leaf = PZ.leaf, leaf2 = PZ.leaf2, leaf3 = PZ.leaf3, bloom = { C(255, 255, 255), C(255, 199, 214), C(255, 224, 138) },
				water = C(128, 186, 222), rim = C(150, 145, 140),
				fall = { C(255, 170, 205), C(255, 250, 245), C(255, 225, 110) } }, -- (the theme's own petals, as the hub's)
			{ -- 2 Pine Forest: pines and timber
				stone = C(176, 170, 152), stoneDk = C(140, 135, 118), kerb = C(150, 140, 118), wood = C(150, 100, 62), woodDk = C(96, 64, 40),
				rope = C(175, 150, 105), metal = C(70, 64, 58), brass = C(190, 150, 84), glow = C(255, 226, 170), cloth = C(96, 128, 86),
				patch = C(92, 96, 52), track = C(64, 120, 60), rock = C(128, 124, 112), rockDk = C(100, 98, 90), bark = C(96, 64, 40),
				cut = C(196, 160, 110), leaf = C(58, 110, 72), leaf2 = C(74, 128, 84), leaf3 = C(46, 92, 60),
				bloom = { C(236, 220, 170), C(214, 160, 110) }, moss = C(96, 140, 80), water = C(100, 170, 210), rim = C(128, 124, 112),
				fall = { C(196, 122, 66), C(214, 172, 98), C(160, 88, 60) } }, -- (muted autumn leaves: 0.66, 0.54, 0.63)
			{ -- 3 Frozen Cliffs: snow and ice
				stone = C(196, 204, 214), stoneDk = C(150, 162, 178), kerb = C(170, 180, 194), wood = C(170, 140, 110), woodDk = C(110, 88, 70),
				rope = C(205, 195, 175), metal = C(84, 90, 100), brass = C(190, 170, 120), glow = C(255, 244, 214), cloth = C(150, 180, 205),
				patch = C(206, 219, 234), track = C(200, 226, 240), rock = C(150, 158, 170), rockDk = C(120, 128, 140), bark = C(110, 88, 70),
				cut = C(205, 185, 150), leaf = C(74, 110, 96), leaf2 = C(90, 126, 110), leaf3 = C(60, 96, 84), bloom = {},
				snow = C(244, 247, 250), ice = C(200, 226, 240), iceDk = C(160, 196, 220), water = C(196, 226, 240), rim = C(150, 158, 170) },
			{ -- 4 Volcano Ridge: dark rock and lava
				stone = C(110, 100, 96), stoneDk = C(78, 70, 68), kerb = C(92, 84, 80), wood = C(92, 70, 58), woodDk = C(60, 46, 40),
				rope = C(120, 110, 100), metal = C(58, 54, 56), brass = C(170, 130, 80), glow = C(255, 170, 90), cloth = C(150, 72, 52),
				patch = C(52, 44, 42), track = C(60, 49, 46), rock = C(70, 60, 58), rockDk = C(48, 42, 42), bark = C(60, 46, 40),
				cut = C(150, 110, 80), leaf = C(90, 100, 70), leaf2 = C(104, 112, 80), leaf3 = C(76, 86, 60), bloom = {},
				basalt = C(88, 78, 74), ash = C(110, 104, 100), ember = C(255, 120, 50), water = C(190, 90, 60), rim = C(48, 42, 42),
				fall = { C(120, 115, 115), C(80, 75, 78), C(160, 155, 150) } }, -- (the theme's own ash)
			{ -- 5 Sky Peak: white stone and gold
				stone = C(242, 238, 228), stoneDk = C(214, 206, 190), kerb = C(226, 218, 200), wood = C(196, 160, 110), woodDk = C(150, 116, 76),
				rope = C(226, 206, 160), metal = C(150, 128, 90), brass = C(214, 178, 98), glow = C(255, 244, 205), cloth = C(224, 206, 150),
				patch = C(240, 238, 230), track = C(214, 238, 206), rock = C(226, 220, 206), rockDk = C(196, 188, 170), bark = C(150, 116, 76),
				cut = C(230, 206, 160), leaf = C(150, 196, 140), leaf2 = C(170, 210, 160), leaf3 = C(128, 176, 120),
				bloom = { C(255, 255, 255), C(255, 236, 170) }, gold = C(214, 178, 98), goldDk = C(176, 142, 74), cloud = C(250, 250, 252),
				water = C(250, 236, 190), rim = C(226, 220, 206) },
		}
	end
	-- (the world 1 task puts the shared builders block here, then the area blocks, in the order above)
	-- 3. build every switched area
	for k = 0, NW do
		if AREAS[k] then
			assert(Plaza.build[k], ("Config.Map.PlazaAreas[%d] is on but Plaza.build[%d] is missing"):format(k, k))
			Plaza.build[k](k)
		end
	end
	local built = {} -- (not `on`: that is the wall-segment object's name in WALL DESIGN and Plaza.wallSeg)
	for k = 0, NW do if AREAS[k] then table.insert(built, k) end end
	map:SetAttribute("PlazaAreas", table.concat(built, ","))
end

---------------------------------------------------------------- STUDS
-- Classic studs on everything in Map and Plots: plain parts get stud surfaces on all six faces (Plastic), meshes a
-- stud Texture on top and, when taller than 4 studs, on their four sides (keeps the Texture count under 6,000).
-- Glass, Neon, ForceField, invisible parts and anything tagged NoStuds keep their look.
local SEE = { [Enum.Material.Glass] = true, [Enum.Material.ForceField] = true, [Enum.Material.Neon] = true }
local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
local function studify(root)
	local surfaced, textured = 0, 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 1 and not SEE[d.Material] and not CS:HasTag(d, "NoStuds") then
			if d:IsA("MeshPart") then
				local id = Config.Look.StudTexture
				if id ~= "" and not d:FindFirstChild("Studs") then
					local sides = d.Size.Y > 4 and { Enum.NormalId.Top, Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }
						or { Enum.NormalId.Top }
					for _, face in ipairs(sides) do
						local t = Instance.new("Texture")
						t.Name = "Studs"; t.Texture = id; t.Face = face; t.StudsPerTileU = 1; t.StudsPerTileV = 1; t.Transparency = 0.6
						t.Parent = d
						textured += 1
					end
				end
			else
				d.Material = Enum.Material.Plastic
				for _, f in ipairs(FACES) do d[f] = Enum.SurfaceType.Studs end
				surfaced += 1
			end
		end
	end
	return surfaced, textured
end
-- every platform: a visual-only mesh keeps just a box for collision (less memory and loading everywhere), and the
-- dressing casts no shadows (fewer shadow casters where shadows draw)
for _, root in ipairs({ map, plots }) do
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("MeshPart") and not d.CanCollide and not d.CanTouch and not d.CanQuery then d.CollisionFidelity = Enum.CollisionFidelity.Box end
	end
end
for _, f in ipairs({ stadium, design }) do
	for _, d in ipairs(f:GetDescendants()) do if d:IsA("BasePart") then d.CastShadow = false end end
end

local studParts, studTex = studify(map)
local sp2, st2 = studify(plots)
studParts += sp2; studTex += st2

tmp:Destroy()
local parts = 0
for _, d in ipairs(map:GetDescendants()) do if d:IsA("BasePart") then parts += 1 end end
local eggs = #CS:GetTagged("EggPedestal")
return ("studs=%d/%d map parts=%d eggs=%d (blender models: %s) obstacles/zone=%s wedgeHighAtPlusZ=%s topY=%.0f topZ=%.0f"):format(studParts, studTex, parts, eggs,
	tostring(eggModels ~= nil), table.concat(count, ","), tostring(wedgeHighAtPlusZ), Util.TopY, Util.TopZ)
