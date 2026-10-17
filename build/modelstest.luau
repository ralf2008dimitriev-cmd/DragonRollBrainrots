-- models.luau in a sandbox (its own Workspace and ReplicatedStorage, so the real templates are never touched):
-- an import that lands a single MeshPart straight under Workspace keeps that part in its template.
local realRS = game:GetService("ReplicatedStorage")
local fakeWS, fakeRS = Instance.new("Folder"), Instance.new("Folder")
realRS.ModelPalette:Clone().Parent = fakeRS
realRS.Config:Clone().Parent = fakeRS
local lone = Instance.new("MeshPart")
lone.Name = "Egg_Grassy__Body"; lone.Parent = fakeWS
local realGame = game
local sandbox = { GetService = function(_, name) return name == "ReplicatedStorage" and fakeRS or realGame:GetService(name) end }
local ok, report = pcall(function(workspace, game)
--@include build/models.luau
end, fakeWS, sandbox)
local template = fakeRS:FindFirstChild("Models") and fakeRS.Models:FindFirstChild("Eggs") and fakeRS.Models.Eggs:FindFirstChild("Egg_Grassy")
local kept = template and template:FindFirstChildWhichIsA("BasePart", true)
fakeWS:Destroy(); fakeRS:Destroy()
if not ok then return "FAIL models.luau errored: " .. tostring(report) end
if not kept then return "FAIL a lone imported MeshPart was destroyed with its container (template empty)" end
return "PASS a lone imported MeshPart stays in its template"
