-- Eggs: a carried Large egg is remembered by size and rolls as a 13-stud ball.
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
for _ = 1, 25 do
	if p:GetAttribute("Plot") and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then break end
	task.wait(0.2)
end
hook:Invoke("pickup", p, 1, "Large")
if p:GetAttribute("CarryingSize") ~= "Large" then return "FAIL CarryingSize: " .. tostring(p:GetAttribute("CarryingSize")) end
hook:Invoke("roll", p, 1)
local ball = workspace:FindFirstChild("Rolling") and workspace.Rolling:FindFirstChild(p.Name .. "_Egg")
if not ball then return "FAIL no rolling egg" end
if ball.Size.X ~= 13 then return "FAIL ball size: " .. ball.Size.X end
if p:GetAttribute("CarryingSize") ~= nil then return "FAIL CarryingSize kept after roll" end
return "PASS Large egg rolls as a 13-stud ball"
