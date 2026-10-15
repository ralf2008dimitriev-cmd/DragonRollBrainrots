-- Edit-mode build: makes ReplicatedStorage.Brainrots — blocky Italian-brainrot characters (no dragon).
-- Each model: anchored invisible Root at the feet (model pivot), parts welded to it, and Motor6Ds named
-- Head / WingL / WingR in a Joints folder so the client idle animator (Movement.client.lua) can wiggle them.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Config:Clone()) -- clone dodges the plugin require cache

local folder = RS:FindFirstChild("Brainrots") or Instance.new("Folder")
folder.Name = "Brainrots"; folder.Parent = RS
folder:ClearAllChildren()

local C = Color3.fromRGB
local A = CFrame.Angles
local rad = math.rad
local V3 = Vector3.new

local function builder(name)
	local m = Instance.new("Model"); m.Name = name
	local joints = Instance.new("Folder"); joints.Name = "Joints"; joints.Parent = m
	local function raw(n, size, cf)
		local p = Instance.new("Part")
		p.Name = n; p.Size = size; p.CFrame = cf
		p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.Massless = true
		p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = m
		return p
	end
	local root = raw("Root", V3(0.5, 0.5, 0.5), CFrame.new())
	root.Transparency = 1; root.Anchored = true
	m.PrimaryPart = root
	local groups = { body = root }
	local b = {}

	-- movable group around a pivot point, driven by a Motor6D called motorName
	function b.pivot(group, motorName, pos)
		local pv = raw("Pivot_" .. motorName, V3(0.2, 0.2, 0.2), CFrame.new(pos))
		pv.Transparency = 1
		local mo = Instance.new("Motor6D")
		mo.Name = motorName; mo.Part0 = root; mo.Part1 = pv
		mo.C0 = root.CFrame:ToObjectSpace(CFrame.new(pos)); mo.C1 = CFrame.identity
		mo.Parent = joints
		groups[group] = pv
	end

	-- shape: block | ball | cyl (vertical) | cylx | cylz | wedge
	function b.add(group, shape, size, at, color, material, props)
		local cf = typeof(at) == "CFrame" and at or CFrame.new(at)
		if shape == "cyl" then cf *= A(0, 0, rad(90)) elseif shape == "cylz" then cf *= A(0, rad(90), 0) end
		if typeof(size) == "number" then size = V3(size, size, size) end
		local p
		if shape == "wedge" then
			p = Instance.new("WedgePart")
			p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.Massless = true
			p.Size = size; p.CFrame = cf; p.Material = Enum.Material.SmoothPlastic; p.Parent = m
		else
			p = raw("Part", size, cf)
			if shape == "ball" then p.Shape = Enum.PartType.Ball
			elseif shape:sub(1, 3) == "cyl" then p.Shape = Enum.PartType.Cylinder end
		end
		p.Name = props and props.Name or "Part"
		p.Color = color
		if material then p.Material = material end
		for k, v in pairs(props or {}) do if k ~= "Name" then p[k] = v end end
		local w = Instance.new("WeldConstraint"); w.Part0 = groups[group or "body"]; w.Part1 = p; w.Parent = p
		return p
	end

	-- cartoon eyes facing +Z (front). Named Eye* so mutations keep them readable.
	function b.eyes(group, center, gap, d)
		for _, x in ipairs({ -gap, gap }) do
			b.add(group, "ball", d, center + V3(x, 0, 0), C(255, 255, 255), nil, { Name = "EyeWhite" })
			b.add(group, "ball", d * 0.5, center + V3(x, 0, d * 0.32), C(15, 15, 20), nil, { Name = "EyePupil" })
		end
	end
	function b.smile(group, at, w)
		b.add(group, "block", V3(w, 0.18, 0.15), at, C(40, 20, 20), nil, { Name = "Mouth" })
		b.add(group, "block", V3(0.18, 0.3, 0.15), at + V3(-w / 2, 0.1, 0), C(40, 20, 20), nil, { Name = "Mouth" })
		b.add(group, "block", V3(0.18, 0.3, 0.15), at + V3(w / 2, 0.1, 0), C(40, 20, 20), nil, { Name = "Mouth" })
	end
	-- thin legs from the ground to `top`, with sneakers
	function b.legs(spots, top, d, color, shoe)
		for _, s in ipairs(spots) do
			local x, z = s[1], s[2]
			b.add("body", "cyl", V3(top - 0.4, d, d), V3(x, 0.4 + (top - 0.4) / 2, z), color)
			b.add("body", "block", V3(d + 0.5, 0.45, d + 0.9), V3(x, 0.3, z + 0.25), shoe or C(230, 40, 50))
			b.add("body", "block", V3(d + 0.55, 0.15, d + 0.95), V3(x, 0.07, z + 0.25), C(255, 255, 255))
		end
	end
	-- arm hanging from a shoulder, as group armL/armR with motors WingL/WingR
	function b.arm(side, shoulder, length, d, color, angle)
		local g = side < 0 and "armL" or "armR"
		b.pivot(g, side < 0 and "WingL" or "WingR", shoulder)
		local tilt = A(0, 0, rad((angle or 20) * side))
		local cf = CFrame.new(shoulder) * tilt * CFrame.new(0, -length / 2, 0)
		b.add(g, "cyl", V3(length, d, d), cf, color)
		b.add(g, "ball", d * 1.6, CFrame.new(shoulder) * tilt * CFrame.new(0, -length, 0), color)
		return g, (CFrame.new(shoulder) * tilt * CFrame.new(0, -length, 0)).Position
	end
	return m, b
end

local looks = {}

