-- Roll camera: grabbing an egg hands the camera to Roll.client.lua's chase camera, which follows the ball down the path.
-- With streaming on, the ball can reach the client after RollStart (which then carries nil), and the camera must still
-- find it instead of freezing. The client answers through the Studio-only DevCam, which yields, so this runs in the
-- background and WAITs until it reports.
local RS = game:GetService("ReplicatedStorage")
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local status = p and p:GetAttribute("RollCamCheck")
if status then return status end
if not (p and p:GetAttribute("Plot") and p.Character and p.Character:FindFirstChild("HumanoidRootPart")) then return "WAIT player loading" end
if hook:Invoke("state", p) then return "WAIT player is rolling" end
-- the world-1 egg furthest up the path: one near the bottom crosses the finish (z -85) before the second look
local egg
for _, e in ipairs(game:GetService("CollectionService"):GetTagged("EggPedestal")) do
	if e:GetAttribute("World") == 1 and (not egg or e.Position.Z < egg.Position.Z) then egg = e end
end
if not egg then return "FAIL no egg in world 1" end
p:SetAttribute("RollCamCheck", "WAIT rolling")
task.spawn(function()
	local probe = RS.Net:WaitForChild("DevCam")
	hook:Invoke("grab", p, egg)
	local ball = workspace.Rolling:FindFirstChild(p.Name .. "_Egg")
	local function verdict()
		if not ball then return "FAIL grabbing the egg did not start a roll" end
		task.wait(1) -- countdown: the camera glides in behind the egg
		local a, ballA = probe:InvokeClient(p), ball.Position
		if not (a.rolling and a.ball) then
			return ("FAIL during the countdown the client has %s (camera %s)"):format(a.rolling and "a roll but no ball" or "no roll", a.type)
		end
		task.wait(4.5) -- the egg is rolling
		local b, ballB = probe:InvokeClient(p), ball.Position
		if not (b.ball and b.type == "Scriptable") then return ("FAIL while rolling: ball %s, camera %s"):format(tostring(b.ball), b.type) end
		local moved, followed, gap = (ballB - ballA).Magnitude, (b.cam - a.cam).Magnitude, (b.cam - ballB).Magnitude
		if moved < 5 then return ("FAIL the egg only moved %.1f studs"):format(moved) end
		if followed < moved * 0.5 then return ("FAIL camera froze: egg moved %.1f studs, camera %.1f"):format(moved, followed) end
		if gap > 60 then return ("FAIL camera %.1f studs from the egg"):format(gap) end
		return ("PASS chase camera follows the egg: egg moved %.1f, camera %.1f, %.1f studs behind"):format(moved, followed, gap)
	end
	local ok, result = pcall(verdict)
	-- spawned: the respawn yields (see eggs.luau)
	task.spawn(hook.Invoke, hook, "endroll", p)
	p:SetAttribute("RollCamCheck", ok and result or ("FAIL check error: " .. tostring(result)))
end)
return "WAIT rolling"
