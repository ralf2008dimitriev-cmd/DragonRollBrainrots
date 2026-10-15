-- Mood: per-level lighting. Tweens Lighting to the mood of the level the camera is in (Config.Themes[k].Mood),
-- or to Config.HubMood off the mountain. Runs on the client, so every player sees the mood of their own spot.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Util = require(RS:WaitForChild("Util"))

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

local current
while true do
	local cam = workspace.CurrentCamera
	-- the roll camera is Scriptable and never moves Focus, so follow the camera itself while rolling
	local pos = cam.CameraType == Enum.CameraType.Scriptable and cam.CFrame.Position or cam.Focus.Position
	local k = Util.WorldAt(pos)
	if k ~= current then
		current = k
		apply(k == 0 and Config.HubMood or Config.Themes[k].Mood)
	end
	task.wait(0.25)
end
