-- Music: the client plays its area's track (Music.client.lua). At the base it plays Config.HubMusic and no background
-- sound; carried into the snow area it crossfades to that area's Music and Ambience. Each must be loaded, have a length,
-- be playing and be audible. The client answers through the Studio-only DevSound, which yields, so this runs in the
-- background and WAITs until it reports.
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Config = require(RS.Config)
local Util = require(RS.Util)
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local status = p and p:GetAttribute("MusicCheck")
if status then return status end
local char = p and p.Character
if not (p and p:GetAttribute("Plot") and char and char:FindFirstChild("HumanoidRootPart")) or hook:Invoke("state", p) then
	return "WAIT player loading or rolling"
end
p:SetAttribute("MusicCheck", "WAIT listening")
task.spawn(function()
	local probe = RS.Net:WaitForChild("DevSound")
	local function at(z) char:PivotTo(CFrame.new(0, Util.TrackY(z) + 4, z)) end
	local home = CFrame.new(0, 4, -50) -- between the treadmills and the path, at the base
	char:PivotTo(home)
	task.wait(3.5) -- (a 2 s crossfade)
	local base = probe:InvokeClient(p)
	at(Util.ZoneCenterZ(3))
	task.wait(3.5)
	local snow = probe:InvokeClient(p)
	char:PivotTo(home)
	local function heard(c, id)
		return type(c) == "table" and c.id == id and c.playing and c.loaded and c.length > 0 and c.volume > 0.1
	end
	local t = Config.Themes[3]
	local ok = base.area == 0 and heard(base.music, Config.HubMusic) and base.ambience == false
		and snow.area == 3 and heard(snow.music, t.Music) and heard(snow.ambience, t.Ambience)
	p:SetAttribute("MusicCheck", (ok and "PASS " or "FAIL ") .. ("base %s; snow %s"):format(HttpService:JSONEncode(base), HttpService:JSONEncode(snow)))
end)
return "WAIT listening"
