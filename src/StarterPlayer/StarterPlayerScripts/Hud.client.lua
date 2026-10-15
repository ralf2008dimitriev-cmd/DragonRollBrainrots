-- Hud: money/speed/world display, side buttons, and the Inventory, Shop, Settings and Mutation Machine panels.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CAS = game:GetService("ContextActionService")
local CS = game:GetService("CollectionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Util = require(RS:WaitForChild("Util"))
local Net = require(RS:WaitForChild("Net"))
local UI = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local C = UI.Colors
local gui = UI.Gui

---------------------------------------------------------------- top-left stats
local stats = UI.new("Frame", { Name = "Stats", BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 70), Size = UDim2.fromOffset(260, 170), Parent = gui },
	{ UI.new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
local function pill(order, icon, color)
	local f = UI.Round(UI.new("Frame", { BackgroundColor3 = C.Panel, BackgroundTransparency = 0.1, Size = UDim2.fromOffset(250, 46), LayoutOrder = order, Parent = stats }), 23)
	UI.Stroke(f, color, 2.5)
	UI.Label({ Text = icon, Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(6, 5), Parent = f })
	local main = UI.Label({ Text = "", TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -56, 0, 30), Position = UDim2.fromOffset(48, 3), Parent = f })
	local sub = UI.Label({ Text = "", TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -56, 0, 13), Position = UDim2.fromOffset(48, 31), Parent = f })
	return main, sub
end
local moneyLabel, incomeLabel = pill(1, "💰", C.Green)
local speedLabel, speedSub = pill(2, "👟", C.Blue)
local worldLabel, worldSub = pill(3, "⛰️", C.Gold)

local shownMoney = 0
RunService.RenderStepped:Connect(function(dt)
	local target = UI.State.Money
	shownMoney += (target - shownMoney) * math.min(1, dt * 8)
	if math.abs(target - shownMoney) < 0.5 then shownMoney = target end
	moneyLabel.Text = Util.Money(shownMoney)
end)

local function worldAt(pos)
	-- highest world whose plateau front edge is behind this position
	local M = Config.Map
	local current = 0
	for k = 1, #Config.Worlds do
		local front = M.FootZ - k * M.SlopeLength - (k - 1) * M.PlateauDepth
		if pos.Z <= front + 5 and pos.Y > (k - 0.5) * M.WorldHeight then current = k end
	end
	return current
end

local function refreshStats(s)
	incomeLabel.Text = "+" .. Util.Money(s.Income) .. "/s"
	speedLabel.Text = "Speed " .. Util.Format(s.Speed)
	speedSub.Text = player:GetAttribute("OnTreadmill") and ("Training +" .. player:GetAttribute("OnTreadmill") .. "/s 🏃") or ("Walk speed " .. math.floor(Util.WalkSpeed(s.Speed)))
end
UI.StateChanged.Event:Connect(refreshStats)

task.spawn(function()
	while true do
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			local k = worldAt(root.Position)
			worldLabel.Text = k == 0 and "Base" or Config.Worlds[k].Name
			local nextWorld = Config.Worlds[k + 1]
			worldSub.Text = nextWorld and ("Next: " .. nextWorld.Name .. " (" .. nextWorld.MinSpeed .. " Speed)") or "Top of the mountain!"
		end
		task.wait(0.5)
	end
end)

---------------------------------------------------------------- carrying hint
local carry = UI.Round(UI.new("Frame", { BackgroundColor3 = C.Panel, BackgroundTransparency = 0.1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 66), Size = UDim2.fromOffset(440, 40), Visible = false, Parent = gui }), 20)
UI.Stroke(carry, C.Gold, 2.5)
local carryText = UI.Label({ Size = UDim2.new(1, -20, 1, -8), Position = UDim2.fromOffset(10, 4), TextColor3 = C.Gold, Parent = carry })
local function refreshCarry()
	local w = player:GetAttribute("CarryingEgg")
	carry.Visible = w ~= nil
	if w then carryText.Text = "🥚 Carrying " .. Config.Worlds[w].Egg .. " → step on START ROLL" end
end
player:GetAttributeChangedSignal("CarryingEgg"):Connect(refreshCarry)

---------------------------------------------------------------- side buttons
local side = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.55, 0), Size = UDim2.fromOffset(80, 260), Parent = gui },
	{ UI.new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })
