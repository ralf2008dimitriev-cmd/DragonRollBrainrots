-- Audio check (edit mode): every sound the game uses (Config.HubMusic, each area's Music and Ambience, Config.Sounds)
-- loads in Studio for this place and has a length; music runs at least a minute, so it doesn't loop too soon.
-- Loading takes a while, so the first run starts it in the background and answers WAIT (tools/check.py asks again).
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local status = SS:GetAttribute("AudioCheck")
if status and not status:match("^WAIT") then
	SS:SetAttribute("AudioCheck", nil)
	return status
end
if status then return status end
local tmp = Instance.new("Folder")
RS.Config:Clone().Parent = tmp
local Config = require(tmp.Config)
tmp:Destroy()
local want = { HubMusic = Config.HubMusic }
for k, t in ipairs(Config.Themes) do
	want["Music" .. k] = t.Music
	if t.Ambience then want["Ambience" .. k] = t.Ambience end
end
for name, id in pairs(Config.Sounds) do want[name] = id end
SS:SetAttribute("AudioCheck", "WAIT loading")
task.spawn(function()
	local holder = Instance.new("Folder"); holder.Name = "AudioCheck"; holder.Parent = game:GetService("SoundService")
	local sounds = {}
	for name, id in pairs(want) do
		local s = Instance.new("Sound"); s.Name = name; s.SoundId = id; s.Parent = holder
		table.insert(sounds, s)
	end
	local failed = {}
	game:GetService("ContentProvider"):PreloadAsync(sounds, function(id, fetch)
		if fetch ~= Enum.AssetFetchStatus.Success then table.insert(failed, id .. " " .. fetch.Name) end
	end)
	local t0 = os.clock()
	while os.clock() - t0 < 20 do -- the length arrives a moment after the fetch
		local all = true
		for _, s in ipairs(sounds) do all = all and s.TimeLength > 0 end
		if all then break end
		task.wait(0.5)
	end
	local short = {}
	for _, s in ipairs(sounds) do
		if s.TimeLength <= 0 then table.insert(failed, s.Name .. " has no length")
		elseif (s.Name:match("^Music") or s.Name == "HubMusic") and s.TimeLength < 60 then table.insert(short, s.Name) end
	end
	holder:Destroy()
	local n = #sounds
	if #failed > 0 then SS:SetAttribute("AudioCheck", ("FAIL %d of %d sounds: %s"):format(#failed, n, table.concat(failed, "; ")))
	elseif #short > 0 then SS:SetAttribute("AudioCheck", "FAIL music under a minute: " .. table.concat(short, ", "))
	else SS:SetAttribute("AudioCheck", ("PASS all %d sounds load (music, ambience, effects, map loops)"):format(n)) end
end)
return "WAIT loading"
