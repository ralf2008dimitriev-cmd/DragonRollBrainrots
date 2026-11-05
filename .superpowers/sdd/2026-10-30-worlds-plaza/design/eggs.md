IN PROGRESS (not yet critiqued; do not build from this yet)

# Eggs, the Plaza way (egg spots, labels, egg models, rolling look)

## 0. Summary

(pending)

## 1. What exists today (code facts)

Line numbers are today's files (`build/map.luau` 2,407 lines, `build/mapcheck.luau` 1,213). After Task 0 and the world
tasks the EGGS section has moved down but its text is unchanged (shared.md 1.2: nothing in EGGS is edited before this
task). Find it by its first comment line, `-- Six eggs per zone`.

**Placing (map.luau 773-855, section EGGS).** `erng = Random.new(13)`, `EGG_H = 2.6`. For each world k, sizes in the
order Small, Small, Medium, Medium, Large, Large: up to 400 draws of `x` and `z` until `clearSpot` passes, then one yaw
draw. The egg model is `ReplicatedStorage.Models.Eggs[world.EggModel]`, cloned, `m:ScaleTo(m:GetScale() * def.Scale)`,
`m:PivotTo(cf)` with `cf = Util.TrackFrame(x, z) * A(0, yaw, 0)` (so the egg stands square to the slope), every part
Anchored, CanCollide false, CanTouch false, named `<Size>Egg`, parented to `Map/Eggs/World<k>`. `body = m.PrimaryPart`
gets the tag `EggPedestal`, the attributes `World` and `Size`, a `ProximityPrompt` (ActionText "Grab & Roll",
ObjectText "<Size> <Egg> (+N% luck)", HoldDuration 0.3, MaxActivationDistance 8, RequiresLineOfSight false) and a
`BillboardGui` label (210 x 44 px, `StudsOffsetWorldSpace = (0, top + 0.3, 0)` where `top` is the model box's top over
the body's centre, `SizeOffset = (0, 0.5)`, MaxDistance 60, LightInfluence 0) with two FredokaOne lines: "LARGE BASIC
EGG" in `world.EggColor` and "+25% LUCK" in `SIZE_COLOR[size]`, each with a black 2-px UIStroke. When no model was
imported, a fallback Ball with a Sphere `SpecialMesh` (Scale 1, 1.3, 1) in `world.EggColor` stands in. There is no spot
under any egg today: the egg stands straight on the path.

**Sizes (Config.lua 152-156, frozen).** `Config.EggSizes`: Small `Scale 0.8, BallSize 8, Luck 0`; Medium `1, 10,
0.10`; Large `1.35, 13, 0.25`. A template is Medium-sized; the game scales it. These numbers do not change.

**Hover (map.luau 2270, LIFE).** `lively(model, "Hover", 0.5, 2.8)` for every `EggPedestal`, drawing lrng. mapcheck
1160-1162 wants exactly 6 Hover per area. Life.client moves every part of the Model with `BulkMoveTo`, so anything
inside the egg Model hovers with it, and anything outside it stays still.

**The models (Blender).** `assets/blender/eggs.py` (shape class `Egg` in `kit.py`: 2.6 tall, 2.0 wide, a slight taper)
-> `assets/blender/export.py` -> `assets/eggs.fbx` and the `Egg_*` lines of `src/ReplicatedStorage/ModelPalette.lua`
(53-57) -> Studio's File > Import 3D (driven by osascript) -> `build/models.luau` regroups the MeshParts into one Model
per egg, paints them, puts the pivot at the bottom centre and makes `Body` the PrimaryPart (models.luau 192-203).
Regions today: Grassy `Body`, `Spots`, `Sprout`; Forest `Body`, `Leaves`, `Cap`; Ice `Body`, `Frost`, `Crystals`
(Glass); Lava `Body`, `Cracks`, `Magma` (both Neon); Celestial `Body`, `Stars` (Neon), `Halo` (Neon), `Wings`. The
halo and wings are creature parts (the owner's rule); shared.md 7.3 leaves them to this task. In the map the STUDS pass
gives each egg MeshPart a stud Texture and Box collision.

**The rolling look (`src/ServerScriptService/Game/EggLook.lua`).** `EggLook.Dress(ball, world)` clones the same
template, destroys any part reaching more than `MAX_REACH = 1.2` body half-widths from the long axis (today: the
Celestial wings), scales the model so the body is as wide as the ball, lays it across the path (`LAY`), welds every
part to the ball (Massless, no collide/touch/query) and hides the ball. `EggLook.Crack` finds the shell by raycasting
the body's collision shape. Rolling physics live in `Rolling.lua` and do not read the look.

**Who reads the eggs.** `Rolling.Grab` reads the body's `Position` (only X and Z: the ball starts at
`Util.TrackFrame(clamp(x), z) * (0, R + 1, 0)`), `World` and `Size`; prompts are bound by the tag. mapcheck 93-151
(count, sizes, zone, path, gate clearance, never blocks, prompt, label above the egg, obstacle and boulder clearance of
the ball, Medium body 2.3-2.9 tall, read as `Size.Y * SpecialMesh.Scale.Y`). `build/egglook.luau` (the rolling look:
centred, as wide as the ball, across the path, nothing past 1.2 R, cracks on the shell). The fingerprint's `Eggs` line
(body position, World, Size, prompt hold and range, the model's box). Playtest `build/checks/eggs.luau` (a Large world
1 egg starts a 13-stud roll within 8 studs). No script iterates the `Map/Eggs/World<k>` folders.

## 2. Decision: how the egg models are made

**Hand-built from plain parts by a new edit-mode script, `build/eggs.luau`.** It writes the five templates
`Egg_Grassy`, `Egg_Forest`, `Egg_Ice`, `Egg_Lava`, `Egg_Celestial` into `ReplicatedStorage.Models.Eggs`, replacing the
Blender ones of the same names. Run it with `python3 tools/push.py build/eggs.luau` (push.py runs a `build/*.luau` once
in edit mode), then rebuild the map.

Why not Blender: the import is driven by osascript and fails silently; the result is MeshParts, which the Plaza way
has dropped everywhere else (shared.md 4.0); each egg MeshPart costs stud Textures; and a mesh cannot be checked piece
by piece. A script is versioned, rerunnable, and every number in it is checkable.

The contract both cloners rely on stays exactly: same names, same folder, a Model whose PrimaryPart is `Body`, pivot
at the bottom centre (the body's bottom), Medium size (body 2.6 tall, 2.0 wide), the body's centre 1.3 above the pivot
on the model's axis, every part Anchored with CanCollide, CanTouch and CanQuery false. So map.luau's EGGS and
`EggLook.Dress` keep cloning it with the same code, and `Config` is not touched.

**The body is the one curved piece.** A `Part` with `Shape = Block`, `Size = (2, 2.6, 2)`, holding a `SpecialMesh`
with `MeshType = Sphere`, `Scale = (1, 1, 1)`, no MeshId or TextureId. A Sphere SpecialMesh fills its part's box, so the
body renders as an ellipsoid exactly 2 x 2.6 x 2. This is not a MeshPart and loads no asset; today's fallback egg
already uses it, and mapcheck's `eggHeight` (line 95) already reads it. A Block (not a Ball) because a Ball part is
always round (its Size is forced equal), and because a Block's box is the visible egg: the model's bounding box, the
label height `top`, and the pivot at the bottom all come out right. No other part carries a mesh.

**Everything else is plain Parts** (Block, Ball, Cylinder), `Material = SmoothPlastic`, tagged `NoStuds`, plus a few
tiny Neon points (Lava, Celestial). `NoStuds` keeps the STUDS pass off the eggs (map.luau 2365; mapcheck 342 skips
them too), so an egg in the map and the same egg welded to a rolling ball look the same (the rolling egg is cloned from
the template, which the STUDS pass never sees). Studs would not show on a sphere mesh, a ball or a cylinder anyway.

**The egg's long axis is the shape of the design.** Each egg is a calm painted egg: a shell colour, then one or two
features that read from 20 studs (a band, a cap, a sprout, a finial), then a few small marks that make the spin show
when it rolls. Every piece is either on the axis (bands, caps, top pieces) or a small mark on the shell, so all of it
survives the rolling look (section 6: nothing reaches more than 1.2 half-widths from the axis).

## 3. The egg spot (pad) on the path, every world

**What it is.** Under every egg, a low round stone set into the path: a ring of the world's kerb stone with a slightly
raised centre of the world's light stone, like the hub's walks. The egg rests in it (its bottom tip sinks 0.16 into
the stone) and lifts off it as it hovers. Flat on the slope, top 0.16 over it: nothing to trip on, nothing a rolling
egg can feel.

**Where it is built.** In PLAZA AREAS, in its own `do ... end` block placed right after the build loop (after the
`map:SetAttribute("PlazaAreas", ...)` line while that still exists; after the cleanup, right after the build loop).
Not in EGGS, because the area palettes (`Plaza.palette`, shared.md 5.2) are only defined there. It reads each egg's
spot back from the egg Model's pivot, which `m:PivotTo(cf)` set to `Util.TrackFrame(x, z) * A(0, yaw, 0)` (edit
mode, so the rest pose; Life only moves parts on clients). It draws no random number and calls no `lively`/`glow`.
It sits outside the egg Model (a sibling in `Map/Eggs/World<k>`), so it stays still while the egg hovers, and it is
not in the egg's bounding box (the label height and the fingerprint box are the egg's own).

