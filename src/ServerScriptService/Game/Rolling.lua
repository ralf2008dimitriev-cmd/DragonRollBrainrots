-- Rolling: grab an egg anywhere on the path and ride it down from there, take damage, hatch at the finish.
-- The egg and the rider are server-owned physics, so the client only sends steering input.
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Config)
local Util = require(RS.Util)
local Net = require(RS.Net)
local Data = require(script.Parent.Data)
local Plots = require(script.Parent.Plots)

local Rolling = {}
local rolls = {}    -- [player] = roll state
local rng = Random.new()

local toast = Net.Event("Toast")
local rollStart = Net.Event("RollStart")
local eggHit = Net.Event("EggHit")
local eggBroke = Net.Event("EggBroke")
local hatched = Net.Event("Hatched")

local E, D, M = Config.Egg, Config.Damage, Config.Map
local rollingFolder = Instance.new("Folder")
rollingFolder.Name = "Rolling"
rollingFolder.Parent = workspace

-- Riders (pinned on their egg) touch nothing; rolling eggs pass through players and each other (two players grabbing
-- one egg get two balls in one spot), and players pass through each other
for _, g in ipairs({ "Riders", "Eggs", "Players" }) do PhysicsService:RegisterCollisionGroup(g) end
PhysicsService:CollisionGroupSetCollidable("Riders", "Default", false)
PhysicsService:CollisionGroupSetCollidable("Riders", "Riders", false)
PhysicsService:CollisionGroupSetCollidable("Riders", "Eggs", false)
PhysicsService:CollisionGroupSetCollidable("Riders", "Players", false)
PhysicsService:CollisionGroupSetCollidable("Eggs", "Eggs", false)
PhysicsService:CollisionGroupSetCollidable("Eggs", "Players", false)
PhysicsService:CollisionGroupSetCollidable("Players", "Players", false)

---------------------------------------------------------------- damage math (pure, self-tested)
function Rolling.DamageFor(impactSpeed, isWall)
	if impactSpeed < D.MinImpactSpeed then return 0 end
	local t = math.clamp((impactSpeed - D.MinImpactSpeed) / (D.MaxImpactSpeed - D.MinImpactSpeed), 0, 1)
	local dmg = D.ObstacleMin + t * (D.ObstacleMax - D.ObstacleMin)
	return isWall and dmg * D.WallMultiplier or dmg
end

function Rolling.LuckFor(hp)
	local pct = hp / E.MaxHP * 100
	if pct >= 100 then return Config.Luck.PerfectBonus end
	if pct >= Config.Luck.GoodThreshold then return Config.Luck.GoodBonus end
	return 0
end

-- speed at which the ball was moving into the part (normal component only, so scraping a wall is gentle)
local function impactSpeed(center, part, vel)
	local size = part.Size
	local lp = part.CFrame:PointToObjectSpace(center)
	local clamped = Vector3.new(
		math.clamp(lp.X, -size.X / 2, size.X / 2),
		math.clamp(lp.Y, -size.Y / 2, size.Y / 2),
		math.clamp(lp.Z, -size.Z / 2, size.Z / 2))
	local n = center - part.CFrame:PointToWorldSpace(clamped)
	if n.Magnitude < 1e-3 then return vel.Magnitude end
	return math.max(0, -vel:Dot(n.Unit))
end

---------------------------------------------------------------- helpers
local lastToast = {}
local function say(player, text, color)
	local now = os.clock()
	if lastToast[player] and now - lastToast[player] < 1.5 then return end
	lastToast[player] = now
	toast:FireClient(player, text, color)
end

local function weldTo(a, b)
	local w = Instance.new("WeldConstraint"); w.Part0 = a; w.Part1 = b; w.Parent = b
end

