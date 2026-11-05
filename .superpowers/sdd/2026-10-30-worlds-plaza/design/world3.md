IN PROGRESS (not yet critiqued; do not build from this yet)

# World 3, Frozen Cliffs, in the Plaza way

Status: being written section by section (2026-11-05). Builds on `design/shared.md` (FINAL); every rule there holds
here, and this doc only adds what world 3 decides. Line numbers are today's `build/map.luau` (2,407 lines) and
`build/mapcheck.luau` (1,213 lines).

## 0. What this doc is, and the one-paragraph picture

World 3 is the task that writes `Plaza.build[3]` (its kit and builder block in PLAZA AREAS, shared 3.4 and 4.1), fills
`PLAZA_BUILDS[3]`, `PLAZA_FALLS[3]` and `WORLD[3]` in mapcheck (shared 7.4), and takes the world's after-shots (shared
8). The Mac builds it in Studio from shared.md and this doc alone.

The picture. Zone 3 stays a white snowfield between blue-grey cliffs with pale strata, under gentle snowfall. What
changes is how much stands in it. The LEVEL board hangs from a timber beam with a line of snow on it. The gate has
two cool-stone pillars with warm lanterns and pale-blue banners showing a cream snowflake. At the foot of each cliff
there are four small nooks: a snow bank with a dwarf fir and a stone, or a snow bank with two ice crystals and a
juniper. On the wall tops, six pairs of snowy firs make a quiet skyline. The obstacles are rebuilt by hand: snow-capped
stones, logs with a line of snow, snowy firs, a frost boulder with ice shards, a rock tower where the snowmen stood, a
cluster of ice crystals and an igloo of snow courses. The ice blocks still slide, now in muted ice with a snow cap and
three icicles. The walls keep their strata and carry about ten small frost pieces instead of about 140 crystals. One
frozen fall (not two) comes down the right wall. There are two wall builds: a calm ice cave with one small lantern
(no cyan glow), and, high on the left wall, a crystal niche with five ice crystals and a fir. Snowmen, the frozen
brainrot, the Blender props, the floating ledges and the icicle fringe of the old sign all go.

## 1. Zone 3 today: the facts this design is built on

### 1.1 Geometry (all from Config and Util; worked out here, so the builder need not)
- Zone 3 runs from z = -630 (`zoneStart(3)`, downhill edge, the level-3 speed gate, `MinSpeed` 150) to z = -910
  (`zoneStart(4)`, the level-4 gate). Middle `Util.ZoneCenterZ(3)` = -770. Downhill half: z -630 to -770. Uphill
  half: z -770 to -910.
- Floor height `Util.TrackY(z) = (-70 - z) * 3 / 14` (slope 12.09 degrees): TrackY(-630) = 120.0, (-648) = 123.857,
  (-668) = 128.143, (-703) = 135.643, (-735) = 142.5, (-767) = 149.357, (-808) = 158.143, (-846) = 166.286,
  (-910) = 180.0. The ground rises 0.2143 per stud uphill (toward -z).
- Wall top `wallHeight(z) = TrackY(z) + 70`: 190 at the gate, 250 at the top of the zone. Columns stand every 23.75
  studs on both canyon walls, at z = -70 - 23.75 n (n = 24..35 in this zone: -640, -663.75, ... -901.25). Each
  column's `WallGrass` top is level at `wallHeight(column z) + 1`, so the wall top steps up by about 5.1 per column.
- The right canyon wall is wall-loop segment 4 (x = 110, distance along it `d = -70 - z`), the left is segment 6
  (x = -110, `d = z + 1495`). Cliff faces stand at about |x| 93-101 (chunks 18-26 deep on the line at |x| 110,
  tilted up to 8 degrees).
- `signZ(3)` = -634. LEVEL sign: `zs` = -630.5, board centre `yb` = TrackY(-634) + 50 = 170.857. Odds board:
  `zo` = -648, x = -95.6. Gate pillars: z = -630 exactly, x = +-97.8.

### 1.2 The obstacles (worked out from the layout loop, map.luau 738-771)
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