function looks.SneakerSardine(b)
	local body = C(150, 175, 205)
	b.add("body", "block", V3(2, 2.2, 3.6), V3(0, 3.2, 0), body, Enum.Material.Foil)
	b.add("body", "block", V3(1.9, 0.8, 3.4), V3(0, 2.45, 0.05), C(240, 245, 250))
	b.add("body", "block", V3(0.3, 1.8, 1.2), CFrame.new(0, 3.6, -2.2) * A(rad(35), 0, 0), body)
	b.add("body", "block", V3(0.3, 1.8, 1.2), CFrame.new(0, 2.8, -2.2) * A(rad(-35), 0, 0), body)
	b.pivot("head", "Head", V3(0, 3.2, 1.6))
	b.add("head", "block", V3(1.9, 2, 1.2), V3(0, 3.3, 2.3), body, Enum.Material.Foil)
	b.eyes("head", V3(0, 3.7, 2.9), 0.5, 0.6)
	b.add("head", "block", V3(1, 0.25, 0.2), V3(0, 2.8, 2.95), C(50, 30, 40), nil, { Name = "Mouth" })
	b.arm(-1, V3(-1.05, 3.3, 0.6), 1.0, 0.3, body, 50)
	b.arm(1, V3(1.05, 3.3, 0.6), 1.0, 0.3, body, 50)
	b.legs({ { -0.5, 0 }, { 0.5, 0 } }, 2.2, 0.35, C(245, 205, 170))
end

function looks.Toast(b)
	local crust, bread = C(170, 110, 60), C(235, 190, 120)
	b.add("body", "block", V3(3.2, 3.2, 0.5), V3(0, 3.3, -0.05), crust)
	b.add("body", "cylz", V3(0.5, 1.8, 1.8), V3(-0.75, 4.9, -0.05), crust)
	b.add("body", "cylz", V3(0.5, 1.8, 1.8), V3(0.75, 4.9, -0.05), crust)
	b.add("body", "block", V3(2.8, 2.9, 0.55), V3(0, 3.3, 0.05), bread)
	b.add("body", "cylz", V3(0.55, 1.45, 1.45), V3(-0.75, 4.85, 0.05), bread)
	b.add("body", "cylz", V3(0.55, 1.45, 1.45), V3(0.75, 4.85, 0.05), bread)
	b.pivot("head", "Head", V3(0, 3.6, 0.3))
	b.eyes("head", V3(0, 4.0, 0.4), 0.55, 0.6)
	b.smile("head", V3(0, 3.1, 0.4), 0.8)
	b.add("head", "ball", 0.4, V3(-1, 3.4, 0.35), C(255, 140, 150), nil, { Name = "Cheek" })
	b.add("head", "ball", 0.4, V3(1, 3.4, 0.35), C(255, 140, 150), nil, { Name = "Cheek" })
	b.arm(-1, V3(-1.6, 3.4, 0), 1.3, 0.25, crust, 130)
	b.arm(1, V3(1.6, 3.4, 0), 1.3, 0.25, crust, 130)
	b.legs({ { -0.6, 0 }, { 0.6, 0 } }, 1.8, 0.28, crust, C(60, 120, 230))
end

function looks.Potato(b)
	local skin = C(190, 150, 95)
	b.add("body", "ball", 3.4, V3(0, 2.6, 0), skin, Enum.Material.Sand)
	for _, o in ipairs({ V3(1.2, 3.2, 0.9), V3(-1.3, 2.2, 0.8), V3(0.4, 1.4, 1.3), V3(-0.6, 3.8, 0.6) }) do
		b.add("body", "ball", 0.35, V3(0, 2.6, 0) + o, C(140, 105, 60), nil, { Name = "Spot" })
	end
	b.pivot("head", "Head", V3(0, 3.6, 0))
	b.add("head", "cyl", V3(0.15, 2.4, 2.4), V3(0, 4.25, 0), C(30, 30, 35))
	b.add("head", "cyl", V3(1, 1.5, 1.5), V3(0, 4.8, 0), C(30, 30, 35))
	b.add("head", "cyl", V3(0.25, 1.55, 1.55), V3(0, 4.4, 0), C(200, 40, 40))
	b.eyes("head", V3(0, 3.1, 1.45), 0.5, 0.55)
	b.add("head", "block", V3(0.7, 0.15, 0.15), V3(0, 2.4, 1.6), C(40, 20, 20), nil, { Name = "Mouth" })
	b.arm(-1, V3(-1.6, 2.6, 0.2), 1.1, 0.25, skin, 25)
	b.arm(1, V3(1.6, 2.6, 0.2), 1.0, 0.25, skin, 150) -- hand to chin: thinking
	b.legs({ { -0.6, 0 }, { 0.6, 0 } }, 1.2, 0.28, skin, C(90, 60, 40))
end

function looks.PizzaPenguin(b)
	local black, white = C(30, 30, 40), C(245, 245, 245)
	b.add("body", "ball", 3, V3(0, 2.3, 0), black)
	b.add("body", "ball", 2.4, V3(0, 2.2, 0.5), white)
	b.add("body", "block", V3(0.8, 0.3, 1.1), V3(-0.6, 0.15, 0.6), C(255, 150, 30))
	b.add("body", "block", V3(0.8, 0.3, 1.1), V3(0.6, 0.15, 0.6), C(255, 150, 30))
	b.pivot("head", "Head", V3(0, 3.6, 0))
	b.add("head", "ball", 2.2, V3(0, 4.4, 0), black)
	b.add("head", "ball", 1.6, V3(0, 4.3, 0.45), white)
	b.add("head", "block", V3(0.5, 0.35, 0.7), V3(0, 4.1, 1.25), C(255, 150, 30))
	b.eyes("head", V3(0, 4.6, 1.05), 0.35, 0.45)
	b.add("head", "cyl", V3(1.2, 1.5, 1.5), V3(0, 5.75, 0), white, Enum.Material.Fabric)
	b.add("head", "ball", 1.1, V3(-0.4, 6.4, 0), white, Enum.Material.Fabric)
	b.add("head", "ball", 1.1, V3(0.4, 6.4, 0), white, Enum.Material.Fabric)
	b.arm(-1, V3(-1.4, 3, 0), 1.3, 0.35, black, 25)
	local g, hand = b.arm(1, V3(1.4, 3, 0), 1.0, 0.35, black, 70)
	b.add(g, "cyl", V3(0.2, 2.4, 2.4), hand + V3(0.4, 0.2, 0.4), C(230, 160, 70))
	b.add(g, "cyl", V3(0.22, 2.0, 2.0), hand + V3(0.4, 0.22, 0.4), C(255, 200, 70))
	for i = 1, 4 do
		local a = i / 4 * math.pi * 2
		b.add(g, "cyl", V3(0.24, 0.45, 0.45), hand + V3(0.4 + math.cos(a) * 0.55, 0.24, 0.4 + math.sin(a) * 0.55), C(200, 40, 30))
	end
end

