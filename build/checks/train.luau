-- Training: running on an arena treadmill you don't own gives nothing; buy it at its kiosk and running on it gives
-- Speed, with a streak bonus that grows while you keep going (a jump doesn't break it). Runs in the background; WAITs
-- until it reports.
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
local status = p:GetAttribute("TrainCheck")
if status then return status end
local char = p.Character
if not (char and char:FindFirstChild("HumanoidRootPart") and p:GetAttribute("Plot")) or hook:Invoke("state", p) then
	return "WAIT player loading or rolling"
end
local belt
for _, b in ipairs(game:GetService("CollectionService"):GetTagged("Treadmill")) do
	if b:GetAttribute("Tier") == "Wooden Treadmill" then belt = b end
end
if not belt then return "FAIL no Wooden Treadmill in the arena" end
if hook:Invoke("give", p, 0).Treadmills["Wooden Treadmill"] then return "FAIL a fresh save already owns the Wooden Treadmill" end
p:SetAttribute("TrainCheck", "WAIT training")
local hum, root = char.Humanoid, char.HumanoidRootPart
task.spawn(function()
	local function speed() return hook:Invoke("give", p, 0).Speed end
	local best = 0 -- highest streak multiplier seen while running (one read at the end can catch a stumble)
	local function run(seconds) -- stand on the back of the belt and keep running at the console
		root.CFrame = belt.CFrame * CFrame.new(0, 3.5, 3)
		local t = os.clock()
		while os.clock() - t < seconds do
			hum:MoveTo((belt.CFrame * CFrame.new(0, 0, -12)).Position)
			task.wait(0.3)
			best = math.max(best, p:GetAttribute("TrainMult") or 0)
		end
	end
	local s0 = speed()
	run(3)
	local s1 = speed()
	if s1 - s0 > 0.01 then return p:SetAttribute("TrainCheck", ("FAIL gained %.2f Speed on a treadmill not owned"):format(s1 - s0)) end
	hook:Invoke("give", p, 200)
	local ok, msg = hook:Invoke("buytreadmill", p, "Wooden Treadmill")
	if not ok then return p:SetAttribute("TrainCheck", "FAIL buy: " .. tostring(msg)) end
	run(6)
	local s2 = speed()
	if s2 - s1 < 4 then return p:SetAttribute("TrainCheck", ("FAIL only %.2f Speed in 6 s of running"):format(s2 - s1)) end
	if best <= 1 then return p:SetAttribute("TrainCheck", "FAIL streak never grew: best x" .. best) end
	-- a jump keeps the streak: stand on the belt for two ticks, then hold the root at the top of a jump (standing
	-- height + JumpHeight) past another
	root.Anchored = true
	root.CFrame = belt.CFrame * CFrame.new(0, belt.Size.Y / 2 + 3, 3)
	task.wait(2.2)
	local before = p:GetAttribute("TrainMult")
	root.CFrame = belt.CFrame * CFrame.new(0, belt.Size.Y / 2 + 3 + game:GetService("StarterPlayer").CharacterJumpHeight, 3)
	task.wait(1.3)
	local during = p:GetAttribute("TrainMult")
	root.Anchored = false
	if not (before and before > 1) then return p:SetAttribute("TrainCheck", "FAIL standing on the belt built no streak") end
	if not during or during < before then
		return p:SetAttribute("TrainCheck", ("FAIL a jump reset the streak (x%s, mid-jump x%s)"):format(tostring(before), tostring(during)))
	end
	p:SetAttribute("TrainCheck", ("PASS +%.1f Speed in 6 s (streak reached x%.1f), nothing before buying"):format(s2 - s1, best))
end)
return "WAIT training started"
