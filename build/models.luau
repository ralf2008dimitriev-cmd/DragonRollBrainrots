-- Edit-mode: turn the Blender models brought in with Studio's Import 3D into game templates.
-- Finds every MeshPart named "<Model>__<Region>" anywhere outside Map/Plots (the importer's own grouping doesn't
-- matter), regroups them into one Model per <Model>, renames each part to its region, paints it from ModelPalette
-- (colour, Neon, Glass, material, transparency as in Blender), undoes any unit scaling (each model's Blender size is
-- in the palette) and puts the pivot at the bottom centre.
--   Eggs and props: visual only, filed under ReplicatedStorage.Models.Eggs / .Props.
--   Brainrots ("Brainrot_<Look>"): rigged like build/brainrots.luau made them (invisible anchored Root at the feet,
--   Head/WingL/WingR Motor6Ds in a Joints folder, rarity glow, aura and label anchor, sized by rarity) and they
--   replace the part-built model of the same character in ReplicatedStorage.Brainrots.
-- Re-running replaces templates of the same name. Afterwards re-run build/map.luau.
local RS = game:GetService("ReplicatedStorage")
local tmp = Instance.new("Folder")
RS.ModelPalette:Clone().Parent = tmp
RS.Config:Clone().Parent = tmp
RS.Util:Clone().Parent = tmp
RS.BrainrotVisuals:Clone().Parent = tmp
local Palette = require(tmp.ModelPalette)
local Config = require(tmp.Config)
local Visuals = require(tmp.BrainrotVisuals)
tmp:Destroy()

local models = RS:FindFirstChild("Models") or Instance.new("Folder")
models.Name = "Models"; models.Parent = RS
local function bucket(name)
	local f = models:FindFirstChild(name) or Instance.new("Folder")
	f.Name = name; f.Parent = models
	return f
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

local byLook = {}
for _, def in ipairs(Config.Brainrots) do byLook[def.Look] = def end

-- Import 3D keeps Blender's Z-up axes: every MeshPart arrives at Orientation (-90, 0, 0) with X mirrored. Standing a
-- model upright with its front toward +Z leaves every one of its MeshParts at this rotation:
local UPRIGHT = CFrame.Angles(0, math.pi, 0)

-- move every part of a model by T (world space); no pivots involved, so a PrimaryPart can't skew it
local function transform(m, T)
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then p.CFrame = T * p.CFrame end
	end
end
-- world-axis box around every part of a model: centre and size
local function box(m)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then
			local h = p.Size / 2
			for _, c in ipairs({ Vector3.new(-1, -1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, 1, 1),
				Vector3.new(1, -1, -1), Vector3.new(1, -1, 1), Vector3.new(1, 1, -1), Vector3.new(1, 1, 1) }) do
				local w = p.CFrame:PointToWorldSpace(c * h)
				lo = lo:Min(w); hi = hi:Max(w)
			end
		end
	end
	return (lo + hi) / 2, hi - lo
end

local function weld(a, b)
	local w = Instance.new("WeldConstraint"); w.Part0 = a; w.Part1 = b; w.Parent = b
end

