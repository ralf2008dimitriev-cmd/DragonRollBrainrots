-- Movement: sprint + stamina, walk speed from the Speed stat, speed gates, and idle animation for brainrots on bases.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CAS = game:GetService("ContextActionService")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local UI = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local C = UI.Colors
local ST = Config.Stamina

---------------------------------------------------------------- stamina bar
local barBack = UI.Round(UI.new("Frame", { BackgroundColor3 = C.Panel, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24),
	Size = UDim2.fromOffset(340, 26), Parent = UI.Gui }), 13)
UI.Stroke(barBack, Color3.new(0, 0, 0), 2)
local barFill = UI.Round(UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(255, 210, 60), Size = UDim2.fromScale(1, 1), Parent = barBack }), 13)
local barText = UI.Label({ Text = "STAMINA", Size = UDim2.new(1, 0, 1, -6), Position = UDim2.fromOffset(0, 3), ZIndex = 2, Parent = barBack })

local stamina = ST.Max
local wantSprint, exhausted = false, false

CAS:BindAction("Sprint", function(_, state)
	if state == Enum.UserInputState.Begin then wantSprint = true
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then wantSprint = false end
	return Enum.ContextActionResult.Pass
end, true, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonL3)
CAS:SetTitle("Sprint", "Sprint")
CAS:SetPosition("Sprint", UDim2.new(1, -170, 1, -90))

RunService.RenderStepped:Connect(function(dt)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.PlatformStand then
		barBack.Visible = false
		return
	end
	barBack.Visible = true
	local moving = hum.MoveDirection.Magnitude > 0.1
	local sprinting = wantSprint and moving and not exhausted and stamina > 0
	if sprinting then
		stamina = math.max(0, stamina - ST.DrainPerSecond * dt)
		if stamina <= 0 then exhausted = true end
	else
		stamina = math.min(ST.Max, stamina + ST.RegenPerSecond * dt)
		if exhausted and stamina >= ST.MinToSprint then exhausted = false end
	end
	local base = player:GetAttribute("WalkSpeed") or Config.Movement.BaseWalkSpeed
	hum.WalkSpeed = base * (sprinting and Config.Movement.SprintMultiplier or 1)
	barFill.Size = UDim2.fromScale(stamina / ST.Max, 1)
	barFill.BackgroundColor3 = exhausted and C.Red or (sprinting and Color3.fromRGB(255, 150, 40) or Color3.fromRGB(255, 210, 60))
	barText.Text = exhausted and "TIRED..." or (sprinting and "SPRINTING!" or "STAMINA  (hold Shift)")
end)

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
