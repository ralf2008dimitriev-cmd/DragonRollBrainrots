-- Util: shared math for odds, income, money formatting and map geometry.
local Config = require(script.Parent.Config)
local Util = {}

local byName = {}
for _, b in ipairs(Config.Brainrots) do byName[b.Name] = b end
local rarityRank = {}
for i, r in ipairs(Config.RarityOrder) do rarityRank[r] = i end
local mutationTier = {}
for i, m in ipairs(Config.Mutations) do mutationTier[m.Name] = i end

function Util.Brainrot(name) return byName[name] end
function Util.RarityRank(rarity) return rarityRank[rarity] end
function Util.MutationTier(name) return name and mutationTier[name] or 0 end
function Util.Mutation(name) return name and Config.Mutations[mutationTier[name]] end

-- $/s of one owned brainrot entry {Name, Mutation}
function Util.Income(entry)
	local def = byName[entry.Name]
	if not def then return 0 end
	local m = Util.Mutation(entry.Mutation)
	return Config.Rarities[def.Rarity].Income * (m and m.Multiplier or 1)
end

function Util.TotalIncome(brainrots)
	local total = 0
	for _, e in ipairs(brainrots) do total += Util.Income(e) end
	return total
end

-- price of building floor n (nil for floor 1 or past the top)
function Util.FloorPrice(floor) return Config.Floors.Price[floor] end

-- floors a save needs to hold its slots (old saves bought slots one by one)
function Util.FloorsForSlots(slots)
	return math.clamp(math.ceil((slots or Config.Floors.SlotsPerFloor) / Config.Floors.SlotsPerFloor), 1, Config.Floors.Max)
end

-- bonus hatch luck of an egg size; 0 for nil or an unknown size
function Util.EggLuck(size)
	local s = size and Config.EggSizes[size]
	return s and s.Luck or 0
end

-- rolling-ball diameter of an egg size; today's egg for nil or an unknown size
function Util.EggBallSize(size)
	local s = size and Config.EggSizes[size]
	return s and s.BallSize or Config.Egg.BallSize
end

function Util.WalkSpeed(speed)
	local mv = Config.Movement
	return math.min(mv.MaxWalkSpeed, mv.BaseWalkSpeed + speed * mv.WalkSpeedPerSpeed)
end

local suffixes = { "", "K", "M", "B", "T", "Qa", "Qi" }
function Util.Format(n)
	n = math.floor(n)
	local i = 1
	local v = n
	while math.abs(v) >= 1000 and i < #suffixes do v /= 1000; i += 1 end
	if i == 1 then return tostring(n) end
	return (v >= 100 and "%.0f%s" or v >= 10 and "%.1f%s" or "%.2f%s"):format(v, suffixes[i])
end
function Util.Money(n) return "$" .. Util.Format(n) end