local function addCracks(ball, stage)
	-- each stage adds a few zigzag cracks on the shell
	local R = ball.Size.X / 2
	for c = 1, 2 + stage do
		local dir = rng:NextUnitVector()
		local tangent = dir:Cross(Vector3.yAxis).Magnitude > 0.1 and dir:Cross(Vector3.yAxis).Unit or dir:Cross(Vector3.xAxis).Unit
		local p = ball.Position + dir * (R - 0.05)
		for s = 1, 3 do
			local seg = Instance.new("Part")
			seg.Name = "Crack"; seg.Size = Vector3.new(0.18, 0.18, 1.6); seg.Color = Color3.fromRGB(40, 25, 15)
			seg.Material = Enum.Material.SmoothPlastic; seg.CanCollide = false; seg.CanTouch = false; seg.CanQuery = false
			seg.Massless = true
			local turn = CFrame.fromAxisAngle(dir, (s % 2 == 0 and 1 or -1) * math.rad(40))
			local t = turn:VectorToWorldSpace(tangent)
			seg.CFrame = CFrame.lookAt(p + t * 0.8, p + t * 1.6)
			p += t * 1.5
			p = ball.Position + (p - ball.Position).Unit * (R - 0.05)
			weldTo(ball, seg)
			seg.Parent = ball
		end
	end
end

---------------------------------------------------------------- roll lifecycle
local function cleanup(player, respawn)
	local s = rolls[player]
	if not s then return end
	rolls[player] = nil
	for _, x in ipairs(s.trash) do if x then x:Destroy() end end
	if s.ball then s.ball:Destroy() end
	if respawn and player.Parent then player:LoadCharacter() end
end

local function shatter(player, s, reason)
	if s.done then return end
	s.done = true
	local ball = s.ball
	local color = ball.Color
	for i = 1, 14 do
		local f = Instance.new("Part")
		f.Size = Vector3.new(rng:NextNumber(1, 2.5), rng:NextNumber(0.3, 0.6), rng:NextNumber(1, 2.5))
		f.Color = i % 3 == 0 and Color3.fromRGB(255, 220, 90) or color
		f.CFrame = CFrame.new(ball.Position + rng:NextUnitVector() * s.r * 0.7) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0)
		f.AssemblyLinearVelocity = ball.AssemblyLinearVelocity * 0.5 + rng:NextUnitVector() * 30 + Vector3.new(0, 25, 0)
		f.CollisionGroup = "Riders"
		f.Parent = rollingFolder
		Debris:AddItem(f, 3)
	end
	local boom = Instance.new("Sound")
	boom.SoundId = "rbxasset://sounds/impact_explosion_03.mp3"; boom.Volume = 1
	local holder = Instance.new("Attachment"); holder.WorldPosition = ball.Position; holder.Parent = workspace.Terrain
	boom.Parent = holder; boom:Play(); Debris:AddItem(holder, 3)
	ball:Destroy(); s.ball = nil
	eggBroke:FireClient(player, reason)
	player:SetAttribute("LastRoll", reason)
	task.delay(2.5, cleanup, player, true)
end

local function finish(player, s)
	if s.done then return end
	s.done = true
	local ball = s.ball
	ball.Anchored = true
	s.force.Force = Vector3.zero
	local data = Data.Get(player)
	local world = Config.Worlds[s.world]
	local luck = Rolling.LuckFor(s.hp) + Util.EggLuck(s.size)
	local rarity = Util.PickRarity(world.Odds, luck, rng)
	local def = Util.PickBrainrot(rarity, rng)
	local mutation = rng:NextNumber() < Config.HatchMutationChance and Util.RollMutation(1, rng) or nil
	local placed = false
	if data then
		local entry = { Id = Data.NewId(data), Name = def.Name, Mutation = mutation }
		if #data.Brainrots < data.Slots then
			table.insert(data.Brainrots, entry)
			placed = true
		else
			-- base filled up during the roll: pay out instead of losing it
			data.Money += Util.Income(entry) * Config.SellValueSeconds
		end
	end
	player:SetAttribute("LastRoll", "hatched " .. def.Name)
	hatched:FireClient(player, {
		Name = def.Name, Rarity = rarity, Mutation = mutation, Luck = luck,
		HP = s.hp, Placed = placed, Ball = ball, World = s.world, Size = s.size,
	})
	task.delay(E.HatchSeconds * 0.6, function()
		if player.Parent then Plots.Refresh(player); Data.Sync(player) end
	end)
	task.delay(E.HatchSeconds, cleanup, player, true)
