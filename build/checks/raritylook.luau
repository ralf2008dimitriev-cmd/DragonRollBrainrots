-- Rarity look on the brainrot templates: no glow or sparkles below Epic, both from Epic up, sparkle rate rising
-- every tier, and Secret's sparkles in the rainbow. Run in edit mode with tools/check.py.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
for _, n in { "Config", "Util", "BrainrotVisuals" } do RS[n]:Clone().Parent = tmp end
local Config = require(tmp.Config)
local Util = require(tmp.Util)
local Visuals = require(tmp.BrainrotVisuals)
tmp:Destroy()

local plain = { Common = true, Uncommon = true, Rare = true }
local rate = {}
for _, m in RS.Brainrots:GetChildren() do
	local def = Util.Brainrot(m.Name)
	if not def then return "FAIL unknown template " .. m.Name end
	local glow, aura = m:FindFirstChild("RarityGlow", true), m:FindFirstChild("RarityAura", true)
	if plain[def.Rarity] then
		if glow or aura then return ("FAIL %s (%s) has %s"):format(m.Name, def.Rarity, glow and "RarityGlow" or "RarityAura") end
	else
		if not (glow and aura) then return ("FAIL %s (%s) is missing %s"):format(m.Name, def.Rarity, glow and "RarityAura" or "RarityGlow") end
		rate[def.Rarity] = aura.Rate
		if def.Rarity == "Secret" then
			local a, b = aura.Color.Keypoints, Visuals.Rainbow.Keypoints
			local same = #a == #b
			for i = 1, #a do same = same and a[i].Value == b[i].Value end
			if not same then return "FAIL " .. m.Name .. " (Secret) sparkles are not the rainbow" end
		end
	end
end
local last = 0
for _, r in { "Epic", "Legendary", "Mythic", "Secret" } do
	if not rate[r] then return "FAIL no " .. r .. " template" end
	if rate[r] <= last then return ("FAIL %s sparkle rate %g does not beat the tier below (%g)"):format(r, rate[r], last) end
	last = rate[r]
end
return "PASS no effects below Epic; sparkle rate rises Epic→Secret; Secret sparkles are the rainbow"
