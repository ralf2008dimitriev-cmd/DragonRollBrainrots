FINAL (critiqued by gameplay, plaza and build critics; revised)

# World 5, Sky Peak, in the Plaza way

Builds on `design/shared.md` (called "shared" below; its section numbers are written S4.3 and so on). The builder
builds area 5 from shared plus this doc. Line numbers are today's `build/map.luau` (2,407 lines) and
`build/mapcheck.luau` (1,213 lines).

Zone 5 runs from z = -1190 (its downhill edge: the gate) to z = -1470 (the summit). The canyon walls run on 25 studs past
it, to the summit's end wall at z = -1495. Floor height: `Util.TrackY(z) = (-70 - z) * 3 / 14`. So TrackY(-1190) = 240,
TrackY(-1330) = 270 and TrackY(-1470) = 300 (the value is clamped at 300 behind the summit).

## 0. Identity and what changes, in short

Sky Peak is the summit: white stone and gold, clouds, floating isles, stars. Today it says this very loudly. The before
shots (`shots/world5-*-before.png`) show about 50 Blender props (voxel clouds, neon-yellow stars, floating islands,
a rainbow), purple cotton-candy trees, two Neon "light falls", two giant sky beams, eight wall builds (four temple fronts
and four golden wings with Neon halos), marble pillars with gold zigzags every 18-40 studs, 23 floating gold ledges, and
white cloud puffs round every obstacle.

The Plaza version keeps every sign of the summit and calms the rest:
- White stone and gold stay, as architecture you could build: marble pilasters high on the cliffs, a small temple door
  at the cliff's foot, a marble balcony with a dark-gold door up the other wall, fallen marble columns as the logs,
  star stones as two of the landmarks, a colonnade of pilasters across the summit's end wall.
- Clouds stay, fewer: two sky clouds, a cloud bank as the giant, a low cloud bank as one landmark, one small wisp at
  the foot of each standing obstacle.
- Floating isles stay: three small isles hover over the wall tops and bob gently (the only `Bob` in the map), and two
  landmarks become isles that have come to rest on the path.
- Stars stay as gold star medallions on the star stones, a cream star on the gate banners, and the Sparkles particles.
- The light fall becomes one pale-gold Water fall (S4.9), with its own waterfall sound.
- Gone: the golden wings (wings are a creature part), the rainbow, the two sky beams, every Neon slab, the purple trees,
  every Blender prop, the ledges, the gold zigzags, six of the eight wall builds, one of the two falls.

Gameplay does not change: no collider, egg, gate, path part or canyon wall moves (S2). Every new part is made with
`deco` and draws only from area 5's own streams (`Plaza.rng(5, purpose)`, seeds 1501-1504).

## 1. Palette and kit

### 1.1 Colours
The area palette is shared's `Plaza.palette[5]` (S5.2), unchanged. The values this doc uses:

| key | RGB | used for |
|---|---|---|
| `stone` | (242, 238, 228) | marble: columns, slabs, pilasters, steps |
| `stoneDk` | (214, 206, 190) | plinths, corbels, back walls |
| `wood` / `woodDk` | (196, 160, 110) / (150, 116, 76) | sign and odds board timber, caps and posts |
| `rope`, `metal`, `brass` | (226, 206, 160), (150, 128, 90), (214, 178, 98) | sign ropes, lamp metal, lantern tops |
| `glow` | (255, 244, 205) | every Neon lamp (all at most 2.5 studs) |
| `cloth` | (224, 206, 150) | the gate banners |
| `patch`, `track` | (240, 238, 230), (214, 238, 206) | `Footing`, `SweepTrack` |
| `rock` / `rockDk` | (226, 220, 206) / (196, 188, 170) | boulders, isle rock |
| `cut` | (230, 206, 160) | the cut ends of the fallen columns |
| `leaf`, `leaf2`, `leaf3` | (150, 196, 140), (170, 210, 160), (128, 176, 120) | sage crowns and shrubs |
| `bloom` | { (255, 255, 255), (255, 236, 170) } | blossoms: white and pale gold |
| `gold` / `goldDk` | (214, 178, 98) / (176, 142, 74) | gold rings, capitals, stars, the temple door / the balcony door, star edge |
| `cloud` | (250, 250, 252) | clouds, upper puffs |
| `water`, `rim` | (250, 236, 190), (226, 220, 206) | the fall and its rim stones |

Three world-only colours, as locals of the world block (all under 0.75 saturation; the highest is 0.17):
`TRUNK = C(204, 192, 170)` (pale bark, like today's Tree_Sky trunks), `CLOUD_DK = C(232, 234, 240)` (the shaded lower
puffs of a cloud), `CREAM = C(247, 240, 225)` (the sign cream, for the banner star).

