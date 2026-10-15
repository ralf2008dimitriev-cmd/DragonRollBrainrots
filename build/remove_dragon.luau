-- Moves every dragon piece into ServerStorage.RemovedDragon (nothing there runs or replicates). Delete that folder later if happy.
local SS = game:GetService("ServerStorage")
local bin = SS:FindFirstChild("RemovedDragon") or Instance.new("Folder")
bin.Name = "RemovedDragon"; bin.Parent = SS
local moved = {}
for _, inst in ipairs({
	workspace:FindFirstChild("BlockyDragon"), workspace:FindFirstChild("DragonShowcase"),
	game.ServerScriptService:FindFirstChild("DragonMorph"), game.ServerScriptService:FindFirstChild("ShowcaseMotion"),
	game.ServerScriptService:FindFirstChild("BlockyDragonFire"),
	game.StarterPlayer.StarterPlayerScripts:FindFirstChild("DragonAnimator"), game.StarterPlayer.StarterPlayerScripts:FindFirstChild("BlockyDragonAnimator"),
	game.ReplicatedStorage:FindFirstChild("DragonBreath"), SS:FindFirstChild("BlockyDragon"), SS:FindFirstChild("CreationDragon"),
}) do
	if inst then
		if inst:IsA("BaseScript") then inst.Enabled = false end
		inst.Parent = bin
		table.insert(moved, inst.Name)
	end
end
return "moved: " .. table.concat(moved, ", ")
