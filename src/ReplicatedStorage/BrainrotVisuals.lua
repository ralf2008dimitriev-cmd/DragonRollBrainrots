-- BrainrotVisuals: clone a brainrot model from ReplicatedStorage.Brainrots and dress it in its mutation.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(script.Parent.Config)
local Util = require(script.Parent.Util)
local folder = ReplicatedStorage:WaitForChild("Brainrots")

local Visuals = {}

local TEX = {
	sparkle = "rbxasset://textures/particles/sparkles_main.dds",
	fire = "rbxasset://textures/particles/fire_main.dds",
	smoke = "rbxasset://textures/particles/smoke_main.dds",
	glow = "rbxasset://textures/particles/forcefield_glow_main.dds",
}
Visuals.Textures = TEX

local function emitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.LightEmission = 1
	e.Lifetime = NumberRange.new(1, 2)
	e.Speed = NumberRange.new(1, 3)
	e.SpreadAngle = Vector2.new(180, 180)
	for k, v in pairs(props) do e[k] = v end
	e.Parent = parent
	return e
end

-- the face: mutations leave it alone so it still reads
local FACE = { "Eye", "Brow", "Mouth", "Teeth", "Tongue", "Cheek" }
function Visuals.IsFace(part)
	for _, prefix in FACE do
		if part.Name:sub(1, #prefix) == prefix then return true end
	end
	return false
end

-- Face idle pose at time t for a brainrot with its own seed: blink 1 = open .. 0 = shut (a quick blink every few
-- seconds), look = glance direction (-1..1 each way, inside the eye), brow 0..1 = how far the brows lift, grin 0..1
-- = how wide the mouth opens. Smooth in t, so the client just evaluates it every frame.
function Visuals.FacePose(t, seed)
	local period = 3.5 + (seed * 3.17) % 2
	local phase = (t + seed * 1.7) % period
	local blink = phase < 0.18 and math.abs(phase / 0.18 * 2 - 1) or 1
	local look = Vector2.new(math.sin(t * 0.7 + seed) * 0.6 + math.sin(t * 1.9 + seed * 2) * 0.3, math.sin(t * 0.5 + seed * 3) * 0.35)
	return { blink = blink, look = look, brow = math.max(0, math.sin(t * 0.9 + seed)) ^ 3, grin = 0.5 + 0.5 * math.sin(t * 1.3 + seed * 0.7) }
end

-- Whole-body idle pose at time t, one style per character (Config.Brainrots[].Idle): pos = body offset in studs
-- at model scale 1, rot = body pitch/yaw/roll, head / armL / armR = joint angles (X nod or swing forward, Y turn,
-- Z roll; a negative armL.Z or positive armR.Z lifts the arm out to the side), ring = how far a Ring joint (the galaxy
-- cow's saucer ring and planets) has turned. Smooth in t.
local sin, cos, abs, max, tanh = math.sin, math.cos, math.abs, math.max, math.tanh
local V = Vector3.new
local function up(x) return max(0, x) end
local idle = {
	jog = function(p) -- sporty sardine: running on the spot, arms pumping
		return V(0, abs(sin(p * 8)) * 0.25, 0), V(0.08, 0, 0), V(sin(p * 16) * 0.05, 0, 0), V(sin(p * 8) * 0.8, 0, 0), V(-sin(p * 8) * 0.8, 0, 0)
	end,
	hop = function(p) -- jumpy toast: hops with its arms flung up
		local h = up(sin(p * 5.2))
		return V(0, h * 0.9, 0), V(0, 0, 0), V(-h * 0.15, 0, 0), V(0, 0, -(0.3 + 0.6 * h)), V(0, 0, 0.3 + 0.6 * h)
	end,
	ponder = function(p) -- thinking potato: slow sway, head tilting, hand tapping its chin
		return V(0, 0, 0), V(0, 0, sin(p * 0.8) * 0.06), V(-0.1, 0, sin(p * 0.6) * 0.25), V(0, 0, -0.1), V(-0.3 + sin(p * 1.5) * 0.1, 0, 0)
	end,
	waddle = function(p) -- penguin chef: rocks side to side, flippers flapping
		local w = abs(sin(p * 3))
		return V(0, w * 0.12, 0), V(0, 0, sin(p * 3) * 0.18), V(0, 0, -sin(p * 3) * 0.1), V(0, 0, -0.2 - w * 0.4), V(0, 0, 0.2 + w * 0.4)
	end,
	chill = function(p) -- fridge: barely moves, a slow lean and a look around
		return V(0, 0.08 + sin(p * 1.2) * 0.08, 0), V(sin(p * 0.6) * 0.05, 0, 0), V(0, sin(p * 0.4) * 0.3, 0), V(0, 0, -0.05), V(0, 0, 0.05)
	end,
	twirl = function(p) -- ballerina: pirouettes with her arms raised
		local b = sin(p * 2.4)
		return V(0, abs(b) * 0.15, 0), V(0, p * 1.2, 0), V(0, 0, b * 0.1), V(0, 0, -1.2 + b * 0.2), V(0, 0, 1.2 - b * 0.2)
	end,
	ninja = function(p) -- ninja coffee: dips into a crouch, karate chops, head snapping side to side
		local chop = sin(p * 6) * up(sin(p * 0.9))
		return V(0, -up(sin(p * 0.9)) * 0.15, 0), V(0.1 * up(sin(p * 0.9)), 0, 0), V(0, 0.4 * tanh(sin(p * 1.1) * 6), 0),
			V(chop * 0.9, 0, -0.2), V(-chop * 0.9, 0, 0.2)
	end,
	chomp = function(p) -- shark: swims in place, snapping its jaws
		return V(0, 0, 0), V(0, sin(p * 2) * 0.25, 0), V(abs(sin(p * 5)) * 0.3, 0, 0), V(0, 0, -0.2 - sin(p * 2) * 0.15), V(0, 0, 0.2 - sin(p * 2) * 0.15)
	end,
	spin = function(p) -- washer cat: the machine rattles, the cat tilts its head
		return V(sin(p * 31) * 0.03, abs(sin(p * 13)) * 0.03, sin(p * 27) * 0.03), V(0, 0, sin(p * 23) * 0.02),
			V(0, 0, sin(p * 0.9) * 0.2), V(0, 0, -0.1), V(0, 0, 0.1)
	end,
	fly = function(p) -- plane croc: hovers and banks
		return V(0, 0.5 + sin(p * 1.6) * 0.25, 0), V(sin(p * 1.6) * 0.05, 0, sin(p * 0.8) * 0.25), V(0, sin(p * 0.8) * 0.15, 0),
			V(0, 0, sin(p * 0.8) * 0.2), V(0, 0, sin(p * 0.8) * 0.2)
	end,
	pound = function(p) -- melon gorilla: pounds its chest, left, right
		local s = sin(p * 4)
		return V(0, abs(s) * 0.1, 0), V(-0.05, 0, 0), V(-0.05, 0, s * 0.05), V(-0.3 - up(s) * 0.9, 0, 0), V(-0.3 - up(-s) * 0.9, 0, 0)
	end,
	chat = function(p) -- phone octopus: bobbles its head, chatting away, waving the phone
		return V(0, 0.05 + sin(p * 2) * 0.05, 0), V(0, 0, 0), V(sin(p * 4.7) * 0.08, 0, sin(p * 3.1) * 0.15), V(0, 0, -0.2), V(0, 0, 0.6 + sin(p * 2) * 0.3)
	end,
	derp = function(p) -- pasta giraffe: a big goofy head sway
		return V(0, 0, 0), V(0, 0, sin(p * 1.3) * 0.06), V(0, sin(p * 0.7) * 0.4, sin(p * 1.3) * 0.35), V(0, 0, -0.1), V(0, 0, 0.1)
	end,
	stomp = function(p) -- toaster rhino: stomps, then lowers its horn to charge
		local charge = up(sin(p * 0.5)) ^ 4
		return V(0, up(sin(p * 3)) * 0.15, 0), V(charge * 0.2, 0, 0), V(charge * 0.35, 0, 0), V(0, 0, -0.1), V(0, 0, 0.1)
	end,
	shy = function(p) -- cactus elephant: small sway, looking down and away
		return V(0, 0, 0), V(0, 0, sin(p * 0.9) * 0.05), V(0.15 + sin(p * 0.7) * 0.08, sin(p * 0.5) * 0.3, 0), V(0, 0, 0.1), V(0, 0, -0.1)
	end,
	zoom = function(p) -- pizza bomber: swoops back and forth, banking into the turns
		return V(sin(p * 0.9) * 0.4, 0.6 + sin(p * 1.8) * 0.2, 0), V(0, sin(p * 0.9) * 0.3, -cos(p * 0.9) * 0.3), V(0, 0, 0),
			V(0, 0, -0.1), V(0, 0, 0.1)
	end,
	proud = function(p) -- bulb lion: chest out, breathing, now and then a roar to the sky
		local roar = up(sin(p * 0.4)) ^ 6
		return V(0, 0.05 + sin(p * 1.2) * 0.05, 0), V(-0.04 - roar * 0.08, 0, 0), V(-0.15 - roar * 0.4, 0, 0), V(0, 0, -0.1), V(0, 0, 0.1)
	end,
	hover = function(p) -- rocket turtle: rides its rocket, wobbling
		return V(0, 0.4 + sin(p * 2.2) * 0.15, 0), V(sin(p * 1.1) * 0.08, 0, sin(p * 0.7) * 0.08), V(0, sin(p * 0.5) * 0.2, 0),
			V(0, 0, -0.3), V(0, 0, 0.3)
	end,
	float = function(p) -- galaxy cow: drifts high and sways while its saucer ring spins (pose.ring)
		return V(0, 0.8 + sin(p * 0.9) * 0.3, 0), V(0, sin(p * 0.4) * 0.25, sin(p * 0.6) * 0.05), V(0, 0, sin(p * 0.7) * 0.1),
			V(0, 0, -0.2), V(0, 0, 0.2)
	end,
	menace = function(p) -- log king: sways, head crooked, tapping its bat
		return V(0, 0, 0), V(0, 0, sin(p * 0.5) * 0.08), V(0, 0, 0.2 + sin(p * 0.6) * 0.1), V(0, 0, -0.1), V(-up(sin(p * 1.6)) ^ 2, 0, 0)
	end,
	regal = function(p) -- lasagna emperor: dignified, chin up, raising the sceptre
		return V(0, 0.06 + sin(p * 0.8) * 0.06, 0), V(0, 0, 0), V(-0.08, 0, 0), V(0, 0, -0.1), V(0, 0, 0.3 + up(sin(p * 0.6)) * 0.6)
	end,
}
Visuals.IdleStyles = {}
for name in pairs(idle) do table.insert(Visuals.IdleStyles, name) end
table.sort(Visuals.IdleStyles)

function Visuals.IdlePose(style, t, seed)
	local pos, rot, head, armL, armR = (idle[style] or idle.chill)(t + seed)
	return { pos = pos, rot = rot, head = head, armL = armL, armR = armR, ring = (t + seed) * 1.2 }
end

-- Face rig: every part on a Face_ motor, with how it squashes (blink, grin) and slides (glance, brow) in its own axes.
-- AnimateFace applies Visuals.FacePose and returns how many Sizes it wrote: a Size only changes when its scale does
-- (eyes are open most of the time, the grin moves in 5% steps), since every Size write rebuilds the part.
function Visuals.FaceRig(model)
	local root, joints = model.PrimaryPart, model:FindFirstChild("Joints")
	local rig = { parts = {}, eyeH = 0, eyeC = 0, mouthTop = -math.huge }
	if not (root and joints) then return rig end
	local up, right = root.CFrame.UpVector, root.CFrame.RightVector
	for _, mo in ipairs(joints:GetChildren()) do
		local p = mo:IsA("Motor6D") and mo.Name:sub(1, 5) == "Face_" and mo.Part1
		if p then
			local u = p.CFrame:VectorToObjectSpace(up)
			local axis = (math.abs(u.X) > math.abs(u.Y) and math.abs(u.X) > math.abs(u.Z)) and "X" or math.abs(u.Y) > math.abs(u.Z) and "Y" or "Z"
			local f = { mo = mo, part = p, size = p.Size, axis = axis, up = u, right = p.CFrame:VectorToObjectSpace(right),
				c = p.Position:Dot(up), h = p.Size[axis], scale = 1 }
			local n = p.Name
			f.kind = n:match("^EyePupil") and "pupil" or n:match("^EyeShine") and "pupil" or n:match("^Eye") and "eye"
				or n:match("^Brow") and "brow" or (n:match("^Mouth") or n:match("^Teeth") or n:match("^Tongue")) and "mouth" or nil
			if f.kind == "eye" and f.h > rig.eyeH then rig.eyeH, rig.eyeC = f.h, f.c end
			if f.kind == "mouth" then rig.mouthTop = math.max(rig.mouthTop, f.c + f.h / 2) end
			if f.kind then table.insert(rig.parts, f) end
		end
	end
	return rig
end

local function setScale(f, scale)
	if scale == f.scale then return 0 end
	f.scale = scale
	local s = f.size
	f.part.Size = f.axis == "X" and Vector3.new(s.X * scale, s.Y, s.Z) or f.axis == "Y" and Vector3.new(s.X, s.Y * scale, s.Z)
		or Vector3.new(s.X, s.Y, s.Z * scale)
	return 1
end

function Visuals.AnimateFace(rig, t, seed)
	local pose = Visuals.FacePose(t, seed)
	local hasEyes = rig.eyeH > 0 -- eye whites not streamed in yet: leave the eyes alone
	local blink = hasEyes and math.max(0.1, pose.blink) or 1
	local grin = math.floor((0.85 + 0.35 * pose.grin) * 20 + 0.5) / 20
	local writes = 0
	for _, f in ipairs(rig.parts) do
		local scale, lift, slide = 1, 0, 0
		if (f.kind == "eye" or f.kind == "pupil") and hasEyes then
			scale = blink
			lift = (rig.eyeC - f.c) * (1 - blink) -- squash toward the eye's middle line
			if f.kind == "pupil" then
				slide = pose.look.X * rig.eyeH * 0.15
				lift += pose.look.Y * rig.eyeH * 0.1
			end
		elseif f.kind == "brow" then
			lift = pose.brow * rig.eyeH * 0.12
		elseif f.kind == "mouth" then
			scale = grin
			lift = (rig.mouthTop - f.c) * (1 - grin) -- open downward from the top lip
		end
		writes += setScale(f, scale)
		f.mo.Transform = CFrame.new(f.up * lift + f.right * slide)
	end
	return writes
end

function Visuals.ResetFace(rig)
	for _, f in ipairs(rig.parts) do
		setScale(f, 1)
		f.mo.Transform = CFrame.identity
	end
end

local function bodyParts(model)
	local parts = {}
	for _, p in ipairs(model:GetDescendants()) do
		-- the face keeps its colour so it still reads; twist props are tagged Prop
		if p:IsA("BasePart") and p.Transparency < 1 and not Visuals.IsFace(p) and not p:GetAttribute("Prop") then
			table.insert(parts, p)
		end
	end
	return parts
end

local function tint(model, color, alpha, material, reflectance)
	for _, p in ipairs(bodyParts(model)) do
		p.Color = p.Color:Lerp(color, alpha)
		if material then p.Material = material end
		if reflectance then p.Reflectance = reflectance end
	end
end

local function size(model)
	local _, s = model:GetBoundingBox()
	return s
end

local styles = {}

function styles.Gold(model, root)
	tint(model, Color3.fromRGB(255, 205, 50), 0.75, Enum.Material.Foil, 0.25)
	emitter(root, { Texture = TEX.sparkle, Color = ColorSequence.new(Color3.fromRGB(255, 230, 120)), Rate = 4,
		Size = NumberSequence.new(0.6, 0), Speed = NumberRange.new(0.5, 1.5) })
end

function styles.Frozen(model, root)
	tint(model, Color3.fromRGB(150, 215, 255), 0.7, Enum.Material.Ice)
	local s = size(model)
	emitter(root, { Texture = TEX.sparkle, Color = ColorSequence.new(Color3.new(1, 1, 1)), Rate = 10,
		Size = NumberSequence.new(0.35), Speed = NumberRange.new(1, 2), Acceleration = Vector3.new(0, -3, 0),
		EmissionDirection = Enum.NormalId.Top, Lifetime = NumberRange.new(2, 3) })
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(150, 220, 255); light.Range = s.Magnitude * 0.6; light.Brightness = 1
	light.Parent = root
end

function styles.Lava(model, root)
	local parts = bodyParts(model)
	for i, p in ipairs(parts) do
		if i % 4 == 0 then -- every 4th block becomes a glowing crack
			p.Color = Color3.fromRGB(255, 120, 20); p.Material = Enum.Material.Neon
		else
			p.Color = p.Color:Lerp(Color3.fromRGB(45, 30, 28), 0.8); p.Material = Enum.Material.Basalt
		end
	end
	emitter(root, { Texture = TEX.fire, Color = ColorSequence.new(Color3.fromRGB(255, 140, 30), Color3.fromRGB(255, 40, 0)),
		Rate = 14, Size = NumberSequence.new(1.2, 0), Speed = NumberRange.new(2, 4), EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(30, 30), Lifetime = NumberRange.new(0.6, 1) })
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 120, 30); light.Range = size(model).Magnitude * 0.7; light.Brightness = 2
	light.Parent = root
end

function styles.Diamond(model, root)
	for _, p in ipairs(bodyParts(model)) do
		p.Color = p.Color:Lerp(Color3.fromRGB(210, 250, 255), 0.8)
		p.Material = Enum.Material.Glass; p.Transparency = math.max(p.Transparency, 0.15); p.Reflectance = 0.4
	end
	emitter(root, { Texture = TEX.sparkle, Color = ColorSequence.new(Color3.fromRGB(200, 255, 255)), Rate = 12,
		Size = NumberSequence.new(0.8, 0), Speed = NumberRange.new(0, 1), Lifetime = NumberRange.new(0.5, 1) })
end

function styles.Rainbow(model, root)
	-- colours are cycled on the client (BrainrotIdle) via this attribute
	model:SetAttribute("Rainbow", true)
	for _, p in ipairs(bodyParts(model)) do p.Material = Enum.Material.SmoothPlastic end
	emitter(root, { Texture = TEX.sparkle, Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
		ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 0, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255)) }),
		Rate = 10, Size = NumberSequence.new(0.7, 0) })
