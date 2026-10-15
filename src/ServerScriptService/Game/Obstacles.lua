-- Obstacles: animates rolling boulders on the server
-- (the egg is server physics, so the obstacles it hits must move on the server too).
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Obstacles = {}

function Obstacles.Start()
	local t = 0
	RunService.Heartbeat:Connect(function(dt)
		t += dt
		for _, b in ipairs(CS:GetTagged("Slider")) do
			local x = b:GetAttribute("Range") * math.sin(t * b:GetAttribute("Freq") + b:GetAttribute("Phase"))
			b.CFrame = b:GetAttribute("BaseCF") * CFrame.new(x, 0, 0) * CFrame.Angles(0, 0, -x / (b.Size.X / 2))
		end
	end)
end

return Obstacles
