-- Plot walk: with 3 floors built, the player walks from the ground up ramp 2 onto floor 2, then up ramp 3 onto floor 3.
-- The walk runs in the background (checks must not yield); this check WAITs until it reports.
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local status = p:GetAttribute("PlotWalk")
if status then return status end
-- start only once the player is home: not rolling, and not about to respawn after a hatch
local plot = workspace.Plots:FindFirstChild(p:GetAttribute("Plot") or "")
local char = p.Character
if not (plot and char and char:FindFirstChild("HumanoidRootPart")) or hook:Invoke("state", p)
	or (char.HumanoidRootPart.Position - plot.Spawn.Position).Magnitude > 60 then
	return "WAIT player loading, rolling or away from home"
end

-- legs: target (X from the plot centre, Z from the plot front), then the root height range that proves which level
-- we are on; each leg must also end within 2.5 studs of its target
local LEGS = {
	{ "landing 2", 26.5, 44, 17, 23 },
	{ "floor 2", 12, 46, 17, 23 },
	{ "landing 2, back from floor 2", 26.5, 44.5, 17, 23 }, -- ramp 3 starts at Z 44, flush with landing 2
	{ "landing 3", 26.5, 64, 33, 39 },
	{ "floor 3", 12, 64, 33, 39 },
}
hook:Invoke("setfloors", p, 3)
local cx, z0 = plot.PrimaryPart.Position.X, plot.PrimaryPart.Position.Z - plot.PrimaryPart.Size.Z / 2
local hum, root = char.Humanoid, char.HumanoidRootPart
root.CFrame = CFrame.new(cx + 26.5, 5, z0 + 12)
p:SetAttribute("PlotWalk", "WAIT walking")
task.spawn(function()
	task.wait(1) -- land after the teleport
	for _, leg in ipairs(LEGS) do
		local x, z = cx + leg[2], z0 + leg[3]
		hum:MoveTo(Vector3.new(x, root.Position.Y, z))
		local t = os.clock()
		while os.clock() - t < 3 and Vector3.new(root.Position.X - x, 0, root.Position.Z - z).Magnitude > 1.5 do task.wait(0.1) end
		task.wait(0.3)
		local pos = root.Position
		if pos.Y < leg[4] or pos.Y > leg[5] or Vector3.new(pos.X - x, 0, pos.Z - z).Magnitude > 2.5 then
			return p:SetAttribute("PlotWalk", ("FAIL %s not reached: at %.1f, %.1f, %.1f"):format(leg[1], pos.X - cx, pos.Y, pos.Z - z0))
		end
	end
	p:SetAttribute("PlotWalk", "PASS walked from the ground to floor 3")
end)
return "WAIT walk started"
