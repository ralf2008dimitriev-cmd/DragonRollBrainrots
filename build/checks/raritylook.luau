-- Rarity look on brainrots as the game makes them (Visuals.Create): no glow or particles below Epic; from Epic up
-- a glow, big twinkling sparkles and rising glow orbs, flame wisps from Mythic, star bursts on Secret; sparkles get
-- bigger and denser every tier, Secret's are the rainbow; templates carry none of it (Create adds it, so no
-- doubles); a rarity without SparkleSize still works. Run in edit mode with tools/check.py.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
for _, n in { "Config", "Util", "BrainrotVisuals" } do RS[n]:Clone().Parent = tmp end
local Config = require(tmp.Config)
local Util = require(tmp.Util)
local Visuals = require(tmp.BrainrotVisuals)
tmp:Destroy()
if type(Visuals.ApplyRarity) ~= "function" then return "FAIL Visuals.ApplyRarity is missing" end

local FX = { "RarityGlow", "RarityAura", "RarityOrbs", "RarityWisps", "RarityStars" }
local function maxSize(e)
	local m = 0
	for _, k in ipairs(e.Size.Keypoints) do m = math.max(m, k.Value) end
	return m
end
local plain = { Common = true, Uncommon = true, Rare = true }
local tier = {}
for _, t in RS.Brainrots:GetChildren() do
	for _, n in FX do
		if t:FindFirstChild(n, true) then return ("FAIL template %s already has %s (Create would double it)"):format(t.Name, n) end
	end
	local def = Util.Brainrot(t.Name)
	local m = Visuals.Create(t.Name)
	local has = {}
	for _, n in FX do has[n] = m:FindFirstChild(n, true) end
	local _, size = m:GetBoundingBox()
	m:Destroy()
	if plain[def.Rarity] then
		for _, n in FX do if has[n] then return ("FAIL %s (%s) has %s"):format(t.Name, def.Rarity, n) end end
	else
		for _, n in { "RarityGlow", "RarityAura", "RarityOrbs" } do
			if not has[n] then return ("FAIL %s (%s) is missing %s"):format(t.Name, def.Rarity, n) end
		end
		local mythicUp = def.Rarity == "Mythic" or def.Rarity == "Secret"
		if mythicUp ~= (has.RarityWisps ~= nil) then return ("FAIL %s (%s) wisps should be %s"):format(t.Name, def.Rarity, tostring(mythicUp)) end
		if (def.Rarity == "Secret") ~= (has.RarityStars ~= nil) then return ("FAIL %s (%s) star bursts are Secret only"):format(t.Name, def.Rarity) end
		local rel = maxSize(has.RarityAura) / (size.Y / 6) -- sparkle size for a 6-stud-tall model
		local r = tier[def.Rarity] or { rate = has.RarityAura.Rate, size = rel }
		r.size = math.min(r.size, rel)
		tier[def.Rarity] = r
		if def.Rarity == "Secret" then
			local a, b = has.RarityAura.Color.Keypoints, Visuals.Rainbow.Keypoints
			local same = #a == #b
			for i = 1, #a do same = same and a[i].Value == b[i].Value end
			if not same then return "FAIL " .. t.Name .. " (Secret) sparkles are not the rainbow" end
		end
	end
end
local last = { rate = 0, size = 0 }
for _, r in { "Epic", "Legendary", "Mythic", "Secret" } do
	local x = tier[r]
	if not x then return "FAIL no " .. r .. " brainrot" end
	if x.rate <= last.rate or x.size <= last.size then
		return ("FAIL %s sparkles (rate %g, size %.2f) don't beat the tier below (%g, %.2f)"):format(r, x.rate, x.size, last.rate, last.size)
	end
	last = x
end
if tier.Epic.size < 0.9 then return ("FAIL Epic sparkles are small (%.2f studs on a 6-stud model)"):format(tier.Epic.size) end

-- a rarity without SparkleSize still gets sparkles
local m = Visuals.Create("Toastino Saltellino")
local ok, err = pcall(Visuals.ApplyRarity, m, { Glow = 1, Particles = 5, Color = Color3.new(1, 1, 1) })
local aura = m:FindFirstChild("RarityAura", true)
m:Destroy()
if not ok then return "FAIL ApplyRarity errors without SparkleSize: " .. tostring(err) end
if not aura then return "FAIL a rarity without SparkleSize got no sparkles" end
return "PASS effects from Epic up: glow, big sparkles, orbs, wisps from Mythic, Secret stars and rainbow; bigger and denser each tier"