**Exact code** (all names in scope in PLAZA AREAS, shared.md 3.4; no new top-level local):

```lua
-- the egg spots (design/eggs.md section 3): a low ring of the world's stone under every egg, lying on the slope with
-- its top 0.16 over it (flat ground: no collisions, touches or queries; nothing a rolling egg can feel). Built here,
-- not in EGGS, because the area palettes live here; it draws no random numbers. It sits beside the egg Model, not in
-- it, so it stays still while the egg hovers.
do
	for _, body in ipairs(CS:GetTagged("EggPedestal")) do
		local m = body.Parent
		local pal = Plaza.palette[body:GetAttribute("World")]
		local s = Config.EggSizes[body:GetAttribute("Size")].Scale
		local cf = m:GetPivot() -- the egg's spot and turn (EGGS: Util.TrackFrame(x, z) * A(0, yaw, 0)), at rest
		local spot = Instance.new("Model"); spot.Name = "EggSpot"
		for _, d in ipairs({ { "SpotRim", 4.6, 0.02, pal.kerb }, { "SpotStone", 3.8, 0.06, pal.stone } }) do
			deco({ Name = d[1], Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, d[2] * s, d[2] * s),
				CFrame = cf * CFrame.new(0, d[3], 0) * A(0, 0, rad(90)), Color = d[4], CastShadow = false, Parent = spot })
		end
		spot.WorldPivot = cf
		spot.Parent = m.Parent
	end
end
```

**Sizes** (`s` = `Config.EggSizes[size].Scale`; thickness 0.2 for both, not scaled):

| Part | Shape | Diameter Small / Medium / Large | Centre above the slope (along its normal) | Spans | Colour |
|---|---|---|---|---|---|
| `SpotRim` | Cylinder, axis on the slope normal | 3.68 / 4.60 / 6.21 | 0.02 | -0.08 to 0.12 | `pal.kerb` |
| `SpotStone` | Cylinder, axis on the slope normal | 3.04 / 3.80 / 5.13 | 0.06 | -0.04 to 0.16 | `pal.stone` |

