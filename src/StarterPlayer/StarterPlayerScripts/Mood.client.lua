-- Mood: the map's one lighting look (Config.HubMood), applied once on the client.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))

-- reuse the place's own effects; only create one that is missing
local function effect(class)
	local e = Lighting:FindFirstChildOfClass(class)
	if not e then e = Instance.new(class); e.Parent = Lighting end
	return e
end
local atmosphere, bloom, grade = effect("Atmosphere"), effect("BloomEffect"), effect("ColorCorrectionEffect")
local info = TweenInfo.new(1.5, Enum.EasingStyle.Sine)

local function apply(m)
	TweenService:Create(Lighting, info, { ClockTime = m.ClockTime, Brightness = m.Brightness, OutdoorAmbient = m.OutdoorAmbient }):Play()
	TweenService:Create(atmosphere, info, { Color = m.AtmosphereColor, Decay = m.Decay, Density = m.Density, Haze = m.Haze, Glare = m.Glare }):Play()
	TweenService:Create(grade, info, { TintColor = m.TintColor, Saturation = m.Saturation, Contrast = m.Contrast }):Play()
	TweenService:Create(bloom, info, { Intensity = m.Bloom }):Play()
end

apply(Config.HubMood) -- one look everywhere: the areas have no filters of their own