local function sideButton(order, icon, text, color, panel)
	local b = UI.Button({ Text = "", Color = color, Size = UDim2.fromOffset(76, 76), LayoutOrder = order, Radius = 16, Parent = side, OnClick = function() UI.Open(panel) end })
	UI.Label({ Text = icon, Size = UDim2.new(1, 0, 0.62, 0), Parent = b })
	UI.Label({ Text = text, Size = UDim2.new(1, 0, 0.3, 0), Position = UDim2.fromScale(0, 0.66), Parent = b })
end
sideButton(1, "🎒", "Inventory", C.Purple, "Inventory")
sideButton(2, "🛒", "Shop", C.Green, "Shop")
sideButton(3, "⚙️", "Settings", C.Gray, "Settings")

---------------------------------------------------------------- inventory
local _, invBody = UI.Panel("Inventory", "🎒 Inventory")
local invHeader = UI.Label({ Size = UDim2.new(1, 0, 0, 24), TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left, Parent = invBody })
local invList = UI.new("ScrollingFrame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 1, -32),
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, Parent = invBody },
	{ UI.new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })

local function sortedBrainrots()
	local list = table.clone(UI.State.Brainrots)
	table.sort(list, function(a, b) return Util.Income(a) > Util.Income(b) end)
	return list
end