function looks.WalkingFridge(b)
	local white = C(235, 240, 245)
	b.add("body", "block", V3(2.6, 4.4, 2.2), V3(0, 3.6, 0), white)
	b.add("body", "block", V3(2.62, 0.12, 2.22), V3(0, 4.4, 0), C(170, 175, 185))
	b.add("body", "block", V3(0.18, 1.2, 0.25), V3(1, 5.0, 1.15), C(160, 165, 175), Enum.Material.Metal)
	b.add("body", "block", V3(0.18, 1.6, 0.25), V3(1, 3.4, 1.15), C(160, 165, 175), Enum.Material.Metal)
	for i, c in ipairs({ C(255, 80, 80), C(80, 200, 255), C(255, 220, 60) }) do
		b.add("body", "block", V3(0.4, 0.4, 0.12), V3(-0.8 + i * 0.4, 2.6 + (i % 2) * 0.4, 1.12), c, nil, { Name = "Magnet" })
	end
	b.pivot("head", "Head", V3(0, 5.2, 0.6))
	b.eyes("head", V3(-0.2, 5.1, 1.15), 0.45, 0.55)
	b.smile("head", V3(-0.2, 4.65, 1.16), 0.6)
	b.arm(-1, V3(-1.35, 4.2, 0), 1.4, 0.3, C(200, 205, 215), 25)
	b.arm(1, V3(1.35, 4.2, 0), 1.4, 0.3, C(200, 205, 215), 25)
	b.legs({ { -0.6, 0 }, { 0.6, 0 } }, 1.4, 0.32, C(200, 205, 215))
end

function looks.BananaBallerina(b)
	local yellow = C(255, 225, 60)
	for i = 0, 3 do
		b.add("body", "block", V3(1.3, 1.1, 1.3), CFrame.new(math.sin(i * 0.5) * 0.35, 2.9 + i * 1.0, 0) * A(0, 0, rad(-i * 7)), yellow)
	end
	b.add("body", "block", V3(0.5, 0.6, 0.5), V3(0.7, 6.8, 0), C(110, 80, 40))
	b.add("body", "cyl", V3(0.5, 3.2, 3.2), V3(0, 2.6, 0), C(255, 150, 200), Enum.Material.Fabric)
	b.add("body", "cyl", V3(0.3, 3.6, 3.6), V3(0, 2.35, 0), C(255, 255, 255), Enum.Material.Fabric)
	b.pivot("head", "Head", V3(0.3, 4.8, 0))
	b.eyes("head", V3(0.35, 5.1, 0.65), 0.35, 0.45)
	b.add("head", "block", V3(0.4, 0.12, 0.12), V3(0.35, 4.6, 0.7), C(200, 40, 80), nil, { Name = "Mouth" })
	b.arm(-1, V3(-0.6, 4.0, 0), 1.5, 0.22, yellow, 150)
	b.arm(1, V3(0.9, 4.2, 0), 1.5, 0.22, yellow, 150)
	b.legs({ { -0.35, 0 }, { 0.35, 0 } }, 2.3, 0.25, C(255, 220, 230), C(255, 160, 200))
end

function looks.NinjaCoffee(b)
	b.add("body", "cyl", V3(2.8, 2.6, 2.6), V3(0, 2.8, 0), C(250, 250, 245))
	b.add("body", "cyl", V3(0.15, 2.4, 2.4), V3(0, 4.2, 0), C(110, 65, 35))
	b.add("body", "block", V3(0.35, 1.4, 0.35), V3(1.5, 2.9, 0), C(250, 250, 245))
	b.add("body", "block", V3(0.25, 4.5, 0.25), CFrame.new(-0.4, 3.4, -1.4) * A(0, 0, rad(-35)), C(210, 215, 225), Enum.Material.Metal)
	b.add("body", "block", V3(0.5, 0.3, 0.5), CFrame.new(0.9, 5.0, -1.4) * A(0, 0, rad(-35)), C(30, 30, 30))
	b.pivot("head", "Head", V3(0, 3.6, 0))
	b.add("head", "cyl", V3(0.5, 2.7, 2.7), V3(0, 3.7, 0), C(210, 30, 40), Enum.Material.Fabric)
	b.add("head", "block", V3(0.3, 0.3, 1.4), CFrame.new(-0.6, 3.6, -1.8) * A(rad(-20), 0, 0), C(210, 30, 40), Enum.Material.Fabric)
	b.add("head", "block", V3(0.3, 0.3, 1.2), CFrame.new(-0.2, 3.5, -1.8) * A(rad(-35), 0, 0), C(210, 30, 40), Enum.Material.Fabric)
	b.eyes("head", V3(0, 3.0, 1.3), 0.45, 0.5)
	b.add("head", "block", V3(0.6, 0.15, 0.15), CFrame.new(-0.45, 3.4, 1.45) * A(0, 0, rad(-15)), C(20, 20, 20), nil, { Name = "Brow" })
	b.add("head", "block", V3(0.6, 0.15, 0.15), CFrame.new(0.45, 3.4, 1.45) * A(0, 0, rad(15)), C(20, 20, 20), nil, { Name = "Brow" })
	b.arm(-1, V3(-1.35, 3, 0), 1.2, 0.28, C(30, 30, 35), 30)
	b.arm(1, V3(1.35, 3, 0), 1.2, 0.28, C(30, 30, 35), 30)
	b.legs({ { -0.5, 0 }, { 0.5, 0 } }, 1.5, 0.3, C(30, 30, 35), C(30, 30, 35))
end

