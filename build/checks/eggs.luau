-- Eggs: grabbing a real egg (the same call its prompt makes) starts the roll right where it lies, as a ball sized
-- by the egg: a Large egg rolls as a 13-stud ball.
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
if not (p:GetAttribute("Plot") and p.Character and p.Character:FindFirstChild("HumanoidRootPart")) then return "WAIT player loading" end
if hook:Invoke("state", p) then return "WAIT player is rolling" end
-- two players grabbing the same egg get two balls in one spot: they must pass through each other, not fling apart
if game:GetService("PhysicsService"):CollisionGroupsAreCollidable("Eggs", "Eggs") then return "FAIL rolling eggs collide with each other" end
-- walkers share the path with rolling eggs: eggs pass through every character
if game:GetService("PhysicsService"):CollisionGroupsAreCollidable("Eggs", "Players") then return "FAIL rolling eggs collide with players" end
local hrp = p.Character.HumanoidRootPart
if hrp.CollisionGroup ~= "Players" then
	return ("FAIL a walking character is not in the Players collision group: %s (health %s, t=%.1f)"):format(hrp.CollisionGroup,
		tostring(p.Character:FindFirstChildOfClass("Humanoid") and p.Character:FindFirstChildOfClass("Humanoid").Health), workspace.DistributedGameTime)
end
local egg
for _, e in ipairs(game:GetService("CollectionService"):GetTagged("EggPedestal")) do
	if e:GetAttribute("World") == 1 and e:GetAttribute("Size") == "Large" then egg = e; break end
end
if not egg then return "FAIL no Large egg in world 1" end
hook:Invoke("grab", p, egg)
local ball = workspace:FindFirstChild("Rolling") and workspace.Rolling:FindFirstChild(p.Name .. "_Egg")
if not ball then return "FAIL grabbing the egg did not start a roll" end
if ball.Size.X ~= 13 then return "FAIL ball size: " .. ball.Size.X end
local d = Vector3.new(ball.Position.X - egg.Position.X, 0, ball.Position.Z - egg.Position.Z).Magnitude
if d > 8 then return ("FAIL roll started %.1f studs from the egg"):format(d) end
-- don't leave an unsteered egg rolling for the checks after this one. Spawned: the respawn yields, the bridge then
-- re-runs this file, and the re-run would see the old character still in the Riders group with no roll
task.spawn(hook.Invoke, hook, "endroll", p)
return "PASS grabbing a Large egg starts a 13-stud roll where it lies"
