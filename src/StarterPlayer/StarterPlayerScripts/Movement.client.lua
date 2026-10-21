-- Movement: walk speed from the Speed stat, speed gates, and idle animation for brainrots on bases.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Visuals = require(RS:WaitForChild("BrainrotVisuals"))
local UI = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local C = UI.Colors

---------------------------------------------------------------- walk speed (no sprint: running is the arena minigame)
local function applyWalkSpeed()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = player:GetAttribute("WalkSpeed") or Config.Movement.BaseWalkSpeed end
end
player:GetAttributeChangedSignal("WalkSpeed"):Connect(applyWalkSpeed)
player.CharacterAdded:Connect(function(char)
	char:WaitForChild("Humanoid")
	applyWalkSpeed()
end)
applyWalkSpeed()

---------------------------------------------------------------- speed gates (collision is local, so only you pass)
local function refreshGates()
	local speed = player:GetAttribute("Speed") or 0
	for _, gate in ipairs(CS:GetTagged("Gate")) do
		local need = gate:GetAttribute("MinSpeed") or 0
		local open = speed >= need
		gate.CanCollide = not open
		gate.Color = open and Color3.fromRGB(80, 255, 120) or Color3.fromRGB(255, 80, 80)
		gate.Transparency = open and 0.85 or 0.2
		for _, g in ipairs(gate:GetChildren()) do
			local label = g:IsA("SurfaceGui") and g:FindFirstChild("Label")
			if label then
				local world = Config.Worlds[gate:GetAttribute("World")]
				label.Text = open and ("✅ " .. world.Name .. " unlocked") or ("🔒 Need " .. need .. " Speed\n→ " .. world.Name)
			end
		end
	end
end
player:GetAttributeChangedSignal("Speed"):Connect(refreshGates)
CS:GetInstanceAddedSignal("Gate"):Connect(refreshGates)
refreshGates()

---------------------------------------------------------------- brainrot idle animation
local plots = workspace:WaitForChild("Plots")
local rigs = {} -- [model] = { root, base, lastSet, phase, motors, parts, face, idle, scale }
local idleOf = {}
for _, def in ipairs(Config.Brainrots) do idleOf[def.Name] = def.Idle end

-- face parts on their Face_ motors: how each one squashes (blink, grin) and slides (glance, brow) in its own axes
local function faceRig(model, root, joints)
	local up, right = root.CFrame.UpVector, root.CFrame.RightVector
	local face, eyeH, eyeC, mouthTop = {}, 0, 0, -math.huge
	for _, mo in ipairs(joints:GetChildren()) do
		local p = mo:IsA("Motor6D") and mo.Name:sub(1, 5) == "Face_" and mo.Part1
		if p then
			local u = p.CFrame:VectorToObjectSpace(up)
			local axis = (math.abs(u.X) > math.abs(u.Y) and math.abs(u.X) > math.abs(u.Z)) and "X" or math.abs(u.Y) > math.abs(u.Z) and "Y" or "Z"
			local f = { mo = mo, part = p, size = p.Size, axis = axis, up = u, right = p.CFrame:VectorToObjectSpace(right),
				c = p.Position:Dot(up), h = p.Size[axis] }
			local n = p.Name
			f.kind = n:match("^EyePupil") and "pupil" or n:match("^EyeShine") and "pupil" or n:match("^Eye") and "eye"
				or n:match("^Brow") and "brow" or (n:match("^Mouth") or n:match("^Teeth") or n:match("^Tongue")) and "mouth" or nil
			if f.kind == "eye" and f.h > eyeH then eyeH, eyeC = f.h, f.c end
			if f.kind == "mouth" then mouthTop = math.max(mouthTop, f.c + f.h / 2) end
			if f.kind then table.insert(face, f) end
		end
	end
	return { parts = face, eyeH = eyeH, eyeC = eyeC, mouthTop = mouthTop }
end

