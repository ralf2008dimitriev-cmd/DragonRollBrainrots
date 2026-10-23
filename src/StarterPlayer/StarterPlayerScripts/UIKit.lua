-- UIKit: the one ScreenGui, small builders, latest server state, settings, toasts and panels.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Net = require(RS:WaitForChild("Net"))
local Util = require(RS:WaitForChild("Util"))

local player = Players.LocalPlayer
local UI = {}

UI.Font = Enum.Font.FredokaOne
UI.Colors = {
	Panel = Color3.fromRGB(30, 28, 48), PanelLight = Color3.fromRGB(48, 44, 74), Text = Color3.fromRGB(255, 255, 255),
	Sub = Color3.fromRGB(190, 185, 220), Green = Color3.fromRGB(80, 220, 110), Red = Color3.fromRGB(235, 70, 80),
	Gold = Color3.fromRGB(255, 205, 60), Blue = Color3.fromRGB(70, 160, 255), Purple = Color3.fromRGB(160, 90, 255),
	Gray = Color3.fromRGB(110, 110, 125),
}
UI.Rainbow = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)), ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 200, 40)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(80, 255, 80)), ColorSequenceKeypoint.new(0.6, Color3.fromRGB(60, 200, 255)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(150, 80, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 60, 200)),
})

UI.State = { Money = 0, Speed = 0, Brainrots = {}, Treadmills = {}, Slots = Config.Slots.Start, Floors = 1, Pity = 0, Income = 0 }
UI.StateChanged = Instance.new("BindableEvent")
-- Detail: phones and tablets (touch, no keyboard) start on low detail (Detail.client.lua, Falls.client.lua)
UI.Settings = { CameraShake = true, Sounds = true, Music = true, Animations = true,
	Detail = not (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) }
