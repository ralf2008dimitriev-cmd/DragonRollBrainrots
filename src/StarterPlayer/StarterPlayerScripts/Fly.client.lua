-- Fly: press F to fly and F again to land (only if the server set CanFly: the owner, or anyone testing in Studio).
-- Steer with WASD or the thumbstick toward where the camera looks; Config.Fly keys climb and sink. Riding an egg ends it.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local UI = require(script.Parent:WaitForChild("UIKit"))
local Fly = require(game:GetService("ReplicatedStorage"):WaitForChild("Config")).Fly

local player = Players.LocalPlayer
local KEYS = { [Enum.KeyCode.W] = Vector3.new(0, 0, -1), [Enum.KeyCode.S] = Vector3.new(0, 0, 1),
	[Enum.KeyCode.A] = Vector3.new(-1, 0, 0), [Enum.KeyCode.D] = Vector3.new(1, 0, 0) }
local flying -- { hum, root, att, lv, ao } while in the air
local testClimb = false -- Studio checks can't press Space
local function held(keys) for _, k in ipairs(keys) do if UIS:IsKeyDown(k) then return true end end return false end

local function land()
	if not flying then return end
	for _, x in ipairs({ flying.lv, flying.ao, flying.att }) do x:Destroy() end
	if flying.hum.Parent then flying.hum.PlatformStand = false end
	flying = nil
end

local function takeOff()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root and hum.Health > 0) or hum.PlatformStand then return end -- PlatformStand: riding an egg
	local att = Instance.new("Attachment"); att.Name = "FlyAttachment"; att.Parent = root
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att; lv.RelativeTo = Enum.ActuatorRelativeTo.World; lv.MaxForce = math.huge; lv.VectorVelocity = Vector3.zero
	lv.Parent = root
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment; ao.Attachment0 = att; ao.Responsiveness = 30; ao.MaxTorque = math.huge
	ao.CFrame = root.CFrame.Rotation; ao.Parent = root
	hum.PlatformStand = true
	flying = { hum = hum, root = root, att = att, lv = lv, ao = ao }
end

CAS:BindAction("Fly", function(_, state)
	if state ~= Enum.UserInputState.Begin or not player:GetAttribute("CanFly") then return Enum.ContextActionResult.Pass end
	if flying then land(); UI.Toast("Landed", UI.Colors.Blue) else takeOff(); if flying then UI.Toast("Flying ✈  (F to land)", UI.Colors.Blue) end end
	return Enum.ContextActionResult.Sink
end, false, Fly.Toggle)

RunService.Heartbeat:Connect(function() -- physics rate, so flying works even when the window isn't drawing
	if not flying then return end
	if not flying.root.Parent or flying.root:FindFirstChild("RideAttachment") then return land() end -- died or grabbed an egg
	local cam = workspace.CurrentCamera.CFrame
	-- the humanoid's move direction covers keyboard, thumbstick and gamepad; WASD straight from the keys as a fallback
	local dir = flying.hum.MoveDirection
	if dir.Magnitude < 0.01 then
		local move = Vector3.zero
		for key, v in pairs(KEYS) do if UIS:IsKeyDown(key) then move += v end end
		dir = cam.RightVector * move.X - cam.LookVector * move.Z
	end
	if testClimb or held(Fly.Up) then dir += Vector3.yAxis end
	if held(Fly.Down) then dir -= Vector3.yAxis end
	flying.lv.VectorVelocity = dir.Magnitude > 0 and dir.Unit * Fly.Speed or Vector3.zero
	local flat = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z)
	if flat.Magnitude > 0.01 then flying.ao.CFrame = CFrame.lookAt(Vector3.zero, flat) end
end)
player.CharacterAdded:Connect(function() flying = nil end)

-- Studio only: build/checks/fly.luau takes off, climbs, hovers and lands through DevHook "fly"
if RunService:IsStudio() then
	local devFly = game:GetService("ReplicatedStorage"):WaitForChild("Net"):WaitForChild("DevFly", 10)
	if devFly then
		devFly.OnClientEvent:Connect(function(on, climb)
			if on and not flying then takeOff() elseif not on then land() end
			testClimb = on and climb or false
		end)
	end
end
