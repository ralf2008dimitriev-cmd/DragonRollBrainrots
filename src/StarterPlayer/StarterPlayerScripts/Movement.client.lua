-- Movement: walk speed from the Speed stat, tiredness before an area you lack the Speed for, speed gates, and idle
-- animation for brainrots on bases.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Util = require(RS:WaitForChild("Util"))
local Visuals = require(RS:WaitForChild("BrainrotVisuals"))
local UI = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local C = UI.Colors

---------------------------------------------------------------- walk speed (no sprint: running is the treadmill minigame)
-- Walking up toward an area you lack the Speed for tires you out (Util.Tiredness): you slow to a crawl, sweat, and are
-- told what you need, well before the gate itself (which still stops you)
local tired = 0
local function applyWalkSpeed()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = (player:GetAttribute("WalkSpeed") or Config.Movement.BaseWalkSpeed) * (1 - 0.92 * tired) end
end
local lastToast = 0
RunService.Heartbeat:Connect(function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	if not (root and head) then return end
	local t, k = Util.Tiredness(root.Position, player:GetAttribute("Speed") or 0)
	if math.abs(t - tired) > 0.01 then
		tired = t
		applyWalkSpeed()
	end
	local sweat = head:FindFirstChild("Sweat")
	if not sweat then
		sweat = Instance.new("ParticleEmitter")
		sweat.Name = "Sweat"; sweat.Texture = "rbxasset://textures/particles/sparkles_main.dds"; sweat.Rate = 0
		sweat.Color = ColorSequence.new(Color3.fromRGB(150, 210, 255)); sweat.Size = NumberSequence.new(0.35, 0.1)
		sweat.Lifetime = NumberRange.new(0.6, 1); sweat.Speed = NumberRange.new(2, 4); sweat.SpreadAngle = Vector2.new(60, 60)
		sweat.Acceleration = Vector3.new(0, -20, 0); sweat.LightInfluence = 0; sweat.Parent = head
	end
	sweat.Rate = tired > 0.3 and 18 * tired or 0
	if tired > 0.6 and k and os.clock() - lastToast > 5 then
		lastToast = os.clock()
		local w = Config.Worlds[k]
		UI.Toast(("😮‍💨 Too tired to go on! %s needs %s Speed"):format(w.Name, Util.Format(w.MinSpeed)), C.Gold)
	end
end)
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

local function rigFor(model)
	local r = rigs[model]
	if r then return r end
	local root = model.PrimaryPart
	if not root then return end
	r = { root = root, base = root.CFrame, lastSet = root.CFrame, phase = math.random() * 10, motors = {}, parts = {} }
	local joints = model:FindFirstChild("Joints")
	if joints then
		for _, m in ipairs(joints:GetChildren()) do r.motors[m.Name] = m end
		r.face = Visuals.FaceRig(model)
	end
	if model:GetAttribute("Rainbow") then
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and p.Transparency < 1 and not Visuals.IsFace(p) and not p:GetAttribute("Prop") then table.insert(r.parts, p) end
		end
	end
	r.idle = idleOf[model:GetAttribute("Brainrot")] or "chill" -- plots name models by save id
	r.scale = model:GetScale()
	r.glow = root:FindFirstChild("RarityGlow")
	r.secret = model:GetAttribute("Rarity") == "Secret"
	rigs[model] = r
	model.Destroying:Connect(function() rigs[model] = nil end)
	return r
end

local FACE_RANGE = 60 -- faces are tiny further out: don't spend Size writes on them

-- back to rest: the body on its spot, every joint straight, every face part its own size
local function rest(r)
	r.root.CFrame = r.base
	r.lastSet = r.base
	for _, mo in pairs(r.motors) do mo.Transform = CFrame.identity end
	if r.face then Visuals.ResetFace(r.face) end
	r.faceOn = false
end

local t, wasOn = 0, true
RunService.RenderStepped:Connect(function(dt)
	t += dt
	if not UI.Settings.Animations then
		if wasOn then for _, r in pairs(rigs) do rest(r) end end -- turning animations off leaves no one mid-pose
		wasOn = false
		return
	end
	wasOn = true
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
			if r.face then
				if (r.root.Position - camPos).Magnitude <= FACE_RANGE then
					Visuals.AnimateFace(r.face, t, r.phase)
					r.faceOn = true
				elseif r.faceOn then
					Visuals.ResetFace(r.face)
					r.faceOn = false
				end
			end
			if #r.parts > 0 then
				for i, part in ipairs(r.parts) do part.Color = Color3.fromHSV((t * 0.25 + i * 0.02) % 1, 0.8, 1) end
			end
			if r.secret and r.glow then r.glow.Color = Color3.fromHSV((t * 0.3) % 1, 0.7, 1) end
		end
	end
end)
