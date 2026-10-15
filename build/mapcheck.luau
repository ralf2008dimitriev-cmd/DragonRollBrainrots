-- Map check: structural invariants of the built map. Run in edit mode; returns PASS or the first failure.
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local tmp = Instance.new("Folder")
RS.Config:Clone().Parent = tmp
RS.Util:Clone().Parent = tmp
local Config = require(tmp.Config)
local Util = require(tmp.Util)
tmp:Destroy()

local failure
local function check(name, ok, detail)
	if not ok and not failure then failure = ("FAIL %s: %s"):format(name, tostring(detail)) end
end

local map = workspace:FindFirstChild("Map")
if not map then return "FAIL map: workspace.Map missing" end

-- tags the game scripts rely on (Treadmill and Slider can legitimately be absent in edit mode)
for _, tag in ipairs({ "Gate", "EggPedestal", "StartPad", "Obstacle", "TrackFloor", "TrackWall", "ShopStand", "MutationMachine", "MachineCore", "MachineRing" }) do
	check("tag " .. tag, #CS:GetTagged(tag) >= 1, "no instances")
end

local spawns = map:FindFirstChild("Track") and map.Track:FindFirstChild("Spawns")
for k = 1, #Config.Worlds do
	check("spawn " .. k, spawns and spawns:FindFirstChild("World" .. k), "Map/Track/Spawns/World" .. k .. " missing")
end

-- decoration must never touch gameplay
local stadium = map:FindFirstChild("Stadium")
if stadium then
	for _, d in ipairs(stadium:GetDescendants()) do
		if d:IsA("BasePart") then
			check("decor flags", not (d.CanCollide or d.CanTouch or d.CanQuery), d:GetFullName())
		end
	end
end

local _ = Util -- later checks use Util
return failure or "PASS"