end

function styles.Galaxy(model, root)
	local parts = bodyParts(model)
	for i, p in ipairs(parts) do
		p.Color = (i % 6 == 0) and Color3.fromRGB(190, 120, 255) or Color3.fromRGB(35, 15, 70)
		p.Material = (i % 6 == 0) and Enum.Material.Neon or Enum.Material.SmoothPlastic
	end
	local s = size(model)
	local stars = emitter(root, { Texture = TEX.sparkle, Color = ColorSequence.new(Color3.new(1, 1, 1)), Rate = 25,
		Size = NumberSequence.new(0.25), Speed = NumberRange.new(0.3, 0.8), Lifetime = NumberRange.new(2, 4) })
	stars.Shape = Enum.ParticleEmitterShape.Box
	local box = Instance.new("Part") -- emitter volume around the body
	box.Name = "StarField"; box.Transparency = 1; box.CanCollide = false; box.CanQuery = false; box.CanTouch = false
	box.Massless = true; box.Size = s; box.CFrame = model:GetBoundingBox()
	box:SetAttribute("Prop", true)
	local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = box; w.Parent = box
	box.Parent = model
	stars.Parent = box
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(150, 80, 255); light.Range = s.Magnitude * 0.7; light.Brightness = 2
	light.Parent = root
end

