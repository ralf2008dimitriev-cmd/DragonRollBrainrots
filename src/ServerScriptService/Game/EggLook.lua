-- EggLook: how a rolling egg looks — the world's Blender egg welded onto the (then invisible) physics ball, or egg
-- spots on the ball when no model was imported — and the cracks it gets as it loses HP.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Config)

local EggLook = {}
local rng = Random.new()

local LAY = CFrame.Angles(0, 0, -math.pi / 2) -- turns an egg's long axis (its up) to +X, across the path
local MAX_REACH = 1.2 -- how far (in ball radii) anything on the egg may reach from its long axis

local function weldTo(a, b)
	local w = Instance.new("WeldConstraint"); w.Part0 = a; w.Part1 = b; w.Parent = b
end

-- The egg lies on its side across the path, so a ball rolling downhill spins it around its long axis like a real
-- egg. Its body is as wide as the ball and centred on it: it neither sinks into the path nor floats, and the rider
-- stands on its middle. Anything that would reach past the ball while it spins (the Celestial egg's wings) stays off.
function EggLook.Dress(ball, world)
	local R = ball.Size.X / 2
	local def = Config.Worlds[world]
	local eggs = RS:FindFirstChild("Models") and RS.Models:FindFirstChild("Eggs")
	local look = eggs and eggs:FindFirstChild(def.EggModel)
	if look then
		local m = look:Clone()
		local body = m.PrimaryPart
		local half = math.max(body.Size.X, body.Size.Z) / 2
		for _, q in ipairs(m:GetDescendants()) do
			if q:IsA("BasePart") and q ~= body then -- an egg's parts share the body's axes
				local o = body.CFrame:PointToObjectSpace(q.Position)
				if Vector2.new(o.X, o.Z).Magnitude + math.max(q.Size.X, q.Size.Z) / 2 > MAX_REACH * half then q:Destroy() end
			end
		end
		m:ScaleTo(m:GetScale() * R / half)
		m:PivotTo(CFrame.new(ball.Position) * LAY * body.CFrame:ToObjectSpace(m:GetPivot()))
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
end

-- where a line from the shell's centre along dir meets it (the body's own collision shape, so an egg or the ball)
local shellParams = RaycastParams.new()
shellParams.FilterType = Enum.RaycastFilterType.Include
local function shell(body, dir)
	local far = body.Size.Magnitude
	shellParams.FilterDescendantsInstances = { body }
	local could = body.CanQuery
	body.CanQuery = true
	local hit = workspace:Raycast(body.Position + dir * far, -dir * far, shellParams)
	body.CanQuery = could
	return hit and hit.Position or body.Position + dir * body.Size.X / 2
end

function EggLook.Crack(ball, stage)
	-- each stage adds a few zigzag cracks on the shell: the egg's body, or the ball itself when it wears spots
	local egg = ball:FindFirstChildWhichIsA("Model")
	local body = egg and egg.PrimaryPart or ball
	for c = 1, 2 + stage do
		local dir = rng:NextUnitVector()
		local tangent = dir:Cross(Vector3.yAxis).Magnitude > 0.1 and dir:Cross(Vector3.yAxis).Unit or dir:Cross(Vector3.xAxis).Unit
		local p = shell(body, dir)
		for s = 1, 3 do
			local turn = CFrame.fromAxisAngle(dir, (s % 2 == 0 and 1 or -1) * math.rad(40))
			local q = shell(body, (p + turn:VectorToWorldSpace(tangent) * 1.5 - body.Position).Unit)
			local mid = (p + q) / 2
			local seg = Instance.new("Part")
			seg.Name = "Crack"; seg.Size = Vector3.new(0.18, 0.18, (q - p).Magnitude + 0.1); seg.Color = Color3.fromRGB(40, 25, 15)
			seg.Material = Enum.Material.SmoothPlastic; seg.CanCollide = false; seg.CanTouch = false; seg.CanQuery = false
			seg.Massless = true
			seg.CFrame = CFrame.lookAt(mid + (mid - body.Position).Unit * 0.05, q) -- a hair out, so the chord stays on top
			weldTo(ball, seg)
			seg.Parent = ball
			p = q
		end
	end
end

return EggLook
