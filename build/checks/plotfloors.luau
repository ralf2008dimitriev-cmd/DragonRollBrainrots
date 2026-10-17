-- Plot floors: buying floor 2 shows it (solid platform, visible spots), keeps floor 3 hidden, points the sign at floor 3,
-- puts brainrots 11-13 on floor-2 pads, keeps even the tallest brainrots and their labels under the deck above,
-- and a maxed plot's sign says so with its prompt off. Floor 2's back-left railing gap (the way to ramp 3) stays closed
-- until floor 3 is bought, so nobody steps off into a 14-stud drop.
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
-- something solid in the back-left gap of the floor-2 railing, at railing height
local deck2 = plot.Floors.Floor2.Platform
local gapParams = OverlapParams.new()
gapParams.FilterType = Enum.RaycastFilterType.Exclude; gapParams.FilterDescendantsInstances = { p.Character }
local function gapClosed()
	-- the gap runs 6 studs in from the back corner; keep clear of floor 3's corner post (the last stud)
	local at = deck2.CFrame * CFrame.new(-deck2.Size.X / 2, deck2.Size.Y / 2 + 1, deck2.Size.Z / 2 - 3.5)
	for _, q in ipairs(workspace:GetPartBoundsInBox(at, Vector3.new(1.2, 1, 3), gapParams)) do
		if q.CanCollide then return true end
	end
	return false
end
if not gapClosed() then return "FAIL floor 2's back-left railing gap is open with no floor 3 behind it" end

-- the tallest brainrots go on the ground floor and on floor 2; fill the rest to 13 with the first one
local d = hook:Invoke("give", p, 0)
local filler = game:GetService("ReplicatedStorage").Brainrots:GetChildren()[1].Name
local tall = { [1] = "Re Tungolo Mazzone", [2] = "Giraffa Spaghettona", [11] = "Re Tungolo Mazzone", [12] = "Giraffa Spaghettona" }
for n = #d.Brainrots + 1, 13 do hook:Invoke("addbrainrot", p, tall[n] or filler) end
local upstairs = 0
local deckUnder = { plot.Floors.Floor2.Platform.Position.Y - 0.5, plot.Floors.Floor3.Platform.Position.Y - 0.5 }
for _, m in ipairs(plot.Brainrots:GetChildren()) do
	local slot = m:GetAttribute("Slot")
	local cf, size = m:GetBoundingBox()
	local top = cf.Position.Y + size.Y / 2
	if slot and slot >= 11 and slot <= 13 then
		upstairs += 1
		if m:GetPivot().Position.Y < 15 or m:GetPivot().Position.Y > 27 then return ("FAIL brainrot in slot %d at y %.1f, not on floor 2"):format(slot, m:GetPivot().Position.Y) end
	end
	local under = slot and deckUnder[math.ceil(slot / 10)]
	if under and top > under - 2.5 then return ("FAIL %s in slot %d tops out at %.1f, deck above at %.1f"):format(m.Name, slot, top, under) end
end
if upstairs ~= 3 then return "FAIL expected 3 brainrots on floor-2 pads 11-13, found " .. upstairs end

hook:Invoke("setfloors", p, 3)
local prompt = plot.UpgradeSign:FindFirstChildOfClass("ProximityPrompt")
if label.Text ~= "MAX FLOORS" or prompt.Enabled then return "FAIL maxed sign: " .. label.Text .. " prompt " .. tostring(prompt.Enabled) end
if gapClosed() then return "FAIL floor 2's back-left railing gap is still closed with floor 3 bought (no way to ramp 3)" end
return "PASS floor 2 shown, floor 3 hidden, slots 11-13 upstairs, tall brainrots fit, rail gap follows floor 3, max sign"
