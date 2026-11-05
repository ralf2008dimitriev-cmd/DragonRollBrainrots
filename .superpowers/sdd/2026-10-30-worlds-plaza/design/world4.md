IN PROGRESS (not yet critiqued; do not build from this yet)

# World 4, Volcano Ridge, in the Plaza way

(Builds on `design/shared.md`; section numbers like "shared 4.8" point there.)

## 1. What world 4 is, and what this doc changes

Volcano Ridge is dark rock and lava. Today it shouts: nine Neon lava streams with yellow cores wind over the floor,
6-7 Neon pools and ~30 crust plates sit on it, ~31 Neon zigzag veins per area glow on the walls, two full-height Neon
lava falls pour down both walls, 8 wall builds stand in the rock (4 `LairGate` with spikes and fire bowls, 4
`DragonSkull` with Neon eyes and drool), ~50 purple Blender props crowd the edges and wall tops, 17 vents smoke, the
LEVEL board has a Neon trim and Neon drips, and embers rise at rate 30.

The Plaza world 4 keeps the identity and calms the rest:
- **Kept as the signature:** dark rock walls (cliffs, strata and ash-coloured ground unchanged), ONE muted lava fall
  (the only Neon slab, shared 4.0), obsidian (two hand-built obsidian outcrops and shards in the nooks), smoking vents
  (a cinder-cone giant with the area's one smoke plume, two vent mounds with an ember glint), cooled lava seams and
  basalt columns on the walls (no Neon), a few small ember glints, rising embers (rate 12), falling ash (24), the
  rolling boulders (now hand-built basalt).
- **Gone:** every lava stream, pool and crust plate on the path, the Neon veins and ledges, one of the two falls, all
  8 old builds (the dragon skull and the dragon-lair gate above all), every Blender prop, the loud sign.
- **New, hand-built:** the Plaza LEVEL sign, gate and odds board in world 4's timber and stone; 8 nooks and 6 wall
  tops; obstacle looks sized to the colliders; a stone-and-timber **Forge** on the ground (replaces `LairGate`) and a
  timber **QuarryLedge** up the face (replaces `DragonSkull`).

Nothing gameplay moves: path, gates, the 15 colliders, egg spots and sizes, cliffs and wall grass are untouched (shared
2.1-2.2). Every new part is made with `deco`, from plain parts, and draws only from world 4's own streams
`Plaza.rng(4, 1..4)` (seeds 1401-1404).

## 2. Facts this doc builds on (zone 4 today)

Geometry (Config.Map, Util): zone 4 runs from z0 = `zoneStart(4)` = -910 (downhill edge, the level-4 speed gate) to
`zoneStart(5)` = -1190 (the level-5 gate). Floor `Util.TrackY(z) = (-70 - z) * 0.2142857`: 180.0 at z -910, 210.0 at
-1050, 240.0 at -1190. Slope 12.09 deg (`Util.TrackAngle`). Walls at x = +-110 (segment 4 = right, segment 6 =
left); wall tops (`WallGrass` top) at `TrackY(column z) + 71`; wall columns every 23.75 studs (z = -70 - 23.75 n).
`signZ(4)` = -914, so the LEVEL sign hangs at z -910.5 and the odds board stands at z -928 (left wall).

Colliders (build/map.luau 738-771; Spacing 28; global row numbers 21-29, worked out from the row loop and the lane
formula `rows % 5 + 1`, `(rows + 2) % 5 + 1`; lane centres x = -69.6, -34.8, 0, 34.8, 69.6, each +-4 from `rng`):

| Row (RowZ) | Lane / x | Kind |
|---|---|---|
| 21 (z -1175) | 2 / -34.8; 4 / +34.8 | random single (Rock, Log or Tree); **Landmark `Deco_Obsidian`** |
| 22 (z -1147) | 3 / 0; 5 / +69.6 | single; single |
| 23 (z -1119) | whole width | **RollingBoulder** (slider) |
| 24 (z -1091) | 5 / +69.6; 2 / -34.8 | single; single |
| 25 (z -1063) | 1 / -69.6; 3 / 0 | **Landmark `Deco_Vent`**; single |
| 26 (z -1035) | whole width | **RollingBoulder** |
| 27 (z -1007) | 3 / 0; 5 / +69.6 | **Giant** (Ball 14-18); **Landmark `Deco_Obsidian`** |
| 28 (z -979) | 4 / +34.8; 1 / -69.6 | single; **Landmark `Deco_Vent`** |
| 29 (z -951) | whole width | **RollingBoulder** |

So 15 colliders: 7 singles (the Rock/Log/Tree mix comes from `rng`, so the kit defines all three), 1 Giant, 4
Landmarks (Obsidian, Vent, Obsidian, Vent: `landmarkCount` order), 3 RollingBoulders. Collider sizes:
- Rock: Ball s = 4-9 at `TrackFrame(x, z) * (0, 0.3s, 0)`. Log: Cylinder 36 x 3.4 x 3.4, yaw 12-32 deg, centre 1.7 up.
  Tree (`TreeTrunk`): upright Cylinder 10s tall, 3s across, s = 0.85-1.3, bottom at the slope point under its centre.
- Giant: Ball s = 14-18 at `TrackFrame(x, z) * (0, 0.3s, 0)`.
- Landmark: a Block 0.92 x the planted prop's box (map.luau 669-676), yawed. From the props' base sizes
  (`ModelPalette.lua` 44, 51; the widest side scaled to s = 14-20): **Obsidian** box (s, 1.5s, 0.75s), so the collider
  is about 0.92s x 1.5s x 0.69s (12.9-18.4 wide, 21-30 tall, 9.7-13.8 deep); **Vent** box (s, 0.57s, s), collider
  0.92s x 0.57s x 0.92s (12.9-18.4 square, 8-11.4 tall).
- RollingBoulder: Ball 9, `BaseCF` at `TrackFrame(0, RowZ) * (0, 4.5, 0)`, Range 90; Obstacles.lua rolls it (it turns
  about its Z as it slides), so its look turns with it.

Eggs: 6 (2 Small, 2 Medium, 2 Large) anywhere at |x| <= 90, z -924 to -1176 (`erng`, clearSpot). The `egg` camera aims
at the first Large egg, about (-14.8, 212.4, -1061.2). The others are not known here, so the lava fall's spot is
picked at build time by the shared clearance test (section 9).

Palette and theme (frozen, shared 5.1): floor `Grass` (72, 58, 54); `Soil` (90, 50, 45); strata `Wall.Bands`
(45, 32, 30), (80, 40, 32), (30, 24, 24); cliffs tinted 60% toward Soil. `Fall` ash (120, 115, 115), (80, 75, 78),
(160, 155, 150). Particles `Embers`. Music and ambience unchanged.

## 3. Palette

`pal = Plaza.palette[4]` (shared 5.2, written by Task 0): stone (110, 100, 96), stoneDk (78, 70, 68), kerb (92, 84, 80),
wood (92, 70, 58), woodDk (60, 46, 40), rope (120, 110, 100), metal (58, 54, 56), brass (170, 130, 80), glow
(255, 170, 90), cloth (150, 72, 52), patch (52, 44, 42), track (60, 49, 46), rock (70, 60, 58), rockDk (48, 42, 42),
bark (60, 46, 40), cut (150, 110, 80), leaf (90, 100, 70), leaf2 (104, 112, 80), leaf3 (76, 86, 60), basalt
(88, 78, 74), ash (110, 104, 100), ember (255, 120, 50) (Neon only), water (190, 90, 60) (the lava fall, Neon), rim
(48, 42, 42), fall = the theme's ash.

World 4 adds these keys to its own entry (shared 5.2 allows it), as the first lines of its block, so Task 0's table
stays as written. HSV saturation in brackets (all <= 0.75, `plaza palette`):

```lua
local pal = Plaza.palette[4]
pal.obsidian, pal.obsidianHi = C(46, 42, 54), C(76, 70, 88)    -- glassy black, its lit face (0.22, 0.20)
pal.seam, pal.cinder, pal.dark = C(176, 96, 66), C(104, 72, 62), C(30, 26, 26) -- cooled lava, red cinder, pit (0.63, 0.40, 0.13)
pal.fireweed, pal.fireweed2 = C(172, 102, 118), C(190, 126, 140) -- the pioneer flower on cinders (0.41, 0.34)
```

Rule of thumb: rock and obstacles in basalt/stone with ash on their tops (so they read on the dark floor), timber in
the dark world-4 woods, plants in the olive leaves, light only from the lava fall and 8 small glowing points.

## 4. The kit and the builder (code shape)

One `do ... end` block in PLAZA AREAS after world 3's (shared 3.4), at most 40 locals. Exact shape:

```lua
do -- world 4, Volcano Ridge (design/world4.md)
	local pal = Plaza.palette[4]
	<the three palette lines of section 3>
	local kit = { pal = pal, rate = 12, coverCount = 1, nNook = { [-1] = 0, [1] = 0 }, nTop = { [-1] = 0, [1] = 0 }, nFeature = 0 }
	kit.emblem = function(gui) <section 5.2> end
	kit.nook = function(at, side, rd, rl) <section 6.1> end
	kit.wallTop = function(at, side, rd, rl) <section 6.2> end
	kit.Rock, kit.Log, kit.Tree, kit.Giant, kit.Landmark, kit.RollingBoulder = <section 7>
	kit.cover = function(at, ro) <section 7.8> end
	kit.feature = function(on, d, g, top, rw, rl) <section 8.2> end
	kit.builds = { { side = -1, z = -975, style = "Forge", W = 22, H = 16, up = 0, out = 2.2, draw = <section 10.1> },
		{ side = 1, z = -1128, style = "QuarryLedge", W = 20, H = 10, up = 41, out = 7.6, draw = <section 10.2> } }
	local function pickFall() <section 9.1> end
	Plaza.build[4] = function(k)
		local rd, rl, ro, rw = Plaza.rng(k, 1), Plaza.rng(k, 2), Plaza.rng(k, 3), Plaza.rng(k, 4)
		local sf = stadium:FindFirstChild("World" .. k)
		kit.cascade = pickFall() -- (draws nothing; colliders and eggs are already built)
		Plaza.levelSign(sf, k, kit, rl)
		Plaza.oddsBoard(sf, k, kit, rl)
		Plaza.gatePillars(sf, k, kit, rl)
		Plaza.walls(k, kit, rw, rl)
		Plaza.looks(k, kit, ro, rl)
		Plaza.nooks(sf, k, kit, rd, rl)
		Plaza.wallTops(sf, k, kit, rd, rl)
		Plaza.sky(sf, k, kit, rd)
		-- world 4 has no extras
	end
end
```

`kit.nNook`, `kit.nTop` (per side) and `kit.nFeature` are call counters that pick the piece kind (no random draws).
They start at 0 each build because PLAZA AREAS runs once per rebuild.

Two placement helpers, locals of the block, used by nooks and looks (they draw nothing):

```lua
-- an upright part at (x, the slope at z + h, z); a lying part on the slope (TrackFrame), `up` along its normal
local function stand(props, x, h, z, turn) props.CFrame = CFrame.new(x, Util.TrackY(z) + h, z) * (turn or CFrame.identity); return deco(props) end
local function flat(props, x, up, z, turn) props.CFrame = Util.TrackFrame(x, z) * CFrame.new(0, up, 0) * (turn or CFrame.identity); return deco(props) end
local DISC = A(0, 0, rad(90)) -- turns a Cylinder (Size = height, d, d) upright, as Plaza.disc does
```

And the area's one smoke plume (the old LIFE `puff` is deleted at the cleanup, so world 4 makes its own; mapcheck's
lively tally counts an Attachment named `Smoke` with an emitter):

