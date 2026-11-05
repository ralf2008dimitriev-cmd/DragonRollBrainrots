FINAL (critiqued by gameplay, plaza and build critics; revised)

# World 1, Grassy Base, in the Plaza way

Status: all 14 sections written, critiqued and revised (see the Revision log at the end). Builds on `design/shared.md` (FINAL): every rule there holds here, and
this doc only fills in what shared.md leaves to the world (the kit, the looks, the builds, the checks). Line numbers
are today's `build/map.luau` (2,407 lines) and `build/mapcheck.luau` (1,213 lines). The world 1 task also writes the
shared helpers of shared.md section 4 (9.2 step 2) and area 0's builder (section 8 here).

## 1. What world 1 is, and the coordinates used

### 1.1 Identity: what stays, what calms
Grassy Base is grass and flowers. Today that is said by about 50 Blender props (bushes, flowers, red mushrooms,
fences, a windmill), about 35 hanging vine strands and 17 floating ledges on the walls, two waterfalls, eight
HobbitDoor and Balcony builds, pollen and 50 falling petals (before-shots: `world1-*-before.png`). The Plaza version
keeps every one of those ideas, once, hand-built, in the hub's own colours:
- grass and flowers: flower banks and a split-rail fence at the foot of the cliffs (8 nooks), trees on the wall tops,
  one flowering tuft at each standing obstacle, clipped hedges and a round topiary as the big obstacles;
- the windmill: one small hand-built windmill on the left wall top, its sails turning once every 24 s;
- mushrooms: one small brown-capped mushroom in each fence nook (no red caps);
- fences: the split-rail fence nooks and the fence landmark;
- vines: one ivy strand with two blossoms every 48 studs per wall (about 10 in the area, 9 parts each);
- water: one waterfall (right wall), its rim flat;
- the two builds: `HillDoor` (a round door in a grassy bank, the HobbitDoor calmed and renamed) on the ground, and
  `Balcony` (a timber balcony and white cottage) up the face. Neither shows any creature;
- pollen (rate 4, was 6) and 24 falling petals (were 50) in the theme's own petal colours.
Calmed: the palette is the hub's `PZ` (palette 1 of shared.md 5.2); no saturated red mushroom caps or berries; no
green-on-green lettering; Neon only on 5 small lamps; no floating ledges; no pebbles; nothing new on the walk floor
but one tuft per standing obstacle.

