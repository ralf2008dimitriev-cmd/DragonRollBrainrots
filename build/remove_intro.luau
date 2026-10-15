local s = game.StarterPlayer.StarterPlayerScripts:FindFirstChild("Intro")
if s then s:Destroy() end
return "intro removed: " .. tostring(game.StarterPlayer.StarterPlayerScripts:FindFirstChild("Intro") == nil)
