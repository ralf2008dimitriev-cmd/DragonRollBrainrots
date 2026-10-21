-- Mutations leave faces alone: in every mutation, each face part (Visuals.IsFace: eyes, brows, mouth, teeth,
-- tongue, cheeks) keeps the template's colour and material. Run in edit mode with tools/check.py.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
for _, n in { "Config", "Util", "BrainrotVisuals" } do RS[n]:Clone().Parent = tmp end
local Config = require(tmp.Config)
local Visuals = require(tmp.BrainrotVisuals)
tmp:Destroy()
if type(Visuals.IsFace) ~= "function" then return "FAIL Visuals.IsFace is missing" end

local NAME = "Toastino Saltellino"
local template = RS.Brainrots[NAME]
local function key(p, model) -- name plus offset from the model pivot: tells same-named parts apart
	local o = model:GetPivot():PointToObjectSpace(p.Position)
	return ("%s@%.2f,%.2f,%.2f"):format(p.Name, o.X, o.Y, o.Z)
end
local want, faces = {}, 0
for _, p in template:GetDescendants() do
	if p:IsA("BasePart") and Visuals.IsFace(p) then want[key(p, template)] = p; faces += 1 end
end
if faces == 0 then return "FAIL " .. NAME .. " has no face parts" end
for _, m in Config.Mutations do
	local model = Visuals.Create(NAME, m.Name)
	for _, p in model:GetDescendants() do
		local t = p:IsA("BasePart") and Visuals.IsFace(p) and want[key(p, model)]
		if t and (t.Color ~= p.Color or t.Material ~= p.Material) then
			model:Destroy()
			return ("FAIL %s turned %s's %s from %s to %s"):format(m.Name, NAME, p.Name, tostring(t.Color), tostring(p.Color))
		end
	end
	model:Destroy()
end
return ("PASS faces keep their colours in all %d mutations (%d face parts)"):format(#Config.Mutations, faces)
