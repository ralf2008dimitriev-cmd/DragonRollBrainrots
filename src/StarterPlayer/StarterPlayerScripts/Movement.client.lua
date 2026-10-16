-- Movement: walk speed from the Speed stat, speed gates, and idle animation for brainrots on bases.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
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
local rigs = {} -- [model] = { root, base, lastSet, phase, motors, parts }

local function rigFor(model)
	local r = rigs[model]
	if r then return r end
	local root = model.PrimaryPart
	if not root then return end
	r = { root = root, base = root.CFrame, lastSet = root.CFrame, phase = math.random() * 10, motors = {}, parts = {} }
	local joints = model:FindFirstChild("Joints")
	if joints then for _, m in ipairs(joints:GetChildren()) do r.motors[m.Name] = m end end
	if model:GetAttribute("Rainbow") then
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and p.Transparency < 1 and not p.Name:match("^Eye") and not p:GetAttribute("Prop") then table.insert(r.parts, p) end
		end
	end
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
			local cf = r.base * CFrame.new(0, math.abs(math.sin(p * 2)) * 0.35, 0) * CFrame.Angles(0, math.sin(p * 0.6) * 0.3, 0)
			r.root.CFrame = cf
			r.lastSet = cf
			local m = r.motors
			if m.Neck then m.Neck.Transform = CFrame.Angles(math.sin(p * 2) * 0.12, 0, 0) end
			if m.Head then m.Head.Transform = CFrame.Angles(0, math.sin(p * 1.3) * 0.25, 0) end
			if m.WingL then m.WingL.Transform = CFrame.Angles(0, 0, math.sin(p * 3) * 0.3) end
			if m.WingR then m.WingR.Transform = CFrame.Angles(0, 0, -math.sin(p * 3) * 0.3) end
			for i = 1, 5 do
				local tail = m["Tail" .. i]
				if tail then tail.Transform = CFrame.Angles(0, math.sin(p * 2.2 - i * 0.6) * 0.18, 0) end
			end
			if #r.parts > 0 then
				for i, part in ipairs(r.parts) do part.Color = Color3.fromHSV((t * 0.25 + i * 0.02) % 1, 0.8, 1) end
			end
			if r.secret and r.glow then r.glow.Color = Color3.fromHSV((t * 0.3) % 1, 0.7, 1) end
		end
	end
end)
