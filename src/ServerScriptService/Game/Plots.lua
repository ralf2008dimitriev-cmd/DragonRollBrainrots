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

-- show floors up to `floors`, hide the rest (and their spots), and point the upgrade sign at the next floor
local function applyFloors(plot, floors)
	for f = 2, Config.Floors.Max do
		local folder = plot.Floors:FindFirstChild("Floor" .. f)
		for _, p in ipairs(folder and folder:GetDescendants() or {}) do
			if not p:IsA("BasePart") then continue end
			if f <= floors then
				p.Transparency = p:GetAttribute("ShownTransparency") or 0
				p.CanQuery = true; p.CanCollide = true
			else
				p.Transparency = 1
				p.CanCollide = false; p.CanQuery = false -- CanQuery can only go off once CanCollide is off
			end
		end
	end
	for _, pad in ipairs(plot.Slots:GetChildren()) do
		pad.Transparency = (pad:GetAttribute("Floor") or 1) <= floors and 0.35 or 1
	end
	local price = Util.FloorPrice(floors + 1)
	local text = price and ("FLOOR %d · %s"):format(floors + 1, Util.Money(price)) or "MAX FLOORS"
	plot.UpgradeSign:FindFirstChild("Label", true).Text = text
	local prompt = plot.UpgradeSign:FindFirstChildOfClass("ProximityPrompt")
	prompt.ObjectText = text
	prompt.Enabled = price ~= nil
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
	applyFloors(plot, 1)
end

local function label(model, entry)
	local mut = Util.Mutation(entry.Mutation)
	local extra = {}
	if mut then table.insert(extra, { mut.Name .. " x" .. mut.Multiplier, mut.Color }) end
	table.insert(extra, { Util.Money(Util.Income(entry)) .. "/s", Color3.fromRGB(110, 255, 110) })
	Visuals.Billboard(model, entry.Name, extra)
end

-- glowing ring in the rarity colour under the slot pad; anchored on its own, so it stays put while the brainrot bobs
local function slotRing(model)
	local ring = Instance.new("Part")
	ring.Name = "SlotRing"; ring.Shape = Enum.PartType.Cylinder; ring.Anchored = true
	ring.CanCollide = false; ring.CanTouch = false; ring.CanQuery = false; ring.CastShadow = false
	ring.Size = Vector3.new(0.12, 9.8, 9.8); ring.Material = Enum.Material.Neon
	ring.Color = Visuals.RarityColor(model:GetAttribute("Rarity"))
	ring.Parent = model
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
	p("Frame", Vector3.new(8, 0.8, 14), base, def.Color)
	local belt = p("Belt", Vector3.new(6, 0.3, 12), base * CFrame.new(0, 0.5, 0), Color3.fromRGB(35, 35, 40))
	-- conveyor: pushes you toward +Z, so you have to keep running toward the console
	belt.AssemblyLinearVelocity = Vector3.new(0, 0, Config.TreadmillBeltSpeed)
	belt:SetAttribute("Owner", owner.UserId)
	belt:SetAttribute("SpeedPerSecond", def.SpeedPerSecond)
	CS:AddTag(belt, "Treadmill")
	for _, x in ipairs({ -3.6, 3.6 }) do
		p("Rail", Vector3.new(0.4, 4, 0.4), base * CFrame.new(x, 2.4, -5.5), def.Color)
	end
	local console = p("Console", Vector3.new(7.6, 1.6, 0.6), base * CFrame.new(0, 4.4, -5.5) * CFrame.Angles(math.rad(-20), 0, 0), Color3.fromRGB(30, 30, 35))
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

	applyFloors(plot, data.Floors)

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
			slotRing(m)
			m.Parent = plot.Brainrots
		end
		if m:GetAttribute("Slot") ~= i then
			local pad = plot.Slots:FindFirstChild(tostring(i))
			if pad then
				m:PivotTo(CFrame.new(pad.Position.X, pad.Position.Y + 0.2, pad.Position.Z) * CFrame.Angles(0, math.pi, 0))
				m.SlotRing.CFrame = pad.CFrame * CFrame.new(-0.05, 0, 0) -- inside the pad, so only a glowing rim shows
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
