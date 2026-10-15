-- Self-test for the odds, luck, pity and map math. Run in edit mode; returns PASS or the first failure.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
RS.Config:Clone().Parent = tmp
RS.Util:Clone().Parent = tmp
local Config = require(tmp.Config)
local Util = require(tmp.Util)
tmp:Destroy()
local rng = Random.new(1)
local out = {}

local function share(odds, luck, n)
	local c = {}
	for _ = 1, n do local r = Util.PickRarity(odds, luck, rng); c[r] = (c[r] or 0) + 1 end
	for k, v in pairs(c) do c[k] = v / n * 100 end
	return c
end

local base = share(Config.Worlds[1].Odds, 0, 100000)
for r, pct in pairs(Config.Worlds[1].Odds) do
	assert(math.abs(base[r] - pct) < 1, ("world1 %s: got %.2f want %d"):format(r, base[r], pct))
end
local lucky = share(Config.Worlds[1].Odds, 0.25, 100000)
assert(lucky.Rare > base.Rare + 1 and lucky.Common < base.Common, "luck should shift odds toward Rare")
table.insert(out, ("world1 Rare %.2f%% -> %.2f%% with +25%% luck"):format(base.Rare, lucky.Rare))

local secret = share(Config.Worlds[5].Odds, 0, 200000)
assert(math.abs(secret.Secret - 3) < 0.3, "world5 secret " .. secret.Secret)

local mut = {}
for _ = 1, 100000 do local m = Util.RollMutation(1, rng); mut[m] = (mut[m] or 0) + 1 end
for _, m in ipairs(Config.Mutations) do
	assert(math.abs(mut[m.Name] / 1000 - m.Chance) < 0.7, m.Name .. " " .. mut[m.Name] / 1000)
end
for _ = 1, 10000 do
	assert(Util.MutationTier(Util.RollMutation(Config.Pity.MinTier, rng)) >= Config.Pity.MinTier, "pity roll below Rainbow")
end

-- pity rule exactly as the server applies it: never more than Threshold misses in a row
local pity, streak, worst = 0, 0, 0
for _ = 1, 200000 do
	local m = Util.RollMutation(pity >= Config.Pity.Threshold and Config.Pity.MinTier or 1, rng)
	if Util.MutationTier(m) >= Config.Pity.MinTier then pity, streak = 0, 0 else pity += 1; streak += 1 end
	worst = math.max(worst, streak)
end
assert(worst == Config.Pity.Threshold, "worst miss streak " .. worst)

assert(Util.TrackY(Config.Map.FootZ) == 0 and math.abs(Util.TrackY(Util.TopZ) - Util.TopY) < 1e-6, "track ends")
for k = 1, #Config.Worlds do
	assert(Util.WorldAt(Vector3.new(-25, k * Config.Map.WorldHeight + 3, Util.PlateauCenterZ(k))) == k, "WorldAt plateau " .. k)
end
assert(Util.WorldAt(Vector3.new(0, 3, 85)) == 0, "WorldAt hub")
assert(Util.SlotPrice(Config.Slots.Start) == Config.Slots.BasePrice, "slot price")
assert(Util.Income({ Name = "Imperatore Lasagnone", Mutation = "Celestial" }) == 2500 * 12, "income")
assert(Util.Format(1234567) == "1.23M" and Util.Format(999) == "999", "format " .. Util.Format(1234567))
assert(#RS.Brainrots:GetChildren() == #Config.Brainrots, "brainrot models missing")

table.insert(out, "PASS")
return table.concat(out, "\n")
