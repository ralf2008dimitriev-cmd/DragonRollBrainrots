-- Economy: income every second, treadmill speed gain, and the shop (treadmills, plot floors, selling).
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

-- Speed/s from the treadmill this player is standing on (only their own treadmills count)
local function treadmillRate(player)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return 0 end
	rayParams.FilterDescendantsInstances = CS:GetTagged("Treadmill")
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -8, 0), rayParams)
	if hit and hit.Instance:GetAttribute("Owner") == player.UserId then
		return hit.Instance:GetAttribute("SpeedPerSecond") or 0
	end
	return 0
end

local function tick(dt)
	for _, player in ipairs(Players:GetPlayers()) do
		local data = Data.Get(player)
		if data then
			data.Money += Util.TotalIncome(data.Brainrots) * dt
			local rate = treadmillRate(player)
			if rate > 0 then
				data.Speed += rate * dt
				player:SetAttribute("OnTreadmill", rate)
			elseif player:GetAttribute("OnTreadmill") then
				player:SetAttribute("OnTreadmill", nil)
			end
			Data.Sync(player)
		end
	end
end

local function buyTreadmill(player, name)
	local data = Data.Get(player)
	local def = type(name) == "string" and treadmillDef[name]
	if not (data and def) then return false, "Unknown treadmill" end
	if data.Treadmills[name] then return false, "You already own this" end
	if data.Money < def.Price then return false, "Not enough money" end
	data.Money -= def.Price
	data.Treadmills[name] = true
	Plots.Refresh(player)
	Data.Sync(player)
	return true, def.Name .. " placed on your base!"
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

local function sell(player, id)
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
	Net.Func("BuyTreadmill").OnServerInvoke = buyTreadmill
	Net.Func("BuyFloor").OnServerInvoke = Economy.BuyFloor
	local function bindSign(sign)
		local prompt = sign:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Triggered:Connect(function(player) Economy.UpgradeFromSign(player, sign:FindFirstAncestorWhichIsA("Model")) end)
		end
	end
	for _, s in ipairs(CS:GetTagged("PlotUpgrade")) do bindSign(s) end
	CS:GetInstanceAddedSignal("PlotUpgrade"):Connect(bindSign)
	Net.Func("Sell").OnServerInvoke = sell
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