### 1.2 Coordinates
- Zone 1: z from `zoneStart(1)` = -70 (downhill edge, the canyon mouth) to `zoneStart(2)` = -350 (world 2's gate).
- Floor height: `Util.TrackY(z)` = 300 x (-70 - z) / 1400 = (-70 - z) x 3/14 (0 at z -70, 60 at z -350; slope 12.09
  degrees). Values used below: TrackY(-85) = 3.214, TrackY(-98.5) = 6.107, TrackY(-102) = 6.857, TrackY(-116) = 9.857,
  TrackY(-180) = 23.571, TrackY(-210) = 30.0, TrackY(-245) = 37.5, TrackY(-290) = 47.143.
- `Util.TrackFrame(x, z)` = a CFrame at (x, TrackY(z), z) tilted 12.09 degrees about X, so it lies on the slope
  (its +Y is the slope's normal, its +Z points downhill).
- Walls: the right canyon wall is wall-loop segment 4 (line x = 110, `inward` = (-1, 0, 0), `on.d(z)` = -70 - z); the
  left is segment 6 (line x = -110, `inward` = (1, 0, 0), `on.d(z)` = z + 1495). Wall height `wallHeight(z)` =
  TrackY(z) + 70; each wall column's WallGrass top is level at its column's height + 1 (columns every 23.75 studs
  along the canyon), so a wall top steps up the slope.
- `side`: +1 = right wall (x > 0), -1 = left wall. In nooks and wall tops below, a part's offset is given as
  (u, y, w): u = studs toward the path (world x = at.X - side x u), y = up, w = along the wall (world z = at.Z + w,
  so +w is downhill, toward the hub).
- Wall builds use shared.md 4.9's build frame: x along the wall, y up from the build's foot, z out of the rock.

### 1.3 Rules this doc relies on (so nothing is guessed)
- Every part is made with `deco` (shared 2.1). No MeshPart, Decal, Texture, Glass (except the cascade's own water)
  or Neon (except the 5 lamps of section 9.3).
- Balls are uniform: Roblox keeps a Ball's three sizes equal, so every Ball here is `Vector3.one * d`. A Cylinder's
  axis is its X and its Y and Z are equal: `Vector3.new(length, d, d)`. Upright cylinder: `* UP` with
  `UP = A(0, 0, rad(90))`; a cylinder whose axis runs out of the rock in a wall build: `Turn = OUT` with
  `OUT = A(0, rad(90), 0)` (the old `ROUND`).
- Material: `deco`'s SmoothPlastic (STUDS turns it into studded Plastic, like the hub). Colours are the palette's:
  `pal = Plaza.palette[1]`, plus `PZ.white` (250, 247, 238) and `PZ.red` (217, 71, 60) from `Plaza.PZ` for the
  cottage, its roof and the windmill's cap (the hub kiosk's own colours; saturation 0.05 and 0.72).
- Balls and cylinders already have equal sizes when `part()` sets their properties, so the order in which it sets
  `Shape` and `Size` (a `pairs` loop) never changes a size.
- Palette 1 (shared 5.2) resolved: stone (221, 209, 187), stoneDk (188, 172, 144), kerb (177, 157, 124),
  wood (201, 143, 85), woodDk (125, 80, 48), rope (190, 165, 120), metal (74, 67, 60), brass (201, 162, 90),
  glow (255, 239, 196), cloth (134, 178, 116), patch (136, 139, 67), track (124, 180, 74), rock (150, 145, 140),
  rockDk (124, 120, 116), bark (125, 80, 48), cut (222, 186, 132), leaf (90, 165, 79), leaf2 (114, 185, 96),
  leaf3 (74, 146, 70), bloom = { (255, 255, 255), (255, 199, 214), (255, 224, 138) }, water (128, 186, 222),
  rim (150, 145, 140), fall = { (255, 170, 205), (255, 250, 245), (255, 225, 110) }. All at most 0.75 saturation.
- Names: none of shared 4.0's banned or old names (so no `Rock*`, `Log*`, `Tree_*`, `Lantern`, `Wall*`, `Deco_*`),
  no creature word. The look pieces are called `Stone`, `Moss`, `Bark`, `Crown`, `Hedge`, `FencePost`, and so on.

## 2. The kit and the builder (the world 1 block of PLAZA AREAS)

The block sits after the shared builders block (shared 3.4). Locals of the block: `pal`, `PZ`, `OUT`, `UP`, `piece`,
`plantSway`, `NOOK`, `WALLTOP`, `kit` (9, well under the 40 of shared 3.4). It also sets one shared field,
`Plaza.ivy` (section 7.1), which area 0's block calls. The shared helpers this kit relies on pass `at` as a CFrame:
`Plaza.nooks` passes `CFrame.new(side * 99, Util.TrackY(z), z)` and `Plaza.wallTops` passes `CFrame.new(hit.Position)`
(the WallGrass top under the spot), and `Plaza.footing` calls `kit.cover(at, ro)` with `at = Util.TrackFrame(px, pz)`
(the cover spot on the slope, px and pz from shared 4.8's angle rule); the world 1 task writes all three helpers that
way. A Vector3 `at` would error in `CFrame.new(at.Position)`.

```lua
do -- world 1, Grassy Base (design/world1.md)
	local pal, PZ = Plaza.palette[1], Plaza.PZ
	local OUT, UP = A(0, rad(90), 0), A(0, 0, rad(90)) -- a cylinder's axis out of the rock (build frame); upright
	-- one plain part: shape "Ball" (size = diameter), "Cyl" (size = Vector3.new(length, d, d)) or a Block
	local function piece(m, name, shape, size, cf, colour)
		return deco({ Name = name, Shape = shape == "Ball" and Enum.PartType.Ball or shape == "Cyl" and Enum.PartType.Cylinder or nil,
			Size = shape == "Ball" and Vector3.one * size or size, CFrame = cf, Color = colour, Parent = m })
	end
	-- plant a Model built level at its ground point, then sway the given sub-model about the planted foot
	local function plantSway(m, sub, amp, period, rl)
		plant(m)
		if sub then lively(sub, "Sway", amp, period, { Pivot = m:GetPivot() }, rl) end
		return m
	end
	local NOOK = { [1] = "FlowerBank", [-1] = "FenceCorner" }                 -- section 5.1 (right / left wall)
	local WALLTOP = { "TreeA", "TreeB", "Windmill", "TreeA", "TreeB", "TreeA" } -- section 5.2, spot i = 0..5 is WALLTOP[i + 1]
	Plaza.ivy = function(on, d, g, top, rw, rl, p) ... end                     -- section 7.1
	local kit = {
		pal = pal,
		emblem = function(gui) end, -- unused: world 1 has no speed gate (the gate at z -350 is world 2's)
		nook = function(at, side, rd, rl) ... end,       -- section 5.1: Model "Nook"
		wallTop = function(at, side, rd, rl) ... end,    -- section 5.2: Model "WallTop", kind WALLTOP[i + 1] with
		                                                 -- i = math.round((zoneStart(1) - 23 - at.Position.Z) / 46.7)
		feature = function(on, d, g, top, rw, rl) return Plaza.ivy(on, d, g, top, rw, rl, pal) end, -- section 7.1
		Rock = ..., Log = ..., Tree = ..., Giant = ..., Landmark = ..., -- section 6: (c, ro, rl) -> Model
		cover = function(at, ro) ... end,                -- section 6.6
		coverCount = 1,
		cascade = { side = 1, z = -245, style = "Water", water = pal.water, rim = pal.rim }, -- section 7.3
		builds = {
			{ side = 1, z = -180, style = "HillDoor", W = 18, H = 16, up = 0, out = 2.6, draw = function(b) ... end },  -- 7.4
			{ side = -1, z = -290, style = "Balcony", W = 20, H = 10, up = 42, out = 6.5, draw = function(b) ... end }, -- 7.5
		},
		rate = 4, -- Pollen (was 6)
	}
	Plaza.build[1] = function(k)
		local rd, rl, ro, rw = Plaza.rng(k, 1), Plaza.rng(k, 2), Plaza.rng(k, 3), Plaza.rng(k, 4)
		local sf = stadium:FindFirstChild("World" .. k)
		Plaza.levelSign(sf, k, kit, rl)
		Plaza.oddsBoard(sf, k, kit, rl)
		Plaza.finish(sf, kit, rl)
		Plaza.walls(k, kit, rw, rl)
		Plaza.looks(k, kit, ro, rl)
		Plaza.nooks(sf, k, kit, rd, rl)
		Plaza.wallTops(sf, k, kit, rd, rl)
		Plaza.sky(sf, k, kit, rd)
		-- no world-only extras
	end
end
```

How the kit's look functions meet `Plaza.looks` (shared 4.8): each returns its Model with `WorldPivot` at the
collider's ground point. The upright kinds (Tree, Giant, Landmark) call `plant(m)` themselves (Tree through
`plantSway`, before it tags anything `Lively`: a Pivot attribute must be the planted foot). `Plaza.looks` then takes
the footing's w x d exactly so:
`local w, d; if kind == "Log" then w = nil elseif kind == "Rock" or kind == "Giant" or c.Shape == Enum.PartType.Ball then w, d = c.Size.X, c.Size.X else w, d = plant(m) end`
(a Log has no footing; the Tree and an upright Landmark take `plant`'s w x d; a Ball fallback Landmark, 6, counts as a
Giant). `plant` is idempotent: the second call finds the downhill bottom edge already
0.15 under the slope and moves nothing, and a Tree's or Landmark's bottom is level, so its w x d is the look's bottom
as shared 4.8 wants. The Rock is never planted (it sits sunk 0.2s like its collider; planting would lift it 0.5-1.6),
and the Giant's bottom lies on the slope, where `plant`'s "within 1 stud of the lowest corner" box would return only
its downhill strip, so both use the collider's own size.

## 3. The LEVEL sign and its support

Built by the shared `Plaza.levelSign` (shared 4.2) with palette 1; world 1's values, resolved:

| Part (Model) | Size (x, y, z) | Where | Colour |
|---|---|---|---|
| `SignPad` x2 (LevelSign) | 5 x (top + 0.8 - hit.Y) x 5 | standing on the WallGrass hit at x = -104 and x = 104, z = -98.5 | stoneDk (188, 172, 144) |
| `SignBeam` | 216 x 2.4 x 2.4 | centre (0, top + 2.0, -98.5) | wood (201, 143, 85) |
| `BeamCap` x2 | 0.4 x 2.8 x 2.8 | x = -108.2 and 108.2, same y and z as the beam | woodDk (125, 80, 48) |
| `LevelBoard` (SignHang) | 60 x 13 x 0.6 | centre (0, 56.857, -98.5) | wood (201, 143, 85) |
| `BoardCap` (SignHang) | 61.2 x 0.5 x 1.1 | centre (0, 63.607, -98.5) (on the board's top edge 63.357) | woodDk |
| `SignRope` x2 (SignHang) | 0.35 x L x 0.35 | x = -24 and 24, z = -98.5, from 63.857 up to top + 0.8 | rope (190, 165, 120) |
| `RopeHook` x2 (SignHang) | 0.5 x 0.6 x 0.5 | centre (+-24, top + 0.8 - 0.3, -98.5) (under the beam, at the rope tops) | metal (74, 67, 60) |

- `top` = the higher of the two WallGrass tops hit by the rays at x = +-104, z = -98.5 (shared 4.2). At z -98.5 the
  wall columns are those at z -93.75 (grass top 76.09) and z -117.5 (grass top 81.18, its slab 36-40 long, reaching
  z -97.5 to -99.5), so `top` is 76.1 or 81.2 and each rope is about 13 or 18 long. Nothing here is guessed in
  Studio: the rays decide.
- The board hangs at `yb = Util.TrackY(signZ(1)) + 50` = 56.857, the same height and z as today, so the `sign` camera
  (eye (0, 52.9, -43.5), target (0, 56.9, -98.5)) frames it.
- Faces (both `Front` and `Back`, `PixelsPerStud = 18`): `"LEVEL 1"` (0.16 tall at y 0.2, FredokaOne, `SUB`
  (110, 90, 68)); `"GRASSY BASE"` (0.4 at 0.5, LuckiestGuy, `INK` (59, 42, 29)); `"WALK UP  ·  ROLL DOWN"` (0.15 at
  0.85, FredokaOne, `SUB`); red dash (217, 71, 60) at y 0.72, on the cream panel (247, 240, 225) with its 3-px rule
  (201, 174, 132). World 1 needs no speed (MinSpeed 0), so line 3 is the walking hint, as on the hub's path gate.
- Motion: `SignHang` swings: `lively(SignHang, "Swing", rad(1), 6, { Pivot = CFrame.new(0, top + 0.8, -98.5) }, rl)`.
  Its pivot is at z -98.5, in area 1, so area 1 has exactly one Swing (mapcheck `lively area`).
- 11 parts. Removed: the old 90 x 16 `Banner`, 4 `SignTrim`, 2 `SignHanger`, the 230-long `SignBeam` at +66 and the
  28 `SignDecor` vine bits (14 strands, 14 leaf balls).

## 4. The finish (world 1's gate surroundings) and the odds board

World 1 has no speed gate: its downhill edge is the canyon mouth, 6 studs past the hub's path gate (z -64), and its
uphill edge is world 2's gate (z -350, built by world 2's task). Its "gate" is the finish, where eggs hatch. Within
15 studs of z -350 world 1 puts nothing (nooks stop 20 short of it, section 5.1).

### 4.1 The finish (`Plaza.finish(sf, kit, rl)`, shared 4.5), resolved
| Part | Size | Where | Colour, material |
|---|---|---|---|
| `Map/Track/FinishLine` (existing, gameplay) | 190 x 0.2 x 3 (unchanged) | z -85 (unchanged) | `Color` = stone (221, 209, 187), `Material` = SmoothPlastic (was white Neon) |
| `FinishKerb` x2 | 190 x 0.26 x 0.45 | `Util.TrackFrame(0, z) * CFrame.new(0, 0.13, 0)` at z = -83.275 and -86.725 | kerb (177, 157, 124) |
| `FinishPlate` x2 | 1.6 x 0.4 x 4.0 | `Util.TrackFrame(side * 94.6, -85) * CFrame.new(0, 0.1, 0)` for side = -1, 1 (x 93.8-95.4, over both kerb ends; from 0.1 under the slope to 0.3 over it) | stoneDk (188, 172, 144) |
| `FinishLamp` x2 | Cyl 0.15 x 0.9, upright on the slope (a flat round lamp set in the plate) | `Util.TrackFrame(side * 94.6, -85) * CFrame.new(0, 0.35, 0) * CFrame.Angles(0, 0, math.rad(90))` (top 0.425 over the slope; `Plaza.finish` is shared code, so it spells the turn out instead of using the kit's `UP`) | glow (255, 239, 196), Neon, `glow(lamp, 5, 0.3, rl)` |

6 parts, 2 glows. Everything lies flat: the kerbs 0.26 over the slope, the plates 0.3, the lamps 0.425, all under
shared 4.0 (b)'s 0.5 and under mapcheck's roll-zone floor of 0.6 (measured square to the slope). Nothing stands at
the line's ends, so eggs that roll down hugging the cliffs (Util.AtFinish widens the finish to the full canyon,
Util.lua:140-145; mapcheck `finish reaches the cliffs` rolls balls against the rock at z -85..-70) meet nothing, and
no part is queryable (`deco`). The hatch band (z > -115) stays clear of anything standing. The strip is the hub's
light stone with low kerbs, not a copy of the hub's walks (those are `PZ.pave` (207, 192, 162) with 0.45 x 0.32
kerbs, map.luau:963-966): a quieter line 21 studs past the path gate, so the seam reads as one green with one stone
line across it.

World 1 rule replacing shared 4.5's bollards (shared.md is frozen, so the rule lives here): `Plaza.finish`, which
the world 1 task writes, builds the table above and no `FinishBollard` or `BollardCap`. Its two `FinishLamp`s lie flat in two `FinishPlate`s at the kerb ends, as above.
shared 7.3's `plaza finish` (2 `FinishKerb`, 2 `FinishLamp` tagged `Glow`) still holds as written; shared 8.4's count
takes "the finish (its two plates, one piece)". Why: at z -85 the cliff chunks (centred x = +-110, 18-26 deep, turned
and tilted up to 8 degrees, map.luau:1352) put rock at floor height at about |x| 95-104, so a 3-tall post at
|x| 96.2-97.8 would stand on the open floor in the lane where wall-hugging eggs roll and hatch. Placing the posts by
ray against the rock was the other choice; flat lamps are simpler and need no ray.

### 4.2 The egg-odds board (`Plaza.oddsBoard(sf, k, kit, rl)`, shared 4.4), resolved
`zo = signZ(1) - 14` = -116, on the left wall, facing +x.

| Part (Model `OddsBoard`) | Size | Where | Colour |
|---|---|---|---|
| `OddsSign` | 0.5 x 9 x 13 | x = -95.6, z = -116, bottom at TrackY(-109.5) + 4 = 12.464 (centre y 16.964) | wood (201, 143, 85) |
| `OddsPost` (downhill) | 0.8 x 14.271 x 0.8 | x = -96.5, z = -109.1, from 8.193 (TrackY(-108.7) - 0.1) to 22.464 | woodDk (125, 80, 48) |
| `OddsPost` (uphill) | 0.8 x 11.314 x 0.8 | x = -96.5, z = -122.9, from 11.15 (TrackY(-122.5) - 0.1) to 22.464 | woodDk |
| `OddsCap` | 1.4 x 0.5 x 15.2 | x = -96.0, centre y 22.714, z = -116 | woodDk |
| `LampBase` | 0.9 x 0.25 x 0.9 | (-96.0, 23.089, -116) | metal (74, 67, 60) |
| `LampGlass` | 0.7 x 0.9 x 0.7 | (-96.0, 23.664, -116), Neon, `glow(..., 5, 0.3, rl)` | glow (255, 239, 196) |
| `LampHat` | 1 x 0.3 x 1 | (-96.0, 24.264, -116) | metal |

7 parts, 1 glow. Panel on the `Right` face (shared 4.4): `"BASIC EGG"` in LuckiestGuy `INK`, the red dash, then three
rows: a dot in Common's colour, `COMMON`, `70%`; Uncommon, `25%`; Rare, `5%` (from `Config.Worlds[1].Odds`,
`Config.RarityOrder`). Every part is at |x| >= 95.35 (the sign's face) and 96.1 (the posts), outside the roll zone.
Removed: the old `OddsSign` (0.6 x 9 x 13 in the theme's board colour with rainbow rarity text and an egg emoji).

## 5. Path-edge nooks and wall tops

### 5.1 Nooks (`kit.nook(at, side, rd, rl)`, placed by the shared `Plaza.nooks`, shared 4.5)
8 spots, 4 per side, ground point `(side * 99, Util.TrackY(z), z)`. The spots before shared 4.5's moves are z =
-87.5, -122.5, -157.5, -192.5, -227.5, -262.5, -297.5, -332.5 (each + rd(-6, 6)), right wall for even i. Expected moves
(the rules of shared 4.5, nothing extra): i = 0 leaves the hatch band after 3 moves (about -123.5); i = 1 moves off the
odds board (about -134.5); i = 7 moves off world 2's gate line (about -320.5). i = 2 (right wall, -151.5 to -163.5)
stays: it is 16.5+ studs from the HillDoor at z -180, more than W/2 + 4 = 13. So the edges get about one nook every 35 studs a side, all between z -117 and -327.

Each nook is one Model `Nook` with a child Model `Plants` (made first, parented to the Nook before anything is
planted), built level with its parts at (u, y, w) offsets from the ground point (1.2), then
`m.WorldPivot = CFrame.new(at.Position)`, then `plantSway(m, plants, 0.03, 7, rl)`: the planted foot is the sway
pivot, and only `Plants` moves. Every part's box keeps u + half its u-size <= 3.7 (so |x| >= 95.3) and
its centre at u >= -10 (|x| <= 109). The right wall gets `FlowerBank`, the left `FenceCorner` (`NOOK[side]`).

`FlowerBank` (right wall), 9 parts, 3.9 tall, 8.3 long:
| Part | Shape, size | (u, y, w) | Colour | Parent |
|---|---|---|---|---|
| `Shrub` | Ball 4.0 | (-0.5, 1.6, -1.5) | leaf | Plants |
| `Shrub` | Ball 3.0 | (0.6, 1.2, 1.6) | leaf2 | Plants |
| `Shrub` | Ball 2.4 | (-2.6, 2.4, 0.4) | leaf3 | Plants |
| `Blossom` x4 | Ball 0.8 | (1.0, 3.3, -2.2), (-0.2, 3.5, -0.6), (1.6, 2.6, 1.2), (0.4, 2.8, 2.6) | bloom 1, 2, 3, 1 | Plants |
| `BankStone` | Block 2.2 (u) x 0.9 x 1.6 (w) | (2.2, 0.35, 3.6) | rock | Nook |
| `Tuft` | Block 0.4 x 1.4 x 0.9 | (2.4, 0.6, -3.4) | leaf3 | Nook |

`FenceCorner` (left wall), 12 parts, 3.2 tall, 8.0 long: a short split-rail fence along the foot of the cliff with a
flowering shrub behind it and one small brown mushroom in front.
| Part | Shape, size | (u, y, w) | Colour | Parent |
|---|---|---|---|---|
| `FencePost` x2 | Block 0.6 x 3.2 x 0.6 | (1.8, 1.4, -3.6), (1.8, 1.4, 3.6) | woodDk | Nook |
| `FenceRail` x2 | Block 0.3 x 0.35 x 8.0 | (1.8, 1.2, 0), (1.8, 2.4, 0) | wood | Nook |
| `Shrub` | Ball 3.4 | (-0.6, 1.5, -1.2) | leaf | Plants |
| `Shrub` | Ball 2.6 | (-0.4, 1.2, 1.6) | leaf2 | Plants |
| `Blossom` x3 | Ball 0.8 | (0.6, 2.9, -1.8), (0.5, 2.2, 0.6), (0.5, 2.4, 2.2) | bloom 2, 1, 3 | Plants |
| `MushroomStem` | Cyl 1.6 x 0.5, upright | (2.6, 0.8, -2.4) (0 to 1.6) | stone | Nook |
| `MushroomCap` | Cyl 0.3 x 1.8, upright (the brim) | (2.6, 1.6, -2.4) | wood | Nook |
| `MushroomCap` | Ball 1.4 (the dome: its top half shows above the brim) | (2.6, 1.75, -2.4) (on the brim's top face; top at 2.45) | wood | Nook |
The mushroom reaches u 3.5 (the brim), inside 3.7, and stands clear of the rails (the brim's 1.45-1.75 lies between
the rails' 1.03-1.38 and 2.23-2.58; at the upper rail's height the dome is at u >= 2.09, past the rail's 1.95). It reads as a mushroom
(a domed cap over a slim stem), not a stool.

8 nooks: 4 x 9 + 4 x 12 = 84 parts, 8 Sway movers.

### 5.2 Wall tops (`kit.wallTop(at, side, rd, rl)`, placed by the shared `Plaza.wallTops`, shared 4.5)
6 spots: i = 0..5 at z = -93, -139.7, -186.4, -233.1, -279.8, -326.5, left wall for even i, x = side x (103 + rd(-2, 2)),
ground point = the WallGrass top straight under it (ray). The kit finds the spot's number from its z,
`i = math.round((zoneStart(1) - 23 - at.Position.Z) / 46.7)` (no counter, so a skipped or repeated call never shifts
the kinds), and builds `WALLTOP[i + 1]`: TreeA (left, -93), TreeB (right, -139.7), Windmill (left, -186.4), TreeA
(right, -233.1), TreeB (left, -279.8), TreeA (right, -326.5). Each is one Model `WallTop`, built level with
`m.WorldPivot = at` (the hit point: `plaza nooks and wall tops` wants the pivot within 0.3 of the grass), not planted
(the grass is level). Part centres stay at -4.5 <= u <= 1.9, so 99 <= |x| <= 109.5 for any spot x (shared 4.5).
Spot 0 (z -93) is 5.5 studs downhill of the LEVEL sign's left pad (z -101 to -96) and its beam (z -99.7 to -97.3):
there every w offset of TreeA gets + 1.5 (the tree stands 1.5 downhill of its pivot, which stays on the hit point),
so nothing of it reaches past z -95.3.

`TreeA` (a round green tree with flowering shrubs at its foot), 9 parts, 11.6 tall; the whole Model sways:
`lively(m, "Sway", 0.022, 8, { Pivot = at }, rl)`.
| Part | Shape, size | (u, y, w) | Colour |
|---|---|---|---|
| `Trunk` | Cyl 7.0 x 1.1, upright | (-0.3, 3.5, 0) | bark |
| `Crown` | Ball 6.4 | (-0.6, 8.4, 0) | leaf |
| `Crown` | Ball 5.0 | (0.8, 7.2, 1.4) | leaf2 |
| `Crown` | Ball 4.6 | (-1.6, 7.6, -1.5) | leaf3 |
| `Shrub` | Ball 2.4 | (1.2, 0.9, 1.6) | leaf2 |
| `Shrub` | Ball 2.0 | (-1.0, 0.8, -1.8) | leaf3 |
| `Blossom` x3 | Ball 0.7 | (1.9, 1.9, 1.2), (1.6, 1.6, 2.6), (-0.4, 1.7, -2.4) | bloom 1, 2, 3 |

`TreeB` (a blossom tree, pink and white), 7 parts, 10.4 tall; sways: `lively(m, "Sway", 0.022, 9, { Pivot = at }, rl)`.
| Part | Shape, size | (u, y, w) | Colour |
|---|---|---|---|
| `Trunk` | Cyl 6.4 x 1.0, upright | (-0.3, 3.2, 0) | bark |
| `Crown` | Ball 5.6 | (-0.5, 7.6, 0) | bloom 2 (255, 199, 214) |
| `Crown` | Ball 4.4 | (1.0, 6.8, 1.3) | bloom 1 (255, 255, 255) |
| `Crown` | Ball 4.0 | (-1.4, 7.0, -1.4) | bloom 2 |
| `Crown` | Ball 3.0 | (0.6, 5.6, -1.2) | leaf2 |
| `Shrub` | Ball 2.2 | (1.0, 0.8, -1.4) | leaf |
| `Shrub` | Ball 1.8 | (-1.2, 0.7, 1.8) | leaf3 |

`Windmill` (the old `Deco_Windmill` landmark, hand-built and small), 11 parts, 14.0 tall. Its tower stands back from
the lip (u = -1.5); its sails face the path and turn slowly. Sub-Model `Sails` (the hub and the four sails) turns:
`lively(Sails, "Turn", 0, 24, { Pivot = CFrame.lookAt(hub, hub + Vector3.new(-side, 0, 0)) }, rl)` with `hub` = the
SailHub's position: one turn in 24 s about an axis across the canyon (Util.Motion "Turn" rotates about the pivot's Z).
Why `Turn` (shared 4.0 asks for a reason): the windmill has been Grassy Base's landmark since day one, and sails
that stand still read as broken; 24 s a turn (the old one took 8) keeps it calm. The rest of the Model stands still.
Its roof is a stepped red cap (an eave and a top step), not a round one: a red ball on a cream tower read as a
toadstool, the shape this doc removes elsewhere. No band: 11 parts.
| Part | Shape, size | (u, y, w) | Colour | Parent |
|---|---|---|---|---|
| `MillBase` | Block 4.4 x 1.0 x 4.4 | (-1.5, 0.5, 0) | stoneDk | WallTop |
| `MillTower` | Cyl 8.0 x 3.6, upright | (-1.5, 5.0, 0) | stone | WallTop |
| `MillCap` | Cyl 0.5 x 4.2, upright (the eave) | (-1.5, 9.25, 0) (9.0 to 9.5) | PZ.red (217, 71, 60) | WallTop |
| `MillCap` | Cyl 1.0 x 3.0, upright (the top step) | (-1.5, 10.0, 0) (9.5 to 10.5) | PZ.red | WallTop |
| `MillFinial` | Ball 0.6 | (-1.5, 10.7, 0) | brass | WallTop |
| `MillDoor` | Block 0.2 (u) x 2.4 x 1.4 | (0.35, 2.2, 0) | woodDk | WallTop |
| `SailHub` | Cyl 0.8 x 0.9, axis along x (toward the path) | (0.7, 8.0, 0) | woodDk | Sails |
| `Sail` x4 | Block 0.15 (u) x 5.6 (y) x 1.4 (w) above and below; 0.15 x 1.4 x 5.6 left and right | (1.2, 11.2, 0), (1.2, 4.8, 0), (1.2, 8.0, 3.2), (1.2, 8.0, -3.2) | PZ.white (250, 247, 238) | Sails |

6 wall tops: 3 x 9 + 2 x 7 + 11 = 52 parts, 5 Sway movers and 1 Turn.

## 6. Obstacle looks, footing and cover

World 1's colliders (shared 2.1; the layout loop at map.luau 738-771 with Spacing 45): 5 rows at z = -335, -290,
-245, -200, -155, two obstacles each, 10 in all. By slot: row -335 lane 2 (x about -34.8) a single and lane 4
(34.8) Landmark `Deco_Bush`; row -290 lanes 3 (0) and 5 (69.6) singles; row -245 lane 4 Landmark `Deco_Fence` and lane
1 (-69.6) a single; row -200 lane 5 the Giant and lane 2 Landmark `Deco_Bush`; row -155 lanes 1 and 3 singles. The
six singles are Rock, Log or Tree as `rng` draws them (not knowable without Studio), so the kit has a look for each.
No sliders, so no `SweepTrack`.

Each look is a Model built in the collider's own frame (shared 4.8), no part turned about the vertical inside it, at
most 0.4 past the collider's X and Z extent for Rock, Log, Giant and Landmark. `Plaza.looks` names it `Look`, parents
it to the collider and sets the collider's Transparency to 1. Obstacle looks keep their shadows. In the tables, `s` is
the collider's size number and every offset is in the named frame. Each look sets `m.WorldPivot` to its ground point
before anything is planted: Rock and Giant `G`, Log `L * CFrame.new(0, -1.7, 0)`, Tree `foot`, Landmark
`F * CFrame.new(0, -Y / 2, 0)`. (A Landmark whose prop was never imported is a Ball collider from `stone`; the props
exist, mapcheck's voxel-prop check says so, but if one ever does not, the kit gives that Ball the Giant's topiary,
6.4, sized from its own `s`.)

### 6.1 Rock: a field stone with a moss cap (5 parts, still)
Collider: Ball s = 4-9 at `TrackFrame * (0, 0.3s, 0)`. Frame `G = c.CFrame * CFrame.new(0, -0.3 * s, 0)` (the ground
point, lying on the slope), `s = c.Size.X`. Not planted (it sits into the ground like its collider).
| Part | Shape, size | Offset in G | Colour |
|---|---|---|---|
| `Stone` | Ball s | (0, 0.3s, 0) (the collider's own place) | rock (150, 145, 140) |
| `Stone` | Ball 0.55s | (-0.22s, 0.12s, 0.2s) | rockDk (124, 120, 116) |
| `Moss` | Ball 0.5s | (0.04s, 0.66s, -0.04s) (shows as a green cap 0.11s high) | leaf3 |
| `Tuft` | Block 0.35 x 1.2 x 0.25 | (0.42s, 0.3, 0.42s) (outside the stone, whose radius at that height is at most 0.43s) | leaf3 |
| `Tuft` | Block 0.25 x 0.9 x 0.35 | (0.46s, 0.15, 0.36s) | leaf2 |
Footprint s x s (ratio 1.0). Footing (s + 2.5) square, 1 Cover piece.

### 6.2 Log: a fallen trunk with cut ends (6 parts, still)
Collider: Cylinder 36 x 3.4 x 3.4 along its X, lying on the slope at its yaw. Frame `L = c.CFrame`.
| Part | Shape, size | Offset in L | Colour |
|---|---|---|---|
| `Bark` | Cyl 36 x 3.2 | (0, 0, 0) | bark (125, 80, 48) |
| `EndCut` x2 | Cyl 0.3 x 3.0 | (-17.9, 0, 0), (17.9, 0, 0) | cut (222, 186, 132) |
| `Moss` | Block 2.6 x 0.3 x 1.4 | (-6, 1.65, 0) | leaf3 |
| `Knot` | Block 0.6 x 0.5 x 0.6 | (8, 1.75, 0) | bark |
| `Tuft` | Block 0.4 x 1.4 x 0.3 | (-12, -1.3, 1.75) (standing on the ground against its side) | leaf2 |
Every detail within 0.4 of the bark; footprint 36.1 x 3.5 against 36 x 3.4 (1.03). No Footing, no Cover (shared 4.8).

### 6.3 Tree: a stout round-crowned tree (7 parts, sways)
Collider: upright Cylinder (10s, 3s, 3s), s = 0.85-1.3. `s = c.Size.Y / 3`; frame
`foot = CFrame.new(c.Position - Vector3.new(0, 5 * s, 0))` (level).
| Part | Shape, size | Offset in foot | Colour |
|---|---|---|---|
| `Bark` | Cyl 10s x 3s, upright | (0, 5s, 0) | bark |
| `Crown` | Ball 5.2s | (0, 10.6s, 0) | leaf |
| `Crown` | Ball 4.0s | (1.6s, 9.6s, 0.7s) | leaf2 |
| `Crown` | Ball 3.8s | (-1.5s, 9.8s, -0.9s) | leaf3 |
| `Crown` | Ball 3.4s | (0.3s, 9.3s, -1.7s) | leaf2 |
| `Blossom` x2 | Ball 1.0 | (1.77s, 11.85s, 1.15s), (-1.3s, 12.12s, 1.41s) | bloom 1, bloom 3 |
Canopy 7.0s across x 6.1s deep, bottom at 7.6s (shared: 6-8s across, bottom >= 6s); below 6s only the trunk. Then
`plantSway(m, m, 0.02, 6, rl)`: the whole Look sways 0.02 rad over 6 s about its planted foot (a tree is never a
slider). Footing (3s + 2.5) square, 1 Cover piece.

### 6.4 Giant: a round clipped topiary in flower (12 parts, still)
Collider: Ball s = 14-18 at `TrackFrame * (0, 0.3s, 0)`. Frame `G = c.CFrame * CFrame.new(0, -0.3 * s, 0)` (on the
slope). It replaces the red-and-white `Giant_Mushroom`: the same round bulk, in the hub's greens.
| Part | Shape, size | Offset in G | Colour |
|---|---|---|---|
| `Hedge` | Cyl (0.4s + 0.15) x s, its axis along G's up (`* UP`): a drum | (0, 0.2s - 0.075, 0) (from 0.15 under the slope to 0.4s) | leaf |
| `Hedge` | Ball s: the dome | (0, 0.5s, 0) (top at s, over the collider's 0.8s; its box bottom at 0, above the drum's) | leaf |
| `Hedge` | Ball 0.4s | (0.22s, 0.72s, 0.1s) | leaf2 |
| `Hedge` | Ball 0.36s | (-0.2s, 0.7s, -0.16s) | leaf3 |
| `Blossom` x8 | Ball 1.1 | (0, 0.5s, 0) + 0.5s x (cos e cos a, sin e, cos e sin a) for (a, e) = (0, 35), (45, 55), (90, 30), (135, 50), (180, 35), (225, 55), (270, 30), (315, 50) degrees (centres on the dome's surface) | bloom 1, 2, 3 in turn |
Then `plant(m)`: the drum is the lowest part and its bottom already lies 0.15 under the slope, parallel to it, so
planting moves the look by about 0.003 (no gap, no sideways shift). Coverage at every height, in G: below 0.4s the
drum (radius 0.5s) holds the collider (radius at most 0.5s); above 0.4s the dome's radius, sqrt(0.25s^2 - (h - 0.5s)^2),
is at least the collider's, sqrt(0.25s^2 - (h - 0.3s)^2) (equal at h = 0.4s, larger above), so the collider never
shows. Footprint s x s (1.0). Static: a clipped hedge does not sway. Footing (s + 2.5) square, 1 Cover piece.

### 6.5 Landmark: a clipped hedge (`Deco_Bush`) or a rail fence (`Deco_Fence`) (10 or 11 parts, still)
Collider: an upright block, 0.92 x the planted prop's box, turned by its yaw: for `Deco_Bush` (prop 4.68 x 2.6 x 3.12,
scaled to a widest side of 14-20) X 12.9-18.4, Y 7.8-11.1, Z 8.6-12.3; for `Deco_Fence` (prop 7.6 x 2.0 x 0.4)
X 12.9-18.4, Y 3.7-5.3, Z 0.68-0.97. Frame `F = c.CFrame` (the box centre, upright, yawed); X, Y, Z = `c.Size`;
`m.WorldPivot = F * CFrame.new(0, -Y / 2, 0)`. Then `plant(m)` (it moves the look by a few hundredths: the box was
planted the same way). The kit picks by `c:GetAttribute("Look")`.

`Deco_Bush` (2 in world 1): a clipped box hedge with flowers on its faces.
| Part | Shape, size | Offset in F | Colour |
|---|---|---|---|
| `Hedge` | Block X x 0.9Y x Z | (0, -0.05Y, 0) | leaf |
| `HedgeTop` | Block (X - 0.8) x 0.12Y x (Z - 0.8) | (0, 0.46Y, 0) | leaf2 |
| `Blossom` x8 | Ball 1.2 | (-0.3X, 0.15Y, Z/2 - 0.25), (0.05X, 0.3Y, Z/2 - 0.25), (0.35X, 0.1Y, Z/2 - 0.25), (-0.25X, 0.25Y, -Z/2 + 0.25), (0.15X, 0.05Y, -Z/2 + 0.25), (0.38X, 0.3Y, -Z/2 + 0.25), (-0.1X, 0.52Y, 0.2Z), (0.22X, 0.52Y, -0.25Z) | bloom 1, 2, 3 in turn |
Footprint X x (Z + 0.7): 1.06-1.08.

`Deco_Fence` (1 in world 1): a timber rail fence with a climbing rose. The collider is under 1 stud deep, so every
piece stays inside the collider's depth Z, or a 0.8-deep slab where Z is less (the 0.8 balls; footprint X x max(Z, 0.8):
at most 1.18).
| Part | Shape, size | Offset in F | Colour |
|---|---|---|---|
| `FencePost` x3 | Block Z x Y x Z | (-X/2 + Z/2, 0, 0), (0, 0, 0), (X/2 - Z/2, 0, 0) | woodDk |
| `FenceRail` x2 | Block (X - 0.2) x 0.42 x 0.6Z | (0, -0.12Y, 0), (0, 0.18Y, 0) | wood |
| `FenceTop` | Block X x 0.3 x Z | (0, Y/2 - 0.15, 0) | wood |
| `RoseLeaf` x2 | Ball 0.8 | (-0.22X, 0.05Y, 0), (0.28X, 0.25Y, 0) | leaf2 |
| `Blossom` x3 | Ball 0.7 | (-0.18X, 0.22Y, 0), (0.24X, 0.05Y, 0), (0.32X, 0.38Y, 0) | bloom 2, 1, 2 |

### 6.6 Footing and cover (`Plaza.footing`, shared 4.8; `kit.cover`, `kit.coverCount = 1`)
- `Footing`: one flat slab per standing obstacle, (w + 2.5) x 0.3 x (d + 2.5), colour patch (136, 139, 67), 0.05 up
  the slope, turned with the obstacle (shared 4.8). Logs get none.
- `Cover`: one flowering tuft per standing obstacle (Rock, Tree, Giant, Landmark; not a Log), 2 parts, at most 1.7
  tall, placed by shared 4.8's angle rule (clear of the hatch band, the gate band at z -350 and the egg rings):

```lua
cover = function(at, ro)
	local h = ro:NextNumber(1.1, 1.7)
	local base = CFrame.new(at.Position) * A(0, ro:NextNumber(0, 2 * math.pi), 0)
	deco({ Name = "Cover", Size = Vector3.new(0.45, h, 1.1), CFrame = base * CFrame.new(0, h / 2 - 0.35, 0), Color = pal.leaf3,
		CastShadow = false, Parent = obstacles })
	deco({ Name = "Cover", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.6, CFrame = base * CFrame.new(0.1, h - 0.3, 0),
		Color = pal.bloom[ro:NextInteger(1, 3)], CastShadow = false, Parent = obstacles })
end,
```
  `at` is a CFrame: `Plaza.footing` passes `at = Util.TrackFrame(px, pz)`, the cover spot on the slope (section 2).
  A blade of grass with one flower on it (top at h, under 2.2; inside a 1.2-stud circle). World 1 then has 7-10 Cover
  pieces in all (was 5-12 at every obstacle, 6 along every log, plus 2-4 pebbles per rock). No pebbles.

## 7. The canyon walls: feature, strata, wall grass, the cascade, the two builds

What stays exactly as built (gameplay or frozen, shared 4.9): every `Cliff` chunk and its colour, every `WallGrass`
slab and `WallGrassEdge` tongue, and the `Strata` bands (3 heights: 12, 27 and 46 over the ground, in world 1's
`Wall.Bands` colours (185, 140, 95), (120, 85, 55), (205, 170, 120)). The strip removes the rest of area 1's wall
design (vines, ledges, both old cascades, the 8 old builds); `Plaza.walls(1, kit, rw, rl)` then builds, in this
order, the two builds (7.4, 7.5), the cascade (7.3) and the features (7.1).

### 7.1 The feature: ivy with blossoms (`Plaza.ivy`, at most 9 parts)
One strand every 48 studs (x rw(0.85, 1.15)) per wall, from 20 studs into the zone's stretch to 20 short of its end,
skipped within 14 studs (z) of the cascade's sheet and within W/2 + 6 of a build (shared 4.9): 6 spots a wall before
skips, about 9-10 in the area (was about 35 vine strands of up to 10 parts, and 17 floating ledges).

```lua
-- world 1's climbing plant (also the base's, design/world1.md section 8): a stem hanging 16 studs from the wall's lip,
-- three leaf clumps and two blossoms, on the rock (on.stick hugs the cliff; it makes nothing where a ray finds no rock)
Plaza.ivy = function(on, d, g, top, rw, rl, p)
	local y = top - 2
	for i = 1, 4 do
		on.stick({ Name = "Ivy", Size = Vector3.new(0.6, 4.2, 0.4), Color = p.leaf3 }, d, y - 2, 0.2)
		if i <= 3 then
			on.stick({ Name = "IvyLeaf", Shape = Enum.PartType.Ball, Size = Vector3.one * (2.2 - 0.2 * i), Color = i % 2 == 1 and p.leaf or p.leaf2 },
				d + (i % 2 == 1 and 0.9 or -0.9), y - 3, 0.6)
		end
		if i % 2 == 0 then
			on.stick({ Name = "IvyBloom", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.8, Color = p.bloom[i == 2 and 1 or 2] },
				d + (i == 2 and -0.8 or 0.8), y - 1.5, 0.8)
		end
		y -= 4
		d += rw:NextNumber(-0.5, 0.5)
	end
end
```
The strand runs from top - 2 down to top - 18, 52-68 studs over the slope: far above the roll zone, on the rock face
(|x| about 93-101, so mapcheck's `wall design hugs the cliffs`, |x| >= 89, holds). 4 `rw` draws per strand. Nothing
on it moves.

### 7.2 Strata, ledges, wall grass
- Strata: kept as built (about 88 bands in area 1; mapcheck `wall strata` wants >= 20).
- Ledges (`WallLedge`, `WallLedgeTop`, `WallLedgeTuft`): removed (the strip), none built.
- Wall grass and its edges: unchanged; the wall tops (5.2) stand on it.

### 7.3 The cascade: one waterfall, right wall, z -245 (30 parts)
`kit.cascade = { side = 1, z = -245, style = "Water", water = pal.water, rim = pal.rim }`: the old `cascade()` on
`Plaza.wallSeg(4)` at `on.d(-245)` = 175, on the walls stream (shared 4.9), then the rims are lowered flat.
- `CascadeSheet` 8-11 wide (rw), Glass, transparency 0.25, (128, 186, 222); `CascadeSpout` on the lip; 6 `FallStreak`
  (240, 250, 255) moved by Falls.client; `CascadePool` of radius r = width / 2 + 3 (7-8.5) in
  (128, 186, 222):Lerp((30, 90, 200), 0.4) = (89, 148, 213); 14 `PoolRim` stones in rim (150, 145, 140), lowered to
  0.36-0.6 tall (shared 4.9); 2 `PoolRipple`; 5 foam `PoolSplash` balls (245, 252, 255) at the wall's foot; the `Flow`
  and `Mist` emitters; the `Waterfall` loop sound (volume 0.7, reach 140). 0 Neon, 3 Glass. The pool lands at about
  x 83-88, z -245 (shared 4.9).
- Why there: it is on the `wall` camera's stretch (the right wall from z -200 to -300), in the zone's middle half and
  clear of colliders by construction: the nearest are row -290's lane-5 single (a log there reaches z -279 at most:
  34 studs off), row -200's Giant at lane 5 (its box reaches z -209: 36 off) and row -245's fence at lane 4 (x 48 at
  most: 37 off). No sliders in world 1. It is 65 studs from the HillDoor at z -180 (same wall; shared 4.9 wants 30+).
- The one thing only Studio knows is the eggs (erng). Before building, print world 1's eggs (command bar:
  `for _, e in ipairs(game.CollectionService:GetTagged("EggPedestal")) do if e:GetAttribute("World") == 1 then print(e.Position) end end`)
  and use the first of these with no egg within 21 studs (XZ) of (side x 85.5, z), shared 4.9's picking rule:
  1. right wall, z -245 (as above);
  2. left wall, z -200 (colliders: row -200's Bush landmark at lane 2 reaches x -50 at most, 35 off; the lane-1
     singles of rows -245 and -155 reach z -234 and -166 at most, 34 off; 90 studs from the Balcony, same wall).
  Write the chosen `side` and `z` into `kit.cascade`, and say which in the report. If spots 1 and 2 are both taken,
  stop and report; do not move a build to make room. (There is no third spot: left wall z -270 is only 20 studs from
  the Balcony at -290, under shared 4.9's 30, and Plaza's `avoid` would silently slide the Balcony to -296 or -302.)

### 7.4 Ground build: `HillDoor` (right wall, z -180, 29 parts)
`{ side = 1, z = -180, style = "HillDoor", W = 18, H = 16, up = 0, out = 2.6 }`: a round timber door in a grassy
bank under a turf brow, a stone step, two round windows with warm cream panes, two flower boxes, a stone chimney with
a little smoke and one small lamp. It is the old HobbitDoor, calmed: no Neon windows, the hub's colours, renamed for
what it shows. `Plaza.wallBuild` makes the `BuildRock` slab 20 x 20 x 8 (foot -3, in the hit rock's colour) and calls
`draw(b)`; full size, in shared 4.9's frame (x along the wall, y up from the foot, z out of the rock):
| Part | Shape, size (x, y, z) | At (x, y, z) | Turn | Colour |
|---|---|---|---|---|
| `DoorStep` | Block 8 x 2.2 x 2.6 | (0, -0.2, 1.3) (from 1.3 under the foot, so its downhill end never floats) | | stone |
| `DoorStep` | Block 6 x 0.5 x 1.4 | (0, 1.15, 0.7) | | stoneDk |
| `DoorRing` | Cyl 0.6 x 8.2 | (0, 5.6, 0.3) | OUT | stoneDk |
| `Door` | Cyl 0.5 x 6.8 | (0, 5.6, 0.75) | OUT | cloth (134, 178, 116) |
| `DoorPlank` x2 | Block 0.2 x 5.6 x 0.15 | (-1.4, 5.6, 1.05), (1.4, 5.6, 1.05) | | leaf3 |
| `DoorKnob` | Ball 0.6 | (2.2, 5.4, 1.15) | | brass |
| `WindowFrame` x2 | Cyl 0.5 x 3.0 | (-5.6, 8.4, 0.25), (5.6, 8.4, 0.25) | OUT | woodDk |
| `WindowPane` x2 | Cyl 0.3 x 2.2 (SmoothPlastic, not Neon) | (-5.6, 8.4, 0.5), (5.6, 8.4, 0.5) | OUT | glow (255, 239, 196) |
| `FlowerBox` x2 | Block 3.0 x 0.8 x 1.2 | (-5.6, 6.3, 0.6), (5.6, 6.3, 0.6) | | woodDk |
| `Blossom` x6 | Ball 0.8 | (x - 0.95, 6.95, 0.7), (x, 6.95, 0.7), (x + 0.95, 6.95, 0.7) for x = -5.6 and 5.6 | | bloom 1, 2, 3 |
| `Turf` | Block 16 x 1.0 x 2.4 | (0, 12.0, 1.0) | | leaf |
| `TurfTuft` x3 | Ball 1.6 | (-6.5, 12.6, 1.6), (0.5, 12.7, 1.8), (6.0, 12.5, 1.5) | | leaf2 |
| `Chimney` | Block 1.6 x 3.4 x 1.6 | (4.2, 14.2, 0.5) | | stone |
| `ChimneyCap` | Block 2.0 x 0.4 x 2.0 | (4.2, 16.1, 0.5) | | stoneDk |
| `LampArm` | Block 0.3 x 0.3 x 1.2 | (-3.4, 8.3, 0.75) | | metal |
| `DoorLamp` | Block 0.7 x 1.0 x 0.7, Neon | (-3.4, 7.6, 1.2) | | glow; `glow(lamp, 5, 0.3, rl)` |
| `LampHat` | Block 0.9 x 0.25 x 0.9 | (-3.4, 8.2, 1.2) | | metal |
Count: slab 1 + 28 pieces = 29. Smoke: one `ParticleEmitter` named `Smoke` on `ChimneyCap` (Texture
`rbxasset://textures/particles/smoke_main.dds`, Rate 1, Lifetime 3-5, Speed 1.5-2.5, SpreadAngle 12, EmissionDirection
Top, Size 1 to 3, Transparency 0.4 to 1, Color (215, 215, 215)): the area's one extra emitter (shared 6: at most 4).
Its pieces reach 2.6 off the rock (`out`), so with the reach line 95.3 every face stays at |x| >= 95.3. It sits in
the downhill half (z -70 to -210), 65 studs from the cascade (z -245, same wall), and `avoid` keeps it out of
z > -124 (k = 1: -115 - W/2). Why z -180, not -150: at -150 it pushed nook i = 2 to about -169.5 and made z -70..-170
the most crowded stretch (8 counted pieces in 100 studs, over shared 8.4's 7). At -180 every 100-stud window holds at
most 7: z -70..-170 has the finish, TreeA -93, the odds board -116, nooks i = 0 (about -123.5), 1 (about -134.5) and
2 (about -157.5) and TreeB -139.7 = 7; z -170..-270 has 7; z -250..-350 has 6. Nearby colliders: row -200's Giant at
lane 5 (x 69.6, reaching x 78.6 at most) and row -155's lanes 1 and 3; the build stays at |x| >= 95.3.

### 7.5 Face build: `Balcony` (left wall, z -290, up 42, 24 parts)
`{ side = -1, z = -290, style = "Balcony", W = 20, H = 10, up = 42, out = 6.5 }`: a timber balcony on two knee
braces with a small white cottage under a red-tile roof, a window, a railing with one small lamp and a flower box.
No rope ladder (it reached the ground, inside the roll zone). Why `up = 42`, not shared 4.1's sample 30: the
`BuildRock` slab reaches 7 below the foot (foot = -7) and the ground rises 2.4 studs across the slab's half-width, so
at up = 30 its lower uphill corner would sit 21 over the slope, inside the 30-stud roll zone wherever the rock juts
past x -95; at up = 42 the slab's lowest corner is 42 - 7 - 2.4 = 32.6 over the ground (31.9 square to the slope)
and the struts start 36.5 up. Nothing of it is below 30 (checked: `world 1 face build high`, section 12).
Slab 22 x 18 x 8 (foot -7 to H + 1 = 11). Pieces (frame as 7.4, y from the foot at 42 over the ground):
| Part | Shape, size (x, y, z) | At (x, y, z) or span | Colour |
|---|---|---|---|
| `Deck` | Block 16 x 0.8 x 6.4 | (0, 0, 3.2) | wood |
| `Strut` x2 | `b.span({ Name = "Strut", Size = V(0.8, 0.8, 0), Color = pal.woodDk }, V(x, -5.5, 0), V(x, -0.4, 5.6))` for x = -5.5, 5.5 | | woodDk |
| `RailPost` x4 | Block 0.45 x 2.4 x 0.45 | (x, 1.6, 6.15) for x = -7.6, -2.6, 2.6, 7.6 | woodDk |
| `Rail` | Block 16 x 0.35 x 0.35 | (0, 2.7, 6.15) | wood |
| `Rail` x2 | Block 0.35 x 0.35 x 6.0 | (-7.6, 2.7, 3.1), (7.6, 2.7, 3.1) | wood |
| `Cottage` | Block 9 x 5.4 x 3.8 | (-1.5, 3.1, 1.9) | PZ.white (250, 247, 238) |
| `Roof` | `b.span({ Name = "Roof", Size = V(10.6, 0.6, 0), Color = PZ.red }, V(-1.5, 8.0, -0.4), V(-1.5, 6.0, 4.8))` | | PZ.red (217, 71, 60) |
| `CottageDoor` | Block 1.7 x 3.2 x 0.25 | (-4.6, 2.0, 3.9) | woodDk |
| `WindowFrame` | Block 2.6 x 2.0 x 0.15 | (0.6, 3.6, 3.85) | woodDk |
| `WindowPane` | Block 2.2 x 1.6 x 0.2 (SmoothPlastic) | (0.6, 3.6, 3.9) | glow (255, 239, 196) |
| `RailLamp` | Block 0.6 x 0.8 x 0.6, Neon | (7.6, 3.3, 6.15) | glow; `glow(lamp, 5, 0.3, rl)` |
| `LampHat` | Block 0.7 x 0.25 x 0.7 | (7.6, 3.82, 6.15) | metal |
| `FlowerBox` | Block 4.2 x 0.8 x 1.0 | (4.6, 0.8, 5.4) | woodDk |
| `Shrub` x2 | Ball 1.3 | (3.8, 1.6, 5.4), (5.4, 1.6, 5.4) | leaf, leaf2 |
| `Blossom` x3 | Ball 0.7 | (3.4, 2.2, 5.6), (4.6, 2.3, 5.2), (5.8, 2.1, 5.6) | bloom 1, 2, 3 |
Count: slab 1 + 23 pieces = 24. Its outermost face is the lamp hat's at z 6.5 (`out` 6.5); with the reach line
hw - 12 = 83 every piece stays at |x| >= 83, all of it 35+ over the ground (mapcheck's `wall design hugs the cliffs` allows
83 for build pieces over 14 up). Uphill half, opposite wall from the HillDoor; the TreeB on the wall top above it
(z -279.8) stands on the grass 18+ studs higher.

## 8. Area 0, the base's walls

The world 1 task's second step (shared 4.10, 9.2). Today the base's walls wear world 1's design: about 30 vine strands
of up to 10 parts and about 15 floating grass ledges (hub shots `hub-2-canyon-mouth.png`). Plaza: the strata stay,
the strip takes the vines and ledges, and the same ivy as world 1 grows on the base's three walls (segments 8, 1 and
2: the west side, the back and the east side; the z = -70 steps 3 and 7 are too short for the 20-stud margins). Its
block comes right after world 1's (shared 3.4), so `Plaza.ivy` exists:

```lua
do -- area 0, the base's walls (design/world1.md section 8)
	local kit0 = { pal = Plaza.palette[0],
		feature = function(on, d, g, top, rw, rl) return Plaza.ivy(on, d, g, top, rw, rl, Plaza.palette[0]) end }
	Plaza.build[0] = function(k)
		local rd, rl, ro, rw = Plaza.rng(k, 1), Plaza.rng(k, 2), Plaza.rng(k, 3), Plaza.rng(k, 4)
		Plaza.walls(0, kit0, rw, rl) -- features only: kit0 has no cascade and no builds
	end
end
```
Spots: 2 on segment 8 (124 long), 6 on segment 1 (298 long), 2 on segment 2 (124 long): about 10 strands of 9 parts,
about 90 parts (cap 130), each from 68 down to 52 on the 70-tall walls, in palette 0's greens (the hub's `PZ.leaf`,
`leaf2`, `leaf3`) with white and pink blossoms. No sway, no glow, no sound. The base's cliffs, grass, edges and the
hub's own sky clouds and petals (`Stadium/Hub`) stay. Because world 1's palette is the hub's and both areas grow the
same ivy over the same strata, the seam at z -70 shows one continuous wall.

## 9. Sky and life: particles, clouds, fallers, every motion and glow, the sounds

### 9.1 Particles, clouds, fallers (`Plaza.sky(sf, 1, kit, rd)`, shared 4.6-4.7)
- `Particles`: the old Pollen box, 184 x 1 x 266.35 (zoneLen - 20) at `Util.TrackFrame(0, -210) * CFrame.new(0, 6, 0)`,
  Transparency 1, one ParticleEmitter with `PARTICLES.Pollen` (colours (150, 210, 255) to (255, 170, 220), size 0.35,
  life 6-10 s, rising) at `Rate = 4` (was 6). Detail.client still cuts it to 0.35x on low detail.
- 2 `SkyCloud` (was 3): `skyCloud(sf, Vector3.new(rd(-70, 70), Util.TrackY(z) + rd(100, 125), z), rd)` at
  z = -140 + rd(-15, 15) and -280 + rd(-15, 15); 4-6 white puffs (Ball 9-16) each; Drift 15-30 studs over 120 s.
- 24 `Faller` petals (were 50): `fallers(sf, pal.fall, 24, -90, 90, -345, -75, rd)`: 0.9 x 0.12 x 0.7 flakes in
  (255, 170, 205), (255, 250, 245), (255, 225, 110), each dropping 16-28 studs over 8-13 s (Fall), the only Plaza parts
  that pass through the walk zone (shared 4.0 (c)).

### 9.2 Every motion in area 1 (Life tags, all on the life stream `rl` except the sky's, which shared 4.7 puts on `rd`)
| What | Tag, Motion | Amp, Period | Pivot | Count |
|---|---|---|---|---|
| `SignHang` (the LEVEL board) | Lively, Swing | rad(1), 6 s | (0, top + 0.8, -98.5) | 1 |
| `Plants` in each `Nook` | Lively, Sway | 0.03, 7 s | the planted nook foot | 8 |
| `WallTop` TreeA / TreeB | Lively, Sway | 0.022, 8 s / 0.022, 9 s | the grass point | 5 |
| `Sails` of the windmill | Lively, Turn | 0, 24 s | the sail hub, Z across the canyon | 1 |
| Tree `Look` (only where `rng` made trees) | Lively, Sway | 0.02, 6 s | the planted foot | 0-6 |
| `SkyCloud` | Lively, Drift | 15-30, 120 s (Reach 1500) | its centre | 2 |
| `Faller` | Lively, Fall | its height + 1, 8-13 s | | 24 |
| Eggs (unchanged, not a world task) | Lively, Hover | 0.5, 2.8 s | | 6 |
| `FallStreak` x6, `PoolRipple` x2 (the cascade's own) | moved by Falls.client | as built by `cascade()` | | 8 |
Lively in the area's roots: 41-47 (cap 60). mapcheck `lively area`: Sway 13-19 (>= 8), Hover 6, Swing exactly 1 (world
2's `GateBanner` pivots at z -348.15 lie in area 1 but the tally skips them by name, shared 7.2). Still on purpose:
rocks, logs, the topiary, the hedges, the fence, the builds, the ivy.

### 9.3 Every glow and light
| Part | Size, material | Glow |
|---|---|---|
| `LampGlass` (odds board) | 0.7 x 0.9 x 0.7, Neon, glow (255, 239, 196) | `glow(p, 5, 0.3, rl)` |
| `FinishLamp` x2 | Cyl 0.15 x 0.9 (flat), Neon, glow | `glow(p, 5, 0.3, rl)` |
| `DoorLamp` (HillDoor) | 0.7 x 1.0 x 0.7, Neon, glow | `glow(p, 5, 0.3, rl)` |
| `RailLamp` (Balcony) | 0.6 x 0.8 x 0.6, Neon, glow | `glow(p, 5, 0.3, rl)` |
5 Neon parts (cap 24), each at most 1.0 on its longest side (cap 2.5), 5 glows (2-12). No PointLight. The HillDoor's
and the cottage's windows are cream SmoothPlastic panes (look lit, give no light). ParticleEmitters: the pollen box,
the cascade's `Flow` and `Mist`, the HillDoor's `Smoke` = 4 (cap 4).

### 9.4 Sounds kept
- The cascade's `Waterfall` loop on its pool (Config.Sounds.Waterfall, volume 0.7, reach 140, tagged `WorldSound`,
  built at volume 0 as today). It is area 1's only map sound (was two waterfalls).
- World 1's music (`Config.Themes[1].Music`, played by Music.client) is untouched; Grassy Base has no ambience.

## 10. What is removed (by name)

From `Map/Stadium/World1` (the strip, shared 2.4): the old LEVEL sign (`SignBeam`, Model `SignBoard` with `Banner`,
4 `SignTrim`, 2 `SignHanger`), 28 `SignDecor` vine bits; the old `OddsSign`; the old `Particles` box (rate 6); about
27 path-edge decorations (`Deco_Flowers`, `Deco_Bush`, `Deco_Mushroom`, `Deco_Fence`) standing at x +-86..89, inside
the roll zone; about 22 wall-top decorations (`Deco_Bush`, `Deco_Flowers`, `Deco_Fence`); the big `Deco_Windmill`
(27 x 37 studs, red and white); 3 `SkyCloud`; 50 `Faller`.

From `Map/Track/Obstacles` in zone 1: every Blender look (`Rock` and its food variants `Rock_Meatball` and
`Rock_CoffeeCup`, `Log` and `Log_Baguette`, `Tree_Grassy`, `Giant_Mushroom`, the `Deco_Bush` and `Deco_Fence`
landmark props, which stay only as sizing templates in `ReplicatedStorage`), every pebble (small `Rock` props, 2-4 per
rock), the old `Footing` (2 slabs per obstacle) and old `Cover` tufts (5-12 per obstacle, 6 per log), any fallback
`TreeCanopy`.

From `Map/WallDesign` in area 1: every `WallVine`, `WallVineLeaf`, `WallVineFlower` (about 35 strands), every
`WallLedge`, `WallLedgeTop`, `WallLedgeTuft` (about 17 ledges), both old `Cascade` models (one each wall; the new one
is built by `Plaza.walls`), all 8 old `WallBuild` models (4 `HobbitDoor`, 4 `Balcony`, each on its `BuildRock` slabs,
with their Neon windows and 4 chimney smokes). In area 0: about 30 vine strands and about 15 ledges.

Changed, not removed: `Map/Track/FinishLine` turns from white Neon to stone (shared 4.5). Never touched: the path,
gates, colliders, eggs, cliffs, wall grass and edges, strata, ground, hub, plots (shared 2.1, 2.4).

## 11. The BasePart budget

Counted from the part lists above (shared section 6's groups).

| Group | Pieces | Parts |
|---|---|---|
| dressing | LEVEL sign 11, odds board 7, finish 6, 4 FlowerBank nooks 36, 4 FenceCorner nooks 48, 3 TreeA 27, 2 TreeB 14, windmill 11, particle box 1, 2 sky clouds 8-12, 24 fallers | 193-197 (cap 260) |
| obstacles | Giant 12 + Footing 1 + Cover 2 = 15; 2 Bush landmarks 2 x (10 + 1 + 2) = 26; Fence landmark 11 + 1 + 2 = 14; 6 singles: Rock 8, Log 6, Tree 10 each | 91 (six logs) to 115 (six trees), about 103 for 2 of each (cap 136-166 by the same kinds) |
| walls | about 10 ivy strands x 9 (at most 12 x 9 = 108), cascade 30, HillDoor 29, Balcony 24 | about 173, at most 191 (cap 240) |
| new parts in all | | about 470, at most 503 |
| kept (not capped) | Strata about 88, WallGrassEdge 112 (28 columns, incl. the base front's) | about 200 |
| area 0 walls | about 10 ivy strands x 9 | about 90 (cap 130) |

Today world 1 has about 1,100-1,700 look parts (the survey's estimate: 50 voxel props, 35 vine strands of 10, 17
ledges, two cascades of 30, eight builds of about 26 at scale 1.5, 5-12 cover pieces at each obstacle, pebbles, 50
fallers): the Plaza world 1 is about a third of that. Per obstacle collider: at most 15 parts (Giant), against the
caps of shared 6 (Rock or Tree 15, Giant or Landmark 19, Log 10). Phone limits (shared 6): Neon 5 of 24, Glass 3 of 40,
PointLights 0 of 2, ParticleEmitters 4 of 4, Lively 41-47 of 60, no MeshPart, Texture or Decal, one Sound (in the
Cascade).

## 12. The new mapcheck lines

In the Plaza block of `build/mapcheck.luau` (shared 7.3), the world 1 task sets:

```lua
PLAZA_BUILDS[1] = { "HillDoor", "Balcony" }
PLAZA_FALLS[1] = "Water"
```

and adds `WORLD[1]` inside the same `do` block, after the helpers (it uses `check`, `CS`, `map`, `Util`, `glowing`,
`obstacleFolder` from the file's top level and `areaOf` from the block). All shared Plaza checks (shared 7.3) run for
areas 1 and 0 as written there. World 1's own:

| Check name | Asserts (fails with the offender's full name) |
|---|---|
| `world 1 windmill` | exactly one Model `Sails` under `Stadium/World1`, tagged `Lively`, Motion `Turn`, Period >= 20, a CFrame `Pivot` whose Z axis runs across the canyon (abs(ZVector.X) > 0.99) |
| `world 1 sign words` | `LevelBoard` carries TextLabels `LEVEL 1`, `GRASSY BASE` and `WALK UP  ·  ROLL DOWN` |
| `world 1 face build high` | every part of the `WallBuild` with Style `Balcony` has every corner at least 30 over the slope, measured square to it ((c.Y - TrackY(c.Z)) x cos(TrackAngle)) |
| `world 1 landmark looks` | each Landmark collider in area 1 that is not a Ball (a Ball is section 6's fallback topiary, which keeps its `Look` attribute): Look `Deco_Bush` -> its `Look` has one part `Hedge` and no `FencePost`; `Deco_Fence` -> 3 `FencePost` and no `Hedge` |
| `world 1 cover` | every `Cover` part in area 1 is at most 2.2 tall and coloured leaf3 or a bloom colour; Cover parts <= 2 x the standing colliders (coverCount 1) |
| `world 1 glows` | `glowing[1] == 5` (the odds lamp, 2 finish lamps, the door lamp, the rail lamp) |
| `world 1 nooks` | 6-8 `Nook` Models in `Stadium/World1`, at least 3 each side (`FlowerBank` right, `FenceCorner` left, by the x of their pivot) |
| `world 1 one sound` | exactly one Sound in area 1's roots, named `Waterfall`, under the `Cascade` |
| `world 1 finish` | `Map/Track/FinishLine` coloured stone (221, 209, 187), not Neon (STUDS makes it studded Plastic) |

```lua
WORLD[1] = function(k, roots)
	local C3 = Color3.fromRGB
	local sf = map.Stadium:FindFirstChild("World1")
	local function parts(list, fn) -- every BasePart in or under a list of roots
		for _, r in ipairs(list) do
			if r:IsA("BasePart") then fn(r) end
			for _, d in ipairs(r:GetDescendants()) do if d:IsA("BasePart") then fn(d) end end
		end
	end
	local sails = {}
	for _, d in ipairs(sf:GetDescendants()) do if d:IsA("Model") and d.Name == "Sails" then table.insert(sails, d) end end
	local s = sails[1]
	local pivot = s and s:GetAttribute("Pivot")
	check("world 1 windmill", #sails == 1 and CS:HasTag(s, "Lively") and s:GetAttribute("Motion") == "Turn"
		and (s:GetAttribute("Period") or 0) >= 20 and typeof(pivot) == "CFrame" and math.abs(pivot.ZVector.X) > 0.99, ("%d Sails"):format(#sails))
	local words, board = {}, sf:FindFirstChild("LevelBoard", true)
	for _, d in ipairs(board and board:GetDescendants() or {}) do if d:IsA("TextLabel") then words[d.Text] = true end end
	check("world 1 sign words", words["LEVEL 1"] and words["GRASSY BASE"] and words["WALK UP  ·  ROLL DOWN"], "LevelBoard")
	for _, b in ipairs(roots.walls) do
		if b.Name == "WallBuild" and b:GetAttribute("Style") == "Balcony" then
			parts({ b }, function(p)
				local low = math.huge
				for i = 0, 7 do
					local c = p.CFrame * (p.Size / 2 * Vector3.new(i % 2 * 2 - 1, i // 2 % 2 * 2 - 1, i // 4 * 2 - 1))
					low = math.min(low, (c.Y - Util.TrackY(c.Z)) * math.cos(Util.TrackAngle))
				end
				check("world 1 face build high", low >= 30, p:GetFullName() .. (" %.1f over the slope"):format(low))
			end)
		end
	end
	local standing, nCover = 0, 0
	for _, o in ipairs(CS:GetTagged("Obstacle")) do
		if areaOf(o) == 1 then
			local kind = o:GetAttribute("Kind")
			if kind ~= "Log" and not o:GetAttribute("Moving") then standing += 1 end
			if kind == "Landmark" and not (o:IsA("Part") and o.Shape == Enum.PartType.Ball) then -- skip 6's fallback topiary
				local n, look = { Hedge = 0, FencePost = 0 }, o:FindFirstChild("Look")
				for _, p in ipairs(look and look:GetDescendants() or {}) do if n[p.Name] then n[p.Name] += 1 end end
				local want = o:GetAttribute("Look") == "Deco_Bush" and n.Hedge == 1 and n.FencePost == 0
					or o:GetAttribute("Look") == "Deco_Fence" and n.FencePost == 3 and n.Hedge == 0
				check("world 1 landmark looks", want, o:GetFullName() .. " " .. tostring(o:GetAttribute("Look")))
			end
		end
	end
	local OK = { [C3(74, 146, 70):ToHex()] = true, [C3(255, 255, 255):ToHex()] = true, [C3(255, 199, 214):ToHex()] = true, [C3(255, 224, 138):ToHex()] = true }
	for _, p in ipairs(obstacleFolder:GetChildren()) do
		if p.Name == "Cover" and Util.WorldAt(p.Position) == 1 then
			nCover += 1
			check("world 1 cover", p.Size.Y <= 2.2 and OK[p.Color:ToHex()], p:GetFullName())
		end
	end
	check("world 1 cover", nCover <= 2 * standing, ("%d cover parts at %d standing obstacles"):format(nCover, standing))
	check("world 1 glows", (glowing[1] or 0) == 5, ("%d glows"):format(glowing[1] or 0))
	local nooks, left, right = 0, 0, 0
	for _, m in ipairs(sf:GetChildren()) do
		if m:IsA("Model") and m.Name == "Nook" then
			nooks += 1
			if m:GetPivot().X < 0 then left += 1 else right += 1 end
		end
	end
	check("world 1 nooks", nooks >= 6 and nooks <= 8 and left >= 3 and right >= 3, ("%d nooks, %d left, %d right"):format(nooks, left, right))
	local sounds = {}
	for _, list in ipairs({ roots.dressing, roots.obstacles, roots.walls }) do
		for _, r in ipairs(list) do
			for _, d in ipairs(r:GetDescendants()) do if d:IsA("Sound") then table.insert(sounds, d) end end
		end
	end
	check("world 1 one sound", #sounds == 1 and sounds[1].Name == "Waterfall" and sounds[1]:FindFirstAncestor("Cascade") ~= nil, ("%d sounds"):format(#sounds))
	local fl = map.Track:FindFirstChild("FinishLine")
	check("world 1 finish", fl and fl.Color:ToHex() == C3(221, 209, 187):ToHex() and fl.Material ~= Enum.Material.Neon, "Map/Track/FinishLine")
end
```

(Colours are compared by `ToHex()`, so a float rounding in Color3 never fails a check. With the switch off the block
does not run: mapcheck stays exactly `PASS`, shared 7.4.) Area 0 has no `WORLD[0]`: the shared checks cover it.

## 13. The screenshots that prove it

Views exactly as `build/cameras.luau` and `cameras.md` (FieldOfView 70, `CFrame.lookAt(eye, target)`, edit mode right
after a rebuild, Studio's window visible, 2260 x 768; shared 8). After-shots go to
`.superpowers/sdd/2026-10-30-worlds-plaza/shots/` and pair with the `-before` shot of the same name.

Step 1 (area 1 switched), 7 views:
| View | Eye -> target | It must show (shared 8.4 rules 1-7 hold for every view) |
|---|---|---|
| `world1-foot` | (0, 16.6, -82) -> (0, 44.3, -230) | the whole zone from the finish: open green floor, obstacles with one tuft each, nooks only at the cliff feet, the windmill on the left wall top, one waterfall (right), the HillDoor (right), the Balcony (left, high). Count the standing pieces: at most 19 over the 280 studs (6.8 per 100), and at most 7 in any 100-stud stretch (7.4) |
| `world1-top` | (0, 85, -365) -> (0, 21.4, -170) | from over world 2's gate looking down: wall tops (5 trees, 1 windmill), the Balcony under the left lip, the waterfall, the calm floor, the finish line in stone at the far end |
| `world1-above` | (0, 230, 70) -> (0, 30, -230) | the canyon from over the hub: no white Neon finish strip; the LEVEL beam across; trees on both rims; the hub-to-world seam in one green |
| `world1-sign` | (0, 52.9, -43.5) -> (0, 56.9, -98.5) | the cream LEVEL board "LEVEL 1 / GRASSY BASE / WALK UP · ROLL DOWN" with its red dash, readable; the timber beam on its two stone pads; the TreeA at the left pad; no vine bits |
| `world1-wall` | (20, 48.6, -180) -> (110, 71.4, -240) | the right wall: strata, ivy strands, no floating ledges, the waterfall at z -245 with its flat rim, the TreeA wall top at -233; no balcony on this wall |
| `world1-egg` | (28.8, 14.2, -114.2) -> (34.8, 11.2, -122.2) | the Large egg exactly where it stood; the floor round it clear |
| `world1-odds` | (-72, 17.9, -116) -> (-95.6, 17.0, -116) | the timber odds board with its lamp: "BASIC EGG", Common 70%, Uncommon 25%, Rare 5%, coloured dots |

Step 2 (area 0 switched): `hub-walls` (eye (0, 22, -100) -> (0, 30, 40): the base walls with ivy and strata, no
ledges; the finish kerbs and flat lamps in front: the seam), `hub-side` (eye (-60, 12, -40) -> (149, 40, -10): the east
base wall), and `world1-above` again.

Each pair is read side by side and gets one line in the report (shared 8.4). Also in the report: the
`plaza 1: ...` and `plaza 0: ...` count lines mapcheck prints above its PASS, and which cascade spot was used (7.3).

## 14. Why it is calmer than before

Compared with the before-shots (`world1-foot-before.png`, `world1-top-before.png`, `world1-sign-before.png`,
`world1-wall-before.png`, `world1-egg-before.png`, `world1-above-before.png`, `.superpowers/recon/shots/world1-before.png`):
- Fewer things stand along the path. Before: about 27 voxel props on the walk edge (inside the roll zone) and 22 on
  the wall tops, a 37-tall red-and-white windmill, two waterfalls and eight cottages and round doors, so the foot
  view shows a prop every few studs on both sides. After: 19 standing pieces in the whole zone (8 nooks at the cliff
  feet, 6 wall tops, 2 builds, 1 waterfall, the finish and the odds board), 6.8 per 100 studs on average and at most 7
  in any 100-stud stretch (7.4), all outside the walk.
- The floor is open. Before: each obstacle sat on two slabs with 5-12 tufts round it and 2-4 pebbles (6 tufts along
  each log). After: one footing and one flowering tuft per standing obstacle, nothing at the logs: 7-10 tufts in all.
- The walls rest. Before: 35 vine strands, 17 floating grass shelves (the before-shots' most striking clutter) and a
  balcony or door every 35 studs. After: about 10 short ivy strands, no shelves, one door low on the right wall and
  one balcony high on the left; the strata carry the rock.
- The colours match the hub. Before: saturated red mushroom caps (224, 46, 38), red berries, a white Neon finish
  strip, green-on-brown LEVEL lettering in a game font, rainbow odds text. After: the hub's greens, timber and light
  stone, white, pink and pale-yellow blossoms, cream signs with walnut letters and one red dash, Neon only in 5 small
  lamps.
- The motion is gentle. Before: 50 petals, 3 cloud clusters, swaying props everywhere, a windmill spinning every 8 s,
  4 chimneys smoking. After: 24 petals, 2 clouds, plants and trees swaying slowly, the sails turning once in 24 s,
  one chimney.
- It is still Grassy Base: grass and flowers everywhere you look, a windmill, a fence, a mushroom, ivy on the walls,
  a waterfall, a round door in the hill and a cottage balcony, pollen and petals in the air.
- It is lighter: about 470 new parts against 1,100-1,700 today, no MeshParts or stud textures, 5 Neon parts.

## Revision log

- gameplay 1 (important, finish bollards in the wall-hugging egg lane): dropped `FinishBollard` and `BollardCap`; the two `FinishLamp`s now lie flat (Cyl 0.15 x 0.9, top 0.425) in two `FinishPlate`s (1.6 x 0.4 x 4.0) at the kerb ends, x +-94.6; finish 8 -> 6 parts; recorded as a world 1 rule replacing shared 4.5 (4.1); 9.3, 11, 13 updated.
- gameplay 2 (cascade fallback 3 too near the Balcony): dropped option 3; stop and report if spots 1 and 2 are both taken (7.3).
- gameplay 3 (Giant collider showing above the drum rim): drum now runs from 0.15 under the slope to 0.4s, dome Ball s at 0.5s, so `plant` moves the look ~0.003 and the dome holds the collider at every height; hedge balls and blossoms moved onto the new dome (6.4).
- gameplay 4 (fence slab wording): reworded to "inside the collider's depth, or 0.8 where that is less" (6.5).
- plaza 1 (important, z -70..-170 over 7 per 100): HillDoor moved to z -180, right wall; nook i = 2 no longer moves; every 100-stud window <= 7 (2, 5.1, 7.3, 7.4, 13, 14).
- plaza 2 (mushroom read as a stool): stem Cyl 1.6 x 0.5, brim Cyl 0.3 x 1.8, dome Ball 1.4 showing its top half, all wood/stone; FenceCorner 11 -> 12 parts, nooks 80 -> 84, dressing 193-197, new parts at most 503 (5.1, 11).
- plaza 3 (windmill cap read as a toadstool): round MillCap replaced by a stepped red cap (Cyl 0.5 x 4.2 eave + Cyl 1.0 x 3.0 top step), finial lowered to 10.7, `MillBand` dropped: still 11 parts (5.2).
- plaza 4 (finish "matches the hub's paving"): reworded: hub light stone with low kerbs, not the hub's `PZ.pave` walks (4.1).
- build 1 (important, who plants inside `Plaza.looks`): stated the exact rule: Tree and upright Landmark take `plant`'s w x d; Rock, Giant and a Ball fallback Landmark use `c.Size.X` square; Log has no footing; Rock is never planted (2).
- build 2 (important, what `at` is in `kit.cover`): `Plaza.footing` passes `at = Util.TrackFrame(px, pz)`, a CFrame (2, 6.6).
- build 3 (DoorStep floats): 8 x 2.2 x 2.6 at y -0.2 (7.4).
- build 4 (Balcony LampHat past `out`): hat 0.7 x 0.25 x 0.7, outermost face 6.5 = `out`; reach claims corrected to |x| >= 83 (7.5) and >= 95.3 for the HillDoor (7.4).
- build 5 (Rock tufts inside the stone): tufts at (0.42s, 0.3, 0.42s) and (0.46s, 0.15, 0.36s) (6.1).
- build 6 (RopeHook position): centre (+-24, top + 0.8 - 0.3, -98.5) (3).
- build 7 (Ball fallback Landmark fails `world 1 landmark looks`): the check skips Ball colliders (12, table and code).
- build 8 (status line): first line and Status updated.