function styles.Celestial(model, root)
	local parts = bodyParts(model)
	for i, p in ipairs(parts) do
		p.Color = (i % 5 == 0) and Color3.fromRGB(255, 215, 90) or Color3.fromRGB(255, 252, 240)
		p.Material = (i % 5 == 0) and Enum.Material.Neon or Enum.Material.SmoothPlastic
	end
	local cf, s = model:GetBoundingBox()
	-- halo: ring of neon blocks above the body
	local haloCenter = cf.Position + Vector3.new(0, s.Y * 0.65, 0)
	local r = math.max(s.X, s.Z) * 0.25
	for i = 1, 14 do
		local a = i / 14 * math.pi * 2
		local p = Instance.new("Part")
		p.Name = "Halo"; p.Anchored = false; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true
		p.Material = Enum.Material.Neon; p.Color = Color3.fromRGB(255, 220, 100)
		p.Size = Vector3.new(r * 0.5, r * 0.08, r * 0.15)
		p.CFrame = CFrame.new(haloCenter + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)) * CFrame.Angles(0, -a + math.pi / 2, 0)
		p:SetAttribute("Prop", true)
		local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = p; w.Parent = p
		p.Parent = model
	end
	-- light beams shooting up
	local a0 = Instance.new("Attachment"); a0.Parent = root
	local a1 = Instance.new("Attachment"); a1.Position = Vector3.new(0, s.Y * 3, 0); a1.Parent = root
	local beam = Instance.new("Beam")
	beam.Attachment0 = a0; beam.Attachment1 = a1; beam.Width0 = s.X * 0.6; beam.Width1 = s.X * 0.1
	beam.Color = ColorSequence.new(Color3.fromRGB(255, 245, 200)); beam.LightEmission = 1; beam.FaceCamera = true
	beam.Transparency = NumberSequence.new(0.4, 1); beam.Texture = TEX.glow
	beam.Parent = root
	emitter(root, { Texture = TEX.sparkle, Color = ColorSequence.new(Color3.fromRGB(255, 235, 150)), Rate = 15,
		Size = NumberSequence.new(0.8, 0), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(25, 25),
		Speed = NumberRange.new(3, 6) })
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 240, 200); light.Range = s.Magnitude; light.Brightness = 3
	light.Parent = root
