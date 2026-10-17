-- Rolling egg look (EggLook), for every world and egg size: the themed egg lies on its side across the path and spins
-- around its long axis as the ball rolls downhill, like a real egg. Its body is as wide as the ball and centred on it,
-- so it neither sinks into the path nor floats inside the ball, and nothing on it reaches past the ball while it spins
-- (no cuts through the path or the rider). Cracks sit on the egg's shell. Edit mode; test balls float far above the map.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
RS.Config:Clone().Parent = tmp
local Config = require(tmp.Config)
tmp:Destroy()
local EggLook = require(game:GetService("ServerScriptService").Game.EggLook:Clone())

local failure
local function check(name, ok, detail)
	if not ok and not failure then failure = ("FAIL %s: %s"):format(name, tostring(detail)) end
end
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
-- how far a point is from the egg's shell, along the line from the body's centre
local function offShell(body, point)
	local dir = (point - body.Position).Unit
	local far = body.Size.Magnitude
	rayParams.FilterDescendantsInstances = { body }
	body.CanQuery = true
	local hit = workspace:Raycast(body.Position + dir * far, -dir * far, rayParams)
	body.CanQuery = false
	return hit and (point - hit.Position).Magnitude or math.huge
end

for w, world in ipairs(Config.Worlds) do
	for size, def in pairs(Config.EggSizes) do
		local R = def.BallSize / 2
		local name = world.EggModel .. " " .. size
		local ball = Instance.new("Part")
		ball.Shape = Enum.PartType.Ball; ball.Size = Vector3.one * R * 2; ball.Anchored = true; ball.CanCollide = false
		ball.CFrame = CFrame.new(0, 1000, 0); ball.Parent = workspace
		EggLook.Dress(ball, w)
		local egg = ball:FindFirstChildWhichIsA("Model")
		local body = egg and egg.PrimaryPart
		check("egg model", body ~= nil, name)
		if body then
			local a = body.CFrame.UpVector -- the egg's long axis
			local off = (body.Position - ball.Position).Magnitude
			check("centred", off < 0.15, ("%s body %.2f off the ball's centre"):format(name, off))
			local width = math.max(body.Size.X, body.Size.Z)
			check("as wide as the ball", math.abs(width - 2 * R) < 0.06 * R, ("%s body %.2f wide, ball %g"):format(name, width, 2 * R))
			check("lies across the path", math.abs(a.X) > 0.99, ("%s long axis %s"):format(name, tostring(a)))
			for _, q in ipairs(egg:GetDescendants()) do
				if q:IsA("BasePart") then
					local o = q.Position - ball.Position
					local reach = (o - a * o:Dot(a)).Magnitude + math.max(q.Size.X, q.Size.Z) / 2
					check("nothing reaches past the spinning ball", reach <= 1.2 * R, ("%s %s reaches %.2f, ball radius %g"):format(name, q.Name, reach, R))
				end
			end
			EggLook.Crack(ball, 3)
			for _, c in ipairs(ball:GetDescendants()) do
				if c.Name == "Crack" then
					local d = offShell(body, c.Position)
					check("cracks on the shell", d < 0.3, ("%s crack %.2f off the shell"):format(name, d))
				end
			end
		end
		ball:Destroy()
	end
end
return failure or "PASS rolling eggs lie across the path, as wide as the ball and centred, nothing past the ball, cracks on the shell"