```lua
local function smoke(p, at)
	local a = Instance.new("Attachment"); a.Name = "Smoke"; a.Parent = p; a.WorldCFrame = CFrame.new(at)
	local e = Instance.new("ParticleEmitter"); e.Name = "Smoke"; e.EmissionDirection = Enum.NormalId.Top; e.LightInfluence = 1
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(C(90, 85, 85)); e.Rate = 1.5
	e.Lifetime = NumberRange.new(3, 5); e.Speed = NumberRange.new(2, 3.5); e.SpreadAngle = Vector2.new(10, 10)
	e.Size = NumberSequence.new(1.5, 5); e.Transparency = NumberSequence.new(0.45, 1); e.Parent = a
end
```

## 5. LEVEL sign, gate surroundings, odds board

All three are the shared builders (shared 4.2-4.4); world 4 only gives colours, text and the emblem. Numbers below
are what they produce here (the beam's height comes from the raycasts at build time).

### 5.1 LEVEL sign (`Plaza.levelSign`, Model `LevelSign` in `Stadium/World4`, 11 parts)
- z: `zs = signZ(4) + 3.5 = -910.5`. Board centre `yb = Util.TrackY(-914) + 50 = 230.86`.
- Support: rays down at x = -104 and +104, z -910.5, hit the `WallGrass` of the column at z -925 (its slab is 36-40
  wide, so it covers -910.5): top about 254.2 on both walls (falls back to `TrackY(zs) + 71` = 251.1 if a ray misses).
  `SignPad` x2: 5 x (top + 0.8 - hit.Y) x 5 at x = +-104, `pal.stoneDk` (78, 70, 68). `SignBeam` 216 x 2.4 x 2.4 at
  (0, top + 2.0, -910.5) (about y 256.2), `pal.wood` (92, 70, 58). `BeamCap` x2 0.4 x 2.8 x 2.8 at x = +-108.2,
  `pal.woodDk` (60, 46, 40).
- `SignHang` (swings `rad(1)`, 6 s, Pivot `CFrame.new(0, top + 0.8, -910.5)`): `LevelBoard` 60 x 13 x 0.6 at
  (0, 230.86, -910.5), `pal.wood`; `BoardCap` 61.2 x 0.5 x 1.1 on its top edge, `pal.woodDk`; `SignRope` x2
  0.35 x ~17.1 x 0.35 at x = +-24, `pal.rope` (120, 110, 100) (reads as iron rope, today's chain calmed); `RopeHook`
  x2 0.5 x 0.6 x 0.5, `pal.metal` (58, 54, 56).
- Faces (both sides, cream panel, PixelsPerStud 18): "LEVEL 4" (SUB, 0.16 at y 0.2), "VOLCANO RIDGE" (INK, 0.4 at
  y 0.5), "500 SPEED" (`Util.Format(500)`, INK, body font, 0.15 at y 0.85), red dash at y 0.72. No Neon, no theme font.

### 5.2 Gate surroundings (`Plaza.gatePillars`, Model `GatePillars` at z0 = -910, 18 parts)
- Pillars at x = -97.8 and +97.8, every part centred at z = -910 exactly; bottom at `TrackY(-907.5) - 0.1 = 179.36`.
- Each pillar, bottom up: `Plinth` 5 x 1.4 x 5 `pal.stoneDk` (78, 70, 68); `GatePillar` 3.4 x 22 x 3.4 `pal.stone`
  (110, 100, 96); `Capital` 4.6 x 1 x 4.6 `pal.stoneDk`; `LanternBase` 1.8 x 0.35 x 1.8 `pal.metal`; `GateLantern`
  1.2 x 1.6 x 1.2 Neon `pal.glow` (255, 170, 90), `glow(p, 5, 0.3, rl)`; `LanternCap` 1.7 x 0.45 x 1.7 `pal.metal`;
  `LanternTop` Ball 0.45 `pal.brass` (170, 130, 80). About 27.4 tall: dark stone, warm lamp, like the hub's gate.
- Banners: `BannerBar` 2.8 x 0.18 x 0.18 `pal.metal` at y = 179.36 + 17 = 196.36, z -908.15; `GateBanner` Model with
  `Cloth` 2.4 x 8 x 0.1 in `pal.cloth` (150, 72, 52), a muted brick red; Swing 0.12 rad, 4.5 s (shared). The `Gate`
  part itself (ForceField) is untouched.
- **Emblem: a cream flame** (`kit.emblem(gui)`; gui = the cloth's SurfaceGui, Face Back, 40 px per stud, so 96 x 320
  px). Four Frames, BorderSizePixel 0, AnchorPoint (0.5, 0.5):

| Frame | Position | Size (px) | Rotation | Colour | Corner | ZIndex |
|---|---|---|---|---|---|---|
| `FlameRound` | UDim2.new(0.5, 0, 0.44, 0) | 40 x 40 | 0 | (247, 240, 225) | UICorner UDim.new(0.5, 0) | 1 |
| `FlameTip` | UDim2.new(0.5, 0, 0.44, -15) | 28 x 28 | 45 | (247, 240, 225) | none | 1 |
| `FlameCore` | UDim2.new(0.5, 0, 0.44, 6) | 16 x 16 | 0 | `pal.cloth` | UICorner UDim.new(0.5, 0) | 2 |
| `FlameCoreTip` | UDim2.new(0.5, 0, 0.44, 0) | 11 x 11 | 45 | `pal.cloth` | none | 2 |

  A cream teardrop about 40 px wide and 55 px tall (1 x 1.4 studs, the size of the hub's leaf) with a smaller inner
  flame cut out in the cloth colour. A flame, never a creature (shared 4.3).

### 5.3 Odds board (`Plaza.oddsBoard`, Model `OddsBoard` at zo = -928, left wall, 7 parts)
- `OddsSign` 0.5 x 9 x 13 at x = -95.6, bottom 4 above `TrackY(-921.5)` = 182.46, so centre y 190.96, `pal.wood`
  (92, 70, 58) (luminance 0.29 > 0.15: mapcheck's "odds board themed" holds).
- `OddsPost` x2 0.8 x h x 0.8 at x = -96.5, z = -921.1 and -934.9, from the ground (sunk 0.1) to y 196.46,
  `pal.woodDk`; `OddsCap` 1.4 x 0.5 x 15.2 at x = -96.0, `pal.woodDk`; `OddsLamp`: `LampBase` 0.9 x 0.25 x 0.9
  `pal.metal`, `LampGlass` 0.7 x 0.9 x 0.7 Neon `pal.glow` (`glow(p, 5, 0.3, rl)`), `LampHat` 1 x 0.3 x 1 `pal.metal`.
- Panel (Right face): "LAVA EGG", a red dash, then four rows in `Config.RarityOrder` order: RARE 35%, EPIC 35%,
  LEGENDARY 22%, MYTHIC 8%, each with its rarity-coloured dot (Rare (60, 140, 255), Epic (170, 80, 255),
  Legendary (255, 150, 30), Mythic (255, 50, 50)), names and percents in INK.

## 6. Path-edge nooks and wall tops

### 6.1 Nooks (`kit.nook`, 8 spots from `Plaza.nooks`, 7-9 parts each)
Spots (shared 4.5): z = -910 - 35(i + 0.5) +- 6 (rd): -927.5, -962.5, -997.5, -1032.5, -1067.5, -1102.5, -1137.5,
-1172.5; side = right for even i, left for odd i. Spot 0 and spot 7 lie within 20 of a gate line, so they move 12
toward the zone's middle (about -939.5 and -1160.5); spots near the Forge, the QuarryLedge or the pool move or drop
as shared 4.5 says (4-8 nooks stand).

Kind by side and call (`kit.nNook[side]` counts calls; no draws): right side A, C, B, D; left side B, D, A, C (each
wall gets one of each). `kit.nook(at, side, rd, rl)`: z = `at.Position.Z`; build Model `Nook` with
`WorldPivot = CFrame.new(side * 99, Util.TrackY(z), z)` and return it (Plaza.nooks parents it). Every part is placed
with `stand` or `flat` (section 4) at x = `side * (99 - inn)` and z + dz: `inn` is how far the part's centre stands in
from x = +-99 toward the path. Every part keeps `inn + Size.X / 2 <= 3.4`, so its box stays at |x| >= 95.6 (roll zone
rule, shared 4.0), and every centre at |x| <= 99.4 (<= 109). Each nook is under 6 tall and under 10 long in z. The plant
group in each is one Model that sways from its foot: `lively(m, "Sway", amp, period, { Pivot = foot }, rl)`, where
`foot = CFrame.new(side * (99 - inn), Util.TrackY(z + dz), z + dz)` of its first part.

**A, "basalt and shrub" (8 parts; Model `Shrub` = parts 5-8, Sway 0.05 rad, 6 s)**

| # | Name | Shape, Size (x, y, z) | Place | inn | h / up | dz | Colour |
|---|---|---|---|---|---|---|---|
| 1 | NookStone | Block 3.0, 2.2, 4.0 | flat | 0.4 | 1.0 | -1.6 | basalt |
| 2 | NookStone | Block 2.0, 1.4, 2.6 | flat | 1.4 | 0.6 | 1.4 | rockDk |
| 3 | NookStone | Block 1.4, 3.6, 1.6 | stand | -0.4 | 1.6 | -3.8 | rock |
| 4 | Ash | Block 2.6, 0.3, 3.2 | flat | 0.4 | 2.2 | -1.6 | ash |
| 5 | Stem | Block 0.4, 1.4, 0.4 | stand | 1.2 | 0.6 | 3.6 | bark |
| 6 | Leaves | Ball 2.4, 2.0, 2.4 | stand | 1.2 | 2.0 | 3.6 | leaf |
| 7 | Leaves | Ball 1.8, 1.5, 1.8 | stand | 0.8 | 2.9 | 3.0 | leaf2 |
| 8 | Leaves | Ball 1.6, 1.3, 1.6 | stand | 1.6 | 1.7 | 4.1 | leaf3 |

**B, "obsidian shards" (7 parts; Model `Tuft` = parts 6-7, Sway 0.06, 5 s)**

| # | Name | Shape, Size | Place | inn | h / up | dz | Colour |
|---|---|---|---|---|---|---|---|
| 1 | Shard | Block 1.6, 5.4, 1.8 | stand, turn `A(rad(6), 0, 0)` | 0.2 | 2.6 | -1.2 | obsidian |
| 2 | Shard | Block 1.4, 3.8, 1.5 | stand, turn `A(rad(-8), 0, 0)` | 1.0 | 1.8 | 0.6 | obsidianHi |
| 3 | Shard | Block 1.2, 2.4, 1.3 | stand | 1.7 | 1.1 | -2.6 | obsidian |
| 4 | ShardCap | Block 1.7, 0.25, 1.9 | `CFrame = shard1.CFrame * CFrame.new(0, 2.82, 0)` | - | - | - | ash |
| 5 | AshMound | Ball 3.0, 0.8, 4.4 | flat | 1.0 | 0.15 | 0.2 | ash |
| 6 | Blade | Block 0.3, 1.6, 0.8 | stand | 1.8 | 0.7 | 2.8 | leaf2 |
| 7 | Blade | Block 0.8, 1.3, 0.3 | stand | 1.8 | 0.55 | 2.9 | leaf3 |

(The shards lean along the wall, a turn about world X, so their x extent does not grow.)

**C, "ember vent" (9 parts; Model `Tuft` = parts 8-9, Sway 0.06, 5 s)**: a knee-high cinder cone with one glint.

| # | Name | Shape, Size | Place | inn | h / up | dz | Colour |
|---|---|---|---|---|---|---|---|
| 1 | VentBase | Cylinder 0.9, 4.2, 4.2 | flat, turn `DISC` | 1.2 | 0.35 | 0 | rockDk |
| 2 | VentMid | Cylinder 0.8, 2.8, 2.8 | flat, `DISC` | 1.2 | 1.1 | 0 | rock |
| 3 | VentTop | Cylinder 0.6, 1.8, 1.8 | flat, `DISC` | 1.2 | 1.75 | 0 | basalt |
| 4 | VentPit | Cylinder 0.08, 1.1, 1.1 | flat, `DISC` | 1.2 | 2.06 | 0 | dark |
| 5 | NookEmber | Ball 0.8 | flat | 1.2 | 2.1 | 0 | ember, **Neon**, `glow(p, 4.5, 0.35, rl)` |
| 6 | NookStone | Block 1.4, 0.9, 1.2 | flat | 0.6 | 0.35 | -3.1 | basalt |
| 7 | NookStone | Block 1.0, 0.7, 1.0 | flat | 1.8 | 0.25 | 2.9 | rockDk |
| 8 | Blade | Block 0.3, 1.5, 0.8 | stand | 0.4 | 0.65 | 3.6 | leaf2 |
| 9 | Blade | Block 0.8, 1.2, 0.3 | stand | 0.4 | 0.5 | 3.7 | leaf3 |

**D, "fireweed" (9 parts; Model `Fireweed` = parts 3-9, Sway 0.05, 5.5 s)**: the pioneer flower of burnt ground.

| # | Name | Shape, Size | Place | inn | h / up | dz | Colour |
|---|---|---|---|---|---|---|---|
| 1 | NookStone | Block 2.4, 1.6, 3.0 | flat | 0.6 | 0.7 | -2.6 | basalt |
| 2 | NookStone | Block 1.4, 1.0, 1.6 | flat | 1.6 | 0.4 | 0.2 | stone |
| 3 | Stem | Block 0.25, 3.2, 0.25 | stand | 1.2 | 1.5 | 1.8 | leaf3 |
| 4 | Stem | Block 0.25, 4.0, 0.25 | stand | 1.8 | 1.9 | 2.6 | leaf3 |
| 5 | Stem | Block 0.25, 2.6, 0.25 | stand | 0.8 | 1.2 | 3.2 | leaf3 |
| 6 | Bloom | Block 0.55, 1.3, 0.55 | stand | 1.2 | 3.55 | 1.8 | fireweed |
| 7 | Bloom | Block 0.55, 1.5, 0.55 | stand | 1.8 | 4.4 | 2.6 | fireweed2 |
| 8 | Bloom | Block 0.5, 1.1, 0.5 | stand | 0.8 | 2.9 | 3.2 | fireweed |
| 9 | Leaves | Ball 2.0, 0.8, 2.0 | stand | 1.3 | 0.35 | 2.5 | leaf |

8 nooks = 2 of each kind: 66 parts at most, 2 Neon glints (both kind C), 8 movers.

### 6.2 Wall tops (`kit.wallTop`, 6 spots from `Plaza.wallTops`, 6-10 parts each)
Spots (shared 4.5): z = -933, -979.7, -1026.4, -1073.1, -1119.8, -1166.5; side left, right, left, right, left, right;
x = side * (103 +- 2) (rd); `at` = the `WallGrass` top straight under it. Kind by side and call (`kit.nTop[side]`):
left Pine, PinePair, Columns; right Columns, PinePair, Pine. `kit.wallTop(at, side, rd, rl)` builds Model `WallTop`
with `WorldPivot = CFrame.new(at.Position)` (mapcheck wants the pivot on the grass) and returns it. Offsets (o, h, dz):
world x = at.X + side * o (o > 0 is away from the path), y = at.Y + h, z = at.Z + dz; o stays in -2..+4.5, so every
centre is at 99 <= |x| <= 109.5. All parts upright; Cylinders take the `DISC` turn (upright axis, Size = height, d, d).

**Pine (6 parts; the whole `WallTop` sways 0.03 rad, 7 s, Pivot = its pivot), 12.4 tall: a stone pine, a tall bare
trunk under a flat olive crown dusted with ash** (the pine of volcanic slopes):

| # | Name | Size | o, h, dz | Colour |
|---|---|---|---|---|
| 1 | Trunk | Cylinder 10, 1.2, 1.2 | 0, 4.9, 0 | bark |
| 2 | Crown | Cylinder 1.6, 7.6, 7.6 | 0.3, 10.4, 0 | leaf |
| 3 | Crown | Cylinder 1.2, 5.0, 5.0 | 0.8, 11.6, -0.8 | leaf2 |
| 4 | Crown | Cylinder 1.1, 4.6, 4.6 | -0.9, 9.0, 1.4 | leaf3 |
| 5 | AshDust | Cylinder 0.2, 3.6, 3.6 | 0.8, 12.3, -0.8 | ash |
| 6 | Branch | `Plaza.stick(deco, {...}, from (0, 7.4, 0) to (-0.8, 8.6, 1.4), 0.5)` | - | bark |

**PinePair (10 parts; two Models `Pine`, each sways 0.03 rad, 6.5 s from its own foot), 10 tall:** two smaller
pines without the branch, the first at (o -1.2, dz -2.8), the second at (o 1.4, dz 3.0). Exact parts: Trunk Cylinder
(8, 1.0, 1.0) at h 3.9; Crown (1.3, 6.0, 6.0) at (+0.25, 8.3, 0); Crown (1.0, 4.0, 4.0) at
(+0.6, 9.3, -0.6); Crown (0.9, 3.6, 3.6) at (-0.7, 7.2, 1.1); AshDust (0.2, 2.8, 2.8) at (+0.6, 9.9, -0.6) for the
first; Trunk (6.5, 0.85, 0.85) at h 3.15; Crown (1.1, 4.9, 4.9) at (+0.2, 6.75, 0); Crown (0.8, 3.2, 3.2) at
(+0.5, 7.6, -0.5); Crown (0.75, 3.0, 3.0) at (-0.6, 5.85, 0.9); AshDust (0.2, 2.3, 2.3) at (+0.5, 8.1, -0.5) for the
second (offsets added to each tree's own o and dz).

**Columns (10 parts; Model `Tuft` = parts 9-10 sways 0.06, 5 s), 13.2 tall: a tight cluster of basalt columns**

| # | Name | Size | o, h, dz | Colour |
|---|---|---|---|---|
| 1 | Column | Block 2.0, 11.0, 2.0 | 0, 5.4, 0 | basalt |
| 2 | Column | Block 1.8, 8.0, 1.8 | 1.9, 3.9, 0.6 | rock |
| 3 | Column | Block 1.9, 13.0, 1.9 | -0.6, 6.4, 1.95 | stone |
| 4 | Column | Block 1.7, 6.0, 1.7 | 1.2, 2.9, -1.9 | rockDk |
| 5-8 | ColumnCap | Block (column X + 0.2), 0.3, (column Z + 0.2) | the column's o and dz, h = its top + 0.15 (11.05, 8.05, 13.05, 6.05) | ash |
| 9 | Blade | Block 0.3, 1.6, 0.8 | -1.6, 0.7, -1.6 | leaf2 |
| 10 | Blade | Block 0.8, 1.3, 0.3 | -1.6, 0.55, -1.5 | leaf3 |

6 wall tops: 52 parts, no Neon, 8 movers (Pine 1 + PinePair 2 + Columns 1, twice).

## 7. Obstacle looks, footing and cover

(pending)

## 8. Canyon walls: features, strata, ledges, wall grass

(pending)

## 9. The lava fall (the one cascade)

(pending)

## 10. The two wall builds

(pending)

## 11. Sky, particles, fallers, motion, glow, sounds

(pending)

## 12. What is removed

(pending)

## 13. Part budget

(pending)

## 14. mapcheck: the new lines

(pending)

## 15. Screenshots that prove it

(pending)

## 16. Why it is calmer than before

(pending)