So a 0.4-stud kerb ring shows round a stone that stands 0.04 proud of it. The Large spot's radius (3.1) stays inside
the 4-stud egg ring of shared.md 4.0, where no other Plaza piece may come. Material SmoothPlastic, which the STUDS pass
turns to Plastic with stud surfaces like every map stone (studs do not draw on a cylinder's faces, so it reads smooth).
`CastShadow = false` (a flat slab has no shadow worth drawing).

**Colours per world** (`Plaza.palette[k]`, shared.md 5.2; saturation at most 0.24, so the check of 8 passes):

| World | `pal.kerb` (rim) | `pal.stone` (centre) | Floor under it (`Config.Themes[k].Grass`) |
|---|---|---|---|
| 1 Grassy Base | (177, 157, 124) | (221, 209, 187) | (110, 210, 80) |
| 2 Pine Forest | (150, 140, 118) | (176, 170, 152) | (50, 135, 65) |
| 3 Frozen Cliffs | (170, 180, 194) | (196, 204, 214) | (235, 245, 255) |
| 4 Volcano Ridge | (92, 84, 80) | (110, 100, 96) | (72, 58, 54) |
| 5 Sky Peak | (226, 218, 200) | (242, 238, 228) | (175, 240, 170) |

Every spot reads against its floor, and none shouts: on snow (world 3) the blue-grey ring is the quietest, as it should
be.

**Why it is safe.** `deco` makes CanCollide, CanTouch and CanQuery false, so the egg jump's ray (Rolling.lua:286),
`clearSpot` and mapcheck's `GetPartBoundsInRadius` never see it, and it carries no tag. Its top (0.16) is far under
the roll zone's 0.6 (shared.md 4.0 rule (b): flat ground pieces up to 0.5 over the slope). It is built after every
random stream has run and after EGGS, so nothing it does can move an egg, a collider or a cliff. 30 spots, 60 parts.

## 4. The label (cream panel, walnut letters)

**What it is.** The same floating label above each egg (a BillboardGui on the body, always facing the camera, same
anchor, same 60-stud reach), restyled as a small Plaza sign: a cream panel with a fine tan rule, the egg's name in
walnut LuckiestGuy, a short red dash, and one small line in FredokaOne with the size, the luck and a size dot. A
physical sign on a post cannot be used: the eggs stand on the path, inside the roll zone, where nothing may stand.

**Text** (same facts as today, in Plaza order):
- title: `world.Egg:upper()`: BASIC EGG, FOREST EGG, ICE EGG, LAVA EGG, CELESTIAL EGG;
- sub-line: `size:upper() .. "  ·  " .. luck .. " LUCK"`, where `luck` is today's `("+%d%%"):format(math.round(def.Luck * 100))`:
  "SMALL  ·  +0% LUCK", "MEDIUM  ·  +10% LUCK", "LARGE  ·  +25% LUCK".

Rarity-style colours on cream are unreadable as text, so the size's colour moves to a 9-px dot before the sub-line
(as the odds board does, shared.md 4.4). `SIZE_COLOR` (map.luau 802) keeps its name and becomes the dot colours,
muted: `local SIZE_COLOR = { Small = C(190, 186, 178), Medium = C(110, 164, 200), Large = C(222, 178, 74) }`
(saturation 0.06, 0.45, 0.67). The comment above it becomes `-- the size dot on each egg's label (section 4 of
design/eggs.md)`.

**Exact code.** It replaces map.luau 842-853 (from `local b = Instance.new("BillboardGui")` to the `end` of the
TextLabel loop); the prompt lines 839-841 above it stay byte for byte. `Plaza.INK`, `Plaza.SUB`, `Plaza.PZ` exist
here (Task 0 defines `Plaza` right after `glow`, long before EGGS). Every local is inside the loop body (no new
top-level local).

```lua
		-- the label: a small Plaza sign that always faces the camera (design/eggs.md section 4): a cream panel with a
		-- fine rule, the egg's name in walnut letters, a short red dash, then the size dot, size and luck. Its bottom edge
		-- sits on the anchor (SizeOffset), above the egg, so the egg never covers it at any distance
		local b = Instance.new("BillboardGui")
		b.Name = "EggLabel"; b.Size = UDim2.fromOffset(184, 54); b.StudsOffsetWorldSpace = Vector3.new(0, top + 0.3, 0)
		b.MaxDistance = 60; b.LightInfluence = 0; b.SizeOffset = Vector2.new(0, 0.5); b.Adornee = body; b.Parent = body
		local panel = Instance.new("Frame")
		panel.Name = "Panel"; panel.Size = UDim2.fromScale(1, 1); panel.BackgroundColor3 = C(247, 240, 225)
		panel.BorderSizePixel = 0; panel.Parent = b
		Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 8)
		local rule = Instance.new("UIStroke"); rule.Color = C(201, 174, 132); rule.Thickness = 2
		rule.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; rule.Parent = panel
		local title = Instance.new("TextLabel")
		title.Name = "Title"; title.AnchorPoint = Vector2.new(0.5, 0); title.Position = UDim2.new(0.5, 0, 0, 6)
		title.Size = UDim2.new(1, -16, 0, 20); title.BackgroundTransparency = 1; title.Font = Enum.Font.LuckiestGuy
		title.TextScaled = true; title.TextColor3 = Plaza.INK; title.Text = world.Egg:upper(); title.Parent = panel
		local dash = Instance.new("Frame")
		dash.Name = "Dash"; dash.AnchorPoint = Vector2.new(0.5, 0); dash.Position = UDim2.new(0.5, 0, 0, 29)
		dash.Size = UDim2.fromOffset(22, 3); dash.BackgroundColor3 = Plaza.PZ.red; dash.BorderSizePixel = 0; dash.Parent = panel
		Instance.new("UICorner", dash).CornerRadius = UDim.new(1, 0)
		local row = Instance.new("Frame")
		row.Name = "Line"; row.AnchorPoint = Vector2.new(0.5, 0); row.Position = UDim2.new(0.5, 0, 0, 36)
		row.Size = UDim2.new(1, -16, 0, 13); row.BackgroundTransparency = 1; row.Parent = panel
		local list = Instance.new("UIListLayout"); list.FillDirection = Enum.FillDirection.Horizontal
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center; list.VerticalAlignment = Enum.VerticalAlignment.Center
		list.SortOrder = Enum.SortOrder.LayoutOrder; list.Padding = UDim.new(0, 5); list.Parent = row
		local dot = Instance.new("Frame")
		dot.Name = "SizeDot"; dot.LayoutOrder = 1; dot.Size = UDim2.fromOffset(9, 9); dot.BackgroundColor3 = SIZE_COLOR[size]
		dot.BorderSizePixel = 0; dot.Parent = row
		Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
		local ring = Instance.new("UIStroke"); ring.Color = Plaza.INK; ring.Thickness = 1.5; ring.Parent = dot
		local t = Instance.new("TextLabel")
		t.Name = "Luck"; t.LayoutOrder = 2; t.AutomaticSize = Enum.AutomaticSize.X; t.Size = UDim2.fromOffset(0, 13)
		t.BackgroundTransparency = 1; t.Font = Enum.Font.FredokaOne; t.TextSize = 13; t.TextColor3 = Plaza.SUB
		t.Text = size:upper() .. "  ·  " .. luck .. " LUCK"; t.Parent = row
```

Layout in pixels (184 x 54): title 20 tall at 6 (the longest, CELESTIAL EGG, fits 168 px at about 17 px tall), dash 22
x 3 at 29, line 13 tall at 36, 5 px clear at the bottom. No black strokes, no world colours, no gradients. Unchanged:
`MaxDistance` 60, `LightInfluence` 0, `SizeOffset` (0, 0.5), `StudsOffsetWorldSpace` (0, top + 0.3, 0), `Adornee`,
`AlwaysOnTop` false, and the ProximityPrompt.

## 5. The five egg models

All numbers are for the Medium template, in the model's own frame: the pivot (bottom centre of the body) at the
origin, +Y up, +Z the front. The game scales by 0.8 / 1 / 1.35 for Small / Medium / Large in the map and by 4 / 5 /
6.5 on a rolling ball (body as wide as the 8 / 10 / 13 ball).

### 5.1 The shared pieces (helpers of `build/eggs.luau`, code in section 7)
- **Body**: Part, Block, `Size (2, 2.6, 2)`, `CFrame (0, 1.3, 0)`, Sphere SpecialMesh `Scale (1, 1, 1)`. Its shell is
  the ellipsoid x^2 + ((y - 1.3) / 1.3)^2 + z^2 = 1.
- **Shell point** `shell(phi, t)`: `phi` in degrees round the axis (0 = front +Z, 90 = +X), `t` from -1 (bottom) to 1
  (top). Point `(sin(phi) s, 1.3 (1 + t), cos(phi) s)` with `s = sqrt(1 - t^2)`; outward normal along
  `(sin(phi) s, t / 1.3, cos(phi) s)`.
- **dot** (a painted round mark): Cylinder `Size (0.12, d, d)`, its axis on the normal, its middle on the shell (stands
  0.06 proud).
- **bead** (a round drop): Ball of diameter d, its centre `out` studs out from the shell point.
- **seam** (a thin bar lying on the shell, for cracks and sparkles): Block from shell point a to shell point b, `w`
  thick and wide, its length `|b - a| + w`, its middle pushed `w / 4` out along the normal so the whole bar shows.
- **ring** (a band round the axis): Cylinder standing on the axis at height `t`, `len` tall, its radius the shell's
  widest radius under it plus 0.035 (so it stands 0.035 proud where the shell is widest and a little more at its
  narrower edge).
- Every part: `Anchored`, `CanCollide`, `CanTouch`, `CanQuery` false, `SmoothPlastic` (Neon where the tables say),
  `TopSurface`/`BottomSurface` Smooth, tag `NoStuds`, no other tag, no `Lively`, no `Glow` (a `Glow` would count
  in mapcheck's `glowing[k]` and the Plaza `2-12` limit). Duplicate names are fine (nothing looks them up).

The rule that keeps the rolling look whole: for every part, its distance from the long axis plus half of
`max(Size.X, Size.Z)` stays at most 1.2 (EggLook.Dress drops anything past 1.2 body half-widths, and egglook.luau
fails it). The largest in these designs is 1.09 (the Grassy blossoms), so Dress drops nothing and the rolling egg is
the same egg as on the path.

### 5.2 Egg_Grassy: the Basic Egg (world 1), "the meadow egg"
A cream egg with a leaf-green band round its middle, four small blossoms (two above the band, two below) and a
two-leaf sprout on the tip. The hub's own greens and flower colours.

| Part | Piece | Numbers | Colour |
|---|---|---|---|
| `Body` | body | as 5.1 | (246, 238, 214) cream |
| `Band` | ring | t 0, len 0.30: Size (0.30, 2.07, 2.07) at (0, 1.30, 0) | (114, 185, 96) leaf (hub `PZ.leaf2`) |
| `Blossom` | dot d 0.36 | phi 0, t 0.42 | (250, 247, 238) white |
| `Blossom` | dot d 0.36 | phi 90, t -0.42 | (240, 190, 200) pink |
| `Blossom` | dot d 0.36 | phi 180, t 0.42 | (240, 214, 130) butter |
| `Blossom` | dot d 0.36 | phi 270, t -0.42 | (240, 190, 200) pink |
| `Stem` | Cylinder | Size (0.42, 0.10, 0.10), CFrame (0, 2.73, 0) * Angles(0, 0, rad 90) (upright, 2.52 to 2.94) | (74, 146, 70) (`PZ.leaf3`) |
| `Leaf` | Cylinder (a round leaf) | Size (0.06, 0.34, 0.34), CFrame (0.16, 2.92, 0) * Angles(0, 0, rad 55) | (90, 165, 79) (`PZ.leaf`) |
| `Leaf` | Cylinder | Size (0.06, 0.34, 0.34), CFrame (-0.16, 2.92, 0) * Angles(0, 0, rad 125) | (90, 165, 79) |

9 parts, no Neon. Box about 2.07 x 3.04 x 2.07. Each leaf faces up and 35 degrees outward, its inner edge on the stem.

### 5.3 Egg_Forest: the Forest Egg (world 2), "the acorn egg"
A moss-green egg under a timber acorn cap with a dark rim and a short stalk, and four small seed marks round its
lower half. Pines and timber, as the world.

| Part | Piece | Numbers | Colour |
|---|---|---|---|
| `Body` | body | as 5.1 | (126, 158, 98) moss |
| `Cap` | Ball | diameter 1.80, centre (0, 1.85, 0): it covers the shell above y 1.87 and stands up to 0.15 proud (top 2.75) | (150, 100, 62) timber (world 2 `wood`) |
| `CapRim` | Cylinder | Size (0.14, 1.88, 1.88), CFrame (0, 1.90, 0) * Angles(0, 0, rad 90): the cap's lower edge, 0.03-0.05 proud | (96, 64, 40) (world 2 `woodDk`) |
| `Stalk` | Cylinder | Size (0.30, 0.14, 0.14), CFrame (0, 2.85, 0) * Angles(0, 0, rad 90) (2.70 to 3.00) | (96, 64, 40) |
| `Seed` x 4 | dot d 0.30 | t -0.35, phi 45, 135, 225, 315 | (236, 220, 170) (world 2 `bloom[1]`) |

8 parts, no Neon. Box about 2.00 x 3.00 x 2.00.

### 5.4 Egg_Ice: the Ice Egg (world 3), "the frost egg"
A pale ice-blue egg with a snow cap, three snow drops at the cap's edge and two six-armed snowflakes on its lower half.

| Part | Piece | Numbers | Colour |
|---|---|---|---|
| `Body` | body | as 5.1 | (200, 222, 236) ice (between world 3 `ice` and `stone`) |
| `SnowCap` | Ball | diameter 1.70, centre (0, 1.93, 0): covers the shell above y 1.99, top 2.78 | (244, 247, 250) (world 3 `snow`) |
| `SnowDrop` x 3 | bead d 0.26, out 0.06 | t 0.48, phi 30, 150, 270 (just under the cap's edge) | (244, 247, 250) |
| `Flake` x 6 | Block Size (0.05, 0.44, 0.06) on `onShell(phi, -0.30, 0, spin)` (X on the normal, Y up the shell, turned `spin` about the normal) | two flakes at phi 0 and 180, each three arms with spin 0, 60, 120 | (140, 182, 214) deep ice |

11 parts, no Neon, no Glass (the shell itself is the ice; Glass on a small part reads as a hole). Box about 2.06 x
2.78 x 2.06.

### 5.5 Egg_Lava: the Lava Egg (world 4), "the ember egg"
A basalt egg with three short zigzag ember cracks rising from its base, a dark ring round its tip and one small
glowing ember on the tip: dark rock with a little lava light.

| Part | Piece | Numbers | Colour |
|---|---|---|---|
| `Body` | body | as 5.1 | (88, 78, 74) basalt (world 4 `basalt`) |
| `Crack` x 6 | seam w 0.07 | for phi0 = 20, 140, 260: a = (phi0, -0.72), b = (phi0 + 10, -0.44), c = (phi0 - 2, -0.16); seams a-b and b-c (each about 0.50 long with its ends) | (214, 104, 60) ember, SmoothPlastic (saturation 0.72) |
| `Vent` | ring | t 0.85, len 0.10: Size (0.10, 1.24, 1.24) at (0, 2.405, 0) | (48, 42, 42) (world 4 `rockDk`) |
| `Ember` | Ball, **Neon** | diameter 0.36, centre (0, 2.56, 0) (its top 0.14 over the tip) | (220, 110, 56) |

9 parts, 1 Neon (0.36; 0.49 on a Large egg, 1.8 on a rolling Large egg: under 2.5). The cracks are plain orange, not
Neon: one glowing point per egg is the Plaza rule for embers.

### 5.6 Egg_Celestial: the Celestial Egg (world 5), "the star egg"
A white-stone egg with a gold band round its middle and a thin gold ring above it, three small gold four-point
sparkles on its lower half, and a gold finial on the tip with a tiny light. No halo and no wings.

| Part | Piece | Numbers | Colour |
|---|---|---|---|
| `Body` | body | as 5.1 | (244, 240, 230) white stone |
| `Band` | ring | t 0, len 0.26: Size (0.26, 2.07, 2.07) at (0, 1.30, 0) | (214, 178, 98) gold (world 5 `gold`) |
| `Ring` | ring | t 0.55, len 0.10: Size (0.10, 1.79, 1.79) at (0, 2.015, 0) | (214, 178, 98) |
| `Sparkle` x 6 | seam w 0.06 | for phi = 0, 120, 240: (phi, -0.56) to (phi, -0.28), and (phi - 10, -0.42) to (phi + 10, -0.42): a "+" about 0.45 x 0.38 | (214, 178, 98) |
| `Finial` | Ball | diameter 0.34, centre (0, 2.60, 0) | (176, 142, 74) (world 5 `goldDk`) |
| `Glint` | Ball, **Neon** | diameter 0.16, centre (0, 2.80, 0) (sits on the finial) | (255, 236, 170) |

11 parts, 1 Neon. Box about 2.07 x 2.88 x 2.07.

### 5.7 The five together
| Egg | Parts | Neon | Box (Medium) | `top` for the label (box top over the body centre) | Reads as |
|---|---|---|---|---|---|
| Egg_Grassy | 9 | 0 | 2.07 x 3.04 x 2.07 | 1.74 | cream, green band, blossoms, sprout |
| Egg_Forest | 8 | 0 | 2.00 x 3.00 x 2.00 | 1.70 | moss green, timber acorn cap |
| Egg_Ice | 11 | 0 | 2.06 x 2.78 x 2.06 | 1.48 | ice blue, snow cap, snowflakes |
| Egg_Lava | 9 | 1 | 2.03 x 2.74 x 2.01 | 1.44 | basalt, ember cracks, glowing tip |
| Egg_Celestial | 11 | 1 | 2.07 x 2.88 x 2.07 | 1.58 | white stone and gold, sparkles, finial |
| all five templates | 48 | 2 | | | |

Every non-Neon colour has HSV saturation at most 0.72 (the cracks; the next is the timber cap, 0.59), under the
Plaza limit of 0.75. Every egg keeps its world's identity from 20 studs by one silhouette feature (band and sprout,
acorn cap, snow cap, dark body with a lit tip, gold band and finial), and every egg has 3-6 small marks spaced round
its axis, so a rolling egg visibly turns. The boxes are close to today's (2.0-2.2 x 2.6-3.2), so the labels sit about
where they sat; only the Celestial egg gets much narrower (its wings, 3.65 wide, are gone).

## 6. The rolling egg look (EggLook.Dress)

**What the player sees.** The same egg as on the path, lying across the path on the ball and turning about its long
axis as it rolls: the band and caps turn in place, the blossoms, seeds, flakes, cracks and sparkles go round and show
the spin. Scaled so the body is as wide as the ball (x4 / x5 / x6.5 for Small / Medium / Large): a rolling Large
Grassy egg is 13 wide and about 19.8 long with its sprout (today about 20.5). Nothing is dropped (5.1's reach rule), so
the rolling Celestial egg is no longer missing pieces as today's wingless one was. Rolling physics, the ball, its
size, its collision group, the rider, the camera and `Rolling.lua` do not change: `EggLook` is look only.

**Edits to `src/ServerScriptService/Game/EggLook.lua`** (push it with
`python3 tools/push.py src/ServerScriptService/Game/EggLook.lua`):
1. Lines 1-2, the header: `-- EggLook: how a rolling egg looks — the world's egg (ReplicatedStorage.Models.Eggs,
   hand-built by build/eggs.luau) welded onto the (then invisible) physics ball, or egg` / `-- spots on the ball when
   no model exists — and the cracks it gets as it loses HP.`
2. Lines 16-18, the comment above `Dress`: replace `(the Celestial egg's wings)` with `(build/eggs.luau makes none;
   the rule stays for any later model)`.
3. Right after `m:ScaleTo(m:GetScale() * R / half)` (line 34) add:
   ```lua
   		for _, q in ipairs(m:GetDescendants()) do -- the body's Sphere mesh fills its part: keep it at 1 whatever ScaleTo does
   			if q:IsA("SpecialMesh") then q.Scale = Vector3.one end
   		end
   ```
   (A Sphere SpecialMesh's Scale is relative to its part, so it must stay (1, 1, 1) when the part grows. The line
   makes that true however `Model:ScaleTo` treats meshes; egglook.luau checks it.)
4. Lines 58-69 (`-- where a line from the shell's centre ...`, `shellParams` and `shell`) become the exact shell of an
   ellipsoid. The old raycast hit the part's collision shape, which for a Block body is its box (cracks would float
   up to 0.4 x the radius off the egg); the new one needs no raycast and no CanQuery toggling, and for the bare-ball
   fallback (a Ball, equal sizes) it gives the same sphere as before:
   ```lua
   -- where a line from the shell's centre along dir meets it: an egg's Body is an ellipsoid (a Sphere SpecialMesh that
   -- fills its block, build/eggs.luau) and a bare ball a sphere, so the shell is (x/a)^2 + (y/b)^2 + (z/c)^2 = 1 in the
   -- part's own frame, with a, b, c half its Size
   local function shell(body, dir)
   	local d = body.CFrame:VectorToObjectSpace(dir)
   	local e = body.Size / 2
   	return body.CFrame:PointToWorldSpace(d / math.sqrt((d.X / e.X) ^ 2 + (d.Y / e.Y) ^ 2 + (d.Z / e.Z) ^ 2))
   end
   ```
Nothing else in the file changes: `MAX_REACH`, `LAY`, the welds, the Massless/no-collide/no-touch/no-query flags, the
hidden ball, the fallback spots and `Crack`'s own body all stay. Cracks keep their colour (40, 25, 15); on the basalt
Lava egg they are quiet, as they are today.

**Edits to `build/egglook.luau`** (the edit-mode check of the rolling look):
1. Lines 18-27 (the comment and `offShell`) measure against the same ellipsoid (the raycast would measure against the box):
   ```lua
   -- how far a point is from the egg's shell (the Body's ellipsoid: a Sphere SpecialMesh filling its block), along the
   -- line from the body's centre
   local function offShell(body, point)
   	local o = body.CFrame:PointToObjectSpace(point)
   	local e = body.Size / 2
   	local k = math.sqrt((o.X / e.X) ^ 2 + (o.Y / e.Y) ^ 2 + (o.Z / e.Z) ^ 2) -- 1 on the shell
   	return math.abs(k - 1) * (o / k).Magnitude
   end
   ```
   and `rayParams` (lines 16-17) goes.
2. A top-level helper after `check`:
   `local function count(m) local n = 0; for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then n += 1 end end; return n end`
3. After the `lies across the path` check (line 46) add:
   ```lua
   			local mesh = body:FindFirstChildOfClass("SpecialMesh")
   			check("ellipsoid body", body.ClassName == "Part" and body.Shape == Enum.PartType.Block and mesh
   				and mesh.MeshType == Enum.MeshType.Sphere and mesh.Scale == Vector3.one, name)
   			local template = RS.Models.Eggs:FindFirstChild(world.EggModel)
   			check("keeps every piece", template and count(egg) == count(template),
   				("%s: %d of %d parts"):format(name, count(egg), template and count(template) or 0))
   			for _, q in ipairs(egg:GetDescendants()) do check("hand-built", not q:IsA("MeshPart"), name .. " " .. q.Name) end
   ```
4. The last line's text becomes `"PASS rolling eggs lie across the path, hand-built, as wide as the ball and centred,
   nothing dropped or past the ball, cracks on the shell"`.

The existing checks (centred within 0.15, as wide as the ball within 6%, long axis across the path, nothing past
1.2 R, cracks within 0.3 of the shell) all hold for the new eggs by construction: Dress centres the body on the ball
and scales it by R / 1.0, and 5.1's largest reach is 1.09.

## 7. Build script: names, order, part counts

### 7.1 `build/eggs.luau` (new, edit mode; complete)
```lua
-- Edit mode: the five world eggs, hand-built from plain parts the Plaza way
-- (.superpowers/sdd/2026-10-30-worlds-plaza/design/eggs.md). Writes ReplicatedStorage.Models.Eggs.Egg_<World>,
-- replacing what is there: a Medium egg (an ellipsoid body 2 wide and 2.6 tall), its pivot at the body's bottom,
-- PrimaryPart Body, every part anchored and out of collisions, touches and queries, tagged NoStuds (the STUDS pass
-- leaves eggs smooth, so an egg on the path and on a rolling ball look the same). build/map.luau stands them on the
-- path and EggLook.Dress welds them to the rolling ball: rebuild the map after running this. Rerunnable.
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local C, A, rad = Color3.fromRGB, CFrame.Angles, math.rad

local models = RS:FindFirstChild("Models") or Instance.new("Folder")
models.Name = "Models"; models.Parent = RS
local eggs = models:FindFirstChild("Eggs") or Instance.new("Folder")
eggs.Name = "Eggs"; eggs.Parent = models

local W, H = 2, 2.6 -- the body: an ellipsoid 2 wide and 2.6 tall, its bottom on the pivot (a Medium egg)
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local UP = A(0, 0, rad(90)) -- stands a Cylinder's axis (its X) upright

local function piece(m, name, shape, size, cf, colour, neon)
	local p = Instance.new("Part")
	p.Name = name; p.Shape = shape or Enum.PartType.Block; p.Size = size; p.CFrame = cf; p.Color = colour
	p.Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false
	CS:AddTag(p, "NoStuds")
	p.Parent = m
	return p
end
-- a point on the body's shell and its outward normal: phi in degrees round the axis (0 = the front, +Z; 90 = +X),
-- t from -1 (the bottom) to 1 (the tip)
local function shell(phi, t)
	local s, a = math.sqrt(1 - t * t), rad(phi)
	return Vector3.new(math.sin(a) * s * W / 2, H / 2 * (1 + t), math.cos(a) * s * W / 2),
		Vector3.new(math.sin(a) * s / (W / 2), t / (H / 2), math.cos(a) * s / (W / 2)).Unit
end
-- a frame `out` studs off the shell: X along the normal (a Cylinder's axis), Y up the shell, turned `spin` degrees
-- about the normal
local function onShell(phi, t, out, spin)
	local p, n = shell(phi, t)
	local up = Vector3.yAxis - n * n.Y
	up = up.Magnitude > 1e-3 and up.Unit or Vector3.zAxis
	return CFrame.fromMatrix(p + n * out, n, up) * A(rad(spin or 0), 0, 0)
end
-- a painted round mark: a disc 0.12 thick and d across, its middle on the shell
local function dot(m, name, phi, t, d, colour)
	return piece(m, name, CYL, Vector3.new(0.12, d, d), onShell(phi, t, 0), colour)
end
-- a round drop: a ball d across whose centre is `out` studs off the shell
local function bead(m, name, phi, t, d, out, colour)
	return piece(m, name, BALL, Vector3.one * d, CFrame.new(onShell(phi, t, out).Position), colour)
end
-- a thin bar lying on the shell from a to b ({phi, t} each), w thick and wide: cracks and sparkles
local function seam(m, name, a, b, w, colour)
	local p1, p2 = shell(a[1], a[2]), shell(b[1], b[2])
	local _, n = shell((a[1] + b[1]) / 2, (a[2] + b[2]) / 2)
	local along = (p2 - p1).Unit
	n = (n - along * n:Dot(along)).Unit
	return piece(m, name, nil, Vector3.new(w, (p2 - p1).Magnitude + w, w),
		CFrame.fromMatrix((p1 + p2) / 2 + n * (w / 4), n, along), colour)
end
-- a ring round the axis at height t, len tall, standing 0.035 out of the shell where the shell is widest under it
local function ring(m, name, t, len, colour)
	local dt = len / H -- half the ring's height, in t
	local function r(u) return W / 2 * math.sqrt(math.max(0, 1 - u * u)) end
	local rr = ((t - dt) * (t + dt) <= 0 and W / 2 or math.max(r(t - dt), r(t + dt))) + 0.035
	return piece(m, name, CYL, Vector3.new(len, rr * 2, rr * 2), CFrame.new(0, H / 2 * (1 + t), 0) * UP, colour)
end
-- a new egg: its Body (a Sphere SpecialMesh filling a 2 x 2.6 x 2 block) standing on the pivot at the origin
local function egg(name, colour)
	local m = Instance.new("Model"); m.Name = name
	local body = piece(m, "Body", nil, Vector3.new(W, H, W), CFrame.new(0, H / 2, 0), colour)
	local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.Sphere; mesh.Scale = Vector3.one; mesh.Parent = body
	m.PrimaryPart = body
	body.PivotOffset = body.CFrame:Inverse() -- the pivot: the body's bottom, at the origin (as models.luau made it)
	return m
end
-- file it in place of the old one, once nothing reaches past 1.2 half-widths from the axis (EggLook.Dress would drop
-- such a piece from the rolling egg)
local report = {}
local function done(m)
	local n = 0
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
			local reach = Vector2.new(d.Position.X, d.Position.Z).Magnitude + math.max(d.Size.X, d.Size.Z) / 2
			assert(reach <= 1.2 * W / 2, ("%s.%s reaches %.2f from the axis"):format(m.Name, d.Name, reach))
		end
	end
	local old = eggs:FindFirstChild(m.Name)
	if old then old:Destroy() end
	m.Parent = eggs
	local _, size = m:GetBoundingBox()
	table.insert(report, ("%s %d parts %.2fx%.2fx%.2f"):format(m.Name, n, size.X, size.Y, size.Z))
end

do -- 1 Grassy Base, the Basic Egg: cream, a leaf-green band, four blossoms and a sprout (the hub's own colours)
	local m = egg("Egg_Grassy", C(246, 238, 214))
	ring(m, "Band", 0, 0.3, C(114, 185, 96))
	dot(m, "Blossom", 0, 0.42, 0.36, C(250, 247, 238))
	dot(m, "Blossom", 90, -0.42, 0.36, C(240, 190, 200))
	dot(m, "Blossom", 180, 0.42, 0.36, C(240, 214, 130))
	dot(m, "Blossom", 270, -0.42, 0.36, C(240, 190, 200))
	piece(m, "Stem", CYL, Vector3.new(0.42, 0.1, 0.1), CFrame.new(0, 2.73, 0) * UP, C(74, 146, 70))
	piece(m, "Leaf", CYL, Vector3.new(0.06, 0.34, 0.34), CFrame.new(0.16, 2.92, 0) * A(0, 0, rad(55)), C(90, 165, 79))
	piece(m, "Leaf", CYL, Vector3.new(0.06, 0.34, 0.34), CFrame.new(-0.16, 2.92, 0) * A(0, 0, rad(125)), C(90, 165, 79))
	done(m)
end
do -- 2 Pine Forest, the Forest Egg: moss green under a timber acorn cap, four seed marks
	local m = egg("Egg_Forest", C(126, 158, 98))
	piece(m, "Cap", BALL, Vector3.one * 1.8, CFrame.new(0, 1.85, 0), C(150, 100, 62))
	piece(m, "CapRim", CYL, Vector3.new(0.14, 1.88, 1.88), CFrame.new(0, 1.9, 0) * UP, C(96, 64, 40))
	piece(m, "Stalk", CYL, Vector3.new(0.3, 0.14, 0.14), CFrame.new(0, 2.85, 0) * UP, C(96, 64, 40))
	for i = 0, 3 do dot(m, "Seed", 45 + 90 * i, -0.35, 0.3, C(236, 220, 170)) end
	done(m)
end
do -- 3 Frozen Cliffs, the Ice Egg: pale ice blue, a snow cap, three snow drops, two six-armed snowflakes
	local m = egg("Egg_Ice", C(200, 222, 236))
	piece(m, "SnowCap", BALL, Vector3.one * 1.7, CFrame.new(0, 1.93, 0), C(244, 247, 250))
	for _, phi in ipairs({ 30, 150, 270 }) do bead(m, "SnowDrop", phi, 0.48, 0.26, 0.06, C(244, 247, 250)) end
	for _, phi in ipairs({ 0, 180 }) do
		for _, spin in ipairs({ 0, 60, 120 }) do
			piece(m, "Flake", nil, Vector3.new(0.05, 0.44, 0.06), onShell(phi, -0.3, 0, spin), C(140, 182, 214))
		end
	end
	done(m)
end
do -- 4 Volcano Ridge, the Lava Egg: basalt, three small ember cracks, a dark ring round the tip, one glowing ember
	local m = egg("Egg_Lava", C(88, 78, 74))
	for i = 0, 2 do
		local phi = 20 + 120 * i
		local a, b, c = { phi, -0.72 }, { phi + 10, -0.44 }, { phi - 2, -0.16 }
		seam(m, "Crack", a, b, 0.07, C(214, 104, 60))
		seam(m, "Crack", b, c, 0.07, C(214, 104, 60))
	end
	ring(m, "Vent", 0.85, 0.1, C(48, 42, 42))
	piece(m, "Ember", BALL, Vector3.one * 0.36, CFrame.new(0, 2.56, 0), C(220, 110, 56), true)
	done(m)
end
do -- 5 Sky Peak, the Celestial Egg: white stone, a gold band and ring, three gold sparkles, a gold finial with a
	-- small light (no halo, no wings: no creatures, the owner's rule)
	local m = egg("Egg_Celestial", C(244, 240, 230))
	local gold = C(214, 178, 98)
	ring(m, "Band", 0, 0.26, gold)
	ring(m, "Ring", 0.55, 0.1, gold)
	for _, phi in ipairs({ 0, 120, 240 }) do
		seam(m, "Sparkle", { phi, -0.56 }, { phi, -0.28 }, 0.06, gold)
		seam(m, "Sparkle", { phi - 10, -0.42 }, { phi + 10, -0.42 }, 0.06, gold)
	end
	piece(m, "Finial", BALL, Vector3.one * 0.34, CFrame.new(0, 2.6, 0), C(176, 142, 74))
	piece(m, "Glint", BALL, Vector3.one * 0.16, CFrame.new(0, 2.8, 0), C(255, 236, 170), true)
	done(m)
end
return "PASS eggs built: " .. table.concat(report, "; ")
```
Expected result: `PASS eggs built: Egg_Grassy 9 parts 2.07x3.04x2.07; Egg_Forest 8 parts 2.00x3.00x2.00; Egg_Ice 11
parts 2.06x2.78x2.06; Egg_Lava 9 parts 2.03x2.74x2.01; Egg_Celestial 11 parts 2.07x2.88x2.07` (boxes within 0.02;
computed offline from the same formulas). The file has 18 top-level locals, far from Luau's 200.

### 7.2 `build/map.luau`, section EGGS (look only; every erng draw, `clearSpot`, the sizes and the prompt stay)
1. The section comment (lines 774-777) becomes:
   ```lua
   -- Six eggs per zone (2 Small, 2 Medium, 2 Large) scattered over its stretch, clear of obstacles, gates and each other.
   -- Grabbing one starts the roll right there (Rolling). The world's egg is hand-built by build/eggs.luau
   -- (ReplicatedStorage.Models.Eggs, pivot at the bottom, Medium size); each gets a Plaza label here and a stone spot in
   -- PLAZA AREAS (design/eggs.md). A Medium egg is half an avatar tall; eggs never collide, so nobody trips over one
   -- and rolling eggs pass through.
   ```
2. `SIZE_COLOR` (line 802) and its comment: section 4.
3. Lines 818-835 (`local top = ...` through the `end` of the fallback branch) become (the fallback ball goes: a
   missing egg must stop the build, not quietly show a plain ball):
   ```lua
   		local top = h / 2 -- the egg's highest point (sprout, cap, finial) above its body's centre
   		local template = eggModels and eggModels:FindFirstChild(world.EggModel)
   		assert(template, ("ReplicatedStorage.Models.Eggs.%s is missing: run build/eggs.luau first"):format(world.EggModel))
   		local m = template:Clone()
   		m:ScaleTo(m:GetScale() * def.Scale)
   		for _, q in ipairs(m:GetDescendants()) do -- the body's Sphere mesh fills its part: keep it at 1 whatever ScaleTo does
   			if q:IsA("SpecialMesh") then q.Scale = Vector3.one end
   		end
   		m:PivotTo(cf)
   		for _, p in ipairs(m:GetDescendants()) do
   			if p:IsA("BasePart") then p.Anchored = true; p.CanCollide = false; p.CanTouch = false end
   		end
   		m.Name = size .. "Egg"; m.Parent = ef
   		body = m.PrimaryPart
   		local mcf, msize = m:GetBoundingBox()
   		top = mcf.Position.Y + msize.Y / 2 - body.Position.Y
   ```
   (`local body` on line 817 stays. `cf`, and so the egg's spot and turn, is drawn on line 816 exactly as before.)
4. The label (lines 842-853): section 4.
5. Nothing else in EGGS changes. LIFE's Hover line (2270) does not change.

### 7.3 `build/map.luau`, PLAZA AREAS
The `EggSpot` block of section 3, in its own `do ... end` right after the build loop. It declares no top-level local.

### 7.4 Part counts
| Where | Per egg | World 1 | World 2 | World 3 | World 4 | World 5 | All |
|---|---|---|---|---|---|---|---|
| egg models (6 per world) | 9 / 8 / 11 / 9 / 11 | 54 | 48 | 66 | 54 | 66 | 288 |
| `EggSpot` (6 per world) | 2 | 12 | 12 | 12 | 12 | 12 | 60 |
| `Map/Eggs` in all | | 66 | 60 | 78 | 66 | 78 | **348** |
| Neon in `Map/Eggs` | | 0 | 0 | 0 | 6 | 6 | 12 |
| templates in `ReplicatedStorage.Models.Eggs` (not drawn) | | | | | | | 48 |

Today `Map/Eggs` holds 96 MeshParts (6 x (3 + 3 + 3 + 3 + 4)) with 96 stud Textures; after, 348 plain parts and no
Texture (the stud Texture count drops by 96). Plain parts are far lighter than the Blender meshes (a Blender egg body
alone is about 1,900 triangles). The one cost that grows is Life's hover: Life.client moves every part of an egg Model
each frame while the camera is within 300 studs (120 on low detail), so about 12 eggs, 120 parts, on high detail
and about 6 eggs, 60 parts, on phones on low detail (today about 40 and 20). That is well inside what Life already
moves (shared.md 6: up to 60 Lively movers per area, many of them whole trees).

### 7.5 Order of work (the eggs task, on the Mac, after all five worlds; every tool rule of shared.md 1.1 applies)
1. Read shared.md and this doc. The place must be green before starting: fingerprint equal (all baseline lines), the
   full suite green (shared.md 1.1).
2. Pin the spots before touching anything: add the `EggSpots` category (section 8.1) to `build/fingerprint.luau`, run
   `python3 tools/check.py build/fingerprint.luau` (exit 1 is normal; strip the prefix), check that every other line
   still equals the baseline, and append the `EggSpots=` line at the end of
   `.superpowers/sdd/2026-10-30-worlds-plaza/fingerprint-baseline.txt` (line 11). Then set `DETAIL = "Eggs"`, run it
   again, save the output as `.superpowers/sdd/2026-10-30-worlds-plaza/eggs-detail-before.txt`, and set `DETAIL`
   back to `nil`.
3. Before-shots of the lineup (section 9): add `cameras.eggs` to `build/cameras.luau` and `cameras.md`, write
   `build/eggshow.luau`, run it with the old Blender eggs, shoot `shots/eggs-lineup-before.png` and
   `shots/eggs-rolling-before.png`, run it again to remove the rig. (The five `world<k>-egg-before.png` exist.)
4. Write `build/eggs.luau` (7.1) and run it: `python3 tools/push.py build/eggs.luau`; the result must match 7.1.
5. EggLook.lua (section 6), then push it: `python3 tools/push.py src/ServerScriptService/Game/EggLook.lua`.
6. map.luau: EGGS (7.2) and the `EggSpot` block (7.3).
7. mapcheck.luau and egglook.luau (section 8).
8. Rebuild: `python3 tools/push.py build/map.luau` (on a timeout: `wait_studio.sh`, never a second push).
9. Fingerprint: every line equals the baseline except `Eggs`, which must differ only as 8.1 allows (check it against
   `eggs-detail-before.txt` with `DETAIL = "Eggs"`). Then replace baseline line 5 (`Eggs=...`) with the new line and
   delete `eggs-detail-before.txt`. `EggSpots`, `Solids` and `Tags` (EggPedestal=30) must be equal.
10. The full suite (shared.md 1.1): green, with `serversize` the known FAIL.
11. After-shots and review (section 9); fix and retake until every view passes.
12. Remove the Blender egg sources (section 10, last group), push `src/ReplicatedStorage/ModelPalette.lua`, and run
    the edit-mode suite once more (modelstest must still PASS).
13. Report: the eggs.luau result line, the fingerprint lines, mapcheck's PASS, one line per shot pair.

## 8. Checks to change or add

(pending)

## 9. Screenshots (build/cameras.luau)

(pending)

## 10. Removed things

(pending)

## 11. Part estimate

(pending)

## 12. Risks and open questions

(pending)