Ruling (plaza #4, make them palette keys): kept as locals. shared.md is final and its `Plaza.palette` is written into
the code byte for byte (S5.2), so this doc cannot add `trunk` or `cloudDk` to `Plaza.palette[5]`; shared's `bark`
(150, 116, 76) is a dark walnut that would lose the pale Sky trunks. There is no shared cream constant to reuse: the
hub's sign code writes `C(247, 240, 225)` inline (map.luau 195, 1169, 1230), and `CREAM` is exactly that value. If a
later shared revision adds the keys, the three locals become `pal.trunk`, `pal.cloudDk` and that constant, with no other
change.

`Config.Themes[5]` does not change (S5.1): the mint floor (175, 240, 170), the tan soil (235, 205, 150), the mint wall
grass and the white, gold and cream strata (250, 245, 235), (230, 195, 120), (240, 232, 215) stay. They already carry
the summit's colours.

### 1.2 The block in PLAZA AREAS (S3.4, S4.1)
One `do ... end` block after world 4's. It declares 15 locals (limit 40):

```lua
do -- world 5, Sky Peak (design/world5.md): white stone and gold, clouds, floating isles, stars
	local pal = Plaza.palette[5]
	local TRUNK, CLOUD_DK, CREAM = C(204, 192, 170), C(232, 234, 240), C(247, 240, 225)
	local UP = A(0, 0, rad(90))  -- a Cylinder (its axis is X) stood upright
	local OUT = A(0, rad(90), 0) -- a Cylinder's axis turned along Z (out of a wall, in a build's frame)
	local state = { nook = 0, top = 0, rl = nil, pil = {} } -- counters that alternate the nook and wall-top kinds; the life stream for the builds; the last pilaster's d per canyon wall
	local function ball(parent, name, d, cf, colour)
		return deco({ Name = name, Shape = Enum.PartType.Ball, Size = Vector3.one * d, CFrame = cf, Color = colour, Parent = parent })
	end
	local function cyl(parent, name, len, d, cf, colour) -- len along the cylinder's own X
		return deco({ Name = name, Shape = Enum.PartType.Cylinder, Size = Vector3.new(len, d, d), CFrame = cf, Color = colour, Parent = parent })
	end
	local function block(parent, name, size, cf, colour)
		return deco({ Name = name, Size = size, CFrame = cf, Color = colour, Parent = parent })
	end
	local function model(name, pivot)
		local m = Instance.new("Model"); m.Name = name; m.WorldPivot = pivot
		return m
	end
	local function put(b, name, size, x, y, z, colour, shape, turn) <section 9> end
	local templeDoor, belvedere -- the two wall builds' draw functions (section 9)
	<section 9's two functions: templeDoor = function(b) ... end; belvedere = function(b) ... end>
	local kit = { <sections 2-10> }
	Plaza.build[5] = function(k) <section 11> end
end
```

Rules every piece below follows: all Balls are round (`Vector3.one * d`), all Cylinders have equal Y and Z; every part is
SmoothPlastic (STUDS turns it to studded Plastic) except the five Neon lamps; no part is Glass except the cascade's own
three; no MeshParts, Decals or Textures; no part name is an old dressing name (S4.0) or contains a creature word.

## 2. The LEVEL sign and its support

Built by the shared `Plaza.levelSign(sf, 5, kit, rl)` (S4.2). Nothing world-only. For world 5 that means:
- Where: `zs = signZ(5) + 3.5 = -1190.5`; the board's centre `yb = Util.TrackY(-1194) + 50 = 290.86` (the `sign`
  camera's target is (0, 290.9, -1190.5)).
- Support: two `SignPad` stone blocks 5 wide and 5 deep on the wall grass at x = -104 and x = 104 (`pal.stoneDk`), the
  `SignBeam` 216 x 2.4 x 2.4 resting on them (`pal.wood`, pale oak), two `BeamCap` end plates (`pal.woodDk`).
- Hanging part `SignHang`: `LevelBoard` 60 x 13 x 0.6 (`pal.wood`), `BoardCap` 61.2 x 0.5 x 1.1 (`pal.woodDk`), two
  `SignRope` (`pal.rope`) and two `RopeHook` (`pal.metal`). It swings `rad(1)` over 6 s about the beam.
- Faces (both sides, PixelsPerStud 18): "LEVEL 5" in `SUB`, "SKY PEAK" in `INK`, the red dash at 0.72, and
  "1.50K SPEED" in `INK` (`Util.Format(1500)`).
- 11 parts, 1 swing. Replaces the 90 x 16 grey `Banner` with gold trim, its rope hangers and its eight cloud balls.

## 3. The gate surroundings (z -1190)

Built by the shared `Plaza.gatePillars(sf, 5, kit, rl)` (S4.3) at `z0 = zoneStart(5) = -1190`, every part centred at
z = -1190 exactly (so the lanterns count in area 5). The `Gate` part (ForceField, 220 x 26 x 1.5) is not touched.
- Each pillar at x = -97.8 and x = 97.8, its bottom at `Util.TrackY(-1187.5) - 0.1 = 239.36`: `Plinth` 5 x 1.4 x 5
  `pal.stoneDk`, `GatePillar` 3.4 x 22 x 3.4 `pal.stone` (white marble), `Capital` 4.6 x 1 x 4.6 `pal.stoneDk`,
  `LanternBase` 1.8 x 0.35 x 1.8 `pal.metal`, `GateLantern` 1.2 x 1.6 x 1.2 Neon `pal.glow` (glow 5 s, depth 0.3),
  `LanternCap` 1.7 x 0.45 x 1.7 `pal.metal`, `LanternTop` Ball 0.45 `pal.brass`.
- Banners: an iron `BannerBar` and a `GateBanner` Model with its `Cloth` 2.4 x 8 x 0.1 in `pal.cloth` (pale gold),
  swinging 0.12 rad over 4.5 s.
- The emblem, `kit.emblem(gui)`: a cream eight-point star with a thin dark-gold edge. Four Frames, all named `Star`,
  centred at `UDim2.fromScale(0.5, 0.36)` (upper third, like the hub's leaf). Sizes are in pixels so the squares stay
  square on the 96 x 320 px cloth: two `pal.goldDk` squares of 44 px (Rotation 0 and 45, ZIndex 1), then two `CREAM`
  squares of 36 px (Rotation 0 and 45, ZIndex 2). The cream star shows a 4-px gold edge all round.

```lua
		emblem = function(gui) -- a cream eight-point star with a thin dark-gold edge (two squares over two squares)
			for i, s in ipairs({ { 44, pal.goldDk }, { 44, pal.goldDk }, { 36, CREAM }, { 36, CREAM } }) do
				local f = Instance.new("Frame")
				f.Name = "Star"; f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(0.5, 0.36)
				f.Size = UDim2.fromOffset(s[1], s[1]); f.Rotation = i % 2 == 0 and 45 or 0
				f.BackgroundColor3 = s[2]; f.BorderSizePixel = 0; f.ZIndex = i <= 2 and 1 or 2; f.Parent = gui
			end
		end,
```
- 18 parts, 2 glows, 2 swings. Nothing else stands within 15 studs of z -1190 at |x| <= 95.

## 4. The egg-odds board

Built by the shared `Plaza.oddsBoard(sf, 5, kit, rl)` (S4.4) at `zo = signZ(5) - 14 = -1208` on the left wall, facing
+x: `OddsSign` 0.5 x 9 x 13 at x = -95.6, bottom 4 above `Util.TrackY(-1201.5)` (`pal.wood`), two `OddsPost`, the
`OddsCap` and the `OddsLamp` (`LampBase`, `LampGlass` Neon `pal.glow` with glow 5 s / 0.3, `LampHat`). The panel reads:
"CELESTIAL EGG", the red dash, then four rows with a coloured dot: EPIC 40%, LEGENDARY 35%, MYTHIC 22%, SECRET 3% (the
white Secret dot has its 2-px `INK` stroke). 7 parts, 1 glow. The `odds` camera (eye (-72, 251.9, -1208), target
(-95.6, 251.0, -1208)) frames it.

## 5. Path edges and wall tops

### 5.1 Nooks (`kit.nook`, placed by the shared `Plaza.nooks`, S4.5)
Eight spots at the cliffs' foot, four a side, ground point at |x| = 99. The shared helper takes the sides in turn
(right, left, right, ...), so the kind changes every second nook (counter `state.nook`: nooks 1-2 urns, 3-4 broken
columns, 5-6 urns, 7-8 columns). Each wall then reads urn, column, urn, column going up. (A spot the shared helper
drops shifts the pattern by one; it still alternates.) Every part's box stays at
|x| >= 95.3 (each part reaches at most 3.05 toward the path from x = +-99) and every centre at |x| <= 109. The model is
planted with the old `plant` (no draws), then its plant swings.

In the code, `P(u, y, v)` is the point u studs toward the path from the ground point, y up, v along +z.

Urn of white flowers (9 parts, 6.1 tall, 3.2 long in z):

| part | shape and size | at (u, y, v) | colour |
|---|---|---|---|
| `UrnPlinth` | Block 3 x 0.8 x 3 | (1.5, 0.3, 0) | `stoneDk` |
| `UrnFoot` | Cylinder upright, 1.4 tall, 1.4 across | (1.5, 1.4, 0) | `stone` |
| `UrnBowl` | Cylinder upright, 1.6 tall, 2.8 across | (1.5, 2.9, 0) | `stone` |
| `UrnLip` | Cylinder upright, 0.3 tall, 3.1 across | (1.5, 3.85, 0) | `gold` |
| `Leaves` (in Model `Plant`) | Ball 2.6 | (1.5, 4.5, 0) | `leaf` |
| `Leaves` | Ball 1.9 | (1.1, 5.0, 0.7) | `leaf2` |
| `Bloom` | Ball 0.7 | (2.3, 5.2, -0.4) | `bloom[1]` white |
| `Bloom` | Ball 0.7 | (1.2, 5.7, 0.2) | `bloom[2]` pale gold |
| `Bloom` | Ball 0.6 | (1.9, 4.9, 0.9) | `bloom[1]` |

Broken marble column with a shrub (8 parts, 5.0 tall, 6.0 long in z):

| part | shape and size | at (u, y, v) | colour |
|---|---|---|---|
| `DrumBase` | Block 3.2 x 0.8 x 3.2 | (1.2, 0.3, 0) | `stoneDk` |
| `ColumnDrum` | Cylinder upright, 3.6 tall, 2.6 across | (1.2, 2.5, 0) | `stone` |
| `DrumRing` | Cylinder upright, 0.35 tall, 2.85 across | (1.2, 1.2, 0) | `gold` |
| `DrumTop` | Cylinder upright, 0.8 tall, 2.3 across, tipped 8 degrees about x | (1.0, 4.6, 0) | `stone` |
| `Shrub` (in Model `Plant`) | Ball 2.2 | (1.6, 1.0, 2.6) | `leaf3` |
| `Shrub` | Ball 1.6 | (1.2, 1.6, 3.6) | `leaf` |
| `Bloom` | Ball 0.6 | (2.2, 1.9, 2.4) | `bloom[1]` |
| `Bloom` | Ball 0.6 | (1.0, 2.3, 3.8) | `bloom[2]` |

```lua
		nook = function(at, side, rd, rl) -- an urn of white flowers, or a broken marble column with a shrub
			local p = typeof(at) == "CFrame" and at.Position or at
			local function P(u, y, v) return p + Vector3.new(-side * u, y, v) end
			state.nook += 1
			local m, shrub, pv = model("Nook", CFrame.new(p)), nil, nil
			if (state.nook - 1) // 2 % 2 == 0 then -- nooks 1-2, 5-6: the urn
				block(m, "UrnPlinth", Vector3.new(3, 0.8, 3), CFrame.new(P(1.5, 0.3, 0)), pal.stoneDk)
				cyl(m, "UrnFoot", 1.4, 1.4, CFrame.new(P(1.5, 1.4, 0)) * UP, pal.stone)
				cyl(m, "UrnBowl", 1.6, 2.8, CFrame.new(P(1.5, 2.9, 0)) * UP, pal.stone)
				cyl(m, "UrnLip", 0.3, 3.1, CFrame.new(P(1.5, 3.85, 0)) * UP, pal.gold)
				pv = CFrame.new(P(1.5, 3.7, 0))
				shrub = model("Plant", pv)
				ball(shrub, "Leaves", 2.6, CFrame.new(P(1.5, 4.5, 0)), pal.leaf)
				ball(shrub, "Leaves", 1.9, CFrame.new(P(1.1, 5.0, 0.7)), pal.leaf2)
				ball(shrub, "Bloom", 0.7, CFrame.new(P(2.3, 5.2, -0.4)), pal.bloom[1])
				ball(shrub, "Bloom", 0.7, CFrame.new(P(1.2, 5.7, 0.2)), pal.bloom[2])
				ball(shrub, "Bloom", 0.6, CFrame.new(P(1.9, 4.9, 0.9)), pal.bloom[1])
			else
				block(m, "DrumBase", Vector3.new(3.2, 0.8, 3.2), CFrame.new(P(1.2, 0.3, 0)), pal.stoneDk)
				cyl(m, "ColumnDrum", 3.6, 2.6, CFrame.new(P(1.2, 2.5, 0)) * UP, pal.stone)
				cyl(m, "DrumRing", 0.35, 2.85, CFrame.new(P(1.2, 1.2, 0)) * UP, pal.gold)
				cyl(m, "DrumTop", 0.8, 2.3, CFrame.new(P(1.0, 4.6, 0)) * A(rad(8), 0, 0) * UP, pal.stone)
				pv = CFrame.new(P(1.6, 0, 2.6))
				shrub = model("Plant", pv)
				ball(shrub, "Shrub", 2.2, CFrame.new(P(1.6, 1.0, 2.6)), pal.leaf3)
				ball(shrub, "Shrub", 1.6, CFrame.new(P(1.2, 1.6, 3.6)), pal.leaf)
				ball(shrub, "Bloom", 0.6, CFrame.new(P(2.2, 1.9, 2.4)), pal.bloom[1])
				ball(shrub, "Bloom", 0.6, CFrame.new(P(1.0, 2.3, 3.8)), pal.bloom[2])
			end
			shrub.Parent = m
			local y0 = m:GetPivot().Y
			plant(m) -- (the old helper: sinks the downhill edge of the bottom 0.15 under the slope; no draws)
			pv += Vector3.new(0, m:GetPivot().Y - y0, 0)
			shrub.WorldPivot = pv
			lively(shrub, "Sway", 0.04, 6, { Pivot = pv }, rl)
			return m
		end,
```
(The local holding the Model `Plant` is called `shrub`, so it never shadows the old `plant` helper called after it.)

### 5.2 Wall tops (`kit.wallTop`, placed by the shared `Plaza.wallTops`, S4.5)
Six spots, alternating sides (left, right, left, ...), at |x| = 103 +- 2 on the wall grass, 46.7 studs apart. Two kinds,
by the counter `state.top`: spots 1, 4, 5 get a floating isle, spots 2, 3, 6 a marble folly. So the left wall reads isle,
folly, isle and the right wall folly, isle, folly. Each model's pivot is the grass point the shared helper found (the
check wants it within 0.3). Every part's centre stays at 99 <= |x| <= 109.5: centres are at most 2 studs either side of
the spot's x (`u` between -2 and 2).

Floating isle (10 parts; floats 3.4 to 16.3 over the grass; the whole model bobs 0.6 studs over 7 s):

| part | shape and size | at (u, y, v) | colour |
|---|---|---|---|
| `IsleGrass` | Cylinder upright, 0.7 tall, 8.6 across | (0, 10.35, 0) | `leaf2` |
| `IsleRock` | Cylinder upright, 2.4 tall, 8.2 across | (0, 8.8, 0) | `rock` |
| `IsleRock` | Cylinder upright, 2.2 tall, 6.0 across | (0.3, 6.5, -0.2) | `rockDk` |
| `IsleRock` | Ball 3.6 | (0.2, 5.2, 0.3) | `rockDk` |
| `IsleTrunk` | Cylinder upright, 3.4 tall, 0.6 across | (-0.8, 12.4, 0.6) | `TRUNK` |
| `IsleLeaves` | Ball 3.4 | (-0.8, 14.6, 0.6) | `leaf` |
| `IsleLeaves` | Ball 2.4 | (0.4, 14.0, 1.4) | `leaf2` |
| `IsleBloom` | Ball 0.6 | (-0.2, 16.0, 1.0) | `bloom[1]` |
| `IsleCloud` | Ball 2.6 | (2.0, 5.6, -1.8) | `cloud` |
| `IsleCloud` | Ball 2.0 | (-2.0, 6.2, 1.6) | `CLOUD_DK` |

`lively(m, "Bob", 0.6, 7, { Pivot = CFrame.new(p) }, rl)`. Why Bob here (S4.0 asks a reason): floating isles are Sky
Peak's signature, and a hovering isle that never moves reads as a mistake. 0.6 studs over 7 s is barely a breath.

Marble folly (11 parts, 11.85 tall, 10.6 long in z): a podium, two columns, a gold-capped lintel, a shrub at one end.

| part | shape and size | at (u, y, v + s) | colour |
|---|---|---|---|
| `FollyPodium` | Block 3.6 x 6.3 x 8.0 | (0, -2.75, 0) | `stoneDk` |
| `FollyStep` | Block 3.0 x 0.5 x 7.2 | (0, 0.65, 0) | `stone` |
| `FollyColumn` x2 | Cylinder upright, 9.0 tall, 1.5 across | (0, 5.4, -2.6) and (0, 5.4, 2.6) | `stone` |
| `FollyCapital` x2 | Block 2.0 x 0.5 x 2.0 | (0, 10.15, +-2.6) | `gold` |
| `FollyLintel` | Block 2.2 x 1.1 x 7.6 | (0, 10.95, 0) | `stone` |
| `FollyCornice` | Block 2.6 x 0.35 x 8.0 | (0, 11.675, 0) | `gold` |
| `Shrub` (in Model `Plant`) | Ball 2.2 | (-0.6, 1.0, 5.0) | `leaf3` |
| `Shrub` | Ball 1.4 | (0.2, 1.4, 5.6) | `leaf` |
| `Bloom` | Ball 0.5 | (-0.4, 2.0, 5.2) | `bloom[1]` |

The podium reaches 5.9 under the grass on purpose: the wall grass steps up about 5.1 studs every 23.75 studs (each cliff
column's slab is level), so an 8-long piece can land on a step. To keep it on one slab, the folly first looks for a
flat stretch: for s in { 0, -4, 4, -8, 8 } it casts four rays down at v = s - 4, s, s + 4 and s + 6 (the shrub's
ground), from 20 above the pivot, 40 long, with `rayWall` (it includes only `wall`; the deco `WallGrassEdge` tongues are
not queryable, so the rays find the `WallGrass` slab), and takes the first s where all four hit within 0.3 of the
pivot's height. Each slab shows about 23.75 studs of flat top, so one of the five tries always fits the 10-stud need;
if none did, s = 0 and the podium's 5.9-stud skirt would hide the step. Every part is built at v + s; the model's
pivot stays at `p`. The shrub (Model `Plant`, pivot at (-0.6, 0, 5.0 + s)) sways 0.04 rad over 6 s.

```lua
		wallTop = function(at, side, rd, rl) -- a floating isle that bobs, or a little marble folly with a shrub
			local p = typeof(at) == "CFrame" and at.Position or at
			local function P(u, y, v) return p + Vector3.new(-side * u, y, v) end -- u toward the canyon's middle
			state.top += 1
			local m = model("WallTop", CFrame.new(p))
			if state.top % 4 <= 1 then -- spots 1, 4, 5: an isle
				cyl(m, "IsleGrass", 0.7, 8.6, CFrame.new(P(0, 10.35, 0)) * UP, pal.leaf2)
				cyl(m, "IsleRock", 2.4, 8.2, CFrame.new(P(0, 8.8, 0)) * UP, pal.rock)
				cyl(m, "IsleRock", 2.2, 6.0, CFrame.new(P(0.3, 6.5, -0.2)) * UP, pal.rockDk)
				ball(m, "IsleRock", 3.6, CFrame.new(P(0.2, 5.2, 0.3)), pal.rockDk)
				cyl(m, "IsleTrunk", 3.4, 0.6, CFrame.new(P(-0.8, 12.4, 0.6)) * UP, TRUNK)
				ball(m, "IsleLeaves", 3.4, CFrame.new(P(-0.8, 14.6, 0.6)), pal.leaf)
				ball(m, "IsleLeaves", 2.4, CFrame.new(P(0.4, 14.0, 1.4)), pal.leaf2)
				ball(m, "IsleBloom", 0.6, CFrame.new(P(-0.2, 16.0, 1.0)), pal.bloom[1])
				ball(m, "IsleCloud", 2.6, CFrame.new(P(2.0, 5.6, -1.8)), pal.cloud)
				ball(m, "IsleCloud", 2.0, CFrame.new(P(-2.0, 6.2, 1.6)), CLOUD_DK)
				lively(m, "Bob", 0.6, 7, { Pivot = CFrame.new(p) }, rl)
				return m
			end
			local s = 0 -- spots 2, 3, 6: a folly, on one slab of grass
			for _, try in ipairs({ 0, -4, 4, -8, 8 }) do
				local flat = true
				for _, v in ipairs({ try - 4, try, try + 4, try + 6 }) do
					local hit = workspace:Raycast(P(0, 20, v), Vector3.new(0, -40, 0), rayWall)
					flat = flat and hit ~= nil and math.abs(hit.Position.Y - p.Y) <= 0.3
				end
				if flat then s = try; break end
			end
			block(m, "FollyPodium", Vector3.new(3.6, 6.3, 8), CFrame.new(P(0, -2.75, s)), pal.stoneDk)
			block(m, "FollyStep", Vector3.new(3, 0.5, 7.2), CFrame.new(P(0, 0.65, s)), pal.stone)
			for _, v in ipairs({ -2.6, 2.6 }) do
				cyl(m, "FollyColumn", 9, 1.5, CFrame.new(P(0, 5.4, s + v)) * UP, pal.stone)
				block(m, "FollyCapital", Vector3.new(2, 0.5, 2), CFrame.new(P(0, 10.15, s + v)), pal.gold)
			end
			block(m, "FollyLintel", Vector3.new(2.2, 1.1, 7.6), CFrame.new(P(0, 10.95, s)), pal.stone)
			block(m, "FollyCornice", Vector3.new(2.6, 0.35, 8), CFrame.new(P(0, 11.675, s)), pal.gold)
			local shrub = model("Plant", CFrame.new(P(-0.6, 0, s + 5)))
			ball(shrub, "Shrub", 2.2, CFrame.new(P(-0.6, 1.0, s + 5)), pal.leaf3)
			ball(shrub, "Shrub", 1.4, CFrame.new(P(0.2, 1.4, s + 5.6)), pal.leaf)
			ball(shrub, "Bloom", 0.5, CFrame.new(P(-0.4, 2.0, s + 5.2)), pal.bloom[1])
			shrub.Parent = m
			lively(shrub, "Sway", 0.04, 6, { Pivot = shrub.WorldPivot }, rl)
			return m
		end,
```
(The blocks are not turned, so on both walls their x size runs across the wall and their z size along it.)

## 6. Obstacle looks, footing and cover

### 6.1 What stands in zone 5 (worked out from the row loop, map.luau 738-771)
Rows run from z = -1455 to -1215, 24 apart: 11 rows (global rows 30-40). Rows 32, 35 and 38 (z -1407, -1335, -1263)
are one `RollingBoulder` each. Each other row holds two obstacles in lanes `rows % 5 + 1` and `(rows + 2) % 5 + 1`
(lane centres x = -69.6, -34.8, 0, 34.8, 69.6, each +-4 by `rng`). The landmark and giant slots follow from the count:

| row | z | slot 1 (lane, x) | slot 2 (lane, x) |
|---|---|---|---|
| 30 | -1455 | Tree or Log (1, -69.6) | Landmark `Deco_Star` (3, 0) |
| 31 | -1431 | Tree or Log (2, -34.8) | Tree or Log (4, 34.8) |
| 32 | -1407 | RollingBoulder (sweeps the width) | |
| 33 | -1383 | Tree or Log (4, 34.8) | Tree or Log (1, -69.6) |
| 34 | -1359 | Landmark `Deco_Island` (5, 69.6) | Tree or Log (2, -34.8) |
| 35 | -1335 | RollingBoulder | |
| 36 | -1311 | Giant (2, -34.8) | Landmark `Deco_Cloud` (4, 34.8) |
| 37 | -1287 | Tree or Log (3, 0) | Landmark `Deco_Star` (5, 69.6) |
| 38 | -1263 | RollingBoulder | |
| 39 | -1239 | Tree or Log (5, 69.6) | Landmark `Deco_Island` (2, -34.8) |
| 40 | -1215 | Tree or Log (1, -69.6) | Tree or Log (3, 0) |

So 19 colliders: 10 Tree-or-Log (the split comes from `rng`; about 5 and 5 expected), 1 Giant, 5 Landmarks, 3
RollingBoulders. Each look is built from its collider's actual size and frame, so the split does not matter to the
code. Kinds present: Tree, Log, Giant, Landmark, RollingBoulder (no Rock, no IceBlock).

The landmark boxes come from the frozen Blender props (`ModelPalette.lua` sizes, scaled so the wider of X and Z is
s = 14-20, box = 0.92 x that in X and Z): `Deco_Star` (2 x 2 x 0.5) gives a thin upright slab about 0.92s x s x 0.23s
(12.9-18.4 wide, 14-20 tall, 3.2-4.6 thick); `Deco_Island` (6.2 cube) a block about 0.92s x s x 0.92s; `Deco_Cloud`
(6.4 x 3.2 x 2.4) a long low box about 0.92s x 0.5s x 0.35s. The kit reads `c:GetAttribute("Look")` to pick the shape.

All looks are built in the collider's own frame from Balls, Cylinders and Blocks not turned about the vertical, so the
footprint rule of S4.8 (nothing more than 0.4 past the collider's X and Z extent; footprint 0.75-1.25 of the
collider's) holds by construction. Upright looks are planted with `plant(m)` before they get their motion, so the
motion's `Pivot` is the planted foot. `Plaza.looks` names each returned Model `Look`, parents it to its collider and sets
the collider's Transparency to 1 (S4.8).

### 6.2 Tree (about 5): a stout pale tree with a sage crown and white and gold blossoms
Collider: upright cylinder `TreeTrunk`, Size (10s, 3s, 3s), s = 0.85-1.3, its bottom centre at the ground point.
`s = c.Size.X / 10`; ground point `g = CFrame.new(c.Position.X, Util.TrackY(c.Position.Z), c.Position.Z)`.

| part | shape and size | at (x, y, z) from g | colour |
|---|---|---|---|
| `Trunk` | Cylinder upright, 10s tall, 2.9s across | (0, 5s, 0) | `TRUNK` |
| `Crown` | Ball 5.2s | (0, 9.6s, 0) | `leaf` |
| `Crown` | Ball 4.0s | (1.9s, 8.6s, 0.6s) | `leaf2` |
| `Crown` | Ball 3.8s | (-1.8s, 8.9s, -0.9s) | `leaf3` |
| `Crown` | Ball 3.2s | (0.4s, 11.4s, -1.4s) | `leaf2` |
| `Blossom` | Ball 0.9s | (1.2s, 12.0s, 1.4s) | `bloom[1]` |
| `Blossom` | Ball 0.8s | (-1.6s, 10.8s, 1.8s) | `bloom[2]` |
| `Blossom` | Ball 0.8s | (2.6s, 9.6s, -1.2s) | `bloom[1]` |

8 parts. The canopy is the 4 `Crown` balls (S4.8 asks 3-5 parts); the 3 `Blossom` balls (0.8-0.9s) are small details
set on the crown's surface, outside that count. The crown is 7.6s across (S4.8 asks 6-8s) and its lowest point is 6.6s
up (at least 6s); below that only the trunk, which is inside the collider. The crown (non-colliding, from 6.6s up)
reaches about 3.8s from the trunk's axis while the collider's radius is 1.5s: S4.8 allows it and today's `Tree_Sky`
does the same. Do not enlarge the collider to match it (colliders are gameplay, S2). The whole Look sways: `lively(m, "Sway", 0.025, 6, { Pivot = m:GetPivot() }, rl)`
after `plant(m)` (a Tree is not a slider, so its Look may move).

```lua
		Tree = function(c, ro, rl)
			local s = c.Size.X / 10
			local g = CFrame.new(c.Position.X, Util.TrackY(c.Position.Z), c.Position.Z)
			local m = model("Look", g)
			cyl(m, "Trunk", 10 * s, 2.9 * s, g * CFrame.new(0, 5 * s, 0) * UP, TRUNK)
			for _, q in ipairs({ { 5.2, 0, 9.6, 0, pal.leaf }, { 4, 1.9, 8.6, 0.6, pal.leaf2 }, { 3.8, -1.8, 8.9, -0.9, pal.leaf3 }, { 3.2, 0.4, 11.4, -1.4, pal.leaf2 },
				{ 0.9, 1.2, 12, 1.4, pal.bloom[1] }, { 0.8, -1.6, 10.8, 1.8, pal.bloom[2] }, { 0.8, 2.6, 9.6, -1.2, pal.bloom[1] } }) do
				ball(m, q[1] >= 3 and "Crown" or "Blossom", q[1] * s, g * CFrame.new(q[2] * s, q[3] * s, q[4] * s), q[5])
			end
			plant(m)
			lively(m, "Sway", 0.025, 6, { Pivot = m:GetPivot() }, rl)
			return m
		end,
```

### 6.3 Log (about 5): a fallen marble column
Collider: Cylinder `Log` 36 x 3.4 x 3.4, its X along the log, its Y the slope's normal, centre 1.7 over the slope. All
parts are placed at `c.CFrame * CFrame.new(x, -0.1, 0)` (0.1 lower, so the shaft rests on the slope):

| part | shape and size (X along the log) | x | colour |
|---|---|---|---|
| `ColumnShaft` | Cylinder 35.4 x 3.2 x 3.2 | 0 | `stone` |
| `ColumnEnd` x2 | Cylinder 0.3 x 3.0 x 3.0 (the cut faces) | -17.85, 17.85 | `cut` |
| `ColumnBand` x2 | Cylinder 0.6 x 3.6 x 3.6 (gold rings) | -8, 9 | `gold` |

5 parts, still. Footprint 36 x 3.6 against the collider's 36 x 3.4 (1.06). No Footing and no Cover at a log (S4.8).

```lua
		Log = function(c, ro, rl)
			local m = model("Look", c.CFrame)
			cyl(m, "ColumnShaft", 35.4, 3.2, c.CFrame * CFrame.new(0, -0.1, 0), pal.stone)
			for _, x in ipairs({ -17.85, 17.85 }) do cyl(m, "ColumnEnd", 0.3, 3, c.CFrame * CFrame.new(x, -0.1, 0), pal.cut) end
			for _, x in ipairs({ -8, 9 }) do cyl(m, "ColumnBand", 0.6, 3.6, c.CFrame * CFrame.new(x, -0.1, 0), pal.gold) end
			return m
		end,
```

### 6.4 Giant (1, row 36): a cloud bank come to rest
Collider: Ball `Giant`, s = c.Size.X = 14-18, centre 0.3s over the slope. Seven round puffs, built at
`g = CFrame.new(c.Position.X, Util.TrackY(c.Position.Z), c.Position.Z)` (the collider's own x and z), then planted:

| part | Ball diameter | at (x, y, z) from g | colour |
|---|---|---|---|
| `CloudPuff` | 0.62s | (0, 0.34s, 0) | `cloud` |
| `CloudPuff` | 0.46s | (0.26s, 0.24s, 0.10s) | `CLOUD_DK` |
| `CloudPuff` | 0.44s | (-0.27s, 0.23s, -0.06s) | `CLOUD_DK` |
| `CloudPuff` | 0.42s | (0.04s, 0.22s, 0.28s) | `CLOUD_DK` |
| `CloudPuff` | 0.42s | (-0.06s, 0.22s, -0.28s) | `CLOUD_DK` |
| `CloudPuff` | 0.36s | (0.12s, 0.56s, -0.08s) | `cloud` |
| `CloudPuff` | 0.32s | (-0.16s, 0.50s, 0.14s) | `cloud` |

7 parts, about s x 0.74s x s; footprint 0.98s x 0.98s (0.96 of the collider's). It does not move.

```lua
		Giant = function(c, ro, rl)
			local s = c.Size.X
			local g = CFrame.new(c.Position.X, Util.TrackY(c.Position.Z), c.Position.Z)
			local m = model("Look", g)
			for _, q in ipairs({ { 0.62, 0, 0.34, 0, pal.cloud }, { 0.46, 0.26, 0.24, 0.1, CLOUD_DK }, { 0.44, -0.27, 0.23, -0.06, CLOUD_DK },
				{ 0.42, 0.04, 0.22, 0.28, CLOUD_DK }, { 0.42, -0.06, 0.22, -0.28, CLOUD_DK }, { 0.36, 0.12, 0.56, -0.08, pal.cloud }, { 0.32, -0.16, 0.5, 0.14, pal.cloud } }) do
				ball(m, "CloudPuff", q[1] * s, g * CFrame.new(q[2] * s, q[3] * s, q[4] * s), q[5])
			end
			plant(m)
			return m
		end,
```

### 6.5 Landmarks (5): two star stones, two resting isles, one low cloud bank
Collider: an invisible Block `Landmark`, `F = c.CFrame` (the box's centre, turned by its yaw only), `X, Y, Z = c.Size`.
The look's pivot is the ground point under the box's centre with the box's yaw:
`model("Look", CFrame.new(F.X, Util.TrackY(F.Z), F.Z) * F.Rotation)`; every part is placed at `F * CFrame.new(...)`.

`Deco_Star` (rows 30 and 37): a star stone, a marble slab on a plinth with a gold star on both faces (8 parts).

| part | Block size | at (x, y, z) in F | colour |
|---|---|---|---|
| `StonePlinth` | (X + 0.4, 1.4, Z + 0.4) | (0, -Y/2 + 0.7, 0) | `stoneDk` |
| `StoneSlab` | (X - 1, Y - 2.6, Z) | (0, 0.1, 0) | `stone` |
| `StoneCap` | (X + 0.4, 1.2, Z + 0.4) | (0, Y/2 - 0.6, 0) | `stone` |
| `StoneBand` | (X - 0.6, 0.4, Z + 0.3) | (0, Y/2 - 1.4, 0) | `gold` |
| `StarSquare` x4 | (a, a, 0.2), a = 0.3 min(X, Y) | (0, 0.05Y, +-(Z/2 + 0.08)), turned 0 and 45 degrees about z | `gold` |

Footprint (X + 0.4) x (Z + 0.4): at the smallest box (12.9 x 3.2) that is 1.16 of the collider's.

`Deco_Island` (rows 34 and 39, and any unknown `Look` value): an isle come to rest (11 parts). `d1 = 0.96 min(X, Z)`,
`b = -Y/2` (the box's bottom), `top = b + 0.59Y + 0.8` (the grass's top), `H = Y/2 - 1 - top = 0.41Y - 1.8` (the room
left for the tree under the box's top less 1: 3.9-6.4 studs).

| part | shape and size | at (x, y, z) in F | colour |
|---|---|---|---|
| `IsleRock` | Cylinder upright, 0.34Y tall, d1 across | (0, b + 0.17Y, 0) | `rock` |
| `IsleRock` | Block 0.9X x 0.25Y x 0.9Z (the upper course: it fills the box's corners) | (0, b + 0.465Y, 0) | `rock` |
| `IsleGrass` | Cylinder upright, 0.8 tall, d1 + 0.2 across | (0, b + 0.59Y + 0.4, 0) | `leaf2` |
| `IsleRock` | Ball 0.42 d1 | (0.26X, b + 0.15 d1, -0.18Z) | `rockDk` |
| `IsleRock` | Ball 0.36 d1 | (-0.27X, b + 0.13 d1, 0.2Z) | `rockDk` |
| `IsleTrunk` (Model `IsleTree`) | Cylinder upright, 0.5H tall, 0.07 d1 across | (0, top + 0.25H, 0) | `TRUNK` |
| `IsleLeaves` | Ball 0.8H | (0, top + 0.6H, 0) | `leaf` |
| `IsleLeaves` | Ball 0.65H | (0.2 d1, top + 0.45H, 0.08 d1) | `leaf2` |
| `IsleLeaves` | Ball 0.6H | (-0.2 d1, top + 0.45H, -0.08 d1) | `leaf3` |
| `IsleBloom` x2 | Ball 0.05 d1 | (0.25H, top + 0.9H, 0.1H), (-0.2 d1, top + 0.65H, -0.08 d1 + 0.22H) | `bloom[1]` |

The look now fills its box's height: the rock and grass reach 0.59Y + 0.8 (9.1-12.6 studs), the crown's top is at the
box's top less 1, and the crown is a low, wide sage mound about 0.6 d1 across (7.5-11 studs) on a short trunk, so a ball
or a jumping egg that meets the box meets rock or leaves, not air. On the box's uphill face (ground about 0.2s over the
box's bottom) the rock still shows 0.39Y + 0.8 (6.3-8.6 studs). The square upper course fills the box's corners from
0.34Y to 0.59Y, the band a Large ball (centre 7.5 over the ground) meets on the downhill and side faces (on the uphill face
of the smallest box it meets the box about 1 stud over the grass, beside the crown); the round drum and grass disc keep the isle's soft outline
below and above it. Footprint about 0.96X x 0.92Z (0.88). The `IsleTree` Model (pivot at the trunk's foot) sways
0.02 rad over 6.5 s; the crown's lowest point (top + 0.125H) clears the grass.

`Deco_Cloud` (row 36): a low cloud bank along the box (7 parts), `D = Z + 0.6`:

| part | Ball diameter | at (x, y, z) in F | colour |
|---|---|---|---|
| `CloudPuff` | D | (0, -Y/2 + 0.5D, 0) | `cloud` |
| `CloudPuff` | 0.8D | (0.15X, -Y/2 + 0.85D, 0.05Z) | `cloud` |
| `CloudPuff` | 0.85D | (-0.3X, -Y/2 + 0.42D, 0) | `CLOUD_DK` |
| `CloudPuff` | 0.85D | (0.3X, -Y/2 + 0.42D, 0) | `CLOUD_DK` |
| `CloudPuff` | 0.65D | (-0.38X, -Y/2 + 0.45D, 0.05Z) | `CLOUD_DK` |
| `CloudPuff` | 0.65D | (0.38X, -Y/2 + 0.45D, -0.05Z) | `CLOUD_DK` |
| `CloudPuff` | 0.6D | (-0.12X, -Y/2 + 0.95D, -0.05Z) | `cloud` |

Footprint about (0.92s + 0.4) x (Z + 0.6), at most 1.17 of the collider's; nothing reaches 0.4 past its sides. The two
end puffs sit at 0.45D (their tops at 0.775D, was 0.655D), so at the box's ends, where the uphill ground stands highest,
they still show over the ground the box's height.

```lua
		Landmark = function(c, ro, rl)
			local look, F, X, Y, Z = c:GetAttribute("Look"), c.CFrame, c.Size.X, c.Size.Y, c.Size.Z
			local m, tree = model("Look", CFrame.new(F.X, Util.TrackY(F.Z), F.Z) * F.Rotation), nil
			if look == "Deco_Star" then
				block(m, "StonePlinth", Vector3.new(X + 0.4, 1.4, Z + 0.4), F * CFrame.new(0, -Y / 2 + 0.7, 0), pal.stoneDk)
				block(m, "StoneSlab", Vector3.new(X - 1, Y - 2.6, Z), F * CFrame.new(0, 0.1, 0), pal.stone)
				block(m, "StoneCap", Vector3.new(X + 0.4, 1.2, Z + 0.4), F * CFrame.new(0, Y / 2 - 0.6, 0), pal.stone)
				block(m, "StoneBand", Vector3.new(X - 0.6, 0.4, Z + 0.3), F * CFrame.new(0, Y / 2 - 1.4, 0), pal.gold)
				local a = 0.3 * math.min(X, Y)
				for _, f in ipairs({ -1, 1 }) do
					for _, turn in ipairs({ 0, 45 }) do
						block(m, "StarSquare", Vector3.new(a, a, 0.2), F * CFrame.new(0, 0.05 * Y, f * (Z / 2 + 0.08)) * A(0, 0, rad(turn)), pal.gold)
					end
				end
			elseif look == "Deco_Cloud" then
				local D = Z + 0.6
				for _, q in ipairs({ { 1, 0, 0.5, 0, pal.cloud }, { 0.8, 0.15, 0.85, 0.05, pal.cloud }, { 0.85, -0.3, 0.42, 0, CLOUD_DK }, { 0.85, 0.3, 0.42, 0, CLOUD_DK },
					{ 0.65, -0.38, 0.45, 0.05, CLOUD_DK }, { 0.65, 0.38, 0.45, -0.05, CLOUD_DK }, { 0.6, -0.12, 0.95, -0.05, pal.cloud } }) do
					ball(m, "CloudPuff", q[1] * D, F * CFrame.new(q[2] * X, -Y / 2 + q[3] * D, q[4] * Z), q[5])
				end
			else -- Deco_Island (and any other): an isle come to rest
				local d1, b = 0.96 * math.min(X, Z), -Y / 2
				local top = b + 0.59 * Y + 0.8 -- the grass's top
				local H = Y / 2 - 1 - top     -- the tree's room: up to the box's top less 1
				cyl(m, "IsleRock", 0.34 * Y, d1, F * CFrame.new(0, b + 0.17 * Y, 0) * UP, pal.rock)
				block(m, "IsleRock", Vector3.new(0.9 * X, 0.25 * Y, 0.9 * Z), F * CFrame.new(0, b + 0.465 * Y, 0), pal.rock)
				cyl(m, "IsleGrass", 0.8, d1 + 0.2, F * CFrame.new(0, b + 0.59 * Y + 0.4, 0) * UP, pal.leaf2)
				ball(m, "IsleRock", 0.42 * d1, F * CFrame.new(0.26 * X, b + 0.15 * d1, -0.18 * Z), pal.rockDk)
				ball(m, "IsleRock", 0.36 * d1, F * CFrame.new(-0.27 * X, b + 0.13 * d1, 0.2 * Z), pal.rockDk)
				tree = model("IsleTree", F * CFrame.new(0, top, 0))
				cyl(tree, "IsleTrunk", 0.5 * H, 0.07 * d1, F * CFrame.new(0, top + 0.25 * H, 0) * UP, TRUNK)
				ball(tree, "IsleLeaves", 0.8 * H, F * CFrame.new(0, top + 0.6 * H, 0), pal.leaf)
				ball(tree, "IsleLeaves", 0.65 * H, F * CFrame.new(0.2 * d1, top + 0.45 * H, 0.08 * d1), pal.leaf2)
				ball(tree, "IsleLeaves", 0.6 * H, F * CFrame.new(-0.2 * d1, top + 0.45 * H, -0.08 * d1), pal.leaf3)
				ball(tree, "IsleBloom", 0.05 * d1, F * CFrame.new(0.25 * H, top + 0.9 * H, 0.1 * H), pal.bloom[1])
				ball(tree, "IsleBloom", 0.05 * d1, F * CFrame.new(-0.2 * d1, top + 0.65 * H, -0.08 * d1 + 0.22 * H), pal.bloom[1])
				tree.Parent = m
			end
			local y0 = m:GetPivot().Y
			plant(m)
			if tree then
				local pv = tree.WorldPivot + Vector3.new(0, m:GetPivot().Y - y0, 0)
				tree.WorldPivot = pv
				lively(tree, "Sway", 0.02, 6.5, { Pivot = pv }, rl)
			end
			return m
		end,
```

### 6.6 RollingBoulder (3, rows 32, 35, 38): a pale marble boulder with three worn facets
Collider: Ball `Boulder` 9, a `Slider` (Obstacles.lua rolls it: it turns about its BaseCF's Z as it slides). At build
time it sits at its `BaseCF`, so the look is built at `c.CFrame`; `Plaza.looks` then unanchors, makes Massless and welds
every part to the collider (S4.8). Nothing in it is `Lively`.

| part | shape and size | at, in c.CFrame | colour |
|---|---|---|---|
| `BoulderBody` | Ball 8.8 | (0, 0, 0) | `rock` |
| `BoulderFacet` | Cylinder 0.4 x 3.6 x 3.6, axis up | (0, 4.25, 0) | `rockDk` |
| `BoulderFacet` | Cylinder 0.4 x 3.0 x 3.0, axis along x | (4.25, 0.6, 0) | `rockDk` |
| `BoulderFacet` | Cylinder 0.4 x 3.0 x 3.0, axis along z | (0.4, -0.8, -4.25) | `rockDk` |

4 parts. The facets stand 0.05 proud of the body (they read as darker worn patches that turn as it rolls); none reaches
past 4.45 from the centre in x or z, so the footprint is 8.85 x 8.85 (0.97). No gold on it: it is a rock, not a ball.

```lua
		RollingBoulder = function(c, ro, rl)
			local m = model("Look", c.CFrame)
			ball(m, "BoulderBody", 8.8, c.CFrame, pal.rock)
			cyl(m, "BoulderFacet", 0.4, 3.6, c.CFrame * CFrame.new(0, 4.25, 0) * UP, pal.rockDk)
			cyl(m, "BoulderFacet", 0.4, 3, c.CFrame * CFrame.new(4.25, 0.6, 0), pal.rockDk)
			cyl(m, "BoulderFacet", 0.4, 3, c.CFrame * CFrame.new(0.4, -0.8, -4.25) * OUT, pal.rockDk)
			return m
		end,
```
Its `SweepTrack` (shared): a flat strip 188 x 0.3 x 10 across the path at its row, `pal.track`.

### 6.7 Footing and cover
- `Footing` (shared `Plaza.footing`): one flat slab per standing obstacle (Trees, the Giant, the Landmarks: about 11),
  0.3 thick, (w + 2.5) x (d + 2.5), `pal.patch` (240, 238, 230): a pale worn patch on the mint floor.
- `kit.coverCount = 1`: one Cover piece per standing obstacle (about 11 in the zone, at most 11 x 2 = 22 parts), a small
  wisp of cloud: a `cloud` Ball 1.8 centred on the slope at `at` (it shows 0.9 tall), and a `CLOUD_DK` Ball 1.3 beside it
  at `at * CFrame.new(0.8, -0.1, +-0.3)` (the side from one `ro` draw). Both parts are named `Cover`, are direct children
  of `Map/Track/Obstacles`, stay inside the 1.6-radius circle round `at` (the far edge is at 1.5) and are 0.9 tall.

```lua
		coverCount = 1,
		cover = function(at, ro) -- a wisp of cloud at the obstacle's foot
			local cf = typeof(at) == "CFrame" and at or Util.TrackFrame(at.X, at.Z) -- (a frame on the slope)
			deco({ Name = "Cover", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.8, CFrame = cf, Color = pal.cloud, Parent = obstacles })
			deco({ Name = "Cover", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.3, Color = CLOUD_DK, Parent = obstacles,
				CFrame = cf * CFrame.new(0.8, -0.1, ro:NextNumber() < 0.5 and -0.3 or 0.3) })
		end,
```
- Pebbles: none. Logs: no Footing, no Cover. Boulders: their `SweepTrack` only.

## 7. Canyon walls: feature, strata, ledges, wall grass

### 7.1 What stays
- `Cliff` chunks, `WallGrass` and `WallGrassEdge`: unchanged (gameplay and drng; S2.2). The cliffs keep their tan tint
  toward the zone's soil (235, 205, 150) and the mint grass (175, 240, 170) on top.
- `Strata`: kept exactly as built (no draws): bands 12, 27 and 46 studs over the ground, 3, 1.6 and 4 thick, in white
  (250, 245, 235), gold (230, 195, 120) and cream (240, 232, 215). They are the summit's white-and-gold layering and
  the strip skips them.
- Wall ledges (`WallLedge`, `WallLedgeTop`, `WallLedgeTuft`, 23 floating gold-and-white shelves today): removed, none
  built (S4.9).

### 7.2 The feature: a marble pilaster on a corbel, high on the face (`kit.feature`)
Today: `WallPillar` (a 34-tall marble cylinder 4.4 across standing from the ground, two gold blocks) plus a
`WallGoldVein` zigzag, every 40 +-30% studs, about 22 in the area. Its foot stood at the path's edge, reaching in to
|x| 94 and less.

Plaza: `Plaza.walls` offers a spot every 48 studs (S4.9: `d` from 20 into each stretch, step
`48 * rw:NextNumber(0.85, 1.15)`, skips near the fall and the builds). Spots: segment 4 (right wall) and segment 6 (left
wall) inside zone 5, each 305 long (to the wall loop's end at z -1495), and segment 5, the summit's end wall (220 long):
16-19 offered, 13-16 after the shared skips. The end wall takes every spot. The two canyon walls are thinned by the kit:
a spot less than 56 studs along the wall from the last pilaster built on that wall is skipped (`state.pil`, keyed by
the wall), so each canyon wall carries one about every 96 studs. Built (simulated over 20,000 spacing draws with the
shared skips at the fall, -1314 +-14, the belvedere, -1392 +-17, and the temple door, -1252 +-16): 9-12 pilasters,
nearly always 10 or 11: 5-7 on the two canyon walls together and 4-5 in a row on the end wall. On the end wall they
stand 20 or more studs above the `TopCap`'s top: from the path they read as a colonnade across the summit. (Today: about
22 pillars.)

Ruling (plaza #5, pair the side pilasters under a lintel): not taken. A pair needs rock found at two points 4-6 apart and
a lintel bridging them on a face that tilts up to 8 degrees and steps between chunks, so the lintel would float or sink
into the rock at some seeds; that is not cheap to make safe. The thinning above gives each side pilaster room of its
own instead, and the end wall keeps its colonnade, where a row reads as one piece of architecture.

Each pilaster stands vertical, its centre line 0.3 inside the rock face (found with `on.rock` at the shaft's middle), so
the shaft shows a little more than half its round and the face's +-8 degree tilt never opens a gap behind it. Its
corbel's bottom is at least 31.4 over the slope (30.7 measured square to it), so no part of it is ever in the roll zone,
and nothing reaches more than 1.5 out of the rock. On the canyon walls a spot whose rock point stands at |x| < 90.5 (a
chunk jutting in; chunks tilt and turn up to 8 degrees, map.luau 1348-1351) is skipped, so every part keeps |x| >= 89.

`y0 = g + rw:NextNumber(33, 40)` (the shaft's foot), `h = rw:NextNumber(16, 22)` (the shaft's height); 2 draws per spot.

| part | shape and size (x along the wall, y up, z out) | y over y0 | centre out of the rock line | colour |
|---|---|---|---|---|
| `PilasterCorbel` | Block 3.6 x 1.6 x 2.4 | -0.8 | 0.6 | `stoneDk` |
| `PilasterBase` | Block 3.2 x 0.6 x 2.0 | 0.3 | 0.4 | `gold` |
| `PilasterShaft` | Cylinder upright, h tall, 2.4 across | 0.6 + h/2 | 0 | `stone` |
| `PilasterBand` | Cylinder upright, 0.35 tall, 2.7 across | 0.6 + 0.62h | 0 | `gold` |
| `PilasterCapital` | Block 3.2 x 0.9 x 2.0 | 0.6 + h + 0.45 | 0.4 | `stone` |
| `PilasterAbacus` | Block 3.6 x 0.4 x 2.4 | 0.6 + h + 1.1 | 0.6 | `gold` |

6 parts, 19.5-25.5 tall, top at most g + 63.9 (under the wall's top at g + 70). No zigzags, no Neon.

```lua
		feature = function(on, d, g, top, rw, rl) -- a marble pilaster on a corbel, high on the face
			local y0, h = g + rw:NextNumber(33, 40), rw:NextNumber(16, 22)
			local wall = math.abs(on.inward.X) > 0.5 and (on.inward.X > 0 and "left" or "right") or nil -- nil on the summit's end wall
			if wall and state.pil[wall] and math.abs(d - state.pil[wall]) < 56 then return end -- canyon walls: about every 96 studs
			local pos, n = on.rock(d, y0 + h / 2)
			if not pos then return end
			if wall and math.abs(pos.X) < 90.5 then return end -- rock jutting in: keep every part at |x| >= 89
			local flat = Vector3.new(n.X, 0, n.Z)
			if flat.Magnitude < 0.5 then return end
			flat = flat.Unit
			if wall then state.pil[wall] = d end
			local at = Vector3.new(pos.X, y0, pos.Z) - flat * 0.3
			local foot = CFrame.lookAt(at, at + flat) -- (its LookVector points out of the rock, level)
			local function put(name, size, y, out, colour, shape)
				return deco({ Name = name, Shape = shape, Size = size, CFrame = foot * CFrame.new(0, y, -out) * (shape and UP or CFrame.identity),
					Color = colour, CastShadow = false, Parent = design })
			end
			put("PilasterCorbel", Vector3.new(3.6, 1.6, 2.4), -0.8, 0.6, pal.stoneDk)
			put("PilasterBase", Vector3.new(3.2, 0.6, 2), 0.3, 0.4, pal.gold)
			put("PilasterShaft", Vector3.new(h, 2.4, 2.4), 0.6 + h / 2, 0, pal.stone, Enum.PartType.Cylinder)
			put("PilasterBand", Vector3.new(0.35, 2.7, 2.7), 0.6 + h * 0.62, 0, pal.gold, Enum.PartType.Cylinder)
			put("PilasterCapital", Vector3.new(3.2, 0.9, 2), 0.6 + h + 0.45, 0.4, pal.stone)
			put("PilasterAbacus", Vector3.new(3.6, 0.4, 2.4), 0.6 + h + 1.1, 0.6, pal.gold)
		end,
```
(The two draws come first, so every spot draws exactly two numbers from `rw`, hit, miss or thinned; the thinning and the
jut guard only skip spots, so the stream is the same as without them.)

## 8. The cascade (the light fall)

Today: two `Light` cascades, one down each wall near the zone's middle: a Neon sheet, spout and pool in (255, 240, 170)
with 6 Neon streaks, 2 Neon ripples and 5 Neon orbs (16 Neon parts each), a Sparkles emitter, no sound.

Plaza (S4.9): one fall, in the old `Water` style, pale gold:

```lua
		cascade = { side = 1, z = -1314, style = "Water", water = pal.water, rim = pal.rim },
```
- Where: the right wall (segment 4), z = -1314. The pool's centre lands about (85, 266.8, -1314) (TrackY(-1314) = 266.57).
- Why there (S4.9's picking guide): z -1314 is in the zone's middle half (-1260 to -1400). Slider rows are at -1263,
  -1335 and -1407: the nearest is 21 away (the guide wants 19). No collider box comes within 16 studs of (85.5, -1314):
  the right half's nearest are the `Deco_Star` landmark of row 37 (z -1287, lane 5; its box reaches at most 9.5 in z, so
  its nearest edge is at -1296.5, 17.5 away) and the `Deco_Island` of row 34 (z -1359, 32 or more away); row 36's giant
  (x about -35) and cloud bank (x at most 48.6 with its box) are 37 or more away in x. Eggs come from `erng` and cannot
  be read off the code: `plaza cascade` checks them (every egg at least r + 9 from the pool's centre).
- Before building: read the six egg positions under `Map/Eggs/World5` in Studio (edit mode, the place as it is today)
  and write them here, in a table of name, x, z, radius r. Then confirm that no egg is within r + 9 (about 21 XZ for a
  Large egg) of (85.5, -1314), the first pick, or of (-85.5, -1300), the fallback below. (About a 1-in-10 chance per spot
  that an `erng` egg lands that close.)
- If `plaza cascade` fails on an egg: use `{ side = -1, z = -1300, ... }` (the left wall; no collider within 35 studs,
  slider rows 35 and 37 away; both builds stay legal: the temple door at -1252 is then 48 from the fall). Change nothing
  else.
- If both fail: pick a new z by S4.9's rules from the recorded eggs (middle half of the zone, 19 from a slider row, 16
  from every collider box, r + 9 from every egg, W/2 + 14 from a build on the same wall), write the working here, and
  tell the coordinator before building.
- Ruling (gameplay #3, a third ready-made candidate `{ side = 1, z = -1300 }`): not offered. Row 37's `Deco_Star`
  (z -1287, lane 5, x about 69.6) reaches z -1296.5 and x about 83, so a pool at (85.5, -1300) would be about 4 from
  its box, far inside the 16-stud rule. The recorded eggs and the rule above replace it.
- What it is: the old `cascade()` on area 5's wall stream with `w = { Cascade = "Water", CascadeColor = (250, 236, 190),
  Bands = { rim x 3 } }`: `CascadeSheet` 8-11 wide from the pool to the wall top, Glass, Transparency 0.25, pale gold;
  `CascadeSpout` on the lip; 6 `FallStreak` in (240, 250, 255) at Transparency 0.35 sliding at 22 studs/s
  (Falls.client.lua); `CascadePool` radius 7-8.5, Glass, Transparency 0.1, in the water colour lerped 0.4 toward
  (30, 90, 200) = (162, 178, 194), a soft grey-blue under the gold; 14 `PoolRim` stones in (226, 220, 206), which
  `Plaza.walls` lowers to lie flat (top at most 0.5 over the slope); 2 `PoolRipple`; 5 foam `PoolSplash` balls
  (245, 252, 255); a `Flow` emitter and a `Mist` emitter; and its `Waterfall` loop (Volume attribute 0.7, reach 140).
- About 30 parts, 0 Neon, 3 Glass, 2 emitters, 1 sound. Its sheet and splash stand at the wall's foot (|x| about 87-94),
  its pool and rim lie flat: exception (d) of S4.0.

## 9. The two wall builds

Today: eight per area, four `TempleFront` (marble steps, four columns, gold door with a Neon seam, stepped pediment, gold
sun) and four `GoldWings` (a Neon gold halo, a sun, 18 white feathers with 18 gold tips: wings, so they go). Plaza: two,
one of each kind, on opposite walls (S4.9), drawn at full size (no `S`).

```lua
		builds = {
			{ side = -1, z = -1252, style = "TempleDoor", W = 20, H = 18, up = 0, out = 4, draw = templeDoor },
			{ side = 1, z = -1392, style = "Belvedere", W = 22, H = 17, up = 41, out = 6.2, draw = belvedere },
		},
```
Placement: the temple door stands on the left wall's foot in the zone's downhill half; the belvedere is set into the
right wall 41 up in the uphill half, 78 studs above the fall on that wall (S4.9's avoid rule wants W/2 + 14 = 25). The
temple door keeps 44 studs from the odds board (rule: 19) and 62 from the gate (rule: 16); its spot search (d +0, -6,
+6, -12, +12) stays inside those limits. Both read in the `foot` view; the belvedere and the fall share the `wall` view.

Both draw functions use one small helper, a local of the world block:

```lua
	local function put(b, name, size, x, y, z, colour, shape, turn) -- builder units: x along the wall, y up from the foot, z out of the rock
		return b.put({ Name = name, Shape = shape, Size = size, At = Vector3.new(x, y, z), Turn = turn, Color = colour })
	end
```

### 9.1 Ground build `TempleDoor` (replaces TempleFront): a small temple door at the cliff's foot
W 20, H 18, `up = 0`, `out = 4` (every piece's outer face at most 4 off the rock, so at |x| >= 95.6). The plinth is a
level terrace on the slope: its top is 2.6 over the ground at the build's middle, which keeps it above the ground at the
uphill end (the slope rises 2.1 over 10 studs) and shows it 4.7 tall at the downhill end.

| part | size (x, y, z) | At (x, y, z) | colour | note |
|---|---|---|---|---|
| `TemplePlinth` | 20 x 5.4 x 4 | (0, -0.1, 2) | `stone` | |
| `TempleStep` | 8 x 0.5 x 1.4 | (0, 2.85, 3.2) | `stoneDk` | |
| `TempleWall` | 14 x 11 x 0.6 | (0, 8.1, 0.3) | `stoneDk` | |
| `TempleDoor` | 4.4 x 7 x 0.3 | (0, 6.1, 0.75) | `gold` | |
| `DoorLintel` | 5.6 x 0.6 x 0.5 | (0, 9.9, 0.85) | `stone` | |
| `ColumnBase` x2 | 2.4 x 0.5 x 2.4 | (+-5, 2.85, 2.4) | `gold` | |
| `Column` x2 | Cylinder 9.5 x 1.8 x 1.8, Turn `UP` | (+-5, 7.85, 2.4) | `stone` | |
| `ColumnCapital` x2 | 2.4 x 0.6 x 2.4 | (+-5, 12.9, 2.4) | `gold` | |
| `Entablature` | 16 x 1.4 x 3.6 | (0, 13.9, 1.8) | `stone` | |
| `Frieze` | 16.2 x 0.35 x 0.2 | (0, 13.7, 3.7) | `gold` | |
| `Pediment` x3 | 15 x 1 x 3.2; 11 x 1 x 3; 7 x 1 x 2.8 | (0, 15.1, 1.6); (0, 16.1, 1.5); (0, 17.1, 1.4) | `stone` | |
| `PedimentDisc` | Cylinder 0.3 x 2 x 2, Turn `OUT` | (0, 15.9, 3.35) | `gold` | |
| `LampBracket` x2 | 0.3 x 0.3 x 1.2 | (+-3.4, 8.9, 1.2) | `metal` | |
| `TempleLamp` x2 | 0.9 x 1.2 x 0.9, Neon | (+-3.4, 8.3, 1.65) | `glow` | glow 5 s, 0.3 |
| `Pot` x2 | Cylinder 1.4 x 1.8 x 1.8, Turn `UP` | (+-8.6, 3.3, 2.2) | `stone` | |
| `PotShrub` x2 | Ball 2.2 | (+-8.6, 4.9, 2.2) | `leaf` | Sway 0.03 / 7 s |

25 parts + the shared `BuildRock` = 26.

```lua
	templeDoor = function(b) -- a small temple door at the cliff's foot: terrace, two columns, gold door, pediment, two lamps, two shrubs
		local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
		put(b, "TemplePlinth", Vector3.new(20, 5.4, 4), 0, -0.1, 2, pal.stone)
		put(b, "TempleStep", Vector3.new(8, 0.5, 1.4), 0, 2.85, 3.2, pal.stoneDk)
		put(b, "TempleWall", Vector3.new(14, 11, 0.6), 0, 8.1, 0.3, pal.stoneDk)
		put(b, "TempleDoor", Vector3.new(4.4, 7, 0.3), 0, 6.1, 0.75, pal.gold)
		put(b, "DoorLintel", Vector3.new(5.6, 0.6, 0.5), 0, 9.9, 0.85, pal.stone)
		for _, x in ipairs({ -5, 5 }) do
			put(b, "ColumnBase", Vector3.new(2.4, 0.5, 2.4), x, 2.85, 2.4, pal.gold)
			put(b, "Column", Vector3.new(9.5, 1.8, 1.8), x, 7.85, 2.4, pal.stone, CYL, UP)
			put(b, "ColumnCapital", Vector3.new(2.4, 0.6, 2.4), x, 12.9, 2.4, pal.gold)
		end
		put(b, "Entablature", Vector3.new(16, 1.4, 3.6), 0, 13.9, 1.8, pal.stone)
		put(b, "Frieze", Vector3.new(16.2, 0.35, 0.2), 0, 13.7, 3.7, pal.gold)
		for i, w in ipairs({ { 15, 3.2 }, { 11, 3 }, { 7, 2.8 } }) do
			put(b, "Pediment", Vector3.new(w[1], 1, w[2]), 0, 14.1 + i, w[2] / 2, pal.stone)
		end
		put(b, "PedimentDisc", Vector3.new(0.3, 2, 2), 0, 15.9, 3.35, pal.gold, CYL, OUT)
		for _, x in ipairs({ -3.4, 3.4 }) do
			put(b, "LampBracket", Vector3.new(0.3, 0.3, 1.2), x, 8.9, 1.2, pal.metal)
			glow(b.put({ Name = "TempleLamp", Size = Vector3.new(0.9, 1.2, 0.9), At = Vector3.new(x, 8.3, 1.65), Color = pal.glow,
				Material = Enum.Material.Neon }), 5, 0.3, state.rl)
		end
		for _, x in ipairs({ -8.6, 8.6 }) do
			put(b, "Pot", Vector3.new(1.4, 1.8, 1.8), x, 3.3, 2.2, pal.stone, CYL, UP)
			lively(put(b, "PotShrub", Vector3.one * 2.2, x, 4.9, 2.2, pal.leaf, BALL), "Sway", 0.03, 7, { Pivot = b.at(x, 4, 2.2) }, state.rl)
		end
	end
```

### 9.2 Face build `Belvedere` (replaces GoldWings): a marble balcony with a dark-gold door
W 22, H 17, `up = 41`, `out = 6.2`. No creature and no ring or disc: a balcony on three corbels, a balustrade, two potted
shrubs, and behind it a stone panel with a dark-gold door under a stone lintel (the door the balcony opens from). Every
piece's bottom is at y >= 3.5, so at least 42.1 over the slope even at the build's uphill end (41.4 measured square to
the slope); the top (the cornice, y 16.9) is about 58 over the slope at the middle, under the wall's top at +70. No
piece is in the roll zone, struts included.

| part | size (x, y, z) | At (x, y, z) | colour | note |
|---|---|---|---|---|
| `Corbel` x3 | 2 x 3 x 3 | (-7, 5, 1.5), (0, 5, 1.5), (7, 5, 1.5) | `stoneDk` | |
| `Deck` | 20 x 1 x 6 | (0, 7, 3) | `stone` | |
| `DeckTrim` | 20.4 x 0.3 x 0.2 | (0, 6.75, 6.1) | `gold` | |
| `Baluster` x7 | Cylinder 2.8 x 0.7 x 0.7, Turn `UP` | (-9 to 9 step 3, 8.9, 5.6) | `stone` | |
| `Rail` | 20 x 0.5 x 0.6 | (0, 10.55, 5.6) | `stone` | |
| `Rail` x2 | 0.6 x 0.5 x 5 | (+-9.7, 10.55, 3.1) | `stone` | |
| `BackPanel` | 14 x 8.6 x 0.6 | (0, 11.8, 0.3) | `stoneDk` | |
| `BalconyDoor` | 3.6 x 6 x 0.3 | (0, 10.6, 0.75) | `goldDk` | |
| `DoorLintel` | 4.6 x 0.5 x 0.5 | (0, 13.85, 0.85) | `stone` | |
| `Cornice` | 16 x 0.8 x 2 | (0, 16.5, 1) | `stone` | |
| `CorniceTrim` | 16.2 x 0.25 x 0.2 | (0, 16.2, 2.1) | `gold` | |
| `Pot` x2 | Cylinder 1.4 x 1.4 x 1.4, Turn `UP` | (+-7.5, 8.2, 3) | `stone` | |
| `PotShrub` x2 | Ball 1.8 | (+-7.5, 9.6, 3) | `leaf` | Sway 0.03 / 7 s |

24 parts + `BuildRock` = 25.

```lua
	belvedere = function(b) -- a marble balcony set into the face, a dark-gold door in the panel behind it
		local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
		for _, x in ipairs({ -7, 0, 7 }) do put(b, "Corbel", Vector3.new(2, 3, 3), x, 5, 1.5, pal.stoneDk) end
		put(b, "Deck", Vector3.new(20, 1, 6), 0, 7, 3, pal.stone)
		put(b, "DeckTrim", Vector3.new(20.4, 0.3, 0.2), 0, 6.75, 6.1, pal.gold)
		for i = -3, 3 do put(b, "Baluster", Vector3.new(2.8, 0.7, 0.7), i * 3, 8.9, 5.6, pal.stone, CYL, UP) end
		put(b, "Rail", Vector3.new(20, 0.5, 0.6), 0, 10.55, 5.6, pal.stone)
		for _, x in ipairs({ -9.7, 9.7 }) do put(b, "Rail", Vector3.new(0.6, 0.5, 5), x, 10.55, 3.1, pal.stone) end
		put(b, "BackPanel", Vector3.new(14, 8.6, 0.6), 0, 11.8, 0.3, pal.stoneDk)
		put(b, "BalconyDoor", Vector3.new(3.6, 6, 0.3), 0, 10.6, 0.75, pal.goldDk) -- (7.6 to 13.6, just over the deck's top at 7.5)
		put(b, "DoorLintel", Vector3.new(4.6, 0.5, 0.5), 0, 13.85, 0.85, pal.stone)
		put(b, "Cornice", Vector3.new(16, 0.8, 2), 0, 16.5, 1, pal.stone)
		put(b, "CorniceTrim", Vector3.new(16.2, 0.25, 0.2), 0, 16.2, 2.1, pal.gold)
		for _, x in ipairs({ -7.5, 7.5 }) do
			put(b, "Pot", Vector3.new(1.4, 1.4, 1.4), x, 8.2, 3, pal.stone, CYL, UP)
			lively(put(b, "PotShrub", Vector3.one * 1.8, x, 9.6, 3, pal.leaf, BALL), "Sway", 0.03, 7, { Pivot = b.at(x, 8.9, 3) }, state.rl)
		end
	end
```
Why `up = 41` (not 30): the shared `wallBuild` (old build(), map.luau 1863-1885) sets the frame at
min(back + 0.3, 20.5) inside x 110, and the cliff chunks there are 18-26 deep and turned up to 8 degrees, so at some
seeds the rock juts more than 14.4 in at every spot the search tries (d +0, -6, +6, -12, +12) and the frame lands at
|x| < 95.3. The `BuildRock` slab reaches 7 under the build's foot. At `up = 30` its bottom was 23 over the slope, inside
the roll zone's 30; at `up = 41` it is 34 over the slope at the middle and at least 31.6 at the build's uphill end
(11 studs uphill, 2.4 higher ground), so wherever the frame lands no part of the belvedere or its slab is below 30 over
the slope, and `plaza roll zone clear` cannot fail on it. The `wall` view still frames it (about 16 degrees off the view's
centre line; its top, about 341 high, is well inside the 70-degree field).

## 10. Particles, sky clouds, fallers, motion, glow, sounds

### 10.1 Particles, sky, fallers (shared `Plaza.sky(sf, 5, kit, rd)`, S4.6-S4.7)
- `kit.rate = 6` (was 14): the one `Particles` box, 184 x 1 x (zoneLen - 20), 4 over the path, from the frozen
  `PARTICLES.Sparkles` (pale gold sparkles rising slowly, LightEmission 1). Detail.client still cuts it to 0.35x on low
  detail.
- Two `SkyCloud`s (was 3): at z = -1260 and -1400 (each +-15), x within +-70, 100-125 over the path, 4-6 white puffs
  9-16 across, `Drift` 15-30 studs over 120 s, Reach 1500.
- Fallers: none. `Config.Themes[5].Fall` is nil and palette 5 has no `fall` list (S4.7); the sparkles are the air's
  life here.

### 10.2 Every motion in area 5 (Life tags; all `lively(..., rl)` on area 5's life stream)

| what | Motion | Amp | Period (s) | Pivot | count |
|---|---|---|---|---|---|
| `SignHang` (LEVEL board) | Swing | rad(1) | 6 | under the beam | 1 |
| `GateBanner` | Swing | 0.12 | 4.5 | the bar (in area 4 by z; skipped by name) | 2 |
| nook `Plant` | Sway | 0.04 | 6 | the urn's lip or the shrub's foot | 8 |
| wall-top isle (`WallTop`) | Bob | 0.6 | 7 | the grass point | 3 |
| folly `Plant` | Sway | 0.04 | 6 | the shrub's foot | 3 |
| Tree `Look` | Sway | 0.025 | 6 | the planted foot | about 5 (0-10) |
| `IsleTree` on a resting isle | Sway | 0.02 | 6.5 | the trunk's foot | 2 |
| `PotShrub` on the builds | Sway | 0.03 | 7 | the pot's top | 4 |
| `SkyCloud` | Drift | 15-30 | 120 | (Reach 1500) | 2 |

About 30 `Lively` instances (limit 60). For mapcheck's `lively area`: about 25 Sway/Bob in area 5 (at least 8 even with
no trees: 8 nooks + 3 isles + 3 follies + 2 isle trees + 4 shrubs = 20), exactly 1 Swing (the sign), the 6 eggs' Hover
(unchanged) and 2 Drift. Nothing in a slider's look moves. The isles are the only `Bob` in the map (S4.0 asks a
reason: 5.2).

### 10.3 Glows and lights
- `Glow` parts: 2 `GateLantern` (5 s, 0.3), 1 `LampGlass` on the odds board (5 s, 0.3), 2 `TempleLamp` (5 s, 0.3) = 5
  (S7.3 wants 2-12). All `pal.glow` (255, 244, 205) Neon, the longest side 1.6.
- Neon parts in area 5: those 5 (limit 24; the Water fall has none). Glass: the fall's 3. PointLights: 0.
  ParticleEmitters: 3 (the Sparkles box, the fall's `Flow` and `Mist`).

### 10.4 Sounds
- Kept: the area's music and ambience (`Config.Themes[5].Music` and `.Ambience`, played by Music.client.lua as you walk
  in; nothing in the map changes them).
- New in the map: the one `Waterfall` loop on the `CascadePool`, made by `cascade()` (WorldSound, Volume attribute 0.7,
  built at Volume 0, heard within 140). Today's Light falls have no sound, so area 5 gains one quiet water sound.
- No other sound: no fire, no lava.

## 11. The builder: Plaza.build[5] in order

```lua
	local kit = {
		pal = pal,
		emblem = <section 3>,
		nook = <section 5.1>,
		wallTop = <section 5.2>,
		feature = <section 7.2>,
		Tree = <6.2>, Log = <6.3>, Giant = <6.4>, Landmark = <6.5>, RollingBoulder = <6.6>,
		coverCount = 1, cover = <6.7>,
		cascade = { side = 1, z = -1314, style = "Water", water = pal.water, rim = pal.rim },
		builds = {
			{ side = -1, z = -1252, style = "TempleDoor", W = 20, H = 18, up = 0, out = 4, draw = templeDoor },
			{ side = 1, z = -1392, style = "Belvedere", W = 22, H = 17, up = 41, out = 6.2, draw = belvedere },
		},
		rate = 6,
	}
	Plaza.build[5] = function(k) -- (the build loop calls it with k = 5)
		local rd, rl, ro, rw = Plaza.rng(k, 1), Plaza.rng(k, 2), Plaza.rng(k, 3), Plaza.rng(k, 4)
		local sf = stadium:FindFirstChild("World" .. k)
		state.nook, state.top, state.rl, state.pil = 0, 0, rl, {} -- (the counters start over on every build; the builds' draws use rl)
		Plaza.levelSign(sf, k, kit, rl)
		Plaza.oddsBoard(sf, k, kit, rl)
		Plaza.gatePillars(sf, k, kit, rl)
		Plaza.walls(k, kit, rw, rl)        -- strata kept; the temple door and the belvedere, the fall, the pilasters
		Plaza.looks(k, kit, ro, rl)        -- trees, fallen columns, the cloud bank, the landmarks, the boulders; footing, cover, tracks
		Plaza.nooks(sf, k, kit, rd, rl)
		Plaza.wallTops(sf, k, kit, rd, rl)
		Plaza.sky(sf, k, kit, rd)          -- sparkles at rate 6, two sky clouds, no fallers
		-- no world-only extras
	end
```
Notes for the builder:
- `kit` is declared after `state`, `ball`, `cyl`, `block`, `model`, `put`, `templeDoor` and `belvedere`, so every
  function in it sees them as upvalues. Nothing in the kit refers to `kit` itself (the counters live in `state`), so the
  table constructor never reads a `kit` that does not exist yet.
- For the plan / Task 0 (shared leaves it open; this doc works either way): `Plaza.nooks` and `Plaza.wallTops` set
  each returned Model's `Parent = sf`, and `kit.cover`'s `at` is a CFrame on the slope with the obstacle's yaw; the
  cover parents its parts to `obstacles` and returns nothing.
- `deco`, `lively`, `glow`, `plant`, `rayWall`, `design`, `obstacles`, `stadium`, `C`, `A`, `rad`, `Util` are the old
  top-level names that S3.4 lists as in scope in PLAZA AREAS. `plant` is the old OBSTACLES helper (map.luau 512): it
  draws nothing.
- Order of draws on each stream: `rd` (the shared nook jitter, wall-top x jitter and sky), `rl` (sign, odds, gate, the
  builds' lamps and shrubs, the looks' sways, the nook and wall-top motions), `ro` (`Plaza.looks`: footing angles and
  one cover-side draw per Cover piece), `rw` (`Plaza.walls`: the fall's draws, then 2 per pilaster spot plus the spacing
  draws). All fixed by the call order, so every rebuild is the same.
- In mapcheck (S7.4): `PLAZA_BUILDS[5] = { "TempleDoor", "Belvedere" }`, `PLAZA_FALLS[5] = "Water"`, and `WORLD[5]`
  from section 14.

## 12. What is removed

Everything below goes through the shared strip (S1.2, S2.4) when `PlazaAreas[5]` is true; the old code still runs first,
so every random stream draws as today. Nothing listed is gameplay.

From `Map/Stadium/World5` (all its children):
- The old LEVEL sign: Model `SignBoard` with the 90 x 16 grey `Banner` (gold title in Merriweather), 4 `SignTrim`,
  2 rope `SignHanger`, the gold 230-long `SignBeam`, and the 8 `SignDecor` cloud puffs at the beam's ends.
- The old `OddsSign` (grey board, rarity-coloured text).
- 2 `SkyBeam` holders and their 2 `Beam`s (the 230-tall light shafts).
- The old `Particles` box (Sparkles at rate 14).
- About 50 Blender decorations: `Deco_Cloud` and `Deco_Star` along both path edges (at |x| 86-89, inside the roll zone),
  `Deco_Cloud`, `Deco_Island` and `Deco_Star` on the wall tops, and the two big ones, `Deco_Rainbow` and `Deco_Island`;
  with their `Bob`, `Spin` and `Sway` tags.
- The 3 old `SkyCloud`s (2 new ones are built).

From `Map/Track/Obstacles` in zone 5 (colliders stay):
- The Blender looks: about 5 `Tree_Sky` (purple and pink voxel trees), about 5 `Log` and `Log_Baguette` (a bread
  log), `Giant_Cloud`, the landmark props `Deco_Star` x2, `Deco_Island` x2, `Deco_Cloud` (kept in
  `ReplicatedStorage.Models.Props` as sizing templates), and the welded `Boulder` / `Boulder_Pizza` looks on the 3
  boulders.
- The old `Footing` slabs (2 per standing obstacle), every old white `Cover` puff (5-12 per standing obstacle, 6 per
  log: about 120), the 3 old `SweepTrack`s (rebuilt in `pal.track`). Zone 5 has no Rocks, so no pebbles.

From `Map/WallDesign` in area 5 (strata stay):
- About 22 `WallPillar` features (a 34-tall marble cylinder and 2 gold blocks each) and their `WallGoldVein` zigzags.
- About 23 ledges: `WallLedge`, `WallLedgeTop`, `WallLedgeTuft`.
- Both `Light` cascades (each with a Neon sheet, spout and pool, 6 Neon `FallStreak`, 2 Neon `PoolRipple`, 5 Neon orb
  `PoolSplash`, 14 tall `PoolRim` stones and a Sparkles emitter): 32 Neon parts.
- All 8 `WallBuild`s: 4 `TempleFront` (with the Neon `TempleSeam` and the `TempleSun`) and 4 `GoldWings` (Neon `Halo`,
  `HaloInner`, `Sun`, 18 `Feather`, 18 `FeatherTip`: wings, a creature part).

Not removed or changed: `Cliff`, `WallGrass`, `WallGrassEdge`, `Strata`, `Map/Path/World5` (floor strips, `Base`, `Fill`,
the `Gate` at z -1190), the `TopCap`, the 19 colliders (only their looks go; `Plaza.looks` keeps them at Transparency 1),
`Map/Eggs/World5` (the six Celestial eggs; their models' `Halo` and `Wings` parts belong to the eggs task, S4.11), the
area's music and ambience.

## 13. BasePart budget

Counted from the tables above (T = the number of Trees among the 10 Tree-or-Log slots; about 5).

| group | pieces | parts |
|---|---|---|
| dressing | LEVEL sign 11, odds board 7, gate 18, 4 urn nooks x 9, 4 column nooks x 8, 3 isles x 10, 3 follies x 11, particle box 1, 2 sky clouds x 4-6 | **176-180** (cap 260) |
| obstacles | T trees x (8 + Footing 1 + Cover 2), (10 - T) fallen columns x 5, giant 7 + 1 + 2, 2 star stones x (8 + 1 + 2), 2 resting isles x (11 + 1 + 2), cloud bank 7 + 1 + 2, 3 boulders x (4 + SweepTrack 1) | **135 + 6T: 165** at T = 5 (135-195; cap 247 + 5T = 272) |
| walls | pilasters 9-12 x 6 (at most 14 x 6 = 84, the check's limit), the fall 30, `TempleDoor` 26, `Belvedere` 25 | **135-153** (at most 165; cap 310) |
| kept (not capped) | `Strata` and `WallGrassEdge` on area 5's 35 columns | about 250, unchanged |
| **new in all** | dressing + obstacles + walls | **about 490** (about 450-540 over every T and spot count; S6 allows 870) |

Today, estimated from the code (Studio was not run here): about 590 wall-design parts (pillars and zigzags about 165,
ledges about 92, two falls about 60, eight builds about 270), about 55 plain dressing parts and about 50 Blender
decorations, 19 Blender obstacle looks with about 32 footing slabs, about 120 cover puffs and 3 tracks: roughly 850
plain parts plus about 75 Blender models. After: about 490 plain parts and no Blender model, so the area also drops all
of its meshes' stud Textures.

Phone limits (S6, `plaza phone limits`): Neon 5 (limit 24), Glass 3 (40), PointLights 0 (2), ParticleEmitters 3 (4),
`Lively` about 30 (60), one Sound (inside the `Cascade`), no MeshPart, Texture or Decal. Every Neon part is at most
1.6 on its longest side.

## 14. New mapcheck lines

In the Plaza block of `build/mapcheck.luau` (S7.3), same commit as the builder:

```lua
	PLAZA_BUILDS[5] = { "TempleDoor", "Belvedere" }
	PLAZA_FALLS[5] = "Water"
```

and `WORLD[5]`, written inside the block after its helpers (so `areaOf` is in scope). `roots` is S7.3's table (each
field a list of instances). Each check fails with the full name of the first offender:

| check name | what it asserts |
|---|---|
| `sky landmark looks` | every `Landmark` collider in area 5 has a `Look` of its kind: `Deco_Star` has 1 `StoneSlab` and 4 `StarSquare`; `Deco_Cloud` has 7 `CloudPuff`; any other has 4 `IsleRock`, 1 `IsleGrass` and a Model `IsleTree` |
| `sky cloud bank` | the area's `Giant` has a `Look` of exactly 7 `CloudPuff` |
| `sky fallen columns` | every `Log` collider's `Look` has one Cylinder `ColumnShaft` 35.4 long, 2 `ColumnEnd`, 2 `ColumnBand`, and is not `Lively` |
| `sky trees sway` | every `Tree` collider's `Look` is tagged `Lively`, Motion `Sway`, Amp <= 0.03, with a CFrame `Pivot` |
| `sky wall tops` | every `WallTop` in `World5` is an isle (tagged `Lively`, Motion `Bob`, Amp 0.6) or a folly (two `FollyColumn`s): isles + follies equals the `WallTop` count, with at least 2 of each (the shared helper places 3-6 and may drop a spot whose ray misses) |
| `sky only isles bob` | no other instance in area 5's roots has Motion `Bob` |
| `sky pilasters` | every BasePart directly under `WallDesign` in area 5 (not in a `Cascade` or `WallBuild`, not `Strata`) is named `Pilaster...`; 8-14 `PilasterShaft`s, at least 3 of them on the summit's end wall (z < -1475); every `PilasterCorbel`'s bottom at least 31 over `Util.TrackY` at its z |
| `sky no beams or rainbow` | no `Beam` instance and no name containing `Rainbow` or `SkyBeam` anywhere in area 5's roots |
| `sky gate star` | both `GateBanner`s in `World5` carry a SurfaceGui with exactly 4 Frames named `Star` |
| `sky cascade gold` | the area's `Cascade` has a Glass `CascadeSheet` whose colour is (250, 236, 190) (`ToHex() == "faecbe"`) |

```lua
	WORLD[5] = function(k, roots)
		local all = {} -- every instance in or under the area's roots
		for _, list in ipairs({ roots.dressing, roots.obstacles, roots.walls }) do
			for _, r in ipairs(list) do
				table.insert(all, r)
				for _, d in ipairs(r:GetDescendants()) do table.insert(all, d) end
			end
		end
		local function count(m) -- how many BaseParts of each name a model holds
			local t = {}
			for _, d in ipairs(m and m:GetDescendants() or {}) do if d:IsA("BasePart") then t[d.Name] = (t[d.Name] or 0) + 1 end end
			return t
		end
		for _, o in ipairs(CS:GetTagged("Obstacle")) do
			if areaOf(o) ~= k then continue end
			local look, kind = o:FindFirstChild("Look"), o:GetAttribute("Kind")
			local n = count(look)
			if kind == "Landmark" then
				local want = o:GetAttribute("Look")
				check("sky landmark looks", want == "Deco_Star" and n.StoneSlab == 1 and n.StarSquare == 4
					or want == "Deco_Cloud" and n.CloudPuff == 7
					or want ~= "Deco_Star" and want ~= "Deco_Cloud" and n.IsleRock == 4 and n.IsleGrass == 1 and look:FindFirstChild("IsleTree") ~= nil,
					o:GetFullName() .. " " .. tostring(want))
			elseif kind == "Giant" then
				check("sky cloud bank", n.CloudPuff == 7, o:GetFullName())
			elseif kind == "Log" then
				local shaft = look and look:FindFirstChild("ColumnShaft")
				check("sky fallen columns", shaft ~= nil and shaft.Shape == Enum.PartType.Cylinder and math.abs(shaft.Size.X - 35.4) < 0.01
					and n.ColumnEnd == 2 and n.ColumnBand == 2 and not CS:HasTag(look, "Lively"), o:GetFullName())
			elseif kind == "Tree" then
				check("sky trees sway", look ~= nil and CS:HasTag(look, "Lively") and look:GetAttribute("Motion") == "Sway"
					and (look:GetAttribute("Amp") or 1) <= 0.03 and typeof(look:GetAttribute("Pivot")) == "CFrame", o:GetFullName())
			end
		end
		local sf = map.Stadium:FindFirstChild("World" .. k)
		local tops, isles, follies, stars = 0, 0, 0, 0
		for _, m in ipairs(sf and sf:GetDescendants() or {}) do
			if m:IsA("Model") and m.Name == "WallTop" then
				tops += 1
				if CS:HasTag(m, "Lively") and m:GetAttribute("Motion") == "Bob" and m:GetAttribute("Amp") == 0.6 then isles += 1 end
				if count(m).FollyColumn == 2 then follies += 1 end
			elseif m:IsA("Model") and m.Name == "GateBanner" then
				local cloth = m:FindFirstChild("Cloth")
				local gui = cloth and cloth:FindFirstChildOfClass("SurfaceGui")
				local n = 0
				for _, f in ipairs(gui and gui:GetChildren() or {}) do if f:IsA("Frame") and f.Name == "Star" then n += 1 end end
				if n == 4 then stars += 1 end
			end
		end
		check("sky wall tops", isles >= 2 and follies >= 2 and isles + follies == tops, ("area %d: %d wall tops, %d isles bob, %d follies"):format(k, tops, isles, follies))
		check("sky gate star", stars == 2, ("area %d: %d banners with the star"):format(k, stars))
		local shafts, summit = 0, 0
		for _, x in ipairs(all) do
			check("sky only isles bob", x:GetAttribute("Motion") ~= "Bob" or x.Name == "WallTop", x:GetFullName())
			check("sky no beams or rainbow", not x:IsA("Beam") and not x.Name:find("Rainbow") and not x.Name:find("SkyBeam"), x:GetFullName())
		end
		for _, x in ipairs(roots.walls) do
			if x:IsA("BasePart") then -- (the features: every other wall piece sits in a Cascade or WallBuild model)
				check("sky pilasters", x.Name:match("^Pilaster") ~= nil, x:GetFullName())
				if x.Name == "PilasterShaft" then
					shafts += 1
					if x.Position.Z < -1475 then summit += 1 end
				elseif x.Name == "PilasterCorbel" then
					check("sky pilasters", x.Position.Y - 0.8 >= Util.TrackY(x.Position.Z) + 31, x:GetFullName())
				end
			elseif x:IsA("Model") and x.Name == "Cascade" then
				local sheet = x:FindFirstChild("CascadeSheet")
				check("sky cascade gold", sheet ~= nil and sheet.Material == Enum.Material.Glass and sheet.Color:ToHex() == "faecbe", x:GetFullName())
			end
		end
		check("sky pilasters", shafts >= 8 and shafts <= 14 and summit >= 3, ("area %d: %d pilasters, %d on the summit wall"):format(k, shafts, summit))
	end
```
(`map`, `check`, `CS` and `Util` are mapcheck's own top-level names (lines 3-21; `map.Stadium:FindFirstChild("World" .. k)`
is the lookup mapcheck already uses at lines 403 and 532); `areaOf` is the Plaza block's helper.)

With `PlazaAreas[5]` false none of this runs and mapcheck returns exactly `PASS` (S7.4). With it true, the shared
`plaza ...` checks of S7.3 also bind area 5: decor flags, roll zone clear, cover, look, slider look welded, look covers
its collider, look planted, level sign, odds board, gate pillars, cascade (with the egg and slider distances), wall
builds (exactly two, styles from `PLAZA_BUILDS[5]`), nooks and wall tops, falling (none here), glows (5), palette,
small lights, no creatures, budget and phone limits.

## 15. Screenshots that prove the result

Shoot as S8.1 says (FieldOfView 70, `CFrame.lookAt(eye, target)`, the 2260 x 768 window, edit mode right after a full
rebuild). Views from `build/cameras.luau` [5] and the `odds` view of S8.2. Each after-shot pairs with its before-shot in
`.superpowers/sdd/2026-10-30-worlds-plaza/shots/`.

| view | eye -> target | what the after-shot must show |
|---|---|---|
| `world5-foot` | (-25, 256.6, -1202) -> (-10, 284.3, -1350) | the whole zone from just past the gate: the temple door at the left wall's foot, the pale-gold fall on the right wall with its pool lying flat, the belvedere up the right wall further on, pilasters spaced along both walls and in a row across the summit wall, three isles and three follies on the skyline, the mint floor open between sage trees, fallen columns, star stones, the cloud bank; no Neon slabs, no beams, no wings, no rainbow |
| `world5-top` | (0, 330, -1462) -> (0, 261.4, -1290) | looking down the zone from the summit: obstacles in their old places with small pale footings and one cloud wisp each, the fall and both builds, the LEVEL board over the gate far below |
| `world5-above` | (0, 470, -1050) -> (0, 270, -1350) | the zone from high above: open floor, one fall (not two), two builds (not eight), six wall tops, two sky clouds; the sky beams gone |
| `world5-sign` | (0, 286.9, -1135.5) -> (0, 290.9, -1190.5) | the cream LEVEL board (LEVEL 5 / SKY PEAK / 1.50K SPEED, red dash) hanging on two ropes from the pale-oak beam on its stone pads; the white gate pillars with lanterns and pale-gold banners with the cream star |
| `world5-wall` | (20, 288.6, -1300) -> (110, 311.4, -1360) | the right wall: the pale-gold fall at z -1314 (Glass, white streaks, mist, a flat grey-blue pool), pilasters high on the face, the white/gold/cream strata, the belvedere 41 up at z -1392, an isle or folly on top |
| `world5-egg` | (58.4, 298.2, -1439.8) -> (64.4, 295.2, -1447.8) | the Large Celestial egg exactly where it was (the egg model itself is the eggs task's); no Plaza piece near it but the floor |
| `world5-odds` | (-72, 251.9, -1208) -> (-95.6, 251.0, -1208) | the odds board readable: CELESTIAL EGG, red dash, EPIC 40%, LEGENDARY 35%, MYTHIC 22%, SECRET 3% with coloured dots, the lamp on its cap |
| `world4-top` (retake, S8.3) | (0, 265, -1205) -> (0, 201.4, -1010) | world 4 unchanged apart from area 5's gate pillars and sign now in the near frame |

The six Celestial eggs in `Map/Eggs/World5` keep their models' `Halo` and `Wings` parts until the eggs task (S4.11), so
the `foot`, `top` and `egg` after-shots still show them: they belong to that task and are exempt from this review until
then. Nothing the area builds has a wing or a halo.

Review (S8.4) for each pair: the world reads as white stone and gold with clouds and isles; fewer pieces (in `foot` and
`top`, at most 7 standing pieces per 100 studs: area 5 has at most 19 by construction, 8 nooks + 6 wall tops + 2 builds +
1 fall + the gate + the odds board, over 280 studs); nothing new on the floor but the obstacles' looks with one wisp each
and the flat pool; no creature, wing or halo in anything the area builds (the eggs as above); Neon only on the five small lamps; the signs are cream with walnut letters
and a red dash; the materials match the hub's studded stone and timber; the obstacles and eggs stand where they stood.

## 16. Why it is calmer than before

Side by side with `world5-foot-before.png`, `world5-top-before.png` and `world5-wall-before.png`:

- **Fewer things standing.** Counted the same way before and after (wall features included): the before-shots show,
  in one 280-stud zone, about 50 voxel props (clouds, neon stars, islands, a rainbow), 8 wall builds, 2 glowing falls,
  about 22 pillars with zigzags and about 23 floating ledges: over 100 pieces, about 37 per 100 studs of path. After:
  8 nooks, 6 wall tops, 2 builds, 1 fall, the gate and the odds board (19) plus 9-12 pilasters: 28-31 pieces, 10-11 per
  100 studs, each hand-built and each with room round it. S8.4's rule-2 count, which leaves wall features out in every
  area, is 19 (6.8 per 100). The pilasters were thinned to match the other worlds (10-12 feature spots per area, S4.9): 5-7
  on the two canyon walls, one about every 96 studs on each, and 4-5 across the summit wall.
- **No glare.** Before, about 55 Neon parts glow at once: two 16-Neon light falls, four Neon halos, four temple seams,
  the neon-yellow stars along both edges, plus two 230-tall sky beams. After: five small lamps (the largest 1.6 studs)
  and no beams. The fall is pale-gold glass, not a light slab.
- **Muted colour.** Before: saturated yellow gold (255, 205, 90), neon yellow (255, 217, 76), purple and pink tree
  crowns. After: white marble (242, 238, 228), a soft gold (214, 178, 98) on rings, capitals and stars, sage crowns
  and pale trunks, white clouds. Every part stays under the 0.75 saturation line.
- **Open ground.** Before, every obstacle sat in a ring of 5-12 white puffs (about 120 in the zone) and clouds and stars
  stood along the path's edges inside the roll zone. After: one small cloud wisp at each standing obstacle, none at the
  fallen columns, and every edge piece behind |x| 95.3.
- **Gentle motion.** Before: spinning stars, bobbing clouds and islands, swaying trees, sparkles at rate 14. After:
  three isles breathing up and down 0.6 studs, slow sways on plants and trees, one swinging sign and two banners,
  sparkles at rate 6.
- **No creature.** The golden wings and their halos are gone, and no ring-and-disc stands in their place; the summit
  keeps its temple, its clouds, its isles and its stars, built from plain parts like the hub and the plots. (The eggs'
  own `Halo` and `Wings` parts go in the eggs task, S4.11; until then they are the one place a halo still shows.)
- **Same game.** Every collider, egg, gate, path strip and cliff is where it was; the fingerprint proves it (S2.5).

## Revision log

- gameplay #1 (important): `Deco_Island` look now fills its box: a square upper rock course 0.9X x 0.25Y x 0.9Z over the
  drum (rock and grass to 0.59Y + 0.8), a wide low crown whose top is the box's top less 1 (11 parts, was 10);
  `Deco_Cloud` end puffs raised to 0.45D; `sky landmark looks` wants 4 `IsleRock`; budget updated (obstacles 135 + 6T).
- gameplay #2 (important): Belvedere `up = 41` (both build tables, 9.2, the `wall` shot); the BuildRock slab's bottom is
  then at least 31.6 over the slope wherever the frame lands; the "move z by 12" fix removed; wall view re-checked.
- gameplay #3 (minor): section 8 now asks for the six egg positions to be recorded before building and says what to do
  if both fall spots fail; the proposed third spot (right wall z -1300) ruled out (about 4 from row 37's star stone box).
- gameplay #4 (minor): note in 6.2 that the crown reaches about 3.8s past a 1.5s collider, as allowed; do not enlarge it.
- plaza #1 (important): `SunRing` and `SunDisc` dropped; `BalconyDoor` (3.6 x 6 x 0.3, `goldDk`) and `DoorLintel`
  (4.6 x 0.5 x 0.5, `stone`) added, still 24 parts; wording in sections 0, 1.1, 9.2 and 16 updated. No ring-and-disc
  remains (the temple door's 2-stud `PedimentDisc` is a lone disc, no ring).
- plaza #2 (important): side pilasters thinned in `kit.feature` (a canyon-wall spot under 56 studs from the last built
  one is skipped, `state.pil`): 9-12 in all, 4-5 on the summit wall; `sky pilasters` now 8-14 with at least 3 on the
  summit wall; wall budget 135-153, total about 490; section 16 restated with the pilasters counted (28-31 pieces,
  10-11 per 100 studs; rule-2 count 19).
- plaza #3 (minor): section 15 says the eggs' `Halo` and `Wings` belong to the eggs task and are exempt until then;
  section 16 reworded.
- plaza #4 (minor): ruled, locals kept (shared's palette is final byte for byte; no shared cream constant exists).
- plaza #5 (minor, optional): pairing under a lintel ruled not cheap; the thinning gives each side pilaster room instead.
- build #1 (minor): jut guard added after `on.rock` (canyon walls only, |x| < 90.5 skipped, so parts keep |x| >= 89;
  the critic's 89.5 would allow 88); draws unchanged.
- build #2 (minor): note for the plan / Task 0 added to section 11 (who parents nook and wall-top Models; `kit.cover`'s
  `at` is a CFrame).
- build #3 (minor): `sky wall tops` now asks isles + follies == the `WallTop` count with at least 2 of each.
- build #4 (minor): 6.2 says the canopy is the 4 `Crown` balls; the 3 `Blossom`s are details outside the 3-5 count.
- build #5 (minor): first line set to FINAL.