function looks.FlipFlopShark(b)
	local blue = C(105, 140, 175)
	b.add("body", "block", V3(2, 2.4, 4.2), V3(0, 3.4, 0), blue)
	b.add("body", "block", V3(1.9, 1, 3.8), V3(0, 2.6, 0.1), C(245, 245, 250))
	b.add("body", "wedge", V3(0.3, 1.6, 1.6), CFrame.new(0, 5.3, -0.4), blue)
	b.add("body", "block", V3(0.3, 2, 1.2), CFrame.new(0, 3.9, -2.5) * A(rad(40), 0, 0), blue)
	b.add("body", "block", V3(0.3, 2, 1.2), CFrame.new(0, 2.9, -2.5) * A(rad(-40), 0, 0), blue)
	b.pivot("head", "Head", V3(0, 3.4, 1.8))
	b.add("head", "block", V3(1.8, 1.8, 1.4), V3(0, 3.5, 2.6), blue)
	b.eyes("head", V3(0, 4.0, 3.25), 0.55, 0.5)
	for i = -3, 3 do b.add("head", "wedge", V3(0.2, 0.3, 0.2), CFrame.new(i * 0.22, 2.95, 3.3) * A(rad(180), 0, 0), C(255, 255, 255), nil, { Name = "Tooth" }) end
	b.arm(-1, V3(-1.05, 3.6, 0.8), 1.0, 0.3, blue, 60)
	b.arm(1, V3(1.05, 3.6, 0.8), 1.0, 0.3, blue, 60)
	for _, s in ipairs({ { -0.6, 0.4 }, { 0.6, 0.4 }, { 0, -0.8 } }) do
		b.add("body", "cyl", V3(2.0, 0.35, 0.35), V3(s[1], 1.2, s[2]), C(245, 210, 180))
		b.add("body", "block", V3(0.9, 0.12, 1.5), V3(s[1], 0.06, s[2] + 0.3), C(40, 120, 255), nil, { Name = "FlipFlop" })
		b.add("body", "block", V3(0.7, 0.2, 0.15), V3(s[1], 0.25, s[2] + 0.5), C(255, 255, 255), nil, { Name = "Strap" })
	end
end

function looks.WasherCat(b)
	b.add("body", "block", V3(3, 3, 2.6), V3(0, 1.6, 0), C(240, 242, 245))
	b.add("body", "cylz", V3(0.2, 2.1, 2.1), V3(0, 1.5, 1.3), C(160, 165, 175), Enum.Material.Metal)
	b.add("body", "cylz", V3(0.22, 1.6, 1.6), V3(0, 1.5, 1.32), C(120, 190, 255), Enum.Material.Glass, { Transparency = 0.2 })
	b.add("body", "block", V3(3, 0.5, 0.3), V3(0, 2.9, 1.2), C(80, 85, 95))
	b.add("body", "cylz", V3(0.2, 0.35, 0.35), V3(0.9, 2.9, 1.38), C(255, 80, 80))
	b.pivot("head", "Head", V3(0, 3.3, 0))
	local orange = C(245, 150, 60)
	b.add("head", "block", V3(2.2, 1.8, 1.8), V3(0, 4.1, 0.1), orange)
	b.add("head", "wedge", V3(0.3, 0.8, 0.6), CFrame.new(-0.7, 5.3, 0.1) * A(0, rad(90), 0), orange)
	b.add("head", "wedge", V3(0.3, 0.8, 0.6), CFrame.new(0.7, 5.3, 0.1) * A(0, rad(90), 0), orange)
	b.eyes("head", V3(0, 4.35, 1.0), 0.5, 0.55)
	b.add("head", "block", V3(0.3, 0.2, 0.15), V3(0, 3.9, 1.05), C(255, 130, 160), nil, { Name = "Nose" })
	for _, x in ipairs({ -1, 1 }) do
		b.add("head", "block", V3(0.9, 0.06, 0.06), V3(x * 0.9, 3.85, 1.0), C(30, 30, 30), nil, { Name = "Whisker" })
	end
	b.arm(-1, V3(-1.0, 3.3, 0.9), 0.6, 0.35, orange, 90)
	b.arm(1, V3(1.0, 3.3, 0.9), 0.6, 0.35, orange, 90)
end

function looks.PlaneCroc(b)
	local green = C(70, 140, 60)
	b.add("body", "block", V3(1.8, 1.6, 5.2), V3(0, 3.0, 0), green)
	b.add("body", "block", V3(1.7, 0.6, 4.8), V3(0, 2.3, 0.1), C(200, 220, 140))
	b.add("body", "block", V3(0.25, 1.8, 1.2), V3(0, 4.3, -2.3), C(180, 185, 195), Enum.Material.Metal)
	b.add("body", "block", V3(2.6, 0.2, 0.9), V3(0, 3.4, -2.4), C(180, 185, 195), Enum.Material.Metal)
	for _, x in ipairs({ -0.6, 0.6 }) do
		b.add("body", "cyl", V3(1.2, 0.2, 0.2), V3(x, 1.2, 0.8), C(60, 60, 60))
		b.add("body", "cylx", V3(0.3, 0.7, 0.7), V3(x, 0.35, 0.8), C(25, 25, 25))
	end
	b.add("body", "cylx", V3(0.3, 0.7, 0.7), V3(0, 0.35, -1.6), C(25, 25, 25))
	b.add("body", "cyl", V3(2.2, 0.2, 0.2), V3(0, 1.4, -1.6), C(60, 60, 60))
	b.pivot("head", "Head", V3(0, 3.0, 2.4))
	b.add("head", "block", V3(1.4, 0.9, 2.2), V3(0, 2.8, 3.5), green)
	for i = -2, 2 do b.add("head", "wedge", V3(0.2, 0.3, 0.2), CFrame.new(i * 0.28, 2.25, 4.4) * A(rad(180), 0, 0), C(255, 255, 255), nil, { Name = "Tooth" }) end
	b.eyes("head", V3(0, 3.6, 2.6), 0.45, 0.5)
	for _, side in ipairs({ -1, 1 }) do
		local g = side < 0 and "armL" or "armR"
		b.pivot(g, side < 0 and "WingL" or "WingR", V3(side * 0.9, 3.0, 0.2))
		b.add(g, "block", V3(4.2, 0.25, 1.6), V3(side * 3.0, 3.0, 0.2), C(180, 185, 195), Enum.Material.Metal)
		b.add(g, "cylz", V3(1.2, 0.55, 0.55), V3(side * 2.2, 2.7, 0.5), C(60, 60, 70), Enum.Material.Metal)
		b.add(g, "block", V3(0.3, 0.27, 1.62), V3(side * 5.0, 3.0, 0.2), C(230, 40, 40))
	end
end

