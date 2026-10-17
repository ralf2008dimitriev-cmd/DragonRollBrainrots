-- Hatch, the core loop: a world-1 egg rolled over the finish line hatches into a brainrot that is saved, appears on
-- the owner's plot and earns money, and the roll ends with the rider back home. The ball starts 15 studs above the
-- finish (the bottom 45 studs of level 1 are kept clear). Runs in the background; WAITs until it reports.
local RS = game:GetService("ReplicatedStorage")
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local status = p:GetAttribute("HatchCheck")
if status then return status end
if not (p:GetAttribute("Plot") and p.Character and p.Character:FindFirstChild("HumanoidRootPart")) then return "WAIT player loading" end
if hook:Invoke("state", p) then return "WAIT player is rolling" end
local plot = workspace.Plots:FindFirstChild(p:GetAttribute("Plot"))
local egg
for _, e in ipairs(game:GetService("CollectionService"):GetTagged("EggPedestal")) do
	if e:GetAttribute("World") == 1 and e:GetAttribute("Size") == "Small" then egg = e; break end
end
if not (plot and egg) then return "FAIL no plot or no world-1 Small egg" end
local data = hook:Invoke("give", p, 0)
if #data.Brainrots >= data.Slots then return "FAIL the base is already full" end
local n0, models0 = #data.Brainrots, #plot.Brainrots:GetChildren()
p:SetAttribute("LastRoll", nil)
hook:Invoke("grab", p, egg)
local ball = workspace.Rolling:FindFirstChild(p.Name .. "_Egg")
if not ball then return "FAIL grabbing the egg did not start a roll" end
p:SetAttribute("HatchCheck", "WAIT rolling")
task.spawn(function()
	local Config, Util = require(RS.Config), require(RS.Util)
	local M = Config.Map
	local function done(s) p:SetAttribute("HatchCheck", s) end
	local function within(seconds, ok)
		local t = os.clock()
		while os.clock() - t < seconds do
			if ok() then return true end
			task.wait(0.2)
		end
		return false
	end
	if not within(Config.Countdown + 5, function() local s = hook:Invoke("state", p); return s and s.active end) then
		hook:Invoke("endroll", p)
		return done("FAIL the roll never went live")
	end
	local down = (Util.TrackFrame(M.TrackX, M.FinishZ + 1).Position - Util.TrackFrame(M.TrackX, M.FinishZ - 1).Position).Unit
	ball.CFrame = Util.TrackFrame(M.TrackX, M.FinishZ - 15) * CFrame.new(0, ball.Size.Y / 2 + 0.5, 0)
	ball.AssemblyLinearVelocity = down * 20
	if not within(8, function() return tostring(p:GetAttribute("LastRoll")):find("^hatched") ~= nil end) then
		hook:Invoke("endroll", p)
		return done(("FAIL no hatch: the egg is at z %.1f, finish at z %.1f (%s)"):format(ball.Position.Z, M.FinishZ, tostring(p:GetAttribute("LastRoll"))))
	end
	local hatchedAs = p:GetAttribute("LastRoll")
	if not within(Config.Egg.HatchSeconds + 3, function() return hook:Invoke("state", p) == nil end) then
		return done("FAIL the roll never ended after " .. hatchedAs)
	end
	local after = hook:Invoke("give", p, 0)
	if #after.Brainrots ~= n0 + 1 then return done(("FAIL %s, but the save holds %d brainrots (was %d)"):format(hatchedAs, #after.Brainrots, n0)) end
	if #plot.Brainrots:GetChildren() ~= models0 + 1 then
		return done(("FAIL %s, but the plot shows %d brainrots (was %d)"):format(hatchedAs, #plot.Brainrots:GetChildren(), models0))
	end
	local m0 = after.Money
	task.wait(2.2)
	local m1 = hook:Invoke("give", p, 0).Money
	if m1 <= m0 then return done(("FAIL no income after %s (money %.1f -> %.1f)"):format(hatchedAs, m0, m1)) end
	done(("PASS %s: saved, on the plot, earning %.1f/s, rider home"):format(hatchedAs, Util.TotalIncome(after.Brainrots)))
end)
return "WAIT rolling"
