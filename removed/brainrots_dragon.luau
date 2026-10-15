-- Edit-mode build: makes ReplicatedStorage.Brainrots from ServerStorage.BlockyDragon + a twist per brainrot.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Config:Clone()) -- clone dodges the plugin require cache
local template = game:GetService("ServerStorage"):FindFirstChild(Config.DragonModelName)
assert(template, "ServerStorage." .. Config.DragonModelName .. " missing")

local folder = RS:FindFirstChild("Brainrots") or Instance.new("Folder")
folder.Name = "Brainrots"; folder.Parent = RS
folder:ClearAllChildren()

local A = CFrame.Angles
local rad = math.rad
local C = Color3.fromRGB

local function build(def)
	local m = template:Clone()
	m.Name = def.Name
	m:PivotTo(CFrame.new())
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name == "Hitbox" or d.Name:match("^Fire_")) then d:Destroy() end
	end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.CanCollide = false; d.CanTouch = false; d.CanQuery = false end
	end

	-- anchor points measured from the dragon itself
	local function group(prefix)
		local list = {}
		for _, p in ipairs(m:GetChildren()) do
			if p:IsA("BasePart") and p.Name:match("^" .. prefix .. "_%d") then table.insert(list, p) end
		end
		return list
	end
	local function bounds(list)
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, p in ipairs(list) do lo = lo:Min(p.Position); hi = hi:Max(p.Position) end
		return lo, hi
	end
	local hLo, hHi = bounds(group("Head"))
	local tLo, tHi = bounds(group("Torso"))
	local headTop = Vector3.new(0, hHi.Y + 0.3, (hLo.Z + hHi.Z) / 2)
	local headMid = (hLo + hHi) / 2
	local snout = Vector3.new(0, headMid.Y - 0.3, hHi.Z + 0.3)
	local eyeL, eyeR = m.EyeL_81.Position, m.EyeR_83.Position
	local back = Vector3.new(0, tHi.Y + 0.4, (tLo.Z + tHi.Z) / 2)
	local chest = Vector3.new(0, (tLo.Y + tHi.Y) / 2, tHi.Z + 0.4)
	local P = {
		head = m.Pivot_Head, torso = m.Pivot_Torso, neck = m.Pivot_Neck, jaw = m.Pivot_Jaw,
	}

	local function prop(pivot, shape, size, cf, color, material, extra)
		local p = Instance.new("Part")
		p.Name = "Prop"
		p.Shape = shape == "Ball" and Enum.PartType.Ball or shape == "Cyl" and Enum.PartType.Cylinder or Enum.PartType.Block
		p.Size = size; p.CFrame = cf; p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Anchored = false; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.Massless = true
		p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
		p:SetAttribute("Prop", true)
		for k, v in pairs(extra or {}) do p[k] = v end
		local w = Instance.new("WeldConstraint"); w.Part0 = pivot; w.Part1 = p; w.Parent = p
		p.Parent = m
		return p
	end
	local up = A(0, 0, rad(90)) -- cylinder axis X -> Y (vertical disc/can)
	local fwd = A(0, rad(90), 0) -- cylinder axis X -> Z (disc facing forward)
	local function hide(prefixes)
		for _, p in ipairs(m:GetChildren()) do
			if p:IsA("BasePart") then
				for _, pre in ipairs(prefixes) do
					if p.Name:match("^" .. pre) then p.Transparency = 1 end
				end
			end
		end
	end
	local function particles(parent, tex, color, rate, props)
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/" .. tex; e.Color = ColorSequence.new(color); e.Rate = rate
		e.LightEmission = 0.5; e.EmissionDirection = Enum.NormalId.Top; e.SpreadAngle = Vector2.new(20, 20)
		e.Speed = NumberRange.new(1, 2); e.Lifetime = NumberRange.new(1, 2); e.Size = NumberSequence.new(0.6, 1.2)
		e.Transparency = NumberSequence.new(0.3, 1)
		for k, v in pairs(props or {}) do e[k] = v end
		e.Parent = parent
	end

	local twists = {}
	function twists.SpaghettiFork()
		local base = chest + Vector3.new(2.2, 0.5, 0)
		prop(P.torso, "Block", Vector3.new(0.3, 6, 0.3), CFrame.new(base + Vector3.new(0, 1.5, 0)) * A(0, 0, rad(-10)), C(200, 200, 210), Enum.Material.Metal)
		for i = -1, 1 do
			prop(P.torso, "Block", Vector3.new(0.15, 1.3, 0.15), CFrame.new(base + Vector3.new(i * 0.3 - 0.55, 4.9, 0)) * A(0, 0, rad(-10)), C(200, 200, 210), Enum.Material.Metal)
		end
		prop(P.torso, "Ball", Vector3.one * 2.2, CFrame.new(base + Vector3.new(-0.6, 5.4, 0)), C(255, 220, 120), Enum.Material.Sand)
		prop(P.torso, "Ball", Vector3.one * 0.9, CFrame.new(base + Vector3.new(-0.6, 6.4, 0.2)), C(200, 40, 30))
	end
	function twists.Sneakers()
		for _, leg in ipairs({ "LegFL", "LegFR", "LegBL", "LegBR" }) do
			local parts = group(leg)
			table.sort(parts, function(a, b) return a.Position.Y < b.Position.Y end)
			local foot = parts[1]
			local pos = Vector3.new(foot.Position.X, foot.Position.Y - foot.Size.Y / 2 + 0.35, foot.Position.Z + 0.25)
			prop(foot, "Block", Vector3.new(1.3, 0.7, 1.9), CFrame.new(pos), C(230, 40, 50))
			prop(foot, "Block", Vector3.new(1.35, 0.25, 1.95), CFrame.new(pos - Vector3.new(0, 0.4, 0)), C(255, 255, 255))
			prop(foot, "Block", Vector3.new(1.32, 0.15, 0.5), CFrame.new(pos + Vector3.new(0, 0.2, 0.3)), C(255, 255, 255))
		end
	end
	function twists.Sunglasses()
		local mid = (eyeL + eyeR) / 2 + Vector3.new(0, 0.1, 0.45)
		prop(P.head, "Block", Vector3.new(math.abs(eyeL.X - eyeR.X) + 1.4, 0.15, 0.15), CFrame.new(mid + Vector3.new(0, 0.3, 0)), C(20, 20, 20))
		for _, e in ipairs({ eyeL, eyeR }) do
			prop(P.head, "Block", Vector3.new(0.85, 0.6, 0.15), CFrame.new(e + Vector3.new(0, 0.1, 0.45)), C(15, 15, 25), Enum.Material.Glass, { Reflectance = 0.5 })
		end
	end
	function twists.PropellerHat()
		prop(P.head, "Cyl", Vector3.new(0.9, 2.1, 2.1), CFrame.new(headTop + Vector3.new(0, 0.3, 0)) * up, C(60, 120, 230))
		prop(P.head, "Cyl", Vector3.new(0.3, 2.2, 2.2), CFrame.new(headTop + Vector3.new(0, 0.1, 0)) * up, C(240, 200, 40))
		prop(P.head, "Block", Vector3.new(0.15, 0.6, 0.15), CFrame.new(headTop + Vector3.new(0, 1.0, 0)), C(40, 40, 40))
		prop(P.head, "Block", Vector3.new(3.2, 0.1, 0.45), CFrame.new(headTop + Vector3.new(0, 1.3, 0)) * A(0, rad(30), 0), C(230, 50, 50))
		prop(P.head, "Block", Vector3.new(3.2, 0.1, 0.45), CFrame.new(headTop + Vector3.new(0, 1.3, 0)) * A(0, rad(120), 0), C(60, 200, 90))
	end
	function twists.GiantPizza()
		local c = CFrame.new(chest + Vector3.new(0, 0.6, 1.2)) * A(rad(-20), 0, 0)
		prop(P.torso, "Cyl", Vector3.new(0.3, 5, 5), c * fwd, C(220, 160, 80))
		prop(P.torso, "Cyl", Vector3.new(0.32, 4.3, 4.3), c * CFrame.new(0, 0, 0.05) * fwd, C(255, 210, 80))
		for i = 1, 6 do
			local a = i / 6 * math.pi * 2
			prop(P.torso, "Cyl", Vector3.new(0.35, 0.9, 0.9), c * CFrame.new(math.cos(a) * 1.3, math.sin(a) * 1.3, 0.1) * fwd, C(190, 40, 30))
		end
	end
	function twists.Banana()
		local s = snout + Vector3.new(0, -0.7, 0.2)
		prop(P.jaw, "Block", Vector3.new(0.55, 0.55, 1.3), CFrame.new(s + Vector3.new(-0.9, 0.3, 0)) * A(0, rad(70), rad(-20)), C(250, 220, 60))
		prop(P.jaw, "Block", Vector3.new(0.6, 0.6, 1.3), CFrame.new(s), C(250, 225, 60))
		prop(P.jaw, "Block", Vector3.new(0.55, 0.55, 1.3), CFrame.new(s + Vector3.new(0.9, 0.3, 0)) * A(0, rad(-70), rad(20)), C(250, 220, 60))
		prop(P.jaw, "Block", Vector3.new(0.25, 0.25, 0.4), CFrame.new(s + Vector3.new(1.5, 0.75, 0)), C(90, 60, 30))
	end
	function twists.CoffeeHead()
		hide({ "Head_", "Jaw_", "LidL_", "LidR_", "EyeL_", "EyeR_" })
		local c = headMid + Vector3.new(0, 0.3, 0.3)
		prop(P.head, "Cyl", Vector3.new(3.2, 3.2, 3.2), CFrame.new(c) * up, C(250, 250, 245))
		prop(P.head, "Cyl", Vector3.new(0.2, 2.9, 2.9), CFrame.new(c + Vector3.new(0, 1.55, 0)) * up, C(110, 65, 35))
		prop(P.head, "Cyl", Vector3.new(0.22, 1.2, 1.2), CFrame.new(c + Vector3.new(0, 1.6, 0)) * up, C(240, 220, 190))
		prop(P.head, "Block", Vector3.new(0.4, 1.8, 0.4), CFrame.new(c + Vector3.new(2.0, 0, 0)), C(250, 250, 245))
		prop(P.head, "Block", Vector3.new(0.6, 0.4, 0.4), CFrame.new(c + Vector3.new(1.75, 0.75, 0)), C(250, 250, 245))
		prop(P.head, "Block", Vector3.new(0.6, 0.4, 0.4), CFrame.new(c + Vector3.new(1.75, -0.75, 0)), C(250, 250, 245))
		for _, x in ipairs({ -0.6, 0.6 }) do
			prop(P.head, "Ball", Vector3.one * 0.7, CFrame.new(c + Vector3.new(x, 0.4, 1.45)), C(20, 20, 20))
			prop(P.head, "Ball", Vector3.one * 0.25, CFrame.new(c + Vector3.new(x + 0.1, 0.5, 1.75)), C(255, 255, 255))
		end
		local steam = prop(P.head, "Block", Vector3.new(1, 0.2, 1), CFrame.new(c + Vector3.new(0, 1.7, 0)), C(0, 0, 0), nil, { Transparency = 1 })
		particles(steam, "smoke_main.dds", C(255, 255, 255), 5)
	end
	function twists.Toaster()
		local b = back + Vector3.new(0, 1.2, 0)
		prop(P.torso, "Block", Vector3.new(3, 2.4, 2.2), CFrame.new(b), C(205, 205, 215), Enum.Material.Metal)
		for _, x in ipairs({ -0.6, 0.6 }) do
			prop(P.torso, "Block", Vector3.new(0.5, 0.1, 1.6), CFrame.new(b + Vector3.new(x, 1.21, 0)), C(30, 30, 30))
			prop(P.torso, "Block", Vector3.new(0.35, 1.6, 1.5), CFrame.new(b + Vector3.new(x, 1.6, 0)), C(215, 160, 90))
		end
		prop(P.torso, "Block", Vector3.new(0.3, 0.3, 0.6), CFrame.new(b + Vector3.new(1.6, 0.5, 0)), C(30, 30, 30))
	end
	function twists.IceCreamCone()
		prop(P.head, "Ball", Vector3.one * 2.3, CFrame.new(headTop + Vector3.new(0, 0.7, 0)), C(255, 170, 200))
		for i = 0, 4 do
			local d = 2.0 - i * 0.4
			prop(P.head, "Cyl", Vector3.new(0.55, d, d), CFrame.new(headTop + Vector3.new(0, 1.9 + i * 0.5, 0)) * up, C(215, 160, 90))
		end
		prop(P.head, "Ball", Vector3.one * 0.6, CFrame.new(headTop + Vector3.new(0.3, 1.6, 0.9)), C(200, 30, 50))
	end
	function twists.CheeseWheel()
		local b = back + Vector3.new(0, 2.0, -0.5)
		prop(P.torso, "Cyl", Vector3.new(1.6, 4.6, 4.6), CFrame.new(b), C(250, 200, 60))
		for i = 1, 5 do
			local a = i / 5 * math.pi * 2
			prop(P.torso, "Ball", Vector3.one * 0.7, CFrame.new(b + Vector3.new(0.7, math.cos(a) * 1.3, math.sin(a) * 1.3)), C(215, 160, 40))
			prop(P.torso, "Ball", Vector3.one * 0.6, CFrame.new(b + Vector3.new(-0.7, math.sin(a) * 1.4, math.cos(a) * 1.4)), C(215, 160, 40))
		end
	end
	function twists.PilotGoggles()
		local mid = (eyeL + eyeR) / 2 + Vector3.new(0, 0.9, 0.1)
		prop(P.head, "Block", Vector3.new(math.abs(eyeL.X - eyeR.X) + 1.8, 0.35, 0.3), CFrame.new(mid), C(90, 55, 30), Enum.Material.Fabric)
		for _, x in ipairs({ -0.5, 0.5 }) do
			prop(P.head, "Cyl", Vector3.new(0.45, 1.0, 1.0), CFrame.new(mid + Vector3.new(x, 0.1, 0.2)) * fwd, C(110, 70, 40))
			prop(P.head, "Cyl", Vector3.new(0.5, 0.75, 0.75), CFrame.new(mid + Vector3.new(x, 0.1, 0.25)) * fwd, C(120, 220, 255), Enum.Material.Glass, { Transparency = 0.2 })
		end
		local n = m.Pivot_Neck.Position
		prop(P.neck, "Block", Vector3.new(2.2, 0.6, 0.8), CFrame.new(n + Vector3.new(0, 0.3, 0)), C(220, 30, 40), Enum.Material.Fabric)
		prop(P.neck, "Block", Vector3.new(0.6, 0.25, 4), CFrame.new(n + Vector3.new(0.9, 0.6, -2.2)) * A(rad(-12), rad(10), 0), C(220, 30, 40), Enum.Material.Fabric)
	end
	function twists.FlamingPasta()
		prop(P.head, "Cyl", Vector3.new(0.2, 3.2, 3.2), CFrame.new(headTop) * up, C(250, 250, 250))
		prop(P.head, "Ball", Vector3.one * 2.0, CFrame.new(headTop + Vector3.new(0, 0.6, 0)), C(255, 215, 110), Enum.Material.Sand)
		local mb = prop(P.head, "Ball", Vector3.one * 0.9, CFrame.new(headTop + Vector3.new(0, 1.6, 0)), C(120, 50, 30))
		particles(mb, "fire_main.dds", C(255, 130, 30), 18, { LightEmission = 1, Size = NumberSequence.new(1.2, 0), Speed = NumberRange.new(2, 3), Lifetime = NumberRange.new(0.4, 0.8) })
	end
	function twists.EspressoMachine()
		local b = back + Vector3.new(0, 1.5, 0)
		prop(P.torso, "Block", Vector3.new(3, 3, 2.4), CFrame.new(b), C(190, 30, 35), Enum.Material.Metal)
		prop(P.torso, "Block", Vector3.new(3.1, 0.4, 2.5), CFrame.new(b + Vector3.new(0, 1.7, 0)), C(220, 220, 225), Enum.Material.Metal)
		prop(P.torso, "Block", Vector3.new(0.4, 0.8, 0.4), CFrame.new(b + Vector3.new(0, 0.2, 1.4)), C(220, 220, 225), Enum.Material.Metal)
		prop(P.torso, "Cyl", Vector3.new(0.8, 0.8, 0.8), CFrame.new(b + Vector3.new(0, -0.8, 1.5)) * up, C(255, 255, 255))
		for _, x in ipairs({ -0.8, 0.8 }) do
			prop(P.torso, "Cyl", Vector3.new(0.3, 0.6, 0.6), CFrame.new(b + Vector3.new(x, 0.8, 1.25)) * fwd, C(30, 30, 30))
		end
		local top = prop(P.torso, "Block", Vector3.new(1, 0.2, 1), CFrame.new(b + Vector3.new(0, 2, 0)), C(0, 0, 0), nil, { Transparency = 1 })
		particles(top, "smoke_main.dds", C(255, 255, 255), 6)
	end
	function twists.CroissantCrown()
		for i = -2, 2 do
			local a = rad(i * 28)
			local p = headTop + Vector3.new(math.sin(a) * 1.4, 0.4 - math.abs(i) * 0.15, math.cos(a) * 0.3)
			prop(P.head, "Ball", Vector3.one * (1.3 - math.abs(i) * 0.2), CFrame.new(p), C(215, 140, 55), Enum.Material.Sand)
		end
		for i = 0, 4 do
			local a = i / 5 * math.pi * 2
			prop(P.head, "Block", Vector3.new(0.3, 0.9, 0.3), CFrame.new(headTop + Vector3.new(math.cos(a) * 0.7, 1.4, math.sin(a) * 0.7)), C(255, 200, 40), Enum.Material.Foil)
		end
		prop(P.head, "Cyl", Vector3.new(0.4, 1.8, 1.8), CFrame.new(headTop + Vector3.new(0, 1.0, 0)) * up, C(255, 200, 40), Enum.Material.Foil)
	end
	function twists.GondolaHat()
		prop(P.head, "Cyl", Vector3.new(0.15, 3.8, 3.8), CFrame.new(headTop + Vector3.new(0, 0.1, 0)) * up, C(235, 205, 130), Enum.Material.Fabric)
		prop(P.head, "Cyl", Vector3.new(1.0, 2.3, 2.3), CFrame.new(headTop + Vector3.new(0, 0.6, 0)) * up, C(235, 205, 130), Enum.Material.Fabric)
		prop(P.head, "Cyl", Vector3.new(0.35, 2.35, 2.35), CFrame.new(headTop + Vector3.new(0, 0.4, 0)) * up, C(30, 30, 30))
		local side = chest + Vector3.new(2.4, 1, -1)
		prop(P.torso, "Block", Vector3.new(0.3, 9, 0.3), CFrame.new(side) * A(rad(20), 0, rad(-8)), C(120, 80, 40), Enum.Material.Wood)
		prop(P.torso, "Block", Vector3.new(0.2, 2, 0.9), CFrame.new(side + Vector3.new(-0.6, -4.3, -1.5)) * A(rad(20), 0, rad(-8)), C(120, 80, 40), Enum.Material.Wood)
	end
	function twists.ChefHat()
		prop(P.head, "Cyl", Vector3.new(2.6, 2.2, 2.2), CFrame.new(headTop + Vector3.new(0, 1.2, 0)) * up, C(255, 255, 255), Enum.Material.Fabric)
		for i = 0, 3 do
			local a = i / 4 * math.pi * 2
			prop(P.head, "Ball", Vector3.one * 1.5, CFrame.new(headTop + Vector3.new(math.cos(a) * 0.7, 2.7, math.sin(a) * 0.7)), C(255, 255, 255), Enum.Material.Fabric)
		end
		local s = snout + Vector3.new(0, -0.1, 0.1)
		prop(P.head, "Block", Vector3.new(1.0, 0.3, 0.35), CFrame.new(s + Vector3.new(-0.5, 0, 0)) * A(0, 0, rad(-15)), C(25, 20, 20))
		prop(P.head, "Block", Vector3.new(1.0, 0.3, 0.35), CFrame.new(s + Vector3.new(0.5, 0, 0)) * A(0, 0, rad(15)), C(25, 20, 20))
	end
	function twists.StormCloud()
		local c = headTop + Vector3.new(0, 3.2, -0.5)
		for _, o in ipairs({ Vector3.new(0, 0, 0), Vector3.new(1.4, -0.2, 0.3), Vector3.new(-1.4, -0.2, -0.2), Vector3.new(0.5, 0.6, -0.6), Vector3.new(-0.6, 0.5, 0.6) }) do
			prop(P.head, "Ball", Vector3.one * 2.2, CFrame.new(c + o), C(110, 115, 130))
		end
		prop(P.head, "Block", Vector3.new(0.3, 1.2, 0.3), CFrame.new(c + Vector3.new(0.3, -1.5, 0.4)) * A(0, 0, rad(25)), C(255, 240, 60), Enum.Material.Neon)
		prop(P.head, "Block", Vector3.new(0.3, 1.0, 0.3), CFrame.new(c + Vector3.new(0.1, -2.3, 0.4)) * A(0, 0, rad(-25)), C(255, 240, 60), Enum.Material.Neon)
	end
	function twists.RavioliArmor()
		local tz = { tLo.Z + 0.5, (tLo.Z + tHi.Z) / 2, tHi.Z - 0.5 }
		for _, z in ipairs(tz) do
			for _, x in ipairs({ -0.9, 0.9 }) do
				local p = Vector3.new(x, tHi.Y + 0.35, z)
				prop(P.torso, "Block", Vector3.new(1.7, 0.45, 1.7), CFrame.new(p) * A(0, 0, rad(x > 0 and -12 or 12)), C(245, 215, 150))
				prop(P.torso, "Block", Vector3.new(1.9, 0.25, 1.9), CFrame.new(p - Vector3.new(0, 0.12, 0)) * A(0, 0, rad(x > 0 and -12 or 12)), C(225, 185, 110))
			end
		end
	end
	function twists.GoldenCrown()
		prop(P.head, "Cyl", Vector3.new(0.7, 2.2, 2.2), CFrame.new(headTop + Vector3.new(0, 0.4, 0)) * up, C(255, 200, 40), Enum.Material.Foil)
		for i = 0, 5 do
			local a = i / 6 * math.pi * 2
			prop(P.head, "Block", Vector3.new(0.35, 1.0, 0.35), CFrame.new(headTop + Vector3.new(math.cos(a) * 0.95, 1.1, math.sin(a) * 0.95)), C(255, 200, 40), Enum.Material.Foil)
			prop(P.head, "Ball", Vector3.one * 0.4, CFrame.new(headTop + Vector3.new(math.cos(a) * 0.95, 1.7, math.sin(a) * 0.95)), C(230, 30, 60), Enum.Material.Neon)
		end
		prop(P.torso, "Block", Vector3.new(4, 0.2, 6), CFrame.new(back + Vector3.new(0, -0.2, -1.5)) * A(rad(-15), 0, 0), C(180, 20, 30), Enum.Material.Fabric)
	end
	function twists.CosmicMug()
		local c = chest + Vector3.new(0, 0.6, 1.4)
		prop(P.torso, "Cyl", Vector3.new(3, 2.6, 2.6), CFrame.new(c) * up, C(60, 20, 110))
		prop(P.torso, "Cyl", Vector3.new(0.2, 2.3, 2.3), CFrame.new(c + Vector3.new(0, 1.45, 0)) * up, C(200, 120, 255), Enum.Material.Neon)
		prop(P.torso, "Block", Vector3.new(0.4, 1.6, 0.4), CFrame.new(c + Vector3.new(1.65, 0, 0)), C(60, 20, 110))
		local planets = { { Vector3.new(3.5, 3, -1), 1.2, C(255, 120, 60) }, { Vector3.new(-3.5, 4, 1), 0.9, C(80, 200, 255) }, { Vector3.new(0, 6, -2.5), 1.5, C(255, 220, 100) } }
		for _, pl in ipairs(planets) do
			local p = prop(P.torso, "Ball", Vector3.one * pl[2], CFrame.new(back + pl[1]), pl[3], Enum.Material.Neon)
			prop(P.torso, "Cyl", Vector3.new(0.1, pl[2] * 1.9, pl[2] * 1.9), CFrame.new(p.Position) * A(rad(20), 0, rad(90)), C(255, 255, 255), Enum.Material.Neon, { Transparency = 0.4 })
		end
	end
	function twists.LasagnaThrone()
		local colors = { C(250, 215, 120), C(200, 50, 35), C(255, 240, 200) }
		local z = tLo.Z - 1.2
		for i = 0, 8 do
			prop(P.torso, "Block", Vector3.new(7, 0.8, 1.2), CFrame.new(0, 0.4 + i * 0.8, z), colors[i % 3 + 1])
		end
		for _, x in ipairs({ -3.8, 3.8 }) do
			for i = 0, 2 do
				prop(P.torso, "Block", Vector3.new(1, 0.8, 6), CFrame.new(x, 0.4 + i * 0.8, (tLo.Z + tHi.Z) / 2), colors[i % 3 + 1])
			end
		end
	end

	assert(twists[def.Twist], "no twist " .. def.Twist)
	twists[def.Twist]()

	-- rarity look: glow + sparkles in the rarity colour
	local rarity = Config.Rarities[def.Rarity]
	local root = m.PrimaryPart
	if rarity.Glow > 0 then
		local l = Instance.new("PointLight")
		l.Name = "RarityGlow"; l.Color = rarity.Color; l.Brightness = rarity.Glow; l.Range = 10 + rarity.Glow * 3
		l.Parent = root
	end
	if rarity.Particles > 0 then
		local cf, size = m:GetBoundingBox()
		local box = Instance.new("Part")
		box.Name = "Aura"; box.Transparency = 1; box.CanCollide = false; box.CanTouch = false; box.CanQuery = false
		box.Massless = true; box.Anchored = false; box.Size = size; box.CFrame = cf
		box:SetAttribute("Prop", true)
		local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = box; w.Parent = box
		box.Parent = m
		local e = Instance.new("ParticleEmitter")
		e.Name = "RarityAura"; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Shape = Enum.ParticleEmitterShape.Box; e.Color = ColorSequence.new(rarity.Color); e.Rate = rarity.Particles
		e.LightEmission = 1; e.Size = NumberSequence.new(0.5, 0); e.Speed = NumberRange.new(0.5, 1.5)
		e.Lifetime = NumberRange.new(1, 2); e.Parent = box
	end
	local cf, size = m:GetBoundingBox()
	local label = Instance.new("Attachment")
	label.Name = "LabelAnchor"; label.Parent = root
	label.WorldPosition = Vector3.new(0, cf.Position.Y + size.Y / 2 + 1, 0)

	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = (d == root) end
	end
	m:ScaleTo(Config.BrainrotBaseScale * rarity.Scale)
	m:SetAttribute("Rarity", def.Rarity)
	m.Parent = folder
	return m
end

local made = {}
for _, def in ipairs(Config.Brainrots) do
	local m = build(def)
	local _, s = m:GetBoundingBox()
	table.insert(made, ("%s %.1fx%.1fx%.1f"):format(def.Name, s.X, s.Y, s.Z))
end
return table.concat(made, "\n")