function looks.MelonGorilla(b)
	local fur = C(60, 60, 70)
	b.add("body", "block", V3(2.8, 2.6, 2), V3(0, 2.9, 0), fur)
	b.add("body", "block", V3(2, 1.8, 0.3), V3(0, 2.9, 1.05), C(120, 115, 125))
	b.add("body", "block", V3(0.8, 1.6, 0.9), V3(-0.7, 0.8, 0), fur)
	b.add("body", "block", V3(0.8, 1.6, 0.9), V3(0.7, 0.8, 0), fur)
	b.pivot("head", "Head", V3(0, 4.2, 0))
	b.add("head", "ball", 2.8, V3(0, 5.3, 0), C(60, 150, 60))
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		b.add("head", "block", V3(0.18, 2.6, 0.18), CFrame.new(V3(math.cos(a) * 1.28, 5.3, math.sin(a) * 1.28)), C(35, 100, 40), nil, { Name = "Stripe" })
	end
	b.add("head", "block", V3(1.4, 0.6, 0.2), V3(0, 4.7, 1.3), C(230, 50, 60), nil, { Name = "Mouth" })
	for _, x in ipairs({ -0.4, 0, 0.4 }) do b.add("head", "block", V3(0.12, 0.2, 0.05), V3(x, 4.75, 1.41), C(20, 20, 20), nil, { Name = "Seed" }) end
	b.eyes("head", V3(0, 5.6, 1.2), 0.5, 0.55)
	b.arm(-1, V3(-1.6, 3.8, 0), 3.2, 0.6, fur, 15)
	b.arm(1, V3(1.6, 3.8, 0), 3.2, 0.6, fur, 15)
end

function looks.PhoneOctopus(b)
	local pink = C(205, 95, 175)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2 + 0.5
		b.add("body", "cyl", V3(2.4, 0.5, 0.5), CFrame.new(math.cos(a) * 1.0, 1.0, math.sin(a) * 1.0) * A(0, -a, 0) * A(0, 0, rad(-55)), pink)
	end
	b.pivot("head", "Head", V3(0, 2.2, 0))
	b.add("head", "ball", 3.2, V3(0, 3.6, 0), pink)
	for _, o in ipairs({ V3(0.9, 4.6, 0.9), V3(-1.1, 4.0, 0.9), V3(0.2, 5.0, -0.8) }) do
		b.add("head", "ball", 0.45, o, C(240, 150, 215), nil, { Name = "Spot" })
	end
	b.eyes("head", V3(0, 3.5, 1.4), 0.55, 0.75)
	b.add("head", "block", V3(0.5, 0.15, 0.15), V3(0, 2.75, 1.5), C(80, 20, 60), nil, { Name = "Mouth" })
	b.arm(-1, V3(-1.4, 2.6, 0.3), 1.6, 0.45, pink, 35)
	local g, hand = b.arm(1, V3(1.4, 2.6, 0.3), 1.4, 0.45, pink, 140)
	b.add(g, "block", V3(0.5, 2.2, 0.5), CFrame.new(hand + V3(0.2, 0.5, 0.3)) * A(0, 0, rad(-20)), C(25, 25, 30))
	b.add(g, "block", V3(0.8, 0.5, 0.7), hand + V3(-0.1, 1.5, 0.3), C(25, 25, 30))
	b.add(g, "block", V3(0.8, 0.5, 0.7), hand + V3(0.5, -0.5, 0.3), C(25, 25, 30))
end

function looks.PastaGiraffe(b)
	local y, spot = C(250, 200, 80), C(170, 100, 40)
	b.add("body", "block", V3(2, 1.8, 3.4), V3(0, 3.6, 0), y)
	for _, o in ipairs({ V3(1.01, 3.8, 0.6), V3(-1.01, 3.5, -0.6), V3(1.01, 3.3, -1.0), V3(-1.01, 3.9, 0.9), V3(0, 4.51, 0) }) do
		b.add("body", "block", V3(0.5, 0.5, 0.5), o, spot, nil, { Name = "Spot" })
	end
	for _, s in ipairs({ { -0.7, 1.3 }, { 0.7, 1.3 }, { -0.7, -1.3 }, { 0.7, -1.3 } }) do
		b.add("body", "cyl", V3(2.8, 0.4, 0.4), V3(s[1], 1.4, s[2]), y)
		b.add("body", "block", V3(0.5, 0.3, 0.5), V3(s[1], 0.15, s[2]), C(80, 50, 30))
	end
	b.pivot("head", "Head", V3(0, 4.4, 1.4))
	b.add("head", "block", V3(0.7, 3.6, 0.7), CFrame.new(0, 6.0, 1.9) * A(rad(15), 0, 0), y)
	b.add("head", "block", V3(1.2, 1.1, 1.8), V3(0, 7.8, 2.6), y)
	b.add("head", "cyl", V3(0.6, 0.2, 0.2), V3(-0.35, 8.6, 2.2), spot)
	b.add("head", "cyl", V3(0.6, 0.2, 0.2), V3(0.35, 8.6, 2.2), spot)
	b.eyes("head", V3(0, 8.1, 3.4), 0.35, 0.45)
	for i, o in ipairs({ V3(0, 8.5, 2.6), V3(0.4, 8.7, 2.4), V3(-0.4, 8.6, 2.8), V3(0, 9.0, 2.6) }) do
		b.add("head", "ball", 0.8, o, C(255, 220, 120), Enum.Material.Sand, { Name = "Pasta" })
	end
	b.add("head", "ball", 0.55, V3(0.1, 9.35, 2.6), C(130, 50, 30), nil, { Name = "Meatball" })
end

function looks.ToasterRhino(b)
	local chrome = C(205, 205, 215)
	b.add("body", "block", V3(3, 2.4, 4), V3(0, 2.5, 0), chrome, Enum.Material.Metal)
	for _, x in ipairs({ -0.6, 0.6 }) do
		b.add("body", "block", V3(0.5, 0.1, 2.6), V3(x, 3.72, -0.3), C(30, 30, 30))
		b.add("body", "block", V3(0.35, 1.4, 2.2), V3(x, 4.1, -0.3), C(215, 160, 90), nil, { Name = "Toast" })
	end
	b.add("body", "block", V3(0.3, 0.3, 0.6), V3(1.6, 2.8, -1), C(30, 30, 30))
	for _, s in ipairs({ { -1, 1.3 }, { 1, 1.3 }, { -1, -1.3 }, { 1, -1.3 } }) do
		b.add("body", "block", V3(0.8, 1.3, 0.8), V3(s[1], 0.65, s[2]), C(130, 130, 140))
	end
	b.pivot("head", "Head", V3(0, 2.8, 2))
	local grey = C(130, 130, 140)
	b.add("head", "block", V3(1.8, 1.7, 1.6), V3(0, 2.9, 2.7), grey)
	b.add("head", "wedge", V3(0.5, 1.3, 0.8), CFrame.new(0, 3.9, 3.2), C(240, 235, 220), nil, { Name = "Horn" })
	b.add("head", "block", V3(0.3, 0.5, 0.2), V3(-0.7, 3.95, 2.3), grey)
	b.add("head", "block", V3(0.3, 0.5, 0.2), V3(0.7, 3.95, 2.3), grey)
	b.eyes("head", V3(0, 3.3, 3.5), 0.55, 0.45)
