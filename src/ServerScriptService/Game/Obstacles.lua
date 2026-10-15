-- Obstacles: animates spinning bars, swinging axes and rolling boulders on the server
-- (the egg is server physics, so the obstacles it hits must move on the server too).
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Obstacles = {}

function Obstacles.Start()
	local t = 0
	RunService.Heartbeat:Connect(function(dt)
		t += dt
		for _, bar in ipairs(CS:GetTagged("Spinner")) do
			bar.CFrame = bar:GetAttribute("BaseCF") * CFrame.Angles(0, t * bar:GetAttribute("SpinSpeed"), 0)
		end
		for _, axe in ipairs(CS:GetTagged("Swinger")) do
			local a = axe:GetAttribute("Amp") * math.sin(t * axe:GetAttribute("Freq") + axe:GetAttribute("Phase"))
			axe:PivotTo(axe:GetAttribute("BaseCF") * CFrame.Angles(0, 0, a))
		end
		for _, b in ipairs(CS:GetTagged("Slider")) do
			local x = b:GetAttribute("Range") * math.sin(t * b:GetAttribute("Freq") + b:GetAttribute("Phase"))
			b.CFrame = b:GetAttribute("BaseCF") * CFrame.new(x, 0, 0) * CFrame.Angles(0, 0, -x / (b.Size.X / 2))
		end
	end)
end

return Obstacles
