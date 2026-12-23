-- Plots: hands each player a base, and keeps its floors and brainrots in sync with their data.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Config)
local Util = require(RS.Util)
local Visuals = require(RS.BrainrotVisuals)
local Data = require(script.Parent.Data)

local Plots = {}
local owned = {} -- [player] = plot model
local plotsFolder = workspace:WaitForChild("Plots")
-- spots are 6.4 studs apart and decks 14 apart: a brainrot on a plot is shrunk until it (and its label) fits
local MAX_HEIGHT, MAX_WIDTH = 9, 6.4

local function sortedPlots()
	local list = plotsFolder:GetChildren()
	table.sort(list, function(a, b) return tonumber(a.Name:match("%d+")) < tonumber(b.Name:match("%d+")) end)
	return list
end

-- the sign on the arch: a title, and under it the base's income per second (no line when nobody owns the base)
local function setSign(plot, title, income)
	local label, line = plot.Sign:FindFirstChild("Label", true), plot.Sign:FindFirstChild("Income", true)
	if label then label.Text = title end
	if line then line.Text = income and (Util.Money(income) .. "/s") or "" end
end

-- show floors up to `floors`, hide the rest (and their spots), and point the upgrade sign at the next floor
local function applyFloors(plot, floors)
	for f = 2, Config.Floors.Max do
		local folder = plot.Floors:FindFirstChild("Floor" .. f)
		for _, p in ipairs(folder and folder:GetDescendants() or {}) do
			if not p:IsA("BasePart") then continue end
			if f <= floors and floors < (p:GetAttribute("HideFrom") or math.huge) then
				p.Transparency = p:GetAttribute("ShownTransparency") or 0
				p.CanQuery = true; p.CanCollide = true
			else
				p.Transparency = 1
				p.CanCollide = false; p.CanQuery = false -- CanQuery can only go off once CanCollide is off
			end
		end
	end
	for _, pad in ipairs(plot.Slots:GetChildren()) do
		pad.Transparency = (pad:GetAttribute("Floor") or 1) <= floors and (pad:GetAttribute("ShownTransparency") or 0.35) or 1
	end
	local price = Util.FloorPrice(floors + 1)
	-- the stall's board: the next floor over its price in gold; the prompt gets the same on one plain line
	plot.UpgradeSign:FindFirstChild("Label", true).Text = price and ('FLOOR %d\n<font color="#FFD23F">%s</font>'):format(floors + 1, Util.Money(price)) or "MAX FLOORS"
	local prompt = plot.UpgradeSign:FindFirstChildOfClass("ProximityPrompt")
	prompt.ObjectText = price and ("FLOOR %d · %s"):format(floors + 1, Util.Money(price)) or "MAX FLOORS"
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
			setSign(plot, player.DisplayName .. "'s Base", 0)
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

-- Make the plot match the player's data. Cheap to call after any change.
function Plots.Refresh(player)
	local plot, data = owned[player], Data.Get(player)
	if not (plot and data) then return end

	applyFloors(plot, data.Floors)

	local keep, total = {}, 0
	for i, entry in ipairs(data.Brainrots) do
		keep[entry.Id] = true
		total += Util.Income(entry)
		local m = plot.Brainrots:FindFirstChild(entry.Id)
		if m and m:GetAttribute("Mutation") ~= (entry.Mutation or "") then m:Destroy(); m = nil end
		if not m then
			m = Visuals.Create(entry.Name, entry.Mutation)
			if not m then continue end
			m.Name = entry.Id
			local _, size = m:GetBoundingBox()
			local fit = math.min(1, MAX_HEIGHT / size.Y, MAX_WIDTH / math.max(size.X, size.Z))
			if fit < 1 then m:ScaleTo(m:GetScale() * fit) end
			label(m, entry)
			slotRing(m)
			m.Parent = plot.Brainrots
		end
		if m:GetAttribute("Slot") ~= i then
			local pad = plot.Slots:FindFirstChild(tostring(i))
			if pad then
				-- stand on the pad facing the middle path: a brainrot's front is its +Z, so the left row turns +90°
				local yaw = pad.Position.X < plot.PrimaryPart.Position.X and math.pi / 2 or -math.pi / 2
				m:PivotTo(CFrame.new(pad.Position.X, pad.Position.Y + pad.Size.X / 2 + 0.05, pad.Position.Z) * CFrame.Angles(0, yaw, 0))
				m.SlotRing.Size = Vector3.new(0.12, pad.Size.Y + 0.8, pad.Size.Z + 0.8)
				m.SlotRing.CFrame = pad.CFrame * CFrame.new(-0.05, 0, 0) -- inside the pad, so only a glowing rim shows
			end
			m:SetAttribute("Slot", i)
		end
		m:SetAttribute("Income", Util.Income(entry)) -- Coins.client.lua pops it
	end
	for _, m in ipairs(plot.Brainrots:GetChildren()) do
		if not keep[m.Name] then m:Destroy() end
	end
	setSign(plot, player.DisplayName .. "'s Base", total)
end

return Plots
