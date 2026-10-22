-- Falls: the moving look of the canyon's falls and their pools, on each client (visual only): streaks slide down every
-- fall and wrap back to the top, and rings ripple out over the pools (Util.StreakCFrame and Util.Ripple; the map
-- builder tags the parts and stores their settings as attributes).
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Util = require(RS:WaitForChild("Util"))

local t0 = os.clock()
RunService.Heartbeat:Connect(function()
	local t = os.clock() - t0
	for _, s in ipairs(CS:GetTagged("FallStreak")) do
		s.CFrame = Util.StreakCFrame(s:GetAttribute("Top"), s:GetAttribute("Length"), s:GetAttribute("Speed"), s:GetAttribute("Phase"), t)
	end
	for _, r in ipairs(CS:GetTagged("PoolRipple")) do
		local size, faded = Util.Ripple(r:GetAttribute("MinSize"), r:GetAttribute("MaxSize"), r:GetAttribute("Period"), r:GetAttribute("Phase"), t)
		local base = r:GetAttribute("BaseTransparency")
		r.Size = Vector3.new(r.Size.X, size, size)
		r.Transparency = base + (1 - base) * faded
	end
end)
