-- Rolling: grab an egg, ride it down the track, take damage, hatch at the finish. All checks run here.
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
local carrying = {} -- [player] = { World = world index, Size = egg size }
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
local spawnsFolder = workspace:WaitForChild("Map"):WaitForChild("Track"):WaitForChild("Spawns")

PhysicsService:RegisterCollisionGroup("Riders")
PhysicsService:CollisionGroupSetCollidable("Riders", "Default", false)
PhysicsService:CollisionGroupSetCollidable("Riders", "Riders", false)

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

local function eggMesh(part)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere; mesh.Scale = Vector3.new(1, 1.3, 1); mesh.Parent = part
end

local function clearHeldEgg(player)
	carrying[player] = nil
	player:SetAttribute("CarryingEgg", nil)
	player:SetAttribute("CarryingSize", nil)
	local char = player.Character
	local held = char and char:FindFirstChild("HeldEgg")
	if held then held:Destroy() end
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

---------------------------------------------------------------- pickup
local function pickup(player, world, size)
	local data = Data.Get(player)
	local def = Config.Worlds[world]
	size = Config.EggSizes[size] and size or "Medium"
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (data and def and root) or rolls[player] then return end
	if carrying[player] then return say(player, "You're already carrying an egg!") end
	if data.Speed < def.MinSpeed then return say(player, "Need " .. def.MinSpeed .. " Speed for this egg!", Color3.fromRGB(255, 90, 90)) end
	if #data.Brainrots >= data.Slots then return say(player, "Your base is full! Sell a brainrot or buy a slot.", Color3.fromRGB(255, 90, 90)) end
	carrying[player] = { World = world, Size = size }
	player:SetAttribute("CarryingSize", size) -- before CarryingEgg so the HUD hint reads both
	player:SetAttribute("CarryingEgg", world)
	local held = Instance.new("Part")
	held.Name = "HeldEgg"; held.Size = Vector3.one * 3 * Config.EggSizes[size].Scale; held.Color = def.EggColor; held.Material = Enum.Material.SmoothPlastic
	held.CanCollide = false; held.CanTouch = false; held.CanQuery = false; held.Massless = true
	eggMesh(held)
	held.CFrame = root.CFrame * CFrame.new(0, 7, 0)
	weldTo(root, held)
	held.Parent = char
	say(player, "Got a " .. size .. " " .. def.Egg .. "! Step on START ROLL 🥚", def.EggColor)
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

local function startRoll(player, world)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local spawnPart = spawnsFolder:FindFirstChild("World" .. world)
	if not (root and hum and hum.Health > 0 and spawnPart) or rolls[player] then return end
	local size = carrying[player] and carrying[player].Size or "Medium"
	local R = Util.EggBallSize(size) / 2
	clearHeldEgg(player)

	local def = Config.Worlds[world]
	local ball = Instance.new("Part")
	ball.Name = player.Name .. "_Egg"; ball.Shape = Enum.PartType.Ball; ball.Size = Vector3.one * R * 2
	-- spawns sit 1 stud above a default egg; keep that gap for every size
	ball.CFrame = spawnPart.CFrame * CFrame.new(0, R - E.BallSize / 2, 0); ball.Color = def.EggColor; ball.Material = Enum.Material.SmoothPlastic
	ball.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.5, 0.15, 1, 1)
	ball.TopSurface = Enum.SurfaceType.Smooth; ball.BottomSurface = Enum.SurfaceType.Smooth
	ball.Anchored = true
	ball:SetAttribute("Owner", player.UserId); ball:SetAttribute("HP", E.MaxHP); ball:SetAttribute("World", world)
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

function Rolling.IsRolling(player) return rolls[player] ~= nil end
Rolling.Pickup = pickup
Rolling.StartRoll = startRoll
function Rolling.State(player) return rolls[player] end

function Rolling.Start()
	Net.Event("RollInput").OnServerEvent:Connect(onInput)
	Net.Event("RollJump").OnServerEvent:Connect(onJump)
	RunService.Heartbeat:Connect(step)

	local function bindPedestal(egg)
		local prompt = egg:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Triggered:Connect(function(player) pickup(player, egg:GetAttribute("World"), egg:GetAttribute("Size")) end)
		end
	end
	for _, e in ipairs(CS:GetTagged("EggPedestal")) do bindPedestal(e) end
	CS:GetInstanceAddedSignal("EggPedestal"):Connect(bindPedestal)

	local function bindPad(pad)
		pad.Touched:Connect(function(hit)
			local char = hit.Parent
			local player = Players:GetPlayerFromCharacter(char) or (char and Players:GetPlayerFromCharacter(char.Parent))
			if not player or rolls[player] then return end
			local world = pad:GetAttribute("World")
			local egg = carrying[player]
			if not egg then return say(player, "Grab an egg first!") end
			if egg.World ~= world then
				return say(player, "Use the START ROLL pad in " .. Config.Worlds[egg.World].Name .. "!", Color3.fromRGB(255, 200, 80))
			end
			startRoll(player, world)
		end)
	end
	for _, p in ipairs(CS:GetTagged("StartPad")) do bindPad(p) end
	CS:GetInstanceAddedSignal("StartPad"):Connect(bindPad)

	local function onPlayer(player)
		player.CharacterAdded:Connect(function(char)
			clearHeldEgg(player)
			char:WaitForChild("Humanoid").Died:Connect(function() clearHeldEgg(player) end)
		end)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do onPlayer(p) end
	Players.PlayerRemoving:Connect(function(p)
		cleanup(p, false)
		carrying[p] = nil
		lastToast[p] = nil
	end)
end

return Rolling
