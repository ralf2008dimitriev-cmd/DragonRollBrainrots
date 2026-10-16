-- Fly: the place owner may fly, and in Studio playtests so may whoever is testing (live players can't; that would
-- skip the speed gates). Then the flying itself (Fly.client.lua), driven through the Studio-only DevHook "fly"
-- because checks can't press keys: climb, hover in place, land. Runs in the background; WAITs until it reports.
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local status = p:GetAttribute("FlyCheck")
if status then return status end
if not p:GetAttribute("Plot") then return "WAIT player loading" end
if p:GetAttribute("CanFly") ~= true then return "FAIL CanFly is " .. tostring(p:GetAttribute("CanFly")) end
local char = p.Character
if not (char and char:FindFirstChild("HumanoidRootPart")) or hook:Invoke("state", p) then return "WAIT player loading or rolling" end
p:SetAttribute("FlyCheck", "WAIT flying")
task.spawn(function()
	local root = char.HumanoidRootPart
	local y0 = root.Position.Y
	hook:Invoke("fly", p, true, true) -- take off and climb
	task.wait(2)
	local y1 = root.Position.Y
	hook:Invoke("fly", p, true, false) -- hover
	task.wait(0.5) -- let the command reach the client before timing the hover
	local yh = root.Position.Y
	task.wait(1)
	local y2 = root.Position.Y
	hook:Invoke("fly", p, false) -- land
	task.wait(2.5)
	local y3 = root.Position.Y
	local report = ("ground %.0f, climbed to %.0f, hovered at %.0f, landed at %.0f"):format(y0, y1, y2, y3)
	local ok = y1 - y0 > 30 and math.abs(y2 - yh) < 5 and y3 < y2 - 30
	p:SetAttribute("FlyCheck", (ok and "PASS " or "FAIL ") .. report)
end)
return "WAIT started"
