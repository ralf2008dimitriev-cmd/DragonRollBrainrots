-- Mutations: the mutation machine. Rolls on the server, pity counter, Keep Old / Take New choice.
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(RS.Config)
local Util = require(RS.Util)
local Net = require(RS.Net)
local Data = require(script.Parent.Data)
local Plots = require(script.Parent.Plots)

local Mutations = {}
local pending = {} -- [player] = { Id = ..., Mutation = ... } waiting for Keep Old / Take New
local rng = Random.new()

-- Pure roll so it can be self-tested: returns mutation name and the new pity count.
function Mutations.Roll(pity, r)
	local guaranteed = pity >= Config.Pity.Threshold
	local result = Util.RollMutation(guaranteed and Config.Pity.MinTier or 1, r or rng)
	local newPity = Util.MutationTier(result) >= Config.Pity.MinTier and 0 or pity + 1
	return result, newPity
end

local function apply(player, id, mutation)
	local data = Data.Get(player)
	local entry = data and Data.FindBrainrot(data, id)
	if not entry then return end
	entry.Mutation = mutation
	Plots.Refresh(player)
	Data.Sync(player)
end

function Mutations.Spin(player, id)
	local data = Data.Get(player)
	if not data or type(id) ~= "string" then return { ok = false, msg = "Invalid" } end
	if pending[player] then return { ok = false, msg = "Choose Keep Old or Take New first" } end
	local entry = Data.FindBrainrot(data, id)
	if not entry then return { ok = false, msg = "Brainrot not found" } end
	local cost = Config.Rarities[Util.Brainrot(entry.Name).Rarity].SpinCost
	if data.Money < cost then return { ok = false, msg = "Not enough money (" .. Util.Money(cost) .. ")" } end

	data.Money -= cost
	local wasGuaranteed = data.Pity >= Config.Pity.Threshold
	local result, newPity = Mutations.Roll(data.Pity)
	data.Pity = newPity
	local old = entry.Mutation
	local worse = old and Util.MutationTier(result) < Util.MutationTier(old)
	if worse then
		pending[player] = { Id = id, Mutation = result }
		player:SetAttribute("MachineBusy", id)
		Data.Sync(player)
	else
		apply(player, id, result)
	end
	return { ok = true, result = result, old = old, needsChoice = worse, pity = data.Pity, guaranteed = wasGuaranteed }
end

function Mutations.Choose(player, takeNew)
	local p = pending[player]
	if not p then return false end
	pending[player] = nil
	player:SetAttribute("MachineBusy", nil)
	if takeNew == true then apply(player, p.Id, p.Mutation) end
	return true
end

function Mutations.Start()
	Net.Func("SpinMutation").OnServerInvoke = Mutations.Spin
	Net.Func("ChooseMutation").OnServerInvoke = Mutations.Choose
	Players.PlayerRemoving:Connect(function(p) pending[p] = nil end) -- leaving = Keep Old
end

return Mutations
