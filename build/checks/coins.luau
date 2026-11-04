-- Coins: every brainrot on a base pops "+$<earnings>" over its head now and then on the clients near it
-- (Coins.client.lua). The client answers through the Studio-only DevCoins (pops started in the last 5 s), which
-- yields, so this runs in the background and WAITs until it reports.
local RS = game:GetService("ReplicatedStorage")
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local status = p and p:GetAttribute("CoinsCheck")
if status then return status end
local plot = p and workspace.Plots:FindFirstChild(p:GetAttribute("Plot") or "")
if not (plot and p.Character and p.Character:FindFirstChild("HumanoidRootPart")) or hook:Invoke("state", p) then
	return "WAIT player loading or rolling"
end
if #hook:Invoke("give", p, 0).Brainrots == 0 then hook:Invoke("addbrainrot", p, RS.Brainrots:GetChildren()[1].Name) end
p:SetAttribute("CoinsCheck", "WAIT watching")
task.spawn(function()
	p.Character:PivotTo(plot.Spawn.CFrame + Vector3.new(0, 4, 0)) -- home, next to the brainrots
	task.wait(6)
	local ok, n = pcall(function() return RS.Net:WaitForChild("DevCoins"):InvokeClient(p) end)
	p:SetAttribute("CoinsCheck", ok and type(n) == "number" and n > 0 and ("PASS %d coin pops in 5 s near home"):format(n) or ("FAIL coin pops: %s"):format(tostring(n)))
end)
return "WAIT watching"
