-- Smoke: the first player gets a plot (waits up to 5 s for their data to load).
local p = game:GetService("Players"):GetPlayers()[1]
for _ = 1, 25 do
	if p and p:GetAttribute("Plot") then return "PASS plot " .. p:GetAttribute("Plot") end
	task.wait(0.2)
end
return "FAIL no plot for " .. tostring(p)
