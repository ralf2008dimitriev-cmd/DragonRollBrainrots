-- Plot floors: buying floor 2 shows it (solid platform, visible spots), keeps floor 3 hidden, points the sign at floor 3,
-- puts brainrots 11-13 on floor-2 pads, and a maxed plot's sign says so with its prompt off.
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
if not p:GetAttribute("Plot") then return "WAIT player loading" end
local plot = workspace.Plots:FindFirstChild(p:GetAttribute("Plot") or "")
if not (plot and plot:FindFirstChild("Floors")) then return "FAIL plot has no Floors folder" end
hook:Invoke("setfloors", p, 1)
hook:Invoke("give", p, 600000)
local ok, msg = hook:Invoke("buyfloor", p)
if not ok then return "FAIL buyfloor: " .. tostring(msg) end
if not plot.Floors.Floor2.Platform.CanCollide then return "FAIL Floor2 platform not solid" end
if plot.Slots["15"].Transparency >= 1 then return "FAIL slot 15 hidden on floor 2" end
if plot.Floors.Floor3.Platform.CanCollide then return "FAIL Floor3 platform solid before it is bought" end
local label = plot.UpgradeSign:FindFirstChild("Label", true)
if not label.Text:find("FLOOR 3") then return "FAIL sign reads " .. label.Text end

-- brainrots past the 10th stand on floor-2 pads
local d = hook:Invoke("give", p, 0)
local name = game:GetService("ReplicatedStorage").Brainrots:GetChildren()[1].Name
for _ = #d.Brainrots + 1, 13 do hook:Invoke("addbrainrot", p, name) end
for _, m in ipairs(plot.Brainrots:GetChildren()) do
	local slot = m:GetAttribute("Slot")
	if slot and slot >= 11 and slot <= 13 then
		local y = m:GetPivot().Position.Y
		if y < 16 or y > 30 then return ("FAIL brainrot in slot %d at y %.1f, not on floor 2"):format(slot, y) end
	end
end

hook:Invoke("setfloors", p, 3)
local prompt = plot.UpgradeSign:FindFirstChildOfClass("ProximityPrompt")
if label.Text ~= "MAX FLOORS" or prompt.Enabled then return "FAIL maxed sign: " .. label.Text .. " prompt " .. tostring(prompt.Enabled) end
return "PASS floor 2 shown, floor 3 hidden, slots 11-13 upstairs, max sign"
