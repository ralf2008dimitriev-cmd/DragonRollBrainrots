-- models.luau in a sandbox (its own Workspace and ReplicatedStorage, so the real templates are never touched):
-- an import that lands a single MeshPart straight under Workspace keeps that part in its template, and an Epic
-- brainrot whose rarity has no SparkleSize still gets its sparkles (default size 0.5).
local realRS = game:GetService("ReplicatedStorage")
local fakeWS, fakeRS = Instance.new("Folder"), Instance.new("Folder")
realRS.ModelPalette:Clone().Parent = fakeRS
realRS.Config:Clone().Parent = fakeRS
realRS.Util:Clone().Parent = fakeRS
realRS.BrainrotVisuals:Clone().Parent = fakeRS
Instance.new("Folder", fakeRS).Name = "Brainrots"
local lone = Instance.new("MeshPart")
lone.Name = "Egg_Grassy__Body"; lone.Parent = fakeWS
local cfg = fakeRS.Config
cfg.Source = cfg.Source:gsub("(Epic%s*=%s*{[^}]-)SparkleSize = [%d%.]+,%s*", "%1")
local epic = Instance.new("MeshPart")
epic.Name = "Brainrot_PlaneCroc__Body-Skin_468c3c"; epic.Parent = fakeWS
local pupil = Instance.new("MeshPart")
pupil.Name = "Brainrot_PlaneCroc__Head-EyePupil"; pupil.Parent = fakeWS
local realGame = game
local sandbox = { GetService = function(_, name) return name == "ReplicatedStorage" and fakeRS or realGame:GetService(name) end }
local ok, report = pcall(function(workspace, game)
--@include build/models.luau
end, fakeWS, sandbox)
local template = fakeRS:FindFirstChild("Models") and fakeRS.Models:FindFirstChild("Eggs") and fakeRS.Models.Eggs:FindFirstChild("Egg_Grassy")
local kept = template and template:FindFirstChildWhichIsA("BasePart", true)
local croc = fakeRS:FindFirstChild("Brainrots") and fakeRS.Brainrots:FindFirstChild("Coccodrillo Aeroplano")
local aura = croc and croc:FindFirstChild("RarityAura", true)
local stripped = not cfg.Source:match("Epic%s*=%s*{[^}]-SparkleSize")
local faceMotor = croc and croc.Joints:FindFirstChild("Face_EyePupil")
local faceOk = faceMotor and faceMotor:IsA("Motor6D") and faceMotor.Part1 and faceMotor.Part1.Name == "EyePupil"
	and not faceMotor.Part1:FindFirstChildOfClass("WeldConstraint")
fakeWS:Destroy(); fakeRS:Destroy()
if not ok then return "FAIL models.luau errored: " .. tostring(report) end
if not kept then return "FAIL a lone imported MeshPart was destroyed with its container (template empty)" end
if not stripped then return "FAIL test setup: Epic still has SparkleSize" end
if not aura then return "FAIL Epic brainrot without SparkleSize got no RarityAura" end
-- ScaleTo scales emitters with the model, so the default 0.5 arrives multiplied by the Epic model scale
local RC = require(realRS.Config:Clone())
local want = 0.5 * RC.BrainrotBaseScale * RC.Rarities.Epic.Scale
if math.abs(aura.Size.Keypoints[1].Value - want) > 1e-3 then return ("FAIL missing SparkleSize should default to 0.5 (%.3f scaled), got %.3f"):format(want, aura.Size.Keypoints[1].Value) end
if not faceOk then return "FAIL face part EyePupil is not on its own Motor6D (Joints.Face_EyePupil)" end
return "PASS a lone imported MeshPart stays in its template; rarity without SparkleSize ok; face parts on Face_ motors"
