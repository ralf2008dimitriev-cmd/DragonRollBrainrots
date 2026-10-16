-- Data: load/save player profiles with DataStoreService, leaderstats, and state sync to the client.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Config)
local Util = require(RS.Util)
local Net = require(RS.Net)

local stateEvent = Net.Event("State")

local Data = {}
Data.Profiles = {} -- [player] = data table
Data.Loaded = Instance.new("BindableEvent") -- fires (player, data) once a profile is ready

local storeOk, store = pcall(function() return DataStoreService:GetDataStore(Config.DataStoreName) end)
if not storeOk then
	warn("[Data] DataStore unavailable (" .. tostring(store) .. "). In Studio: Game Settings > Security > Enable Studio Access to API Services. Progress will NOT save.")
	store = nil
end

local function default()
	return {
		Money = Config.StartMoney,
		Speed = Config.Movement.StartSpeed,
		Brainrots = {},      -- { {Id = "b1", Name = "...", Mutation = "Gold" | nil} }
		Treadmills = {},     -- { ["Wooden Treadmill"] = true }
		Slots = Config.Slots.Start, -- always Floors * Config.Floors.SlotsPerFloor
		Floors = 1,
		Pity = 0,
		NextId = 1,
	}
end

-- fill in any fields added to default() after the profile was first saved
local function reconcile(data)
	-- saves from before floors bought slots one by one: round up to the floors that hold them
	if data.Floors == nil then data.Floors = Util.FloorsForSlots(data.Slots) end
	for k, v in pairs(default()) do
		if data[k] == nil then data[k] = v end
	end
	-- brainrots saved under their old dragon-era names get the new name (same rarity and mutation)
	for _, entry in ipairs(data.Brainrots) do
		entry.Name = Config.RenamedBrainrots[entry.Name] or entry.Name
	end
	data.Slots = data.Floors * Config.Floors.SlotsPerFloor
	return data
end
Data.Reconcile = reconcile

local function withRetries(fn)
	local ok, result
	for attempt = 1, 3 do
		ok, result = pcall(fn)
		if ok then return true, result end
		if tostring(result):find("StudioAccessToApisNotAllowed") or tostring(result):find("Studio access to APIs") then break end
		task.wait(attempt)
	end
	return false, result
end

local function key(player) return "player_" .. player.UserId end

local function makeLeaderstats(player, data)
	local ls = Instance.new("Folder"); ls.Name = "leaderstats"
	local money = Instance.new("NumberValue"); money.Name = "Money"; money.Value = data.Money; money.Parent = ls
	local speed = Instance.new("NumberValue"); speed.Name = "Speed"; speed.Value = math.floor(data.Speed); speed.Parent = ls
	ls.Parent = player
end

-- Push the latest state to leaderstats, the walk speed attribute and the client HUD.
function Data.Sync(player)
	local data = Data.Profiles[player]
	if not data then return end
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		ls.Money.Value = math.floor(data.Money)
		ls.Speed.Value = math.floor(data.Speed)
	end
	player:SetAttribute("Speed", math.floor(data.Speed))
	player:SetAttribute("WalkSpeed", Util.WalkSpeed(data.Speed))
	stateEvent:FireClient(player, {
		Money = data.Money,
		Speed = data.Speed,
		Brainrots = data.Brainrots,
		Treadmills = data.Treadmills,
		Slots = data.Slots,
		Floors = data.Floors,
		Pity = data.Pity,
		Income = Util.TotalIncome(data.Brainrots),
	})
end

function Data.Get(player) return Data.Profiles[player] end

function Data.Load(player)
	local data
	if store then
		local ok, result = withRetries(function() return store:GetAsync(key(player)) end)
		if not ok and RunService:IsStudio() then
			warn("[Data] DataStore load failed in Studio (" .. tostring(result) .. "). Enable Studio Access to API Services to test saving. Playing without saving.")
			store = nil
		elseif not ok then
			-- never hand out a blank profile on a failed load: it would overwrite real progress on save
			player:Kick("Couldn't load your save. Please rejoin in a minute.")
			return
		else
			data = result
		end
	end
	if not player.Parent then return end
	data = reconcile(data or default())
	Data.Profiles[player] = data
	makeLeaderstats(player, data)
	Data.Sync(player)
	Data.Loaded:Fire(player, data)
end

function Data.Save(player)
	local data = Data.Profiles[player]
	if not (store and data) then return end
	local ok, err = withRetries(function()
		store:UpdateAsync(key(player), function() return data end)
	end)
	if not ok then warn("[Data] save failed for", player.Name, err) end
end

function Data.Release(player)
	Data.Save(player)
	Data.Profiles[player] = nil
end

function Data.NewId(data)
	local id = "b" .. data.NextId
	data.NextId += 1
	return id
end

function Data.FindBrainrot(data, id)
	for i, e in ipairs(data.Brainrots) do
		if e.Id == id then return e, i end
	end
end

function Data.Start()
	Players.PlayerAdded:Connect(Data.Load)
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(Data.Load, p) end
	Players.PlayerRemoving:Connect(Data.Release)
	task.spawn(function()
		while true do
			task.wait(Config.AutosaveInterval)
			for player in pairs(Data.Profiles) do task.spawn(Data.Save, player) end
		end
	end)
	game:BindToClose(function()
		if RunService:IsStudio() and not store then return end
		local pending = 0
		for player in pairs(Data.Profiles) do
			pending += 1
			task.spawn(function() Data.Save(player); pending -= 1 end)
		end
		local t = os.clock()
		while pending > 0 and os.clock() - t < 25 do task.wait() end
	end)
end

return Data