end

function looks.CactusElephant(b)
	b.add("body", "cyl", V3(1.2, 3, 3), V3(0, 0.6, 0), C(200, 100, 60))
	local green = C(80, 160, 70)
	b.add("body", "cyl", V3(3.4, 2.4, 2.4), V3(0, 2.8, 0), green)
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		b.add("body", "block", V3(0.08, 0.35, 0.08), V3(math.cos(a) * 1.25, 2.4 + (i % 3) * 0.6, math.sin(a) * 1.25), C(255, 255, 230), nil, { Name = "Spine" })
	end
	for _, side in ipairs({ -1, 1 }) do
		local g = side < 0 and "armL" or "armR"
		b.pivot(g, side < 0 and "WingL" or "WingR", V3(side * 1.2, 2.8, 0))
		b.add(g, "cylx", V3(0.8, 0.7, 0.7), V3(side * 1.6, 2.8, 0), green)
		b.add(g, "cyl", V3(1.4, 0.7, 0.7), V3(side * 2.0, 3.4, 0), green)
	end
	b.pivot("head", "Head", V3(0, 4.4, 0))
	local grey = C(150, 155, 170)
	b.add("head", "ball", 2.4, V3(0, 5.3, 0), grey)
	b.add("head", "block", V3(0.2, 1.8, 1.6), CFrame.new(-1.3, 5.3, -0.1) * A(0, rad(-20), 0), grey)
	b.add("head", "block", V3(0.2, 1.8, 1.6), CFrame.new(1.3, 5.3, -0.1) * A(0, rad(20), 0), grey)
	b.add("head", "cylz", V3(0.9, 0.55, 0.55), V3(0, 5.0, 1.4), grey)
	b.add("head", "cyl", V3(1.1, 0.45, 0.45), V3(0, 4.4, 1.8), grey)
	b.eyes("head", V3(0, 5.7, 1.0), 0.45, 0.45)
	b.add("head", "ball", 0.7, V3(0.5, 6.5, 0.1), C(255, 120, 180), nil, { Name = "Flower" })
end

function looks.PizzaBomber(b)
	local crust, cheese = C(220, 150, 70), C(255, 205, 70)
	-- slice = two mirrored wedges forming a triangle pointing down
	b.add("body", "wedge", V3(0.5, 4.2, 1.6), CFrame.new(-0.8, 3.6, 0) * A(0, rad(-90), 0) * A(rad(180), 0, 0), cheese)
	b.add("body", "wedge", V3(0.5, 4.2, 1.6), CFrame.new(0.8, 3.6, 0) * A(0, rad(90), 0) * A(rad(180), 0, 0), cheese)
	b.add("body", "cylx", V3(3.4, 0.8, 0.8), V3(0, 5.8, -0.05), crust)
	for _, o in ipairs({ V3(-0.6, 4.6, 0.3), V3(0.5, 4.2, 0.3), V3(0, 3.2, 0.3) }) do
		b.add("body", "cylz", V3(0.15, 0.6, 0.6), o, C(200, 40, 30), nil, { Name = "Pepperoni" })
	end
	b.add("body", "ball", 1.2, V3(0, 0.9, -0.3), C(30, 30, 35), nil, { Name = "Bomb" })
	b.add("body", "block", V3(0.15, 0.5, 0.15), V3(0, 1.6, -0.3), C(240, 200, 80))
	b.pivot("head", "Head", V3(0, 4.6, 0.3))
	b.eyes("head", V3(0, 5.0, 0.35), 0.45, 0.5)
	b.add("head", "block", V3(0.5, 0.12, 0.12), CFrame.new(-0.45, 5.45, 0.45) * A(0, 0, rad(-20)), C(20, 20, 20), nil, { Name = "Brow" })
	b.add("head", "block", V3(0.5, 0.12, 0.12), CFrame.new(0.45, 5.45, 0.45) * A(0, 0, rad(20)), C(20, 20, 20), nil, { Name = "Brow" })
	for _, side in ipairs({ -1, 1 }) do
		local g = side < 0 and "armL" or "armR"
		b.pivot(g, side < 0 and "WingL" or "WingR", V3(side * 1.4, 4.6, 0))
		b.add(g, "block", V3(2.4, 0.2, 1.2), V3(side * 2.5, 4.6, 0), C(150, 160, 175), Enum.Material.Metal)
		b.add(g, "cylz", V3(0.6, 0.35, 0.35), V3(side * 2.8, 4.6, 0.9), C(60, 60, 60))
		b.add(g, "block", V3(1.6, 0.1, 0.2), V3(side * 2.8, 4.6, 1.25), C(30, 30, 30), nil, { Name = "Propeller" })
	end
end

function looks.BulbLion(b)
	local orange = C(240, 170, 70)
	b.add("body", "block", V3(2, 1.8, 3.2), V3(0, 2.4, -0.4), orange)
	for _, s in ipairs({ { -0.6, 0.8 }, { 0.6, 0.8 }, { -0.6, -1.6 }, { 0.6, -1.6 } }) do
		b.add("body", "block", V3(0.6, 1.5, 0.6), V3(s[1], 0.75, s[2]), orange)
	end
	b.add("body", "cyl", V3(1.8, 0.2, 0.2), CFrame.new(0, 3.0, -2.4) * A(rad(-40), 0, 0), orange)
	b.add("body", "ball", 0.6, V3(0, 3.8, -2.9), C(140, 80, 30))
	b.pivot("head", "Head", V3(0, 3.4, 1.2))
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		b.add("head", "ball", 1.1, V3(math.cos(a) * 1.3, 4.6 + math.sin(a) * 1.3, 1.2), C(150, 85, 35), nil, { Name = "Mane" })
	end
	b.add("head", "ball", 2.4, V3(0, 4.6, 1.5), C(255, 245, 160), Enum.Material.Neon, { Transparency = 0.15, Name = "Bulb" })
	b.add("head", "cyl", V3(0.9, 1.1, 1.1), V3(0, 3.3, 1.5), C(170, 170, 180), Enum.Material.Metal)
	b.eyes("head", V3(0, 4.8, 2.6), 0.5, 0.5)
	local light = Instance.new("PointLight"); light.Color = C(255, 240, 160); light.Range = 12; light.Brightness = 2
	b.smile("head", V3(0, 4.1, 2.7), 0.7)
	return light
