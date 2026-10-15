-- Plots: hands each player a base, and keeps the brainrots and treadmills on it in sync with their data.
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Config)
local Util = require(RS.Util)
local Visuals = require(RS.BrainrotVisuals)
local Data = require(script.Parent.Data)

local Plots = {}
local owned = {} -- [player] = plot model
local plotsFolder = workspace:WaitForChild("Plots")

local function sortedPlots()
	local list = plotsFolder:GetChildren()
	table.sort(list, function(a, b) return tonumber(a.Name:match("%d+")) < tonumber(b.Name:match("%d+")) end)
	return list
end

local function setSign(plot, text)
	local label = plot.Sign:FindFirstChild("Label", true)
	if label then label.Text = text end
end

function Plots.Get(player) return owned[player] end

function Plots.Assign(player)
	for _, plot in ipairs(sortedPlots()) do
		if not plot:GetAttribute("Owner") then
			plot:SetAttribute("Owner", player.UserId)
			owned[player] = plot
			player:SetAttribute("Plot", plot.Name)
			player.RespawnLocation = plot.Spawn
			setSign(plot, player.DisplayName .. "'s Base")
			return plot
		end
	end
	warn("[Plots] no free plot for", player.Name, "- set Max Players to", #plotsFolder:GetChildren())
end

function Plots.Release(player)
	local plot = owned[player]
	if not plot then return end
	owned[player] = nil
	plot.Brainrots:ClearAllChildren()
	plot.Treadmills:ClearAllChildren()
	plot:SetAttribute("Owner", nil)
	setSign(plot, "Empty Base")
end

local rainbow = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)), ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 200, 40)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(80, 255, 80)), ColorSequenceKeypoint.new(0.6, Color3.fromRGB(60, 200, 255)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(150, 80, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 60, 200)),
})
Plots.RainbowSequence = rainbow

local function label(model, entry)
	local def = Util.Brainrot(entry.Name)
	local mut = Util.Mutation(entry.Mutation)
	local g = Instance.new("BillboardGui")
	g.Name = "Label"; g.Size = UDim2.fromOffset(200, mut and 66 or 46); g.StudsOffsetWorldSpace = Vector3.new(0, 1.5, 0)
	g.MaxDistance = 90; g.LightInfluence = 0
	local anchor = model.PrimaryPart:FindFirstChild("LabelAnchor")
	g.Adornee = anchor or model.PrimaryPart
	local list = Instance.new("UIListLayout"); list.HorizontalAlignment = Enum.HorizontalAlignment.Center; list.Parent = g
	local function line(order, text, color, h)
		local t = Instance.new("TextLabel")
		t.LayoutOrder = order; t.Size = UDim2.new(1, 0, 0, h); t.BackgroundTransparency = 1; t.Font = Enum.Font.FredokaOne
		t.TextScaled = true; t.Text = text; t.TextColor3 = color
		local s = Instance.new("UIStroke"); s.Thickness = 2; s.Parent = t
		t.Parent = g
		return t
	end
	local name = line(1, entry.Name, Visuals.RarityColor(def.Rarity), 20)
	if Config.Rarities[def.Rarity].Rainbow then
		name.TextColor3 = Color3.new(1, 1, 1)
		local grad = Instance.new("UIGradient"); grad.Color = rainbow; grad.Parent = name
	end
	if mut then line(2, mut.Name .. " x" .. mut.Multiplier, mut.Color, 18) end
	line(3, Util.Money(Util.Income(entry)) .. "/s", Color3.fromRGB(110, 255, 110), 22)
	g.Parent = model
end

local function buildTreadmill(def, spot, owner)
	local m = Instance.new("Model"); m.Name = def.Name
	local function p(name, size, cf, color, material)
		local x = Instance.new("Part")
		x.Name = name; x.Anchored = true; x.Size = size; x.CFrame = cf; x.Color = color
		x.Material = material or Enum.Material.SmoothPlastic
		x.TopSurface = Enum.SurfaceType.Smooth; x.BottomSurface = Enum.SurfaceType.Smooth
		x.Parent = m
		return x
	end
	local base = spot.CFrame * CFrame.new(0, 0.4, 0)
	p("Frame", Vector3.new(8, 0.8, 14), base, def.Color, Enum.Material.Metal)
	local belt = p("Belt", Vector3.new(6, 0.3, 12), base * CFrame.new(0, 0.5, 0), Color3.fromRGB(35, 35, 40), Enum.Material.Rubber)
	-- conveyor: pushes you toward +Z, so you have to keep running toward the console
	belt.AssemblyLinearVelocity = Vector3.new(0, 0, Config.TreadmillBeltSpeed)
	belt:SetAttribute("Owner", owner.UserId)
	belt:SetAttribute("SpeedPerSecond", def.SpeedPerSecond)
	CS:AddTag(belt, "Treadmill")
	for _, x in ipairs({ -3.6, 3.6 }) do
		p("Rail", Vector3.new(0.4, 4, 0.4), base * CFrame.new(x, 2.4, -5.5), def.Color, Enum.Material.Metal)
	end
	local console = p("Console", Vector3.new(7.6, 1.6, 0.6), base * CFrame.new(0, 4.4, -5.5) * CFrame.Angles(math.rad(-20), 0, 0), Color3.fromRGB(30, 30, 35), Enum.Material.Metal)
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Back; g.LightInfluence = 0
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 30; g.Parent = console
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.TextScaled = true
	t.Font = Enum.Font.FredokaOne; t.TextColor3 = Color3.fromRGB(120, 255, 140)
	t.Text = def.Name:gsub(" Treadmill", "") .. "  +" .. def.SpeedPerSecond .. " Speed/s"; t.Parent = g
	m.PrimaryPart = belt
	return m
end

-- Make the plot match the player's data. Cheap to call after any change.
function Plots.Refresh(player)
	local plot, data = owned[player], Data.Get(player)
	if not (plot and data) then return end

	for _, pad in ipairs(plot.Slots:GetChildren()) do
		local i = tonumber(pad.Name)
		pad.Transparency = i <= data.Slots and 0.35 or 0.85
		pad.Color = i <= data.Slots and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 120, 120)
	end

	local keep = {}
	for i, entry in ipairs(data.Brainrots) do
		keep[entry.Id] = true
		local m = plot.Brainrots:FindFirstChild(entry.Id)
		if m and m:GetAttribute("Mutation") ~= (entry.Mutation or "") then m:Destroy(); m = nil end
		if not m then
			m = Visuals.Create(entry.Name, entry.Mutation)
			if not m then continue end
			m.Name = entry.Id
			label(m, entry)
			m.Parent = plot.Brainrots
		end
		if m:GetAttribute("Slot") ~= i then
			local pad = plot.Slots:FindFirstChild(tostring(i))
			if pad then
				m:PivotTo(CFrame.new(pad.Position.X, pad.Position.Y + 0.2, pad.Position.Z) * CFrame.Angles(0, math.pi, 0))
			end
			m:SetAttribute("Slot", i)
		end
	end
	for _, m in ipairs(plot.Brainrots:GetChildren()) do
		if not keep[m.Name] then m:Destroy() end
	end

	for j, def in ipairs(Config.Treadmills) do
		local has = plot.Treadmills:FindFirstChild(def.Name)
		if data.Treadmills[def.Name] and not has then
			buildTreadmill(def, plot.TreadmillSpots[tostring(j)], player).Parent = plot.Treadmills
		end
	end
end

return Plots
