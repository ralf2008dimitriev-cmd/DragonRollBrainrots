-- Plot garden: on the Garden Cottage plots every brainrot faces the stone path down the middle (the left row turns
-- right, the right row left), upstairs too. Fills the owner's plot to 13 brainrots through DevHook (floor 2 bought).
-- A brainrot's front is its template's +Z (its eyes sit on that side).
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local plot = p and workspace.Plots:FindFirstChild(p:GetAttribute("Plot") or "")
if not (plot and p.Character and p.Character:FindFirstChild("HumanoidRootPart")) then return "WAIT player loading" end
local data = hook:Invoke("give", p, 0)
if data.Floors < 2 then data = hook:Invoke("setfloors", p, 2) end
local filler = game:GetService("ReplicatedStorage").Brainrots:GetChildren()[1].Name
for _ = #data.Brainrots + 1, 13 do hook:Invoke("addbrainrot", p, filler) end

local cx, bad, n = plot.PrimaryPart.Position.X, {}, 0
for _, m in ipairs(plot.Brainrots:GetChildren()) do
	local pivot = m:GetPivot()
	-- the front is the pivot's +Z; the eyes prove it per model (some sit well off-centre, so aim at the axis, not the eye)
	local eye = m:FindFirstChild("EyeWhite", true) or m:FindFirstChild("EyePupil", true)
	local front = -pivot.LookVector
	local toPath = Vector3.new(cx > pivot.Position.X and 1 or -1, 0, 0)
	n += 1
	if eye and pivot:PointToObjectSpace(eye.Position).Z <= 0 then
		table.insert(bad, ("slot %s has its eyes behind its +Z"):format(tostring(m:GetAttribute("Slot"))))
	elseif front:Dot(toPath) < 0.99 then
		table.insert(bad, ("slot %s faces %s"):format(tostring(m:GetAttribute("Slot")), tostring(front)))
	end
end
if n < 13 then return "FAIL only " .. n .. " brainrots on the plot" end
if #bad > 0 then return ("FAIL %d of %d brainrots don't face the path: %s"):format(#bad, n, table.concat(bad, "; ")) end

-- the sign on the arch: "<DisplayName>'s Base" over the plot's total income; every brainrot carries its own Income
-- (Coins.client.lua pops it); a plot nobody owns reads "Empty Base" with no income line
local Util = require(game:GetService("ReplicatedStorage").Util)
data = hook:Invoke("give", p, 0)
local sum, byId = 0, {}
for _, e in ipairs(data.Brainrots) do sum += Util.Income(e); byId[e.Id] = e end
local label, income = plot.Sign:FindFirstChild("Label", true), plot.Sign:FindFirstChild("Income", true)
if not (label and income) then return "FAIL the owner's sign has no Label and Income lines" end
if label.Text ~= p.DisplayName .. "'s Base" then return "FAIL sign title reads " .. label.Text end
if income.Text ~= Util.Money(sum) .. "/s" then return ("FAIL sign income reads %q, expected %q"):format(income.Text, Util.Money(sum) .. "/s") end
for _, m in ipairs(plot.Brainrots:GetChildren()) do
	local e = byId[m.Name]
	if not (e and m:GetAttribute("Income") == Util.Income(e)) then return ("FAIL brainrot %s Income %s"):format(m.Name, tostring(m:GetAttribute("Income"))) end
end
for _, other in ipairs(workspace.Plots:GetChildren()) do
	if not other:GetAttribute("Owner") then
		local l, i = other.Sign:FindFirstChild("Label", true), other.Sign:FindFirstChild("Income", true)
		if not (l and l.Text == "Empty Base" and i and i.Text == "") then return "FAIL unowned " .. other.Name .. " sign: " .. tostring(l and l.Text) end
	end
end
-- the stall's board: the next floor over its price in gold (rich text)
local Config = require(game:GetService("ReplicatedStorage").Config)
local up = plot.UpgradeSign:FindFirstChild("Label", true)
local price = Util.Money(Config.Floors.Price[data.Floors + 1] or 0)
if data.Floors < Config.Floors.Max and not (up.RichText and up.Text:find("FLOOR " .. (data.Floors + 1), 1, true) and up.Text:find(price, 1, true)) then
	return "FAIL upgrade board reads " .. up.Text
end
return ("PASS all %d brainrots face the middle path (floors 1 and 2); sign reads %s, %s"):format(n, label.Text, income.Text)