end

local function onTouched(player, s, part)
	if not s.active or s.done or not s.ball then return end
	local isObstacle = CS:HasTag(part, "Obstacle")
	local isWall = CS:HasTag(part, "TrackWall")
	if not (isObstacle or isWall) then return end
	local now = os.clock()
	if now - s.lastHit < D.HitCooldown then return end
	local dmg
	if part:GetAttribute("Kind") == "Lava" then
		dmg = D.LavaDamage
	else
		local speed = impactSpeed(s.ball.Position, part, s.prevVel)
		if part:GetAttribute("Moving") then speed = math.max(speed, D.MovingObstacleMinImpact) end
		dmg = Rolling.DamageFor(speed, isWall and not isObstacle)
	end
	if dmg <= 0 then return end
	s.lastHit = now
	local before = s.hp
	s.hp = math.max(0, math.floor((s.hp - dmg) * 10 + 0.5) / 10)
	s.ball:SetAttribute("HP", s.hp)
	for i, stage in ipairs(E.CrackStages) do
		if before > stage and s.hp <= stage and s.hp > 0 then addCracks(s.ball, i) end
	end
	eggHit:FireClient(player, s.hp, dmg)
	if s.hp <= 0 then shatter(player, s, "broke") end
end

-- the ball appears 1 stud above the path where the egg lay (kept off the side walls) and rolls down from there
local function startRoll(player, world, size, at)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (root and hum and hum.Health > 0) or rolls[player] then return end
	local R = Util.EggBallSize(size) / 2
	local x = math.clamp(at.X, M.TrackX - M.TrackWidth / 2 + R + 1, M.TrackX + M.TrackWidth / 2 - R - 1)

	local def = Config.Worlds[world]
	local ball = Instance.new("Part")
	ball.Name = player.Name .. "_Egg"; ball.Shape = Enum.PartType.Ball; ball.Size = Vector3.one * R * 2
	ball.CFrame = Util.TrackFrame(x, at.Z) * CFrame.new(0, R + 1, 0); ball.Color = def.EggColor; ball.Material = Enum.Material.SmoothPlastic
	ball.CollisionGroup = "Eggs"
	ball.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.5, 0.15, 1, 1)
	ball.TopSurface = Enum.SurfaceType.Smooth; ball.BottomSurface = Enum.SurfaceType.Smooth
	ball.Anchored = true
	ball:SetAttribute("Owner", player.UserId); ball:SetAttribute("HP", E.MaxHP); ball:SetAttribute("World", world)
	local eggs = RS:FindFirstChild("Models") and RS.Models:FindFirstChild("Eggs")
	local look = eggs and eggs:FindFirstChild(def.EggModel)
	if look then
		-- the world's Blender egg, as wide as the ball, welded on so it tumbles with it; the ball itself goes invisible
		local m = look:Clone()
		local _, size = m:GetBoundingBox()
		m:ScaleTo(m:GetScale() * R * 2 / math.max(size.X, size.Z))
		local _, scaled = m:GetBoundingBox()
		m:PivotTo(CFrame.new(ball.Position - Vector3.new(0, scaled.Y / 2, 0)))
		for _, q in ipairs(m:GetDescendants()) do
			if q:IsA("BasePart") then
				q.Anchored = false; q.Massless = true; q.CanCollide = false; q.CanTouch = false; q.CanQuery = false
				weldTo(ball, q)
			end
		end
		m.Parent = ball
		ball.Transparency = 1
	else
		-- egg spots
		for i = 1, 7 do
			local spot = Instance.new("Part")
			spot.Name = "Spot"; spot.Shape = Enum.PartType.Ball; spot.Size = Vector3.one * rng:NextNumber(1.6, 2.6)
			spot.Color = def.EggColor:Lerp(Color3.new(0, 0, 0), 0.25); spot.Material = Enum.Material.SmoothPlastic
			spot.CanCollide = false; spot.CanTouch = false; spot.CanQuery = false; spot.Massless = true
			spot.CFrame = CFrame.new(ball.Position + rng:NextUnitVector() * (R - 0.75))
			weldTo(ball, spot)
			spot.Parent = ball
		end
	end
	local ballAtt = Instance.new("Attachment"); ballAtt.Parent = ball
	local force = Instance.new("VectorForce")
	force.Attachment0 = ballAtt; force.RelativeTo = Enum.ActuatorRelativeTo.World; force.ApplyAtCenterOfMass = true
	force.Force = Vector3.zero; force.Parent = ball
	ball.Parent = rollingFolder

	-- rider: ghost the character and pin it on top of the egg
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then p.Massless = true; p.CollisionGroup = "Riders" end
	end
	hum.PlatformStand = true
	hum.AutoRotate = false
	local riderOffset = R + hum.HipHeight + root.Size.Y / 2
	local facing = CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, 1))
	root.CFrame = CFrame.new(ball.Position + Vector3.new(0, riderOffset, 0)) * facing
	root:SetNetworkOwner(nil)
	local att = Instance.new("Attachment"); att.Name = "RideAttachment"; att.Parent = root
	local ap = Instance.new("AlignPosition")
	ap.Mode = Enum.PositionAlignmentMode.OneAttachment; ap.Attachment0 = att; ap.RigidityEnabled = true
	ap.Position = root.Position; ap.Parent = root
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment; ao.Attachment0 = att; ao.RigidityEnabled = true
	ao.CFrame = facing; ao.Parent = root

	local s = {
		ball = ball, world = world, size = size, r = R, hp = E.MaxHP, lastHit = 0, lastJump = 0, prevVel = Vector3.zero,
		input = Vector3.zero, started = os.clock(), active = false, done = false,
		force = force, ap = ap, ao = ao, riderOffset = riderOffset, facing = facing,
		mass = ball.AssemblyMass, trash = { ap, ao, att },
	}
	rolls[player] = s
	table.insert(s.trash, ball.Touched:Connect(function(part) onTouched(player, s, part) end))
	table.insert(s.trash, hum.Died:Connect(function() cleanup(player, false) end))
	-- Connections have Disconnect, not Destroy; wrap them so cleanup can treat everything the same
	for i, x in ipairs(s.trash) do
		if typeof(x) == "RBXScriptConnection" then s.trash[i] = { Destroy = function() x:Disconnect() end } end
	end

	say(player, ("%s %s! +%d%% luck 🥚"):format(size, def.Egg, math.round(Util.EggLuck(size) * 100)), def.EggColor)
	rollStart:FireClient(player, ball, world, Config.Countdown)
	task.delay(Config.Countdown + 0.3, function()
		if rolls[player] ~= s or s.done then return end
		ball.Anchored = false
		ball:SetNetworkOwner(nil)
		s.mass = ball.AssemblyMass
		ball.AssemblyLinearVelocity = Vector3.new(0, -math.sin(Util.TrackAngle), math.cos(Util.TrackAngle)) * E.StartPush
		s.started = os.clock()
		s.active = true
	end)
