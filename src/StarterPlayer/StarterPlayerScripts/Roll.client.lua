-- Roll: countdown, chase camera, steering input, Egg HP bar, hit shake, EGG BROKE screen and the hatch reveal.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CAS = game:GetService("ContextActionService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Util = require(RS:WaitForChild("Util"))
local Net = require(RS:WaitForChild("Net"))
local Visuals = require(RS:WaitForChild("BrainrotVisuals"))
local UI = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local C = UI.Colors
local UserInputService = game:GetService("UserInputService")

-- x = right, z = back (camera space): keys and gamepad straight from input, for when the default controls give nothing
local function moveVector()
	local v = Vector3.zero
	local K = Enum.KeyCode
	if UserInputService:IsKeyDown(K.W) or UserInputService:IsKeyDown(K.Up) then v += Vector3.new(0, 0, -1) end
	if UserInputService:IsKeyDown(K.S) or UserInputService:IsKeyDown(K.Down) then v += Vector3.new(0, 0, 1) end
	if UserInputService:IsKeyDown(K.A) or UserInputService:IsKeyDown(K.Left) then v += Vector3.new(-1, 0, 0) end
	if UserInputService:IsKeyDown(K.D) or UserInputService:IsKeyDown(K.Right) then v += Vector3.new(1, 0, 0) end
	for _, i in ipairs(UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)) do
		if i.KeyCode == K.Thumbstick1 and i.Position.Magnitude > 0.2 then v += Vector3.new(i.Position.X, 0, -i.Position.Y) end
	end
	return v.Magnitude > 1 and v.Unit or v
end
local inputEvent, jumpEvent = Net.Event("RollInput"), Net.Event("RollJump")

---------------------------------------------------------------- UI pieces
local hpBack = UI.Round(UI.new("Frame", { BackgroundColor3 = C.Panel, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 64),
	Size = UDim2.fromOffset(420, 40), Visible = false, Parent = UI.Gui }), 20)
UI.Stroke(hpBack, Color3.new(0, 0, 0), 3)
local hpFill = UI.Round(UI.new("Frame", { BackgroundColor3 = C.Green, Size = UDim2.fromScale(1, 1), Parent = hpBack }), 20)
local hpText = UI.Label({ Text = "", Size = UDim2.new(1, 0, 1, -10), Position = UDim2.fromOffset(0, 5), ZIndex = 2, Parent = hpBack })

