-- Economy: income every second, Speed training in the Running Arena, and the shop (treadmills, plot floors, selling).
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Config)
local Util = require(RS.Util)
local Net = require(RS.Net)
local Data = require(script.Parent.Data)
local Plots = require(script.Parent.Plots)

local Economy = {}
local toast = Net.Event("Toast")

local treadmillDef = {}
for _, t in ipairs(Config.Treadmills) do treadmillDef[t.Name] = t end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
local BELT_REACH = 14 -- from the root down to the belt, even at the top of a jump (3 standing + JumpHeight 7.2)
local streak = {} -- [player] = seconds of non-stop running on a treadmill they own
local nagged = {} -- [player] = os.clock() of the last "buy it first" toast

-- the arena treadmill this player is running on: its Speed/s if they own that tier, else 0 (plus the tier name)
local function treadmillRate(player, data)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return 0 end
	rayParams.FilterDescendantsInstances = CS:GetTagged("Treadmill")
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -BELT_REACH, 0), rayParams)
	local tier = hit and hit.Instance:GetAttribute("Tier")
	local def = tier and treadmillDef[tier]
	if not def then return 0 end
	return data.Treadmills[tier] and def.SpeedPerSecond or 0, tier
end

local function train(player, data, dt)
	local rate, tier = treadmillRate(player, data)
	if rate > 0 then
		streak[player] = (streak[player] or 0) + dt
		local mult = 1 + math.min(1, streak[player] / Config.TrainStreakSeconds)
		data.Speed += rate * mult * dt
		player:SetAttribute("OnTreadmill", rate)
		player:SetAttribute("TrainMult", math.floor(mult * 10) / 10)
		return
	end
	streak[player] = nil
	if player:GetAttribute("OnTreadmill") then
		player:SetAttribute("OnTreadmill", nil)
		player:SetAttribute("TrainMult", nil)
	end
	if tier and os.clock() - (nagged[player] or 0) > 4 then
		nagged[player] = os.clock()
		toast:FireClient(player, "Buy the " .. tier .. " at its shop to train on it!", Color3.fromRGB(255, 200, 80))
	end
end

local function tick(dt)
	for _, player in ipairs(Players:GetPlayers()) do
		local data = Data.Get(player)
		if data then
			data.Money += Util.TotalIncome(data.Brainrots) * dt
			train(player, data, dt)
			Data.Sync(player)
		end
	end
end

function Economy.BuyTreadmill(player, name)
	local data = Data.Get(player)
	local def = type(name) == "string" and treadmillDef[name]
	if not (data and def) then return false, "Unknown treadmill" end
	if data.Treadmills[name] then return false, "You already own this — hop on and run!" end
	if data.Money < def.Price then return false, "Not enough money" end
	data.Money -= def.Price
	data.Treadmills[name] = true
	Data.Sync(player)
	return true, def.Name .. " unlocked! Run on it in the Running Arena 🏃"
end

function Economy.BuyFloor(player)
	local data = Data.Get(player)
	if not data then return false, "Loading" end
	if data.Floors >= Config.Floors.Max then return false, "Max floors reached" end
	local floor = data.Floors + 1
	local price = Util.FloorPrice(floor)
	if data.Money < price then return false, "Not enough money" end
	data.Money -= price
	data.Floors = floor
	data.Slots = floor * Config.Floors.SlotsPerFloor
	Plots.Refresh(player)
	Data.Sync(player)
	return true, "Floor " .. floor .. " built!"
end

-- a plot's upgrade sign builds a floor for that plot's owner only
function Economy.UpgradeFromSign(player, plot)
	if not plot or plot:GetAttribute("Owner") ~= player.UserId then
		return toast:FireClient(player, "This isn't your base", Color3.fromRGB(255, 90, 90))
	end
	local ok, msg = Economy.BuyFloor(player)
	toast:FireClient(player, msg, ok and Color3.fromRGB(110, 255, 110) or Color3.fromRGB(255, 90, 90))
end

function Economy.SellValue(entry)
	return Util.Income(entry) * Config.SellValueSeconds
end

function Economy.Sell(player, id)
	local data = Data.Get(player)
	if not data or type(id) ~= "string" then return false, "Invalid" end
	if player:GetAttribute("MachineBusy") == id then return false, "That brainrot is in the mutation machine" end
	local entry, index = Data.FindBrainrot(data, id)
	if not entry then return false, "Not found" end
	local value = Economy.SellValue(entry)
	table.remove(data.Brainrots, index)
	data.Money += value
	Plots.Refresh(player)
	Data.Sync(player)
	return true, "Sold " .. entry.Name .. " for " .. Util.Money(value)
end

function Economy.Start()
	Net.Func("BuyTreadmill").OnServerInvoke = Economy.BuyTreadmill
	-- arena belts push toward +Z (back to the kiosks), so you have to keep running to stay on
	for _, belt in ipairs(CS:GetTagged("Treadmill")) do belt.AssemblyLinearVelocity = Vector3.new(0, 0, Config.TreadmillBeltSpeed) end
	local function bindKiosk(counter)
		local prompt = counter:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Triggered:Connect(function(player)
				local ok, msg = Economy.BuyTreadmill(player, counter:GetAttribute("Tier"))
				toast:FireClient(player, msg, ok and Color3.fromRGB(110, 255, 110) or Color3.fromRGB(255, 90, 90))
			end)
		end
	end
	for _, k in ipairs(CS:GetTagged("TreadmillShop")) do bindKiosk(k) end
	CS:GetInstanceAddedSignal("TreadmillShop"):Connect(bindKiosk)
	Players.PlayerRemoving:Connect(function(p) streak[p] = nil; nagged[p] = nil end)
	Net.Func("BuyFloor").OnServerInvoke = Economy.BuyFloor
	local function bindSign(sign)
		local prompt = sign:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Triggered:Connect(function(player) Economy.UpgradeFromSign(player, sign:FindFirstAncestorWhichIsA("Model")) end)
		end
	end
	for _, s in ipairs(CS:GetTagged("PlotUpgrade")) do bindSign(s) end
	CS:GetInstanceAddedSignal("PlotUpgrade"):Connect(bindSign)
	Net.Func("Sell").OnServerInvoke = Economy.Sell
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(Config.IncomeTick)
			local now = os.clock()
			tick(now - last)
			last = now
		end
	end)
end

Economy.Toast = function(player, text, color) toast:FireClient(player, text, color) end

return Economy