end

local function step()
	for player, s in pairs(rolls) do
		local ball = s.ball
		if not ball or s.done then continue end
		local pos = ball.Position
		s.ap.Position = pos + Vector3.new(0, s.riderOffset, 0)
		if not s.active then continue end
		local vel = ball.AssemblyLinearVelocity
		if vel.Magnitude > E.MaxSpeed then
			vel = vel.Unit * E.MaxSpeed
			ball.AssemblyLinearVelocity = vel
		end
		s.prevVel = vel
		s.force.Force = s.input * s.mass * E.SteerAccel
		local flat = Vector3.new(vel.X, 0, vel.Z)
		if flat.Magnitude > 4 then s.ao.CFrame = CFrame.lookAt(Vector3.zero, flat) end

		if pos.Z >= M.FinishZ and math.abs(pos.X - M.TrackX) < M.TrackWidth / 2 + 4 then
			finish(player, s)
		elseif pos.Y < Util.TrackY(pos.Z) - 30 or math.abs(pos.X - M.TrackX) > M.TrackWidth then
			shatter(player, s, "fell")
		elseif os.clock() - s.started > E.MaxRollTime then
			shatter(player, s, "timeout")
		end
	end
end

---------------------------------------------------------------- remotes & wiring
local function onInput(player, v)
	local s = rolls[player]
	if not s or typeof(v) ~= "Vector3" or v ~= v then return end -- v ~= v catches NaN
	v = Vector3.new(v.X, 0, v.Z)
	s.input = v.Magnitude > 1 and v.Unit or v
