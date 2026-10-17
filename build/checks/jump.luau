-- Egg jump: a rolling egg jumps only off the ground. The ground ray reaches 2 studs past the ball's bottom, so a Large
-- egg (the widest ball) jumps on the path, and a ball lifted 3 studs clear of the path can't. Runs in the background;
-- WAITs until it reports.
local RS = game:GetService("ReplicatedStorage")
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local status = p:GetAttribute("JumpCheck")
if status then return status end
if not (p:GetAttribute("Plot") and p.Character and p.Character:FindFirstChild("HumanoidRootPart")) then return "WAIT player loading" end
if hook:Invoke("state", p) then return "WAIT player is rolling" end
local egg
for _, e in ipairs(game:GetService("CollectionService"):GetTagged("EggPedestal")) do
	if e:GetAttribute("World") == 1 and e:GetAttribute("Size") == "Large" then egg = e; break end
end
if not egg then return "FAIL no Large egg in world 1" end
hook:Invoke("grab", p, egg)
local ball = workspace.Rolling:FindFirstChild(p.Name .. "_Egg")
if not ball then return "FAIL grabbing the egg did not start a roll" end
p:SetAttribute("JumpCheck", "WAIT rolling")
task.spawn(function()
	local Config, Util = require(RS.Config), require(RS.Util)
	local function done(s) hook:Invoke("endroll", p); p:SetAttribute("JumpCheck", s) end
	local t = os.clock()
	repeat
		task.wait(0.1)
		local s = hook:Invoke("state", p)
		if os.clock() - t > Config.Countdown + 5 then return done("FAIL the roll never went live") end
	until s and s.active
	task.wait(0.5) -- down on the path and rolling
	local v0 = ball.AssemblyLinearVelocity.Y
	hook:Invoke("jump", p)
	local v1 = ball.AssemblyLinearVelocity.Y
	if v1 - v0 < Config.Egg.JumpVelocity * 0.9 then return done(("FAIL a Large egg on the path didn't jump (vy %.1f -> %.1f)"):format(v0, v1)) end
	task.wait(Config.Egg.JumpCooldown + 0.3)
	ball.AssemblyLinearVelocity = Vector3.zero
	ball.CFrame = Util.TrackFrame(ball.Position.X, ball.Position.Z) * CFrame.new(0, ball.Size.Y / 2 + 3, 0)
	hook:Invoke("jump", p)
	local v2 = ball.AssemblyLinearVelocity.Y
	if v2 > 5 then return done(("FAIL a ball 3 studs above the path jumped (vy %.1f)"):format(v2)) end
	done("PASS a Large egg jumps on the path, not 3 studs above it")
end)
return "WAIT rolling"
