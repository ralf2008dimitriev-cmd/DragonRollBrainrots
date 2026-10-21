-- Whole-body idle animation (Visuals.IdlePose): every brainrot has an Idle style that exists, every style stays
-- in bounds and moves smoothly, and no two styles move the same way. Run in edit mode with tools/check.py.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
for _, n in { "Config", "Util", "BrainrotVisuals" } do RS[n]:Clone().Parent = tmp end
local Config = require(tmp.Config)
local Visuals = require(tmp.BrainrotVisuals)
tmp:Destroy()
if type(Visuals.IdlePose) ~= "function" or type(Visuals.IdleStyles) ~= "table" then return "FAIL Visuals.IdlePose / IdleStyles missing" end

for _, def in ipairs(Config.Brainrots) do
	if not def.Idle or not table.find(Visuals.IdleStyles, def.Idle) then
		return ("FAIL %s has idle %s, not one of Visuals.IdleStyles"):format(def.Name, tostring(def.Idle))
	end
end

local SPIN = { twirl = true } -- the ballerina pirouettes all the way round on purpose
local function flat(f)
	return { f.pos.X, f.pos.Y, f.pos.Z, f.rot.X, f.rot.Y, f.rot.Z, f.head.X, f.head.Y, f.head.Z,
		f.armL.X, f.armL.Y, f.armL.Z, f.armR.X, f.armR.Y, f.armR.Z }
end
local sig = {}
for _, style in ipairs(Visuals.IdleStyles) do
	local prev, s = nil, {}
	for i = 0, 600 do -- 10 s at 60 fps
		local f = Visuals.IdlePose(style, i / 60, 1.3)
		local v = flat(f)
		if f.pos.Magnitude > 1.5 then return ("FAIL %s moves the body %.2f studs"):format(style, f.pos.Magnitude) end
		if math.abs(f.rot.X) > 0.6 or math.abs(f.rot.Z) > 0.6 or (not SPIN[style] and math.abs(f.rot.Y) > 0.6) then
			return ("FAIL %s tips the body too far (%.2f, %.2f, %.2f)"):format(style, f.rot.X, f.rot.Y, f.rot.Z)
		end
		for k = 7, 15 do
			if math.abs(v[k]) > 1.6 then return ("FAIL %s bends a joint %.2f rad"):format(style, v[k]) end
		end
		if prev then
			for k = 1, 15 do
				local jump = math.abs(v[k] - prev[k])
				if not (SPIN[style] and k == 5) and jump > 0.25 then
					return ("FAIL %s jumps %.2f between frames (part %d at %.2f s)"):format(style, jump, k, i / 60)
				end
			end
		end
		prev = v
		if i % 15 == 0 then for k = 1, 15 do table.insert(s, k == 5 and SPIN[style] and 0 or v[k]) end end
	end
	sig[style] = s
end
for a, sa in pairs(sig) do
	for b, sb in pairs(sig) do
		if a < b then
			local d = 0
			for k = 1, #sa do d += math.abs(sa[k] - sb[k]) end
			if d < 1 then return ("FAIL %s and %s move the same way"):format(a, b) end
		end
	end
end
-- plots rename models to their save id, so the client finds the character through the Brainrot attribute
for _, def in ipairs(Config.Brainrots) do
	local m = Visuals.Create(def.Name)
	local tag = m and m:GetAttribute("Brainrot")
	if m then m:Destroy() end
	if tag ~= def.Name then return ("FAIL Visuals.Create(%q) has Brainrot attribute %s"):format(def.Name, tostring(tag)) end
end
-- the galaxy cow's saucer ring (Ring joint) keeps turning
local r0, r1 = Visuals.IdlePose("float", 0, 1.3).ring, Visuals.IdlePose("float", 2, 1.3).ring
if type(r0) ~= "number" or math.abs(r1 - r0) < 1 then return "FAIL pose.ring doesn't turn the saucer ring" end
return ("PASS %d idle styles, all brainrots assigned, in bounds, smooth and distinct"):format(#Visuals.IdleStyles)
