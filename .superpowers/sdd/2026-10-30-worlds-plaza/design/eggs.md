FINAL (critiqued by gameplay, plaza and build critics; revised)

# Eggs, the Plaza way (egg spots, labels, egg models, rolling look)

## 0. Summary

The eggs task (after all five worlds) restyles the 30 eggs the Plaza way without moving one: the same erng spots,
turns and sizes, the same prompts, tags, attributes and Hover, the same rolling physics.
- **Models (section 5):** the five Blender templates give way to hand-built ones of the same names, written into
  `ReplicatedStorage.Models.Eggs` by a new edit-mode script, `build/eggs.luau` (complete in 7.1). Each egg is an
  ellipsoid body (a Block part 2 x 2.6 x 2 holding a Sphere SpecialMesh, no asset) plus 7-10 plain parts in its
  world's muted colours: Grassy cream with a green band, blossoms and a sprout; Forest moss green under a timber acorn
  cap; Ice deep ice blue with a snow cap and white snowflakes; Lava ash-grey stone with glowing-orange cracks and one
  lit ember on the tip; Celestial white stone with a gold band, upper band, sparkles and finial. No halo, no wings.
  8-11 parts each, at most one small Neon point, everything SmoothPlastic and `NoStuds`. The body is the one Sphere
  SpecialMesh on a Block, the allowed exception to shared.md A9 (Balls uniform); every Ball part is uniform.
- **Spots (section 3):** a low two-disc stone ring under every egg (world kerb and stone, world 4's centre its dark
  `stoneDk`, top 0.16 over the slope,
  no collide/touch/query), built in PLAZA AREAS from `Plaza.palette`, outside the egg Model so it stays still while
  the egg hovers.
- **Labels (section 4):** the same BillboardGui, restyled as a small Plaza sign: cream panel, walnut LuckiestGuy
  name, red dash, then a size dot and "LARGE  ·  +25% LUCK" in FredokaOne.
- **Rolling look (section 6):** `EggLook.Dress` is unchanged in logic and now drops nothing (every piece stays within
  its 1.2 reach); `EggLook.Crack` finds the shell exactly on the ellipsoid instead of raycasting a box, and never starts
  a crack under a cap.
- **Checks (section 8):** a new fingerprint line `EggSpots` pins every egg's spot, world, size and prompt before
  anything changes; the `Eggs` line is re-baselined under a strict rule; mapcheck gets one always-on egg block
  (models, spots, labels, palette, no creatures, nothing Dress would drop); egglook.luau measures cracks on the
  ellipsoid and checks that nothing is dropped.
- **Shots (section 9):** the five `egg` views, the five `foot` views, and a new lineup rig (`build/eggshow.luau`,
  far above the map) with two views of the five eggs standing and rolling.
- **Parts (sections 7.4, 11):** 348 in `Map/Eggs` (288 egg + 60 spot), replacing 96 MeshParts and 96 stud Textures.

## 1. What exists today (code facts)

Line numbers are hints only: they were read from `build/map.luau` at 2,407 lines and `build/mapcheck.luau` at 1,213
(map.luau is already 2,519, EGGS at about 833-915, and every world task moves it again). Every edit in sections 4 and
7 names a text anchor; search for that, not for the number. After Task 0 and the world tasks the EGGS section has
moved down but its text is unchanged (shared.md 1.2: nothing in EGGS is edited before this task). Find it by its first
comment line, `-- Six eggs per zone`.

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
label height `top`, and the pivot at the bottom all come out right. No other part carries a mesh. This is the allowed
exception to shared.md A9 (Ball parts always uniform; for an oval use a Block, a Cylinder or a scaled Model): the body
is a Block, not a Ball, and every Ball part in the eggs (caps, beads, the ember, the finial) is `Vector3.one * d`.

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
		local k = body:GetAttribute("World")
		local pal = Plaza.palette[k]
		local s = Config.EggSizes[body:GetAttribute("Size")].Scale
		local cf = m:GetPivot() -- the egg's spot and turn (EGGS: Util.TrackFrame(x, z) * A(0, yaw, 0)), at rest
		local centre = k == 4 and pal.stoneDk or pal.stone -- world 4: a dark centre, so the ash-grey Lava egg stands clear
		local spot = Instance.new("Model"); spot.Name = "EggSpot"
		for _, d in ipairs({ { "SpotRim", 4.6, 0.02, pal.kerb }, { "SpotStone", 3.8, 0.06, centre } }) do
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
| `SpotStone` | Cylinder, axis on the slope normal | 3.04 / 3.80 / 5.13 | 0.06 | -0.04 to 0.16 | `pal.stone` (world 4: `pal.stoneDk`) |

