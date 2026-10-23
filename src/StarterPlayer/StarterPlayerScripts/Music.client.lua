-- Music: each area's own track and background sound follow you (Config.Themes[k].Music and .Ambience; Config.HubMusic
-- around the base), crossfading over 2 s when you cross into another area, with a magic burst the first time you
-- reach each area further up the mountain. The Music switch in Settings fades the tracks out and back in; the Sound
-- Effects switch silences the ambience and the map's own looping sounds (tagged "WorldSound" by build/map.luau).
-- Studio only: build/checks/music.luau reads what's playing through DevSound.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Util = require(RS:WaitForChild("Util"))
local UI = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local MUSIC, AMBIENCE, FADE = 0.35, 0.3, TweenInfo.new(2)
local channels = {} -- music / ambience: the id playing, and one looping Sound per id heard so far
local function channel(name, volume, allowed)
	local c = { sounds = {}, volume = volume, allowed = allowed }
	channels[name] = c
	return c
end
local music = channel("music", MUSIC, function() return UI.Settings.Music end)
local ambience = channel("ambience", AMBIENCE, function() return UI.Settings.Sounds end)

-- fade the channel over to `id` (nil = silence), or just to its volume or to silence if its switch changed
local function play(c, id)
	c.id = id
	for sid, s in pairs(c.sounds) do
		if sid ~= id then TweenService:Create(s, FADE, { Volume = 0 }):Play() end
	end
	if not id then return end
	local s = c.sounds[id]
	if not s then
		s = Instance.new("Sound")
		s.SoundId = id; s.Looped = true; s.Volume = 0; s.Parent = SoundService
		c.sounds[id] = s
	end
	if not s.IsPlaying then s:Play() end
	TweenService:Create(s, FADE, { Volume = c.allowed() and c.volume or 0 }):Play()
end

local area, highest = -1, 0
local function where()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return Util.WorldAt(root and root.Position or workspace.CurrentCamera.Focus.Position)
end
local function update()
	local k = where()
	if k == area then return end
	area = k
	local theme = Config.Themes[k]
	play(music, theme and theme.Music or Config.HubMusic)
	play(ambience, theme and theme.Ambience)
	if k > highest then
		if highest > 0 or k > 1 then UI.Sound("Area", 0.6) end -- (not for stepping onto the first stretch)
		highest = k
	end
end

-- the map's own loops (falls, lava pools, fires) go quiet with the Sound Effects switch
local function worldSound(s) s.Volume = UI.Settings.Sounds and (s:GetAttribute("Volume") or s.Volume) or 0 end
for _, s in ipairs(CS:GetTagged("WorldSound")) do worldSound(s) end
CS:GetInstanceAddedSignal("WorldSound"):Connect(worldSound)

UI.SettingsChanged.Event:Connect(function(key)
	if key == "Music" then play(music, music.id)
	elseif key == "Sounds" then
		play(ambience, ambience.id)
		for _, s in ipairs(CS:GetTagged("WorldSound")) do worldSound(s) end
	end
end)

local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.25 then return end
	acc = 0
	update()
end)

if RunService:IsStudio() then
	task.spawn(function()
		local probe = RS:WaitForChild("Net"):WaitForChild("DevSound", 10)
		if not probe then return end
		probe.OnClientInvoke = function()
			local report = { area = area }
			for name, c in pairs(channels) do
				local s = c.id and c.sounds[c.id]
				report[name] = s and { id = c.id, playing = s.IsPlaying, loaded = s.IsLoaded, length = s.TimeLength, volume = s.Volume } or false
			end
			return report
		end
	end)
end