local function brainrotRow(parent, entry, order, rightWidth)
	local def = Util.Brainrot(entry.Name)
	local row = UI.Round(UI.new("Frame", { BackgroundColor3 = C.PanelLight, Size = UDim2.new(1, -12, 0, 58), LayoutOrder = order, Parent = parent }), 10)
	local bar = UI.Round(UI.new("Frame", { BackgroundColor3 = Config.Rarities[def.Rarity].Color, Size = UDim2.new(0, 8, 1, -12), Position = UDim2.fromOffset(6, 6), Parent = row }), 4)
	if def.Rarity == "Secret" then UI.new("UIGradient", { Color = UI.Rainbow, Rotation = 90, Parent = bar }) end
	local name = UI.Label({ Text = entry.Name, Size = UDim2.new(1, -(rightWidth + 30), 0, 28), Position = UDim2.fromOffset(22, 4), TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
	UI.RarityText(name, def.Rarity)
	local mut = Util.Mutation(entry.Mutation)
	local sub = UI.Label({ Text = def.Rarity .. (mut and ("  •  " .. mut.Name .. " x" .. mut.Multiplier) or "  •  No mutation") .. "  •  " .. Util.Money(Util.Income(entry)) .. "/s",
		TextColor3 = mut and mut.Color or C.Sub, Size = UDim2.new(1, -(rightWidth + 30), 0, 18), Position = UDim2.fromOffset(22, 34), TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
	return row, sub
end

local function refreshInventory()
	if not UI.IsOpen("Inventory") then return end
	local s = UI.State
	invHeader.Text = ("%d / %d slots  •  %s/s total"):format(#s.Brainrots, s.Slots, Util.Money(s.Income))
	for _, c in ipairs(invList:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	if #s.Brainrots == 0 then
		UI.Label({ Text = "No brainrots yet! Grab an egg on the mountain and roll it down 🥚", TextColor3 = C.Sub, Size = UDim2.new(1, -12, 0, 30), Parent = invList })
	end
	for i, entry in ipairs(sortedBrainrots()) do
		local row = brainrotRow(invList, entry, i, 140)
		local value = Util.Income(entry) * Config.SellValueSeconds
		local armed = false
		local btn
		btn = UI.Button({ Text = "Sell " .. Util.Money(value), Color = C.Red, Size = UDim2.fromOffset(130, 40), Position = UDim2.new(1, -140, 0, 9), Parent = row, OnClick = function()
			if not armed then
				armed = true; btn.Text = "Sure?"
				task.delay(3, function() if btn.Parent then armed = false; btn.Text = "Sell " .. Util.Money(value) end end)
				return
			end
			local ok, msg = Net.Func("Sell"):InvokeServer(entry.Id)
			UI.Toast(msg, ok and C.Green or C.Red)
		end })
	end
end
UI.StateChanged.Event:Connect(refreshInventory)
UI.PanelOpened.Event:Connect(function(n) if n == "Inventory" then refreshInventory() end end)

---------------------------------------------------------------- shop
local _, shopBody = UI.Panel("Shop", "🛒 Shop")
local shopList = UI.new("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, Parent = shopBody },
	{ UI.new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
local shopRows = {}
local function shopRow(order, swatch, title, sub, onBuy)
	local row = UI.Round(UI.new("Frame", { BackgroundColor3 = C.PanelLight, Size = UDim2.new(1, -12, 0, 60), LayoutOrder = order, Parent = shopList }), 10)
	UI.Round(UI.new("Frame", { BackgroundColor3 = swatch, Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(8, 8), Parent = row }), 8)
	UI.Label({ Text = title, Size = UDim2.new(1, -230, 0, 28), Position = UDim2.fromOffset(62, 4), TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
	local subL = UI.Label({ Text = sub, TextColor3 = C.Sub, Size = UDim2.new(1, -230, 0, 18), Position = UDim2.fromOffset(62, 34), TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
	local btn = UI.Button({ Text = "", Color = C.Green, Size = UDim2.fromOffset(150, 42), Position = UDim2.new(1, -160, 0, 9), Parent = row, OnClick = onBuy })
	return btn, subL
end
local function buyResult(ok, msg) UI.Toast(msg, ok and C.Green or C.Red) end
local slotBtn, slotSub = shopRow(0, Color3.fromRGB(255, 255, 255), "➕ Extra Base Slot", "", function()
	buyResult(Net.Func("BuySlot"):InvokeServer())
end)
for i, def in ipairs(Config.Treadmills) do
	local btn = shopRow(i, def.Color, "🏃 " .. def.Name, "+" .. def.SpeedPerSecond .. " Speed per second while running on it", function()
		buyResult(Net.Func("BuyTreadmill"):InvokeServer(def.Name))
	end)
	shopRows[def.Name] = { btn = btn, def = def }
end
local function refreshShop()
	local s = UI.State
	local maxed = s.Slots >= Config.Slots.Max
	local price = Util.SlotPrice(s.Slots)
	slotSub.Text = ("You have %d / %d slots"):format(s.Slots, Config.Slots.Max)
	slotBtn.Text = maxed and "MAXED" or Util.Money(price)
	slotBtn.BackgroundColor3 = (maxed or s.Money < price) and C.Gray or C.Green
	for name, r in pairs(shopRows) do
		local owned = s.Treadmills[name]
		r.btn.Text = owned and "OWNED ✓" or Util.Money(r.def.Price)
		r.btn.BackgroundColor3 = owned and C.Blue or (s.Money < r.def.Price and C.Gray or C.Green)
	end
end
UI.StateChanged.Event:Connect(refreshShop)

---------------------------------------------------------------- settings
local _, setBody = UI.Panel("Settings", "⚙️ Settings", UDim2.fromOffset(460, 300))
UI.new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = setBody })
local function toggle(order, key, text)
	local row = UI.Round(UI.new("Frame", { BackgroundColor3 = C.PanelLight, Size = UDim2.new(1, 0, 0, 54), LayoutOrder = order, Parent = setBody }), 10)
	UI.Label({ Text = text, Size = UDim2.new(1, -150, 0, 30), Position = UDim2.fromOffset(14, 12), TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
	local b
	b = UI.Button({ Text = "", Size = UDim2.fromOffset(110, 38), Position = UDim2.new(1, -122, 0, 8), Parent = row, OnClick = function()
		UI.Settings[key] = not UI.Settings[key]
		b.Text = UI.Settings[key] and "ON" or "OFF"
		b.BackgroundColor3 = UI.Settings[key] and C.Green or C.Gray
		UI.SettingsChanged:Fire(key, UI.Settings[key])
	end })
	b.Text = UI.Settings[key] and "ON" or "OFF"
	b.BackgroundColor3 = UI.Settings[key] and C.Green or C.Gray
end
toggle(1, "CameraShake", "📳 Camera Shake")
toggle(2, "Sounds", "🔊 Sound Effects")
toggle(3, "Animations", "🐉 Brainrot Animations")

---------------------------------------------------------------- mutation machine
local machine, mBody = UI.Panel("Machine", "🧬 Mutation Machine", UDim2.fromOffset(820, 500))
local pickList = UI.new("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -8, 1, 0), CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, Parent = mBody },
	{ UI.new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
local right = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0.5, 8, 0, 0), Size = UDim2.new(0.5, -8, 1, 0), Parent = mBody })
local selName = UI.Label({ Text = "Pick a brainrot ←", Size = UDim2.new(1, 0, 0, 30), Parent = right })
local selInfo = UI.Label({ Text = "", TextColor3 = C.Sub, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 32), Parent = right })
local odds = UI.Round(UI.new("Frame", { BackgroundColor3 = C.PanelLight, Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 176), Parent = right }), 10)
UI.new("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder, Parent = odds })
UI.new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = odds })
UI.Label({ Text = "ODDS — every spin gives a mutation", TextColor3 = C.Gold, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 0, Parent = odds })
for i, m in ipairs(Config.Mutations) do
	local l = UI.Label({ Text = ("%s  —  %d%%  —  x%s income"):format(m.Name, m.Chance, tostring(m.Multiplier)), TextColor3 = m.Color,
		Size = UDim2.new(1, 0, 0, 20), LayoutOrder = i, TextXAlignment = Enum.TextXAlignment.Left, Parent = odds })
	if m.Name == "Rainbow" then l.TextColor3 = Color3.new(1, 1, 1); UI.new("UIGradient", { Color = UI.Rainbow, Parent = l }) end
end
local pityLabel = UI.Label({ Text = "", TextColor3 = C.Sub, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 240), Parent = right })
local reel = UI.Round(UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(15, 12, 28), Position = UDim2.fromOffset(0, 266), Size = UDim2.new(1, 0, 0, 56), Parent = right }), 10)
UI.Stroke(reel, C.Purple, 2)
local reelText = UI.Label({ Text = "?", Size = UDim2.new(1, -16, 1, -10), Position = UDim2.fromOffset(8, 5), Parent = reel })
local spinBtn = UI.Button({ Text = "SPIN", Color = C.Purple, Size = UDim2.new(1, 0, 0, 52), Position = UDim2.fromOffset(0, 332), Parent = right })
local keepBtn = UI.Button({ Text = "Keep Old", Color = C.Blue, Size = UDim2.new(0.5, -4, 0, 52), Position = UDim2.fromOffset(0, 332), Visible = false, Parent = right })
local takeBtn = UI.Button({ Text = "Take New", Color = C.Gold, Size = UDim2.new(0.5, -4, 0, 52), Position = UDim2.new(0.5, 4, 0, 332), Visible = false, Parent = right })

local selected, spinning = nil, false
local function selectedEntry()
	for _, e in ipairs(UI.State.Brainrots) do if e.Id == selected then return e end end
end
local function refreshMachine()
	if not UI.IsOpen("Machine") then return end
	local s = UI.State
	local left = Config.Pity.Threshold - s.Pity
	pityLabel.Text = left <= 0 and "✨ PITY READY: next spin is Rainbow or better!" or
		("Pity: %d / %d  (Rainbow+ guaranteed in %d)"):format(s.Pity, Config.Pity.Threshold, left)
	if spinning then return end
	for _, c in ipairs(pickList:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	for i, entry in ipairs(sortedBrainrots()) do
		local row = brainrotRow(pickList, entry, i, 0)
		if entry.Id == selected then UI.Stroke(row, C.Gold, 3) end
		UI.new("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), Selectable = true, Parent = row }).Activated:Connect(function()
			selected = entry.Id; UI.Click(); refreshMachine()
		end)
	end
	local e = selectedEntry()
	if not e then
		selected = nil
		selName.Text = #s.Brainrots == 0 and "No brainrots yet" or "Pick a brainrot ←"
		selName.TextColor3 = C.Text
		selInfo.Text = ""
		spinBtn.Text = "SPIN"; spinBtn.BackgroundColor3 = C.Gray
		return
	end
	local def = Util.Brainrot(e.Name)
	local mut = Util.Mutation(e.Mutation)
	local cost = Config.Rarities[def.Rarity].SpinCost
	selName.Text = e.Name
	UI.RarityText(selName, def.Rarity)
	selInfo.Text = (mut and ("Current: " .. mut.Name .. " x" .. mut.Multiplier) or "Current: none") .. "  •  " .. Util.Money(Util.Income(e)) .. "/s"
	spinBtn.Text = "SPIN  " .. Util.Money(cost)
	spinBtn.BackgroundColor3 = s.Money >= cost and C.Purple or C.Gray
end
UI.StateChanged.Event:Connect(refreshMachine)
UI.PanelOpened.Event:Connect(function(n) if n == "Machine" then refreshMachine() end end)

local function machineFx(on)
	for _, ring in ipairs(CS:GetTagged("MachineRing")) do ring:SetAttribute("Fast", on) end
end

local function playReel(result)
	local names = {}
	for _, m in ipairs(Config.Mutations) do table.insert(names, m) end
	local delay, i = 0.04, math.random(1, #names)
	local t0 = os.clock()
	while os.clock() - t0 < 2 do
		i = i % #names + 1
		reelText.Text = names[i].Name; reelText.TextColor3 = names[i].Color
		task.wait(delay)
		delay *= 1.12
	end
	local m = Util.Mutation(result)
	reelText.Text = "✨ " .. m.Name:upper() .. "  x" .. m.Multiplier .. " ✨"
	reelText.TextColor3 = m.Color
	local s = reel:FindFirstChildOfClass("UIScale") or UI.new("UIScale", { Parent = reel })
	s.Scale = 1.3
	TweenService:Create(s, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

spinBtn.Activated:Connect(function()
	if spinning or not selectedEntry() then return end
	spinning = true
	machineFx(true)
	local res = Net.Func("SpinMutation"):InvokeServer(selected)
	if not res or not res.ok then
		machineFx(false); spinning = false
		UI.Toast(res and res.msg or "Spin failed", C.Red)
		return
	end
	playReel(res.result)
	machineFx(false)
	if res.guaranteed then UI.Toast("Pity triggered! 🌈", C.Gold) end
	if res.needsChoice then
		local old, new = Util.Mutation(res.old), Util.Mutation(res.result)
		keepBtn.Text = "Keep " .. old.Name .. " x" .. old.Multiplier
		takeBtn.Text = "Take " .. new.Name .. " x" .. new.Multiplier
		spinBtn.Visible = false; keepBtn.Visible = true; takeBtn.Visible = true
	else
		spinning = false
		refreshMachine()
	end
end)
local function choose(takeNew)
	Net.Func("ChooseMutation"):InvokeServer(takeNew)
	keepBtn.Visible = false; takeBtn.Visible = false; spinBtn.Visible = true
	spinning = false
	refreshMachine()
end
keepBtn.Activated:Connect(function() choose(false) end)
takeBtn.Activated:Connect(function() choose(true) end)

-- machine rings spin locally (faster while a spin is running)
local ringT = 0
RunService.RenderStepped:Connect(function(dt)
	for _, ring in ipairs(CS:GetTagged("MachineRing")) do
		local base = ring:GetAttribute("BaseCF")
		if base then
			ring:SetAttribute("Angle", (ring:GetAttribute("Angle") or 0) + dt * (ring:GetAttribute("Fast") and 12 or 1.2))
			ring.CFrame = CFrame.new(base.Position) * CFrame.Angles(0, ring:GetAttribute("Angle"), 0) * base.Rotation
		end
	end
	ringT += dt
end)

---------------------------------------------------------------- opening panels from the world + shortcuts
ProximityPromptService.PromptTriggered:Connect(function(prompt)
	local holder = prompt.Parent
	if CS:HasTag(holder, "ShopStand") then UI.Open("Shop")
	elseif CS:HasTag(holder, "MutationMachine") then UI.Open("Machine") end
end)
CAS:BindAction("OpenInventory", function(_, state)
	if state == Enum.UserInputState.Begin then UI.Open("Inventory") end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.I, Enum.KeyCode.ButtonY)
CAS:BindAction("OpenShop", function(_, state)
	if state == Enum.UserInputState.Begin then UI.Open("Shop") end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.P, Enum.KeyCode.ButtonX)
CAS:BindAction("ClosePanels", function(_, state)
	if state == Enum.UserInputState.Begin then UI.Close() end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.ButtonB)

UI.StateChanged.Event:Connect(function() refreshCarry() end)
refreshStats(UI.State)
refreshShop()
