FINAL (critiqued by gameplay, plaza and build critics; revised; round-2 review passed)

# World 3, Frozen Cliffs, in the Plaza way

Status: revised after the gameplay, plaza and build critics (2026-11-05); second review pending. Builds on `design/shared.md` (FINAL); every rule there holds
here, and this doc only adds what world 3 decides. Line numbers are today's `build/map.luau` (2,519 lines) and
`build/mapcheck.luau` (1,213 lines).

## 0. What this doc is, and the one-paragraph picture

World 3 is the task that writes `Plaza.build[3]` (its kit and builder block in PLAZA AREAS, shared 3.4 and 4.1), fills
`PLAZA_BUILDS[3]`, `PLAZA_FALLS[3]` and `WORLD[3]` in mapcheck (shared 7.4), and takes the world's after-shots (shared
8). The Mac builds it in Studio from shared.md and this doc alone.

The picture. Zone 3 stays a white snowfield between blue-grey cliffs with pale strata, under gentle snowfall. What
changes is how much stands in it. The LEVEL board hangs from a timber beam with a line of snow on it. The gate has
two cool-stone pillars with warm lanterns and pale-blue banners showing a cream snowflake. At the foot of each cliff
there are five small nooks in all (three on the left, two on the right): a snow bank with a dwarf fir and a stone,
or a snow bank with two ice crystals and a low juniper. On the wall tops, six pairs of snowy firs make a quiet skyline. The obstacles are rebuilt by hand: snow-capped
stones, logs with a line of snow, snowy firs, a frost boulder with ice shards, a four-column rock tower where the
snowmen stood, a cluster of ice crystals seated in rock and an igloo of snow courses, each filling its hitbox. The ice blocks still slide, now in muted ice with a snow cap and
three icicles. The walls keep their strata and carry about ten small frost pieces instead of about 140 crystals. One
frozen fall (not two) comes down the right wall. There are two wall builds near the zone's middle: a calm ice cave with one small lantern
(no cyan glow) low on the right wall at z -752, and, high on the left wall at z -785, an uneven crystal niche with
five ice crystals and a fir. Snowmen, the frozen
brainrot, the Blender props, the floating ledges and the icicle fringe of the old sign all go.

## 1. Zone 3 today: the facts this design is built on

### 1.1 Geometry (all from Config and Util; worked out here, so the builder need not)
- Zone 3 runs from z = -630 (`zoneStart(3)`, downhill edge, the level-3 speed gate, `MinSpeed` 150) to z = -910
  (`zoneStart(4)`, the level-4 gate). Middle `Util.ZoneCenterZ(3)` = -770. Downhill half: z -630 to -770. Uphill
  half: z -770 to -910.
- Floor height `Util.TrackY(z) = (-70 - z) * 3 / 14` (slope 12.09 degrees): TrackY(-630) = 120.0, (-648) = 123.857,
  (-668) = 128.143, (-703) = 135.643, (-735) = 142.5, (-752) = 146.143, (-767) = 149.357, (-785) = 153.214, (-808) = 158.143, (-846) = 166.286,
  (-910) = 180.0. The ground rises 0.2143 per stud uphill (toward -z).
- Wall top `wallHeight(z) = TrackY(z) + 70`: 190 at the gate, 250 at the top of the zone. Columns stand every 23.75
  studs on both canyon walls, at z = -70 - 23.75 n (n = 24..35 in this zone: -640, -663.75, ... -901.25). Each
  column's `WallGrass` top is level at `wallHeight(column z) + 1`, so the wall top steps up by about 5.1 per column.
- The right canyon wall is wall-loop segment 4 (x = 110, distance along it `d = -70 - z`), the left is segment 6
  (x = -110, `d = z + 1495`). Cliff faces stand at about |x| 93-101 (chunks 18-26 deep on the line at |x| 110,
  tilted up to 8 degrees).
- `signZ(3)` = -634. LEVEL sign: `zs` = -630.5, board centre `yb` = TrackY(-634) + 50 = 170.857. Odds board:
  `zo` = -648, x = -95.6. Gate pillars: z = -630 exactly, x = +-97.8.

### 1.2 The obstacles (worked out from the layout loop, map.luau about 798-832)
Rows run from -895 up to -671, one every `Spacing` = 32. The global row counter is 13 at the first row of zone 3
(world 1 has 5 rows, world 2 has 7). Every third zone row is a sweeper, and world 3's sweeper is the `IceBlock`. Lane
centres are x = -69.6, -34.8, 0, 34.8, 69.6 (lanes 1-5), each with +-4 of rng jitter. "Single" means a Rock, Log or
Tree, drawn from rng (7 of them; the draws are not reproducible outside Studio).

| `Row` | `RowZ` | first obstacle | second obstacle |
|---|---|---|---|
| 13 | -895 | lane 4: single | lane 1: Landmark #1 `Deco_Snowman` |
| 14 | -863 | lane 5: single | lane 2: single |
| 15 | -831 | `IceBlock`, alone | - |
| 16 | -799 | lane 2: single | lane 4: single |
| 17 | -767 | lane 3: `Giant` (`Giant_Iceberg`) | lane 5: Landmark #2 `Deco_IceCrystal` |
| 18 | -735 | `IceBlock`, alone | - |
| 19 | -703 | lane 5: Landmark #3 `Deco_Igloo` | lane 2: single |
| 20 | -671 | lane 1: single | lane 3: Landmark #4 `Deco_Snowman` |

14 colliders: 7 singles, 1 Giant (Ball, s = 14-18), 4 Landmarks, 2 IceBlocks (Glass cubes, s = 9-12, sliding across
the whole path with `Range` = 93 - s/2). The Landmark hitboxes come from the Blender props' boxes
(`ModelPalette.lua` `_size`, scaled so the widest of X and Z is s = 14-20, then 0.92 of X and Z), so they are about:

| `Look` attribute | prop `_size` (X, Y, Z) | collider X x Y x Z (studs) | count |
|---|---|---|---|
| `Deco_Snowman` | 2.057, 4.800, 2.057 | (12.9-18.4) x (32.7-46.7) x (12.9-18.4), square | 2 (rows 13, 20) |
| `Deco_IceCrystal` | 2.400, 4.114, 2.743 | (11.3-16.1) x (21-30) x (12.9-18.4) | 1 (row 17) |
| `Deco_Igloo` | 8.889, 8.000, 10.667 | (10.7-15.3) x (10.5-15) x (12.9-18.4) | 1 (row 19) |

Each Landmark collider is an upright block turned by a random yaw (rng), centred on its prop's box; its bottom sits
0.15 under the slope at its downhill edge. The kit never assumes these numbers: every look reads `c.Size` and
`c.CFrame` at build time. Before building, the builder may print the real list once:
`for _, o in CS:GetTagged("Obstacle") do if Util.WorldAt(o:GetAttribute("BaseCF") and o:GetAttribute("BaseCF").Position or o.Position) == 3 then print(o.Name, o:GetAttribute("Kind"), o:GetAttribute("Look"), o.Size, o.Position) end end`.

### 1.3 Eggs
Six eggs (2 Small, 2 Medium, 2 Large) placed by erng and `clearSpot`; their places cannot be worked out outside
Studio. One is known from `cameras.md`: the first `LargeEgg` at about (2.0, 158.2, -808.1). Only the cascade's place
depends on eggs (section 9.3 gives a primary spot and ordered fallbacks; `plaza cascade` proves it).

### 1.4 What zone 3 wears today (the before-shots)
- Sign (67 parts): a 90 x 16 pale-blue `Banner` with a snowflake icon and blue Michroma letters, 4 `SignTrim`,
  2 `SignHanger`, a 230-long `SignBeam`, 58 icicle `SignDecor` parts and a snow strip.
- `OddsSign` in rarity colours on pale blue; a `Particles` box of Snow at rate 70; 3 `SkyCloud`s.
- About 50 Blender decorations: `Deco_SnowPile`, `Deco_IceCrystal` and `Deco_Snowman` along both path edges (x
  +-86-89, inside the roll zone) and on the wall tops, and a `Deco_Igloo` on the wall top.
- Obstacle looks: Blender rocks with snow caps (every 4th a `Rock_Meatball` or `Rock_CoffeeCup`), 2-4 pebble rocks
  each, Blender logs (`Log_Baguette` every 4th), `Tree_Ice` pines, the `Giant_Iceberg`, two snowmen 33-47 tall, an ice
  crystal and an igloo as landmarks; 2 `Footing` slabs and 5-12 snow-drift `Cover` balls at each standing obstacle,
  6 drifts along each log; two Glass `SweepTrack`s; a welded `IceBlockSnow` cap on each ice block.
- Walls: strata in three pale bands; the `Crystals` feature every 14-26 studs (about 28 per area: 3-5 Glass prisms
  and a `WallFrost` patch each); about 15 floating `WallLedge` shelves with snow tops; two `Frozen` cascades (one per
  wall, near z -770); eight builds: four `IceCave`s (a dark mouth with a 6.3 x 6.9 Neon cyan `CaveGlow`) and four
  `FrozenBrainrot`s (a Glass block with a cloned brainrot character inside: a creature).
- No sounds of its own (Frozen falls have none); the music "Ice Palace" and its ambience come from Music.client.

## 2. The kit: palette keys, helpers, and the block

