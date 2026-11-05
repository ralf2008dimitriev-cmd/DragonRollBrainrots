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

`Plaza.looks` (shared 4.8) calls `kit[Kind](c, ro, rl)` for each of the 15 colliders, names the returned Model
`Look`, parents it to the collider and sets `c.Transparency = 1`. Each kit function builds its parts with `deco` into a
new Model and returns it. "In c's frame" means `CFrame = c.CFrame * CFrame.new(offset) * (turn)`; no part is turned
about the vertical inside a look (shared 4.8), so mapcheck's footprint measure is honest. Upright looks set
`m.WorldPivot` to their ground point, then call `plant(m)` (no draws). Themed variants (`Rock_Meatball`,
`Rock_CoffeeCup`, `Log_Baguette`, `Boulder_Pizza`): none any more; such a collider gets its kind's look below.

### 7.1 Rock: a basalt boulder dusted with ash (3 parts), s = `c.Size.X` (4-9)

| # | Name | Shape, Size | Offset in c's frame | Colour |
|---|---|---|---|---|
| 1 | Stone | Ball s, 0.72s, 0.92s | 0, -0.08s, 0 | basalt if `ro:NextNumber() < 0.5`, else stone |
| 2 | Stone | Ball 0.5s, 0.42s, 0.48s | 0.25s, -0.2s, 0.24s | rockDk |
| 3 | AshCap | Ball 0.6s, 0.14s, 0.5s | -0.06s, 0.27s, -0.05s | ash |

The main stone's bottom is 0.14s under the slope (like the collider's 0.2s). Footprint s x 0.94s = 0.94 of the
collider's (mapcheck wants 0.75-1.25); nothing passes the collider's X or Z extent.

### 7.2 Log: a charred log (5 parts), in c's frame (its X runs along the log)

| # | Name | Shape, Size | Offset | Colour |
|---|---|---|---|---|
| 1 | Trunk | Cylinder 36, 3.2, 3.2 | 0, -0.1, 0 | bark |
| 2, 3 | EndCut | Cylinder 0.3, 3.0, 3.0 | +-17.9, -0.1, 0 | cut |
| 4 | AshPatch | Block 3.6, 0.24, 1.5 | -7, 1.52, 0.2 | ash |
| 5 | AshPatch | Block 2.8, 0.24, 1.3 | 6.5, 1.52, -0.25 | ash |

Footprint 36.1 x 3.2 = 0.94. No Footing, no Cover (shared 4.8).