local function animateFace(face, t, seed)
	local pose = Visuals.FacePose(t, seed)
	local blink = math.max(0.1, pose.blink)
	local grin = 0.85 + 0.35 * pose.grin
	for _, f in ipairs(face.parts) do
		local scale, lift, slide = 1, 0, 0
		if f.kind == "eye" or f.kind == "pupil" then
			scale = blink
			lift = (face.eyeC - f.c) * (1 - blink) -- squash toward the eye's middle line
			if f.kind == "pupil" then
				slide = pose.look.X * face.eyeH * 0.15
				lift += pose.look.Y * face.eyeH * 0.1
			end
		elseif f.kind == "brow" then
			lift = pose.brow * face.eyeH * 0.12
		elseif f.kind == "mouth" then
			scale = grin
			lift = (face.mouthTop - f.c) * (1 - grin) -- open downward from the top lip
		end
		local s = f.size
		f.part.Size = f.axis == "X" and Vector3.new(s.X * scale, s.Y, s.Z) or f.axis == "Y" and Vector3.new(s.X, s.Y * scale, s.Z) or Vector3.new(s.X, s.Y, s.Z * scale)
		f.mo.Transform = CFrame.new(f.up * lift + f.right * slide)
	end
end

local function rigFor(model)
	local r = rigs[model]
	if r then return r end
	local root = model.PrimaryPart
	if not root then return end
	r = { root = root, base = root.CFrame, lastSet = root.CFrame, phase = math.random() * 10, motors = {}, parts = {} }
	local joints = model:FindFirstChild("Joints")
	if joints then
		for _, m in ipairs(joints:GetChildren()) do r.motors[m.Name] = m end
		r.face = faceRig(model, root, joints)
	end
	if model:GetAttribute("Rainbow") then
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and p.Transparency < 1 and not Visuals.IsFace(p) and not p:GetAttribute("Prop") then table.insert(r.parts, p) end
		end
	end
	r.idle = idleOf[model.Name] or "chill"
	r.scale = model:GetScale()
	r.glow = root:FindFirstChild("RarityGlow")
	r.secret = model:GetAttribute("Rarity") == "Secret"
	rigs[model] = r
	model.Destroying:Connect(function() rigs[model] = nil end)
	return r
end

local t = 0
RunService.RenderStepped:Connect(function(dt)
	t += dt
	if not UI.Settings.Animations then return end
	local camPos = workspace.CurrentCamera.CFrame.Position
	for _, plot in ipairs(plots:GetChildren()) do
		local folder = plot:FindFirstChild("Brainrots")
		if not folder then continue end
		for _, model in ipairs(folder:GetChildren()) do
			local r = rigFor(model)
			if not r or (r.root.Position - camPos).Magnitude > 160 then continue end
			-- the server moved it (slot change): adopt the new resting spot
			if (r.root.CFrame.Position - r.lastSet.Position).Magnitude > 0.05 then r.base = r.root.CFrame end
			local p = t + r.phase
			-- each character's own idle (Config.Brainrots[].Idle): body offset, head and arms
			local pose = Visuals.IdlePose(r.idle, t, r.phase)
			local cf = r.base * CFrame.new(pose.pos * r.scale) * CFrame.Angles(pose.rot.X, pose.rot.Y, pose.rot.Z)
			r.root.CFrame = cf
			r.lastSet = cf
			local m = r.motors
			if m.Neck then m.Neck.Transform = CFrame.Angles(math.sin(p * 2) * 0.12, 0, 0) end
			if m.Head then m.Head.Transform = CFrame.Angles(pose.head.X, pose.head.Y, pose.head.Z) end
			if m.WingL then m.WingL.Transform = CFrame.Angles(pose.armL.X, pose.armL.Y, pose.armL.Z) end
			if m.WingR then m.WingR.Transform = CFrame.Angles(pose.armR.X, pose.armR.Y, pose.armR.Z) end
			if m.Ring then m.Ring.Transform = CFrame.Angles(0, pose.ring, 0) end
			for i = 1, 5 do
				local tail = m["Tail" .. i]
				if tail then tail.Transform = CFrame.Angles(0, math.sin(p * 2.2 - i * 0.6) * 0.18, 0) end
			end
			if r.face then animateFace(r.face, t, r.phase) end
			if #r.parts > 0 then
				for i, part in ipairs(r.parts) do part.Color = Color3.fromHSV((t * 0.25 + i * 0.02) % 1, 0.8, 1) end
			end
			if r.secret and r.glow then r.glow.Color = Color3.fromHSV((t * 0.3) % 1, 0.7, 1) end
		end
	end
end)
