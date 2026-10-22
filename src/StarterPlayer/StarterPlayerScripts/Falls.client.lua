-- Falls: the moving look of the canyon's falls and their pools, on each client (visual only): streaks slide down every
-- fall and wrap back to the top, and rings ripple out over the pools (Util.StreakCFrame and Util.Ripple; the map
-- builder tags the parts and stores their settings as attributes). Only falls within reach of the camera move: 600
-- studs on high detail, 200 on low.
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Util = require(RS:WaitForChild("Util"))
local UI = require(script.Parent:WaitForChild("UIKit"))

local t0 = os.clock()
RunService.Heartbeat:Connect(function()
	local t = os.clock() - t0
	local from, reach = workspace.CurrentCamera.CFrame.Position, UI.Settings.Detail and 600 or 200
	for _, s in ipairs(CS:GetTagged("FallStreak")) do
		local top = s:GetAttribute("Top")
		if (top.Position - from).Magnitude < reach then
			s.CFrame = Util.StreakCFrame(top, s:GetAttribute("Length"), s:GetAttribute("Speed"), s:GetAttribute("Phase"), t)
		end
	end
	for _, r in ipairs(CS:GetTagged("PoolRipple")) do
		if (r.Position - from).Magnitude >= reach then continue end
		local size, faded = Util.Ripple(r:GetAttribute("MinSize"), r:GetAttribute("MaxSize"), r:GetAttribute("Period"), r:GetAttribute("Phase"), t)
		local base = r:GetAttribute("BaseTransparency")
		r.Size = Vector3.new(r.Size.X, size, size)
		r.Transparency = base + (1 - base) * faded
	end
end)
