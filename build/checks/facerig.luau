-- Face rig on a real brainrot (Visuals.FaceRig / AnimateFace / ResetFace): it animates the face, writes a part's Size
-- only when it changes, never throws pupils off when the eye whites haven't streamed in, and a reset puts every
-- face part back exactly. Run in edit mode with tools/check.py.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
for _, n in { "Config", "Util", "BrainrotVisuals" } do RS[n]:Clone().Parent = tmp end
local Visuals = require(tmp.BrainrotVisuals)
tmp:Destroy()
for _, f in { "FaceRig", "AnimateFace", "ResetFace" } do
	if type(Visuals[f]) ~= "function" then return "FAIL Visuals." .. f .. " is missing" end
end

local m = Visuals.Create("Toastino Saltellino")
local rig = Visuals.FaceRig(m)
if #rig.parts < 4 then m:Destroy(); return "FAIL the toast's face rig has only " .. #rig.parts .. " parts" end
local base = {}
for _, f in ipairs(rig.parts) do base[f.part] = f.part.Size end

-- a blink squashes the eyes; the same pose twice writes nothing the second time
local blinkT
for i = 0, 400 do if Visuals.FacePose(i * 0.01, 1).blink < 0.3 then blinkT = i * 0.01; break end end
local w1 = Visuals.AnimateFace(rig, blinkT, 1)
local w2 = Visuals.AnimateFace(rig, blinkT, 1)
local squashed = false
for _, f in ipairs(rig.parts) do
	if f.kind == "eye" and f.part.Size[f.axis] < base[f.part][f.axis] * 0.5 then squashed = true end
end
if not squashed then m:Destroy(); return "FAIL a blink didn't squash the eyes" end
if w1 == 0 or w2 ~= 0 then m:Destroy(); return ("FAIL Size writes: %d then %d (want some, then none)"):format(w1, w2) end

-- reset: every face part back to its size, every face motor back to rest
Visuals.ResetFace(rig)
for _, f in ipairs(rig.parts) do
	if f.part.Size ~= base[f.part] or f.mo.Transform ~= CFrame.identity then m:Destroy(); return "FAIL ResetFace left " .. f.part.Name .. " moved" end
end
m:Destroy()

-- a face whose eye whites haven't arrived yet: pupils stay put on a blink
local m2 = Visuals.Create("Toastino Saltellino")
for _, p in m2:GetDescendants() do if p:IsA("BasePart") and p.Name:match("^EyeWhite") then p:Destroy() end end
local rig2 = Visuals.FaceRig(m2)
Visuals.AnimateFace(rig2, blinkT, 1)
for _, f in ipairs(rig2.parts) do
	if f.kind == "pupil" and f.mo.Transform.Position.Magnitude > 1 then
		m2:Destroy(); return ("FAIL without eye whites the pupils jump %.1f studs"):format(f.mo.Transform.Position.Magnitude)
	end
end
m2:Destroy()
return ("PASS face rig: blink squashes, %d Size writes then none, reset restores, no eye whites no jump"):format(w1)
