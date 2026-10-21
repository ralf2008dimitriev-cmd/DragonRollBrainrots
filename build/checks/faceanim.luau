-- Face idle animation (Visuals.FacePose): blinks now and then, eyes open most of the time, glances stay inside the
-- eye, brows and grin move a little, and two brainrots don't blink in sync. Run in edit mode with tools/check.py.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
for _, n in { "Config", "Util", "BrainrotVisuals" } do RS[n]:Clone().Parent = tmp end
local Visuals = require(tmp.BrainrotVisuals)
tmp:Destroy()
if type(Visuals.FacePose) ~= "function" then return "FAIL Visuals.FacePose is missing" end

local function run(seed)
	local open, shut, steps, lookMax, browMax, grinMin, grinMax, firstBlink = 0, 0, 0, 0, 0, 1, 0, nil
	for i = 0, 600 do -- 30 s at 20 fps
		local t = i * 0.05
		local f = Visuals.FacePose(t, seed)
		steps += 1
		if f.blink >= 0.95 then open += 1 end
		if f.blink <= 0.2 then shut += 1; firstBlink = firstBlink or t end
		if f.blink < 0 or f.blink > 1 then error(("blink %.2f out of 0..1 at %.2f"):format(f.blink, t)) end
		lookMax = math.max(lookMax, math.abs(f.look.X), math.abs(f.look.Y))
		browMax = math.max(browMax, f.brow)
		grinMin, grinMax = math.min(grinMin, f.grin), math.max(grinMax, f.grin)
	end
	return { open = open / steps, shut = shut, lookMax = lookMax, browMax = browMax, grinMin = grinMin, grinMax = grinMax, firstBlink = firstBlink }
end

local ok, a = pcall(run, 1)
if not ok then return "FAIL " .. tostring(a) end
local b = run(7.3)
if a.shut == 0 then return "FAIL no blink in 30 s" end
if a.open < 0.85 then return ("FAIL eyes open only %.0f%% of the time"):format(a.open * 100) end
if a.lookMax == 0 or a.lookMax > 1 then return ("FAIL glance reach %.2f (want 0 < reach <= 1)"):format(a.lookMax) end
if a.browMax <= 0 or a.browMax > 1 then return ("FAIL brow lift %.2f (want 0 < lift <= 1)"):format(a.browMax) end
if a.grinMin < 0 or a.grinMax > 1 or a.grinMax - a.grinMin < 0.2 then
	return ("FAIL grin %.2f..%.2f (want a swing of 0.2+ inside 0..1)"):format(a.grinMin, a.grinMax)
end
if a.firstBlink == b.firstBlink then return "FAIL two seeds blink at the same moment" end
return ("PASS blinks (%d frames shut, open %.0f%%), glances, brow and grin move; seeds blink apart"):format(a.shut, a.open * 100)