### 7.3 Tree: a stone pine (6 parts), s = `c.Size.X / 10` (0.85-1.3)
Foot = `CFrame.new(c.Position.X, c.Position.Y - c.Size.X / 2, c.Position.Z)` (the trunk's bottom centre). Offsets
from the foot, upright; Cylinders take `DISC`:

| # | Name | Shape, Size | Offset | Colour |
|---|---|---|---|---|
| 1 | Trunk | Cylinder 10s, 3s, 3s (the collider's size) | 0, 5s, 0 | bark |
| 2 | Crown | Cylinder 1.5s, 7s, 7s | 0, 10s, 0 | leaf |
| 3 | Crown | Cylinder 1.2s, 4.6s, 4.6s | 0.5s, 11.1s, -0.4s | leaf2 |
| 4 | Crown | Cylinder 1.1s, 4.4s, 4.4s | -1.5s, 8.6s, 1.1s | leaf3 |
| 5 | AshDust | Cylinder 0.25, 3.4s, 3.4s | 0.5s, 11.8s, -0.4s | ash |
| 6 | Branch | `Plaza.stick(deco, { Name = "Branch", Color = pal.bark }, foot * (0, 7.2s, 0), foot * (-1.3s, 8.3s, 0.9s), 0.5s)` | - | bark |

Crown 7s across (shared: 6-8s), its lowest part at 8.05s (>= 6s), and below 6s nothing passes the trunk. Then
`m.WorldPivot = foot; plant(m); lively(m, "Sway", 0.025, 6, { Pivot = m:GetPivot() }, rl)` (the whole look sways 1.4
deg from its foot, like the hub's trees; the collider never moves).

### 7.4 Giant: a cinder cone with the area's one smoke plume (11 parts), s = `c.Size.X` (14-18)
Foot = `CFrame.new((c.CFrame * CFrame.new(0, -0.3 * s, 0)).Position)` (the slope point under the ball). Offsets from
the foot, upright, Cylinders with `DISC`:

| # | Name | Shape, Size | Offset | Colour |
|---|---|---|---|---|
| 1 | ConeBase | Cylinder 0.3s, 0.94s, 0.94s | 0, 0.15s, 0 | basalt |
| 2 | ConeMid | Cylinder 0.22s, 0.72s, 0.72s | 0, 0.39s, 0 | cinder |
| 3 | ConeTop | Cylinder 0.18s, 0.5s, 0.5s | 0, 0.57s, 0 | basalt |
| 4 | Rim | Cylinder 0.1s, 0.36s, 0.36s | 0, 0.69s, 0 | rockDk |
| 5 | Crater | Cylinder 0.06, 0.24s, 0.24s | 0, 0.74s, 0 | dark |
| 6 | CraterEmber | Ball 2.2 | 0, 0.74s + 0.5, 0 | ember, **Neon** |
| 7-9 | AshStreak | Block 0.16s, 0.12, 0.1s | (0.36s, 0.3s + 0.06, 0), (-0.3s, 0.3s + 0.06, 0.2s), (0.05s, 0.3s + 0.06, -0.38s) | ash |
| 10 | Cinder | Block 1.6, 1.0, 1.4 | 0.44s, 0.4, 0.22s | cinder |
| 11 | Cinder | Block 1.2, 0.8, 1.1 | -0.24s, 0.3, -0.42s | rockDk |

On `CraterEmber`: `glow(p, 5, 0.3, rl)`; a `PointLight` (Range 16, Brightness 0.7, Color `pal.ember`); and
`smoke(p, p.Position + Vector3.new(0, 0.8, 0))` (section 4). Then `m.WorldPivot = foot; plant(m)`. About 0.8s tall,
like the old volcano. In the ball's tilted frame the footprint is about 0.94s x 0.98s = 0.92.

### 7.5 Landmark `Deco_Obsidian`: an obsidian outcrop (10 parts)
X, Y, Z = `c.Size` (about 12.9-18.4, 21-30, 9.7-13.8). Offsets in c's frame (the yawed upright box, centre at its
middle):

| # | Name | Shape, Size | Offset | Turn | Colour |
|---|---|---|---|---|---|
| 1 | Base | Block X, 0.1Y, Z | 0, -0.45Y, 0 | - | rockDk |
| 2 | Shard | Block 0.38X, 0.92Y, 0.45Z | -0.18X, 0.04Y, -0.1Z | `A(0, 0, rad(2))` | obsidian |
| 3 | Shard | Block 0.3X, 0.66Y, 0.42Z | 0.12X, -0.09Y, 0.14Z | `A(rad(-2), 0, 0)` | obsidianHi |
| 4 | Shard | Block 0.26X, 0.44Y, 0.36Z | 0.34X, -0.2Y, -0.18Z | - | obsidian |
| 5 | Shard | Block 0.22X, 0.3Y, 0.3Z | -0.38X, -0.27Y, 0.28Z | - | obsidianHi |
| 6-8 | ShardCap | Block (shard X + 0.1), 0.3, (shard Z + 0.1) | on shards 2, 3, 4: `shard.CFrame * CFrame.new(0, shard.Size.Y / 2 + 0.1, 0)` | (the shard's) | ash |
| 9 | Chip | Block 1.4, 0.8, 1.2 | 0.3X, -0.4Y + 0.4, 0.32Z | - | obsidian |
| 10 | Chip | Block 1.0, 0.6, 0.9 | -0.1X, -0.4Y + 0.3, -0.38Z | - | obsidianHi |

Every shard's bottom is at -0.42Y (sunk into the base); the tallest reaches the box's top. Stepped shards, not a figure
(shared 4.8). Footprint exactly the base's = 1.0. Then `m.WorldPivot = c.CFrame * CFrame.new(0, -Y / 2, 0); plant(m)`.
No Neon.

### 7.6 Landmark `Deco_Vent`: a vent mound with an ember in its pit (9 parts)
X, Y, Z = `c.Size` (about 12.9-18.4, 8-11.4, X = Z); d = `math.min(X, Z)`. Offsets in c's frame, Cylinders `DISC`:

| # | Name | Shape, Size | Offset | Colour |
|---|---|---|---|---|
| 1 | MoundBase | Cylinder 0.42Y, d, d | 0, -0.29Y, 0 | rock |
| 2 | MoundMid | Cylinder 0.32Y, 0.72d, 0.72d | 0, 0.06Y, 0 | basalt |
| 3 | MoundTop | Cylinder 0.26Y, 0.46d, 0.46d | 0, 0.33Y, 0 | cinder |
| 4 | VentPit | Cylinder 0.3, 0.3d, 0.3d | 0, 0.47Y, 0 | dark |
| 5 | VentEmber | Ball 1.6 | 0, 0.47Y + 0.35, 0 | ember, **Neon**, `glow(p, 4.5, 0.35, rl)` |
| 6 | AshPatch | Block 0.22d, 0.25, 0.14d | 0.4d, -0.08Y + 0.1, -0.1d | ash |
| 7 | AshPatch | Block 0.22d, 0.25, 0.14d | -0.25d, -0.08Y + 0.1, 0.33d | ash |
| 8 | Cinder | Block 1.4, 0.9, 1.2 | 0.4d, -0.5Y + 0.4, 0.4d | cinder |
| 9 | Cinder | Block 1.0, 0.7, 0.9 | -0.42d, -0.5Y + 0.3, -0.38d | rockDk |

Footprint d x d = 1.0 of the square box. Then `m.WorldPivot = c.CFrame * CFrame.new(0, -Y / 2, 0); plant(m)`.

### 7.7 RollingBoulder: a basalt boulder (4 parts), in c's frame at rest (c sits at its `BaseCF` when the map builds)

| # | Name | Shape, Size | Offset | Colour |
|---|---|---|---|---|
| 1 | Basalt | Ball 8.8 | 0, 0, 0 | basalt |
| 2 | Chip | Ball 3.2, 2.0, 3.0 | 1.6, 3.4, 0.8 | rockDk |
| 3 | Chip | Ball 2.8, 2.6, 2.0 | -2.6, -1.0, -3.3 | stone |
| 4 | AshPatch | Ball 4.2, 1.0, 3.6 | -1.2, 3.95, -0.6 | ash |

`Plaza.looks` unanchors, makes Massless and welds every part to the collider (shared 4.8). Obstacles.lua rolls the
collider, so the chips and the ash patch turn with it and show the roll. Nothing tagged `Lively`, no `Glow`.
Footprint 8.8 x 8.8 = 0.96.

### 7.8 Footing, cover, sweep tracks
- `Footing` (shared `Plaza.footing`): one slab under each standing obstacle (Rocks, Trees, the Giant, the 4
  Landmarks), `pal.patch` (52, 44, 42), scorched ground a shade darker than the floor.
- Cover: `kit.coverCount = 1`. One small cinder clump (2 parts) beside each standing obstacle where shared 4.8 finds a
  clear spot; none at logs and sliders:

```lua
kit.cover = function(at, ro)
	local t = at * A(0, ro:NextNumber(0, math.pi * 2), 0)
	deco({ Name = "Cover", Size = Vector3.new(1.5, 0.55, 1.2), CFrame = t * CFrame.new(0, 0.18, 0), Color = pal.rockDk, CastShadow = false, Parent = obstacles })
	deco({ Name = "Cover", Size = Vector3.new(0.85, 0.4, 0.75), CFrame = t * CFrame.new(0.55, 0.42, 0.25), Color = pal.ash, CastShadow = false, Parent = obstacles })
end
```
  At most 0.62 tall, inside a 1.3-stud circle round `at`. Today: 5-12 ash chunks per obstacle, 40% with a Neon ember.
- `SweepTrack` (shared): one 188 x 0.3 x 10 strip at each boulder row (z -1119, -1035, -951), `pal.track`
  (60, 49, 46).

## 8. Canyon walls: features, strata, ledges, wall grass

### 8.1 What stays and what goes
- `Cliff` chunks and `WallGrass` slabs: unchanged (gameplay, drng); their colours stay (Soil tint, `Grass` (72, 58, 54)).
- `WallGrassEdge` tongues: unchanged (kept).
- `Strata`: kept as built, colours `Wall.Bands` (45, 32, 30), (80, 40, 32), (30, 24, 24) at 12, 27 and 46 over the
  ground (about 72 in area 4; mapcheck still wants >= 20).
- `WallLedge`, `WallLedgeTop`, `WallLedgeTuft` (about 15 floating shelves): removed by the strip, not rebuilt.
- `WallVein` and `WallVeinGlow` (about 31 Neon zigzags of 6-11 segments, 30% with Neon pockets: about 340 Neon parts):
  removed; replaced by the features below, which have no Neon at all.

### 8.2 Features (`kit.feature(on, d, g, top, rw, rl)`, one every ~48 studs per wall, 8-12 in the area)
`Plaza.walls` gives the spots (shared 4.9: d from 20 studs in, step `48 * rw:NextNumber(0.85, 1.15)`, skipping 14 studs
round the fall's sheet and W/2 + 6 round each build). The kinds alternate by call (`kit.nFeature`): odd calls
**BasaltRelief**, even calls **Seam**. Each is a Model under `design` (parent the Model to `design`, then move each part
`on.stick` returns into it; destroy the Model if no part stuck). **Every part sits between g + 34 and g + 64**, above
the roll zone's height band wherever the rock stands, and is stuck on the rock with `on.stick` (out <= 0.6), so its
centre is at |x| >= 89 like today's veins (mapcheck "wall design hugs the cliffs").

**BasaltRelief** (7 parts): columnar jointing set into the face.
```lua
local base = g + 34 + rw:NextNumber(0, 6)
local H = { 14, 10, 16, 8, 12 }
for i = 1, 5 do -- five columns side by side, 1.9 apart along the wall
	local h = H[i] * rw:NextNumber(0.85, 1.1)
	local p = on.stick({ Name = "Column", Size = Vector3.new(1.8, h, 1.0), Color = ({ pal.basalt, pal.rock, pal.stone, pal.rockDk, pal.basalt })[i] },
		d + (i - 3) * 1.9, base + h / 2, 0.5)
	if p and (i == 1 or i == 3) then -- an ash ledge on two tops
		deco({ Name = "ColumnCap", Size = Vector3.new(2.0, 0.3, 1.2), CFrame = p.CFrame * CFrame.new(0, h / 2 + 0.15, 0), Color = pal.ash, CastShadow = false, Parent = <the Model> })
	end
end
```
Highest top: g + 40 + 17.6 = g + 57.6 (< g + 64).

**Seam** (6 parts): a cooled lava vein, rust on the dark rock, no glow.
```lua
local y = g + rw:NextNumber(58, 63)
local p0 = on.rock(d, y)
for i = 1, 4 do -- four segments zigzagging down, like the old zigzag but calm and not Neon
	local d2, y2 = d + rw:NextNumber(-3, 3), y - rw:NextNumber(4, 6)
	local p1, n = on.rock(d2, y2)
	if not (p0 and p1) then break end
	local mid, dir = (p0 + p1) / 2 + n * 0.15, p1 - p0
	deco({ Name = "SeamLine", Size = Vector3.new(0.7, dir.Magnitude + 0.4, 0.3), CFrame = CFrame.lookAt(mid, mid + n, dir.Unit), Color = pal.seam, CastShadow = false, Parent = <the Model> })
	if i == 2 or i == 4 then -- a darker crust patch at two bends
		deco({ Name = "SeamCrust", Size = Vector3.new(1.6, 1.2, 0.25), CFrame = CFrame.lookAt(p1 + n * 0.12, p1 + n), Color = pal.rockDk, CastShadow = false, Parent = <the Model> })
	end
	p0, d, y = p1, d2, y2
end
```
Lowest point: g + 58 - 24 = g + 34. (The old `zigzag` used exactly this stick-and-lookAt pattern, map.luau 1404-1419.)

## 9. The lava fall (the one cascade)

`kit.cascade = { side = <picked>, z = <picked>, style = "Lava", water = pal.water, rim = pal.rim }`, built by the old
`cascade()` on world 4's wall stream (shared 4.9): a Neon sheet 8-11 wide from the ground to the wall top in muted lava
(190, 90, 60), its spout, 2 dark `CascadeEdge` crusts (60, 30, 25), 6 Neon `FallStreak`s (255, 220, 90) that slide
down (Falls.client), the round Neon `CascadePool` (r 7-8.5) in (190, 90, 60), 14 `PoolRim` stones in `pal.rim`
(48, 42, 42) lowered flat by `Plaza.walls`, 2 Neon `PoolRipple`s, 5 dark `PoolSplash` plates, the `Flow` and
`Embers` emitters, and its `LavaFall` sound (0.7, heard 140 studs). 32 parts, 11 Neon: the one Neon slab of the map.

### 9.1 Where: picked at build time by shared 4.9's test (draws nothing)
The colliders were worked out in section 2; the eggs are not known here. The candidates sit where no collider can be
(right wall between the boulder row at -1035 and row 24's lane-5 obstacle at -1091, which a 36-stud log can reach to
about (88.9, -1081.5); left wall between the boulder row at -1035 and row 28's vent at -979, whose turned box can reach
about (-73.6, -992)). `pickFall` takes the first candidate that passes all three tests:

```lua
local FALLS = { { 1, -1060 }, { 1, -1056 }, { -1, -1010 }, { -1, -1006 }, { -1, -1014 } }
local function pickFall()
	for _, f in ipairs(FALLS) do
		local side, z = f[1], f[2]
		local at = Vector3.new(side * 85.5, Util.TrackY(z) + 2, z)
		local ok = true
		for _, p in ipairs(workspace:GetPartBoundsInRadius(at, 16)) do -- no collider box within 16 studs
			if CS:HasTag(p, "Obstacle") then ok = false end
		end
		for _, s in ipairs(CS:GetTagged("Slider")) do -- no sweeper row within 19 studs in z
			if math.abs(s:GetAttribute("RowZ") - z) < 19 then ok = false end
		end
		for _, e in ipairs(CS:GetTagged("EggPedestal")) do -- no egg within 21 studs (XZ)
			if Vector2.new(e.Position.X - at.X, e.Position.Z - z).Magnitude < 21 then ok = false end
		end
		if ok then return { side = side, z = z, style = "Lava", water = pal.water, rim = pal.rim } end
	end
	error("world 4: no clear spot for the lava fall; add a candidate to FALLS (design/world4.md 9.1)")
end
```

Every candidate is in the zone's middle half (-980 to -1120), at least 31 from the builds' requested z on its wall
(Forge -975 left, QuarryLedge -1128 right), and the margins (16, 19, 21) are shared 4.9's, which make `plaza cascade`'s
r + 4, r + 10.5 and r + 9 hold for the built pool (its centre lands within 2.5 of x = +-85.5 at z exactly). The first
Large egg (-14.8, -1061.2) is 100 studs from the first candidate. Expected pick: the right wall at -1060, where the
`wall` camera looks.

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
