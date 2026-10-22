-- Gates: a rolling egg goes through a speed gate. Gates aren't solid on the server and the ball is server-owned, so
-- even a gate the rider's own client has closed (not enough Speed) can't stop a roll. Rolls a zone-2 egg from 14 studs
-- above the zone 1/2 gate down through it (15 studs each side of a gate are kept clear of obstacles). Runs in the
-- background; WAITs until it reports.
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local status = p:GetAttribute("GateCheck")
if status then return status end
if not (p:GetAttribute("Plot") and p.Character and p.Character:FindFirstChild("HumanoidRootPart")) then return "WAIT player loading" end
if hook:Invoke("state", p) then return "WAIT player is rolling" end
local Config, Util = require(RS.Config), require(RS.Util)
local M = Config.Map
local gateZ = M.FootZ - M.ZoneLength
local gate, egg
for _, g in ipairs(CS:GetTagged("Gate")) do if math.abs(g.Position.Z - gateZ) < 6 then gate = g end end
for _, e in ipairs(CS:GetTagged("EggPedestal")) do
	if e:GetAttribute("World") == 2 and e:GetAttribute("Size") == "Small" then egg = e; break end
end
if not (gate and egg) then return "FAIL no gate at the zone 1/2 border or no Small egg in world 2" end
local need = Config.Worlds[2].MinSpeed
hook:Invoke("give", p, 0, need)
hook:Invoke("grab", p, egg)
hook:Invoke("give", p, 0, -need) -- back under the gate's Speed: the rider's client now closes this gate for itself
local ball = workspace.Rolling:FindFirstChild(p.Name .. "_Egg")
if not ball then return "FAIL grabbing a zone-2 egg did not start a roll" end
p:SetAttribute("GateCheck", "WAIT rolling")
task.spawn(function()
	local function done(s) hook:Invoke("endroll", p); p:SetAttribute("GateCheck", s) end
	local t = os.clock()
	repeat
		task.wait(0.1)
		local s = hook:Invoke("state", p)
		if os.clock() - t > Config.Countdown + 5 then
			local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			return done(("FAIL the roll never went live (roll %s, last roll %s, health %s)"):format(s and "waiting" or "gone",
				tostring(p:GetAttribute("LastRoll")), tostring(hum and hum.Health)))
		end
	until s and s.active
	local owner = ball:GetNetworkOwner()
	if owner then return done("FAIL the rolling egg is owned by " .. owner.Name .. ", not the server") end
	local down = (Util.TrackFrame(M.TrackX, gateZ + 1).Position - Util.TrackFrame(M.TrackX, gateZ - 1).Position).Unit
	ball.CFrame = Util.TrackFrame(M.TrackX, gateZ - 14) * CFrame.new(0, ball.Size.Y / 2 + 0.5, 0)
	ball.AssemblyLinearVelocity = down * 25
	ball.AssemblyAngularVelocity = Vector3.zero
	t = os.clock()
	while ball.Parent and ball.Position.Z < gateZ + 10 do
		if os.clock() - t > 6 then return done(("FAIL the egg stopped at z %.1f; the gate is at z %.1f"):format(ball.Position.Z, gateZ)) end
		task.wait(0.1)
	end
	if not ball.Parent then return done("FAIL the egg was gone before it reached the gate") end
	done(("PASS a zone-2 egg rolled through the zone 1/2 gate at z %.0f"):format(gateZ))
end)
return "WAIT rolling"
