-- The voxel brainrots are in: every Config brainrot has a template with the sticker face (EyeWhite, EyePupil and
-- a Mouth) on Face_ motors, the Head joint, the galaxy cow's Ring joint, and about its old height
-- (within 25% of the smooth models' heights, recorded before the import). Run in edit mode with tools/check.py.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
RS.Config:Clone().Parent = tmp
local Config = require(tmp.Config)
tmp:Destroy()

local OLD = { ["Anguria Gorilla"] = 8.43, ["Bananita Ballerina"] = 7.28, ["Bombardone Pizzicone"] = 9.40, ["Coccodrillo Aeroplano"] = 6.62,
	["Elefantino Cactusino"] = 9.38, ["Espressino Ninjino"] = 6.15, ["Frigorifero Camminero"] = 5.99, ["Gattino Lavatrice"] = 6.32,
	["Giraffa Spaghettona"] = 13.33, ["Imperatore Lasagnone"] = 13.19, ["Leone Lampadina"] = 10.26, ["Mucca Galattica Spaziale"] = 12.59,
	["Patatino Pensierino"] = 6.14, ["Pinguino Pizzaiolo"] = 7.12, ["Polpo Telefono"] = 6.71, ["Re Tungolo Mazzone"] = 13.61,
	["Rinoceronte Tostapane"] = 6.82, ["Sardinello Scarpetto"] = 4.42, ["Squalo Ciabatta"] = 6.86, ["Tartaruga Razzo"] = 9.70,
	["Toastino Saltellino"] = 5.44 }

for _, def in ipairs(Config.Brainrots) do
	local m = RS.Brainrots:FindFirstChild(def.Name)
	if not m then return "FAIL no template for " .. def.Name end
	local joints = m:FindFirstChild("Joints")
	if not (joints and joints:FindFirstChild("Head")) then return "FAIL " .. def.Name .. " has no Head joint" end
	local face = {}
	for _, mo in ipairs(joints:GetChildren()) do
		if mo:IsA("Motor6D") and mo.Name:sub(1, 5) == "Face_" and mo.Part1 then face[mo.Part1.Name:match("^%a+")] = true end
	end
	for _, need in ipairs({ "EyeWhite", "EyePupil", "Mouth" }) do -- sleepy eyes have no shine
		if not face[need] then return ("FAIL %s has no %s on a Face_ motor"):format(def.Name, need) end
	end
	-- streaming must deliver a brainrot whole, or the face animation rigs half a face
	if m.ModelStreamingMode ~= Enum.ModelStreamingMode.Atomic then return "FAIL " .. def.Name .. " streams in pieces (ModelStreamingMode not Atomic)" end
	if def.Look == "GalaxyCow" and not joints:FindFirstChild("Ring") then return "FAIL the galaxy cow has no Ring joint" end
	local _, s = m:GetBoundingBox()
	local old = OLD[def.Name]
	if math.abs(s.Y - old) > old * 0.25 then return ("FAIL %s is %.1f tall, was %.1f"):format(def.Name, s.Y, old) end
end
return ("PASS all %d voxel brainrots: sticker faces on Face_ motors, joints, heights within 25%%"):format(#Config.Brainrots)