UI.SettingsChanged = Instance.new("BindableEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "GameUI"; gui.ResetOnSpawn = false; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- clear of Roblox's top-bar buttons and the phone's notch
gui.Parent = player:WaitForChild("PlayerGui")
UI.Gui = gui
local scale = Instance.new("UIScale"); scale.Parent = gui
local function rescale()
	local size = gui.AbsoluteSize -- the space left inside the safe insets
	scale.Scale = Util.UIScale(size.X, size.Y, UserInputService.TouchEnabled)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(rescale)
rescale()

function UI.new(class, props, children)
	local i = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then i[k] = v end
	end
	for _, c in ipairs(children or {}) do c.Parent = i end
	if props and props.Parent then i.Parent = props.Parent end
	return i
end

function UI.Round(inst, px) UI.new("UICorner", { CornerRadius = UDim.new(0, px or 12), Parent = inst }); return inst end
function UI.Stroke(inst, color, thick)
	UI.new("UIStroke", { Color = color or Color3.new(0, 0, 0), Thickness = thick or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = inst })
	return inst
end

function UI.Label(props)
	local l = UI.new("TextLabel", {
		BackgroundTransparency = 1, Font = UI.Font, TextColor3 = UI.Colors.Text, TextScaled = true, Text = "",
	})
	for k, v in pairs(props) do if k ~= "Parent" then l[k] = v end end
	UI.new("UIStroke", { Thickness = 1.5, Color = Color3.new(0, 0, 0), Parent = l })
	l.Parent = props.Parent
	return l
end

local clickSound = UI.new("Sound", { SoundId = Config.Sounds.Click, Volume = 0.4, Parent = gui })
function UI.Click() if UI.Settings.Sounds then clickSound:Play() end end
-- one of the game's effects (Config.Sounds[name]) for this player only, unless Sound Effects is off in Settings
function UI.Sound(name, volume, speed)
	if not UI.Settings.Sounds then return end
	local s = UI.new("Sound", { SoundId = Config.Sounds[name], Volume = volume or 0.6, PlaybackSpeed = speed or 1, Parent = gui })
	s.Ended:Connect(function() s:Destroy() end)
	s:Play()
	return s
end

function UI.Button(props)
	local color = props.Color or UI.Colors.Blue
	local b = UI.new("TextButton", {
		BackgroundColor3 = color, Font = UI.Font, TextColor3 = UI.Colors.Text, TextScaled = true, AutoButtonColor = false,
		Selectable = true,
	})
	for k, v in pairs(props) do if k ~= "Parent" and k ~= "Color" and k ~= "OnClick" and k ~= "Radius" then b[k] = v end end
	UI.Round(b, props.Radius or 10)
	UI.new("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b })
	UI.new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = b })
	local s = UI.new("UIScale", { Parent = b })
	b.MouseEnter:Connect(function() TweenService:Create(s, TweenInfo.new(0.1), { Scale = 1.05 }):Play() end)
	b.MouseLeave:Connect(function() TweenService:Create(s, TweenInfo.new(0.1), { Scale = 1 }):Play() end)
	b.Activated:Connect(function()
		s.Scale = 0.92
		TweenService:Create(s, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		UI.Click()
		if props.OnClick then props.OnClick() end
	end)
	b.Parent = props.Parent
	return b
end

function UI.RarityText(label, rarity)
	local r = Config.Rarities[rarity] or Config.Rarities.Common
	local old = label:FindFirstChildOfClass("UIGradient")
	if old then old:Destroy() end
	if r.Rainbow then
		label.TextColor3 = Color3.new(1, 1, 1)
		UI.new("UIGradient", { Color = UI.Rainbow, Parent = label })
	else
		label.TextColor3 = r.Color
	end
end

---------------------------------------------------------------- toasts
local toastHolder = UI.new("Frame", {
	BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 120),
	Size = UDim2.fromOffset(560, 200), Parent = gui,
}, { UI.new("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
local toastN = 0
function UI.Toast(text, color)
	if color == UI.Colors.Red then UI.Sound("Bad", 0.5) end -- a refusal
	toastN += 1
	local f = UI.Round(UI.new("Frame", { BackgroundColor3 = UI.Colors.Panel, BackgroundTransparency = 0.15, Size = UDim2.fromOffset(520, 40), LayoutOrder = toastN, Parent = toastHolder }), 10)
	UI.Stroke(f, color or UI.Colors.Gold, 2)
	local l = UI.Label({ Text = text, TextColor3 = color or UI.Colors.Text, Size = UDim2.new(1, -16, 1, -8), Position = UDim2.fromOffset(8, 4), Parent = f })
	local s = UI.new("UIScale", { Scale = 0.6, Parent = f })
	TweenService:Create(s, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(3, function()
		TweenService:Create(f, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(l, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
		task.wait(0.3)
		f:Destroy()
	end)
end

---------------------------------------------------------------- panels (one open at a time)
local panels = {}
UI.PanelOpened = Instance.new("BindableEvent")
function UI.Panel(name, title, size)
	local f = UI.Round(UI.new("Frame", {
		Name = name, BackgroundColor3 = UI.Colors.Panel, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52),
		Size = size or UDim2.fromOffset(660, 470), Visible = false, Parent = gui,
	}), 18)
	UI.Stroke(f, UI.Colors.Purple, 3)
	UI.Label({ Text = title, Size = UDim2.new(1, -120, 0, 40), Position = UDim2.fromOffset(20, 10), TextXAlignment = Enum.TextXAlignment.Left, Name = "Title", Parent = f })
	UI.Button({ Text = "X", Color = UI.Colors.Red, Size = UDim2.fromOffset(40, 40), Position = UDim2.new(1, -52, 0, 10), Parent = f, OnClick = function() UI.Close() end })
	local body = UI.new("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 60), Size = UDim2.new(1, -32, 1, -76), Parent = f })
	panels[name] = f
	return f, body
end

function UI.Open(name)
	for n, p in pairs(panels) do p.Visible = (n == name) and not p.Visible end
	local p = panels[name]
	if p and p.Visible then
		local s = p:FindFirstChildOfClass("UIScale") or UI.new("UIScale", { Parent = p })
		s.Scale = 0.7
		TweenService:Create(s, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		UI.PanelOpened:Fire(name)
		if UserInputService.GamepadEnabled then
			for _, d in ipairs(p:GetDescendants()) do
				if d:IsA("GuiButton") and d.Visible then GuiService.SelectedObject = d; break end
			end
		end
	end
end

function UI.Close()
	for _, p in pairs(panels) do p.Visible = false end
	GuiService.SelectedObject = nil
end

function UI.IsOpen(name) return panels[name] and panels[name].Visible end

---------------------------------------------------------------- server sync
Net.Event("State").OnClientEvent:Connect(function(s)
	UI.State = s
	UI.StateChanged:Fire(s)
end)
Net.Event("Toast").OnClientEvent:Connect(UI.Toast)

-- Studio only: forward client warnings/errors to the server log (see Main.server.lua)
if game:GetService("RunService"):IsStudio() then
	task.spawn(function()
		local devLog = RS:WaitForChild("Net"):WaitForChild("DevLog", 10)
		if not devLog then return end
		local function send(msg, kind)
			if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then devLog:FireServer(msg) end
		end
		for _, l in ipairs(game:GetService("LogService"):GetLogHistory()) do send(l.message, l.messageType) end
		game:GetService("LogService").MessageOut:Connect(send)
	end)
end

return UI
