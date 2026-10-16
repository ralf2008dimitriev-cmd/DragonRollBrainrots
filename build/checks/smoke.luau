-- Smoke: the first player gets a plot (WAITs while their data loads).
local p = game:GetService("Players"):GetPlayers()[1]
if p and p:GetAttribute("Plot") then return "PASS plot " .. p:GetAttribute("Plot") end
return "WAIT no plot for " .. tostring(p)