end

function looks.RocketTurtle(b)
	b.add("body", "ball", 3.4, V3(0, 2.0, 0), C(60, 120, 60))
	b.add("body", "block", V3(3.2, 0.6, 3.2), V3(0, 1.0, 0), C(200, 190, 120))
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		b.add("body", "block", V3(0.7, 0.2, 0.7), CFrame.new(math.cos(a) * 1.0, 3.3, math.sin(a) * 1.0) * A(0, a, 0), C(40, 90, 45), nil, { Name = "Scute" })
	end
	for _, s in ipairs({ { -1.2, 1 }, { 1.2, 1 }, { -1.2, -1 }, { 1.2, -1 } }) do
		b.add("body", "block", V3(0.8, 0.9, 0.8), V3(s[1], 0.45, s[2]), C(130, 190, 110))
	end
	b.add("body", "cyl", V3(3.2, 1.1, 1.1), CFrame.new(0, 4.0, -1.2) * A(rad(-20), 0, 0), C(240, 240, 245))
	b.add("body", "wedge", V3(0.2, 0.9, 0.9), CFrame.new(-0.6, 3.0, -1.7), C(220, 40, 40))
	b.add("body", "wedge", V3(0.2, 0.9, 0.9), CFrame.new(0.6, 3.0, -1.7), C(220, 40, 40))
	b.add("body", "ball", 1.0, CFrame.new(0, 5.6, -0.65), C(220, 40, 40))
	local nozzle = b.add("body", "cyl", V3(0.5, 0.8, 0.8), CFrame.new(0, 2.5, -1.75) * A(rad(-20), 0, 0), C(60, 60, 60), Enum.Material.Metal)
	local fire = Instance.new("ParticleEmitter")
	fire.Texture = "rbxasset://textures/particles/fire_main.dds"; fire.Color = ColorSequence.new(C(255, 180, 40), C(255, 60, 0))
	fire.Rate = 25; fire.LightEmission = 1; fire.Size = NumberSequence.new(1, 0); fire.Speed = NumberRange.new(4, 6)
	fire.Lifetime = NumberRange.new(0.3, 0.5); fire.EmissionDirection = Enum.NormalId.Bottom; fire.SpreadAngle = Vector2.new(10, 10)
	fire.Parent = nozzle
	b.pivot("head", "Head", V3(0, 2.0, 1.6))
	b.add("head", "ball", 1.5, V3(0, 2.3, 2.3), C(130, 190, 110))
	b.eyes("head", V3(0, 2.6, 2.8), 0.35, 0.4)
	b.add("head", "block", V3(1.2, 0.35, 0.12), V3(0, 2.62, 3.05), C(20, 20, 25), Enum.Material.Glass, { Name = "Shades", Reflectance = 0.4 })
end

function looks.GalaxyCow(b)
	b.add("body", "block", V3(2.6, 2.2, 3.8), V3(0, 2.8, 0), C(250, 250, 250))
	for _, o in ipairs({ V3(1.31, 3.0, 0.6), V3(-1.31, 2.6, -0.8), V3(0.5, 3.91, -1.0), V3(-1.31, 3.2, 1.1) }) do
		b.add("body", "block", V3(0.6, 0.8, 0.9), o, C(25, 25, 30), nil, { Name = "Spot" })
	end
	for _, s in ipairs({ { -0.8, 1.3 }, { 0.8, 1.3 }, { -0.8, -1.3 }, { 0.8, -1.3 } }) do
		b.add("body", "block", V3(0.6, 1.7, 0.6), V3(s[1], 0.85, s[2]), C(250, 250, 250))
		b.add("body", "block", V3(0.62, 0.3, 0.62), V3(s[1], 0.15, s[2]), C(40, 40, 40))
	end
	b.add("body", "cyl", V3(0.12, 8, 8), CFrame.new(0, 3.0, 0) * A(rad(15), 0, rad(10)), C(170, 110, 255), Enum.Material.Neon, { Transparency = 0.35, Name = "Ring" })
	for _, o in ipairs({ V3(3.6, 5.2, 0), V3(-3.4, 4.6, 1.5), V3(1.0, 6.4, -2.4) }) do
		b.add("body", "ball", 0.7, o, C(255, 200, 90), Enum.Material.Neon, { Name = "Planet" })
	end
	b.pivot("head", "Head", V3(0, 3.2, 1.9))
	b.add("head", "block", V3(1.8, 1.6, 1.5), V3(0, 3.6, 2.5), C(250, 250, 250))
	b.add("head", "block", V3(1.6, 0.7, 0.4), V3(0, 3.1, 3.3), C(255, 170, 190), nil, { Name = "Snout" })
	b.add("head", "block", V3(0.25, 0.7, 0.25), CFrame.new(-0.7, 4.6, 2.3) * A(0, 0, rad(25)), C(240, 230, 200), nil, { Name = "Horn" })
	b.add("head", "block", V3(0.25, 0.7, 0.25), CFrame.new(0.7, 4.6, 2.3) * A(0, 0, rad(-25)), C(240, 230, 200), nil, { Name = "Horn" })
	b.eyes("head", V3(0, 3.95, 3.25), 0.45, 0.45)
	b.add("head", "ball", 2.8, V3(0, 3.7, 2.6), C(190, 230, 255), Enum.Material.Glass, { Transparency = 0.7, Name = "Helmet" })
end