So a 0.4-stud kerb ring shows round a stone that stands 0.04 proud of it. The Large spot's radius (3.1) stays inside
the 4-stud egg ring of shared.md 4.0, where no other Plaza piece may come. Material SmoothPlastic, which the STUDS pass
turns to Plastic with stud surfaces like every map stone (studs do not draw on a cylinder's faces, so it reads smooth).
`CastShadow = false` (a flat slab has no shadow worth drawing).

**Colours per world** (`Plaza.palette[k]`, shared.md 5.2; HSV saturation at most 0.30, world 1's kerb, far under the
Plaza limit of 0.75):

| World | `pal.kerb` (rim) | centre (`pal.stone`; world 4 `pal.stoneDk`) | Floor under it (`Config.Themes[k].Grass`) |
|---|---|---|---|
| 1 Grassy Base | (177, 157, 124) | (221, 209, 187) | (110, 210, 80) |
| 2 Pine Forest | (150, 140, 118) | (176, 170, 152) | (50, 135, 65) |
| 3 Frozen Cliffs | (170, 180, 194) | (196, 204, 214) | (235, 245, 255) |
| 4 Volcano Ridge | (92, 84, 80) | (78, 70, 68) `stoneDk` | (72, 58, 54) |
| 5 Sky Peak | (226, 218, 200) | (242, 238, 228) | (175, 240, 170) |

Every spot reads against its floor, and none shouts: on snow (world 3) the blue-grey ring is the quietest, as it should
be. World 4 takes its dark `stoneDk` centre, not `pal.stone` (110, 100, 96), because the Lava egg's ash-grey body
(110, 104, 100, section 5.5) would melt into a `pal.stone` centre; with it, the egg is the lightest thing on its spot
and the lighter kerb ring still outlines the spot on the dark floor. Egg body against spot centre: cream (246, 238,
214) on (221, 209, 187), moss (96, 140, 80) on (176, 170, 152), ice blue (160, 196, 220) on (196, 204, 214), ash
(110, 104, 100) on (78, 70, 68). The Celestial egg's white stone (244, 240, 230) matches its spot's (242, 238, 228)
on purpose, an egg cut from the summit's own stone; its gold band and finial, and the green floor (175, 240, 170) round
the spot, pick it out.

**Why it is safe.** `deco` makes CanCollide, CanTouch and CanQuery false, so the egg jump's ray (Rolling.lua:286),
`clearSpot` and mapcheck's `GetPartBoundsInRadius` never see it, and it carries no tag. Its top (0.16) is far under
the roll zone's 0.6 (shared.md 4.0 rule (b): flat ground pieces up to 0.5 over the slope). It is built after every
random stream has run and after EGGS, so nothing it does can move an egg, a collider or a cliff. A spot reaches at
most 3.1 studs past its egg's centre, so near the lowest world-1 eggs (z -115) it can lie a little inside the hatch
band; that is allowed for flat ground (shared.md 4.0 rule (b)), and `hatch.luau` and `gate.luau` test rolling and
collisions, which a spot never takes part in. The same holds at the gates: EGGS keeps every egg at least 14 studs from
each gate (its `z` draw runs from `zoneStart(k + 1) + 14` to `zoneStart(k) - 14`), so a Large spot can reach to about
10.9 studs from a gate, inside the 15-stud gate band. That is allowed for the same reason: the spot is flat (top 0.16),
never collides, is never touched and never answers a query, so a ball crossing the gate cannot feel it, and
`gate.luau` (the gate stops a too-slow ball) does not see it. 30 spots, 60 parts.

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
(as the odds board does, shared.md 4.4). `SIZE_COLOR` (the line `local SIZE_COLOR = {` in EGGS) keeps its name and
becomes the dot colours, muted: `local SIZE_COLOR = { Small = C(190, 186, 178), Medium = C(110, 164, 200), Large =
C(222, 178, 74) }` (saturation 0.06, 0.45, 0.67). It gets a comment line above it (it has none today): `-- the size
dot on each egg's label (section 4 of design/eggs.md)`.

**Exact code.** It replaces, in EGGS, everything from `local b = Instance.new("BillboardGui")` to the `end` of the
`for i, l in ipairs(...)` TextLabel loop (that loop's `end`, not the size loop's); the three prompt lines above it
(`local prompt = Instance.new("ProximityPrompt")` and the two after it) stay byte for byte. `Plaza.INK`, `Plaza.SUB`,
`Plaza.PZ` exist here (Task 0 defines `Plaza` right after `glow`, long before EGGS). Every local is inside the loop body (no new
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
		local cap = Instance.new("UITextSizeConstraint"); cap.MaxTextSize = 17; cap.Parent = title -- every title the same size
		local dash = Instance.new("Frame")
		dash.Name = "Dash"; dash.AnchorPoint = Vector2.new(0.5, 0); dash.Position = UDim2.new(0.5, 0, 0, 29)
		dash.Size = UDim2.fromOffset(22, 3); dash.BackgroundColor3 = Plaza.PZ.red; dash.BorderSizePixel = 0; dash.Parent = panel
		Instance.new("UICorner", dash).CornerRadius = UDim.new(1, 0)
		local row = Instance.new("Frame")
		row.Name = "Line"; row.AnchorPoint = Vector2.new(0.5, 0); row.Position = UDim2.new(0.5, 0, 0, 36)
		row.Size = UDim2.new(1, -16, 0, 14); row.BackgroundTransparency = 1; row.Parent = panel
		local list = Instance.new("UIListLayout"); list.FillDirection = Enum.FillDirection.Horizontal
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center; list.VerticalAlignment = Enum.VerticalAlignment.Center
		list.SortOrder = Enum.SortOrder.LayoutOrder; list.Padding = UDim.new(0, 5); list.Parent = row
		local dot = Instance.new("Frame")
		dot.Name = "SizeDot"; dot.LayoutOrder = 1; dot.Size = UDim2.fromOffset(9, 9); dot.BackgroundColor3 = SIZE_COLOR[size]
		dot.BorderSizePixel = 0; dot.Parent = row
		Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
		local ring = Instance.new("UIStroke"); ring.Color = Plaza.INK; ring.Thickness = 1.5; ring.Parent = dot
		local t = Instance.new("TextLabel")
		t.Name = "Luck"; t.LayoutOrder = 2; t.AutomaticSize = Enum.AutomaticSize.X; t.Size = UDim2.fromOffset(0, 14)
		t.BackgroundTransparency = 1; t.Font = Enum.Font.FredokaOne; t.TextSize = 14; t.TextColor3 = Plaza.INK
		t.Text = size:upper() .. "  ·  " .. luck .. " LUCK"; t.Parent = row
```

Layout in pixels (184 x 54): title box 20 tall at 6, its text capped at 17 px by the `UITextSizeConstraint` so all
five titles are the same size (TextScaled alone would draw BASIC EGG at 20 px and CELESTIAL EGG at about 17; the
longest, CELESTIAL EGG, fits the 168-px box at 17 px, and if it ever did not, TextScaled would shrink only it); dash
22 x 3 at 29; line 14 tall at 36, 14-px FredokaOne in `Plaza.INK` (walnut, the darkest sign colour: `Plaza.SUB` at
13 px is too faint on a phone), 4 px clear at the bottom. No black strokes, no world colours, no gradients. Unchanged:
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
two-leaf sprout on the tip. The hub's own greens and world 1's `bloom` colours (world1.md, palette 1).

| Part | Piece | Numbers | Colour |
|---|---|---|---|
| `Body` | body | as 5.1 | (246, 238, 214) cream |
| `Band` | ring | t 0, len 0.30: Size (0.30, 2.07, 2.07) at (0, 1.30, 0) | (114, 185, 96) leaf (hub `PZ.leaf2`) |
| `Blossom` | dot d 0.36 | phi 0, t 0.42 | (255, 199, 214) pink (`bloom[2]`) |
| `Blossom` | dot d 0.36 | phi 90, t -0.42 | (255, 224, 138) butter (`bloom[3]`) |
| `Blossom` | dot d 0.36 | phi 180, t 0.42 | (255, 199, 214) pink |
| `Blossom` | dot d 0.36 | phi 270, t -0.42 | (255, 224, 138) butter |
| `Stem` | Cylinder | Size (0.42, 0.10, 0.10), CFrame (0, 2.73, 0) * Angles(0, 0, rad 90) (upright, 2.52 to 2.94) | (74, 146, 70) (`PZ.leaf3`) |
| `Leaf` | Block (a narrow leaf) | Size (0.06, 0.34, 0.16), CFrame (0.16, 2.92, 0) * Angles(0, 0, rad 125) | (90, 165, 79) (`PZ.leaf`) |
| `Leaf` | Block | Size (0.06, 0.34, 0.16), CFrame (-0.16, 2.92, 0) * Angles(0, 0, rad 55) | (90, 165, 79) |

9 parts, no Neon. Box about 2.07 x 3.04 x 2.07. Each leaf is a narrow plate 0.34 long and 0.16 wide rising 35 degrees
outward from the stem: inner ends at (+-0.02, 2.82), on the stem (its top is 2.94), outer ends at (+-0.30, 3.02), so the
two make a V (a sprout), not a roof, and as narrow plates they cannot read as ears or a propeller. No white blossom:
white on the cream shell would not show; pink and butter alternate round the axis.

### 5.3 Egg_Forest: the Forest Egg (world 2), "the acorn egg"
A moss-green egg under a timber acorn cap with a dark rim and a short stalk, and four small seed marks round its
lower half. Pines and timber, as the world.

| Part | Piece | Numbers | Colour |
|---|---|---|---|
| `Body` | body | as 5.1 | (96, 140, 80) moss (world 2 `moss`) |
| `Cap` | Ball | diameter 1.80, centre (0, 1.85, 0): it covers the shell above y 1.87 and stands up to 0.15 proud (top 2.75) | (150, 100, 62) timber (world 2 `wood`) |
| `CapRim` | Cylinder | Size (0.14, 1.88, 1.88), CFrame (0, 1.90, 0) * Angles(0, 0, rad 90): the cap's lower edge, 0.03-0.05 proud | (96, 64, 40) (world 2 `woodDk`) |
| `Stalk` | Cylinder | Size (0.30, 0.14, 0.14), CFrame (0, 2.85, 0) * Angles(0, 0, rad 90) (2.70 to 3.00) | (96, 64, 40) |
| `Seed` x 4 | dot d 0.30 | t -0.35, phi 45, 135, 225, 315 | (236, 220, 170) (world 2 `bloom[1]`) |

8 parts, no Neon. Box about 2.00 x 3.00 x 2.00.

### 5.4 Egg_Ice: the Ice Egg (world 3), "the frost egg"
A deep ice-blue egg with a white snow cap, three snow drops at the cap's edge and two white six-armed snowflakes on its
lower half. The body is world 3's darker `iceDk`, so the egg stands clear of the pale snow floor (235, 245, 255) and
of its spot (196, 204, 214), and every white piece shows on it.

| Part | Piece | Numbers | Colour |
|---|---|---|---|
| `Body` | body | as 5.1 | (160, 196, 220) deep ice (world 3 `iceDk`) |
| `SnowCap` | Ball | diameter 1.70, centre (0, 1.93, 0): covers the shell above y 1.99, top 2.78 | (244, 247, 250) (world 3 `snow`) |
| `SnowDrop` x 3 | bead d 0.26, out 0.06 | t 0.48, phi 30, 150, 270 (just under the cap's edge) | (244, 247, 250) |
| `Flake` x 6 | Block Size (0.05, 0.44, 0.06) on `onShell(phi, -0.30, 0, spin)` (X on the normal, Y up the shell, turned `spin` about the normal) | two flakes at phi 0 and 180, each three arms with spin 0, 60, 120 | (244, 247, 250) (world 3 `snow`) |

11 parts, no Neon, no Glass (the shell itself is the ice; Glass on a small part reads as a hole). Box about 2.06 x
2.78 x 2.06.

### 5.5 Egg_Lava: the Lava Egg (world 4), "the ember egg"
An ash-grey stone egg with three short zigzag glowing-orange cracks rising from its base, a dark ring round its tip
and one small lit ember on the tip: cooled rock with a little lava light. Ash-grey, not basalt: a basalt (88, 78, 74)
egg vanishes on the near-black floor (72, 58, 54) in the `foot` view; ash (110, 104, 100) on its dark `stoneDk` spot
(section 3) is the lightest thing round it, and the cracks are the palette's warm `glow` (255, 170, 90), bright on grey.

| Part | Piece | Numbers | Colour |
|---|---|---|---|
| `Body` | body | as 5.1 | (110, 104, 100) ash (world 4 `ash`) |
| `Crack` x 6 | seam w 0.10 | for phi0 = 20, 140, 260: a = (phi0, -0.72), b = (phi0 + 10, -0.44), c = (phi0 - 2, -0.16); seams a-b and b-c (each about 0.53 long with its ends) | (255, 170, 90) (world 4 `glow`), SmoothPlastic, not Neon (saturation 0.65) |
| `Vent` | ring | t 0.85, len 0.10: Size (0.10, 1.24, 1.24) at (0, 2.405, 0) | (48, 42, 42) (world 4 `rockDk`) |
| `Ember` | Ball, **Neon** | diameter 0.36, centre (0, 2.56, 0) (its top 0.14 over the tip) | (255, 120, 50) (world 4 `ember`, for Neon only) |

9 parts, 1 Neon (0.36; 0.49 on a Large egg in the map, 1.8 on a rolling Medium egg (x5), 2.34 on a rolling Large egg
(x6.5): under the 2.5 limit; the ember stays at most 0.36). Box about 2.06 x 2.74 x 2.04. The cracks are plain
SmoothPlastic, not Neon: one glowing point per egg is the Plaza rule for embers.

### 5.6 Egg_Celestial: the Celestial Egg (world 5), "the star egg"
A white-stone egg with a gold band round its middle and a thin gold upper band above it, three small gold four-point
sparkles on its lower half, and a gold finial on the tip with a tiny light. No halo and no wings. It is the busiest
egg (11 parts): if the `egg` or `eggs.lineup` shot reads busy, drop `UpperBand` (10 parts) and say so in the report.

| Part | Piece | Numbers | Colour |
|---|---|---|---|
| `Body` | body | as 5.1 | (244, 240, 230) white stone |
| `Band` | ring | t 0, len 0.26: Size (0.26, 2.07, 2.07) at (0, 1.30, 0) | (214, 178, 98) gold (world 5 `gold`) |
| `UpperBand` | ring | t 0.55, len 0.10: Size (0.10, 1.79, 1.79) at (0, 2.015, 0), flush on the shell (0.035 proud) | (214, 178, 98) |
| `Sparkle` x 6 | seam w 0.06 | for phi = 0, 120, 240: (phi, -0.56) to (phi, -0.28), and (phi - 10, -0.42) to (phi + 10, -0.42): a "+" about 0.45 x 0.38 | (214, 178, 98) |
| `Finial` | Ball | diameter 0.34, centre (0, 2.60, 0) | (176, 142, 74) (world 5 `goldDk`) |
| `Glint` | Ball, **Neon** | diameter 0.16, centre (0, 2.80, 0) (sits on the finial) | (255, 236, 170) (world 5 `bloom[2]`) |

11 parts, 1 Neon. Box about 2.07 x 2.88 x 2.07.

### 5.7 The five together
| Egg | Parts | Neon | Box (Medium) | `top` for the label (box top over the body centre) | Reads as |
|---|---|---|---|---|---|
| Egg_Grassy | 9 | 0 | 2.07 x 3.04 x 2.07 | 1.74 | cream, green band, blossoms, sprout |
| Egg_Forest | 8 | 0 | 2.00 x 3.00 x 2.00 | 1.70 | moss green, timber acorn cap |
| Egg_Ice | 11 | 0 | 2.06 x 2.78 x 2.06 | 1.48 | deep ice blue, white snow cap, white snowflakes |
| Egg_Lava | 9 | 1 | 2.06 x 2.74 x 2.04 | 1.44 | ash grey, glowing-orange cracks, lit tip |
| Egg_Celestial | 11 | 1 | 2.07 x 2.88 x 2.07 | 1.58 | white stone and gold, sparkles, finial |
| all five templates | 48 | 2 | | | |

Every non-Neon colour has HSV saturation at most 0.65 (the Lava cracks, `glow`; the next is the timber cap, 0.59),
under the Plaza limit of 0.75. Colours come from the area palettes: world 1 and world 5 as their FINAL docs give them
(world1.md, world5.md), worlds 2-4 from shared.md 5.2; the only colours not in a palette are the Grassy and Celestial
shells, cream (246, 238, 214) and white stone (244, 240, 230). The Celestial glint (255, 236, 170) is world 5's
`bloom[2]`. Every egg keeps its world's identity from 20 studs by one silhouette feature (band and sprout,
acorn cap, snow cap, glowing cracks and a lit tip, gold band and finial), and every egg has 3-6 small marks spaced round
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
5. In `EggLook.Crack`, the line `local dir = rng:NextUnitVector()` gets one line after it, so no crack starts under a
   cap (the Forest `Cap` covers the shell above t 0.44, the Ice `SnowCap` above t 0.53, and a crack drawn there would
   be hidden inside the cap; today about a quarter would be):
   ```lua
   		while math.abs(body.CFrame:VectorToObjectSpace(dir).Y) > 0.5 do dir = rng:NextUnitVector() end -- not under a cap
   ```
   A direction with at most 0.5 along the long axis meets the shell at |t| <= 0.41 (both ends: the bottom stays clear
   too, for symmetry). Half the draws pass, so the loop runs twice on average. `rng` is EggLook's own stream, which no
   map stream, check or fingerprint reads. On the bare-ball fallback the band is the ball's middle, which is fine.
Nothing else in the file changes: `MAX_REACH`, `LAY`, the welds, the Massless/no-collide/no-touch/no-query flags, the
hidden ball, the fallback spots and the rest of `Crack` all stay. Cracks keep their colour (40, 25, 15); on the
ash-grey Lava egg they read as dark lines, as they do on the others.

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
	dot(m, "Blossom", 0, 0.42, 0.36, C(255, 199, 214))
	dot(m, "Blossom", 90, -0.42, 0.36, C(255, 224, 138))
	dot(m, "Blossom", 180, 0.42, 0.36, C(255, 199, 214))
	dot(m, "Blossom", 270, -0.42, 0.36, C(255, 224, 138))
	piece(m, "Stem", CYL, Vector3.new(0.42, 0.1, 0.1), CFrame.new(0, 2.73, 0) * UP, C(74, 146, 70))
	-- two narrow leaves rising 35 degrees outward from the stem top: a V
	piece(m, "Leaf", nil, Vector3.new(0.06, 0.34, 0.16), CFrame.new(0.16, 2.92, 0) * A(0, 0, rad(125)), C(90, 165, 79))
	piece(m, "Leaf", nil, Vector3.new(0.06, 0.34, 0.16), CFrame.new(-0.16, 2.92, 0) * A(0, 0, rad(55)), C(90, 165, 79))
	done(m)
end
do -- 2 Pine Forest, the Forest Egg: moss green under a timber acorn cap, four seed marks
	local m = egg("Egg_Forest", C(96, 140, 80))
	piece(m, "Cap", BALL, Vector3.one * 1.8, CFrame.new(0, 1.85, 0), C(150, 100, 62))
	piece(m, "CapRim", CYL, Vector3.new(0.14, 1.88, 1.88), CFrame.new(0, 1.9, 0) * UP, C(96, 64, 40))
	piece(m, "Stalk", CYL, Vector3.new(0.3, 0.14, 0.14), CFrame.new(0, 2.85, 0) * UP, C(96, 64, 40))
	for i = 0, 3 do dot(m, "Seed", 45 + 90 * i, -0.35, 0.3, C(236, 220, 170)) end
	done(m)
end
do -- 3 Frozen Cliffs, the Ice Egg: deep ice blue, a snow cap, three snow drops, two white six-armed snowflakes
	local m = egg("Egg_Ice", C(160, 196, 220))
	piece(m, "SnowCap", BALL, Vector3.one * 1.7, CFrame.new(0, 1.93, 0), C(244, 247, 250))
	for _, phi in ipairs({ 30, 150, 270 }) do bead(m, "SnowDrop", phi, 0.48, 0.26, 0.06, C(244, 247, 250)) end
	for _, phi in ipairs({ 0, 180 }) do
		for _, spin in ipairs({ 0, 60, 120 }) do
			piece(m, "Flake", nil, Vector3.new(0.05, 0.44, 0.06), onShell(phi, -0.3, 0, spin), C(244, 247, 250))
		end
	end
	done(m)
end
do -- 4 Volcano Ridge, the Lava Egg: ash grey, three small glowing-orange cracks, a dark ring round the tip, one lit
	-- ember (ash, not basalt: a basalt egg vanishes on the dark floor)
	local m = egg("Egg_Lava", C(110, 104, 100))
	for i = 0, 2 do
		local phi = 20 + 120 * i
		local a, b, c = { phi, -0.72 }, { phi + 10, -0.44 }, { phi - 2, -0.16 }
		seam(m, "Crack", a, b, 0.1, C(255, 170, 90))
		seam(m, "Crack", b, c, 0.1, C(255, 170, 90))
	end
	ring(m, "Vent", 0.85, 0.1, C(48, 42, 42))
	piece(m, "Ember", BALL, Vector3.one * 0.36, CFrame.new(0, 2.56, 0), C(255, 120, 50), true)
	done(m)
end
do -- 5 Sky Peak, the Celestial Egg: white stone, a gold band and upper band, three gold sparkles, a gold finial with a
	-- small light (no halo, no wings: no creatures, the owner's rule)
	local m = egg("Egg_Celestial", C(244, 240, 230))
	local gold = C(214, 178, 98)
	ring(m, "Band", 0, 0.26, gold)
	ring(m, "UpperBand", 0.55, 0.1, gold)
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
parts 2.06x2.78x2.06; Egg_Lava 9 parts 2.06x2.74x2.04; Egg_Celestial 11 parts 2.07x2.88x2.07` (boxes within 0.02;
computed offline from the same formulas, as the corners of every part's box). The file has 22 top-level local names
(RS, CS, C, A, rad, models, eggs, W, H, CYL, BALL, UP, piece, shell, onShell, dot, bead, seam, ring, egg, report,
done), far from Luau's 200.

### 7.2 `build/map.luau`, section EGGS (look only; every erng draw, `clearSpot`, the sizes and the prompt stay)
1. The section comment (the four lines from `-- Six eggs per zone` to `... rolling eggs pass through.`) becomes:
   ```lua
   -- Six eggs per zone (2 Small, 2 Medium, 2 Large) scattered over its stretch, clear of obstacles, gates and each other.
   -- Grabbing one starts the roll right there (Rolling). The world's egg is hand-built by build/eggs.luau
   -- (ReplicatedStorage.Models.Eggs, pivot at the bottom, Medium size); each gets a Plaza label here and a stone spot in
   -- PLAZA AREAS (design/eggs.md). A Medium egg is half an avatar tall; eggs never collide, so nobody trips over one
   -- and rolling eggs pass through.
   ```
2. `local SIZE_COLOR = {` and a comment above it: section 4.
3. The lines from `local top = h / 2` through the `end` of the fallback branch (the `else` with the plain ball)
   become (the fallback ball goes: a missing egg must stop the build, not quietly show a plain ball):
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
   		for _, p in ipairs(m:GetDescendants()) do -- (CanQuery false is new: the jump's ray must never see an egg part)
   			if p:IsA("BasePart") then p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false end
   		end
   		m.Name = size .. "Egg"; m.Parent = ef
   		body = m.PrimaryPart
   		local mcf, msize = m:GetBoundingBox()
   		top = mcf.Position.Y + msize.Y / 2 - body.Position.Y
   ```
   (`local body`, the line above `local top`, stays. `cf`, and so the egg's spot and turn, is drawn on the line above
   it, `local cf = Util.TrackFrame(x, z) * A(0, erng:NextNumber(0, math.pi * 2), 0)`, exactly as before.)
4. The label (from `local b = Instance.new("BillboardGui")` to the end of the TextLabel loop): section 4.
5. Nothing else in EGGS changes. LIFE's Hover line (`lively(e.Parent:IsA("Model") and e.Parent or e, "Hover", 0.5,
   2.8)`) does not change.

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
   full suite green (shared.md 1.1). Preconditions, checked by reading the files: `build/mapcheck.luau` holds Task 0's
   Plaza `do` block (shared.md 7.3) with `plazaReport`, `creature` and `inRollZone` (8.2's egg block goes inside it),
   and `build/map.luau` defines `Plaza.palette` in PLAZA AREAS and `Plaza.INK`, `Plaza.SUB`, `Plaza.PZ` before EGGS.
   If any is missing, stop and report: the eggs task runs after Task 0 and the five worlds.
2. Pin the spots before touching anything: add the `EggSpots` category (section 8.1) to `build/fingerprint.luau`, run
   `python3 tools/check.py build/fingerprint.luau` (exit 1 is normal; strip the prefix), check that every other line
   still equals the baseline, and append the `EggSpots=` line at the end of
   `.superpowers/sdd/2026-10-30-worlds-plaza/fingerprint-baseline.txt` (file line 11; line 1 is the shell command).
   Then set `DETAIL = "Eggs"`, run it again, save the output as
   `.superpowers/sdd/2026-10-30-worlds-plaza/eggs-detail-before.txt`; set `DETAIL = "EggSpots"`, run it again, save
   the output as `.superpowers/sdd/2026-10-30-worlds-plaza/eggspots-detail-before.txt`; set `DETAIL` back to `nil`.
3. Before-shots of the lineup (section 9): add `cameras.eggs` to `build/cameras.luau` and `cameras.md`, write
   `build/eggshow.luau`, run it with the old Blender eggs, shoot `shots/eggs-lineup-before.png` and
   `shots/eggs-rolling-before.png`, run it again to remove the rig. (The five `world<k>-egg-before.png` exist.)
4. Write `build/eggs.luau` (7.1) and run it: `python3 tools/push.py build/eggs.luau`; the result must match 7.1.
5. EggLook.lua (section 6), then push it: `python3 tools/push.py src/ServerScriptService/Game/EggLook.lua`.
6. map.luau: EGGS (7.2) and the `EggSpot` block (7.3).
7. mapcheck.luau and egglook.luau (section 8).
8. Rebuild: `python3 tools/push.py build/map.luau` (on a timeout: `wait_studio.sh`, never a second push).
9. Fingerprint: every line equals the baseline except `Eggs`, which must differ only as 8.1 allows (check it against
   `eggs-detail-before.txt` with `DETAIL = "Eggs"`, and report the largest body X/Z shift). `Solids` and `Tags`
   (EggPedestal=30) must be equal. `EggSpots` must be equal, or differ only by 8.1's one-rounding-unit rule (check it
   against `eggspots-detail-before.txt` with `DETAIL = "EggSpots"`); anything more stops the task. Then replace
   baseline line 5 (`Eggs=...`), and line 11 if `EggSpots` differed by rounding, with the new lines, and delete both
   detail files.
10. The full suite (shared.md 1.1): green, with `serversize` the known FAIL.
11. After-shots and review (section 9); fix and retake until every view passes.
12. Remove the Blender egg sources (section 10, last group), push `src/ReplicatedStorage/ModelPalette.lua`, and run
    the edit-mode suite once more (modelstest must still PASS).
13. Report: the eggs.luau result line, the fingerprint lines, mapcheck's PASS, one line per shot pair.

## 8. Checks to change or add

### 8.1 `build/fingerprint.luau`: pin the spots, then let the egg box change
The `Eggs` line hashes the body's position and the model's box, so new egg models must change it (new boxes; and
models.luau put the old pivot at the bottom centre of the Blender model's box, which was not centred on the body, so
the old body stood a little off the pivot in X and Z: Forest's 2.106 x 2.127 box round a 2.0 body allows up to about
0.06 on a Medium egg and 0.09 on a Large one). What gameplay
reads must not change: where each egg was put (the erng spot and turn), its world, size and prompt. A new category pins
exactly that, keyed on the model's pivot, which `m:PivotTo(cf)` sets to the drawn `cf` whatever the model looks like.
Add it right after Task 0's `emit("Tags", tagCounts)` and before `if DETAIL then` (no new top-level local):

```lua
-- (eggs task) where each egg was put and what its prompt does: the model's pivot (its spot on the path and its turn,
-- both drawn from erng), World, Size and the prompt. The egg models may change look and box; these may not.
emit("EggSpots", map(tagged("EggPedestal"), function(p)
	local prompt = p:FindFirstChildOfClass("ProximityPrompt")
	local at = p.Parent:IsA("Model") and p.Parent:GetPivot() or p.CFrame
	return cf(at) .. "|" .. attrs(p, { "World", "Size" }) .. "|" .. (prompt and table.concat({ prompt.ActionText,
		prompt.ObjectText, val(prompt.HoldDuration), val(prompt.MaxActivationDistance), tostring(prompt.RequiresLineOfSight) }, ",")
		or "noprompt")
end))
```

Baseline: appended as file line 11 before anything else changes (7.5 step 2). After the new eggs every other line is
equal, and:
- **`EggSpots`** is equal, or differs only by rounding. `cf()` rounds to 0.01 stud and 0.01 degree, and `GetPivot()`
  is recomputed as `body.CFrame * PivotOffset`; the new `PivotOffset` (the body's bottom, 1.3 under its centre, times
  the Scale) differs from the old Blender one, and at |z| 900-1470 a float32 step is about 1.2e-4, so with 30 eggs x 6
  numbers one may cross a rounding edge with no egg moved. So if the line differs, diff it with `DETAIL = "EggSpots"`
  against `eggspots-detail-before.txt`, item by item (sorted, so the same egg sits on the same row): accept only when
  every item's World, Size and prompt text are equal and each of its six numbers differs by at most 1 unit (0.01 stud,
  0.01 degree; angles compared round the circle, so -18000 and 17999 are 1 apart). Anything more means an egg moved:
  stop. An accepted line replaces baseline line 11.
- **`Eggs`** differs, and is accepted only when, egg by egg (`DETAIL = "Eggs"` against `eggs-detail-before.txt`):
  World, Size and the prompt's hold and range are equal, the box is the new egg's (section 5.7 times the size's
  Scale), and the body position differs by at most 0.15 in X and in Z (Y is free: nothing reads it) while that egg's
  `EggSpots` item is equal (or within rounding). The new body stands exactly on the pivot, so a shift is the old
  model's box offset (above), not a moved egg: report the largest shift measured; anything over 0.15 stops. A shift of
  that size moves the ball a grab starts by the same hair, and mapcheck's ball checks re-measure it (8.2).
Then baseline line 5 is replaced by the new `Eggs=` line (7.5 step 9). From then on "fingerprint equal" means all ten
fingerprint lines (file lines 2-11).

Ruling (gameplay #3, narrow the `Solids` exclusion to the egg Models): not done. `Solids` keeps the meaning Task 0
pinned (it skips all of `Map/Eggs`); the spots' and eggs' flags are checked on every mapcheck run instead, by 8.2's
`egg decor flags` and `egg spot flat`, and 7.2's clone loop now also sets `CanQuery = false`.

### 8.2 `build/mapcheck.luau`
**Kept as they are, and why they still pass** (lines 93-151): count and sizes, zone, on the path, clear of the gates
(the spots are the same erng draws); never blocks (CanCollide false); has a prompt (unchanged); label above the egg
(`SizeOffset (0, 0.5)`, `StudsOffsetWorldSpace.Y = top + 0.3`, `top` from the new box); clear of obstacles, ball clear
of obstacles and of the boulders' sweeps (same spot; the body moves at most about 0.1, the old box offset of 8.1, and
these checks re-measure it);
Medium half an avatar (`Size.Y * SpecialMesh.Scale.Y` = 2.6 x 1). Also unchanged and still passing: `material`
(SmoothPlastic, Neon), `studs` (it skips `NoStuds`; the spots get their studs from the STUDS pass), `inside wall`,
`lively motion` / `lively models stream whole` / `lively area` (6 Hover per area: the same 30 `lively` calls), `glows`
(no egg part is tagged `Glow`), `decor flags in Stadium` (nothing new in Stadium).

**New: one egg block, always on.** Put it inside Task 0's Plaza `do` block (shared.md 7.3), after its
`for k = 0, NW do ... end` loop and before that block's `end`, so `creature` and `inRollZone` are in scope. It does not
depend on any area switch. Its names (`templates`, `count`, `plainEgg`) are locals of its own `do`:

```lua
	-- the eggs (design/eggs.md section 8), whatever the area switches say: hand-built models with nothing EggLook would
	-- drop, one flat stone spot each, the Plaza label, no creature names; and the screenshot rig never left in the place
	do
		local templates = RS:FindFirstChild("Models") and RS.Models:FindFirstChild("Eggs")
		local function count(m)
			local n = 0
			for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
			return n
		end
		local function plainEgg(m) -- plain parts out of every query, a smooth Body ellipsoid, at most one small light
			local body = m.PrimaryPart
			local mesh = body and body:FindFirstChildOfClass("SpecialMesh")
			check("egg body", body and body.Name == "Body" and body.ClassName == "Part" and body.Shape == Enum.PartType.Block
				and mesh and mesh.MeshType == Enum.MeshType.Sphere and mesh.Scale == Vector3.one and mesh.MeshId == ""
				and mesh.TextureId == "", m:GetFullName())
			local lights = 0
			for _, d in ipairs(m:GetDescendants()) do
				check("no creatures", not creature(d.Name), d:GetFullName())
				check("egg is plain", not (d:IsA("Texture") or d:IsA("Decal") or d:IsA("SurfaceAppearance")), d:GetFullName())
				if d:IsA("BasePart") then
					check("egg is plain", d.ClassName == "Part" and CS:HasTag(d, "NoStuds") and not CS:HasTag(d, "Lively")
						and not CS:HasTag(d, "Glow") and (d.Material == Enum.Material.SmoothPlastic or d.Material == Enum.Material.Neon),
						d:GetFullName())
					check("egg decor flags", d.Anchored and not d.CanCollide and not d.CanTouch and not d.CanQuery, d:GetFullName())
					if d.Material == Enum.Material.Neon then
						lights += 1
						check("egg small lights", math.max(d.Size.X, d.Size.Y, d.Size.Z) <= 2.5, d:GetFullName())
					else
						check("egg palette", select(2, d.Color:ToHSV()) <= 0.75, d:GetFullName())
					end
				end
			end
			check("egg parts", count(m) >= 5 and count(m) <= 12 and lights <= 1,
				("%s: %d parts, %d lights"):format(m:GetFullName(), count(m), lights))
		end
		check("egg show removed", workspace:FindFirstChild("EggShow") == nil, "workspace.EggShow: run build/eggshow.luau again")
		for _, world in ipairs(Config.Worlds) do
			local t = templates and templates:FindFirstChild(world.EggModel)
			check("egg template", t and t:IsA("Model") and t.PrimaryPart, "ReplicatedStorage.Models.Eggs." .. world.EggModel)
			if not (t and t:IsA("Model") and t.PrimaryPart) then continue end
			plainEgg(t)
			local body = t.PrimaryPart -- a Medium egg standing on its pivot, with nothing EggLook.Dress would drop
			check("egg template size", (body.Size - Vector3.new(2, 2.6, 2)).Magnitude < 0.01
				and (t:GetPivot():PointToObjectSpace(body.Position) - Vector3.new(0, 1.3, 0)).Magnitude < 0.01, t:GetFullName())
			for _, d in ipairs(t:GetDescendants()) do
				if d:IsA("BasePart") then
					local o = body.CFrame:PointToObjectSpace(d.Position)
					check("egg rolls whole", Vector2.new(o.X, o.Z).Magnitude + math.max(d.Size.X, d.Size.Z) / 2 <= 1.2 * body.Size.X / 2,
						d:GetFullName())
				end
			end
		end
		for _, body in ipairs(CS:GetTagged("EggPedestal")) do
			local m, size = body.Parent, tostring(body:GetAttribute("Size"))
			local world, def = Config.Worlds[body:GetAttribute("World")], Config.EggSizes[size]
			local t = world and templates and templates:FindFirstChild(world.EggModel)
			local ok = m:IsA("Model") and t and def
			check("egg model", ok and m.Name == size .. "Egg" and m.PrimaryPart == body and count(m) == count(t), body:GetFullName())
			if not ok then continue end
			plainEgg(m)
			-- the body rises 1.3 x Scale from the egg's spot, square to the slope: a grab starts the roll where it always did
			check("egg body on its spot", (m:GetPivot():PointToObjectSpace(body.Position) - Vector3.new(0, 1.3 * def.Scale, 0)).Magnitude
				< 0.02, body:GetFullName())
			local spots = 0
			for _, s in ipairs(m.Parent:GetChildren()) do
				local d = s:IsA("Model") and s.Name == "EggSpot" and s:GetPivot().Position - m:GetPivot().Position
				if not d or Vector2.new(d.X, d.Z).Magnitude > 0.05 then continue end
				spots += 1
				check("egg spot", #s:GetChildren() == 2 and s:FindFirstChild("SpotRim") and s:FindFirstChild("SpotStone"), s:GetFullName())
				for _, p in ipairs(s:GetChildren()) do
					check("egg spot flat", p:IsA("BasePart") and not p.CanCollide and not p.CanTouch and not p.CanQuery
						and #CS:GetTags(p) == 0 and not inRollZone(p), p:GetFullName())
				end
			end
			check("egg spot", spots == 1, ("%s has %d spots"):format(m:GetFullName(), spots))
			local label = body:FindFirstChild("EggLabel")
			local panel = label and label:FindFirstChild("Panel")
			local title = panel and panel:FindFirstChild("Title")
			local luck = panel and panel:FindFirstChild("Line") and panel.Line:FindFirstChild("Luck")
			check("egg label", label and label:IsA("BillboardGui") and label.MaxDistance == 60 and panel
				and panel.BackgroundColor3 == Color3.fromRGB(247, 240, 225) and title and title.Text == world.Egg:upper()
				and title.TextColor3 == Color3.fromRGB(59, 42, 29) and luck
				and luck.Text == ("%s  ·  +%d%% LUCK"):format(size:upper(), math.round(def.Luck * 100)), body:GetFullName())
		end
	end
```

`RS`, `CS`, `Config`, `M`, `Util` and `check` are mapcheck's own top-level names (RS is used at line 155). The checks fail
with the full name of the first offender, as the rest of mapcheck does. With the old Blender eggs this block fails
(`egg body`, `egg is plain`, `no creatures` on `Halo`/`Wings`), so it goes in with the new eggs, in the same commit
(7.5 step 7). When the cleanup (shared.md 1.5) widens `no creatures` to all of `workspace.Map`, it may drop the
`Map/Eggs` exception if the eggs task is already done: no egg name is a creature word any more.

### 8.3 `build/egglook.luau`
As section 6: `offShell` on the ellipsoid, plus `ellipsoid body`, `keeps every piece` (the dressed egg has as many
parts as its template: Dress dropped nothing) and `hand-built` (no MeshPart). The five existing checks stay.

### 8.4 Unchanged, and must stay green
`build/modelstest.luau` (a sandbox with a fake `Egg_Grassy__Body` MeshPart; it reads `Palette[name] or {}`, so it
passes without the `Egg_*` palette lines); `build/selftest.luau`; the playtests, in particular `checks/eggs.luau` (a
Large world-1 egg starts a 13-stud roll within 8 studs: same spot), `checks/jump.luau` (no egg or spot part answers
the jump's ray: CanQuery false), `checks/hatch.luau`, `checks/gate.luau`, `checks/rollcam.luau` (the camera behind a
dressed ball).

## 9. Screenshots (build/cameras.luau)

Shoot as shared.md 8.1 says (FieldOfView 70, `CFrame.lookAt(eye, target)`, CameraType Scriptable then back to Fixed,
the 2260 x 768 window, edit mode right after a full rebuild, Studio's window visible; a white viewport is a failed
capture). Files go in `.superpowers/sdd/2026-10-30-worlds-plaza/shots/`; a before-shot is never overwritten.

### 9.1 The views
| View | Eye -> target | Before | After | What it shows |
|---|---|---|---|---|
| `egg`, worlds 1-5 (exist: `cameras[k].egg`) | as in `build/cameras.luau` (about 10 studs from the first `LargeEgg` of `Map/Eggs/World<k>`) | `world<k>-egg-before.png` (exist) | `world<k>-egg.png` | one Large egg close up: its look, its label, its spot |
| `foot`, worlds 1-5 (exist) | as in `build/cameras.luau` | `world<k>-foot.png` (the world task's after-shot) | `world<k>-foot-eggs.png` | the whole zone from its foot: every egg and spot in context, the path still clear |
| `eggs.lineup` (new) | (0, 1203, 17) -> (0, 1201.5, 8) | `eggs-lineup-before.png` | `eggs-lineup.png` | the five Medium eggs side by side (rig 9.2) |
| `eggs.rolling` (new) | (0, 1216, 22) -> (0, 1206.5, -14) | `eggs-rolling-before.png` | `eggs-rolling.png` | the five rolling looks on 13-stud balls (rig 9.2) |

The `egg` views need no new numbers: the Large eggs' spots are the same erng draws. Add the new pair to
`build/cameras.luau` as a field of the returned table, next to Task 0's `hub`:

```lua
	-- the egg lineup far above the map (build/eggshow.luau; design/eggs.md section 9)
	eggs = {
		lineup = { eye = Vector3.new(0, 1203, 17), target = Vector3.new(0, 1201.5, 8) },
		rolling = { eye = Vector3.new(0, 1216, 22), target = Vector3.new(0, 1206.5, -14) },
	},
```
and two rows to `cameras.md`.

### 9.2 The lineup rig, `build/eggshow.luau` (new, edit mode; complete)
Run it once to build `workspace.EggShow`, shoot both views, run it again to remove it. mapcheck fails while it exists
(8.2, `egg show removed`), so it cannot be left in the owner's place. It touches nothing else and draws no map stream.

```lua
-- Edit mode: the five world eggs side by side for the eggs screenshots (design/eggs.md section 9), 1,200 studs above
-- the map (its summit is about 300 up): in front, each world's Medium egg as it stands on the path; behind, each
-- world's rolling look on a 13-stud ball (EggLook.Dress, as a Large egg rolls). Run once to build workspace.EggShow,
-- shoot cameras.eggs.lineup and cameras.eggs.rolling, run again to remove it. mapcheck fails while it exists.
local RS = game:GetService("ReplicatedStorage")
local old = workspace:FindFirstChild("EggShow")
if old then old:Destroy(); return "PASS EggShow removed" end
local tmp = Instance.new("Folder")
RS.Config:Clone().Parent = tmp
local Config = require(tmp.Config)
tmp:Destroy()
local EggLook = require(game:GetService("ServerScriptService").Game.EggLook:Clone())
local Y = 1200
local show = Instance.new("Folder"); show.Name = "EggShow"; show.Parent = workspace
local ground = Instance.new("Part")
ground.Name = "ShowGround"; ground.Anchored = true; ground.Size = Vector3.new(130, 1, 44); ground.CFrame = CFrame.new(0, Y - 0.5, -6)
ground.Color = Color3.fromRGB(110, 210, 80); ground.Material = Enum.Material.Plastic; ground.TopSurface = Enum.SurfaceType.Studs
ground.Parent = show
for k, world in ipairs(Config.Worlds) do
	local m = RS.Models.Eggs[world.EggModel]:Clone()
	m:PivotTo(CFrame.new((k - 3) * 4.5, Y, 8)); m.Parent = show
	local ball = Instance.new("Part")
	ball.Name = "ShowBall"; ball.Shape = Enum.PartType.Ball; ball.Size = Vector3.one * 13; ball.Anchored = true; ball.CanCollide = false
	ball.CFrame = CFrame.new((k - 3) * 24, Y + 6.5, -14); ball.Parent = show
	EggLook.Dress(ball, k)
end
return "PASS EggShow built: shoot cameras.eggs.lineup and cameras.eggs.rolling, then run this again to remove it"
```

The front row spans x -10 to 10 (eggs 4.5 apart); the back row's eggs lie across x, about 20 long on a 13-stud ball,
24 apart (4 studs clear between tips). The lineup eye sits 9 studs in front of the eggs; the rolling eye looks over the
front row (its sight line passes 9 studs above it). Before-shots use the old Blender eggs and the old EggLook (7.5
step 3); after-shots the new ones.

### 9.3 Review (one line per pair in the task report; a view that fails is fixed and retaken)
A pair passes when:
1. each egg reads as its world's egg at a glance: cream with a green band and sprout; moss green with a timber cap;
   deep ice blue with a white snow cap; ash grey with glowing-orange cracks and a lit tip; white stone and gold; and
   in every `foot` view each of the six eggs can be picked out from its floor (the Ice and Lava eggs especially);
2. calm: no saturated colour, at most one small light on an egg, nothing glossy or glowing in large areas;
3. no creature or creature part anywhere (no halo, no wings, nothing face-like);
4. the label is a cream panel with walnut letters and a short red dash, readable in the `egg` view, clear of the egg;
5. the spot lies flat and low, centred under its egg, in its world's stone, and is the only new thing on the path
   (`foot`: the floor is as open as in the world task's shot, eggs and spots aside);
6. the egg stands where it stood (the `egg` view frames it the same way as its before-shot; the fingerprint's
   `EggSpots` line, equal or within 8.1's one-unit rounding rule, is the proof);
7. `eggs.rolling`: every egg lies across its ball, as wide as the ball, all its pieces there, nothing sticking out of
   the ball's sides beyond the egg's own tips;
8. the eggs match the hub's finish (smooth painted pieces, the Plaza palette) and look like one family.

## 10. Removed things

From the game:
- The five Blender egg templates in `ReplicatedStorage.Models.Eggs` (96 MeshParts across the 30 eggs in the map),
  replaced by hand-built Models of the same names.
- With them, every old egg region: Grassy `Spots` and `Sprout`; Forest `Leaves` and acorn `Cap` meshes; Ice `Frost`
  and the Glass `Crystals`; Lava's Neon `Cracks` and the Neon `Magma` patch on its top; Celestial's Neon `Stars`, Neon
  `Halo` and `Wings` (the creature parts).
- The 96 stud Textures the STUDS pass put on the egg MeshParts.
- The old label: the egg name in `world.EggColor` with a black outline and the luck line in bright `SIZE_COLOR`
  (220, 220, 220) / (90, 210, 255) / (255, 205, 50) with a black outline. (`SIZE_COLOR` stays, muted, for the dot.)
- The fallback egg in EGGS (a Ball in `world.EggColor` with a stretched Sphere mesh, built with `part`, so queryable):
  a missing template now stops the build with a message naming `build/eggs.luau`.
- EggLook.Crack's raycast against the body (and its CanQuery toggling): the shell is computed exactly.

From the repository (7.5 step 12), so that no re-export or re-import can bring the Blender eggs back over the
hand-built ones:
- `assets/blender/eggs.py` and `assets/eggs.fbx`.
- In `assets/blender/export.py`: `"eggs.py"` from the exec list (line 9), the `("Eggs", "eggs.fbx")` pair (line 15),
  `"eggs.fbx"` from the size print (line 32), and `assets/eggs.fbx, ` from the header comment (line 2). If the saved
  `assets/blender/models.blend` still holds an `Eggs` collection, delete it in Blender before the next export.
- The five `Egg_*` lines of `src/ReplicatedStorage/ModelPalette.lua` (53-57); push the file. (`kit.py`'s `Egg` class
  stays: `structures.py` uses it for the shop's eggs.)

Kept on purpose: every egg spot, turn and size, the prompts, the tags and attributes, the Hover, `Config.Worlds`
(`EggColor` still tints the hidden ball and the chat line), `Config.EggSizes`, `EggLook.Dress`'s reach rule and its
fallback spots, the crack look.

## 11. Part estimate

**348 parts in `Map/Eggs`** (288 in the 30 egg models + 60 in the 30 spots; per world 66 / 60 / 78 / 66 / 78), plus
48 template parts in `ReplicatedStorage.Models.Eggs` that are never drawn. Neon: 12 small points in the map (one per
Lava and Celestial egg). No Texture, no MeshPart, no Glass. Replaces 96 MeshParts and 96 Textures. Nothing is added
to any area's Plaza roots, so no world budget of shared.md section 6 changes.

## 12. Risks and open questions

1. **`Model:ScaleTo` and a Sphere SpecialMesh.** The body's look depends on the mesh's `Scale` staying (1, 1, 1)
   while its part grows. Both cloners reset it after scaling (7.2, section 6), and mapcheck and egglook.luau check it,
   so either engine behaviour gives the same egg.
2. **The `Eggs` fingerprint line changes by design.** The new `EggSpots` line (pinned before anything changes) is the
   proof that no egg moved; `Eggs` is re-baselined only under 8.1's rule. A reviewer should not read a changed
   `Eggs` line as a moved egg.
3. **The body is a true ellipsoid**, not the old tapered egg: the Blender egg's upper half was about 12% slimmer than
   its lower half at the same distance from the middle (`kit.py` `Egg.k(t) = 1 - 0.12 t`). Plain parts cannot taper a
   single body, and two overlapping bodies would break the exact shell that the cracks, Dress's width and mapcheck's
   height rule rely on. Every new egg marks its top (sprout, acorn cap, snow cap, vent and ember, upper band and finial), so
   it still reads as an upright egg; the shots (9.3, rule 1) are where the owner judges it.
4. **Label pixels.** 184 x 54 px, offset-sized like today's 210 x 44; LuckiestGuy is wide, so CELESTIAL EGG sets the
   title size, 17 px, which the `UITextSizeConstraint` gives every title. If the `egg` shots show it too small, widen
   the panel to 200 px and raise `MaxTextSize` to 18; nothing else moves.
5. **Ice and Lava egg contrast.** The Ice egg is deep `iceDk` blue with white snow pieces on a pale floor; the Lava
   egg is ash grey with warm `glow` cracks (0.10 wide, SmoothPlastic) on a dark `stoneDk` spot on a near-black floor,
   with one Neon ember on the tip. Rule 9.3 #1 checks in every `foot` view that each egg can be picked out. If one
   still sinks, show the owner the shot before changing colours. Turning the Lava cracks Neon (6 more small lights per
   egg; the `egg parts` limit of one light would rise to 7 for Egg_Lava only) is not proposed: one light per egg is the
   Plaza rule.
6. **The hover cost** rises from about 3.4 to about 10 moved parts per egg (7.4); still small next to the area movers.
7. **Order with the cleanup** (shared.md 1.5): independent. Before the cleanup the egg block sits in the Plaza block
   but runs regardless of the switches; after it, the same. The `EggSpot` block reads `Plaza.palette`, which both
   states keep.
8. **No Studio here.** Every number was computed offline from the formulas in 7.1 (boxes, reach, saturations); the
   eggs.luau result line (7.1) is the first live confirmation.

## Revision log
- gameplay #1 (EggSpots rounding): 8.1 and 7.5 steps 2 and 9: an `EggSpots` before-detail is saved; a differing line
  is accepted only when every item differs by at most one rounding unit (0.01 stud / 0.01 degree) with World, Size
  and prompt equal; otherwise stop.
- gameplay #2 (gate band): section 3 "Why it is safe" now covers the 15-stud gate band (Large spot ~10.9 from a gate).
- gameplay #3 (spot flags in the fingerprint): 7.2's clone loop sets `CanQuery = false`; Ruling in 8.1: `Solids` not
  narrowed, mapcheck's egg block checks the flags.
- gameplay #4 (cracks under caps): section 6 edit 5, `EggLook.Crack` redraws a direction with more than 0.5 along the
  long axis.
- gameplay #5 (body offset unverified): 8.1 explains the old box-centre pivot (up to ~0.09 on Large) and step 9 reports
  the largest body X/Z shift.
- plaza #1 (Ice/Lava contrast): Ice body `iceDk` (160, 196, 220) with white `snow` flakes; Lava body `ash`
  (110, 104, 100), cracks `glow` (255, 170, 90) 0.10 wide (not Neon), Neon ember `pal.ember`; world 4 spot centre
  `stoneDk`; rule 9.3 #1 checks every egg can be picked out in the `foot` views; Lava box now 2.06 x 2.74 x 2.04.
- plaza #2 (title size): `UITextSizeConstraint` MaxTextSize 17 on the title, so every title is 17 px.
- plaza #3 (sub-line legibility): `Plaza.INK`, TextSize 14, row 14 tall (4 px clear at the bottom).
- plaza #4 (palette values): Grassy blossoms world 1 `bloom[2]`/`bloom[3]` (white dropped: invisible on cream);
  Forest body `moss` (96, 140, 80); colour sources stated in 5.7.
- plaza #5 (ember size): corrected to 2.34 on a rolling Large egg (1.8 is Medium).
- plaza #6 (round leaves): leaves are narrow Blocks 0.06 x 0.34 x 0.16.
- plaza #7 (Celestial busy): `Ring` renamed `UpperBand`; drop it if the shot reads busy.
- build #1 (leaf tilt): angles swapped (+x rad 125, -x rad 55): inner ends on the stem, a V.
- build #2 (ember size): as plaza #5.
- build #3 (stale line numbers): section 1 says numbers are hints; sections 4 and 7.2 name text anchors.
- build #4 (mapcheck Plaza block precondition): 7.5 step 1 checks Task 0's mapcheck Plaza block and `Plaza` names.
- build #5 (counts): 22 top-level local names; "all ten fingerprint lines (file lines 2-11)".
- build #6 (0.05 X/Z limit): limit 0.15 while the egg's `EggSpots` item holds; the measured shift is reported.
- shared A9: section 2 and the summary state the body (a Sphere SpecialMesh on a Block) is the allowed exception; every
  Ball part is uniform.