end

function Visuals.ApplyMutation(model, mutation)
	local style = mutation and styles[mutation]
	if style then style(model, model.PrimaryPart) end
	model:SetAttribute("Mutation", mutation or "")
end

-- Returns a fresh model (root anchored, everything else welded to it) or nil if the name is unknown.
-- Rarity effects (Epic and up): a glow, big twinkling sparkles and glow orbs drifting up, flame wisps (Wisps) and
-- giant star bursts (Stars). Sizes are studs for a 6-stud-tall model and follow the model's height; Rainbow rarities
-- get rainbow sparkles. `rarity` is a Config.Rarities entry; SparkleSize defaults to 1.
local RAINBOW -- set below, once Visuals.Rainbow exists
function Visuals.ApplyRarity(model, rarity)
	local root = model.PrimaryPart
	if not (root and rarity and (rarity.Particles or 0) > 0) then return end
	local cf, size = model:GetBoundingBox()
	local k = size.Y / 6
	local sz = (rarity.SparkleSize or 1) * k
	local color = rarity.Rainbow and RAINBOW or ColorSequence.new(rarity.Color)
	if (rarity.Glow or 0) > 0 then
		local l = Instance.new("PointLight")
		l.Name = "RarityGlow"; l.Color = rarity.Color; l.Brightness = rarity.Glow; l.Range = (10 + rarity.Glow * 3) * math.max(1, k)
		l.Parent = root
	end
	local box = Instance.new("Part") -- the volume the particles spawn in, around the body
	box.Name = "Aura"; box.Transparency = 1; box.CanCollide = false; box.CanTouch = false; box.CanQuery = false
	box.Massless = true; box.Size = size * 1.1; box.CFrame = cf
	box:SetAttribute("Prop", true)
	local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = box; w.Parent = box
	box.Parent = model
	local function fx(name, props)
		local e = emitter(box, props)
		e.Name = name; e.Shape = Enum.ParticleEmitterShape.Box; e.Color = props.Color or color
		return e
	end
	fx("RarityAura", { Texture = TEX.sparkle, Rate = rarity.Particles, Lifetime = NumberRange.new(1, 2),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, sz), NumberSequenceKeypoint.new(1, 0) }),
		Speed = NumberRange.new(0.5 * k, 1.5 * k), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90) })
	fx("RarityOrbs", { Texture = TEX.glow, Rate = math.max(2, rarity.Particles / 3), Lifetime = NumberRange.new(2, 3),
		Size = NumberSequence.new(sz * 0.8, sz * 1.8), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(20, 20),
		Speed = NumberRange.new(k, 2 * k), Acceleration = Vector3.new(0, k, 0),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(1, 1) }) })
	if rarity.Wisps then
		fx("RarityWisps", { Texture = TEX.fire, Rate = rarity.Particles / 4, Lifetime = NumberRange.new(0.6, 1.2),
			Size = NumberSequence.new(sz * 0.9, 0), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(15, 15),
			Speed = NumberRange.new(2 * k, 4 * k), Transparency = NumberSequence.new(0.2, 1) })
	end
	if rarity.Stars then
		fx("RarityStars", { Texture = TEX.sparkle, Rate = 2, Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(0),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, sz * 3), NumberSequenceKeypoint.new(1, 0) }),
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-200, 200) })
	end
