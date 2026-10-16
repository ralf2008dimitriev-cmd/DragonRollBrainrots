-- Edit-mode: turn the Blender models brought in with Studio's Import 3D into game templates.
-- Finds every MeshPart named "<Model>__<Region>" anywhere outside Map/Plots (the importer's own grouping doesn't
-- matter), regroups them into one Model per <Model>, renames each part to its region, paints it from ModelPalette
-- (Neon / Glass as in Blender), makes it visual only, puts the pivot at the bottom centre, fixes the import scale
-- (measured on the Grassy egg, which Blender made 2.6 studs tall) and files it under ReplicatedStorage.Models
-- (Eggs, Props, Brainrots). Re-running replaces templates of the same name. Then re-run build/map.luau.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
RS.ModelPalette:Clone().Parent = tmp
local Palette = require(tmp.ModelPalette)
tmp:Destroy()

local models = RS:FindFirstChild("Models") or Instance.new("Folder")
models.Name = "Models"; models.Parent = RS
local function bucket(name)
	local f = models:FindFirstChild(name) or Instance.new("Folder")
	f.Name = name; f.Parent = models
	return f
end
local function category(modelName)
	if modelName:match("^Egg_") then return "Eggs" end
	if modelName:match("^Brainrot_") then return "Brainrots" end
	return "Props"
end

-- collect imported meshes by model
local groups, containers = {}, {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("MeshPart") and d.Name:find("__", 1, true) and not d:FindFirstAncestor("Map") and not d:FindFirstAncestor("Plots") then
		local model, region = d.Name:match("^(.-)__(.+)$")
		groups[model] = groups[model] or {}
		table.insert(groups[model], { part = d, region = region })
		local top = d
		while top.Parent ~= workspace do top = top.Parent end
		containers[top] = true
	end
end
if next(groups) == nil then return "nothing imported: no MeshPart named <Model>__<Region> in Workspace" end

-- the import scale, from the Grassy egg's body (2.6 studs tall in Blender); 1 when that egg isn't in this import
local fix = 1
for _, e in ipairs(groups.Egg_Grassy or {}) do
	if e.region == "Body" then fix = 2.6 / e.part.Size.Y end
end

local report = {}
for name, parts in pairs(groups) do
	local m = Instance.new("Model"); m.Name = name
	local colours = Palette[name] or {}
	for _, e in ipairs(parts) do
		local p = e.part
		p.Name = e.region
		p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false
		p.CastShadow = true
		local c = colours[e.region]
		if c then
			p.Color = Color3.fromRGB(c[1], c[2], c[3])
			p.Material = c.Neon and Enum.Material.Neon or c.Glass and Enum.Material.Glass or Enum.Material.SmoothPlastic
			p.Transparency = c.Glass and 0.35 or 0
		end
		local sa = p:FindFirstChildOfClass("SurfaceAppearance")
		if sa then sa:Destroy() end -- colour comes from the palette
		p.TextureID = ""
		p.Parent = m
	end
	m.PrimaryPart = m:FindFirstChild("Body") or m:FindFirstChild("Rock") or m:FindFirstChild("Frame") or m:FindFirstChild("Base")
		or m:FindFirstChild("Trunk") or m:FindFirstChild("Counter") or m:FindFirstChild("Bark") or m:FindFirstChildWhichIsA("BasePart")
	if fix ~= 1 then m:ScaleTo(m:GetScale() * fix) end
	local cf, size = m:GetBoundingBox()
	m.WorldPivot = CFrame.new(cf.Position - Vector3.new(0, size.Y / 2, 0))
	m:PivotTo(CFrame.new())
	local folder = bucket(category(name))
	local old = folder:FindFirstChild(name)
	if old then old:Destroy() end
	m.Parent = folder
	table.insert(report, ("%s %.1fx%.1fx%.1f (%d meshes)"):format(name, size.X, size.Y, size.Z, #parts))
end
for top in pairs(containers) do
	if #top:GetDescendants() == 0 or not top:FindFirstChildWhichIsA("BasePart", true) then top:Destroy() end
end

-- orientation check on the treadmill: its console must sit up top and toward -Z (as in the game)
local t = models.Props:FindFirstChild("Treadmill")
if t and t:FindFirstChild("Console") and t:FindFirstChild("Frame") then
	local d = t.Console.Position - t.Frame.Position
	table.insert(report, ("treadmill console offset %.1f, %.1f, %.1f (want y > 0, z < 0)"):format(d.X, d.Y, d.Z))
end
table.sort(report)
return ("import scale x%.3f\n"):format(fix) .. table.concat(report, "\n")
