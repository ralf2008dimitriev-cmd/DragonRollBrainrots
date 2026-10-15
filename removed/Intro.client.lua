-- Intro: camera sweeps from Sky Peak down past every world, a giant dragon flies by, then logo + PLAY. Skippable.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Util = require(RS:WaitForChild("Util"))
local UI = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local C = UI.Colors
local M = Config.Map

local gui = UI.new("ScreenGui", { Name = "Intro", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10, Enabled = false, Parent = player:WaitForChild("PlayerGui") })
UI.new("UIScale", { Parent = gui })
local top = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0.11, 0), Parent = gui })
local bottom = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.11, 0), Parent = gui })
local caption = UI.Label({ Text = "", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(600, 40), TextColor3 = C.Gold, Parent = gui })
local logo = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(760, 300), Visible = false, Parent = gui })
local logoScale = UI.new("UIScale", { Parent = logo })
local title1 = UI.Label({ Text = "🐉 DRAGON ROLL", TextColor3 = C.Gold, Size = UDim2.new(1, 0, 0, 120), Parent = logo })
local title2 = UI.Label({ Text = "BRAINROTS", Size = UDim2.new(1, 0, 0, 90), Position = UDim2.fromOffset(0, 112), Parent = logo })
local grad = UI.new("UIGradient", { Color = UI.Rainbow, Parent = title2 })
local done = Instance.new("BindableEvent")
local play = UI.Button({ Text = "▶ PLAY", Color = C.Green, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(260, 70), Position = UDim2.new(0.5, 0, 0, 218), Radius = 20, Parent = logo,
	OnClick = function() done:Fire() end })
local skip = UI.Button({ Text = "Skip ⏭", Color = C.Gray, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0.11, 12), Size = UDim2.fromOffset(120, 44), Parent = gui,
	OnClick = function() done:Fire() end })

local function letterbox(scale)
	gui:FindFirstChildOfClass("UIScale").Scale = UI.Gui:FindFirstChildOfClass("UIScale").Scale
	top.Size = UDim2.new(1, 0, scale, 0); bottom.Size = UDim2.new(1, 0, scale, 0)
end

-- a local copy of the showcase dragon, welded to one anchored part so moving it is cheap
local function makeFlyer()
	local src = workspace:FindFirstChild(Config.DragonModelName)
	if not src then return end
	local d = src:Clone()
	for _, s in ipairs(d:GetDescendants()) do
		if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end
	end
	local root
	for _, p in ipairs(d:GetDescendants()) do
		if p:IsA("BasePart") then
			root = root or p
			p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
			p.Anchored = true
		end
	end
	if not root then return end
	d:ScaleTo(3)
	for _, p in ipairs(d:GetDescendants()) do
		if p:IsA("BasePart") and p ~= root then p.Anchored = false end
	end
	local offset = d:GetPivot():ToObjectSpace(root.CFrame)
	d.Parent = workspace
	return d, function(cf) root.CFrame = cf * offset end
end

local running = false
local function playIntro()
	if running then return end
	running = true
	local finished = false
	local conn = done.Event:Connect(function() finished = true end)
	UI.Gui.Enabled = false
	gui.Enabled = true
	logo.Visible = false; skip.Visible = true; caption.Text = ""
	letterbox(0.11)
	cam.CameraType = Enum.CameraType.Scriptable

	-- waypoints: above Sky Peak, then past each world, ending over the bases looking up the mountain
	local shots = { CFrame.lookAt(Vector3.new(-10, Util.TopY + 110, Util.TopZ - 60), Vector3.new(-25, Util.TopY, Util.PlateauCenterZ(#Config.Worlds))) }
	for k = #Config.Worlds, 1, -1 do
		local zc = Util.PlateauCenterZ(k)
		table.insert(shots, CFrame.lookAt(Vector3.new(95, k * M.WorldHeight + 35, zc + 70), Vector3.new(-25, k * M.WorldHeight + 5, zc)))
	end
	table.insert(shots, CFrame.lookAt(Vector3.new(0, 70, 260), Vector3.new(0, 40, -150)))
	cam.CFrame = shots[1]
	local per = 6.2 / (#shots - 1)
	local flyer
	task.spawn(function()
		for i = 2, #shots do
			if finished then return end
			local k = #Config.Worlds - (i - 2)
			caption.Text = Config.Worlds[k] and ("World " .. k .. " — " .. Config.Worlds[k].Name) or "Your base"
			TweenService:Create(cam, TweenInfo.new(per, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = shots[i] }):Play()
			if i == 3 then
				-- giant dragon crosses the screen in camera space
				local move
				flyer, move = makeFlyer()
				if flyer then
					task.spawn(function()
						local t0 = os.clock()
						while flyer.Parent and os.clock() - t0 < 2.4 and not finished do
							local a = (os.clock() - t0) / 2.4
							local cf = cam.CFrame * CFrame.new(-110 + 220 * a, 8 + math.sin(a * 6) * 4, -75) * CFrame.Angles(0, math.rad(90), math.rad(-8))
							move(cf)
							RunService.RenderStepped:Wait()
						end
						flyer:Destroy()
					end)
				end
			end
			task.wait(per)
		end
		if finished then return end
		caption.Text = ""
		logo.Visible = true
		logoScale.Scale = 0.2
		TweenService:Create(logoScale, TweenInfo.new(0.6, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		skip.Visible = false
		if UserInputService.GamepadEnabled then GuiService.SelectedObject = play end
	end)
	-- rainbow title shimmer
	local shimmer = RunService.RenderStepped:Connect(function(dt) grad.Rotation = (grad.Rotation + dt * 60) % 360 end)

	while not finished do task.wait() end
	conn:Disconnect(); shimmer:Disconnect()
	if flyer then flyer:Destroy() end
	GuiService.SelectedObject = nil
	TweenService:Create(top, TweenInfo.new(0.4), { Size = UDim2.new(1, 0, 0, 0) }):Play()
	TweenService:Create(bottom, TweenInfo.new(0.4), { Size = UDim2.new(1, 0, 0, 0) }):Play()
	logo.Visible = false; skip.Visible = false; caption.Text = ""
	task.wait(0.4)
	gui.Enabled = false
	UI.Gui.Enabled = true
	cam.CameraType = Enum.CameraType.Custom
	running = false
end

UI.SettingsChanged.Event:Connect(function(key) if key == "ReplayIntro" then task.spawn(playIntro) end end)
if not player.Character then player.CharacterAdded:Wait() end
task.wait(1)
playIntro()
