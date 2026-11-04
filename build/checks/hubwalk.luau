-- Hub walk: a player who spawns can walk onto every treadmill's belt (its step-on half), the shop counter's front, the machine
-- panel's front and up into the canyon (PathfindingService, an agent 2 studs round and 5 tall). ComputeAsync yields,
-- so the paths are worked out in the background and this check WAITs until they report.
local RS = game:GetService("ReplicatedStorage")
local Config, Util = require(RS:WaitForChild("Config")), require(RS:WaitForChild("Util"))
local status = workspace:GetAttribute("HubWalk")
if status then return status end
workspace:SetAttribute("HubWalk", "WAIT computing paths")
task.spawn(function()
	local PFS = game:GetService("PathfindingService")
	local from = Vector3.new(0, 3, -50)
	local targets = { { "shop counter front", Vector3.new(62, 3, -31) }, { "machine panel front", Vector3.new(-60, 3, -63) },
		{ "the canyon", Vector3.new(0, Util.TrackY(-95) + 3, -95) } }
	for i, def in ipairs(Config.Treadmills) do
		table.insert(targets, { def.Name, Vector3.new((i - (#Config.Treadmills + 1) / 2) * 16, 1.35 + 3, -22) })
	end
	local fails, lengths = {}, {}
	for _, t in ipairs(targets) do
		local path = PFS:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
		local ok, err = pcall(function() path:ComputeAsync(from, t[2]) end)
		local wps = ok and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or {}
		-- Success can mean "as close as I could get": the path must also end at the target
		local last = wps[#wps] and wps[#wps].Position
		local miss = last and Vector3.new(last.X - t[2].X, 0, last.Z - t[2].Z).Magnitude
		-- a treadmill path must end on the belt (top 1.35), not on its frame (top 0.8) or the grass
		if not (last and miss < 4 and (not t[1]:find("Treadmill") or last.Y > 1.1)) then
			table.insert(fails, ("%s (%s)"):format(t[1], not ok and tostring(err) or last and ("ends %.0f studs short"):format(miss) or path.Status.Name))
		else
			local len = 0
			for k = 2, #wps do len += (wps[k].Position - wps[k - 1].Position).Magnitude end
			table.insert(lengths, ("%s %.0f"):format(t[1], len))
		end
	end
	workspace:SetAttribute("HubWalk", #fails == 0 and ("PASS walkable from the spawn: " .. table.concat(lengths, ", "))
		or ("FAIL no path to " .. table.concat(fails, ", ")))
end)
return "WAIT computing paths"