end

local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Exclude
local function onJump(player)
	local s = rolls[player]
	if not (s and s.active and not s.done) then return end
	local now = os.clock()
	if now - s.lastJump < E.JumpCooldown then return end
	groundParams.FilterDescendantsInstances = { rollingFolder, player.Character }
	if not workspace:Raycast(s.ball.Position, Vector3.new(0, -(s.r + 2), 0), groundParams) then return end
	s.lastJump = now
	s.ball.AssemblyLinearVelocity += Vector3.new(0, E.JumpVelocity, 0)
end

---------------------------------------------------------------- grabbing an egg starts the roll
-- `at` is where the egg lies; without one (dev hook) the roll starts mid-zone
function Rolling.Pickup(player, world, size, at)
	local data = Data.Get(player)
	local def = Config.Worlds[world]
	size = Config.EggSizes[size] and size or "Medium"
	if not (data and def) or rolls[player] then return end
	if data.Speed < def.MinSpeed then return say(player, "Need " .. def.MinSpeed .. " Speed for this egg!", Color3.fromRGB(255, 90, 90)) end
	if #data.Brainrots >= data.Slots then return say(player, "Your base is full! Sell a brainrot or upgrade your plot.", Color3.fromRGB(255, 90, 90)) end
	startRoll(player, world, size, at or Vector3.new(M.TrackX, 0, Util.ZoneCenterZ(world)))
end

-- what an egg's prompt does
function Rolling.Grab(player, egg)
	Rolling.Pickup(player, egg:GetAttribute("World"), egg:GetAttribute("Size"), egg.Position)
end

function Rolling.IsRolling(player) return rolls[player] ~= nil end
-- end a roll at once and send the player home (dev hook: lets a test finish what it started)
function Rolling.End(player) cleanup(player, true) end
function Rolling.State(player) return rolls[player] end

function Rolling.Start()
	Net.Event("RollInput").OnServerEvent:Connect(onInput)
	Net.Event("RollJump").OnServerEvent:Connect(onJump)
	RunService.Heartbeat:Connect(step)

	local function bindPedestal(egg)
		local prompt = egg:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Triggered:Connect(function(player) Rolling.Grab(player, egg) end)
		end
	end
	for _, e in ipairs(CS:GetTagged("EggPedestal")) do bindPedestal(e) end
	CS:GetInstanceAddedSignal("EggPedestal"):Connect(bindPedestal)

	-- every character walks in the Players collision group (startRoll moves riders to Riders)
	local function onCharacter(char)
		local function join(d) if d:IsA("BasePart") then d.CollisionGroup = "Players" end end
		for _, d in ipairs(char:GetDescendants()) do join(d) end
		char.DescendantAdded:Connect(join)
	end
	local function onPlayer(player)
		if player.Character then onCharacter(player.Character) end
		player.CharacterAdded:Connect(onCharacter)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do onPlayer(p) end
	Players.PlayerRemoving:Connect(function(p)
		cleanup(p, false)
		lastToast[p] = nil
	end)
end

return Rolling
