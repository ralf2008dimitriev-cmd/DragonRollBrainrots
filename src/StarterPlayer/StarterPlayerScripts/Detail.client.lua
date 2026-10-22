-- Detail: what the Settings "High Detail" switch changes on this client (phones and tablets start on low, UIKit).
-- Low hides the stud pattern on models and thins out the map's decorative particles; the falls then animate only near
-- you (Falls.client.lua). Parts that stream in later get the same treatment.
local UI = require(script.Parent:WaitForChild("UIKit"))

local function apply(d)
	local low = not UI.Settings.Detail
	if d:IsA("Texture") and d.Name == "Studs" then
		local shown = d:GetAttribute("Shown")
		if not shown then shown = d.Transparency; d:SetAttribute("Shown", shown) end
		d.Transparency = low and 1 or shown
	elseif d:IsA("ParticleEmitter") and workspace:FindFirstChild("Map") and d:IsDescendantOf(workspace.Map) then
		local full = d:GetAttribute("FullRate")
		if not full then full = d.Rate; d:SetAttribute("FullRate", full) end
		d.Rate = low and full * 0.35 or full
	end
end
local function applyAll()
	for _, d in ipairs(workspace:GetDescendants()) do apply(d) end
end
workspace.DescendantAdded:Connect(apply)
UI.SettingsChanged.Event:Connect(function(key) if key == "Detail" then applyAll() end end)
applyAll()