local big = UI.Label({ Text = "", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromOffset(700, 140), Visible = false, ZIndex = 5, Parent = UI.Gui })
local bigScale = UI.new("UIScale", { Parent = big })
local flash = UI.new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = UI.Gui })
local hatchCard = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.62, 0), Size = UDim2.fromOffset(700, 150), Visible = false, Parent = UI.Gui },
	{ UI.new("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }) })
local hatchName = UI.Label({ Size = UDim2.new(1, 0, 0, 56), LayoutOrder = 1, Parent = hatchCard })
local hatchRarity = UI.Label({ Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 2, Parent = hatchCard })
local hatchMut = UI.Label({ Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 3, Parent = hatchCard })
local hatchLuck = UI.Label({ Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 4, TextColor3 = C.Gold, Parent = hatchCard })
local hatchNote = UI.Label({ Size = UDim2.new(1, 0, 0, 22), LayoutOrder = 5, TextColor3 = C.Sub, Parent = hatchCard })

local function sound(id, volume, speed)
	if not UI.Settings.Sounds then return end
	local s = UI.new("Sound", { SoundId = id, Volume = volume or 0.6, PlaybackSpeed = speed or 1, Parent = UI.Gui })
	s:Play()
	s.Ended:Connect(function() s:Destroy() end)
end

local function popText(text, color, hold)
	big.Text = text; big.TextColor3 = color or C.Text; big.Visible = true
	bigScale.Scale = 0.3
	TweenService:Create(bigScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	if hold then task.delay(hold, function() if big.Text == text then big.Visible = false end end) end
end

---------------------------------------------------------------- roll state
local roll -- { ball, shake, active, lastSent, sendT, camPos }

local function setHp(hp)
	local pct = math.clamp(hp / Config.Egg.MaxHP, 0, 1)
	TweenService:Create(hpFill, TweenInfo.new(0.25), { Size = UDim2.fromScale(pct, 1),
		BackgroundColor3 = pct > 0.6 and C.Green or pct > 0.3 and C.Gold or C.Red }):Play()
	hpText.Text = ("🥚 EGG HP  %d / %d"):format(math.ceil(hp), Config.Egg.MaxHP)
end

-- the rumble under a rolling egg stops with its roll
local function hush(r) if r and r.rumble then r.rumble:Destroy(); r.rumble = nil end end
local function endRoll()
	hush(roll)
	roll = nil
	hpBack.Visible = false
	CAS:UnbindAction("EggJump")
	cam.CameraType = Enum.CameraType.Custom
end

local function shake(amount)
	if roll and UI.Settings.CameraShake then roll.shake = math.max(roll.shake, amount) end
end

Net.Event("RollStart").OnClientEvent:Connect(function(ball, world, countdown)
	UI.Close()
	roll = { ball = ball, shake = 0, active = false, lastSent = Vector3.zero, sendT = 0, camPos = cam.CFrame.Position }
	setHp(Config.Egg.MaxHP)
	hpBack.Visible = true
	CAS:BindAction("EggJump", function(_, state)
		if state == Enum.UserInputState.Begin then jumpEvent:FireServer() end
		return Enum.ContextActionResult.Sink
	end, true, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	CAS:SetTitle("EggJump", "Jump")
	CAS:SetPosition("EggJump", UDim2.new(1, -110, 1, -110))
	local r = roll
	for i = countdown, 1, -1 do
		popText(tostring(i), C.Gold)
		sound("rbxasset://sounds/volume_slider.ogg", 0.8, 0.8)
		task.wait(1)
		if roll ~= r then return end
	end
	popText("ROLL!", C.Green, 0.8)
	sound("rbxasset://sounds/action_jump.mp3", 0.8, 0.9)
	r.active = true
	r.rumble = UI.Sound("Roll", 0)
	if r.rumble then r.rumble.Looped = true end
end)

RunService.RenderStepped:Connect(function(dt)
	if not roll then return end
	local ball = roll.ball
	if not (ball and ball.Parent) then
		-- with streaming on, RollStart can get here before the egg does (and then carries nil): the default camera keeps
		-- following the rider until the egg lands, then the chase camera takes over from where the camera is
		local rolling = workspace:FindFirstChild("Rolling")
		ball = rolling and rolling:FindFirstChild(player.Name .. "_Egg")
		if not ball then return end
		roll.ball, roll.camPos = ball, cam.CFrame.Position
	end
	cam.CameraType = Enum.CameraType.Scriptable
	-- chase camera behind the egg; during the countdown it glides in from wherever it was
	local target = ball.Position
	local desired = target + Vector3.new(0, 13, -30)
	roll.camPos = roll.camPos:Lerp(desired, math.min(1, dt * (roll.active and 6 or 2.2)))
	local cf = CFrame.lookAt(roll.camPos, target + Vector3.new(0, 1, 14))
	if roll.shake > 0.01 then
		local s = roll.shake
		cf *= CFrame.new(math.random(-100, 100) / 100 * s, math.random(-100, 100) / 100 * s, 0) * CFrame.Angles(0, 0, math.random(-100, 100) / 100 * s * 0.03)
		roll.shake *= math.exp(-dt * 8)
	end
	cam.CFrame = cf
	if roll.rumble then -- louder and higher the faster it rolls; silent once it stops being steered
		local v = roll.active and ball.AssemblyLinearVelocity.Magnitude or 0
		roll.rumble.Volume = math.clamp(v / 70, 0, 0.8)
		roll.rumble.PlaybackSpeed = 0.7 + math.clamp(v / 90, 0, 0.8)
	end

	if roll.active then
		-- the default controls' move direction covers every device (touch thumbstick too), already relative to this camera;
		-- the game can't reach their PlayerModule (it isn't in PlayerScripts), so keys and gamepad are read as a fallback
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local dir = hum and Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z) or Vector3.zero
		if dir.Magnitude < 0.05 then
			local mv = moveVector()
			local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit
			local right = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z).Unit
			dir = right * mv.X - look * mv.Z
		end
		roll.sendT += dt
		if (dir - roll.lastSent).Magnitude > 0.05 or roll.sendT > 0.25 then
			roll.lastSent = dir; roll.sendT = 0
			inputEvent:FireServer(dir)
		end
	end
end)

Net.Event("EggHit").OnClientEvent:Connect(function(hp, dmg)
	setHp(hp)
	shake(math.clamp(dmg / 12, 0.4, 4))
	sound("rbxasset://sounds/action_jump_land.mp3", 1, 0.7 + math.random() * 0.3)
	local t = UI.Label({ Text = "-" .. math.floor(dmg + 0.5), TextColor3 = C.Red, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, math.random(-60, 60), 0, 130), Size = UDim2.fromOffset(120, 44), Parent = UI.Gui })
	TweenService:Create(t, TweenInfo.new(0.8), { Position = t.Position - UDim2.fromOffset(0, 50), TextTransparency = 1 }):Play()
	task.delay(0.8, function() t:Destroy() end)
	flash.BackgroundColor3 = Color3.fromRGB(255, 40, 40); flash.BackgroundTransparency = 0.75
	TweenService:Create(flash, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
end)

Net.Event("EggBroke").OnClientEvent:Connect(function(reason)
	if roll then roll.active = false end
	setHp(0)
	shake(4)
	inputEvent:FireServer(Vector3.zero)
	popText(reason == "fell" and "FELL OFF! EGG BROKE!" or reason == "timeout" and "TOO SLOW! EGG BROKE!" or "EGG BROKE! 💥", C.Red, 2.4)
end)

---------------------------------------------------------------- hatch reveal
-- confetti burst (visual only): one emitter per colour so every piece keeps a single colour
local CONFETTI = { Color3.fromRGB(255, 70, 90), Color3.fromRGB(255, 210, 50), Color3.fromRGB(70, 220, 120), Color3.fromRGB(70, 170, 255), Color3.fromRGB(190, 100, 255) }
local function confetti(pos)
	local holder = Instance.new("Part")
	holder.Anchored = true; holder.CanCollide = false; holder.CanTouch = false; holder.CanQuery = false
	holder.Transparency = 1; holder.Size = Vector3.one; holder.CFrame = CFrame.new(pos); holder.Parent = workspace
	for _, color in ipairs(CONFETTI) do
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = Visuals.Textures.sparkle; pe.Color = ColorSequence.new(color); pe.LightEmission = 0.3
		pe.Rate = 0; pe.Lifetime = NumberRange.new(1.6, 2.6); pe.Speed = NumberRange.new(25, 45); pe.SpreadAngle = Vector2.new(60, 60)
		pe.Acceleration = Vector3.new(0, -35, 0); pe.Drag = 1.5; pe.Rotation = NumberRange.new(0, 360); pe.RotSpeed = NumberRange.new(-300, 300)
		pe.Size = NumberSequence.new(0.8, 0.4)
		pe.Parent = holder
		pe:Emit(35)
	end
	task.delay(4, function() holder:Destroy() end)
end

Net.Event("Hatched").OnClientEvent:Connect(function(info)
	if not roll then return end
	roll.active = false
	inputEvent:FireServer(Vector3.zero)
	local ball = info.Ball
	local r = roll
	local center = ball.Position
	hush(r)
	popText("HATCHING!", C.Gold, 1.4)
	-- camera swings in front of the egg
	r.camPos = center + Vector3.new(0, 7, 24)
	local hold = CFrame.lookAt(center + Vector3.new(0, 7, 24), center + Vector3.new(0, 2, 0))
	TweenService:Create(cam, TweenInfo.new(0.6, Enum.EasingStyle.Quad), { CFrame = hold }):Play()
	roll = nil -- stop the chase camera; keep the HP bar until the respawn

	-- egg shakes harder and harder
	local base = ball.CFrame
	local t0 = os.clock()
	while os.clock() - t0 < 1.6 and ball.Parent do
		local k = (os.clock() - t0) / 1.6
		ball.CFrame = base * CFrame.Angles(math.sin(os.clock() * 40) * 0.2 * k, 0, math.cos(os.clock() * 33) * 0.2 * k)
		sound("rbxasset://sounds/action_jump_land.mp3", 0.3 * k, 1.5)
		task.wait(0.08)
	end
	-- flash + pop
	flash.BackgroundColor3 = Color3.new(1, 1, 1); flash.BackgroundTransparency = 0
	TweenService:Create(flash, TweenInfo.new(0.7), { BackgroundTransparency = 1 }):Play()
	sound("rbxasset://sounds/impact_explosion_03.mp3", 0.4, 1.6)
	local rank = Util.RarityRank(info.Rarity) or 1 -- a fanfare from Epic up, a bigger one from Mythic up
	UI.Sound(rank >= Util.RarityRank("Mythic") and "BigFanfare" or rank >= Util.RarityRank("Epic") and "Fanfare" or "Pop", 0.7)
	confetti(center + Vector3.new(0, 2, 0))
	if ball.Parent then
		for _, p in ipairs(ball:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end end
		ball.LocalTransparencyModifier = 1
	end
	local model = Visuals.Create(info.Name, info.Mutation)
	if model then
		local full = model:GetScale()
		model:ScaleTo(full * 0.1)
		model:PivotTo(CFrame.new(center + Vector3.new(0, -3, 0)))
		model.Parent = workspace
		local s0 = os.clock()
		while os.clock() - s0 < 0.5 do
			local a = TweenService:GetValue((os.clock() - s0) / 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			model:ScaleTo(math.max(0.05, full * (0.1 + 0.9 * a)))
			task.wait()
		end
		model:ScaleTo(full)
		task.spawn(function()
			local spin = 0
			while model.Parent do
				spin += 0.03
				model:PivotTo(CFrame.new(center + Vector3.new(0, -3, 0)) * CFrame.Angles(0, spin, 0))
				task.wait()
			end
		end)
		task.delay(Config.Egg.HatchSeconds - 2.3, function() model:Destroy() end)
	end

	big.Visible = false
	hatchName.Text = info.Name
	UI.RarityText(hatchName, info.Rarity)
	hatchRarity.Text = info.Rarity:upper()
	UI.RarityText(hatchRarity, info.Rarity)
	local mut = Util.Mutation(info.Mutation)
	hatchMut.Text = mut and ("✨ " .. mut.Name .. " mutation! x" .. mut.Multiplier) or ""
	hatchMut.TextColor3 = mut and mut.Color or C.Text
	-- luck comes from the egg's size, a clean run, or both
	local sizeLuck = Util.EggLuck(info.Size)
	local why = {}
	if sizeLuck > 0 then table.insert(why, info.Size .. " egg") end
	if info.Luck > sizeLuck then table.insert(why, (info.HP >= Config.Egg.MaxHP and "Perfect" or "Clean") .. " run") end
	hatchLuck.Text = info.Luck > 0 and ("🍀 +%d%% Luck — %s!"):format(math.round(info.Luck * 100), table.concat(why, " + ")) or ""
	local entry = { Name = info.Name, Mutation = info.Mutation }
	hatchNote.Text = info.Placed and ("Sent to your base!  " .. Util.Money(Util.Income(entry)) .. "/s")
		or ("Base full — sold for " .. Util.Money(Util.Income(entry) * Config.SellValueSeconds))
	hatchCard.Visible = true
	local s = hatchCard:FindFirstChildOfClass("UIScale") or UI.new("UIScale", { Parent = hatchCard })
	s.Scale = 0.4
	TweenService:Create(s, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(Config.Egg.HatchSeconds - 1.7, function() hatchCard.Visible = false end)
end)

player.CharacterAdded:Connect(function()
	endRoll()
	big.Visible = false
	hatchCard.Visible = false
end)

-- Studio only: build/checks/rollcam.luau asks what the chase camera is doing through DevCam
if RunService:IsStudio() then
	task.spawn(function()
		local probe = RS:WaitForChild("Net"):WaitForChild("DevCam", 10)
		if not probe then return end
		probe.OnClientInvoke = function()
			return { rolling = roll ~= nil, ball = roll ~= nil and roll.ball ~= nil and roll.ball.Parent ~= nil,
				type = cam.CameraType.Name, cam = cam.CFrame.Position }
		end
	end)
end