end

function Visuals.Create(name, mutation)
	local template = folder:FindFirstChild(name)
	if not template then return nil end
	local model = template:Clone()
	local def = Util.Brainrot(name)
	Visuals.ApplyRarity(model, def and Config.Rarities[def.Rarity])
	Visuals.ApplyMutation(model, mutation)
	model:SetAttribute("Rarity", def and def.Rarity or "Common")
	model:SetAttribute("Brainrot", name) -- plots rename models to their save id
	return model
end

function Visuals.RarityColor(rarity)
	return (Config.Rarities[rarity] or Config.Rarities.Common).Color
end

Visuals.Rainbow = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)), ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 200, 40)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(80, 255, 80)), ColorSequenceKeypoint.new(0.6, Color3.fromRGB(60, 200, 255)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(150, 80, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 60, 200)),
})
RAINBOW = Visuals.Rainbow

-- Stadium-style item billboard: RARITY in its colour (Secret = rainbow), the name in white, then extra lines
-- { text, color } such as a mutation, "$12/s" or a chance. Used by plot brainrots and the level showcases.
function Visuals.Billboard(model, name, extra, maxDistance)
	local def = Util.Brainrot(name)
	local rarity = def and def.Rarity or "Common"
	local g = Instance.new("BillboardGui")
	g.Name = "Label"; g.Size = UDim2.fromOffset(200, 40 + #extra * 20); g.StudsOffsetWorldSpace = Vector3.new(0, 1.5, 0)
	g.MaxDistance = maxDistance or 90; g.LightInfluence = 0
	g.Adornee = model.PrimaryPart:FindFirstChild("LabelAnchor") or model.PrimaryPart
	local list = Instance.new("UIListLayout"); list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder; list.Parent = g
	local function line(order, text, color, h)
		local t = Instance.new("TextLabel")
		t.LayoutOrder = order; t.Size = UDim2.new(1, 0, 0, h); t.BackgroundTransparency = 1; t.Font = Enum.Font.FredokaOne
		t.TextScaled = true; t.Text = text; t.TextColor3 = color
		local s = Instance.new("UIStroke"); s.Thickness = 2.5; s.Parent = t
		t.Parent = g
		return t
	end
	local tier = line(1, rarity:upper(), Visuals.RarityColor(rarity), 18)
	if Config.Rarities[rarity].Rainbow then
		tier.TextColor3 = Color3.new(1, 1, 1)
		local grad = Instance.new("UIGradient"); grad.Color = Visuals.Rainbow; grad.Parent = tier
	end
	line(2, name, Color3.new(1, 1, 1), 22)
	for i, l in ipairs(extra) do line(2 + i, l[1], l[2], 20) end
	g.Parent = model
	return g
end

return Visuals
