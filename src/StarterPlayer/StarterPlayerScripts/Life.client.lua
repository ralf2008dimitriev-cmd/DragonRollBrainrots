-- Life: the map moves on each client (visual only). Trees, bushes and flowers sway, floating clouds, islands and stars
-- bob and turn, the windmill's sails turn, the level signs swing, eggs hover, clouds drift over the canyon and leaves,
-- petals and ash fall (Util.Motion: build/map.luau tags them "Lively" with Motion, Amp, Period, Phase and, where the
-- thing's own pivot won't do, Pivot); windows, eyes, flames and lava breathe or flicker (Util.Glow: tagged "Glow" with
-- Period, Phase and Depth). Only things within reach of the camera move: 300 studs on high detail, 120 on low, or a
-- thing's own Reach (the clouds). With Animations off in Settings everything rests. Lively models stream in whole
-- (map.luau makes them Atomic), so the parts taken here are all of them.
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Util = require(RS:WaitForChild("Util"))
local UI = require(script.Parent:WaitForChild("UIKit"))

local movers, glows = {}, {}
local function addMover(x)
	local pivot = x:GetAttribute("Pivot") or (x:IsA("Model") and x:GetPivot() or x.CFrame)
	local parts, offsets = {}, {}
	for _, p in ipairs(x:IsA("BasePart") and { x } or x:GetDescendants()) do
		if p:IsA("BasePart") then
			table.insert(parts, p)
			table.insert(offsets, pivot:ToObjectSpace(p.CFrame))
		end
	end
	movers[x] = { pivot = pivot, parts = parts, offsets = offsets, motion = x:GetAttribute("Motion"), amp = x:GetAttribute("Amp") or 0,
		period = x:GetAttribute("Period") or 4, phase = x:GetAttribute("Phase") or 0, reach = x:GetAttribute("Reach") }
end
local function addGlow(p)
	glows[p] = { base = p.Transparency, period = p:GetAttribute("Period") or 2, phase = p:GetAttribute("Phase") or 0, depth = p:GetAttribute("Depth") or 0.4 }
end
for tag, add in pairs({ Lively = addMover, Glow = addGlow }) do
	local list = tag == "Lively" and movers or glows
	for _, x in ipairs(CS:GetTagged(tag)) do add(x) end
	CS:GetInstanceAddedSignal(tag):Connect(add)
	CS:GetInstanceRemovedSignal(tag):Connect(function(x) list[x] = nil end)
end

local t0, resting = os.clock(), false
local parts, cframes = {}, {}
RunService.Heartbeat:Connect(function() -- physics rate, so it moves even when the window isn't drawing
	local on = UI.Settings.Animations
	if not on and resting then return end
	local t = os.clock() - t0
	local from, near = workspace.CurrentCamera.CFrame.Position, UI.Settings.Detail and 300 or 120
	table.clear(parts); table.clear(cframes)
	for _, m in pairs(movers) do
		if not on or (m.pivot.Position - from).Magnitude < (m.reach or near) then
			local cf = on and m.pivot * Util.Motion(m.motion, m.amp, m.period, m.phase, t) or m.pivot -- (off: back to rest)
			for i, p in ipairs(m.parts) do
				table.insert(parts, p)
				table.insert(cframes, cf * m.offsets[i])
			end
		end
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged) end
	for p, g in pairs(glows) do
		if not on then p.Transparency = g.base
		elseif (p.Position - from).Magnitude < near then p.Transparency = g.base + (1 - Util.Glow(g.period, g.phase, t)) * g.depth end
	end
	resting = not on
end)