function looks.LogKing(b)
	local wood = C(150, 100, 60)
	b.add("body", "cyl", V3(5.2, 2.4, 2.4), V3(0, 3.4, 0), wood, Enum.Material.Wood)
	b.add("body", "cyl", V3(0.1, 2.1, 2.1), V3(0, 6.0, 0), C(215, 175, 120), Enum.Material.Wood)
	b.pivot("head", "Head", V3(0, 4.6, 0))
	b.eyes("head", V3(0, 5.0, 1.2), 0.5, 0.7)
	b.add("head", "block", V3(0.9, 0.6, 0.2), V3(0, 4.0, 1.2), C(60, 25, 20), nil, { Name = "Mouth" })
	b.add("head", "cyl", V3(0.6, 1.9, 1.9), V3(0, 6.3, 0), C(255, 200, 40), Enum.Material.Foil)
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2
		b.add("head", "block", V3(0.3, 0.6, 0.3), V3(math.cos(a) * 0.8, 6.85, math.sin(a) * 0.8), C(255, 200, 40), Enum.Material.Foil)
	end
	b.arm(-1, V3(-1.25, 4.2, 0), 1.6, 0.3, wood, 25)
	local g, hand = b.arm(1, V3(1.25, 4.2, 0), 1.4, 0.3, wood, 60)
	b.add(g, "cyl", V3(3.2, 0.35, 0.35), CFrame.new(hand) * A(0, 0, rad(-30)) * CFrame.new(0, 1.3, 0), C(200, 160, 110), Enum.Material.Wood)
	b.add(g, "cyl", V3(1.4, 0.6, 0.6), CFrame.new(hand) * A(0, 0, rad(-30)) * CFrame.new(0, 2.6, 0), C(200, 160, 110), Enum.Material.Wood)
	b.legs({ { -0.5, 0 }, { 0.5, 0 } }, 1.0, 0.3, wood, C(30, 30, 30))
end

function looks.LasagnaEmperor(b)
	local layers = { C(250, 215, 120), C(200, 50, 35), C(255, 240, 200) }
	for i = 0, 6 do
		b.add("body", "block", V3(3.2, 0.55, 2.6), V3(0, 1.6 + i * 0.55, 0), layers[i % 3 + 1])
	end
	b.add("body", "block", V3(4, 3.6, 0.2), CFrame.new(0, 3.0, -1.5) * A(rad(-8), 0, 0), C(180, 20, 30), Enum.Material.Fabric)
	b.pivot("head", "Head", V3(0, 4.0, 0))
	b.eyes("head", V3(0, 4.2, 1.35), 0.6, 0.6)
	b.add("head", "block", V3(0.9, 0.15, 0.15), V3(0, 4.85, 1.4), C(20, 20, 20), nil, { Name = "Brow" })
	b.smile("head", V3(0, 3.5, 1.35), 0.9)
	b.add("head", "cyl", V3(0.7, 2.4, 2.4), V3(0, 5.75, 0), C(255, 200, 40), Enum.Material.Foil)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		b.add("head", "block", V3(0.35, 0.8, 0.35), V3(math.cos(a) * 1.05, 6.4, math.sin(a) * 1.05), C(255, 200, 40), Enum.Material.Foil)
		b.add("head", "ball", 0.35, V3(math.cos(a) * 1.05, 6.9, math.sin(a) * 1.05), C(60, 140, 255), Enum.Material.Neon, { Name = "Gem" })
	end
	b.arm(-1, V3(-1.7, 3.8, 0), 1.4, 0.3, C(250, 215, 120), 25)
	local g, hand = b.arm(1, V3(1.7, 3.8, 0), 1.2, 0.3, C(250, 215, 120), 40)
	b.add(g, "cyl", V3(3, 0.2, 0.2), hand + V3(0.2, 0.8, 0.3), C(255, 200, 40), Enum.Material.Foil)
	b.add(g, "ball", 0.6, hand + V3(0.2, 2.4, 0.3), C(255, 60, 120), Enum.Material.Neon, { Name = "Gem" })
	b.legs({ { -0.7, 0 }, { 0.7, 0 } }, 1.4, 0.35, C(250, 215, 120), C(120, 20, 30))
end

---------------------------------------------------------------- assemble
local made = {}
for _, def in ipairs(Config.Brainrots) do
	local m, b = builder(def.Name)
	assert(looks[def.Look], "no look " .. tostring(def.Look))
	local extra = looks[def.Look](b)
	local root = m.PrimaryPart
	if extra then extra.Parent = root end

	-- rarity look: glow + sparkles in the rarity colour (same as before)
	local rarity = Config.Rarities[def.Rarity]
	if rarity.Glow > 0 then
		local l = Instance.new("PointLight")
		l.Name = "RarityGlow"; l.Color = rarity.Color; l.Brightness = rarity.Glow; l.Range = 10 + rarity.Glow * 3
		l.Parent = root
	end
	local cf, size = m:GetBoundingBox()
	if rarity.Particles > 0 then
		local box = Instance.new("Part")
		box.Name = "Aura"; box.Transparency = 1; box.CanCollide = false; box.CanTouch = false; box.CanQuery = false
		box.Massless = true; box.Size = size; box.CFrame = cf
		box:SetAttribute("Prop", true)
		local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = box; w.Parent = box
		box.Parent = m
		local e = Instance.new("ParticleEmitter")
		e.Name = "RarityAura"; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Shape = Enum.ParticleEmitterShape.Box; e.Color = ColorSequence.new(rarity.Color); e.Rate = rarity.Particles
		e.LightEmission = 1; e.Size = NumberSequence.new(0.5, 0); e.Speed = NumberRange.new(0.5, 1.5)
		e.Lifetime = NumberRange.new(1, 2); e.Parent = box
	end
	local label = Instance.new("Attachment")
	label.Name = "LabelAnchor"; label.Parent = root
	label.WorldPosition = Vector3.new(0, cf.Position.Y + size.Y / 2 + 0.6, 0)

	m:ScaleTo(Config.BrainrotBaseScale * rarity.Scale)
	m:SetAttribute("Rarity", def.Rarity)
	m.Parent = folder
	local _, s = m:GetBoundingBox()
	table.insert(made, ("%s %.1fx%.1fx%.1f parts=%d"):format(def.Name, s.X, s.Y, s.Z, #m:GetDescendants()))
end
return table.concat(made, "\n")
