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
	local z = Util.ZoneCenterZ(k)
	assert(Util.WorldAt(Vector3.new(0, Util.TrackY(z) + 3, z)) == k, "WorldAt zone " .. k)
	assert(math.abs(Util.TrackY(Config.Map.FootZ - k * Config.Map.ZoneLength) - k * Config.Map.WorldHeight) < 1e-6, "zone " .. k .. " ends one world higher")
end
assert(Util.WorldAt(Vector3.new(0, 3, 85)) == 0, "WorldAt hub")
-- plot floors: prices, and old slot counts round up to the floors that hold them
assert(Util.FloorPrice(2) == 500000 and Util.FloorPrice(3) == 30000000 and Util.FloorPrice(4) == nil, "floor price")
for slots, floors in pairs({ [10] = 1, [11] = 2, [13] = 2, [20] = 2, [21] = 3, [30] = 3 }) do
	assert(Util.FloorsForSlots(slots) == floors, ("FloorsForSlots(%d) = %s"):format(slots, tostring(Util.FloorsForSlots(slots))))
end
assert(Util.FloorsForSlots(nil) == 1, "FloorsForSlots(nil)")
assert(Config.Floors.Max * Config.Floors.SlotsPerFloor == Config.Slots.Max, "floors hold every slot")
assert(Util.Income({ Name = "Imperatore Lasagnone", Mutation = "Celestial" }) == 2500 * 12, "income")
assert(Util.Format(1234567) == "1.23M" and Util.Format(999) == "999", "format " .. Util.Format(1234567))
assert(#RS.Brainrots:GetChildren() == #Config.Brainrots, "brainrot models missing")

-- worlds only use natural obstacles; every theme carries soil/grass colours and a cheerful mood
assert(Config.ObstacleKinds, "Config.ObstacleKinds missing")
local kinds = {}
for _, k in ipairs(Config.ObstacleKinds) do kinds[k] = true end
for i, w in ipairs(Config.Worlds) do
	for _, kind in ipairs(w.Obstacles) do assert(kinds[kind], ("world %d obstacle %s not in ObstacleKinds"):format(i, kind)) end
end
for i, t in ipairs(Config.Themes) do
	assert(typeof(t.Soil) == "Color3" and typeof(t.Grass) == "Color3", "theme " .. i .. " soil/grass")
end
assert(Config.HubMood.Contrast <= 0.10 and Config.HubMood.Saturation >= 0.15, "hub mood") -- the one look everywhere

-- tiredness: walking up toward an area you lack the Speed for wears you out (0 = fresh, 1 = too tired to go on), from
-- 80 studs before its gate down to 15; enough Speed, the hub, or a gate you can pass never tire you
assert(type(Util.Tiredness) == "function", "Util.Tiredness missing")
do
	local M = Config.Map
	local function at(k, before) local z = M.FootZ - (k - 1) * M.ZoneLength; return Vector3.new(0, 0, z + before) end
	assert(Util.Tiredness(at(3, 200), 60) == 0, "far below a locked gate: fresh")
	assert(Util.Tiredness(at(3, 10), 60) == 1, "at a locked gate: too tired")
	assert(Util.Tiredness(at(3, -5), 60) == 1, "right at / just past a locked gate: too tired")
	assert(Util.Tiredness(at(3, -30), 60) == 0, "well past one (flown over): not stuck crawling")
	assert(Util.Tiredness(at(3, 10), 150) == 0, "enough speed for that gate: fresh")
	assert(Util.Tiredness(at(2, 10), 60) == 0, "a gate you can pass doesn't tire you")
	assert(Util.Tiredness(Vector3.new(0, 0, 50), 0) == 0, "the hub never tires you")
	local last = -1
	for before = 90, 10, -5 do -- Speed 200 passes areas 2 and 3; area 4 needs 500
		local t = Util.Tiredness(at(4, before), 200)
		assert(t >= last and t >= 0 and t <= 1, "tiredness grows toward the gate")
		last = t
	end
	assert(Util.Tiredness(at(4, 50), 200) > 0 and Util.Tiredness(at(4, 50), 200) < 1, "partly tired on the way")
end

-- the falls' animation: a streak slides down its fall from Top over Length at Speed and wraps to the top; a pool
-- ripple grows from MinSize to MaxSize over Period while it fades out (Falls.client.lua drives both)
assert(type(Util.StreakCFrame) == "function" and type(Util.Ripple) == "function", "Util.StreakCFrame / Util.Ripple missing")
do
	local top = CFrame.new(5, 80, -300)
	assert((Util.StreakCFrame(top, 60, 20, 0, 0).Position - top.Position).Magnitude < 1e-3, "streak starts at the top")
	assert((Util.StreakCFrame(top, 60, 20, 0, 1.5).Position - Vector3.new(5, 50, -300)).Magnitude < 1e-3, "streak halfway down")
	assert((Util.StreakCFrame(top, 60, 20, 10, 0).Position - Vector3.new(5, 70, -300)).Magnitude < 1e-3, "phase moves it down")
	assert(Util.StreakCFrame(top, 60, 20, 0, 3.01).Position.Y > 79, "wraps to the top")
	local s0, f0 = Util.Ripple(2, 14, 2, 0, 0)
	local s1, f1 = Util.Ripple(2, 14, 2, 0, 1)
	local s2 = Util.Ripple(2, 14, 2, 0, 2.01)
	assert(s0 == 2 and f0 == 0 and math.abs(s1 - 8) < 1e-6 and math.abs(f1 - 0.5) < 1e-6 and s2 < 2.2, "ripple grows, fades and starts over")
end

-- the map's motion (Life.client.lua): each kind stays within its amp, repeats each period, and anything unknown rests
assert(type(Util.Motion) == "function" and type(Util.Glow) == "function", "Util.Motion / Util.Glow missing")
do
	local function angle(cf) local _, a = cf:ToAxisAngle(); return a end
	for i = 0, 40 do
		local t = i * 0.37
		assert(angle(Util.Motion("Sway", 0.05, 3, 0, t)) <= 0.05 * 1.25, "sway within its amp")
		assert(angle(Util.Motion("Swing", 0.03, 5, 0, t)) <= 0.03 + 1e-6, "swing within its amp")
		assert(math.abs(Util.Motion("Bob", 0.8, 6, 0, t).Y) <= 0.8 + 1e-6, "bob within its amp")
		local hover = Util.Motion("Hover", 0.5, 2.8, 0, t).Y
		assert(hover >= -1e-6 and hover <= 0.5 + 1e-6, "an egg hovers up, never into the ground")
		assert(math.abs(Util.Motion("Drift", 25, 100, 0, t).X) <= 25 + 1e-6, "drift within its amp")
		local fall = Util.Motion("Fall", 24, 10, 0, t).Y
		assert(fall <= 1e-6 and fall >= -24, "falls from its spot to amp below it")
		local g = Util.Glow(2, 0, t)
		assert(g >= 0.2 - 1e-6 and g <= 1 + 1e-6, "glow between 0.2 and 1")
	end
	for _, kind in ipairs({ "Swing", "Bob", "Spin", "Hover", "Drift", "Turn" }) do -- (Sway's second axis wanders off the beat on purpose)
		local a, b = Util.Motion(kind, 0.4, 4, 1, 2), Util.Motion(kind, 0.4, 4, 1, 6)
		assert((a.Position - b.Position).Magnitude < 1e-4 and angle(a:Inverse() * b) < 1e-3, kind .. " repeats each period")
	end
	assert(Util.Motion("Fall", 24, 10, 0, 0).Y == 0 and Util.Motion("Fall", 24, 10, 0, 9.99).Y < -23, "a leaf starts at the top and lands")
	assert(Util.Motion("Nope", 1, 1, 0, 0.3) == CFrame.identity, "unknown motion rests")
end

-- sound: every track, background sound and effect is a Roblox asset id (build/audiocheck.luau loads them all), every
-- area has its music, and every effect the game plays is there
do
	local function id(x) return type(x) == "string" and x:match("^rbxassetid://%d+$") ~= nil end
	assert(id(Config.HubMusic), "Config.HubMusic")
	for k, t in ipairs(Config.Themes) do
		assert(id(t.Music), "Config.Themes[" .. k .. "].Music")
		assert(t.Ambience == nil or id(t.Ambience), "Config.Themes[" .. k .. "].Ambience")
	end
	for _, name in ipairs({ "Click", "Bad", "Buy", "Sell", "Area", "Spin", "Reveal", "Roll", "Pop", "Fanfare", "BigFanfare", "Waterfall", "LavaFall", "LavaPool", "Fire" }) do
		assert(id(Config.Sounds[name]), "Config.Sounds." .. name)
	end
end

-- the UI's scale on a w x h screen (what's left inside Roblox's top bar and the notch): a PC keeps the 1280x720
-- reference (0.55-1.25); a touch screen gets bigger buttons while the biggest panel (820 x 500 plus margins) still fits
assert(type(Util.UIScale) == "function", "Util.UIScale missing")
do
	assert(math.abs(Util.UIScale(1280, 720, false) - 1) < 1e-6, "PC at the reference size")
	assert(math.abs(Util.UIScale(1920, 1080, false) - 1.25) < 1e-6, "big screens capped")
	assert(math.abs(Util.UIScale(844, 332, false) - 0.55) < 1e-6, "a small screen without touch keeps the floor")
	local phone = Util.UIScale(844, 332, true)
	assert(phone > 0.6 and 840 * phone <= 844 and 520 * phone <= 332, "phone: bigger than the floor and the biggest panel fits")
	local tablet = Util.UIScale(1180, 770, true)
	assert(tablet >= 0.9 and 520 * tablet <= 770, "tablet")
end

-- the finish line counts right across the canyon: an egg hugging either cliff still hatches, one short of it doesn't
assert(type(Util.AtFinish) == "function", "Util.AtFinish missing")
do
	local M = Config.Map
	assert(Util.AtFinish(Vector3.new(M.TrackX + 100, 0, M.FinishZ + 1)) and Util.AtFinish(Vector3.new(M.TrackX - 100, 0, M.FinishZ + 1)), "finish beside the cliffs")
	assert(not Util.AtFinish(Vector3.new(M.TrackX, 0, M.FinishZ - 1)), "short of the finish")
end

-- egg sizes: bigger eggs are luckier and roll as a bigger ball; unknown sizes fall back to today's egg
assert(Util.EggLuck("Small") == 0 and Util.EggLuck("Medium") == 0.10 and Util.EggLuck("Large") == 0.25, "egg luck")
assert(Util.EggLuck(nil) == 0, "egg luck nil")
assert(Util.EggBallSize("Large") == 13 and Util.EggBallSize("Medium") == Config.Egg.BallSize, "egg ball size")
assert(Util.EggBallSize("Huge") == 10, "egg ball size unknown")

table.insert(out, "PASS")
return table.concat(out, "\n")
