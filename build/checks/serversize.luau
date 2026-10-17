-- Server size: every player gets a base, so a server never holds more players than there are plots.
-- Max Players is a place setting (Game Settings > Places), not code: a 7th player in a 6-plot server gets no base.
local plots = workspace:FindFirstChild("Plots")
if not plots then return "FAIL workspace.Plots missing" end
local n, max = #plots:GetChildren(), game:GetService("Players").MaxPlayers
if max > n then return ("FAIL Max Players is %d but there are %d plots: set Max Players to %d"):format(max, n, n) end
return ("PASS Max Players %d, plots %d"):format(max, n)
