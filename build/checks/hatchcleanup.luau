-- Hatch cleanup: a hatched roll's delayed respawn ends only that roll. Here the hatched roll is cleared early (the dev
-- hook's endroll, as a death would) and a new roll starts right away: it must outlive the old roll's timer. Runs in
-- the background; WAITs until it reports.
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local status = p:GetAttribute("HatchCleanupCheck")
if status then return status end
if not (p:GetAttribute("Plot") and p.Character and p.Character:FindFirstChild("HumanoidRootPart")) then return "WAIT player loading" end
if hook:Invoke("state", p) then return "WAIT player is rolling" end
local eggs = {}
for _, e in ipairs(CS:GetTagged("EggPedestal")) do if e:GetAttribute("World") == 1 then table.insert(eggs, e) end end
if #eggs < 2 then return "FAIL fewer than two eggs in world 1" end
p:SetAttribute("HatchCleanupCheck", "WAIT running")
task.spawn(function()
	local Config, Util = require(RS.Config), require(RS.Util)
	local M = Config.Map
	local function done(s) hook:Invoke("endroll", p); p:SetAttribute("HatchCleanupCheck", s) end
	local function live(seconds)
		local t = os.clock()
		repeat
			task.wait(0.1)
			local s = hook:Invoke("state", p)
			if s and s.active then return true end
		until os.clock() - t > seconds
		return false
	end
	p:SetAttribute("LastRoll", nil)
	hook:Invoke("grab", p, eggs[1])
	if not live(Config.Countdown + 5) then return done("FAIL roll A never went live") end
	local ball = workspace.Rolling:FindFirstChild(p.Name .. "_Egg")
	local down = (Util.TrackFrame(M.TrackX, M.FinishZ + 1).Position - Util.TrackFrame(M.TrackX, M.FinishZ - 1).Position).Unit
	ball.CFrame = Util.TrackFrame(M.TrackX, M.FinishZ - 4) * CFrame.new(0, ball.Size.Y / 2 + 0.5, 0)
	ball.AssemblyLinearVelocity = down * 20
	local t = os.clock()
	repeat task.wait(0.1) until tostring(p:GetAttribute("LastRoll")):find("^hatched") or os.clock() - t > 4
	if not tostring(p:GetAttribute("LastRoll")):find("^hatched") then return done("FAIL roll A didn't hatch") end
	hook:Invoke("endroll", p) -- cleared before the hatch's own respawn timer runs out
	task.wait(0.5)
	hook:Invoke("grab", p, eggs[2])
	if not hook:Invoke("state", p) then return done("FAIL roll B didn't start") end
	task.wait(Config.Egg.HatchSeconds + 0.5)
	if not hook:Invoke("state", p) then return done("FAIL roll A's delayed respawn ended roll B") end
	done("PASS a hatch's delayed respawn ends only the roll that hatched")
end)
return "WAIT running"