-- the character rig BrainrotVisuals and the idle animator expect (same as build/brainrots.luau)
local function rig(m, info, pivots, fix)
	local def = byLook[m.Name:sub(#"Brainrot_" + 1)]
	if not def then return nil, "no brainrot uses look " .. m.Name end
	local centre, size = box(m)
	local bottom = centre - Vector3.new(0, size.Y / 2, 0)
	local root = Instance.new("Part")
	root.Name = "Root"; root.Size = Vector3.new(0.5, 0.5, 0.5); root.CFrame = CFrame.new(bottom); root.Transparency = 1
	root.Anchored = true; root.CanCollide = false; root.CanTouch = false; root.CanQuery = false; root.Massless = true
	root.Parent = m
	m.PrimaryPart = root
	local joints = Instance.new("Folder"); joints.Name = "Joints"; joints.Parent = m
	local anchors = { Body = root }
	for motor, rel in pairs(pivots or {}) do
		local pos = bottom + Vector3.new(rel[1], rel[2], rel[3]) * fix
		local pv = Instance.new("Part")
		pv.Name = "Pivot_" .. motor; pv.Size = Vector3.new(0.2, 0.2, 0.2); pv.CFrame = CFrame.new(pos); pv.Transparency = 1
		pv.CanCollide = false; pv.CanTouch = false; pv.CanQuery = false; pv.Massless = true
		pv.Parent = m
		local mo = Instance.new("Motor6D")
		mo.Name = motor; mo.Part0 = root; mo.Part1 = pv; mo.C0 = root.CFrame:ToObjectSpace(CFrame.new(pos)); mo.C1 = CFrame.identity
		mo.Parent = joints
		anchors[motor] = pv
	end
	for _, e in ipairs(info) do
		local p = e.part
		p.Anchored = false; p.Massless = true
		local anchor = anchors[e.group] or root
		if Visuals.IsFace(p) then -- its own joint, so the client's idle animation can blink, glance and grin
			local mo = Instance.new("Motor6D")
			mo.Name = "Face_" .. p.Name; mo.Part0 = anchor; mo.Part1 = p
			mo.C0 = anchor.CFrame:ToObjectSpace(p.CFrame); mo.C1 = CFrame.identity
			mo.Parent = joints
		else
			weld(anchor, p)
		end
	end
	-- character extras the part-built looks had
	local function find(prefix)
		for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") and p.Name:sub(1, #prefix) == prefix then return p end end
	end
	if def.Look == "RocketTurtle" and find("Nozzle") then
		local fire = Instance.new("ParticleEmitter")
		fire.Texture = "rbxasset://textures/particles/fire_main.dds"; fire.Color = ColorSequence.new(Color3.fromRGB(255, 180, 40), Color3.fromRGB(255, 60, 0))
		fire.Rate = 25; fire.LightEmission = 1; fire.Size = NumberSequence.new(1, 0); fire.Speed = NumberRange.new(4, 6)
		fire.Lifetime = NumberRange.new(0.3, 0.5); fire.EmissionDirection = Enum.NormalId.Bottom; fire.SpreadAngle = Vector2.new(10, 10)
		fire.Parent = find("Nozzle")
	elseif def.Look == "BulbLion" and find("Bulb") then
		local light = Instance.new("PointLight"); light.Color = Color3.fromRGB(255, 240, 160); light.Range = 12; light.Brightness = 2
		light.Parent = find("Bulb")
	end
	-- rarity look: glow + sparkles in the rarity colour, and where the name label hangs
	local rarity = Config.Rarities[def.Rarity]
	if rarity.Glow > 0 then
		local l = Instance.new("PointLight")
		l.Name = "RarityGlow"; l.Color = rarity.Color; l.Brightness = rarity.Glow; l.Range = 10 + rarity.Glow * 3
		l.Parent = root
	end
	if rarity.Particles > 0 then
		local box = Instance.new("Part")
		box.Name = "Aura"; box.Transparency = 1; box.CanCollide = false; box.CanTouch = false; box.CanQuery = false
		box.Massless = true; box.Size = size; box.CFrame = CFrame.new(centre)
		box:SetAttribute("Prop", true)
		weld(root, box)
		box.Parent = m
		local e = Instance.new("ParticleEmitter")
		e.Name = "RarityAura"; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Shape = Enum.ParticleEmitterShape.Box; e.Rate = rarity.Particles
		e.Color = rarity.Rainbow and Visuals.Rainbow or ColorSequence.new(rarity.Color)
		e.LightEmission = 1; e.Size = NumberSequence.new(rarity.SparkleSize or 0.5, 0); e.Speed = NumberRange.new(0.5, 1.5)
		e.Lifetime = rarity.Rainbow and NumberRange.new(1.5, 3) or NumberRange.new(1, 2); e.Parent = box
	end
	local label = Instance.new("Attachment")
	label.Name = "LabelAnchor"; label.Parent = root
	label.WorldPosition = Vector3.new(bottom.X, bottom.Y + size.Y + 0.6, bottom.Z)
	m:ScaleTo(m:GetScale() * Config.BrainrotBaseScale * rarity.Scale) -- ScaleTo is absolute: keep the import fix
	m:SetAttribute("Rarity", def.Rarity)
	m.Name = def.Name
	return def
end

local report = {}
for name, parts in pairs(groups) do
	local m = Instance.new("Model"); m.Name = name
	local look = Palette[name] or {}
	local isBrainrot = name:match("^Brainrot_") ~= nil
	local info = {}
	for _, e in ipairs(parts) do
		local p = e.part
		local group, short = e.region:match("^(%a+)%-(.+)$")
		if not (isBrainrot and group) then group, short = nil, e.region end
		p.Name = short
		p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false
		local c = look[e.region]
		if c then
			p.Color = Color3.fromRGB(c[1], c[2], c[3])
			p.Material = c.Neon and Enum.Material.Neon or c.Glass and Enum.Material.Glass
				or (c.Material and Enum.Material[c.Material]) or Enum.Material.SmoothPlastic
			p.Transparency = c.Transparency or (c.Glass and 0.35 or 0)
		end
		local sa = p:FindFirstChildOfClass("SurfaceAppearance")
		if sa then sa:Destroy() end -- colour comes from the palette
		p.TextureID = ""
		p.Parent = m
		table.insert(info, { part = p, group = group })
	end
	-- stand the model up, front toward +Z, turning it about its centre; the turn is measured from a part's current
	-- rotation, so models that were already converted once come out the same
	local centre = box(m)
	transform(m, CFrame.new(centre) * UPRIGHT * info[1].part.CFrame.Rotation:Inverse() * CFrame.new(-centre))
	-- undo the importer's unit scaling: Blender recorded each model's height
	local _, size = box(m)
	local fix = look._size and look._size[2] / size.Y or 1
	if math.abs(fix - 1) > 0.01 then
		m.PrimaryPart = nil
		m.WorldPivot = CFrame.new(centre)
		m:ScaleTo(m:GetScale() * fix)
	end
	if isBrainrot then
		local def, err = rig(m, info, look._pivots, 1)
		if def then
			local folder = RS:FindFirstChild("Brainrots")
			local old = folder:FindFirstChild(def.Name)
			if old then old:Destroy() end
			m.Parent = folder
			local _, s = m:GetBoundingBox()
			table.insert(report, ("%s (%s) %.1fx%.1fx%.1f, %d meshes, joints %d"):format(def.Name, name, s.X, s.Y, s.Z, #parts, #m.Joints:GetChildren()))
		else
			table.insert(report, "SKIPPED " .. err)
			m:Destroy()
		end
	else
		m.PrimaryPart = m:FindFirstChild("Body") or m:FindFirstChild("Rock") or m:FindFirstChild("Frame") or m:FindFirstChild("Base")
			or m:FindFirstChild("Trunk") or m:FindFirstChild("Counter") or m:FindFirstChild("Bark") or m:FindFirstChildWhichIsA("BasePart")
		-- bottom centre to the origin, and make that the pivot (PivotOffset, since a PrimaryPart overrides WorldPivot)
		local c, s = box(m)
		transform(m, CFrame.new(-(c - Vector3.new(0, s.Y / 2, 0))))
		m.PrimaryPart.PivotOffset = m.PrimaryPart.CFrame:Inverse()
		local folder = bucket(name:match("^Egg_") and "Eggs" or "Props")
		local old = folder:FindFirstChild(name)
		if old then old:Destroy() end
		m.Parent = folder
		table.insert(report, ("%s %.1fx%.1fx%.1f (%d meshes, scale fix x%.3f)"):format(name, s.X, s.Y, s.Z, #parts, fix))
	end
end
for top in pairs(containers) do -- emptied importer groups; a lone MeshPart that was its own container is in a template now
	if top.Parent == workspace and not top:FindFirstChildWhichIsA("BasePart", true) then top:Destroy() end
end

-- orientation check on the treadmill: its console must sit up top and toward -Z (as in the game)
local t = models:FindFirstChild("Props") and models.Props:FindFirstChild("Treadmill")
if t and t:FindFirstChild("Console") and t:FindFirstChild("Frame") then
	local d = t.Console.Position - t.Frame.Position
	table.insert(report, ("treadmill console offset %.1f, %.1f, %.1f (want y > 0, z < 0)"):format(d.X, d.Y, d.Z))
end
table.sort(report)
return table.concat(report, "\n")