Five world-only colours live in the block (not in the shared palette table, so Task 0's table stays byte for byte),
as the local `X3` (HSV saturation in brackets, all <= 0.75):
`snowSh` (222, 230, 240) [0.08] shaded snow; `frost` (226, 236, 246) [0.08] frost on rock; `cave` (52, 64, 82) [0.37]
a cave's dark; `caveDk` (38, 46, 60) [0.37] its deeper dark; `niche` (96, 108, 126) [0.24] a niche's shaded rock.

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
	local X3 = { snowSh = C(222, 230, 240), frost = C(226, 236, 246), cave = C(52, 64, 82), caveDk = C(38, 46, 60), niche = C(96, 108, 126) }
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
	local kit = {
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
			{ side = 1, z = -668, style = "IceCave", W = 20, H = 16, up = 0, out = 3.2, draw = function(b) <9.4.1> end },
			{ side = -1, z = -846, style = "CrystalNiche", W = 20, H = 16, up = 41, out = 4, draw = function(b) <9.4.2> end },
		},
		rate = 36, -- Snow (shared default 40; section 10.1)
	}
	kit.nookN, kit.featureN = 0, 0 -- counters that alternate the two nook kinds and the two feature kinds
	Plaza.build[3] = function(k)
		local rd, rl, ro, rw = Plaza.rng(k, 1), Plaza.rng(k, 2), Plaza.rng(k, 3), Plaza.rng(k, 4)
		local sf = stadium:FindFirstChild("World" .. k)
		Plaza.levelSign(sf, k, kit, rl)
		Plaza.oddsBoard(sf, k, kit, rl)
		Plaza.gatePillars(sf, k, kit, rl)
		Plaza.walls(k, kit, rw, rl)
		Plaza.looks(k, kit, ro, rl)
		Plaza.nooks(sf, k, kit, rd, rl)
		Plaza.wallTops(sf, k, kit, rd, rl)
		Plaza.sky(sf, k, kit, rd)
		-- world-only extras (sections 3.2, 4.3, 5.2): snow on the sign, the gate capitals and the odds board; no draws
		<section 3.2, 4.3, 5.2 code, in that order>
	end
end
```

Locals in the block: `pal`, `X3`, `V`, `BALL`, `CYL`, `GLASS`, `NEON`, `UP`, `bit`, `upright`, `fir`, `at3`, `kit`
= 13 (+ none at top level). Inside the kit functions the count starts over.

How the kit functions use the streams: `nook`, `wallTop` draw from `rd`; `feature` from `rw`; `Rock`..`IceBlock` and
`cover` from `ro`; every `lively`/`glow` call ends with `rl`. Each draw is listed with its piece, so the order is
fixed by the shared call order (shared 4.1).

Planting: the kit plants its upright looks itself (`plant(m)`, the old function, no draws) before returning them.
`plant` is idempotent (a second call finds the bottom already 0.15 under and moves nothing), so it does not matter
whether the shared `Plaza.looks` plants again to get the footing's w x d.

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
		local beam = sign and sign:FindFirstChild("SignBeam")
		if beam then
			bit(sign, beam.CFrame, { Name = "BeamSnow", Size = V(beam.Size.X - 2, 0.5, 2), Color = pal.snow }, 0, beam.Size.Y / 2 + 0.2, 0)
			for _, pad in ipairs(sign:GetChildren()) do
				if pad.Name == "SignPad" then
					bit(sign, pad.CFrame, { Name = "PadSnow", Size = V(5.4, 0.5, 5.4), Color = pal.snow }, 0, pad.Size.Y / 2 + 0.2, 0)
				end
			end
		end
```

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
		for _, cap in ipairs(gp and gp:GetChildren() or {}) do
			if cap.Name == "Capital" then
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

### 5.2 World 3's touch: snow along the cap (1 part, no draws, last in the extras)
`OddsSnow`: 1.3 x 0.3 x 14.6 on the `OddsCap`, `pal.snow`, centre 0.35 over the cap's centre (y 137.06), x -96.0.
The lamp's base stands in it. It is 1.3 wide, not wider, so its inner face stays at |x| 95.35 (the board stands
within 30 studs of the slope, where everything keeps |x| >= 95.3). Parented to `OddsBoard`.