-- Pick a rarity from a world's odds. luck (0.25 = +25%) multiplies each rarity's weight by
-- (1 + luck) ^ step, where step 0 = that egg's most common rarity, so odds shift toward rarer ones.
function Util.PickRarity(odds, luck, rng)
	local list = {}
	for rarity, pct in pairs(odds) do table.insert(list, { r = rarity, w = pct }) end
	table.sort(list, function(a, b) return rarityRank[a.r] < rarityRank[b.r] end)
	local total = 0
	for step, e in ipairs(list) do
		e.w *= (1 + (luck or 0)) ^ (step - 1)
		total += e.w
	end
	local roll = (rng and rng:NextNumber() or math.random()) * total
	for _, e in ipairs(list) do
		roll -= e.w
		if roll <= 0 then return e.r end
	end
	return list[#list].r
end

function Util.PickBrainrot(rarity, rng)
	local pool = {}
	for _, b in ipairs(Config.Brainrots) do
		if b.Rarity == rarity then table.insert(pool, b) end
	end
	return pool[rng and rng:NextInteger(1, #pool) or math.random(1, #pool)]
end

-- Roll a mutation. minTier > 1 restricts to that tier or better (pity), renormalising the odds.
function Util.RollMutation(minTier, rng)
	minTier = minTier or 1
	local total = 0
	for i, m in ipairs(Config.Mutations) do
		if i >= minTier then total += m.Chance end
	end
	local roll = (rng and rng:NextNumber() or math.random()) * total
	for i, m in ipairs(Config.Mutations) do
		if i >= minTier then
			roll -= m.Chance
			if roll <= 0 then return m.Name end
		end
	end
	return Config.Mutations[#Config.Mutations].Name
end

---------------------------------------------------------------- MAP GEOMETRY
local M = Config.Map
local NW = #Config.Worlds
Util.TopZ = M.FootZ - NW * M.ZoneLength
Util.TopY = NW * M.WorldHeight
Util.TrackAngle = math.atan2(Util.TopY, M.FootZ - Util.TopZ)

-- z of the middle of world k's stretch of path (k = 0 means the finish line)
function Util.ZoneCenterZ(k)
	if k == 0 then return M.FinishZ end
	return M.FootZ - (k - 0.5) * M.ZoneLength
end

-- height of the track floor surface at z
function Util.TrackY(z)
	return Util.TopY * math.clamp((M.FootZ - z) / (M.FootZ - Util.TopZ), 0, 1)
end

-- CFrame on the track floor surface: X across the track, Y = surface normal, Z = downhill
function Util.TrackFrame(x, z)
	return CFrame.new(x, Util.TrackY(z), z) * CFrame.Angles(Util.TrackAngle, 0, 0)
end

-- world k whose stretch of path you are on at pos, 0 = the base (hub, plots and treadmills) (used by the HUD and the level lighting)
function Util.WorldAt(pos)
	if pos.Z > M.FootZ then return 0 end
	return math.clamp(math.floor((M.FootZ - pos.Z) / M.ZoneLength) + 1, 1, NW)
end

-- Has a rolling egg at pos crossed the finish line? Anywhere across the canyon counts, right up to its cliffs (the
-- wall loop's lines; the rock always stands inside them), so an egg hugging a wall hatches too.
local CANYON_HALF = (M.WallLoop[4].X - M.WallLoop[7].X) / 2
function Util.AtFinish(pos)
	return pos.Z >= M.FinishZ and math.abs(pos.X - M.TrackX) < CANYON_HALF
end

-- How big the UI draws on a w x h screen (the space left inside Roblox's top bar and the notch). A PC keeps the
-- 1280x720 reference (0.55-1.25); a touch screen gets bigger buttons, up to 0.9, as long as the biggest panel
-- (820 x 500 plus margins) still fits.
function Util.UIScale(w, h, touch)
	local s = math.clamp(math.min(w / 1280, h / 720), 0.55, 1.25)
	if touch then s = math.max(s, math.min(w / 840, h / 520, 0.9)) end
	return s
end

-- The falls' animation (Falls.client.lua). A streak slides down its fall from Top over Length studs at Speed studs/s,
-- Phase studs into its run, and wraps back to the top.
function Util.StreakCFrame(top, length, speed, phase, t)
	return top * CFrame.new(0, -((phase + t * speed) % length), 0)
end
-- A pool ripple grows from minSize to maxSize across period seconds (phase seconds into its cycle) while it fades out:
-- returns its size and how far it has faded (0 = fresh, 1 = gone).
function Util.Ripple(minSize, maxSize, period, phase, t)
	local f = ((t + phase) % period) / period
	return minSize + (maxSize - minSize) * f, f
end

-- The map's own motion (Life.client.lua; build/map.luau tags what moves "Lively"): the offset from a thing's resting
-- pivot at time t. Sway tips it about its base and Swing rocks it about its pivot's X axis like a hanging sign (amp
-- radians); Bob lifts it up and down (amp studs) and Spin does too while turning once a period; Hover lifts an egg up
-- to amp and back with a little wobble; Drift slides it along X (amp studs); Turn turns it about its pivot's Z axis once
-- a period (windmill sails); Fall drops it amp studs once a period, fluttering, and starts over at the top.
function Util.Motion(kind, amp, period, phase, t)
	local a = (t + phase) / period * 2 * math.pi
	if kind == "Sway" then return CFrame.Angles(math.sin(a) * amp, 0, math.sin(a * 0.77 + 1.3) * amp * 0.7)
	elseif kind == "Swing" then return CFrame.Angles(math.sin(a) * amp, 0, 0)
	elseif kind == "Bob" then return CFrame.new(0, math.sin(a) * amp, 0)
	elseif kind == "Spin" then return CFrame.new(0, math.sin(a) * amp, 0) * CFrame.Angles(0, a, 0)
	elseif kind == "Hover" then return CFrame.new(0, (1 - math.cos(a)) / 2 * amp, 0) * CFrame.Angles(math.sin(a * 2) * 0.06, 0, math.sin(a * 2 + 1) * 0.06)
	elseif kind == "Drift" then return CFrame.new(math.sin(a) * amp, 0, 0)
	elseif kind == "Turn" then return CFrame.Angles(0, 0, a)
	elseif kind == "Fall" then return CFrame.new(math.sin(a * 3) * 1.5, -((t + phase) / period % 1) * amp, 0) * CFrame.Angles(a * 2, a * 1.3, 0)
	end
	return CFrame.identity
end
-- How bright a breathing glow is at time t (Life.client.lua): 0.2 to 1, a slow swell with a quicker flicker on it.
function Util.Glow(period, phase, t)
	local a = (t + phase) / period * 2 * math.pi
	return 0.6 + 0.3 * math.sin(a) + 0.1 * math.sin(a * 3.7 + 1)
end

-- How worn out you get walking up toward the first area you lack the Speed for: 0 = fresh, 1 = too tired to go on.
-- It builds over the last TIRED_FROM studs before that area's gate, is full from TIRED_FULL studs out to just past
-- it, and lets go 10 studs past (someone who flew over isn't stuck crawling). Also returns that area's index.
local TIRED_FROM, TIRED_FULL = 80, 15
function Util.Tiredness(pos, speed)
	if pos.Z > M.FootZ then return 0 end
	for k = 2, NW do
		if (Config.Worlds[k].MinSpeed or 0) > speed then
			local togo = pos.Z - (M.FootZ - (k - 1) * M.ZoneLength) -- studs left to its gate (uphill is -Z)
			if togo < -10 then return 0, k end
			return math.clamp((TIRED_FROM - togo) / (TIRED_FROM - TIRED_FULL), 0, 1), k
		end
	end
	return 0
end

return Util