### 2.1 Colours
World 3 uses `Plaza.palette[3]` (shared 5.2) unchanged. The keys it uses: `stone` (196, 204, 214), `stoneDk`
(150, 162, 178), `wood` (170, 140, 110), `woodDk` (110, 88, 70), `rope` (205, 195, 175), `metal` (84, 90, 100),
`brass` (190, 170, 120), `glow` (255, 244, 214), `cloth` (150, 180, 205), `patch` (206, 219, 234), `rock`
(150, 158, 170), `rockDk` (120, 128, 140), `bark` (110, 88, 70), `cut` (205, 185, 150), `leaf` (74, 110, 96),
`leaf2` (90, 126, 110), `leaf3` (60, 96, 84), `snow` (244, 247, 250), `ice` (200, 226, 240), `iceDk` (160, 196, 220),
`water` (196, 226, 240), `rim` (150, 158, 170). (`track` is not used: world 3's tracks are ice.)

Six world-only colours live in the block (not in the shared palette table, so Task 0's table stays byte for byte),
as the local `X3` (HSV saturation in brackets, all <= 0.75):
`snowSh` (222, 230, 240) [0.08] shaded snow; `frost` (226, 236, 246) [0.08] frost on rock; `cave` (52, 64, 82) [0.37]
a cave's dark; `caveDk` (38, 46, 60) [0.37] its deeper dark; `niche` (96, 108, 126) [0.24] a niche's shaded rock;
`pool` (178, 206, 230) [0.23] the frozen fall's pool (9.3).

### 2.2 Two rules this doc keeps everywhere
- Every `Ball` here is uniform (`Size = Vector3.one * d`): Roblox forces a Ball's three sizes equal, so an oval made
  of one Ball would not come out as drawn. Every `Cylinder` has equal Y and Z. Long or flat shapes are Blocks.
- Nothing is turned about the vertical inside a look of a footprint-checked kind (Rock, Log, Giant, Landmark; shared
  4.8). Leans are turns about horizontal axes, and their extents are worked out below.

### 2.3 The block: kit, helpers, builder
One `do ... end` block in PLAZA AREAS after world 2's block (shared 3.4). It declares 13 locals (limit 40). Exact code
of the frame and the shared pieces; each kit function's body is specified in the section named beside it.

```lua
do -- world 3, Frozen Cliffs (.superpowers/sdd/2026-10-30-worlds-plaza/design/world3.md)
	local pal = Plaza.palette[3]
	local X3 = { snowSh = C(222, 230, 240), frost = C(226, 236, 246), cave = C(52, 64, 82), caveDk = C(38, 46, 60), niche = C(96, 108, 126), pool = C(178, 206, 230) }
	local V, BALL, CYL, GLASS, NEON = Vector3.new, Enum.PartType.Ball, Enum.PartType.Cylinder, Enum.Material.Glass, Enum.Material.Neon
	local UP = A(0, 0, rad(90)) -- turns a Cylinder's axis (its X) upright
	-- one deco part in model m at frame f * CFrame.new(x, y, z) * turn
	local function bit(m, f, props, x, y, z, turn)
		props.CFrame = f * CFrame.new(x, y, z) * (turn or CFrame.identity); props.Parent = m
		return deco(props)
	end
	-- a flat disc or an upright log: a Cylinder `len` along its axis (turned upright), `across` wide, centred y over f
	local function upright(m, f, name, colour, len, across, y)
		return bit(m, f, { Name = name, Shape = CYL, Size = V(len, across, across), Color = colour }, 0, y, 0, UP)
	end
	-- a snowy fir `h` tall standing at `foot` (an upright CFrame on the ground), in Model "Fir": full = three green
	-- tiers with snow between them and a tip (7 parts), else a dwarf of two tiers (4 parts). Section 6.1.
	local function fir(parent, foot, h, full) <section 6.1> end
	-- a nook or wall-top piece's part, placed by offsets from the ground point P: u toward the path, v up, w along +z
	local function at3(P, side, u, v, w, turn) return CFrame.new(P + V(-side * u, v, w)) * (turn or CFrame.identity) end
	local kit = {} -- declared first (shared A8): nook, feature and the builds' draws read kit.nookN, kit.featureN, kit.rl
	kit.nookN, kit.featureN = 0, 0 -- counters that alternate the two nook kinds and the two feature kinds
	for key, v in pairs({ -- the fields; the functions in them now see the local kit
		pal = pal,
		emblem = function(gui) <section 4.2> end,
		nook = function(at, side, rd, rl) <section 6.2> end,
		wallTop = function(at, side, rd, rl) <section 7> end,
		feature = function(on, d, g, top, rw, rl) <section 9.2> end,
		Rock = function(c, ro, rl) <8.2> end, Log = function(c, ro, rl) <8.3> end, Tree = function(c, ro, rl) <8.4> end,
		Giant = function(c, ro, rl) <8.5> end, Landmark = function(c, ro, rl) <8.6> end, IceBlock = function(c, ro, rl) <8.7> end,
		cover = function(at, ro) <8.8> end,
		coverCount = 2,
		cascade = { side = 1, z = -808, style = "Frozen", water = pal.water, rim = pal.rim }, -- section 9.3
		builds = { -- section 9.4
			{ side = 1, z = -752, style = "IceCave", W = 20, H = 16, up = 0, out = 3.2, draw = function(b) <9.4.1> end },
			{ side = -1, z = -785, style = "CrystalNiche", W = 20, H = 16, up = 41, out = 4, draw = function(b) <9.4.2> end },
		},
		rate = 36, -- Snow (shared default 40; section 10.1)
		nookSkip = { 0, 3, 4 }, -- section 6.2: the gate corner's spot and the spots facing the two builds (shared A1)
	}) do kit[key] = v end
	Plaza.build[3] = function(k)
		local rd, rl, ro, rw = Plaza.rng(k, 1), Plaza.rng(k, 2), Plaza.rng(k, 3), Plaza.rng(k, 4)
		kit.rl = rl -- (the wall builds' draw(b) functions tag their lamp and fir on the area's life stream, section 9.4)
		kit.nookN, kit.featureN = 0, 0 -- reset each build, so a rebuild alternates the kinds the same way
		local sf = stadium:FindFirstChild("World" .. k)
		Plaza.levelSign(sf, k, kit, rl)
		Plaza.oddsBoard(sf, k, kit, rl)
		Plaza.gatePillars(sf, k, kit, rl)
		Plaza.walls(k, kit, rw, rl)
		Plaza.looks(k, kit, ro, rl)
		Plaza.nooks(sf, k, kit, rd, rl)
		Plaza.wallTops(sf, k, kit, rd, rl)
		Plaza.sky(sf, k, kit, rd)
		-- world-only extras (sections 3.2, 4.3, 5.2, 8.8, 9.3): snow on the sign, the gate capitals and the odds board,
		-- the ice tracks' transparency, the pool's colour; no draws
		<section 3.2, 4.3, 5.2, 8.8, 9.3 code, in that order>
	end
end
```

Locals in the block: `pal`, `X3`, `V`, `BALL`, `CYL`, `GLASS`, `NEON`, `UP`, `bit`, `upright`, `fir`, `at3`, `kit`
= 13 (+ none at top level; the `for key, v` loop's two are its own). Inside the kit functions the count starts over.
`kit` is declared empty first and filled after (shared A8): a Luau local is not in scope inside its own initializer, so
`kit.nookN` in a function written inside `local kit = { ... }` would read the nil global `kit` and the first nook,
feature or cave lamp would error.

How the kit functions use the streams: `wallTop` draws from `rd` (`nook` draws nothing from it, so a skipped or
dropped nook moves no other draw); `feature` from `rw`; `Rock`..`IceBlock` and
`cover` from `ro`; every `lively`/`glow` call ends with `rl`. Each draw is listed with its piece, so the order is
fixed by the shared call order (shared 4.1).

Planting: the kit plants its upright looks (Tree, Giant, Landmark) itself (`plant(m)`, the old function, no draws)
before returning them. `plant` is idempotent (a second call finds the bottom already 0.15 under and moves nothing), so
for these three it does not matter whether the shared `Plaza.looks` plants again to get the footing's w x d. The Rock
is never planted (world 1's rule, A4) and the IceBlock is a slider (next paragraph).

The footing rule (shared A4, A7). World 3 is the first world with sliders, so this task changes the one line of
`Plaza.looks` that world 1 wrote (world1.md section 2) to this, exactly:
`local w, d; if kind == "Log" then w = nil elseif CS:HasTag(c, "Slider") then w = nil elseif kind == "Rock" or kind == "Giant" or c.Shape == Enum.PartType.Ball then w, d = c.Size.X, c.Size.X else w, d = plant(m) end`
Without the `Slider` test the IceBlock (a Block, so the `else`) would be planted, which drops its snow cap and
icicles 7-10 studs into the cube, and would get a Footing. With it a slider gets no plant, no Footing and no Cover; its
look is welded as shared 4.8 says and the `SweepTrack` is its ground piece. (World 1 has no sliders, so its own
version stays complete for world 1; this one also covers every later world's sliders.)

## 3. The LEVEL sign and its support

### 3.1 The shared sign, with world 3's numbers
`Plaza.levelSign(sf, 3, kit, rl)` builds Model `LevelSign` exactly as shared 4.2. For k = 3:
- `zs` = -630.5. The two rays start at y = TrackY(-630.5) + 150 = 270.1 and go 200 down at x = -104 and x = 104
  against `wall` only. They hit the `WallGrass` of the columns at z = -640 on both walls (top at
  wallHeight(-640) + 1 = 193.14; the lower column at -616.25 tops out at 188.05), so `top` = 193.14 on both sides.
- `SignPad` x2: 5 x 0.8 x 5 at (+-104, 193.54, -630.5), `pal.stoneDk` (150, 162, 178): the support, standing on the
  wall-top snow.
- `SignBeam`: 216 x 2.4 x 2.4 at (0, 195.14, -630.5), `pal.wood` (170, 140, 110): from y 193.94 to 196.34, resting
  on both pads. `BeamCap` x2: 0.4 x 2.8 x 2.8 at x = +-108.2, `pal.woodDk` (110, 88, 70).
- Model `SignHang`: `LevelBoard` 60 x 13 x 0.6 at (0, 170.857, -630.5), `pal.wood`; `BoardCap` 61.2 x 0.5 x 1.1 at
  y 177.61, `pal.woodDk`; `SignRope` x2 0.35 x 16.09 x 0.35 at x = +-24 (from the cap's top 177.86 to the beam's
  underside 193.94), `pal.rope` (205, 195, 175); `RopeHook` x2 0.5 x 0.6 x 0.5 at the rope tops, `pal.metal`
  (84, 90, 100). `lively(SignHang, "Swing", rad(1), 6, { Pivot = CFrame.new(0, 193.94, -630.5) }, rl)`: the pivot is
  at z -630.5, in area 3, so mapcheck's one swing per area counts it here.
- Faces (both sides, `PixelsPerStud` 18): "LEVEL 3" (FredokaOne, `SUB`, 0.16 tall at y 0.2), "FROZEN CLIFFS"
  (LuckiestGuy, `INK`, 0.4 at 0.5), "150 SPEED" (FredokaOne, `INK`, 0.15 at 0.85), red dash at 0.72. No snowflake
  icon, no blue Michroma, no gradient.

### 3.2 World 3's touch: snow on the beam and the pads (3 parts, no draws, first in the extras)
The old sign carried 58 icicle parts and a snow strip. The Plaza sign keeps one quiet line of snow along the beam's
top and a cap of snow on each pad. None of it swings (it is on the beam, not in `SignHang`).

| Part | Size | Where | Colour |
|---|---|---|---|
| `BeamSnow` | (beam length - 2) x 0.5 x 2.0 = 214 x 0.5 x 2.0 | on the beam's top, sunk 0.05: centre 1.4 over the beam's centre (y 196.54) | `pal.snow` (244, 247, 250) |
| `PadSnow` x2 | 5.4 x 0.5 x 5.4 | on each pad's top, sunk 0.05: centre 0.6 over the pad's centre (y 194.14); it shows on both sides of the beam | `pal.snow` |

```lua
		local sign = sf:FindFirstChild("LevelSign")
		local beam = sign and sign:FindFirstChild("SignBeam", true)
		if beam then
			bit(sign, beam.CFrame, { Name = "BeamSnow", Size = V(beam.Size.X - 2, 0.5, 2), Color = pal.snow }, 0, beam.Size.Y / 2 + 0.2, 0)
			for _, pad in ipairs(sign:GetDescendants()) do
				if pad.Name == "SignPad" then
					bit(sign, pad.CFrame, { Name = "PadSnow", Size = V(5.4, 0.5, 5.4), Color = pal.snow }, 0, pad.Size.Y / 2 + 0.2, 0)
				end
			end
		end
```

Shared 4.2-4.4 do not say whether `SignBeam`, `SignPad`, `Capital` and `OddsCap` are direct children of their Models
(a pillar or the odds lamp may be a Model of its own), so the extras and `w3 snow on the signs` search descendants
(`GetDescendants`, `FindFirstChild(name, true)`), and the snow parts go straight into `LevelSign`, `GatePillars` and
`OddsBoard`.

`LevelSign` = 14 parts (11 shared + 3). The `sign` view (eye (0, 166.9, -575.5), target (0, 170.9, -630.5)) frames
the board, the beam with its snow line and both pads.

## 4. The speed gate's surroundings (z -630)

### 4.1 The shared pillars, with world 3's numbers
`Plaza.gatePillars(sf, 3, kit, rl)` builds Model `GatePillars` at z0 = -630 exactly as shared 4.3. For k = 3 each
pillar (x = -97.8 and x = 97.8, every part centred at z = -630 exactly) has its bottom at TrackY(-627.5) - 0.1 =
119.36:

| Part | Size | Centre y | Colour |
|---|---|---|---|
| `Plinth` | 5 x 1.4 x 5 | 120.06 | `pal.stoneDk` (150, 162, 178) |
| `GatePillar` | 3.4 x 22 x 3.4 | 131.76 | `pal.stone` (196, 204, 214) |
| `Capital` | 4.6 x 1 x 4.6 | 143.26 | `pal.stoneDk` |
| `LanternBase` | 1.8 x 0.35 x 1.8 | 143.94 | `pal.metal` (84, 90, 100) |
| `GateLantern` | 1.2 x 1.6 x 1.2, Neon | 144.91 | `pal.glow` (255, 244, 214); `glow(p, 5, 0.3, rl)` |
| `LanternCap` | 1.7 x 0.45 x 1.7 | 145.94 | `pal.metal` |
| `LanternTop` | Ball 0.45 | 146.39 | `pal.brass` (190, 170, 120) |

On each pillar's downhill face: `BannerBar` 2.8 x 0.18 x 0.18 at y 136.36, z -628.15, `pal.metal`; Model
`GateBanner` with its `Cloth` 2.4 x 8 x 0.1 in `pal.cloth` (150, 180, 205), swinging (Swing 0.12 rad, 4.5 s,
pivot at the bar). The `Gate` part itself (ForceField, 220 x 26 x 1.5) is not touched. The two lanterns are area 3's
first two glows (z = -630 is in area 3). (The level-4 gate at z -910 is world 4's: its pillars sit in area 4.)

### 4.2 The emblem: a cream snowflake (`kit.emblem`)
Drawn from Frames on the cloth's SurfaceGui (Face `Back`, the +z face seen by players walking up; `PixelsPerStud`
40, so the canvas is 96 x 320 px), all cream (247, 240, 225): three arms crossing at 60 degrees, a round dot on each
of the six ends, a small diamond at the heart. The flake is 74 px (1.85 studs) across, centred at 36% of the height
(the hub's leaf sits at 42%). Exact code:

```lua
		emblem = function(gui) -- a cream snowflake: three crossed arms, a dot on each of the six ends, a diamond heart
			local function frame(x, y, w, h, turn, round)
				local f = Instance.new("Frame")
				f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.new(0.5, x, 0.36, y); f.Size = UDim2.fromOffset(w, h)
				f.Rotation = turn; f.BackgroundColor3 = C(247, 240, 225); f.BorderSizePixel = 0; f.Parent = gui
				if round then Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0) end
			end
			for _, turn in ipairs({ 0, 60, 120 }) do frame(0, 0, 7, 62, turn, true) end -- the arms, 62 px long, 7 wide
			for i = 0, 5 do -- a 12-px dot on each arm's end, 31 px out
				local a = math.rad(i * 60)
				frame(math.round(math.sin(a) * 31), math.round(-math.cos(a) * 31), 12, 12, 0, true)
			end
			frame(0, 0, 14, 14, 45, false) -- the heart: a 14-px square turned 45 degrees
		end,
```

A snowflake is one of the four allowed emblems (shared 4.3: a plant, a snowflake, a flame or a star).

### 4.3 World 3's touch: snow on the capitals (2 parts, no draws, second in the extras)
`CapSnow` x2: 4.8 x 0.4 x 4.8 on each `Capital`, `pal.snow`, centre 0.65 over the capital's centre (y 143.91,
spanning 143.71-144.11), so each `LanternBase` stands in the snow. Each is centred at z = -630 exactly, like every
gate part, and its inner face is at |x| 95.4 (outside the roll zone, as shared 4.0 needs below 30 studs). Parented
to `GatePillars`.

```lua
		local gp = sf:FindFirstChild("GatePillars")
		for _, cap in ipairs(gp and gp:GetDescendants() or {}) do
			if cap.Name == "Capital" and cap:IsA("BasePart") then
				bit(gp, cap.CFrame, { Name = "CapSnow", Size = V(4.8, 0.4, 4.8), Color = pal.snow }, 0, cap.Size.Y / 2 + 0.15, 0)
			end
		end
```

Gate total: 20 parts (18 shared + 2), 2 glows, 2 swings.

## 5. The egg-odds board

### 5.1 The shared board, with world 3's numbers
`Plaza.oddsBoard(sf, 3, kit, rl)` builds Model `OddsBoard` at `zo` = -648 on the left wall, facing +x, exactly as
shared 4.4:
- `OddsSign` 0.5 x 9 x 13 at (-95.6, 130.96, -648) (bottom 4 over TrackY(-641.5) = 122.46), `pal.wood`
  (170, 140, 110): timber, so mapcheck's "odds board not dark" holds.
- `OddsPost` x2 0.8 wide at x = -96.5, z = -641.1 and -654.9, from the ground (about y 122.3 and 125.2) to 136.46;
  `OddsCap` 1.4 x 0.5 x 15.2 at (-96.0, 136.71, -648); both `pal.woodDk`.
- The lamp on the cap's middle: `LampBase` 0.9 x 0.25 x 0.9 (`pal.metal`), `LampGlass` 0.7 x 0.9 x 0.7 Neon
  `pal.glow` (`glow(p, 5, 0.3, rl)`: area 3's third glow), `LampHat` 1 x 0.3 x 1 (`pal.metal`).
- The cream panel: "ICE EGG", a red dash, then four rows: UNCOMMON 35%, RARE 35%, EPIC 22%, LEGENDARY 8%, each with
  its rarity's dot ((85, 200, 85), (60, 140, 255), (170, 80, 255), (255, 150, 30)) and INK letters.

### 5.2 World 3's touch: snow along the cap (1 part, no draws, third in the extras)
`OddsSnow`: 1.3 x 0.3 x 14.6 on the `OddsCap`, `pal.snow`, centre 0.35 over the cap's centre (y 137.06), x -96.0.
The lamp's base stands in it. It is 1.3 wide, not wider, so its inner face stays at |x| 95.35 (the board stands
within 30 studs of the slope, where everything keeps |x| >= 95.3). Parented to `OddsBoard`.

```lua
		local ob = sf:FindFirstChild("OddsBoard")
		local oc = ob and ob:FindFirstChild("OddsCap", true)
		if oc then bit(ob, oc.CFrame, { Name = "OddsSnow", Size = V(1.3, 0.3, 14.6), Color = pal.snow }, 0, oc.Size.Y / 2 + 0.1, 0) end
```

`OddsBoard` = 8 parts, 1 glow. The `odds` view (eye (-72, 131.9, -648), target (-95.6, 131.0, -648)) frames it.

## 6. Path-edge nooks

### 6.1 The snowy fir (`fir`, used by nooks, wall tops and the crystal niche)
One shape of evergreen for the whole world, hand-built from flat discs like the hub's simple trees: a short trunk,
green tiers getting smaller upward, a line of snow on each tier, a tip. Muted greens from the palette, darkest at the
bottom. Exact code (it goes where section 2.3 says `<section 6.1>`):

```lua
	local function fir(parent, foot, h, full)
		local m = Instance.new("Model"); m.Name = "Fir"
		if full then -- 7 parts: tiers 0.62 h, 0.46 h and 0.3 h across, snow between them, a tip
			upright(m, foot, "Trunk", pal.bark, 0.42 * h, 0.11 * h, 0.21 * h)      -- 0 to 0.42 h
			upright(m, foot, "Tier", pal.leaf3, 0.15 * h, 0.62 * h, 0.355 * h)     -- 0.28 to 0.43 h
			upright(m, foot, "TierSnow", pal.snow, 0.05 * h, 0.5 * h, 0.455 * h)   -- 0.43 to 0.48 h
			upright(m, foot, "Tier", pal.leaf, 0.15 * h, 0.46 * h, 0.545 * h)      -- 0.47 to 0.62 h
			upright(m, foot, "TierSnow", pal.snow, 0.05 * h, 0.36 * h, 0.645 * h)  -- 0.62 to 0.67 h
			upright(m, foot, "Tier", pal.leaf2, 0.15 * h, 0.3 * h, 0.735 * h)      -- 0.66 to 0.81 h
			bit(m, foot, { Name = "Tip", Size = V(0.14 * h, 0.19 * h, 0.14 * h), Color = pal.leaf3 }, 0, 0.905 * h, 0) -- to 1.0 h
		else -- a dwarf, 4 parts: two tiers 0.84 h and 0.52 h across with snow between
			upright(m, foot, "Trunk", pal.bark, 0.5 * h, 0.13 * h, 0.25 * h)       -- 0 to 0.5 h
			upright(m, foot, "Tier", pal.leaf3, 0.26 * h, 0.84 * h, 0.5 * h)       -- 0.37 to 0.63 h
			upright(m, foot, "TierSnow", pal.snow, 0.07 * h, 0.66 * h, 0.665 * h)  -- 0.63 to 0.7 h
			upright(m, foot, "Tier", pal.leaf, 0.3 * h, 0.52 * h, 0.85 * h)        -- 0.7 to 1.0 h
		end
		m.WorldPivot = foot; m.Parent = parent
		return m
	end
```

Colours: `Trunk` `pal.bark` (110, 88, 70); tiers `pal.leaf3` (60, 96, 84), `pal.leaf` (74, 110, 96), `pal.leaf2`
(90, 126, 110); `TierSnow` `pal.snow` (244, 247, 250). The caller tags the returned Model: `Sway`, pivot at its foot.

### 6.2 The spots (shared) and the two kinds
`Plaza.nooks` (shared 4.5) picks 8 spots, 4 a side, at z = -630 - 35 (i + 0.5) + rd(-6, 6), right side for even i,
moves a spot 12 studs toward the zone's middle when it is near a gate (20), the hatch band, an egg (4), the pool,
a build or the odds board, and calls `kit.nook(at, side, rd, rl)` with the ground point at |x| 99.
`kit.nookSkip = { 0, 3, 4 }` (shared A1; 0-based in 4.5's order) leaves three of them unbuilt, so **5 nooks** are built:

| Spot i | z (nominal, +-6) | Side | Built? | Kind |
|---|---|---|---|---|
| 0 | -647.5, moved 12 off the gate band to about -650..-662 | right | no: the gate corner already holds the gate, the odds board and wall top 0 | - |
| 1 | -682.5 | left | yes | fir |
| 2 | -717.5 | right | yes | fir |
| 3 | -752.5 | left | no: it faces the ice cave (right wall, z -752) | - |
| 4 | -787.5 | right | no: it faces the crystal niche (left wall, z -785) | - |
| 5 | -822.5 | left | yes | crystal |
| 6 | -857.5 | right | yes | crystal |
| 7 | -892.5, moved 12 off the level-4 gate band when below -890 (so -878..-890) | left | yes | fir |

The built spots stay where 4.5 puts them: none is within W/2 + 4 = 14 of a build on its own wall (spot 2 is 16.5 or
more from the cave's nearest search spot, -740; spot 5 is 19.5 or more from the niche's nearest, -797), within 10 of the odds
board, or within the pool's r + 4 (spot 6 is 43.5 or more from the fall at -808). (`plaza nooks and wall tops` allows
4-8 nooks.)

Crowding (shared A2, counted by 8.4 rule 2 on both walls: nooks, wall tops, builds, the cascade, the gate, the odds
board). Area 3 has 16 pieces: 5 nooks, 6 wall tops (-653, -699.7, -746.4, -793.1, -839.8, -886.5), 2 builds (-752,
-785), the fall (-808), the gate (-630), the odds board (-648); 5.7 per 100. Worked out over every window start, with
every nook anywhere in its +-6 jitter and the builds at their z: **the worst 100-stud window holds 7**, for example
z -716.5 .. -816.5 (nook 2, wall tops 2 and 3, the cave, the niche, the fall, nook 5) or -630 .. -730 (gate, odds
board, wall tops 0 and 1, nooks 1 and 2: 6). Without the skips the middle held 9 (the builds moved into the middle
half to thin the ends, plaza #1). Two cases can reach 8, and the builder sees them once on the built map (A2): (a) the
wall-build spot search moves the niche to -791 or -797 (then -793 .. -893 holds wall tops 3-5, the niche, the fall and
nooks 5-7): add 7 to `kit.nookSkip`; (b) the cascade moves to a fallback (9.3): recount. Windows across the zone ends:
-600 .. -700 holds world 2's last wall top (-606.5) and last nook (about -600) with the gate, the odds board, wall
tops 0-1 and nook 1: 7 (spot 0's skip is what keeps it at 7). The uphill end's window (-840 .. -940) holds 4 of area
3's pieces (wall tops 4-5, nooks 6-7) and world 4's gate, odds board, first wall top and first nook: 8 unless world 4
skips or moves one of its own; that window belongs to world 4's count (its gate corner), and is flagged there.

Two kinds alternate, by a counter in the kit (it counts calls, so the skipped spots take nothing): calls 1 and 2
(spots 1 and 2) are fir nooks, 3 and 4 (spots 5 and 6) crystal nooks, 5 (spot 7) a fir nook. Each wall reads fir,
crystal (and the left wall fir again) from the gate up.

Local offsets from the ground point `P = at.Position`: u toward the path (world x = P.X - side u), v up, w along +z
(downhill). Every part keeps its inner face at u + (half its x extent) <= 3.7 (|x| >= 95.3) and its centre at
u >= -10 (|x| <= 109).

**Fir nook** (11 parts; no draw from rd, 2 from rl):

| Part | Shape, size | (u, v, w), turn | Colour | inner face u |
|---|---|---|---|---|
| `SnowBank` | Block 5 x 0.8 x 8 | (1.1, 0.4, 0) | `pal.snow` | 3.6 |
| `SnowBank` | Block 3.6 x 1.6 x 5 | (-0.2, 0.8, -0.6) | `X3.snowSh` (222, 230, 240) | 1.6 |
| `Stone` | Ball 2.2 | (1.5, 0.7, 2.6) | `pal.rock` (150, 158, 170) | 2.6 |
| `StoneSnow` | Ball 1.4 | (1.45, 1.35, 2.5) | `pal.snow` | 2.15 |
| `Fir` (full, 7 parts) | h = 6 + 1.2 x ((-P.Z) % 7) / 7: 6-7.2, set by the spot, no draw | foot (-0.4, 1.4, -1.4) | section 6.1 | 1.83 at most |

It is 8 long in z, at most 8.6 tall (limits 10 and 9). The fir sways: Sway, 0.04 rad, 6.5 s, pivot at its foot.

**Crystal nook** (9 parts, 2 of them Glass; no draw from rd, 2 from rl):

| Part | Shape, size | (u, v, w), turn | Colour | inner face u |
|---|---|---|---|---|
| `SnowBank` | Block 5 x 0.8 x 7 | (1.1, 0.4, 0) | `pal.snow` | 3.6 |
| `SnowBank` | Block 3.4 x 1.4 x 4.4 | (-0.2, 0.7, 0.8) | `X3.snowSh` | 1.5 |
| `NookCrystal` | Block 1.2 x 4 x 1.2, Glass, Transparency 0.2 | (0.6, 2.3, -1.2), leaning 12 deg toward the path: `A(0, 0, side * rad(12))` | `pal.ice` (200, 226, 240) | 1.6 |
| `NookCrystal` | Block 0.9 x 2.8 x 0.9, Glass, Transparency 0.15 | (1.0, 1.7, 0.4), `A(rad(10), 0, side * rad(20))` | `pal.iceDk` (160, 196, 220) | 1.9 |
| `Stone` | Ball 1.8 | (1.9, 0.6, 2.4) | `pal.rockDk` (120, 128, 140) | 2.8 |
| `StoneSnow` | Ball 1.1 | (1.85, 1.15, 2.35) | `pal.snow` | 2.4 |
| Model `Shrub`: `Leaves` | Ball 1.8 | (-0.6, 1.5, -2.6) | `pal.leaf3` | 0.3 |
| `Shrub`: `Leaves` | Ball 1.4, beside the first (not on it) | (0.4, 1.3, -1.8) | `pal.leaf` | 1.1 |
| `Shrub`: `LeafSnow` | Block 1.0 x 0.25 x 0.8, flat on the larger ball | (-0.6, 2.32, -2.6) | `pal.snow` | -0.1 |

(A lean about the z axis by +angle moves a part's top toward -x, so `side * angle` leans it toward the path on both
walls.) 7 long in z, 4.4 tall. The juniper is two leaf balls side by side, low and wide, with a flat pad of snow:
never three shrinking balls stacked with a white one on top (that read as a snowman). `w3 no stacked balls` (13.3)
checks every `Shrub`. The juniper sways: Sway, 0.05 rad, 5.5 s, pivot at its foot (-0.6, 0.7, -2.6).

Exact code:

```lua
		nook = function(at, side, rd, rl) -- one nook at the cliff's foot: a fir nook or a crystal nook, by turns
			kit.nookN += 1
			local firNook = (kit.nookN - 1) // 2 % 2 == 0
			local P, m = at.Position, Instance.new("Model")
			m.Name = "Nook"
			local function put(props, u, v, w, turn)
				props.CFrame = at3(P, side, u, v, w, turn); props.Parent = m
				return deco(props)
			end
			local live, foot -- the piece that sways, and its foot
			if firNook then
				put({ Name = "SnowBank", Size = V(5, 0.8, 8), Color = pal.snow }, 1.1, 0.4, 0)
				put({ Name = "SnowBank", Size = V(3.6, 1.6, 5), Color = X3.snowSh }, -0.2, 0.8, -0.6)
				put({ Name = "Stone", Shape = BALL, Size = V(2.2, 2.2, 2.2), Color = pal.rock }, 1.5, 0.7, 2.6)
				put({ Name = "StoneSnow", Shape = BALL, Size = V(1.4, 1.4, 1.4), Color = pal.snow }, 1.45, 1.35, 2.5)
				foot = at3(P, side, -0.4, 1.4, -1.4)
				live = fir(m, foot, 6 + 1.2 * ((-P.Z) % 7) / 7, true) -- no draw: a skipped spot moves nothing
			else
				put({ Name = "SnowBank", Size = V(5, 0.8, 7), Color = pal.snow }, 1.1, 0.4, 0)
				put({ Name = "SnowBank", Size = V(3.4, 1.4, 4.4), Color = X3.snowSh }, -0.2, 0.7, 0.8)
				put({ Name = "NookCrystal", Size = V(1.2, 4, 1.2), Color = pal.ice, Material = GLASS, Transparency = 0.2 }, 0.6, 2.3, -1.2, A(0, 0, side * rad(12)))
				put({ Name = "NookCrystal", Size = V(0.9, 2.8, 0.9), Color = pal.iceDk, Material = GLASS, Transparency = 0.15 }, 1, 1.7, 0.4, A(rad(10), 0, side * rad(20)))
				put({ Name = "Stone", Shape = BALL, Size = V(1.8, 1.8, 1.8), Color = pal.rockDk }, 1.9, 0.6, 2.4)
				put({ Name = "StoneSnow", Shape = BALL, Size = V(1.1, 1.1, 1.1), Color = pal.snow }, 1.85, 1.15, 2.35)
				foot = at3(P, side, -0.6, 0.7, -2.6)
				live = Instance.new("Model"); live.Name = "Shrub"
				bit(live, foot, { Name = "Leaves", Shape = BALL, Size = V(1.8, 1.8, 1.8), Color = pal.leaf3 }, 0, 0.8, 0)
				bit(live, foot, { Name = "Leaves", Shape = BALL, Size = V(1.4, 1.4, 1.4), Color = pal.leaf }, -side * 1.0, 0.6, 0.8) -- beside it
				bit(live, foot, { Name = "LeafSnow", Size = V(1.0, 0.25, 0.8), Color = pal.snow }, 0, 1.62, 0) -- a flat pad, not a ball
				live.WorldPivot = foot; live.Parent = m
			end
			m.WorldPivot = CFrame.new(P)
			plant(m) -- upright on the slope (shared 4.0): its downhill bottom edge 0.15 under the slope; it may sink into the rock
			local drop = m:GetPivot().Position - P -- (tag after planting, so the sway's pivot is where the foot now is)
			lively(live, "Sway", firNook and 0.04 or 0.05, firNook and 6.5 or 5.5, { Pivot = foot + drop }, rl)
			return m -- (Plaza.nooks parents it to World3)
		end,
```

Nooks in all: 5 (spots 0, 3, 4 skipped), 3 fir and 2 crystal, at most 51 parts, 4 Glass, 5 swaying plants. In the cliffs' worst spots (rock jutting to |x| 94-95) a nook sinks partly into the rock; that is allowed
(shared 4.5) and only hides it.

## 7. Wall tops

`Plaza.wallTops` (shared 4.5) makes 6 spots at z = -630 - 23 - 46.7 i: left at -653, -746.4, -839.8 (i even), right
at -699.7, -793.1, -886.5 (i odd), x = side (103 + rd(-2, 2)), and calls `kit.wallTop(at, side, rd, rl)` with `at`
on the `WallGrass` top. World 3 has one kind: **a pair of snowy firs on a low drift**, the skyline of the zone.

| Part | Shape, size | Where (u toward the path, w along +z, from `at`) | Colour |
|---|---|---|---|
| `Mound` | Block 5 x 0.6 x 8 | (0, 0.2, 0), sunk 0.1 | `pal.snow` |
| `Fir` (full, 7 parts) | h = rd(13, 16) | foot at (0.6, ground, -1.8 flip) | section 6.1 |
| `Fir` (dwarf, 4 parts) | h = rd(8, 9.5) | foot at (-1.0, ground, 2.6 flip) | section 6.1 |

12 parts (the limit), 13-16 tall (limits 8-18). `flip` (rd) says which way along the wall the tall fir stands. Each
fir's foot is on the grass straight under it (a ray down against `wall`): the wall top steps up 5.1 studs between
columns 23.75 apart, and a fir 2-3 studs off the spot may stand on the next column's slab. The Model's pivot stays at
`at`, so `plaza nooks and wall tops` (pivot within 0.3 of the grass under it) holds. Centres: the tall fir's axis at
|x| 100.4-104.4, the dwarf's 102-106, the mound's 101-105 (limits 99-109.5).

Near the cascade: the right spot at z -793.1 is 15 from the fall at z -808 (section 9.3). The fall's spout runs over
the wall top at z -808 +- 5.5 (to -802.5); the nearest fir tier then ends at z -799.9 (tall fir uphill: 1.8 + 4.96
from the spot) or -799.7 (dwarf uphill: 2.6 + 4.0), so 2.6 studs stay clear either way.

```lua
		wallTop = function(at, side, rd, rl) -- a pair of snowy firs on a low drift (section 7)
			local P, m = at.Position, Instance.new("Model")
			m.Name = "WallTop"
			local function foot(u, w) -- the grass straight under a fir (the column tops step up the slope)
				local x, z = P.X - side * u, P.Z + w
				local r = workspace:Raycast(V(x, P.Y + 30, z), V(0, -60, 0), rayWall)
				return CFrame.new(x, r and r.Position.Y or P.Y, z)
			end
			bit(m, CFrame.new(P), { Name = "Mound", Size = V(5, 0.6, 8), Color = pal.snow }, 0, 0.2, 0)
			local tall, small = rd:NextNumber(13, 16), rd:NextNumber(8, 9.5)
			local flip = rd:NextNumber() < 0.5 and -1 or 1
			local a = fir(m, foot(0.6, -1.8 * flip), tall, true)
			local b = fir(m, foot(-1, 2.6 * flip), small, false)
			lively(a, "Sway", 0.03, 7, { Pivot = a.WorldPivot }, rl)
			lively(b, "Sway", 0.04, 6, { Pivot = b.WorldPivot }, rl)
			m.WorldPivot = CFrame.new(P)
			return m -- (Plaza.wallTops parents it to World3)
		end,
```

(`rayWall` is WALL DESIGN's RaycastParams that include only `wall`; it is in scope in PLAZA AREAS, shared 3.4.)
Wall tops in all: 6 x 12 = 72 parts, 12 swaying firs. They replace about 22 Blender wall-top pieces (snowmen, ice
crystals, snow piles) and the big igloo.

## 8. Obstacle looks, footing and cover

### 8.1 How the looks attach (shared, recalled)
`Plaza.looks(3, kit, ro, rl)` visits the 14 colliders in zone 3 in `Row` then x order and calls `kit[Kind](c, ro, rl)`;
the Model it returns becomes `Look` under the collider, every part `deco`. The collider turns invisible
(Transparency 1), except the IceBlock, which stays visible (8.7). A slider's look is welded and unanchored by
`Plaza.looks` (Anchored false, Massless true, a WeldConstraint with Part0 = the collider); the kit builds it anchored
in place at the collider's build-time CFrame (its `BaseCF`). Upright looks (Tree, Giant, Landmark) are planted by the
kit (section 2.3). Every kind present in zone 3 has a look: Rock, Log, Tree, Giant, Landmark (three boxes) and
IceBlock. The old themed variants (`Rock_Meatball`, `Rock_CoffeeCup` every 4th rock, `Log_Baguette` every 4th log)
get the same look as their kind: the food jokes go. (`themed` still counts, so no stream moves.)

Footprint rule (shared 4.8; checked by `plaza look covers its collider` for Rock, Log, Giant, Landmark): the look's
part corners, in the collider's frame, span 0.75-1.25 of the collider's X x Z, and nothing reaches more than 0.4 past
the collider's X and Z extent. Each kind below gives its spans.

### 8.2 Rock (Ball s = 4-9, centre 0.3 s up the slope's normal): a snow-capped stone (3 parts)
Built in the collider's own frame at its ground point `g = c.CFrame * CFrame.new(0, -0.3 s, 0)` (tilted with the
slope, no yaw; the rock sits into the ground like its collider, whose bottom is 0.2 s under). Offsets in shares of s;
`fx`, `fz` (two draws from ro) mirror the shape, so rocks differ.

| Part | Shape | Size | Offset (x, y, z) x s | Colour |
|---|---|---|---|---|
| `Stone` | Ball | 0.94 s | (-0.04 fx, 0.30, 0.02 fz) | `pal.rock` (150, 158, 170) |
| `Stone` | Ball | 0.50 s | (0.28 fx, 0.16, 0.20 fz) | `pal.rockDk` (120, 128, 140) |
| `Snow` | Ball | 0.68 s | (-0.08 fx, 0.52, -0.02 fz) | `pal.snow` (244, 247, 250) |

The snow ball pokes out of the big stone's top as a white dome (stone top 0.77 s, snow top 0.86 s). Spans: x -0.51 to
0.53 s, z -0.45 to 0.49 s: 1.04 s x 0.94 s = 0.98 of s x s; the farthest reach, 0.53 s, is at most 0.27 past the
collider for s <= 9.

```lua
		Rock = function(c, ro, rl) -- a snow-capped stone with a smaller one beside it (section 8.2)
			local s = c.Size.X
			local g = c.CFrame * CFrame.new(0, -0.3 * s, 0)
			local fx, fz = ro:NextNumber() < 0.5 and -1 or 1, ro:NextNumber() < 0.5 and -1 or 1
			local m = Instance.new("Model")
			local function ball(name, d, x, y, z, colour)
				bit(m, g, { Name = name, Shape = BALL, Size = Vector3.one * d * s, Color = colour }, fx * x * s, y * s, fz * z * s)
			end
			ball("Stone", 0.94, -0.04, 0.3, 0.02, pal.rock)
			ball("Stone", 0.5, 0.28, 0.16, 0.2, pal.rockDk)
			ball("Snow", 0.68, -0.08, 0.52, -0.02, pal.snow)
			m.WorldPivot = g
			return m
		end,
```

### 8.3 Log (Cylinder 36 x 3.4 x 3.4 along its X, lying on the slope at a yaw): a log with a line of snow (5 parts)
Built in the collider's frame (`c.CFrame`: X along the log, Y the slope's normal turned by its yaw). One draw (`f`,
which end the long snow line starts from).

| Part | Shape, size | Offset in the collider's frame | Colour |
|---|---|---|---|
| `Trunk` | Cylinder 36 x 3.2 x 3.2 | (0, 0, 0) | `pal.bark` (110, 88, 70) |
| `CutEnd` x2 | Cylinder 0.3 x 3 x 3 | (+-18, 0, 0): 0.15 past each end | `pal.cut` (205, 185, 150) |
| `Snow` | Block 20 x 0.5 x 1.2 | (-6 f, 1.65, 0): on top, 0.3 over the bark | `pal.snow` |
| `Snow` | Block 7 x 0.4 x 1.0 | (10.5 f, 1.6, 0): a shorter piece after a 3-stud gap | `pal.snow` |

Spans: 36.3 x 3.2 = 0.95 of 36 x 3.4. No Footing, no Cover (shared 4.8).

```lua
		Log = function(c, ro, rl) -- a log with a broken line of snow along its top (section 8.3)
			local m = Instance.new("Model")
			bit(m, c.CFrame, { Name = "Trunk", Shape = CYL, Size = V(36, 3.2, 3.2), Color = pal.bark }, 0, 0, 0)
			for _, e in ipairs({ -1, 1 }) do bit(m, c.CFrame, { Name = "CutEnd", Shape = CYL, Size = V(0.3, 3, 3), Color = pal.cut }, e * 18, 0, 0) end
			local f = ro:NextNumber() < 0.5 and -1 or 1
			bit(m, c.CFrame, { Name = "Snow", Size = V(20, 0.5, 1.2), Color = pal.snow }, -6 * f, 1.65, 0)
			bit(m, c.CFrame, { Name = "Snow", Size = V(7, 0.4, 1), Color = pal.snow }, 10.5 * f, 1.6, 0)
			m.WorldPivot = c.CFrame
			return m
		end,
```

### 8.4 Tree (an upright Cylinder 10 s tall, 3 s across, s = 0.85-1.3): a snowy fir (6 parts)
The trunk at the collider's size, and a crown of 5 parts (three tiers, two lines of snow) 7 s across whose bottom is
6 s up; below 6 s nothing reaches past the trunk (shared 4.8). Built upright at the collider's ground point, planted,
then the whole look sways gently (it is not a slider). No draws from ro.

| Part | Cylinder, axis upright: length x across | Centre height | Colour |
|---|---|---|---|
| `Trunk` | 10 s x 3 s | 5 s | `pal.bark` |
| `Tier` | 1.5 s x 7 s | 6.75 s (6.0-7.5 s) | `pal.leaf3` (60, 96, 84) |
| `TierSnow` | 0.4 s x 5.6 s | 7.7 s | `pal.snow` |
| `Tier` | 1.4 s x 5.2 s | 8.5 s | `pal.leaf` (74, 110, 96) |
| `TierSnow` | 0.35 s x 4.0 s | 9.375 s | `pal.snow` |
| `Tier` | 1.5 s x 3.4 s | 10.25 s (to 11 s) | `pal.leaf2` (90, 126, 110) |

```lua
		Tree = function(c, ro, rl) -- a snowy fir round the trunk collider (section 8.4)
			local s = c.Size.X / 10
			local foot = CFrame.new(c.Position - V(0, 5 * s, 0)) -- the collider stands from its ground point up
			local m = Instance.new("Model")
			upright(m, foot, "Trunk", pal.bark, 10 * s, 3 * s, 5 * s)
			upright(m, foot, "Tier", pal.leaf3, 1.5 * s, 7 * s, 6.75 * s)
			upright(m, foot, "TierSnow", pal.snow, 0.4 * s, 5.6 * s, 7.7 * s)
			upright(m, foot, "Tier", pal.leaf, 1.4 * s, 5.2 * s, 8.5 * s)
			upright(m, foot, "TierSnow", pal.snow, 0.35 * s, 4 * s, 9.375 * s)
			upright(m, foot, "Tier", pal.leaf2, 1.5 * s, 3.4 * s, 10.25 * s)
			m.WorldPivot = foot
			plant(m)
			lively(m, "Sway", 0.02, 6, { Pivot = m:GetPivot() }, rl)
			return m
		end,
```

(Planting lowers the look about 0.47 s below the collider, as the old prop was: the trunk's downhill edge goes 0.15
under the slope. The crown is decoration, so a sway of 0.02 rad moves nothing the egg hits.)

### 8.5 Giant (Ball s = 14-18, centre 0.3 s up the normal): a frost boulder (7 parts, 3 Glass)
Two stones under a snow mantle with three ice shards frozen against it; about s x 0.85 s x s. Upright at the
collider's ground point (F = `CFrame.new((c.CFrame * CFrame.new(0, -0.3 s, 0)).Position)`), then planted. `fx`
(one draw) mirrors it across. Offsets and sizes in shares of s:

| Part | Shape, size | Offset (x fx, y, z) | Turn | Colour |
|---|---|---|---|---|
| `Stone` | Ball 0.90 | (0, 0.30, 0.02) | - | `pal.rock` |
| `Stone` | Ball 0.56 | (0.24, 0.20, -0.22) | - | `pal.rockDk` |
| `Snow` | Ball 0.70 | (-0.04, 0.50, 0.04) | - | `pal.snow` |
| `Snow` | Ball 0.40 | (0.26, 0.34, -0.24) | - | `pal.snow` |
| `Ice` | Block 0.16 x 0.50 x 0.22, Glass 0.15 | (-0.39, 0.25, 0.12) | leans out 10 deg: `A(0, 0, fx * rad(10))` | `pal.ice` |
| `Ice` | Block 0.14 x 0.36 x 0.20, Glass 0.15 | (-0.34, 0.18, 0.33) | `A(0, 0, fx * rad(8))` | `pal.iceDk` |
| `Ice` | Block 0.18 x 0.30 x 0.14, Glass 0.15 | (0.10, 0.15, 0.42) | leans downhill 8 deg: `A(rad(8), 0, 0)` | `pal.ice` |

Spans in the upright frame: x -0.512 to 0.52 s, z -0.50 to 0.51 s; in the collider's frame (tilted 12.09 degrees
with the slope; a corner's z' = 0.978 dz - 0.209 dy from the collider's centre) z' runs -0.59 to 0.50 s. Footprint
1.03 s x 1.09 s = 1.12 of s x s (limit 1.25). The farthest reach is 0.52 s, 0.36 past the collider at s = 18.
A5 (fills its collider): the collider's box runs from 0.2 s under the ground point to 0.8 s over it; the snow mantle
tops out at 0.85 s, 1.05 s over the box's bottom (>= 0.85 s), and the big stone (box +-0.45 s, top 0.75 s) reaches
into all four quarters at 0.95 s over it.

```lua
		Giant = function(c, ro, rl) -- a frost boulder: two stones under snow, three ice shards against it (section 8.5)
			local s = c.Size.X
			local F = CFrame.new((c.CFrame * CFrame.new(0, -0.3 * s, 0)).Position)
			local fx = ro:NextNumber() < 0.5 and -1 or 1
			local m = Instance.new("Model")
			local function ball(name, d, x, y, z, colour)
				bit(m, F, { Name = name, Shape = BALL, Size = Vector3.one * d * s, Color = colour }, fx * x * s, y * s, z * s)
			end
			local function shard(sx, sy, sz, x, y, z, turn, colour)
				bit(m, F, { Name = "Ice", Size = V(sx * s, sy * s, sz * s), Color = colour, Material = GLASS, Transparency = 0.15 }, fx * x * s, y * s, z * s, turn)
			end
			ball("Stone", 0.9, 0, 0.3, 0.02, pal.rock)
			ball("Stone", 0.56, 0.24, 0.2, -0.22, pal.rockDk)
			ball("Snow", 0.7, -0.04, 0.5, 0.04, pal.snow)
			ball("Snow", 0.4, 0.26, 0.34, -0.24, pal.snow)
			shard(0.16, 0.5, 0.22, -0.39, 0.25, 0.12, A(0, 0, fx * rad(10)), pal.ice)
			shard(0.14, 0.36, 0.2, -0.34, 0.18, 0.33, A(0, 0, fx * rad(8)), pal.iceDk)
			shard(0.18, 0.3, 0.14, 0.1, 0.15, 0.42, A(rad(8), 0, 0), pal.ice)
			m.WorldPivot = F
			plant(m)
			return m
		end,
```

### 8.6 Landmark (an upright block, 0.92 x the old prop's box, turned by its yaw): by its `Look` attribute
Built in the collider's frame at its ground point, `F = CFrame.new(c.Position.X, Util.TrackY(c.Position.Z),
c.Position.Z) * c.CFrame.Rotation` (upright, with its yaw), sizes and offsets in shares of `L = c.Size`, then planted
(the prop it replaces was planted the same way, so the look's bottom meets the collider's). No draws.

How a look fills its box (shared A5). A Landmark collider is an invisible block as tall as the old prop, so a look
must fill it in height as well as in footprint, or a ball or a jumping egg hits an invisible wall: each look below
reaches at least 0.85 of `L.Y`, and every quarter of the box (split at its centre in X and Z) holds a part reaching at
least 0.45 `L.Y`. `w3 look fills` (13.3) proves it on the built map. After planting, a look's top may sit up to about
1 stud under the box's top (the look's downhill bottom edge and the collider's are both 0.15 under the slope, but
their lowest corners differ a little with the yaw): harmless, since nothing rolls or jumps that high over a
33-47-stud tower, and the A5 margin (0.85) covers it.

**`Deco_Snowman` boxes (two): a rock tower, never a figure (10 parts).** Four rock columns of different heights on a
broad foot, each with snow on its flat top, each leaning 2 degrees toward the box's middle (no two the same): a
frost-split tor, not a machined block. No Ball in it (no stacked balls), no hat, nothing on top that reads as a head;
the tallest column stands off-centre. With `L.Y` = 2.54 `L.X` a 2-degree lean moves a column's corners at most
0.035 `L.X` sideways.

| Part | Block size (x L.X, L.Y, L.Z) | Offset (x L.X, L.Y, L.Z) | Colour |
|---|---|---|---|
| Part | Block size (x L.X, L.Y, L.Z) | Offset (x L.X, L.Y, L.Z) | Lean | Colour |
|---|---|---|---|---|
| `SpireFoot` | 0.98, 0.26, 0.96 | (0, 0.13, 0) | - | `pal.rockDk` |
| `FootSnow` | 0.92, 0.025, 0.90 | (0, 0.2675, 0) | - | `pal.snow` |
| `Spire` | 0.60, 0.78, 0.56 | (-0.17, 0.59, 0.17) | `A(0, 0, rad(-2))` (top toward +x) | `pal.rock` |
| `Spire` | 0.48, 0.56, 0.52 | (0.22, 0.48, -0.20) | `A(rad(2), 0, 0)` (top toward +z) | `pal.rockDk` |
| `Spire` | 0.42, 0.36, 0.40 | (0.25, 0.38, 0.26) | `A(rad(-2), 0, 0)` (top toward -z) | `pal.stoneDk` (150, 162, 178) |
| `Spire` | 0.44, 0.40, 0.34 | (-0.26, 0.40, -0.29) | `A(0, 0, rad(-2))` (top toward +x) | `pal.rock` |
| `SpireSnow` x4 | column size + 0.02 in x and z, 0.025 tall | on each column's top, in the column's own frame (0.0125 over its top face) | the column's | `pal.snow` |

Every column's bottom is at 0.20 `L.Y`, inside the foot (top 0.26). Spans 0.98 x 0.96 of the box (0.94): the foot
sets them; the leaning columns reach at most x -0.505 and z -0.485 (`L.X` 18.4: 0.09 stud past the box, limit 0.4).
Quarters of the box and the part that fills each: (-x, +z) the tall column to 0.98 `L.Y`; (+x, -z) the second to
0.76; (+x, +z) the third to 0.56; (-x, -z) the fourth to 0.60 (this corner was empty from the foot to the top in the
first draft). For a 15 x 38 x 15 box the columns are about 9 x 30, 7 x 21, 6 x 14 and 6.6 x 15 on a foot 15 x 9.9.
Uphill ground under the box is up to about 3.9 studs higher than at its downhill edge, so the foot shows 6-8 studs
there; above it the columns fill every quarter to at least 0.56 `L.Y` (18-26 studs), well over a Large ball (13).

**`Deco_IceCrystal` box (one): a cluster of five ice crystals on a two-course rock (9 parts, 5 Glass).** Square
prisms, the middle one upright and the others leaning outward, seated in a snowy rock that fills the box to half its
height (the first draft's thin foot left most of the box as invisible air).

| Part | Size | Offset (x L.X, y L.Y, z L.Z) | Turn | Colour |
|---|---|---|---|---|
| `CrystalFoot` | 0.98 L.X x 0.24 L.Y x 0.96 L.Z | (0, 0.12, 0) | - | `pal.rock` |
| `FootSnow` | 0.92 L.X x 0.025 L.Y x 0.90 L.Z | (0, 0.2475, 0) | - | `pal.snow` |
| `CrystalRock` | 0.86 L.X x 0.24 L.Y x 0.84 L.Z | (0, 0.36, 0) | - | `pal.rockDk` |
| `RockSnow` | 0.80 L.X x 0.025 L.Y x 0.78 L.Z | (0, 0.4925, 0) | - | `pal.snow` |
| `Crystal` | 0.34 L.X x 0.62 L.Y x 0.34 L.X, Glass 0.2 | (0, 0.67, 0) | - | `pal.ice` |
| `Crystal` | 0.26 L.X x 0.50 L.Y x 0.26 L.X, Glass 0.15 | (0.20, 0.60, -0.12) | `A(0, 0, rad(-14))` | `pal.iceDk` |
| `Crystal` | 0.24 L.X x 0.44 L.Y x 0.24 L.X, Glass 0.2 | (-0.22, 0.56, 0.10) | `A(0, 0, rad(14))` | `pal.ice` |
| `Crystal` | 0.22 L.X x 0.36 L.Y x 0.22 L.X, Glass 0.15 | (0.06, 0.52, 0.28) | `A(rad(12), 0, 0)` | `pal.iceDk` |
| `Crystal` | 0.20 L.X x 0.32 L.Y x 0.20 L.X, Glass 0.2 | (-0.04, 0.50, -0.30) | `A(rad(-12), 0, 0)` | `pal.ice` |

The rock fills the box from 0 to 0.48 `L.Y` (its snow to 0.505) across 0.86 x 0.84 of it, so all four quarters hold a
part reaching 0.48 (A5 wants 0.45). Every crystal's bottom is at 0.33-0.36 `L.Y`, seated in the upper course
(0.24-0.48); the tallest reaches 0.98 `L.Y`. With this box's shape (L.Y = 1.86 L.X, L.Z = 1.14 L.X) the leaning
crystals reach at most 0.44 L.X in x and 0.44 L.Z in z; the foot sets the spans, 0.98 x 0.96 (0.94).

**`Deco_Igloo` box (one): an igloo of snow courses (10 parts).** Five rings of snow blocks getting smaller upward (flat
Cylinders, alternating pure and shaded snow, so the courses show), a short tunnel with a round roof, a dark doorway.

| Part | Size | Offset (x L.X, y L.Y, z L.Z) | Colour |
|---|---|---|---|
| `IglooCourse` | Cylinder upright, 0.24 L.Y tall, 0.98 L.X across | (0, 0.12, -0.09) | `pal.snow` |
| `IglooCourse` | 0.22 L.Y tall, 0.90 L.X across | (0, 0.35, -0.09) | `X3.snowSh` |
| `IglooCourse` | 0.20 L.Y tall, 0.76 L.X across | (0, 0.56, -0.09) | `pal.snow` |
| `IglooCourse` | 0.17 L.Y tall, 0.56 L.X across | (0, 0.745, -0.09) | `X3.snowSh` |
| `IglooCourse` | 0.12 L.Y tall, 0.30 L.X across | (0, 0.89, -0.09) | `pal.snow` |
| `IglooTunnel` | Block 0.46 L.X x 0.40 L.Y x 0.32 L.Z | (0, 0.20, 0.33) | `X3.snowSh` |
| `IglooTunnelTop` | Cylinder along z: 0.32 L.Z long, 0.46 L.X across (turn `A(0, rad(90), 0)`) | (0, 0.40, 0.33) | `X3.snowSh` |
| `IglooDoor` | Block 0.26 L.X x 0.30 L.Y x 0.04 L.Z | (0, 0.15, 0.49) | `X3.cave` (52, 64, 82) |
| `IglooDrift` x2 | Block 0.26 L.X x 0.36 L.Y x 0.18 L.Z | (+-0.36, 0.18, 0.40) | `pal.snow` |

Spans: x 0.98 L.X; z from the dome's back (-0.09 L.Z - 0.49 L.X = -0.50 L.Z, as L.Z = 1.2 L.X) to the door (0.51
L.Z): 0.99 of the box. The two drifts fill the front corners beside the tunnel (x 0.23-0.49, z 0.31-0.49), which the
courses (they end at z 0.318) left open from the ground up. A5: the top course reaches 0.95 `L.Y`; the third course
(0.46-0.66 `L.Y`, 0.76 `L.X` across) reaches into all four quarters.

```lua
		Landmark = function(c, ro, rl) -- fills the old prop's box with a piece of the snow world, by its Look (section 8.6)
			local L, look = c.Size, c:GetAttribute("Look")
			local F = CFrame.new(c.Position.X, Util.TrackY(c.Position.Z), c.Position.Z) * c.CFrame.Rotation
			local m = Instance.new("Model")
			local function box(name, sx, sy, sz, x, y, z, colour)
				return bit(m, F, { Name = name, Size = V(sx * L.X, sy * L.Y, sz * L.Z), Color = colour }, x * L.X, y * L.Y, z * L.Z)
			end
			if look == "Deco_IceCrystal" then
				box("CrystalFoot", 0.98, 0.24, 0.96, 0, 0.12, 0, pal.rock)
				box("FootSnow", 0.92, 0.025, 0.9, 0, 0.2475, 0, pal.snow)
				box("CrystalRock", 0.86, 0.24, 0.84, 0, 0.36, 0, pal.rockDk)
				box("RockSnow", 0.8, 0.025, 0.78, 0, 0.4925, 0, pal.snow)
				for _, q in ipairs({ -- across (x L.X), tall (x L.Y), x, y, z, turn, colour
					{ 0.34, 0.62, 0, 0.67, 0, CFrame.identity, pal.ice }, { 0.26, 0.5, 0.2, 0.6, -0.12, A(0, 0, rad(-14)), pal.iceDk },
					{ 0.24, 0.44, -0.22, 0.56, 0.1, A(0, 0, rad(14)), pal.ice }, { 0.22, 0.36, 0.06, 0.52, 0.28, A(rad(12), 0, 0), pal.iceDk },
					{ 0.2, 0.32, -0.04, 0.5, -0.3, A(rad(-12), 0, 0), pal.ice } }) do
					bit(m, F, { Name = "Crystal", Size = V(q[1] * L.X, q[2] * L.Y, q[1] * L.X), Color = q[7], Material = GLASS,
						Transparency = q[7] == pal.ice and 0.2 or 0.15 }, q[3] * L.X, q[4] * L.Y, q[5] * L.Z, q[6])
				end
			elseif look == "Deco_Igloo" then
				for i, q in ipairs({ { 0.98, 0.24, 0.12 }, { 0.9, 0.22, 0.35 }, { 0.76, 0.2, 0.56 }, { 0.56, 0.17, 0.745 }, { 0.3, 0.12, 0.89 } }) do
					bit(m, F, { Name = "IglooCourse", Shape = CYL, Size = V(q[2] * L.Y, q[1] * L.X, q[1] * L.X), Color = i % 2 == 1 and pal.snow or X3.snowSh },
						0, q[3] * L.Y, -0.09 * L.Z, UP)
				end
				box("IglooTunnel", 0.46, 0.4, 0.32, 0, 0.2, 0.33, X3.snowSh)
				bit(m, F, { Name = "IglooTunnelTop", Shape = CYL, Size = V(0.32 * L.Z, 0.46 * L.X, 0.46 * L.X), Color = X3.snowSh },
					0, 0.4 * L.Y, 0.33 * L.Z, A(0, rad(90), 0))
				box("IglooDoor", 0.26, 0.3, 0.04, 0, 0.15, 0.49, X3.cave)
				for _, e in ipairs({ -1, 1 }) do box("IglooDrift", 0.26, 0.36, 0.18, e * 0.36, 0.18, 0.4, pal.snow) end
			else -- Deco_Snowman (and any other prop): a rock tower of four leaning columns on a broad foot
				box("SpireFoot", 0.98, 0.26, 0.96, 0, 0.13, 0, pal.rockDk)
				box("FootSnow", 0.92, 0.025, 0.9, 0, 0.2675, 0, pal.snow)
				local L2 = rad(2)
				for _, q in ipairs({ { 0.6, 0.78, 0.56, -0.17, 0.59, 0.17, pal.rock, A(0, 0, -L2) }, { 0.48, 0.56, 0.52, 0.22, 0.48, -0.2, pal.rockDk, A(L2, 0, 0) },
					{ 0.42, 0.36, 0.4, 0.25, 0.38, 0.26, pal.stoneDk, A(-L2, 0, 0) }, { 0.44, 0.4, 0.34, -0.26, 0.4, -0.29, pal.rock, A(0, 0, -L2) } }) do
					local col = bit(m, F, { Name = "Spire", Size = V(q[1] * L.X, q[2] * L.Y, q[3] * L.Z), Color = q[7] }, q[4] * L.X, q[5] * L.Y, q[6] * L.Z, q[8])
					bit(m, col.CFrame, { Name = "SpireSnow", Size = V((q[1] + 0.02) * L.X, 0.025 * L.Y, (q[3] + 0.02) * L.Z), Color = pal.snow }, 0, (q[2] / 2 + 0.0125) * L.Y, 0)
				end
			end
			m.WorldPivot = F
			plant(m)
			return m
		end,
```

(`bit` returns the part `deco` made, so each column's snow is placed in the column's own leaned frame.) A Ball
`Landmark` collider appears only when a prop was not imported (map.luau `builders.Landmark`, its `else`: a plain
`stone` of size s); the whole build then differs from today's anyway. It takes the tower in its s x s x s box (which
fills it: tallest column 0.98, every quarter >= 0.56), the footing rule gives it `c.Size.X` square (A4), and
`w3 landmark look` skips Ball colliders as world 1's check does.

### 8.7 IceBlock (a visible Glass cube s = 9-12, sliding across the path): ice with a snow cap and icicles (5 parts)
The collider keeps its Material (Glass) and Transparency (0.15) and stays visible; its Color changes from
(165, 220, 255) to `pal.iceDk` (160, 196, 220): a calmer, greyer ice that still reads clearly on the white path (a
collider's Color is a look property, shared 2.2 rule 5). The look rides on it (welded by `Plaza.looks`; nothing in it
is `Lively`), in the collider's frame `f = c.CFrame` (= its `BaseCF` at build time; X across the path, Y the slope's
normal, Z downhill). No draws.

| Part | Block size | Offset in the collider's frame | Colour |
|---|---|---|---|
| `IceSnow` | (s + 0.4) x 1.0 x (s + 0.4) | (0, s/2 + 0.4, 0): the cap, 0.2 over each edge, 0.1 into the top | `pal.snow` |
| `IceSnow` | (s - 1.6) x 0.6 x (s - 2.2) | (0.3, s/2 + 1.2, -0.2): a softer drift on the cap | `pal.snow` |
| `IceDrip` x3 | 0.45 x h x 0.45, h = 1.4, 2.1, 1.1 | (-0.30 s, 0.05 s, 0.32 s) across; y = s/2 - h/2; z = s/2 + 0.05: hanging on the downhill face, seen by players walking up | `pal.ice` |

```lua
		IceBlock = function(c, ro, rl) -- muted ice with a snow cap and three icicles; welded on by Plaza.looks (section 8.7)
			local s, f = c.Size.X, c.CFrame
			c.Color = pal.iceDk
			local m = Instance.new("Model")
			bit(m, f, { Name = "IceSnow", Size = V(s + 0.4, 1, s + 0.4), Color = pal.snow }, 0, s / 2 + 0.4, 0)
			bit(m, f, { Name = "IceSnow", Size = V(s - 1.6, 0.6, s - 2.2), Color = pal.snow }, 0.3, s / 2 + 1.2, -0.2)
			for _, q in ipairs({ { -0.3, 1.4 }, { 0.05, 2.1 }, { 0.32, 1.1 } }) do
				bit(m, f, { Name = "IceDrip", Size = V(0.45, q[2], 0.45), Color = pal.ice }, q[1] * s, s / 2 - q[2] / 2, s / 2 + 0.05)
			end
			m.WorldPivot = f
			return m
		end,
```

The look reaches x = +-(s/2 + 0.2) and rides with the block to |x| 93.2 at the ends of its sweep: an obstacle's own
look (shared 4.0 exception (a)).

### 8.8 Footing, cover and the ice tracks
- Footing (shared `Plaza.footing`): one `Footing` slab, 0.3 thick, (w + 2.5) x (d + 2.5), `pal.patch` (206, 219, 234),
  trodden snow a shade darker and bluer than the floor (235, 245, 255), under every standing obstacle: rocks (s x s),
  trees (the trunk, 3 s x 3 s, from `plant`), the giant (s x s) and the landmarks (their foot, about 0.98 L.X x
  0.96 L.Z, from `plant`). Logs get none.
- Cover: `kit.coverCount = 2`, `kit.cover(at, ro)`: a low snow drift of 2 parts, both named `Cover`, direct children
  of `Map/Track/Obstacles`. On the white path they are quiet; they bank snow against the stone, as snow does.

| Part | Shape, size | Where (`at`, a frame on the slope) | Colour |
|---|---|---|---|
| `Cover` | Cylinder disc, 0.5 thick, 2.8 across, lying on the slope | `at * CFrame.new(0, 0.2, 0) * UP` (from 0.05 under to 0.45 over the slope) | `X3.snowSh` |
| `Cover` | Ball 1.6 | `at * CFrame.new(ro(-0.3, 0.3), 0.35, ro(-0.3, 0.3))` (top 1.15 over the slope) | `pal.snow` |

  Inside a 1.6-radius circle round `at` (the disc reaches 1.4, the lump 1.1), 1.15 tall (limits 1.6 and 2.2).

```lua
		cover = function(at, ro) -- a low snow drift: a disc and a soft lump on it (section 8.8)
			bit(obstacles, at, { Name = "Cover", Shape = CYL, Size = V(0.5, 2.8, 2.8), Color = X3.snowSh }, 0, 0.2, 0, UP)
			bit(obstacles, at, { Name = "Cover", Shape = BALL, Size = V(1.6, 1.6, 1.6), Color = pal.snow }, ro:NextNumber(-0.3, 0.3), 0.35, ro:NextNumber(-0.3, 0.3))
		end,
```

- Ice tracks (shared): under each IceBlock one `SweepTrack` 188 x 0.3 x 14, Glass, `pal.ice` (200, 226, 240),
  across the path at its row (z -831 and -735), its top 0.2 over the slope. World 3 wants Transparency 0.25 on it
  (as the old track), so the snow shows through the ice a little. The shared track takes no kit field for it, so it is
  a world extra (no draws; fourth in the extras, after the odds snow):

```lua
		for _, d in ipairs(obstacles:GetChildren()) do
			if d.Name == "SweepTrack" and Util.WorldAt(d.Position) == k then d.Transparency = 0.25 end
		end
```

  `w3 ice track` checks it.
- No pebbles.

Obstacle parts in zone 3: Rock 8 (look 3, footing 1, 2 drifts of 2), Tree 11, Log 5, Giant 12, rock tower 15,
crystal cluster 14, igloo 15, IceBlock 6 (look 5, track 1). With the 7 singles unknown (Rock, Log or Tree): 35 to 77
for them; 59 for the four landmarks; 12 for the giant; 12 for the ice. In all 118-160, about 136 expected (cap 222
for this collider mix at worst, shared 6).

## 9. The canyon walls: feature, strata, ledges, wall grass, the cascade, the two builds

`Plaza.walls(3, kit, rw, rl)` (shared 4.9) does, in this order: the two builds, the cascade, the features.

### 9.1 What stays and what goes
| Piece | World 3 |
|---|---|
| `Cliff` chunks (colliders), tinted toward Soil (120, 140, 170) | unchanged (gameplay, drng) |
| `WallGrass` slabs (235, 245, 255), `WallGrassEdge` tongues | unchanged: the snow on the wall tops |
| `Strata`: bands at 12, 27, 46 over the ground in (215, 235, 250), (150, 180, 210), (240, 248, 255) | kept as built (the strip skips them; colours frozen in `Config.Themes[3].Wall.Bands`) |
| `Crystals` feature (about 28 per area: 3-5 Glass `WallCrystal` prisms and a `WallFrost` patch each) | removed; one `kit.feature` every 48 studs per wall instead (9.2) |
| `WallLedge`, `WallLedgeTop`, `WallLedgeTuft` (about 15 floating snow shelves) | removed, none come back |
| Two `Frozen` cascades (one per wall near z -770) | one, on the right wall at z -808 (9.3) |
| Eight builds (4 `IceCave`, 4 `FrozenBrainrot`) | two: a calm `IceCave` on the ground, a `CrystalNiche` up the face (9.4) |

### 9.2 The feature: frost on the rock, high up (`kit.feature`, at most 5 parts)
Two kinds alternate by the kit's counter (odd calls an icicle shelf, even calls frost crystals). Both sit 34-56 studs
over the ground, above the roll zone and above egg and player height; every part is stuck to the rock by `on.stick`
(so it goes under `design`), and none is Glass (the Glass budget goes to the big ice pieces).

**Icicle shelf** (5 parts): a lip of snow on the rock, four icicles under it.
- `FrostShelf`: Block (rw(6, 9) along the wall) x 0.8 x 1.6 (out of the rock), `pal.snow`, at height g + rw(36, 52),
  0.7 out (it spans 0.1 into the rock to 1.5 out).
- `Icicle` x4: Block 0.55 x rw(1.4, 3.4) x 0.55, `pal.ice` (200, 226, 240), hanging from 0.4 under the shelf's middle,
  0.9 out, spread along it at (i - 2.5) x len / 4.2. Their lowest point is at least g + 32.2 over the ground.

**Frost crystals** (4 parts): three short pale crystals jutting from a frost patch.
- `FrostPatch`: Block rw(5, 8) x rw(2.4, 3.6) x 0.3, `X3.frost` (226, 236, 246), at height g + rw(38, 56), 0.05 out.
- `FrostCrystal` x3: Block sz x sz x len (sz = rw(0.9, 1.4), len = rw(2.4, 4.2)), the middle one `pal.iceDk`, the
  others `pal.ice`, each at (d + rw(-2, 2), y + rw(-1.4, 1.4)), turned `A(rad(rw(-25, 30)), rad(rw(-25, 25)), 0)` and
  pushed out along its length so 0.5 of it is in the rock (as the old crystals, shorter and fewer). Its lowest corner
  stays above g + 33.8.

Any piece whose centre would land nearer the path than |x| 89.5 (a rare jutting rock) is left out, so the old check
`wall design hugs the cliffs` (|x| >= 89) always holds; the draws are made either way, so nothing after it moves.

```lua
		feature = function(on, d, g, top, rw, rl) -- frost high on the rock: an icicle shelf or three frost crystals, by turns (9.2)
			kit.featureN += 1
			local made = {}
			local function stick(props, dd, y, out, extra)
				local p = on.stick(props, dd, y, out, extra)
				if p then table.insert(made, p) end
			end
			if kit.featureN % 2 == 1 then
				local y, len = g + rw:NextNumber(36, 52), rw:NextNumber(6, 9)
				stick({ Name = "FrostShelf", Size = V(len, 0.8, 1.6), Color = pal.snow }, d, y, 0.7)
				for i = 1, 4 do
					local h = rw:NextNumber(1.4, 3.4)
					stick({ Name = "Icicle", Size = V(0.55, h, 0.55), Color = pal.ice }, d + (i - 2.5) * len / 4.2, y - 0.4 - h / 2, 0.9)
				end
			else
				local y = g + rw:NextNumber(38, 56)
				stick({ Name = "FrostPatch", Size = V(rw:NextNumber(5, 8), rw:NextNumber(2.4, 3.6), 0.3), Color = X3.frost }, d, y, 0.05)
				for i = 1, 3 do
					local len, sz = rw:NextNumber(2.4, 4.2), rw:NextNumber(0.9, 1.4)
					stick({ Name = "FrostCrystal", Size = V(sz, sz, len), Color = i == 2 and pal.iceDk or pal.ice }, d + rw:NextNumber(-2, 2),
						y + rw:NextNumber(-1.4, 1.4), 0, A(rad(rw:NextNumber(-25, 30)), rad(rw:NextNumber(-25, 25)), 0) * CFrame.new(0, 0, -len / 2 + 0.5))
				end
			end
			for _, p in ipairs(made) do
				if math.abs(p.Position.X) < 89.5 then p:Destroy() end
			end
		end,
```

Spots: on each canyon wall's stretch of zone 3 (280 long) from 20 studs in, every 48 x rw(0.85, 1.15), to 20 short
of its end: 5-6 per wall, 10-12 in the area; skipped within 14 (in z) of the fall's sheet and within W/2 + 6 = 16 of
each build on its wall, so about 9-10 remain (about 45 parts).

### 9.3 The cascade: one frozen fall on the right wall
`kit.cascade = { side = 1, z = -808, style = "Frozen", water = pal.water, rim = pal.rim }`. `Plaza.walls` calls the
old `cascade(on, on.d(-808), Util.TrackY(-808), wallHeight(-808), w, rw)` on segment 4 (d = 738, g = 158.14,
top = 228.14) with `w = { Cascade = "Frozen", CascadeColor = (196, 226, 240), Bands = { rim, rim, rim } }`.

What it builds (30 parts, no sound, no particles, as today's Frozen falls): a Glass `CascadeSheet` (196, 226, 240),
Transparency 0.1, 8-11 wide, from the pool up over the lip; a Glass `CascadeSpout` running 6 studs over the wall-top
snow; 6 Neon `FallStreak`s (255, 255, 255), Transparency 0.5, sliding down slowly (3 studs/s: glints on ice); a Glass
`CascadePool` disc of radius r = 7-8.5 in (130, 172, 224) (the water colour lerped 40% toward (30, 90, 200)),
Transparency 0.1, lying 0.4 over the slope; 14 `PoolRim` stones in `pal.rim` (150, 158, 170), lowered by
`Plaza.walls` to 0.36-0.6 thick so each tops out at most 0.5 over the slope; 2 Neon `PoolRipple`s; 5 Glass
`PoolSplash` ice cubes (215, 245, 255) at the sheet's foot (|x| about 90-93). Neon 8, Glass 8. The pool's lerped blue
(saturation 0.42) is the loudest colour in the zone, so the world extras set it to `X3.pool` (178, 206, 230),
saturation 0.23: pale ice-water. No draw, no new part; the pool's size, place and Glass stay, and `plaza cascade`
reads only its size and place. (A recolour of a kept effect's part, in the spirit of shared A3, which names the
streaks and ripples; the pool is the same kind of look part.) Last in the extras:

```lua
		for _, m in ipairs(design:GetChildren()) do -- (design = WallDesign, map.luau 1318)
			if m.Name == "Cascade" and Util.WorldAt(m:GetPivot().Position) == k then
				for _, p in ipairs(m:GetDescendants()) do if p.Name == "CascadePool" then p.Color = X3.pool end end
			end
		end
``` The sheet stands
16.8-21 in from the wall's line (|x| 89-93.2); the pool's centre lands about 86.7-88.2 out, its rim reaching about
x 76.

Why z = -808 (the shared picking rule: no collider box within 16 studs of (85.5, c.z), no slider row within 19 in z,
no egg within 21; the middle half of the zone; 30+ from the builds on its wall):
- the slider rows are 23 (-831) and 73 (-735) away (the pool check wants r + 10.5 <= 19);
- the nearest right-hand colliders: the ice-crystal landmark at about (69.6 +- 4, -767), whose box (at most 16.1 x
  18.4, any yaw) stays 28.8 away; row -799's lane-4 single at x <= 38.8 (a log there reaches x 58 at most), 27 away;
- the ice cave on the same wall is 56 away (44 from its search spot nearest the fall, -764; 30 needed); the known Large egg
  (2, -808.1) is 83.5 away;
- the right-hand wall top at z -793.1 keeps its firs 2.6 clear of the spout (section 7).

On the left wall only lanes 1-2 carry colliders, but the `wall` view looks at the right wall near z -800, where the
before-shot shows a fall: keeping the fall there lets that pair compare like with like.

Fallbacks, in order, if `plaza cascade` fails (an egg within r + 9 of the pool, which only the build can show): right
at z -812, then left (side = -1) at z -710, then left at z -704. Each meets the rules above: right -812 is 19 from
the slider row -831 and 48 from the cave's nearest spot (-764), row -799's lane-4 single stays 28 away, and the spout
(-812 +- 5.5) keeps 6.6 clear of wall top 3's firs (they end at -799.9); left -710 and -704 are 25 and 31 from the
slider row -735, 63 and 69 from the niche's nearest search spot (-773), and in the middle half; the left colliders
there are lane-2 singles (x -34.8 +- 4, a log reaching x -56.8 at most, 28 from x -85.5) and row -671's lane-1 single
(33 or more in z; a lane-1 log can come about 15.4 from the spout, just under the 16-stud picking guide, so the hard check is `plaza cascade`'s r + 4 test). (Right -800 fails: its spout would run into wall top 3's firs at -793.1. Left -783 .. -800, the
first draft's, now meet the niche.) If all three fail too, shared A6: before building, record the six egg positions
of `Map/Eggs/World3` (print `e.Name, e:GetPivot().Position` for each); pick a new `c.z` in the middle half by 4.9's
numbers from those positions (no egg within 21 XZ of (side x 85.5, c.z), no slider row within 19, no collider box
within 16, 30+ from the builds on its side), and say so in the ledger. Change `kit.cascade`, rebuild, and recount the
crowding windows (6.2); record the change in the report.

The pool lies flat at the right wall's foot; nooks within r + 4 of it move (shared 4.5): spot 4 (-787.5) is skipped
and spot 6 (-857.5) is 43.5 or more from the pool, so no built nook moves.

### 9.4 The two wall builds
`kit.builds` (shared 4.9; `Plaza.wallBuild` draws at full size, the slab `BuildRock` (W + 2) x (H + 1 - foot) x 8 in
the hit rock's colour, foot = -3 on the ground and -7 up the face; `b.put` with `At`, `Turn`, full-size `Size`;
`b.at`, `b.span`, `b.floor` and `b.m` as the old ones). Build coordinates: x along the wall, y up from the build's
foot P, z out of the rock (z = 0 is the slab's front). On the right wall +x runs uphill (-z), on the left downhill
(+z), so ground pieces use `b.floor(x)`.

Both draw functions share this helper (inside each `draw`, or once as a kit field):

```lua
			local function put(name, sx, sy, sz, x, y, z, colour, extra) -- a piece at (x, y, z), size sx x sy x sz
				local props = { Name = name, Size = V(sx, sy, sz), At = V(x, y, z), Color = colour }
				for key, v in pairs(extra or {}) do props[key] = v end
				return b.put(props)
			end
```

#### 9.4.1 `IceCave`: the ground build (right wall, z -752, W 20, H 16, up 0, out 3.2)
The old ice cave, calmed: a dark opening framed in rough stone under a lintel of ice and a cap of snow, three
icicles, snow drifted at its foot, and one small warm lantern instead of the 6.3 x 6.9 Neon cyan glow. 24 parts with
the slab; 2 Glass, 1 Neon, 1 glow.

| Part | Size (x, y, z) | At (x, y, z) | Colour / material |
|---|---|---|---|
| `BuildRock` (by `wallBuild`) | 22 x 20 x 8 | (0, 7, -4) | the hit rock's colour |
| `CaveOpening` | 8 x 10 x 0.4 | (0, 4, 0.2) | `X3.cave` (52, 64, 82) |
| `CaveShade` | 6 x 7.6 x 0.3 | (0, 3.4, 0.45) | `X3.caveDk` (38, 46, 60) |
| `CaveStone` | 2.6 x 5.2 x 2.2 | (-5.4, 0.8, 1.0) | `pal.rock` |
| `CaveStone` | 2.2 x 3.4 x 2.0 | (-5.2, 5.0, 0.9) | `pal.rockDk` |
| `CaveStone` | 2.4 x 2.4 x 1.8 | (-4.8, 8.0, 0.9) | `pal.rock` |
| `CaveStone` | 2.8 x 5.6 x 2.2 | (5.5, 1.0, 1.0) | `pal.rockDk` |
| `CaveStone` | 2.2 x 3.0 x 2.0 | (5.2, 5.2, 0.9) | `pal.rock` |
| `CaveStone` | 2.4 x 2.4 x 1.8 | (4.8, 8.0, 0.9) | `pal.rockDk` |
| `IceLintel` | 5.6 x 2.0 x 2.0, Glass 0.15 | (-1.4, 9.6, 1.0) | `pal.ice` |
| `IceLintel` | 5.2 x 2.2 x 2.0, Glass 0.15 | (2.6, 9.7, 1.0) | `pal.iceDk` |
| `SnowCap` | 14 x 1.2 x 2.8 | (0, 11.2, 1.0) | `pal.snow` |
| `SnowCap` | 9 x 0.9 x 2.2 | (-1, 12.2, 0.6) | `X3.snowSh` |
| `Icicle` x3 | 0.5 x h x 0.5, h = 1.6, 2.4, 1.2 | x = -2.2, 0.4, 2.8; y = 8.6 - h/2; z 1.6 | `pal.ice` |
| `Drift` | 5 x 0.8 x 3 | (-5.6, floor(-5.6) + 0.3, 1.6) | `pal.snow` |
| `Drift` | 4.4 x 0.7 x 2.6 | (5.8, floor(5.8) + 0.25, 1.5) | `pal.snow` |
| `Drift` | 3 x 0.5 x 2 | (0, floor(0) + 0.15, 1.4) | `X3.snowSh` (the threshold) |
| `LampArm` | 0.25 x 0.25 x 1.6 | (7.6, 7.6, 1.0) | `pal.metal` |
| `LampChain` | 0.15 x 0.5 x 0.15 | (7.6, 7.25, 1.7) | `pal.metal` |
| `LampCap` | 0.9 x 0.25 x 0.9 | (7.6, 6.88, 1.7) | `pal.metal` |
| `CaveLamp` | 0.7 x 1.0 x 0.7, Neon | (7.6, 6.25, 1.7) | `pal.glow` (255, 244, 214); `glow(p, 5, 0.3, kit.rl)` |
| `LampFoot` | 0.8 x 0.2 x 0.8 | (7.6, 5.65, 1.7) | `pal.metal` |

The lowest stones reach down to y -1.8, below the ground at either end (b.floor is at most +-1.5 within x +-7), so
nothing floats on the downhill side. The opening's bottom (-1) is hidden by the ground uphill and the threshold drift.
Outermost face: the left drift at z 3.1 (out = 3.2), so every front face is at |x| >= 95.3 (shared reach line).

```lua
			draw = function(b) -- 9.4.1
				<put helper>
				put("CaveOpening", 8, 10, 0.4, 0, 4, 0.2, X3.cave)
				put("CaveShade", 6, 7.6, 0.3, 0, 3.4, 0.45, X3.caveDk)
				for _, q in ipairs({ { 2.6, 5.2, 2.2, -5.4, 0.8, 1.0, pal.rock }, { 2.2, 3.4, 2.0, -5.2, 5.0, 0.9, pal.rockDk },
					{ 2.4, 2.4, 1.8, -4.8, 8.0, 0.9, pal.rock }, { 2.8, 5.6, 2.2, 5.5, 1.0, 1.0, pal.rockDk },
					{ 2.2, 3.0, 2.0, 5.2, 5.2, 0.9, pal.rock }, { 2.4, 2.4, 1.8, 4.8, 8.0, 0.9, pal.rockDk } }) do
					put("CaveStone", q[1], q[2], q[3], q[4], q[5], q[6], q[7])
				end
				put("IceLintel", 5.6, 2, 2, -1.4, 9.6, 1, pal.ice, { Material = GLASS, Transparency = 0.15 })
				put("IceLintel", 5.2, 2.2, 2, 2.6, 9.7, 1, pal.iceDk, { Material = GLASS, Transparency = 0.15 })
				put("SnowCap", 14, 1.2, 2.8, 0, 11.2, 1, pal.snow)
				put("SnowCap", 9, 0.9, 2.2, -1, 12.2, 0.6, X3.snowSh)
				for _, q in ipairs({ { -2.2, 1.6 }, { 0.4, 2.4 }, { 2.8, 1.2 } }) do put("Icicle", 0.5, q[2], 0.5, q[1], 8.6 - q[2] / 2, 1.6, pal.ice) end
				put("Drift", 5, 0.8, 3, -5.6, b.floor(-5.6) + 0.3, 1.6, pal.snow)
				put("Drift", 4.4, 0.7, 2.6, 5.8, b.floor(5.8) + 0.25, 1.5, pal.snow)
				put("Drift", 3, 0.5, 2, 0, b.floor(0) + 0.15, 1.4, X3.snowSh)
				put("LampArm", 0.25, 0.25, 1.6, 7.6, 7.6, 1, pal.metal)
				put("LampChain", 0.15, 0.5, 0.15, 7.6, 7.25, 1.7, pal.metal)
				put("LampCap", 0.9, 0.25, 0.9, 7.6, 6.88, 1.7, pal.metal)
				glow(put("CaveLamp", 0.7, 1, 0.7, 7.6, 6.25, 1.7, pal.glow, { Material = NEON }), 5, 0.3, kit.rl)
				put("LampFoot", 0.8, 0.2, 0.8, 7.6, 5.65, 1.7, pal.metal)
			end,
```

Where (moved from -668, plaza #1: the gate end held 8-9 pieces per 100 studs and the middle 3): z -752 is in the
downhill half, 122 from the gate (avoid needs W/2 + 6 = 16), 56 from the fall on the same wall (W/2 + 14 = 24). The
spot search (+-6, +-12) stays within -740..-764, all in the downhill half (to -770) and all clear of `avoid`. In front of it: row -735's ice block sweeps out to |x| 93.2
(look included) at z -735 +- 6.2 (to -741.2), and its `SweepTrack` ends at |x| 94; the cave's faces are at |x| >= 95.3
and its slab at its own z spans -741..-763, so the block slides up beside the cave's downhill frame with 2 studs to
spare and never into it (nothing in the build is a collider). Row -767's lane-5 ice-crystal landmark (x 69.6 +- 4, box
at most 16.1 x 18.4 at any yaw) stays at |x| <= 85.8, 9.5 short of the cave's front. No nook stands within 14 of it on
the right wall (spot 2 at -723.5 at most is 16.5 from -740), and spot 3 across the path is skipped (6.2).

#### 9.4.2 `CrystalNiche`: the face build (left wall, z -785, W 20, H 16, up 41, out 4)
Replaces `FrozenBrainrot` (a brainrot character frozen in a Glass block: a creature). A shallow, uneven hollow in the
rock high on the face: a snowy sill holding a low, wide spread of five ice crystals and a dwarf fir, under two offset
rock overhangs with four icicles, one rough rock lump at its uphill end. No twin jambs, no centred lintel, no tall
figure in the middle: the tallest crystal stands off-centre and leans, so it reads as rock and ice, not as a framed
display or a shrine. It carries the zone's "crystal walls" in one calm place instead of 140 prisms. 24 parts with the
slab; 5 Glass; the fir sways.

`up` = 41, not 30: `Plaza.wallBuild`'s slab reaches 7 under the build's foot and runs W + 2 = 22 along the slope,
whose ground is 2.36 higher at the slab's uphill end. With up 41 the slab's lowest corner is 31.6 over the ground
there (30.9 square to the slope), so no part of the build enters the roll zone even where the rock juts to |x| 93.
The build spans 34-57 over the ground (the wall is 70 tall).

On the left wall build x runs downhill (+z), so x > 0 is the downhill end.

| Part | Size (x, y, z) | At (x, y, z) | Colour / material |
|---|---|---|---|
| `BuildRock` (by `wallBuild`) | 22 x 24 x 8 | (0, 5, -4) | the hit rock's colour |
| `NicheBack` | 9 x 6 x 0.4 | (2.0, 5.6, 0.2) | `X3.niche` (96, 108, 126): a small shade behind the two tallest crystals |
| `Sill` | 18 x 1.4 x 3.6 | (0, 1.2, 1.8) | `pal.rockDk` |
| `SillSnow` | 18.4 x 0.6 x 3.8 | (0, 2.1, 1.9) | `pal.snow` |
| `SillRock` | 12 x 2.6 x 2.6 | (0, -0.7, 1.3) | `pal.rock` |
| `SillRock` | 7 x 2.4 x 1.6 | (0.5, -3.0, 0.8) | `pal.rockDk` |
| `NicheRock` | 2.4 x 6 x 2.2 | (8.6, 5.0, 1.1) | `pal.rockDk` (one rough lump on the sill, x 7.4-9.8) |
| `Overhang` | 12 x 2.2 x 3.4 | (-3.5, 13.9, 1.7) | `pal.rock` |
| `Overhang` | 9 x 1.8 x 3.0 | (5.0, 13.1, 1.5) | `pal.rockDk` (lower and shallower: the brow steps down) |
| `OverhangSnow` | 12.4 x 0.8 x 3.6 | (-3.5, 15.3, 1.8) | `pal.snow` |
| `OverhangSnow` | 9.4 x 0.7 x 3.2 | (5.0, 14.35, 1.6) | `X3.snowSh` |
| `NicheCrystal` | 1.8 x 7.4 x 1.8, Glass 0.2 | (4.0, 5.84, 2.0), `Turn = A(0, 0, rad(10))` | `pal.ice` |
| `NicheCrystal` | 1.4 x 5.6 x 1.4, Glass 0.15 | (1.6, 4.80, 1.9), `A(0, 0, rad(22))` | `pal.iceDk` |
| `NicheCrystal` | 1.3 x 4.6 x 1.3, Glass 0.2 | (6.0, 4.41, 2.1), `A(0, 0, rad(-16))` | `pal.ice` |
| `NicheCrystal` | 1.1 x 3.4 x 1.1, Glass 0.15 | (-1.0, 3.75, 2.3), `A(0, 0, rad(24))` | `pal.iceDk` |
| `NicheCrystal` | 1.0 x 2.8 x 1.0, Glass 0.2 | (-3.4, 3.41, 2.4), `A(0, 0, rad(30))` | `pal.ice` |
| `Icicle` x4 | 0.5 x h x 0.5, h = 2.2, 1.6, 2.6, 1.4 | x = -7.4, -4.6, -1.4 (under the first overhang, from y 12.8), 6.8 (under the second, from 12.2); y = top - h/2; z 2.9 | `pal.ice` |
| `Fir` (dwarf, 4 parts) | h = 5 | foot `b.at(-7.0, 2.4, 1.8)` | section 6.1; Sway 0.04 rad, 6 s |

Every crystal's bottom centre is at y 2.2, in the sill's snow (1.8-2.4); with the leans its bottom corners are at
1.94-2.45. Tops: 9.5 (the tallest, its top at x 3.4), 7.4, 6.6, 5.3, 4.6, so the spread is low and wide (x -4.5 to
7.3). The fir's lowest tier (x -9.1 to -4.9) clears the last crystal's top corner (x -4.5) and the icicle over it
ends at y 10.6, 3.2 over the fir's tip. Outermost face: the sill's snow at z 3.8 (out = 4). Width +-9.8 (W/2 = 10),
height to 15.7.

```lua
			draw = function(b) -- 9.4.2
				<put helper>
				put("NicheBack", 9, 6, 0.4, 2, 5.6, 0.2, X3.niche)
				put("Sill", 18, 1.4, 3.6, 0, 1.2, 1.8, pal.rockDk)
				put("SillSnow", 18.4, 0.6, 3.8, 0, 2.1, 1.9, pal.snow)
				put("SillRock", 12, 2.6, 2.6, 0, -0.7, 1.3, pal.rock)
				put("SillRock", 7, 2.4, 1.6, 0.5, -3, 0.8, pal.rockDk)
				put("NicheRock", 2.4, 6, 2.2, 8.6, 5, 1.1, pal.rockDk)
				put("Overhang", 12, 2.2, 3.4, -3.5, 13.9, 1.7, pal.rock)
				put("Overhang", 9, 1.8, 3, 5, 13.1, 1.5, pal.rockDk)
				put("OverhangSnow", 12.4, 0.8, 3.6, -3.5, 15.3, 1.8, pal.snow)
				put("OverhangSnow", 9.4, 0.7, 3.2, 5, 14.35, 1.6, X3.snowSh)
				for _, q in ipairs({ -- across, tall, x, y, z, lean in degrees about the build's z, colour
					{ 1.8, 7.4, 4.0, 5.84, 2.0, 10, pal.ice }, { 1.4, 5.6, 1.6, 4.8, 1.9, 22, pal.iceDk }, { 1.3, 4.6, 6.0, 4.41, 2.1, -16, pal.ice },
					{ 1.1, 3.4, -1.0, 3.75, 2.3, 24, pal.iceDk }, { 1.0, 2.8, -3.4, 3.41, 2.4, 30, pal.ice } }) do
					put("NicheCrystal", q[1], q[2], q[1], q[3], q[4], q[5], q[7],
						{ Material = GLASS, Transparency = q[7] == pal.ice and 0.2 or 0.15, Turn = A(0, 0, rad(q[6])) })
				end
				for _, q in ipairs({ { -7.4, 2.2, 12.8 }, { -4.6, 1.6, 12.8 }, { -1.4, 2.6, 12.8 }, { 6.8, 1.4, 12.2 } }) do -- x, h, top
					put("Icicle", 0.5, q[2], 0.5, q[1], q[3] - q[2] / 2, 2.9, pal.ice)
				end
				local foot = b.at(-7, 2.4, 1.8)
				lively(fir(b.m, foot, 5, false), "Sway", 0.04, 6, { Pivot = foot }, kit.rl)
			end,
```

Where (moved from -846, plaza #1): z -785 is in the uphill half (-770..-910), on the left wall; the spot search stays
within -773..-797, all uphill of the middle. The fall is on the right wall (23 along the path, across it); the odds
board at -648 is 137 away; the left wall tops at -746.4 and -839.8 are 39 and 55 away, so the niche has its own
stretch of skyline. No left nook stands within 14 of it (spot 5 is at -816.5 at the nearest, 19.5 from -797; spot 3
is skipped, and so is spot 4 across the path, 6.2).

#### 9.4.3 Builds removed
All eight old builds go with the strip: the four `IceCave`s (with `CaveGlow` Neon 6.3 x 6.9, `CaveIce` Glass,
`Icicle`, `Drift`, `SnowCap`) and the four `FrozenBrainrot`s (Glass `IceBlock` 13.5 x 13.5 x 9.9, `SnowCap`,
`Icicle`s and the cloned brainrot model inside), with their `BuildRock` slabs.

Walls in all: about 45 feature parts + 30 cascade + 48 builds = about 123 (cap 240).

## 10. Particles, sky clouds, fallers, motion, glow and sound

### 10.1 Snowfall (the one particle box)
`Plaza.sky` calls `Plaza.particles(sf, 3, kit.rate)` with `kit.rate = 36` (today 70; shared default 40, allowed 20-60).
It is the old `Particles` box, unchanged but for the rate: 184 x 1 x 266.35 (the zone's slope length less 20),
invisible, at `Util.TrackFrame(0, -770) * CFrame.new(0, 45, 0)`, one Box/Volume `ParticleEmitter` with the `Snow`
settings (lifetime 7-10 s, speed 5-8 downward, size 0.4 to 0.16, colours (255, 255, 255) to (220, 240, 255), light
emission 0.3). Snowfall is the world's signature motion, so it keeps most of its strength: about 300 flakes in the
air instead of about 600. Detail.client still cuts it to 0.35x (about 13 a second) on low detail.

### 10.2 Sky clouds and fallers
- Two `SkyCloud`s (was 3), by `Plaza.sky` on rd: at z = -700 + rd(-15, 15) and z = -840 + rd(-15, 15), x = rd(-70, 70),
  y = TrackY(z) + rd(100, 125); 4-6 white puffs each (9-16 across), `Drift` 15-30 studs over 120 s, Reach 1500.
- Fallers: none. `Config.Themes[3].Fall` does not exist and palette 3 has no `fall`; the snow particles are this
  world's falling things. (`plaza falling` wants `life[3].Fall == nil`; world 2's fallers stop at z -625 and world 4's
  start at -915, so none cross into area 3.)

### 10.3 Every motion in area 3 (Life tags; every period gets x0.85-1.15 from `rl`)

| What | Tag, Motion | Amp | Period | Pivot | Count |
|---|---|---|---|---|---|
| `SignHang` (the LEVEL board) | Lively, Swing | rad(1) | 6 s | (0, 193.94, -630.5) | 1 (the area's one swing) |
| `GateBanner`s of gate 3 | Lively, Swing | 0.12 | 4.5 s | at the bar, z -628.15 (in area 2, skipped by name in the tally) | 2 |
| Wall-top firs | Lively, Sway | 0.03 (tall), 0.04 (dwarf) | 7 s, 6 s | each fir's foot | 12 |
| Nook firs | Lively, Sway | 0.04 | 6.5 s | its foot after planting | 3 |
| Nook junipers (`Shrub`) | Lively, Sway | 0.05 | 5.5 s | its foot after planting | 2 |
| Tree looks | Lively, Sway | 0.02 | 6 s | the planted foot | one per Tree collider (0-7) |
| The niche's dwarf fir | Lively, Sway | 0.04 | 6 s | its foot on the sill | 1 |
| `SkyCloud`s | Lively, Drift | 15-30 | 120 s | (their own) | 2 |
| Eggs (old LIFE, untouched) | Lively, Hover | 0.5 | 2.8 s | (their own) | 6 |
| Fall streaks, pool ripples | `FallStreak` (6), `PoolRipple` (2): Falls.client | - | 3 studs/s; 6 s | - | 8 |

(Gate 4's banners at z -908.15 also pivot in area 3; they are world 4's and skipped by name.) Mapcheck's "lively
area" for area 3: 18-25 Sway (at least 8), 6 Hover, exactly 1 Swing; "clouds drift": 2. No Bob, no Spin, no Turn: the
old spinning ice crystals and swaying snowmen go. `Lively` instances in the area's roots: 23-30 (limit 60). Nothing
in an IceBlock's look moves on its own (it rides the slider).

### 10.4 Every glow in area 3 (all `glow(p, 5, 0.3, rl)`: a slow breath, period 4-6 s, dimming 0.3)
`GateLantern` x2 (gate 3, z -630), the odds board's `LampGlass` (z -648), the ice cave's `CaveLamp` (z -752): 4 glows
(`plaza glows` wants 2-12). All are small warm Neon lamps (longest side 1.6, 0.9 and 1.0). Gate 4's lanterns at
z -910 count in area 4.

### 10.5 Sound and light
- No sound in area 3, as today: a Frozen fall has no loop (only Water and Lava falls do) and there is no fire. Kept:
  the area's music "Ice Palace" (`Config.Themes[3].Music`) and its ambience (`.Ambience`), which Music.client plays
  as you walk in; neither is touched.
- No PointLight. One ParticleEmitter (the snow box; the Frozen fall has none). Neon parts: 12 (the fall's 6 streaks
  and 2 ripples, 2 gate lanterns, the odds lamp, the cave lamp), limit 24.

## 11. What is removed (by name)

All of it by the shared strip (shared 1.2, 2.4) when `Config.Map.PlazaAreas[3] = true`; none of it is a gameplay part.

From `Map/Stadium/World3` (every child):
- The old LEVEL sign: `SignBeam` (230 long), Model `SignBoard` with `Banner` (90 x 16, pale blue, snowflake icon,
  Michroma letters), 4 `SignTrim`, 2 `SignHanger`; 59 `SignDecor` (29 icicles of 2 parts and the snow strip).
- The old `OddsSign` (pale blue, rarity-coloured letters).
- The old `Particles` box (Snow, rate 70).
- About 50 Blender decorations (`Decor` attribute): `Deco_SnowPile`, `Deco_IceCrystal` and **`Deco_Snowman`** along
  both edges and on the wall tops (`OnWall`), and the big `Deco_Igloo` on the wall top.
- The three old `SkyCloud`s (LIFE built them into World3).

From `Map/Track/Obstacles` in zone 3:
- Every Blender look: `Rock` (with its snow `Cap`), `Rock_Meatball`, `Rock_CoffeeCup`, the 2-4 pebble `Rock`s at each
  rock, `Log`, `Log_Baguette`, `Tree_Ice`, `Giant_Iceberg`, and the landmark props **`Deco_Snowman` x2** (33-47 tall),
  `Deco_IceCrystal`, `Deco_Igloo` (the strip destroys them; their colliders stay, sized from them as today).
- Every old `Footing` (2 per standing obstacle), every old `Cover` (5-12 snow-drift balls per standing obstacle, 6
  along each log), both old `SweepTrack`s (rebuilt as ice), and the welded `IceBlockSnow` cap of each ice block.

From `Map/WallDesign` in area 3 (everything but `Strata`):
- About 28 `Crystals` features: about 110 Glass `WallCrystal` prisms and 28 `WallFrost` patches.
- About 15 ledges: `WallLedge`, `WallLedgeTop`, 1-3 `WallLedgeTuft` each.
- Both old `Cascade` Models (the left one does not come back; the right one is rebuilt at z -808).
- All eight `WallBuild`s: four `IceCave`s (`CaveMouth`, the Neon `CaveGlow` 6.3 x 6.9, `CaveIce`, `Icicle`, `Drift`,
  `SnowCap`, 2 `BuildRock`) and four **`FrozenBrainrot`**s (Glass `IceBlock`, `SnowCap`, `Icicle`s, 2 `BuildRock` and
  a cloned brainrot character from `RS.Brainrots`: a creature).

Creatures gone from area 3: every snowman (about 16 on the edges and wall tops, and the two landmarks) and the four
frozen brainrots. The fingerprint does not change: all of the above is looks.

## 12. The BasePart budget (counted)

Counted piece by piece from sections 3-9 (BaseParts only; shared 6's groups).

| Group | Pieces | Parts at most | Expected |
|---|---|---|---|
| dressing | `LevelSign` 14, `OddsBoard` 8, `GatePillars` 20, 5 nooks (3 x 11 + 2 x 9 = 51), 6 wall tops (6 x 12 = 72), `Particles` 1, 2 sky clouds (8-12) | 178 | 176 |
| obstacles | 7 singles: Rock 8 / Tree 11 / Log 5 each (35-77); 4 landmarks: 2 towers x 15 + crystals 14 + igloo 15 = 59; giant 12; 2 ice blocks x 6 = 12 | 160 | 136 |
| walls | features: 9-12 spots x 4-5 (about 45, at most 60); the fall 30; `IceCave` 24; `CrystalNiche` 24 | 138 | 123 |
| **new parts in all** | | **476** | **435** |
| kept (not capped) | `Strata` (about 74), `WallGrassEdge` (96) | - | about 170 |
| with the kept parts | | - | about 605 |

Caps (shared 6): dressing 178 <= 260; obstacles <= the sum of the per-kind caps for zone 3's colliders (222 if all
seven singles are rocks or trees; 212 for, say, 3 rocks, 2 logs, 2 trees), the most this design can make being 160;
walls 138 <= 240. Per piece: nook 11 and 9 (<= 12), wall top 12 (<= 12), feature 5 and 4 (<= 10), looks 3-10 (<= 10;
landmarks <= 14), Cover piece 2 (<= 2), builds 24 and 24 (20-40), LEVEL sign 11 + 3 extras, gate 18 + 2 extras, odds
board 7 + 1 extra.

Today's zone 3 for comparison (the recon's counting method): sign 67, odds 1, particles 1, clouds about 15, about 50
Blender decorations of several MeshParts each (about 250), obstacle props, pebbles, 2 footings and 5-12 drifts per
standing obstacle and 6 per log (about 300), wall features about 140, ledges about 60, two falls 60, eight builds
about 270 with the brainrot clones: **about 1,160 look parts, now about 435** (with the kept 170 in both).

Phone limits for area 3 (`plaza phone limits`, `plaza small lights`): Neon 12 (<= 24), every Neon part outside the
fall at most 1.6 on its longest side (<= 2.5); Glass 29 (<= 40): the fall 8, the ice tracks 2, the giant's shards 3,
the crystal landmark 5, the crystal nooks 2 x 2 = 4, the cave's lintel 2, the niche's crystals 5 (the IceBlock
colliders are gameplay and not counted); PointLights 0 (<= 2); ParticleEmitters 1 (<= 4); `Lively` 23-30 (<= 60);
glows 4 (2-12); no MeshPart, Texture, Decal or Sound. Stud textures: area 3 adds none and its Blender props go, so
the `Studs` texture count falls by every MeshPart of about 70 props (the stud budget gets easier).

## 13. The new mapcheck lines

### 13.1 Where they go
In the Plaza block of `build/mapcheck.luau` (shared 7.3), after its helpers and before the `for k = 0, NW` loop:
`PLAZA_BUILDS[3]`, `PLAZA_FALLS[3]` and `WORLD[3]`. They use the block's `areaOf` and mapcheck's top-level `check`,
`CS`, `Util`, `M`, `map`, `design` (line 882) and `obstacleFolder` (line 1079). With `PlazaAreas[3]` false none of it
runs (the loop skips area 3) and mapcheck returns exactly what it does today.

### 13.2 The shared checks that bind world 3 (they need nothing new)
Every 7.3 check runs for area 3 once switched: `plaza decor flags`, `plaza roll zone clear`, `plaza cover`,
`plaza look`, `plaza slider look welded` (the two ice-block looks), `plaza look covers its collider` (rocks, logs, the
giant, the four landmarks), `plaza look planted` (trees, the giant, the landmarks), `plaza level sign` ("LEVEL 3",
"150"), `plaza odds board` ("ICE EGG", 4 percents), `plaza gate pillars` (gate 3), `plaza cascade` (style `Frozen`,
the pool's distances), `plaza wall builds` (one each side, 20-40 parts, styles below), `plaza nooks and wall tops`,
`plaza falling` (none in area 3), `plaza glows` (4), `plaza palette`, `plaza small lights`, `no creatures`,
`plaza budget`, `plaza phone limits`. And every old check of shared 7.1 that still binds (landmarks, giant size,
rows, sliding ice in the snow area, the cascade's shape, strata, wall build on its rock, hugs the cliffs, materials).

### 13.3 World 3's own lines (exact code)

```lua
	PLAZA_BUILDS[3] = { "IceCave", "CrystalNiche" } -- (the ground build, the face build: design/world3.md 9.4)
	PLAZA_FALLS[3] = "Frozen"
	WORLD[3] = function(k, roots) -- world 3, Frozen Cliffs (design/world3.md section 13)
		local ICE, ICE_DK = Color3.fromRGB(200, 226, 240), Color3.fromRGB(160, 196, 220)
		local sf = map.Stadium:FindFirstChild("World" .. k)
		local function corners(p, f) -- calls f(corner) for the 8 corners of a part's box
			local s = p.Size / 2
			for i = 0, 7 do f(p.CFrame * Vector3.new((i % 2 * 2 - 1) * s.X, (i // 2 % 2 * 2 - 1) * s.Y, (i // 4 * 2 - 1) * s.Z)) end
		end
		local function bottom(p) local y = math.huge; corners(p, function(c) y = math.min(y, c.Y) end); return y end
		local function over(p) local h = math.huge; corners(p, function(c) h = math.min(h, c.Y - Util.TrackY(c.Z)) end); return h end
		local LOOK = { Deco_Snowman = { "Spire", 4 }, Deco_IceCrystal = { "Crystal", 5 }, Deco_Igloo = { "IglooCourse", 5 } }
		for _, o in ipairs(CS:GetTagged("Obstacle")) do
			if areaOf(o) ~= k then continue end
			local kind, look = o:GetAttribute("Kind"), o:FindFirstChild("Look")
			if kind == "IceBlock" then
				local cap = look and look:FindFirstChild("IceSnow")
				check("w3 ice block", o.Material == Enum.Material.Glass and o.Transparency <= 0.3 and o.Color == ICE_DK and cap ~= nil
					and o.CFrame:PointToObjectSpace(cap.Position).Y > o.Size.Y / 2, o:GetFullName())
			elseif kind == "Landmark" and not (o:IsA("Part") and o.Shape == Enum.PartType.Ball) then -- (a Ball stand-in: 8.6)
				local want, n, balls = LOOK[o:GetAttribute("Look")], 0, 0
				for _, p in ipairs(look and look:GetDescendants() or {}) do
					if p:IsA("BasePart") then
						if want and p.Name == want[1] then n += 1 end
						if p:IsA("Part") and p.Shape == Enum.PartType.Ball then balls += 1 end
					end
				end
				check("w3 landmark look", want ~= nil and n == want[2] and balls == 0, ("%s (%s): %d %s, %d balls"):format(o:GetFullName(),
					tostring(o:GetAttribute("Look")), n, want and want[1] or "?", balls))
			elseif kind == "Tree" then
				for _, p in ipairs(look and look:GetDescendants() or {}) do
					if p:IsA("BasePart") and p.Name ~= "Trunk" then
						check("w3 tree crown high", bottom(p) - Util.TrackY(o.Position.Z) >= o.Size.X / 2, p:GetFullName())
					end
				end
			end
		end
		for _, o in ipairs(CS:GetTagged("Obstacle")) do -- shared A5: a look fills its collider in height
			local kind, look = o:GetAttribute("Kind"), o:FindFirstChild("Look")
			if areaOf(o) == k and (kind == "Landmark" or kind == "Giant") then
				local L, top, held = o.Size, 0, {}
				for _, p in ipairs(look and look:GetDescendants() or {}) do
					if p:IsA("BasePart") then
						local x0, x1, z0, z1, h = math.huge, -math.huge, math.huge, -math.huge, -math.huge
						corners(p, function(c)
							local q = o.CFrame:PointToObjectSpace(c)
							x0, x1, z0, z1 = math.min(x0, q.X), math.max(x1, q.X), math.min(z0, q.Z), math.max(z1, q.Z)
							h = math.max(h, q.Y + L.Y / 2) -- height over the collider's bottom face
						end)
						top = math.max(top, h)
						if h >= 0.45 * L.Y then -- a quarter is held when the part reaches 0.2 of the box into it on both axes
							for _, sx in ipairs({ -1, 1 }) do
								for _, sz in ipairs({ -1, 1 }) do
									if (sx > 0 and x1 or -x0) >= 0.2 * L.X and (sz > 0 and z1 or -z0) >= 0.2 * L.Z then held[sx .. "," .. sz] = true end
								end
							end
						end
					end
				end
				local n = 0
				for _ in pairs(held) do n += 1 end
				check("w3 look fills", top >= 0.85 * L.Y and n == 4, ("%s (%s): top at %.2f of its height, %d of 4 quarters held"):format(o:GetFullName(),
					tostring(o:GetAttribute("Look") or kind), top / L.Y, n))
			end
		end
		for _, x in ipairs(sf and sf:GetDescendants() or {}) do -- no snowman shape in the junipers
			if x:IsA("Model") and x.Name == "Shrub" then
				local balls, stacked = {}, false
				for _, p in ipairs(x:GetDescendants()) do if p:IsA("Part") and p.Shape == Enum.PartType.Ball then table.insert(balls, p) end end
				for _, a in ipairs(balls) do
					for _, b in ipairs(balls) do
						local d = b.Position - a.Position
						if d.Y > 0 and Vector2.new(d.X, d.Z).Magnitude < a.Size.X / 2 then stacked = true end
					end
				end
				check("w3 no stacked balls", #balls <= 2 and not stacked, ("%s: %d balls"):format(x:GetFullName(), #balls))
			end
		end
		for _, m in ipairs(design and design:GetChildren() or {}) do
			if m.Name == "Cascade" and areaOf(m) == k then
				local pool = m:FindFirstChild("CascadePool", true)
				check("w3 pale pool", pool ~= nil and pool.Color == Color3.fromRGB(178, 206, 230), m:GetFullName())
			end
		end
		for _, d in ipairs(obstacleFolder:GetChildren()) do
			if d.Name == "SweepTrack" and areaOf(d) == k then
				check("w3 ice track", d.Material == Enum.Material.Glass and d.Color == ICE and math.abs(d.Size.Z - 14) < 0.01
					and math.abs(d.Transparency - 0.25) < 0.01, d:GetFullName())
			end
		end
		local PROP = { "^Deco_", "^Tree_", "^Giant_", "^Rock", "^Log", "^Boulder" } -- (Blender prop Models; colliders are Parts)
		for _, root in ipairs({ sf, obstacleFolder, design }) do
			for _, x in ipairs(root and root:GetDescendants() or {}) do
				local n, bad = x.Name, false
				if x:IsA("Model") then for _, pat in ipairs(PROP) do bad = bad or n:match(pat) ~= nil end end
				if x:IsA("BasePart") then bad = n:match("^Hat_") ~= nil or n:match("^Scarf_") ~= nil or n == "Coal" or n == "Carrot" end
				if bad then check("w3 snowmen gone", root ~= sf and Util.WorldAt(x:GetPivot().Position) ~= k, x:GetFullName()) end
			end
		end
		for _, x in ipairs(CS:GetTagged("Lively")) do
			local at, mo = x:GetAttribute("Pivot") or (x:IsA("Model") and x:GetPivot() or x.CFrame), x:GetAttribute("Motion")
			if Util.WorldAt(at.Position) == k then
				check("w3 calm motion", mo == "Sway" or mo == "Swing" or mo == "Drift" or mo == "Hover", x:GetFullName() .. " " .. tostring(mo))
			end
		end
		local sign, gp, ob = sf and sf:FindFirstChild("LevelSign"), sf and sf:FindFirstChild("GatePillars"), sf and sf:FindFirstChild("OddsBoard")
		local caps = 0
		for _, p in ipairs(gp and gp:GetDescendants() or {}) do if p.Name == "CapSnow" then caps += 1 end end
		check("w3 snow on the signs", sign ~= nil and sign:FindFirstChild("BeamSnow") ~= nil and caps == 2 and ob ~= nil and ob:FindFirstChild("OddsSnow") ~= nil,
			("World%d: BeamSnow %s, %d CapSnow, OddsSnow %s"):format(k, tostring(sign and sign:FindFirstChild("BeamSnow") ~= nil), caps,
			tostring(ob and ob:FindFirstChild("OddsSnow") ~= nil)))
		local box = sf and sf:FindFirstChild("Particles")
		local pe = box and box:FindFirstChildOfClass("ParticleEmitter")
		check("w3 snowfall", pe ~= nil and pe.Rate == 36, tostring(pe and pe.Rate))
		for _, m in ipairs(design and design:GetChildren() or {}) do
			if m:IsA("Model") and m.Name == "WallBuild" and areaOf(m) == k then
				local neon, lowest, style, lamp = 0, math.huge, m:GetAttribute("Style"), m:FindFirstChild("CaveLamp")
				for _, p in ipairs(m:GetDescendants()) do
					if p:IsA("BasePart") then
						if p.Material == Enum.Material.Neon then neon += 1 end
						lowest = math.min(lowest, over(p))
					end
				end
				if style == "IceCave" then
					check("w3 cave lamp", neon == 1 and lamp ~= nil and lamp.Material == Enum.Material.Neon and CS:HasTag(lamp, "Glow"), m:GetFullName())
				else
					check("w3 niche high", style == "CrystalNiche" and neon == 0 and lowest >= 30.7,
						("%s: %s, lowest corner %.1f over the slope"):format(m:GetFullName(), tostring(style), lowest))
				end
			end
		end
		for _, x in ipairs(sf and sf:GetChildren() or {}) do
			if x.Name == "Nook" or x.Name == "WallTop" then
				local live = 0
				for _, c in ipairs(x:GetChildren()) do if c:IsA("Model") and CS:HasTag(c, "Lively") then live += 1 end end
				check("w3 plants sway", live >= (x.Name == "WallTop" and 2 or 1), x:GetFullName() .. ": " .. live)
			end
		end
	end
```

### 13.4 What each line asserts
| Check | Asserts |
|---|---|
| `w3 ice block` | each IceBlock collider in area 3 is still visible Glass (Transparency <= 0.3) in `pal.iceDk`, and its `Look` has an `IceSnow` cap whose centre is above the block's top (the ice reads as a hazard; the cap rides on it) |
| `w3 landmark look` | each landmark's `Look` is the piece for its `Look` attribute: 4 `Spire` columns (`Deco_Snowman`), 5 `Crystal`s (`Deco_IceCrystal`), 5 `IglooCourse`s (`Deco_Igloo`), and no Ball in any of them (never stacked balls); a Ball stand-in collider (props not imported, 8.6) is skipped, as in world 1 |
| `w3 look fills` | shared A5, for every Landmark and the Giant: the look reaches at least 0.85 of the collider's height over its bottom face, and each quarter of the box holds a part that reaches 0.45 of the height and extends at least 0.2 of the box into that quarter on both axes (the first draft's tower and crystal cluster failed this; the igloo, the giant and the revised looks pass, 8.5-8.6) |
| `w3 no stacked balls` | every nook `Shrub` has at most 2 Balls and none stands over another (no snowman shape) |
| `w3 pale pool` | the area's `CascadePool` is `X3.pool` (178, 206, 230) |
| `w3 tree crown high` | in every Tree look, no part but the `Trunk` comes lower than half the trunk's height over the ground (the crown starts at 6 s, planted 5.5 s; the check allows 5 s) |
| `w3 ice track` | every `SweepTrack` in area 3 is Glass `pal.ice`, 14 deep, Transparency 0.25 |
| `w3 snowmen gone` | no Model named `Deco_*`, `Tree_*`, `Giant_*`, `Rock*`, `Log*`, `Boulder*` and no snowman part (`Hat_*`, `Scarf_*`, `Coal`, `Carrot`) is left in `Stadium/World3`, or in `Track/Obstacles` or `WallDesign` within area 3 |
| `w3 calm motion` | every `Lively` thing pivoting in area 3 Sways, Swings, Drifts or Hovers (no Spin, Bob or Turn, no Fall) |
| `w3 snow on the signs` | `LevelSign` has its `BeamSnow`, `GatePillars` its 2 `CapSnow`, `OddsBoard` its `OddsSnow` |
| `w3 snowfall` | `World3.Particles` carries one emitter at Rate 36 |
| `w3 cave lamp` | the `IceCave` build has exactly one Neon part, its `CaveLamp`, tagged `Glow` (the old cyan glow slab is gone) |
| `w3 niche high` | the other build is the `CrystalNiche`, has no Neon, and its lowest corner is at least 30.7 over the slope under it (30 square to the slope: outside the roll zone wherever the rock juts) |
| `w3 plants sway` | every `Nook` holds a swaying plant (fir or juniper) and every `WallTop` two swaying firs |

Run mapcheck twice in the task (shared 9.2): with `PlazaAreas[3]` false (exactly `PASS`; the old world 3 checks still
pass) and true (`plaza 3: dressing ..., obstacles ... (cap ...), walls ..., kept ..., new ...` above `PASS`;
expected about dressing 176, obstacles 136, walls 123, kept 170, new 435).

## 14. The screenshots that prove it

Shot as shared 8: `build/cameras.luau` views, FieldOfView 70, `CFrame.lookAt(eye, target)`, Scriptable then back to
Fixed, Studio's window 2260 x 768 and visible, edit mode right after a full rebuild with `PlazaAreas[3] = true`
(Life at rest). Saved in `.superpowers/sdd/2026-10-30-worlds-plaza/shots/`, each next to its `-before` pair. Snow
particles move between shots; read the pairs side by side.

| Shot | Eye -> target | Must show (beyond shared 8.4's seven rules) |
|---|---|---|
| `world3-foot.png` | (-25, 136.6, -642) -> (-10, 164.3, -790) | from just past the gate up the zone: nooks at both cliff feet (left: fir, crystal, fir; right: fir, crystal); the ice cave low on the right wall at z -752 with its one small lamp (about 43 degrees right of the view's axis; the edge is at 64); the rock tower at (0, -671) where the big snowman stood, right of centre; the frozen fall on the right wall at z -808 with its flat pool; the crystal niche high on the left wall; fir pairs on both wall tops; snowfall. No snowman anywhere; nothing standing at the path's edges inside |x| 95. |
| `world3-top.png` | (0, 205, -925) -> (0, 141.4, -730) | the whole zone from its top end: both ice tracks across the path with their blocks, the obstacles with their snow, the fall and pool on the right, the niche on the left (near), the LEVEL 3 board far away over the gate; at most 7 standing pieces in any 100 studs (16 in the zone: 5 nooks, 6 wall tops, 2 builds, 1 fall, 1 gate, 1 odds board; worst window 7, section 6.2) |
| `world3-above.png` | (0, 350, -490) -> (0, 150, -790) | from above zone 2: the zone reads white with blue-grey cliffs; wall tops carry six fir pairs, not 22 props; one fall instead of two; no floating ledges; the walls' frost is sparse |
| `world3-sign.png` | (0, 166.9, -575.5) -> (0, 170.9, -630.5) | the cream board "LEVEL 3 / FROZEN CLIFFS / 150 SPEED" with the red dash, readable; the timber beam with its line of snow resting on two snowy pads on the wall tops; below, the two stone pillars with lanterns, snow on their capitals, and pale-blue banners with a cream snowflake; beyond them the open gate corner (no build there now; the ice cave stands 120 studs up the right wall, small in the distance, with no cyan glow) |
| `world3-wall.png` | (20, 168.6, -740) -> (110, 191.4, -800) | the right wall near z -800: the frozen fall (Glass sheet, white glints, flat pool with a low rim), a few icicle shelves and frost crystals high on the rock, the strata bands, the fir pair on the wall top beside the fall's spout; low at the near end of the wall, the ice cave (z -752) with its small lamp; the ice-crystal landmark on the path in front (z -767) |
| `world3-egg.png` | (-4, 161.2, -800.1) -> (2, 158.2, -808.1) | the Large ice egg on the snow exactly where it stood; behind it the right wall with the fall's pool, and the ice track of row -831 |
| `world3-odds.png` | (-72, 131.9, -648) -> (-95.6, 131.0, -648) | the timber odds board on the left wall: "ICE EGG", the red dash, UNCOMMON 35%, RARE 35%, EPIC 22%, LEGENDARY 8% with rarity dots; the lamp on its cap standing in a line of snow |
| `world2-top.png` (retake) | (0, 145, -645) -> (0, 81.4, -450) | its eye stands in area 3; world 2 must look the same as its own last after-shot (or its before-shot, if world 2 is still legacy) |

The fingerprint (all 9 lines equal to the baseline) proves that obstacles, eggs, gates, cliffs and the path did not
move; `foot`, `top` and `egg` show it to the eye.

## 15. Why it is calmer than before

Read against `world3-*-before.png` and the recon shot `world3-before.png`:
- **Nothing stands at the path's edges.** The before-shots show snowmen, ice crystals and snow piles all along both
  edges (about 27 Blender pieces at |x| 86-89, inside the roll zone) and up on the wall tops (about 22, with the
  big igloo). Now: 5 low nooks at the cliff feet (all at |x| >= 95.3) and 6 fir pairs on the skyline. 16 standing
  pieces in the zone, 5.7 per 100 studs of path and at most 7 in any 100-stud window (6.2); about 70 before.
- **No creatures.** About 16 decorative snowmen, two 33-47-stud snowman landmarks and four brainrots frozen in ice
  are gone. The snowman boxes hold a rock tower; the frozen brainrot's place holds a crystal niche.
- **Quiet walls.** The before-shots' walls carry crystals every 20 studs (about 110 Glass prisms), 15 floating snow
  ledges, two falls and eight builds. Now: about 10 small frost pieces, no ledges, one fall, two builds. The strata
  and the wall grass stay, so the cliffs read as the same cliffs.
- **No loud light.** The four ice caves' 6.3 x 6.9 cyan Neon glows are gone: area 3 has 4 small warm lamps and the
  fall's white glints. Neon in area 3: 12 small parts.
- **A Plaza sign.** The pale-blue banner with blue Michroma letters, a snowflake icon and 58 icicles becomes the
  hub's cream board with walnut letters and a red dash, on timber, with one line of snow.
- **Muted colour.** Ice in (200, 226, 240) and (160, 196, 220) instead of (165, 220, 255) and (185, 235, 255); greens
  (60-90, 96-126, 84-110); blue-greys for stone; warm timber. Every non-Neon part has saturation <= 0.38 (the darkest fir
  green, 0.375, and the cave's dark, 0.37; the pool is recoloured to 0.23) and most <= 0.25.
- **Less on the ground.** 2 low drifts at each standing obstacle (5-12 before, 6 along each log before, none now),
  no pebbles, one footing slab; the sliding ice keeps its snow cap.
- **Gentler sky.** Snow at 36 a second (70), two clouds (three), nothing spinning: only sways, the sign's swing and
  the banners.
- **Lighter.** About 435 new look parts (with the kept 170, about 605) instead of about 1,160 plus the same 170; no
  MeshParts, so no stud Textures at all in the area's looks.

What stays is the world: a white snowfield between blue-grey cliffs with pale bands, falling snow, a frozen fall,
sliding blocks of ice, ice crystals, an igloo, an ice cave, snowy firs.

## Revision log (round 1)
- build 1 (critical, A8): `kit` is declared empty first (`local kit = {}`), its counters set, then its fields filled by a `for key, v in pairs({ ... })` loop, so `kit.nookN`, `kit.featureN`, `kit.rl` resolve; counters also reset at the start of each build (2.3).
- build 2 (A7): wrote the exact footing line with `elseif CS:HasTag(c, "Slider") then w = nil` before the Rock/Giant test; the planting paragraph now covers only Tree, Giant, Landmark (2.3).
- build 3: ice tracks' Transparency 0.25 set by a no-draw world extra; `w3 ice track` checks it (8.8, 13.3).
- build 4: line numbers updated (map.luau 2,519 lines, layout loop about 798-832).
- build 5: the sign, gate and odds extras and `w3 snow on the signs` search descendants, and the doc says why (3.2, 4.3, 5.2, 13.3).
- build 6: a Ball stand-in Landmark (props not imported) is described; `w3 landmark look` skips Ball colliders as in world 1 (8.6, 13.3).
- gameplay 1 (A5): the rock tower gets a fourth column in the empty (-x, -z) corner and a 0.26 `L.Y` foot (10 parts); the false "foot covers up to egg height" line replaced; `w3 landmark look` expects 4 Spires (8.6).
- gameplay 2 (A5): the crystal cluster sits on a two-course rock filling the box to 0.48 `L.Y` (snow to 0.505), crystals reseated and shortened so the tallest reaches 0.98 (9 parts) (8.6).
- gameplay 3: two `IglooDrift` blocks fill the igloo's front corners (10 parts) (8.6).
- gameplay 4 (A6): new cascade fallbacks (right -812, left -710, left -704; old ones met the moved niche or the wall-top firs) and the last-resort rule from the recorded egg positions (9.3).
- gameplay 5: stated that a look's top may sit about 1 stud under its box top after planting, and that this is harmless (8.6).
- A5: added `w3 look fills` (height >= 0.85, every quarter held by a part reaching 0.45) for Landmarks and the Giant; the Giant's numbers stated (8.5, 13.3).
- plaza 1 (A2): IceCave moved to the right wall at z -752, CrystalNiche to the left wall at z -785; rows, colliders (row -735's sweep, row -767's landmark), the fall's distances and the spot searches rechecked (9.3, 9.4). That made the middle crowded, so `kit.nookSkip = { 0, 3, 4 }` (A1: the gate corner and the two spots facing the builds); 5 nooks, 16 pieces, worst 100-stud window 7 over all nook jitter with the builds at their z; the two 8 cases (the niche's search moving it to -791/-797, a cascade fallback) and the cross-zone windows are stated, with what the builder does (6.2). `nook` no longer draws from `rd` (the fir height comes from the spot), so skips move no draw.
- plaza 2: the juniper is two leaf balls side by side with a flat snow pad (no stacked balls); new `w3 no stacked balls` check on every `Shrub` (6.2, 13.3).
- plaza 3: the niche reshaped: one rock lump instead of twin jambs, two offset overhangs instead of a centred lintel, a small shade instead of the 14 x 11 dark back, the tallest crystal off-centre at x 4 and leaning, a low wide spread (still 24 parts) (9.4.2).
- plaza 4: the pool recoloured to `X3.pool` (178, 206, 230), saturation 0.23, by a no-draw extra; new `w3 pale pool` check (9.3, 13.3).
- plaza 5: every tower column leans 2 degrees toward the middle; snow caps follow each column (8.6).
- Counts updated everywhere: budget 476 at most / 435 expected (605 with kept), dressing 178/176, obstacles 160/136, Glass 29, Lively 23-30, Sway 18-25, nook plants 5; shots (`foot`, `sign`, `wall`, `top`) and section 15 updated for the moved builds and 16 pieces.
- Unresolved: the uphill cross-zone window (-840 .. -940) holds 8 with world 4's gate, odds board, first wall top and first nook at their nominal places; world 4's doc must skip or move one of its own (flagged in 6.2).

Round-2 review (all three lenses): ok. Coordinator fixed two wording slips (§9.3: "nearest spot (-764)"; "33 or more in z", hard check r + 4). Open minor: the igloo's round dome leaves its two back box corners empty, 2-3 studs deep; A5 still passes; left as is.