```lua
		local ob = sf:FindFirstChild("OddsBoard")
		local oc = ob and ob:FindFirstChild("OddsCap")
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
a build or the odds board, and calls `kit.nook(at, side, rd, rl)` with the ground point at |x| 99. In zone 3 the
first right spot (-647.5 +- 6) moves off the gate band and then off the ice cave (section 9.4), and the last left
spot (-892.5 +- 6) moves off the level-4 gate; the others stay.

Two kinds alternate, by a counter in the kit, so each wall reads fir, crystal, fir, crystal from the gate up when no
spot is dropped: calls 1 and 2 (the first right and first left spot) are fir nooks, 3 and 4 crystal nooks, 5 and 6
fir, 7 and 8 crystal.

Local offsets from the ground point `P = at.Position`: u toward the path (world x = P.X - side u), v up, w along +z
(downhill). Every part keeps its inner face at u + (half its x extent) <= 3.7 (|x| >= 95.3) and its centre at
u >= -10 (|x| <= 109).

**Fir nook** (11 parts; 1 draw from rd, 2 from rl):

| Part | Shape, size | (u, v, w), turn | Colour | inner face u |
|---|---|---|---|---|
| `SnowBank` | Block 5 x 0.8 x 8 | (1.1, 0.4, 0) | `pal.snow` | 3.6 |
| `SnowBank` | Block 3.6 x 1.6 x 5 | (-0.2, 0.8, -0.6) | `X3.snowSh` (222, 230, 240) | 1.6 |
| `Stone` | Ball 2.2 | (1.5, 0.7, 2.6) | `pal.rock` (150, 158, 170) | 2.6 |
| `StoneSnow` | Ball 1.4 | (1.45, 1.35, 2.5) | `pal.snow` | 2.15 |
| `Fir` (full, 7 parts) | h = rd(6, 7.2) | foot (-0.4, 1.4, -1.4) | section 6.1 | 1.83 at most |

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
| Model `Shrub`: `Leaves` | Ball 1.8 | (-0.6, 1.6, -2.6) | `pal.leaf3` | 0.3 |
| `Shrub`: `Leaves` | Ball 1.3 | (-0.2, 2.3, -2.2) | `pal.leaf` | 0.45 |
| `Shrub`: `LeafSnow` | Ball 0.9 | (-0.3, 2.85, -2.3) | `pal.snow` | 0.15 |

(A lean about the z axis by +angle moves a part's top toward -x, so `side * angle` leans it toward the path on both
walls.) 7 long in z, 4.4 tall. The juniper sways: Sway, 0.05 rad, 5.5 s, pivot at its foot (-0.6, 0.7, -2.6).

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
				live = fir(m, foot, rd:NextNumber(6, 7.2), true)
			else
				put({ Name = "SnowBank", Size = V(5, 0.8, 7), Color = pal.snow }, 1.1, 0.4, 0)
				put({ Name = "SnowBank", Size = V(3.4, 1.4, 4.4), Color = X3.snowSh }, -0.2, 0.7, 0.8)
				put({ Name = "NookCrystal", Size = V(1.2, 4, 1.2), Color = pal.ice, Material = GLASS, Transparency = 0.2 }, 0.6, 2.3, -1.2, A(0, 0, side * rad(12)))
				put({ Name = "NookCrystal", Size = V(0.9, 2.8, 0.9), Color = pal.iceDk, Material = GLASS, Transparency = 0.15 }, 1, 1.7, 0.4, A(rad(10), 0, side * rad(20)))
				put({ Name = "Stone", Shape = BALL, Size = V(1.8, 1.8, 1.8), Color = pal.rockDk }, 1.9, 0.6, 2.4)
				put({ Name = "StoneSnow", Shape = BALL, Size = V(1.1, 1.1, 1.1), Color = pal.snow }, 1.85, 1.15, 2.35)
				foot = at3(P, side, -0.6, 0.7, -2.6)
				live = Instance.new("Model"); live.Name = "Shrub"
				bit(live, foot, { Name = "Leaves", Shape = BALL, Size = V(1.8, 1.8, 1.8), Color = pal.leaf3 }, 0, 0.9, 0)
				bit(live, foot, { Name = "Leaves", Shape = BALL, Size = V(1.3, 1.3, 1.3), Color = pal.leaf }, -side * 0.4, 1.6, 0.4)
				bit(live, foot, { Name = "LeafSnow", Shape = BALL, Size = V(0.9, 0.9, 0.9), Color = pal.snow }, -side * 0.3, 2.15, 0.3)
				live.WorldPivot = foot; live.Parent = m
			end
			m.WorldPivot = CFrame.new(P)
			plant(m) -- upright on the slope (shared 4.0): its downhill bottom edge 0.15 under the slope; it may sink into the rock
			local drop = m:GetPivot().Position - P -- (tag after planting, so the sway's pivot is where the foot now is)
			lively(live, "Sway", firNook and 0.04 or 0.05, firNook and 6.5 or 5.5, { Pivot = foot + drop }, rl)
			return m -- (Plaza.nooks parents it to World3)
		end,
```

Nooks in all: 8 (some may be dropped by the shared rules), 4 fir and 4 crystal, at most 80 parts, 8 Glass, 8 swaying
plants. In the cliffs' worst spots (rock jutting to |x| 94-95) a nook sinks partly into the rock; that is allowed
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

(pending)

## 9. The canyon walls: feature, strata, ledges, wall grass, the cascade, the two builds

(pending)

## 10. Particles, sky clouds, fallers, motion, glow and sound

(pending)

## 11. What is removed (by name)

(pending)

## 12. The BasePart budget (counted)

(pending)

## 13. The new mapcheck lines

(pending)

## 14. The screenshots that prove it

(pending)

## 15. Why it is calmer than before

(pending)
