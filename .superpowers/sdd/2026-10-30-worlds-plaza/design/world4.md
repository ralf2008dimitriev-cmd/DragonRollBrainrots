IN PROGRESS (revised round 1; second review pending)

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
- **New, hand-built:** the Plaza LEVEL sign, gate and odds board in world 4's timber and stone; 4-5 nooks (3-4 of the
  8 shared spots are skipped with `kit.nookSkip`, section 6.1) and 6 wall tops; obstacle looks that fill their
  colliders (shared A5); a stone-and-timber **Forge** on the ground at z -1015 (replaces `LairGate`) and a timber
  **QuarryLedge** up the face at z -1140 (replaces `DragonSkull`).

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
pal.fireweed, pal.fireweed2 = C(160, 96, 96), C(178, 118, 110) -- the pioneer flower on cinders, a dusty warm rose (0.40, 0.38)
```

Rule of thumb: rock and obstacles in basalt/stone with ash on their tops (so they read on the dark floor), timber in
the dark world-4 woods, plants in the olive leaves, light only from the lava fall and 8 small glowing points.

## 4. The kit and the builder (code shape)

One `do ... end` block in PLAZA AREAS after world 3's (shared 3.4), at most 40 locals. Every local is declared
before the first function that reads it (a local declared later would be a nil global inside that function), and the
kit is declared first and filled after (shared A8). Exact shape, in this order:

```lua
do -- world 4, Volcano Ridge (design/world4.md)
	local pal = Plaza.palette[4]
	<the three palette lines of section 3>
	local V = Vector3.new
	local DISC = A(0, 0, rad(90)) -- turns a Cylinder (Size = height, d, d) upright, as Plaza.disc does
	local function stand(props, x, h, z, turn) <below> end
	local function flat(props, x, up, z, turn) <below> end
	local function smoke(p, at) <below> end
	local NOOK = <section 6.1: the four part tables A, B, C, D, rows as written there>
	local NOOK_ORDER = { [1] = { "C", "D" }, [-1] = { "A", "C", "B" } } -- section 6.1
	local TOP_ORDER = { [-1] = { "Pine", "PinePair", "Columns" }, [1] = { "Columns", "PinePair", "Pine" } } -- section 6.2
	<section 9.1's block as written: local FALLS = ..., local function pickFall() ... end>
	local kit = { pal = pal, rate = 12, coverCount = 1, nNook = { [-1] = 0, [1] = 0 }, nTop = { [-1] = 0, [1] = 0 }, nFeature = 0 }
	kit.emblem = function(gui) <section 5.2> end
	kit.nook = function(at, side, rd, rl) <section 6.1> end
	kit.wallTop = function(at, side, rd, rl) <section 6.2> end
	kit.Rock, kit.Log, kit.Tree, kit.Giant, kit.Landmark, kit.RollingBoulder = <section 7>
	kit.cover = function(at, ro) <section 7.9> end
	kit.feature = function(on, d, g, top, rw, rl) <section 8.2> end
	kit.builds = { { side = -1, z = -1015, style = "Forge", W = 22, H = 16, up = 0, out = 2.2, draw = <section 10.1> },
		{ side = 1, z = -1140, style = "QuarryLedge", W = 20, H = 10, up = 41, out = 7.6, draw = <section 10.2> } }
	Plaza.build[4] = function(k)
		local rd, rl, ro, rw = Plaza.rng(k, 1), Plaza.rng(k, 2), Plaza.rng(k, 3), Plaza.rng(k, 4)
		local sf = stadium:FindFirstChild("World" .. k)
		kit.cascade, kit.nookSkip = pickFall() -- (draws nothing; colliders and eggs are already built; shared A1)
		kit.rl = rl -- the wall builds' draw(b) gets no stream, so their two glows read it here
		Plaza.levelSign(sf, k, kit, rl)
		Plaza.oddsBoard(sf, k, kit, rl)
		Plaza.gatePillars(sf, k, kit, rl)
		Plaza.walls(k, kit, rw, rl)
		<the fall's streaks, ripples and Flow emitter muted: the loop below (shared A3, no draws, no new parts)>
		Plaza.looks(k, kit, ro, rl)
		Plaza.nooks(sf, k, kit, rd, rl)
		Plaza.wallTops(sf, k, kit, rd, rl)
		Plaza.sky(sf, k, kit, rd)
		-- world 4 has no extras
	end
end
```

`kit.nNook`, `kit.nTop` (per side) and `kit.nFeature` are call counters that pick the piece kind (no random draws).
They start at 0 each build because PLAZA AREAS runs once per rebuild. Locals of the block: pal, V, DISC, stand, flat,
smoke, NOOK, NOOK_ORDER, TOP_ORDER, FALLS, pickFall, kit: 12, under shared 3.4's 40.

The two placement helpers (used by nooks and looks; they draw nothing):

```lua
-- an upright part at (x, the slope at z + h, z); a lying part on the slope (TrackFrame), `up` along its normal
local function stand(props, x, h, z, turn) props.CFrame = CFrame.new(x, Util.TrackY(z) + h, z) * (turn or CFrame.identity); return deco(props) end
local function flat(props, x, up, z, turn) props.CFrame = Util.TrackFrame(x, z) * CFrame.new(0, up, 0) * (turn or CFrame.identity); return deco(props) end
```

The area's one smoke plume (the old LIFE `puff` is deleted at the cleanup, so world 4 makes its own; mapcheck's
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

The fall muted (shared A3), right after `Plaza.walls` in `Plaza.build[4]`: `cascade()` takes the Lava streaks and
ripples from its fixed `STREAK.Lava` (C(255, 220, 90), Neon; map.luau 1506) and the `Flow` emitter from
`CASCADE.Lava.Flow` (C(255, 170, 60), LightEmission 1; map.luau 1500, 1540), saturated yellow on the muted sheet. The
loop recolours them in place (no draws, no new parts; Falls.client only moves streaks and sizes ripples, it never sets
their colour). The pool's `Embers` emitter already takes the sheet's colour (`w.CascadeColor`, (190, 90, 60)).

```lua
for _, m in ipairs(design:GetChildren()) do
	if m.Name == "Cascade" and m:GetAttribute("Style") == "Lava" and math.abs(m:GetBoundingBox().Position.Z - kit.cascade.z) < 20 then
		for _, p in ipairs(m:GetDescendants()) do
			if p.Name == "FallStreak" or p.Name == "PoolRipple" then
				p.Color = C(215, 130, 80) -- a muted ember (saturation 0.63), Neon kept
			elseif p:IsA("ParticleEmitter") and p.Name == "Flow" then
				p.Color = ColorSequence.new(C(200, 110, 70)); p.LightEmission = 0.5
			end
		end
	end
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

### 6.1 Nooks (`kit.nook`, 8 shared spots, 3-4 skipped: 4-5 nooks, 7-9 parts each)
Spots (shared 4.5, i = 0..7 in the order `Plaza.nooks` walks them): z = -910 - 35(i + 0.5) +- 6 (rd): -927.5,
-962.5, -997.5, -1032.5, -1067.5, -1102.5, -1137.5, -1172.5; side = right for even i, left for odd i. Spot 0 comes
within 20 of the gate line when its jitter is above -2.5 (z > -930) and then moves 12 to -933.5..-942 (it is skipped
in every case below, its draws kept); spot 7 does so when its jitter is below +2.5 (z < -1170) and moves to
-1158..-1166.5. Other moves (shared 4.5): spot 6 (right) is
pushed by the QuarryLedge (within W/2 + 4 = 14 of it) toward the middle, to about -1125.5 or -1113.5; spot 5 (left)
by a left fall's pool. The egg rule never fires (eggs stand at |x| <= 90, nooks at 99).

**Skipped spots (`kit.nookSkip`, shared A1).** `Plaza.nooks` still makes every spot's draws, then skips building a
listed spot, so no other spot shifts. The list comes with the fall's place from `pickFall` (section 9.1; no draws):

| Fall at | `kit.nookSkip` | Nooks built (spot: side, kind) |
|---|---|---|
| right wall, -1060 / -1056 (expected) | { 0, 3, 4 } | 1: L A, 2: R C, 5: L C, 6: R D, 7: L B (5 nooks) |
| left wall, -1095 / -1090 / -1098 | { 0, 3, 4, 6 } | 1: L A, 2: R C, 5: L C, 7: L B (4) |
| right wall, -982 (last resort) | { 0, 1, 3, 4 } | 2: R C, 5: L A, 6: R D, 7: L C (4) |

Why these spots. Spot 0 (right, at the gate corner): across the 3/4 border (shared A11) the window -833 .. -933
holds world 3's wall tops -839.8 and -886.5 and nooks 6 and 7 (world3.md 6.2) with world 4's gate, odds board and
first wall top (-933): 7, and spot 0 (-939.5 or so) would make it 8. Skipping it, the uphill side's own fix (A11),
keeps that window at 7. Spot 4 stands at the expected fall (the plaza critic's skip). Spot 3 is skipped because the
Forge's spot search can put it anywhere in -1003..-1027 (section 10.1). Spot 6 (left fall) or spot 1 (fall at -982)
thin the window the fall lands in.

Ruling: the plaza critic proposed { 1, 4 } and found every window at 7 in 1,500 trials, but those trials held the
Forge at its requested z and left out world 3's pieces. With the build search's five offsets drawn too, { 1, 4 } gives
8 in about 28% of builds (window about -1020 .. -1120: the fall, the Forge, nooks 3, 5 and 6, wall tops -1026.4,
-1073.1, -1119.8), and the border window gives 8 whenever spot 0 stands. Spot 1 (left, -962.5) is kept in the
expected case: with spot 0 gone the downhill window -928 .. -1028 holds the odds board, wall tops -933, -979.7 and
-1026.4, nooks 1 and 2 and the Forge: 7. With the lists above, 1,000-3,000 simulated builds per fall spot (every nook
jitter, each build at any of its five search spots that `avoid` allows, pool radius 7-8.5, world 3's last pieces at
their jitter and its niche at any of its search spots) all peak at 7, in the zone and across the border (section 15).
No spot is ever dropped by the move rule in those builds, so `plaza nooks and wall tops` (4-8 nooks) holds.

Kind by side and call (`kit.nNook[side]` counts calls; no draws): `NOOK_ORDER[side][kit.nNook[side]]`, right side
C, D; left side A, C, B. Every case above builds exactly two kind C nooks (the two Neon `NookEmber`s of 11.3).
`kit.nook(at, side, rd, rl)`: z = `at.Position.Z`; build Model `Nook` with
`WorldPivot = CFrame.new(side * 99, Util.TrackY(z), z)` and return it (Plaza.nooks parents it, shared A4). Every part is placed
with `stand` or `flat` (section 4) at x = `side * (99 - inn)` and z + dz: `inn` is how far the part's centre stands in
from x = +-99 toward the path. Every part keeps inn + half its world x extent <= 3.4 (half of `Size.X` for a Block or
Ball; half of `Size.Y` for a `DISC`-turned Cylinder, whose round face spans `Size.Y` across x), so its box stays at
|x| >= 95.6 (roll zone rule, shared 4.0), and every centre at |x| <= 99.4 (<= 109). Each nook is under 6 tall and under 10 long in z. The plant
group in each is one Model that sways from its foot: `lively(m, "Sway", amp, period, { Pivot = foot }, rl)`, where
`foot = CFrame.new(side * (99 - inn), Util.TrackY(z + dz), z + dz)` of its first part. Each part's props carry its
`Name`, `Shape`, `Size`, `Color = pal.<key>` and `Parent` (the plant Model for the plant's parts, else the `Nook`);
the plant Model is parented to the `Nook`, its `WorldPivot` set to `foot`, then made `lively`.

**A, "basalt and shrub" (8 parts; Model `Shrub` = parts 5-8, Sway 0.05 rad, 6 s)**

| # | Name | Shape, Size (x, y, z) | Place | inn | h / up | dz | Colour |
|---|---|---|---|---|---|---|---|
| 1 | NookStone | Block 3.0, 2.2, 4.0 | flat | 0.4 | 1.0 | -1.6 | basalt |
| 2 | NookStone | Block 2.0, 1.4, 2.6 | flat | 1.4 | 0.6 | 1.4 | rockDk |
| 3 | NookStone | Block 1.4, 3.6, 1.6 | stand | -0.4 | 1.6 | -3.8 | rock |
| 4 | Ash | Block 2.6, 0.3, 3.2 | flat | 0.4 | 2.2 | -1.6 | ash |
| 5 | Stem | Block 0.4, 1.4, 0.4 | stand | 1.2 | 0.6 | 3.6 | bark |
| 6 | Leaves | Ball 2.2 | stand | 1.2 | 2.0 | 3.6 | leaf |
| 7 | Leaves | Ball 1.6 | stand | 0.8 | 2.9 | 3.0 | leaf2 |
| 8 | Leaves | Ball 1.4 | stand | 1.6 | 1.8 | 4.1 | leaf3 |

**B, "obsidian shards" (7 parts; Model `Tuft` = parts 6-7, Sway 0.06, 5 s)**

| # | Name | Shape, Size | Place | inn | h / up | dz | Colour |
|---|---|---|---|---|---|---|---|
| 1 | Shard | Block 1.6, 5.4, 1.8 | stand, turn `A(rad(6), 0, 0)` | 0.2 | 2.6 | -1.2 | obsidian |
| 2 | Shard | Block 1.4, 3.8, 1.5 | stand, turn `A(rad(-8), 0, 0)` | 1.0 | 1.8 | 0.6 | obsidianHi |
| 3 | Shard | Block 1.2, 2.4, 1.3 | stand | 1.7 | 1.1 | -2.6 | obsidian |
| 4 | ShardCap | Block 1.7, 0.25, 1.9 | `CFrame = shard1.CFrame * CFrame.new(0, 2.82, 0)` | - | - | - | ash |
| 5 | AshMound | Cylinder 0.35, 3.6, 3.6 | flat, `DISC` | 1.0 | 0.1 | 0.2 | ash |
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
| 9 | Leaves | Cylinder 0.6, 2.0, 2.0 (a leaf rosette) | flat, `DISC` | 1.3 | 0.25 | 2.5 | leaf |

Every Ball is uniform (shared A9). Widest x reach: C's VentBase, 1.2 + 4.2 / 2 = 3.3 (<= 3.4).

5 nooks (A, C, C, D, B) = 42 parts at most (4 nooks: 33 or 35), 2 Neon glints (both kind C), 4-5 movers.

### 6.2 Wall tops (`kit.wallTop`, 6 spots from `Plaza.wallTops`, 6-10 parts each)
Spots (shared 4.5): z = -933, -979.7, -1026.4, -1073.1, -1119.8, -1166.5; side left, right, left, right, left, right;
x = side * (103 +- 2) (rd); `at` = the `WallGrass` top straight under it. Kind by side and call (`TOP_ORDER[side][kit.nTop[side]]`):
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
| 6 | Branch | `Plaza.stick(deco, { Name = "Branch", Color = pal.bark, CastShadow = false, Parent = m }, V(at.X, at.Y + 7.4, at.Z), V(at.X - side * 0.8, at.Y + 8.6, at.Z + 1.4), 0.5)` (`at` = the WallGrass point, `m` = the `WallTop`): from the trunk at o 0, h 7.4 to crown 4's centre side, o -0.8, h 8.6, dz 1.4 | - | bark |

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
Every Ball is uniform (`Vector3.one * d`, shared A9). The Giant and Landmark looks fill their colliders in height and
in every quarter (shared A5; `w4 look fills`, section 14), so no ball or jumping egg meets an invisible wall.

### 7.1 Rock: a basalt boulder dusted with ash (3 parts), s = `c.Size.X` (4-9)

| # | Name | Shape, Size | Offset in c's frame | Colour |
|---|---|---|---|---|
| 1 | Stone | Ball s (the collider itself) | 0, 0, 0 | basalt if `ro:NextNumber() < 0.5`, else stone |
| 2 | Stone | Ball 0.45s | 0.25s, -0.2s, 0.24s | rockDk |
| 3 | AshCap | Ball 0.5s | -0.06s, 0.3s, -0.05s | ash |

The main stone is the collider's own sphere, so nothing of the collider is ever invisible; its bottom is 0.2s under
the slope, as the collider's. The second stone shows as a lump 0.125s proud at its downhill foot, the ash cap as a
grey patch about 0.4s across on top (it stands 0.06s proud). Footprint s x s = 1.0 of the collider's (mapcheck wants
0.75-1.25); nothing passes the collider's X or Z extent (the lump reaches 0.475s, the cap 0.31s).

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
| 6 | Branch | `Plaza.stick(deco, { Name = "Branch", Color = pal.bark, Parent = m }, foot * V(0, 7.2 * s, 0), foot * V(-1.3 * s, 8.3 * s, 0.9 * s), 0.5 * s)` (world points; parented before `plant`, so planting moves it with the rest) | - | bark |

Crown 7s across (shared: 6-8s), its lowest part at 8.05s (>= 6s), and below 6s nothing passes the trunk. Then
`m.WorldPivot = foot; plant(m); lively(m, "Sway", 0.025, 6, { Pivot = m:GetPivot() }, rl)` (the whole look sways 1.4
deg from its foot, like the hub's trees; the collider never moves).

### 7.4 Giant: a cinder cone with the area's one smoke plume (9 parts), s = `c.Size.X` (14-18)
Foot = `CFrame.new(c.Position.X, Util.TrackY(c.Position.Z), c.Position.Z)`: the slope point straight under the
ball's centre (the centre sits 0.3s up the slope's normal, so 0.063s downhill of the old `TrackFrame` point and
0.307s straight above this foot). Offsets from the foot, upright, Cylinders with `DISC` (Size = height, d, d):

| # | Name | Shape, Size | Offset (its span above the foot) | Colour |
|---|---|---|---|---|
| 1 | ConeBase | Cylinder 0.558s + 0.15, s, s | 0, 0.171s - 0.075, 0 (from 0.108s + 0.15 under the foot to 0.45s) | basalt |
| 2 | ConeMid | Cylinder 0.19s, 0.96s, 0.96s | 0, 0.535s, 0 (0.44s to 0.63s) | cinder |
| 3 | ConeTop | Cylinder 0.12s, 0.78s, 0.78s | 0, 0.67s, 0 (0.61s to 0.73s) | basalt |
| 4 | Rim | Cylinder 0.1s, 0.57s, 0.57s | 0, 0.76s, 0 (0.71s to 0.81s) | rockDk |
| 5 | Crater | Cylinder 0.06, 0.36s, 0.36s | 0, 0.81s + 0.01, 0 | dark |
| 6 | CraterEmber | Ball 2.2 | 0, 0.81s + 0.6, 0 (half sunk in the crater) | ember, **Neon** |
| 7-9 | AshStreak | Block 0.08s, 0.12, 0.08s | (0.42s, 0.63s + 0.06, 0), (-0.27s, 0.63s + 0.06, 0.32s), (-0.14s, 0.63s + 0.06, -0.4s): on ConeMid's shelf (radius 0.39s-0.48s), inside its edge | ash |

On `CraterEmber`: `glow(p, 5, 0.3, rl)`; a `PointLight` (Range 16, Brightness 0.7, Color `pal.ember`); and
`smoke(p, p.Position + V(0, 0.8, 0))` (section 4). Then `m.WorldPivot = foot; plant(m)`. ConeBase is the lowest
part and its downhill bottom edge (0.5s downhill, where the slope is 0.107s under the foot) already lies 0.15-0.17
under the slope, so planting lifts the look by at most 0.02 and `plaza look planted` reads about -0.15. The old
ground cinders are dropped: a small block on the slope beside the base would become plant's lowest corner and tip
its gap test (the area's `Cover` clump stands there instead).

Coverage by height (h above the foot; the ball's radius at h is sqrt(0.25 - (h - 0.307)^2) s, at most 0.5s): below
0.45s ConeBase's radius 0.5s holds it (the widest, 0.5s, is at 0.307s); 0.45-0.63s ConeMid 0.48s against at most
0.479s (at 0.45s); 0.63-0.73s ConeTop 0.39s against 0.382s; 0.73-0.81s the Rim 0.285s against 0.267s; the ball's top
is at 0.807s. So the collider never shows (checked by sampling its sphere for s = 14 and 18: no point outside the
tiers). Top 0.81s + 1.7 over the foot, a squat stepped cone like the old volcano. In the ball's tilted frame the
footprint is s x 1.115s = 1.115 (the upright tiers lean out of the tilted box; mapcheck allows 1.25), and the look
reaches 0.55s over the ball's centre (A5 wants 0.35s), every quarter held by ConeBase.

### 7.5 Landmarks: the dispatch
`kit.Landmark(c, ro, rl)` picks by the collider (no draws):

```lua
kit.Landmark = function(c, ro, rl)
	if c.Shape == Enum.PartType.Ball then return kit.Giant(c, ro, rl) end -- prop not imported: a plain Ball (shared A4 treats it as a Giant)
	if c:GetAttribute("Look") == "Deco_Vent" then return <7.7, the vent mound> end
	return <7.6, the obsidian outcrop> -- Deco_Obsidian, and any other name
end
```

For the Ball fallback, `kit.Giant` adds the smoke and the PointLight only when `c:GetAttribute("Kind") == "Giant"`,
and the `CraterEmber` (with its glow) only for the Giant or a `Deco_Vent` Landmark, so `w4 one smoke`, `w4 lights`
and `w4 glowing vents` still hold if a prop ever fails to import.

### 7.6 Landmark `Deco_Obsidian`: an obsidian outcrop (9 parts)
X, Y, Z = `c.Size` (about 12.9-18.4, 21-30, 9.7-13.8). Offsets in c's frame (the yawed upright box, centre at its
middle). Four shards, one in each quarter of the box, no turns:

| # | Name | Shape, Size | Offset | Colour |
|---|---|---|---|---|
| 1 | Base | Block X, 0.1Y, Z | 0, -0.45Y, 0 | rockDk |
| 2 | Shard | Block 0.48X, 0.92Y, 0.48Z | -0.25X, 0.04Y, -0.25Z | obsidian |
| 3 | Shard | Block 0.48X, 0.66Y, 0.48Z | 0.25X, -0.09Y, -0.25Z | obsidianHi |
| 4 | Shard | Block 0.48X, 0.78Y, 0.48Z | 0.25X, -0.03Y, 0.25Z | obsidian |
| 5 | Shard | Block 0.48X, 0.62Y, 0.48Z | -0.25X, -0.11Y, 0.25Z | obsidianHi |
| 6-9 | ShardCap | Block (shard X + 0.1), 0.3, (shard Z + 0.1) | on each shard: `shard.CFrame * CFrame.new(0, shard.Size.Y / 2 + 0.1, 0)` | ash |

Every shard's bottom is at -0.42Y (sunk into the base); the tallest reaches the box's top (0.5Y), the lowest 0.2Y,
so every quarter holds a part reaching 0.7 of the box's height (A5 wants 0.45) and the look spans the full height
(A5 wants 0.85). Between the shards run 0.02X cracks (0.26-0.37 studs), so it reads as four stepped glassy columns,
not a block and not a figure (shared 4.8). Footprint exactly the base's = 1.0. Then
`m.WorldPivot = c.CFrame * CFrame.new(0, -Y / 2, 0); plant(m)` (it moves the look by a few hundredths: the box was
planted the same way). No Neon. The old ground chips are dropped (as 7.4 says).

### 7.7 Landmark `Deco_Vent`: a vent mound with an ember in its pit (7 parts)
X, Y, Z = `c.Size` (about 12.9-18.4, 8-11.4, X = Z); d = `math.min(X, Z)`. Offsets in c's frame, Cylinders `DISC`:

| # | Name | Shape, Size | Offset (its span, as a share of the box's height from its bottom) | Colour |
|---|---|---|---|---|
| 1 | MoundBase | Block d, 0.5Y, d | 0, -0.25Y, 0 (0 to 0.5) | rock |
| 2 | MoundMid | Cylinder 0.34Y, 0.95d, 0.95d | 0, 0.13Y, 0 (0.46 to 0.8) | basalt |
| 3 | MoundTop | Cylinder 0.24Y, 0.7d, 0.7d | 0, 0.38Y, 0 (0.76 to 1.0) | cinder |
| 4 | VentPit | Cylinder 0.3, 0.3d, 0.3d | 0, 0.5Y + 0.1, 0 | dark |
| 5 | VentEmber | Ball 1.6 | 0, 0.5Y + 0.35, 0 | ember, **Neon**, `glow(p, 4.5, 0.35, rl)` |
| 6, 7 | AshPatch | Block 0.18d, 0.25, 0.18d | (0.38d, 0.125, -0.38d), (-0.38d, 0.125, 0.38d): on the base's top in two corners | ash |

The square base fills the whole box to half its height (every quarter, A5's 0.45); the drum and the top take it to
the full height. Above half height only the box's four corners outside the 0.95d drum stay bare (at most 0.21d,
2.7-3.9 studs, at the very corner, nothing at the side middles), where a ball reaches only by climbing the 4-5.7-tall
base. The ash patches stay inside the base's top (they reach 0.47d of its 0.5d). Footprint d x d = 1.0 of the square
box. Then `m.WorldPivot = c.CFrame * CFrame.new(0, -Y / 2, 0); plant(m)`. The old ground cinders are dropped.

### 7.8 RollingBoulder: a basalt boulder (4 parts), in c's frame at rest (c sits at its `BaseCF` when the map builds)

| # | Name | Shape, Size | Offset | Colour |
|---|---|---|---|---|
| 1 | Basalt | Ball 8.8 | 0, 0, 0 | basalt |
| 2 | Chip | Ball 2.4 | 1.5, 3.2, 0.75 | rockDk |
| 3 | Chip | Ball 2.2 | -2.3, -0.9, -2.9 | stone |
| 4 | AshPatch | Ball 3.0 | -1.0, 3.3, -0.5 | ash |

`Plaza.looks` unanchors, makes Massless and welds every part to the collider (shared 4.8). Obstacles.lua rolls the
collider, so the chips and the ash patch turn with it and show the roll. The chips stand 0.4-0.5 proud of the basalt
(they reach 4.8-4.9 from the centre, the collider 4.5; the old look's chips reached 4.84), the ash patch 0.6 proud as
a grey dome. Nothing tagged `Lively`, no `Glow`. Footprint 8.8 x 8.8 = 0.96.

### 7.9 Footing, cover, sweep tracks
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

**BasaltRelief** (7 parts: 5 columns, 2 ash caps): columnar jointing set into the face. **Seam** (6 parts: 4 lines,
2 crust patches): a cooled lava vein, rust on the dark rock, no glow. The whole function:

```lua
kit.feature = function(on, d, g, top, rw, rl)
	kit.nFeature += 1
	local m = Instance.new("Model"); m.Parent = design
	if kit.nFeature % 2 == 1 then
		m.Name = "BasaltRelief"
		local base = g + 34 + rw:NextNumber(0, 6)
		local H = { 14, 10, 16, 8, 12 }
		for i = 1, 5 do -- five columns side by side, 1.9 apart along the wall
			local h = H[i] * rw:NextNumber(0.85, 1.1)
			local p = on.stick({ Name = "Column", Size = Vector3.new(1.8, h, 1.0), Color = ({ pal.basalt, pal.rock, pal.stone, pal.rockDk, pal.basalt })[i] },
				d + (i - 3) * 1.9, base + h / 2, 0.5)
			if p then
				p.Parent = m
				if i == 1 or i == 3 then -- an ash ledge on two tops
					deco({ Name = "ColumnCap", Size = Vector3.new(2.0, 0.3, 1.2), CFrame = p.CFrame * CFrame.new(0, h / 2 + 0.15, 0), Color = pal.ash, CastShadow = false, Parent = m })
				end
			end
		end
	else
		m.Name = "Seam"
		local y = g + rw:NextNumber(58, 63)
		local p0 = on.rock(d, y)
		for i = 1, 4 do -- four segments zigzagging down, like the old zigzag (map.luau 1404-1419) but calm and not Neon
			local d2, y2 = d + rw:NextNumber(-3, 3), y - rw:NextNumber(4, 6)
			local p1, n = on.rock(d2, y2)
			if not (p0 and p1) then break end
			local mid, dir = (p0 + p1) / 2 + n * 0.15, p1 - p0
			deco({ Name = "SeamLine", Size = Vector3.new(0.7, dir.Magnitude + 0.4, 0.3), CFrame = CFrame.lookAt(mid, mid + n, dir.Unit), Color = pal.seam, CastShadow = false, Parent = m })
			if i == 2 or i == 4 then -- a darker crust patch at two bends
				deco({ Name = "SeamCrust", Size = Vector3.new(1.6, 1.2, 0.25), CFrame = CFrame.lookAt(p1 + n * 0.12, p1 + n), Color = pal.rockDk, CastShadow = false, Parent = m })
			end
			p0, d, y = p1, d2, y2
		end
	end
	if #m:GetChildren() == 0 then m:Destroy() end
end
```
BasaltRelief's highest top: g + 40 + 17.6 = g + 57.6; Seam's lowest point: g + 58 - 24 = g + 34. Both stay in
g + 34 to g + 64. Spots start 20 studs inside the zone's stretch and a feature is at most ~10 wide, so every feature
Model lies in area 4 (shared `areaOf`: its box centre).

## 9. The lava fall (the one cascade)

`kit.cascade = { side = <picked>, z = <picked>, style = "Lava", water = pal.water, rim = pal.rim }`, built by the old
`cascade()` on world 4's wall stream (shared 4.9): a Neon sheet 8-11 wide from the ground to the wall top in muted lava
(190, 90, 60), its spout, 2 dark `CascadeEdge` crusts (60, 30, 25), 6 Neon `FallStreak`s that slide down (Falls.client), the round Neon `CascadePool` (r 7-8.5) in (190, 90, 60), 14 `PoolRim` stones in `pal.rim`
(48, 42, 42) lowered flat by `Plaza.walls`, 2 Neon `PoolRipple`s, 5 dark `PoolSplash` plates, the `Flow` and
`Embers` emitters, and its `LavaFall` sound (0.7, heard 140 studs). 32 parts, 11 Neon: the one Neon slab of the map.
The streaks and ripples (today (255, 220, 90), saturation 0.65) are recoloured to a muted ember C(215, 130, 80) and the
`Flow` sparks to C(200, 110, 70) at LightEmission 0.5 right after `Plaza.walls` (section 4, shared A3); the `Embers`
emitter already takes the sheet's (190, 90, 60).

### 9.1 Where: picked at build time by shared 4.9's test (draws nothing)
The colliders were worked out in section 2; the eggs are not known here. The candidates sit in three places where no
collider box can come within 16 (each collider taken at its worst lane jitter, size and yaw, its box's corner circle):
- **Right wall, -1056 to -1060** (expected): between the boulder row at -1035 and row 24's lane-5 obstacle at -1091,
  which a 36-stud log can reach to about (88.9, -1081.5).
- **Left wall, -1090 to -1098**: between row 25's lane-1 vent (centre at most -73.6, -1063; box corner circle 13) and
  the boulder row at -1119 (19 needed: -1098 is 21 away). At -1090 the vent's box is at least 16.5 away, at -1095 21;
  row 24's lane-2 single (-34.8 +- 4, -1091) stays 27+ away even as a 36-stud log. These replace the old left spots
  -1006..-1014, which would sit on the Forge at -1015.
- **Right wall, -982** (last resort): between the boulder row at -951 (31 away) and row 27's lane-5 obsidian
  (centre at most 73.6, -1007; corner circle 11.5): at least 16.2 away; row 28's lane-4 single (+34.8 +- 4, -979)
  stays 27+ away as a log.

Every candidate is in the zone's middle half (-980 to -1120) and 30+ from every spot the build on its wall can take
(shared 4.9): a left fall (<= -1090) is 63+ from the Forge's whole search range -1003..-1027 (and the Forge's `avoid`,
W/2 + 14 = 25 from the fall, never bites); a right fall is 68+ from the QuarryLedge's range -1128..-1152 (`avoid` 24).
The margins (16, 19, 21) are shared 4.9's, which make `plaza cascade`'s r + 4, r + 10.5 and r + 9 hold for the built
pool (its centre lands within 2.5 of x = +-85.5 at z exactly). Each place carries its `kit.nookSkip` (section 6.1).

Before area 4 is switched on, the builder records the six egg positions of `Map/Eggs/World4` in the task ledger
(shared A6). `pickFall` takes the first candidate that passes all three tests:

```lua
local FALLS = { -- { side, z, nook spots to skip (section 6.1) }
	{ 1, -1060, { 0, 3, 4 } }, { 1, -1056, { 0, 3, 4 } },
	{ -1, -1095, { 0, 3, 4, 6 } }, { -1, -1090, { 0, 3, 4, 6 } }, { -1, -1098, { 0, 3, 4, 6 } },
	{ 1, -982, { 0, 1, 3, 4 } },
}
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
		if ok then return { side = side, z = z, style = "Lava", water = pal.water, rim = pal.rim }, f[3] end
	end
	error("world 4: no clear spot for the lava fall. Pick a new one by shared 4.9's numbers (16 from collider boxes, 19 from "
		.. "slider rows, 21 from the eggs recorded before the build, middle half, 30+ from the builds' search ranges), add it "
		.. "to FALLS with a nookSkip that keeps every window <= 7 (design/world4.md 6.1, 9.1, 15) and say so in the ledger (shared A6)")
end
```

The first Large egg (-14.8, -1061.2) is 100 studs from the first candidate. Expected pick: the right wall at -1060,
where the `wall` camera looks. Whichever place is picked, the `foot` view shows the fall (section 15).

## 10. The two wall builds

Both are drawn by `Plaza.wallBuild` (shared 4.9: full size, its own `BuildRock` slab, the old spot search over
z + 0, -6, +6, -12, +12, and Plaza's `avoid`). Coordinates are the build's own: x along the wall, y up from its foot
(the ground at its centre plus `up`), z out of the rock. `b.floor(x)` is the ground's height at x (the ground slopes
2.4 studs across a 22-wide build). `rl` is not passed to `draw`, so `Plaza.build[4]` sets `kit.rl = rl` before
`Plaza.walls` (section 4), and the draw functions use `kit.rl`. `V = Vector3.new` (a local of the world block).
**Nothing in either build is a creature, a skull, a lair or a fire bowl; neither has a sound or a smoke.**
`PLAZA_BUILDS[4] = { "Forge", "QuarryLedge" }`.

### 10.1 Ground build `Forge` (replaces `LairGate`): left wall, z -1015, W 22, H 16, up 0, out 2.2, 32 parts
A smithy cut into the volcano: a stone doorway with a banded timber door and a small cream FORGE sign, a hearth whose
ember bed glows under an iron hood and a stone chimney, a hammer on a tool bar, an anvil on a stump, a quench barrel
and a stack of cut obsidian. Shallow (nothing more than 2.2 off the rock), so with Plaza's reach line (95.3) every
piece stays at |x| >= 95.6. Why -1015 (plaza critic #1, coordinator's ruling): in the zone's downhill half, away from
the crowded gate corner and across from no wall top (it was across from -979.7 at -975). The spot search can put it
anywhere in -1003..-1027 (still the downhill half, -910..-1050). Avoid check over that range: the odds board (-928) is
75+ away (needs 20), the gate 93+ (needs 17), a left fall (<= -1090) 63+ (needs 25). Its slab and pieces stay at
|x| >= 95.6, outside the -1035 boulder's reach (|x| <= 94.5) and its 188-wide track.

```lua
draw = function(b)
	local f = b.floor
	local fd, fh, fa, fq, fc = f(-2), f(6.2), f(-8.2), f(9.6), f(-10.2) -- the ground at the door, hearth, anvil, barrel, stock
	b.put({ Name = "DoorDark", Size = V(5.0, 7.6, 0.3), At = V(-2, fd + 3.7, 0.15), Color = pal.dark })
	b.put({ Name = "Door", Size = V(4.2, 7.0, 0.4), At = V(-2, fd + 3.45, 0.5), Color = pal.wood })
	for _, y in ipairs({ 1.6, 5.4 }) do b.put({ Name = "DoorStrap", Size = V(4.4, 0.35, 0.14), At = V(-2, fd + y, 0.77), Color = pal.metal }) end
	b.put({ Name = "DoorRing", Shape = Enum.PartType.Ball, Size = V(0.5, 0.5, 0.5), At = V(-0.5, fd + 3.4, 0.82), Color = pal.brass })
	for _, x in ipairs({ -5.2, 1.2 }) do -- each jamb from the ground at its own x up to the lintel
		local lo, hi = f(x) - 0.1, fd + 7.9
		b.put({ Name = "Jamb", Size = V(1.6, hi - lo, 1.3), At = V(x, (lo + hi) / 2, 0.65), Color = pal.stone })
	end
	b.put({ Name = "Lintel", Size = V(8.4, 1.4, 1.5), At = V(-2, fd + 8.6, 0.75), Color = pal.stoneDk })
	b.put({ Name = "Keystone", Size = V(1.3, 1.9, 1.7), At = V(-2, fd + 8.9, 0.85), Color = pal.stone })
	b.put({ Name = "DoorStep", Size = V(6.6, 1.4, 1.6), At = V(-2, fd - 0.2, 0.8), Color = pal.stoneDk })
	Plaza.plazaFaces(b.put({ Name = "ForgeSign", Size = V(5.6, 1.5, 0.3), At = V(-2, fd + 10.6, 0.9), Color = pal.wood }),
		{ { face = Enum.NormalId.Front, lines = { { "FORGE", 0.6, 0.42 } }, dash = 0.8 } })
	b.put({ Name = "HearthBase", Size = V(4.6, 2.8, 2.0), At = V(6.2, fh + 1.3, 1.0), Color = pal.stone })
	b.put({ Name = "Coals", Size = V(3.6, 0.3, 1.5), At = V(6.2, fh + 2.85, 1.0), Color = pal.rockDk })
	local bed = b.put({ Name = "HearthBed", Size = V(2.4, 0.2, 1.1), At = V(6.2, fh + 3.05, 1.0), Color = pal.ember, Material = Enum.Material.Neon })
	glow(bed, 4, 0.35, kit.rl)
	local light = Instance.new("PointLight"); light.Range = 12; light.Brightness = 0.8; light.Color = pal.glow; light.Parent = bed
	b.span({ Name = "Hood", Size = V(4.4, 0.35, 0), Color = pal.metal }, V(6.2, fh + 6.0, 2.0), V(6.2, fh + 8.2, 0.3))
	b.put({ Name = "Chimney", Size = V(1.8, 7.6, 1.4), At = V(6.2, fh + 12.0, 0.7), Color = pal.stoneDk })
	b.put({ Name = "ChimneyCap", Size = V(2.3, 0.4, 1.9), At = V(6.2, fh + 16.0, 0.7), Color = pal.metal })
	b.put({ Name = "ToolBar", Size = V(3.0, 0.3, 0.3), At = V(2.8, f(2.8) + 5.4, 0.3), Color = pal.woodDk })
	b.put({ Name = "HammerHandle", Size = V(0.25, 2.0, 0.25), At = V(2.2, f(2.8) + 4.2, 0.5), Color = pal.wood })
	b.put({ Name = "HammerIron", Size = V(0.9, 0.45, 0.45), At = V(2.2, f(2.8) + 3.3, 0.5), Color = pal.metal })
	b.put({ Name = "AnvilStump", Shape = Enum.PartType.Cylinder, Size = V(1.4, 1.8, 1.8), At = V(-8.2, fa + 0.6, 1.1), Turn = A(0, 0, rad(90)), Color = pal.bark })
	b.put({ Name = "Anvil", Size = V(1.6, 0.6, 0.8), At = V(-8.2, fa + 1.6, 1.1), Color = pal.metal })
	b.put({ Name = "AnvilTip", Size = V(0.7, 0.35, 0.45), At = V(-7.1, fa + 1.7, 1.1), Color = pal.metal })
	b.put({ Name = "Barrel", Shape = Enum.PartType.Cylinder, Size = V(1.8, 1.6, 1.6), At = V(9.6, fq + 0.8, 1.0), Turn = A(0, 0, rad(90)), Color = pal.wood })
	for _, y in ipairs({ 0.35, 1.3 }) do
		b.put({ Name = "Hoop", Shape = Enum.PartType.Cylinder, Size = V(0.15, 1.7, 1.7), At = V(9.6, fq + y, 1.0), Turn = A(0, 0, rad(90)), Color = pal.metal })
	end
	b.put({ Name = "CutBlock", Size = V(1.6, 1.0, 1.4), At = V(-10.2, fc + 0.4, 0.9), Color = pal.obsidian })
	b.put({ Name = "CutBlock", Size = V(1.2, 0.8, 1.0), At = V(-10.1, fc + 1.3, 0.8), Color = pal.obsidianHi })
	b.put({ Name = "LampArm", Size = V(0.2, 0.2, 1.2), At = V(-6.6, fd + 6.9, 0.7), Color = pal.metal })
	glow(b.put({ Name = "ForgeLamp", Size = V(0.8, 1.0, 0.8), At = V(-6.6, fd + 6.2, 1.2), Color = pal.glow, Material = Enum.Material.Neon }), 5, 0.3, kit.rl)
	b.put({ Name = "LampHat", Size = V(1.0, 0.25, 1.0), At = V(-6.6, fd + 6.85, 1.2), Color = pal.metal })
end
```
31 drawn parts + `BuildRock` = 32 (shared: 20-40). 2 Neon (each <= 2.5 on its longest side), 2 glows, 1 PointLight
(Range 12, Brightness 0.8). Width 21.2 (x -11.0 to +10.4), top about 16 (the chimney cap). The sign uses the shared
`plazaFaces` (cream panel, walnut "FORGE", red dash), like every Plaza sign.

### 10.2 Face build `QuarryLedge` (replaces `DragonSkull`): right wall, z -1140, W 20, H 10, up 41, out 7.6, 33 parts
Obsidian is cut up on the face and worked in the forge below: a timber deck bolted to the cliff on three struts, a
railing, a small hut with a warmly lit window under a slate roof, a hoist arm with a rope and a bucket of obsidian,
crates and cut blocks on the deck. **Why `up = 41`:** shared's face-build slab reaches 7 below the foot (`foot = -7`);
at up 41 its lowest corner, even at the uphill end of a 22-wide slab, is 41 - 7 - 11 * 0.2143 = 31.6 studs over the
ground, 30.9 measured square to the slope, so no part of this build can enter the roll zone however far the rock
juts (at up 30 the slab would reach 23 over the ground and fail `plaza roll zone clear` wherever the rock stands in
front of x = +-95.3). The build spans 34 to 52 over the ground; the wall top is at 70.

```lua
draw = function(b)
	b.put({ Name = "Deck", Size = V(18, 0.8, 6.2), At = V(0, -0.4, 3.1), Color = pal.wood })
	b.put({ Name = "DeckEdge", Size = V(18.2, 0.5, 0.4), At = V(0, -0.75, 6.3), Color = pal.woodDk })
	for _, x in ipairs({ -7.5, 0, 7.5 }) do
		b.span({ Name = "Strut", Size = V(0.7, 0.7, 0), Color = pal.woodDk }, V(x, -5.6, 0.35), V(x, -0.8, 5.2))
		b.put({ Name = "StrutPlate", Size = V(1.3, 1.3, 0.25), At = V(x, -5.6, 0.12), Color = pal.metal })
	end
	for _, x in ipairs({ -8.7, -2.9, 2.9, 8.7 }) do b.put({ Name = "RailPost", Size = V(0.4, 2.4, 0.4), At = V(x, 1.2, 5.8), Color = pal.woodDk }) end
	b.put({ Name = "Rail", Size = V(17.8, 0.3, 0.3), At = V(0, 2.3, 5.8), Color = pal.woodDk })
	for _, x in ipairs({ -8.7, 8.7 }) do b.put({ Name = "Rail", Size = V(0.3, 0.3, 5.4), At = V(x, 2.3, 3.1), Color = pal.woodDk }) end
	b.put({ Name = "Hut", Size = V(7.6, 6.0, 3.6), At = V(-4.6, 3.0, 1.8), Color = pal.wood })
	b.put({ Name = "HutDoor", Size = V(1.5, 3.2, 0.2), At = V(-6.6, 1.6, 3.7), Color = pal.woodDk })
	glow(b.put({ Name = "HutWindow", Size = V(1.8, 1.4, 0.2), At = V(-3.2, 3.6, 3.7), Color = pal.glow, Material = Enum.Material.Neon }), 5, 0.3, kit.rl)
	b.put({ Name = "WindowSill", Size = V(2.2, 0.25, 0.4), At = V(-3.2, 2.8, 3.75), Color = pal.woodDk })
	b.span({ Name = "Roof", Size = V(8.8, 0.45, 0), Color = pal.stoneDk }, V(-4.6, 7.9, -0.2), V(-4.6, 5.8, 4.6))
	b.put({ Name = "HoistPost", Size = V(0.6, 7.0, 0.6), At = V(6.2, 3.5, 0.5), Color = pal.woodDk })
	b.span({ Name = "HoistArm", Size = V(0.6, 0.6, 0), Color = pal.woodDk }, V(6.2, 6.8, 0.5), V(6.2, 6.8, 7.3))
	b.span({ Name = "HoistBrace", Size = V(0.4, 0.4, 0), Color = pal.woodDk }, V(6.2, 4.0, 0.6), V(6.2, 6.6, 4.0))
	b.put({ Name = "Pulley", Shape = Enum.PartType.Cylinder, Size = V(0.4, 0.9, 0.9), At = V(6.2, 6.3, 7.0), Color = pal.metal })
	b.put({ Name = "HoistRope", Size = V(0.15, 3.6, 0.15), At = V(6.2, 4.4, 7.0), Color = pal.rope })
	b.put({ Name = "Bucket", Shape = Enum.PartType.Cylinder, Size = V(1.1, 1.3, 1.3), At = V(6.2, 2.0, 7.0), Turn = A(0, 0, rad(90)), Color = pal.metal })
	b.put({ Name = "Ore", Shape = Enum.PartType.Ball, Size = V(0.6, 0.6, 0.6), At = V(6.0, 2.65, 6.9), Color = pal.obsidian })
	b.put({ Name = "Ore", Shape = Enum.PartType.Ball, Size = V(0.5, 0.5, 0.5), At = V(6.45, 2.6, 7.15), Color = pal.obsidianHi })
	b.put({ Name = "Crate", Size = V(1.6, 1.6, 1.6), At = V(1.4, 0.8, 1.6), Color = pal.wood })
	b.put({ Name = "Crate", Size = V(1.2, 1.2, 1.2), At = V(1.5, 2.2, 1.5), Color = pal.woodDk })
	b.put({ Name = "CutBlock", Size = V(1.4, 0.8, 1.0), At = V(3.4, 0.4, 1.2), Color = pal.obsidian })
	b.put({ Name = "CutBlock", Size = V(1.0, 0.6, 0.8), At = V(3.4, 1.1, 1.3), Color = pal.obsidianHi })
end
```
32 drawn parts + `BuildRock` = 33. 1 Neon (the window, 1.8 on its longest side), 1 glow, no light. Outermost face
7.6 off the rock (the hoist arm's end), so with Plaza's high reach line (83) every piece's centre stays at
|x| >= 83.3 (mapcheck "wall design hugs the cliffs" wants >= 83 for build parts 14+ up). Nothing swings: the bucket
hangs still (shared 4.0 allows one swing per area, the LEVEL board). At -1140 (plaza critic #1) it is across from no
wall top (it faced -1119.8 at -1128). Avoid check over its search range -1128..-1152: a right fall (-1056, -1060 or
-982) is at least 68 away (needs 24), world 5's gate (-1190) 38+ (needs 16); it stays in the uphill half.

## 11. Sky, particles, fallers, motion, glow, sounds

### 11.1 Sky (`Plaza.sky(sf, 4, kit, rd)`, shared 4.6-4.7)
- Particles: one `Particles` box (184 x 1 x zone length - 20, 1 stud over the floor, invisible) with
  `PARTICLES.Embers` at `kit.rate = 12` (was 30; shared's default for Embers): small sparks rising 15-40 studs and
  fading. Detail.client still cuts it to 0.35x on low detail.
- Two `SkyCloud`s (was 3) at z = -980 and -1120 (+-15), x within +-70, 100-125 over the slope, drifting (the old
  `skyCloud`, on `rd`).
- 24 ash `Faller`s (was 50) in `pal.fall` (120, 115, 115), (80, 75, 78), (160, 155, 150), over x -90..90,
  z -1185..-915, each falling from 16-28 up (the old `fallers`, on `rd`).

### 11.2 Every motion (`Lively`) in area 4

| What | Motion | Amp | Period (s) | Pivot | Count |
|---|---|---|---|---|---|
| `SignHang` (LEVEL board) | Swing | rad(1) | 6 | the beam's underside | 1 |
| `GateBanner` (in World4's `GatePillars`; pivots fall in area 3, the tally skips them by name) | Swing | 0.12 | 4.5 | its bar | 2 |
| Nook plants: `Shrub` (A), `Tuft` (B, C), `Fireweed` (D) | Sway | 0.05, 0.06, 0.05 | 6, 5, 5.5 | the plant's foot | 4-5 |
| Wall tops: `Pine` WallTop, the two `Pine`s of a PinePair, the Columns' `Tuft` | Sway | 0.03, 0.03, 0.06 | 7, 6.5, 5 | foot | 8 |
| Tree looks (stone pines on the path) | Sway | 0.025 | 6 | the planted foot | 0-7 |
| `SkyCloud` | Drift | 15-30 | 120 | (Reach 1500) | 2 |
| `Faller` (ash) | Fall | its height + 1 | 8-13 | - | 24 |
| Eggs (untouched, eggs task) | Hover | 0.5 | 2.8 | - | 6 |

Plus one smoke plume (an Attachment `Smoke`, rate 1.5) on the Giant's `CraterEmber`. mapcheck's "lively area" for
area 4: sway/bob/spin/smoke = 4-5 + 8 + trees + 1 >= 13 (needs 8), 6 hovering eggs,
exactly 1 swing (`SignHang`). Instances tagged `Lively` in the roots: at most 1 + 2 + 5 + 8 + 7 + 2 + 24 = 49 (cap 60).
Nothing on a boulder's look moves by Life (it rolls with its collider).

### 11.3 Every glow (`Glow`, all Neon, all <= 2.5 on the longest side)

| Part | Where | Period, depth | Count |
|---|---|---|---|
| `GateLantern` | gate pillars at z -910 (shared) | 5, 0.3 | 2 |
| `LampGlass` | odds board (shared) | 5, 0.3 | 1 |
| `CraterEmber` (Ball 2.2) | the Giant's crater | 5, 0.3 | 1 |
| `VentEmber` (Ball 1.6) | the two vent mounds | 4.5, 0.35 | 2 |
| `NookEmber` (Ball 0.8) | the two ember-vent nooks | 4.5, 0.35 | 2 |
| `HearthBed` (2.4 x 0.2 x 1.1) | the Forge's hearth | 4, 0.35 | 1 |
| `ForgeLamp` (0.8 x 1 x 0.8) | the Forge's door lamp | 5, 0.3 | 1 |
| `HutWindow` (1.8 x 1.4 x 0.2) | the QuarryLedge's hut | 5, 0.3 | 1 |

11 glows (`plaza glows` wants 2-12). Neon parts in the area: the fall's 11 + these 11 = **22** (phone limit 24). No
Neon on the walls' features, the path or the signs.

### 11.4 Lights, emitters, sounds
- PointLights: 2 (limit 2): `HearthBed` (Range 12, Brightness 0.8, `pal.glow`) and `CraterEmber` (Range 16, Brightness
  0.7, `pal.ember`). Today: 6-7 lava-pool lights (Range up to 16.5, Brightness 1.5).
- ParticleEmitters: 4 (limit 4): the `Particles` box, the fall's `Flow` (muted to C(200, 110, 70), LightEmission 0.5,
  section 4) and `Embers`, the Giant's `Smoke`.
- Glass: none.
- Sounds kept: the lava fall's `LavaFall` loop only (made inside `cascade()`, volume 0.7, heard 140 studs). Gone: 6-7
  `LavaPool` loops, the 8 `Fire` loops of the old fire bowls (2 per `LairGate`), the second `LavaFall`. Music and
  ambience (`Config.Themes[4].Music`, `.Ambience`) are unchanged.

## 12. What is removed

All by the shared strip (shared 1.2, 2.4) when `Config.Map.PlazaAreas[4]` is true; none of it is rebuilt.

- **`Map/Stadium/World4`, every child:** `SignBeam`; the `SignBoard` model (`Banner`, 4 Neon `SignTrim`, ~8 chain
  `SignHanger` links, 8 Neon `SignDecor` drips); `OddsSign`; ~77 `LavaFlow` segments with their Neon `Core` and
  `Crust`; ~30 `CrustPlate`s; 6-7 `LavaPool`s with `Core`, `Crust`, a `LavaPool` sound, an `Embers` emitter and a
  PointLight each; the old `Particles` box (rate 30); ~50 Blender decorations (`Deco_LavaPool`, `Deco_Obsidian`,
  `Deco_Vent`, each vent with its smoke); 3 `SkyCloud`s; 50 `Faller`s.
- **`Map/Track/Obstacles`, zone 4:** the Blender looks `Rock`, `Rock_Meatball`, `Rock_CoffeeCup`, `Log`,
  `Log_Baguette`, `Tree_Lava` (with its `Embers` sparks), `Giant_Volcano` (smoke and sparks), the 4 landmark props
  `Deco_Obsidian`, `Deco_Vent` (smoke); the welded `Boulder`/`Boulder_Pizza` looks on the 3 boulders; every pebble
  `Rock`; 2 `Footing` slabs per obstacle; 5-12 ash `Cover` chunks per obstacle (40% with a Neon ember) and 6 per log;
  the 3 old `SweepTrack`s (rebuilt the same size).
- **`Map/WallDesign`, area 4:** ~31 `WallVein` zigzags and their `WallVeinGlow` pockets (all Neon); ~15 `WallLedge`
  shelves with `WallLedgeTop` and `WallLedgeTuft`; both old `Cascade`s; all 8 old `WallBuild`s with their
  `BuildRock`s: 4 `LairGate` (`GateDoor`, Neon `GateSeam`, `GateBand`, `GatePillar`, `GateLintel`, `Spike`, Neon
  `SpikeTip`, `BrazierStand`, `Brazier` with flames and a `Fire` sound, Neon `Flame`) and 4 **`DragonSkull`**
  (`Skull`, `Brow`, `EyeSocket`, Neon `Eye`, `Snout`, smoking `Nostril`, `Jaw`, `Fang`, `Horn`, Neon `Drool`).
- **Kept, not removed:** `Strata`, `Cliff`, `WallGrass`, `WallGrassEdge`, the path, both gates, the 15 colliders,
  the eggs.

## 13. Part budget

BaseParts per shared 6 group (counted from the part lists above):

| Group | Pieces | Parts |
|---|---|---|
| dressing | LevelSign 11, OddsBoard 7, GatePillars 18, 4-5 nooks (A + C + C + D + B = 8 + 9 + 9 + 9 + 7) at most 42, 6 wall tops (2 x (6 + 10 + 10)) 52, Particles 1, 2 SkyClouds 8-12, 24 Fallers | **at most 163-167** (cap 260) |
| obstacles | Rock 3 + Footing 1 + Cover 2 = 6; Tree 6 + 1 + 2 = 9; Log 5; Giant 9 + 1 + 2 = 12; Obsidian 9 + 1 + 2 = 12 (x2); Vent 7 + 1 + 2 = 10 (x2); RollingBoulder 4 + SweepTrack 1 = 5 (x3). The 7 singles give 35 (all logs) to 63 (all trees) | **106-134, about 120** (cap = the per-kind sum: 198-233) |
| walls | features 8-12 x 6-7 (about 59, at most 84), the lava fall 32, Forge 32, QuarryLedge 33 | **about 156, at most 181** (cap 240) |
| kept (not capped) | about 72 `Strata` + 96 `WallGrassEdge` | about 168 |
| **new in all** | dressing + obstacles + walls | **about 440, at most 482** (about 610 with the kept parts) |

Today's world 4 for comparison (worked out from map.luau, as the recon did): about 570 dressing parts (280 of them
lava on the path, ~50 Blender props), about 240 obstacle parts (looks, pebbles, 2 footings and 5-12 cover each) and
about 670 wall-design parts (~340 Neon vein parts, ~60 ledge parts, 2 falls, 8 builds): about 1,480 look parts, ~650
of them Neon. After: about 440, 22 of them Neon. Phone limits (`plaza phone limits`): Neon 22/24, PointLights 2/2,
ParticleEmitters 4/4, Glass 0/40, `Lively` <= 49/60, no MeshPart, Texture or Decal, one Sound (the fall's).

## 14. mapcheck: the new lines

In `build/mapcheck.luau`'s Plaza block (shared 7.3), next to the other worlds' entries, after the shared helpers (so
`slope`, `up`, `areaOf` are in scope):

```lua
PLAZA_BUILDS[4] = { "Forge", "QuarryLedge" }
PLAZA_FALLS[4] = "Lava"
WORLD[4] = function(k, roots) -- world 4, Volcano Ridge (design/world4.md section 14)
	local LAVA, EMBER, SPARK = Color3.fromRGB(190, 90, 60), Color3.fromRGB(215, 130, 80), Color3.fromRGB(200, 110, 70)
	local function near(c, want) return math.abs(c.R - want.R) + math.abs(c.G - want.G) + math.abs(c.B - want.B) < 3 / 255 end
	local NEON_OK = { GateLantern = true, LampGlass = true, CraterEmber = true, VentEmber = true, NookEmber = true,
		HearthBed = true, ForgeLamp = true, HutWindow = true }
	local function box(p) -- the part's x range and its lowest height square to the slope
		local x0, x1, h0, s = math.huge, -math.huge, math.huge, p.Size / 2
		for i = 0, 7 do
			local c = p.CFrame * Vector3.new((i % 2 * 2 - 1) * s.X, (i // 2 % 2 * 2 - 1) * s.Y, (i // 4 * 2 - 1) * s.Z)
			x0, x1, h0 = math.min(x0, c.X), math.max(x1, c.X), math.min(h0, (c - slope):Dot(up))
		end
		return x0, x1, h0
	end
	local neon, smokes, lights = 0, {}, {}
	for _, group in ipairs({ "dressing", "obstacles", "walls" }) do
		for _, r in ipairs(roots[group]) do
			local list = r:GetDescendants(); table.insert(list, r)
			for _, p in ipairs(list) do
				if p:IsA("Attachment") and p.Name == "Smoke" and p:FindFirstChildOfClass("ParticleEmitter") then table.insert(smokes, p) end
				if p:IsA("PointLight") then table.insert(lights, p) end
				local inFall = p:FindFirstAncestor("Cascade") ~= nil
				if inFall and p:IsA("ParticleEmitter") and p.Name == "Flow" then
					check("w4 lava fall muted", near(p.Color.Keypoints[1].Value, SPARK) and p.LightEmission <= 0.5, p:GetFullName())
				end
				if not p:IsA("BasePart") then continue end
				if inFall and (p.Name == "CascadeSheet" or p.Name == "CascadeSpout" or p.Name == "CascadePool") then
					check("w4 lava fall muted", near(p.Color, LAVA), p:GetFullName())
				elseif inFall and (p.Name == "FallStreak" or p.Name == "PoolRipple") then
					check("w4 lava fall muted", near(p.Color, EMBER) and select(2, p.Color:ToHSV()) <= 0.65, p:GetFullName())
				end
				if p.Material == Enum.Material.Neon and not inFall then
					neon += 1
					check("w4 neon places", NEON_OK[p.Name] == true, p:GetFullName())
				end
				if group ~= "obstacles" and not inFall and p.Transparency < 1 and p:GetAttribute("Motion") ~= "Fall" then
					local x0, x1, h0 = box(p)
					check("w4 open floor", not (x1 > -95.2 and x0 < 95.2 and h0 < 30), p:GetFullName())
				end
			end
		end
	end
	check("w4 neon places", neon <= 11, neon .. " small Neon lights")
	local look = #smokes == 1 and smokes[1]:FindFirstAncestor("Look")
	check("w4 one smoke", look and look.Parent:GetAttribute("Kind") == "Giant", #smokes .. " smoke plumes")
	local lit = {}
	for _, l in ipairs(lights) do lit[l.Parent.Name] = (lit[l.Parent.Name] or 0) + 1 end
	check("w4 lights", #lights == 2 and lit.HearthBed == 1 and lit.CraterEmber == 1, #lights .. " PointLights")
	for _, o in ipairs(CS:GetTagged("Obstacle")) do
		local l = areaOf(o) == k and o:FindFirstChild("Look")
		if not l then continue end -- (`plaza look` reports a missing look)
		local n, g = 0, 0
		for _, d in ipairs(l:GetDescendants()) do
			if d:IsA("BasePart") and d.Material == Enum.Material.Neon then n += 1; if CS:HasTag(d, "Glow") then g += 1 end end
		end
		local want = (o:GetAttribute("Kind") == "Giant" or o:GetAttribute("Look") == "Deco_Vent") and 1 or 0
		check("w4 glowing vents", n == want and g == want, ("%s: %d Neon, %d glowing"):format(o:GetFullName(), n, g))
	end
	for _, o in ipairs(CS:GetTagged("Obstacle")) do -- shared A5: Giant and Landmark looks fill their collider
		local kind = o:GetAttribute("Kind")
		local l = areaOf(o) == k and (kind == "Giant" or kind == "Landmark") and o:FindFirstChild("Look")
		if not l then continue end
		local half, top, held = o.Size / 2, -math.huge, { false, false, false, false }
		for _, p in ipairs(l:GetDescendants()) do
			if not p:IsA("BasePart") then continue end
			local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
			for i = 0, 7 do -- the part's corners in the collider's frame
				local c = o.CFrame:PointToObjectSpace(p.CFrame * (p.Size / 2 * Vector3.new(i % 2 * 2 - 1, i // 2 % 2 * 2 - 1, i // 4 * 2 - 1)))
				lo, hi = lo:Min(c), hi:Max(c)
			end
			top = math.max(top, hi.Y)
			for q = 0, 3 do -- the centre of each quarter, at (+-X/4, +-Z/4)
				local qx, qz = (q % 2 * 2 - 1) * half.X / 2, (q // 2 * 2 - 1) * half.Z / 2
				if lo.X <= qx and qx <= hi.X and lo.Z <= qz and qz <= hi.Z and hi.Y >= -half.Y + 0.45 * o.Size.Y then held[q + 1] = true end
			end
		end
		check("w4 look fills", top >= -half.Y + 0.85 * o.Size.Y and held[1] and held[2] and held[3] and held[4],
			("%s: top %.2f of its height, quarters %s %s %s %s"):format(o:GetFullName(), (top + half.Y) / o.Size.Y, tostring(held[1]), tostring(held[2]), tostring(held[3]), tostring(held[4])))
	end
	for _, m in ipairs(roots.walls) do
		local style = m.Name == "WallBuild" and m:GetAttribute("Style")
		if style then
			check("w4 build sides", (style == "Forge") == (m:GetBoundingBox().X < 0), m:GetFullName() .. " " .. style)
			for _, p in ipairs(style == "QuarryLedge" and m:GetDescendants() or {}) do
				if p:IsA("BasePart") then
					local _, _, h0 = box(p)
					check("w4 quarry ledge high", h0 >= 30, p:GetFullName() .. (" %.1f over the slope"):format(h0))
				end
			end
		end
	end
	for _, m in ipairs(roots.dressing) do
		if m.Name == "Nook" or m.Name == "WallTop" then
			local n = CS:HasTag(m, "Lively") and 1 or 0
			for _, d in ipairs(m:GetDescendants()) do if CS:HasTag(d, "Lively") then n += 1 end end
			check("w4 plants move", n >= 1 and (m.Name == "WallTop" or n == 1), m:GetFullName() .. ": " .. n .. " movers")
		end
	end
end
```

What each line asserts:

| Check | Asserts |
|---|---|
| `w4 lava fall muted` | the fall's sheet, spout and pool are (190, 90, 60), not today's (255, 110, 30); its streaks and ripples are the muted ember (215, 130, 80) (saturation <= 0.65), not (255, 220, 90); its `Flow` sparks are (200, 110, 70) at LightEmission <= 0.5 (shared A3) |
| `w4 look fills` | each Giant and Landmark look reaches 0.85 of its collider's height, and each quarter of the collider's box (split at its centre in X and Z, in the collider's own frame) holds a part covering the quarter's centre and reaching 0.45 of the height (shared A5): the cone (7.4), the outcrop (7.6) and the mound (7.7) all pass |
| `w4 neon places` | every Neon part outside the fall is one of the 8 named small lights, and there are at most 11 |
| `w4 open floor` | no dressing or wall part (the fall, the ash fallers and the invisible particle box aside) stands over the floor (\|x\| < 95.2) lower than 30 over the slope, flat or not: no lava streams, pools or plates come back |
| `w4 one smoke` | exactly one smoke plume in the area, on the Giant's look |
| `w4 lights` | exactly 2 PointLights, one in the hearth and one in the crater |
| `w4 glowing vents` | the Giant and each vent mound carry exactly one glowing Neon ember; every other look (rocks, logs, trees, obsidian, boulders) has none |
| `w4 build sides` | the Forge stands on the left wall and the QuarryLedge on the right, whichever wall the fall picked |
| `w4 quarry ledge high` | every QuarryLedge part, its slab included, is at least 30 over the slope (the `up = 41` decision) |
| `w4 plants move` | each nook has exactly one swaying plant group and each wall top at least one mover |

The shared checks of 7.3 (`plaza cascade` with `PLAZA_FALLS[4]`, `plaza wall builds` with `PLAZA_BUILDS[4]`, `plaza
cover`, `plaza look`, `plaza look covers its collider`, `plaza look planted`, `plaza slider look welded`, `plaza level
sign`, `plaza odds board`, `plaza gate pillars`, `plaza nooks and wall tops`, `plaza falling` (24 >= 20), `plaza
glows` (11), `plaza palette`, `plaza small lights`, `no creatures`, `plaza budget`, `plaza phone limits`, `plaza roll
zone clear`, `plaza decor flags`) all bind as written; the numbers above meet each. Names were checked against
`no creatures`' word list: no part is called "...Head", "...Horn", "...Mouth" or "...Face" (hence `HammerIron`,
`AnvilTip`, `VentPit`).

## 15. Screenshots that prove it

The protocol is shared 8 (edit mode right after a rebuild, FieldOfView 70, `CFrame.lookAt(eye, target)`, the
2260 x 768 window, no white captures). World 4's views from `build/cameras.luau` `[4]` plus Task 0's `odds` view, each
saved as `shots/world4-<view>.png` next to its `-before`, and world 3's `top` retaken (its eye (0, 205, -925) stands in
area 4):

| View | Eye -> target | What the after-shot must show (pass) |
|---|---|---|
| `foot` | (0, 196.6, -922) -> (0, 224.3, -1070) | Open dark floor with only the obstacles on it (basalt rocks, charred logs, stone pines, obsidian outcrops, vent mounds, the cinder cone smoking at row 27), no lava on the floor; dark walls with strata, basalt reliefs and rust seams, no Neon veins; the one muted lava fall with muted streaks, wherever `pickFall` put it (right wall at -1060 expected; left at -1090..-1098 or right at -982 otherwise: the view must show it, plaza critic #3); nooks low at both cliff feet; the Forge low on the left wall; pines and basalt columns on the skyline; the QuarryLedge high on the right wall; ash falling. Count of standing pieces (Nook, WallTop, WallBuild, Cascade, gate, OddsBoard) at most 7 in every 100-stud window (see below) |
| `top` | (0, 265, -1205) -> (0, 201.4, -1010) | The same zone from its top: the QuarryLedge near the camera on the right, the Forge far on the left, the LEVEL board far down at -910.5, at most 7 standing pieces per 100 studs |
| `above` | (0, 410, -770) -> (0, 210, -1070) | From the air: no lava curls on the floor (today's foot-to-top scatter of orange streams and pools is gone), 6 calm wall tops instead of ~45 props, one fall |
| `sign` | (0, 226.9, -855.5) -> (0, 230.9, -910.5) | The cream LEVEL board ("LEVEL 4 / VOLCANO RIDGE / 500 SPEED", walnut letters, red dash) on dark timber, its beam on two stone pads, iron ropes; below it the two stone gate pillars with warm lanterns and brick-red banners with a cream flame. No Neon trim, no drips |
| `wall` | (20, 228.6, -1020) -> (110, 251.4, -1080) | The right wall: the lava fall and its flat rimmed pool (when picked on the right), the QuarryLedge further up the wall (-1140) with its lit window and hoist, seams and basalt reliefs, nooks at the foot. No skull, no lair gate, no ledges |
| `egg` | (-8.8, 215.4, -1053.2) -> (-14.8, 212.4, -1061.2) | The Large egg on open ash, nothing glowing on the floor round it; the vent mound of row 25 and the left wall's nooks behind |
| `odds` | (-72, 191.9, -928) -> (-95.6, 191.0, -928) | The timber odds board on its posts with its lamp; cream panel "LAVA EGG", RARE 35%, EPIC 35%, LEGENDARY 22%, MYTHIC 8% with coloured dots, all readable |
| `world3-top` (retake) | (0, 205, -925) -> (0, 141.4, -730) | World 3 unchanged; only world 4's new gate pillars stand in the foreground |

**Crowding (shared A2, A11).** Pieces counted by 8.4 rule 2 on both walls. Expected build (fall right at -1060):
gate -910, odds board -928, wall tops -933 L, -979.7 R, -1026.4 L, -1073.1 R, -1119.8 L, -1166.5 R, nooks 1 (-962.5 L),
2 (-997.5 R), 5 (-1102.5 L), 6 (-1125.5 R, pushed by the QuarryLedge), 7 (-1160.5 L), the Forge -1015 L, the fall
-1060 R, the QuarryLedge -1140 R: 16 pieces over 280 studs, 5.7 per 100 (world 5's gate at -1190 is a 17th in the
top windows). **Worst window: 7**, for example -928 .. -1028 (odds board, wall tops -933, -979.7, -1026.4, nooks 1
and 2, the Forge) or -1067 .. -1167 (wall tops -1073.1, -1119.8, -1166.5, nooks 5, 6 and 7, the QuarryLedge).
**Across the 3/4 border: 7**, -833 .. -933 (world 3's wall tops -839.8 and -886.5 and nooks 6 and 7, world 4's gate,
odds board and wall top -933; world 4's spot 0 is skipped for it). Checked over every window start from -800 to
-1090, in 1,000-3,000 simulated builds per fall spot (nook jitter, both builds at any search spot `avoid` allows,
pool radius, world 3's jitter and niche search): every one peaks at 7 in the zone and across the border, also for the
left and the -982 fall places with their own skip lists (6.1). The builder recounts the windows on the built map from
the `foot` and `top` views (and world 3's `top` retake for the border) and writes the worst one in the ledger.

Each pair is read side by side and gets one line in the task report (shared 8.4: identity "dark rock with a little
lava light", calmer, nothing on the floor but obstacles and the fall's flat pool, no creature, no saturated colour,
Neon only on small lights and the one fall, cream signs, hub finish, obstacles and eggs where they stood).

## 16. Why it is calmer than before

Compared with the before-shots (`.superpowers/recon/shots/world4-before.png`, `shots/world4-*-before.png`):

- **The floor is open.** Before, the `foot`, `top`, `egg` and `above` shots show orange-and-yellow Neon lava streams
  curling across the path, glowing pools with red halos and dark crust plates: about 280 parts on the walking and
  rolling ground. After: nothing on the floor but the obstacles (with one small cinder clump each) and the fall's pool
  lying flat at the wall's foot. `w4 open floor` keeps it that way.
- **One lava light instead of hundreds.** Before: ~650 Neon parts (two full-height falls, ~31 zigzag veins per area
  with pockets, the streams, the sign's trim and drips, ember chips in the cover, the builds' eyes, drool, spike tips
  and flames). After: 22, of which 11 are the one fall in a muted (190, 90, 60) and 11 are small glints and lamps no
  bigger than 2.4 studs. Glows ~50-60 -> 11, smoke plumes ~22 -> 1, lights ~7 -> 2, looping sounds ~16 -> 1, embers
  rate 30 -> 12, ash 50 -> 24, clouds 3 -> 2.
- **No creatures, no lair.** Before, the `wall` and `foot` shots show bone-white dragon skulls with glowing eyes and
  fangs on both walls and spiked lair gates with fire bowls. After: a forge and a quarry ledge, both people's
  work places, hand-built from timber, stone and iron in the area's dark palette.
- **Fewer, better pieces.** Before: ~50 purple Blender props, 15 floating ledges, 8 builds, 2 falls and ~31 veins per
  area: about 108 standing pieces along the edges, about 38 per 100 studs of path. After: 5 nooks (4 if the fall lands
  elsewhere), 6 wall tops, 2 builds, 1 fall, the gate and the odds board: 16, 5.7 per 100 studs, and no 100-stud
  window over 7 (section 15). Look parts ~1,480 -> about 440.
- **Muted and of a piece with the hub.** Before: saturated orange (255, 110, 30) everywhere and loud purple obsidian
  (sat 0.54). After: every non-Neon colour at saturation <= 0.63 (basalt, ash, cinder, rust seams, olive pines, dusty
  rose fireweed), studded plastic, timber and stone, cream signs with walnut letters and a red dash, like the hub.
- **Gentle motion.** Plants and pines sway 1-3 degrees over 5-7 s, the board swings 1 degree, one smoke plume rises
  slowly, embers and ash drift. Nothing spins, bobs or flickers fast.
- **Still Volcano Ridge.** Dark rock walls and strata, the ash-coloured ground, one glowing lava fall with its rumble,
  smoking cinder cone, ember-lit vents, obsidian, rust seams in the rock, rising embers and falling ash: dark rock with
  a little lava light.

## Revision log (round 1, from the gameplay, plaza and build critiques and shared A1-A11)

- gameplay 1 (Giant shell): 7.4 rebuilt: foot straight under the ball's centre, four upright tiers (1.0s to 0.45s, 0.96s to 0.63s, 0.78s to 0.73s, 0.57s to 0.81s) that hold the sphere at every height (sampled: no point outside); coverage-by-height note; 9 parts.
- gameplay 2 (Obsidian shell): 7.6 rebuilt: four untilted shards, one per quarter (0.48X x 0.48Z at +-0.25X/Z), 0.62-0.92Y tall over a full base; 9 parts.
- gameplay 3 (Vent corners): 7.7 rebuilt: square MoundBase d x 0.5Y x d, drum 0.95d to 0.8Y, top 0.7d to Y; 7 parts.
- gameplay 4 / build 1 / A9 (non-uniform Balls): every Ball uniform (Rock, RollingBoulder, nook A); nook B's mound and nook D's rosette are DISC cylinders; Rock footprint now 1.0 (7.1), boulder 0.96 (7.8).
- gameplay 5 (fall vs Forge): left candidates replaced by -1090/-1095/-1098 (63+ from the Forge's whole search range -1003..-1027 and its avoid); 9.1.
- gameplay 6 (third place): FALLS now has three places: right -1060/-1056, left -1090..-1098, right -982 (margins worked out in 9.1).
- gameplay 7 / build 11 (nook width rule, spot 0 wording): "inn + half the world x extent" (Size.Y for DISC cylinders); spot 0/7 move conditions and ranges stated exactly (6.1).
- plaza 1 / A1 / A2 (crowding): Forge to -1015, QuarryLedge to -1140 (coordinator ruling); `kit.nookSkip` returned by `pickFall` per fall place ({0,3,4} / {0,3,4,6} / {0,1,3,4}); worst window 7 stated and simulated with the build searches (6.1, 15). Ruling: the critic's {1,4} held only with the Forge fixed at -1015; with its +-12 search it reaches 8 in ~28% of builds.
- A11 (border, coordinator note): spot 0 skipped in every case so the -833..-933 window across the 3/4 border holds 7 (world3.md 6.2's pieces); stated in 6.1 and 15.
- plaza 2 / build 4 / A3 (saturated streaks): after `Plaza.walls`, FallStreak/PoolRipple recoloured C(215, 130, 80), `Flow` emitter C(200, 110, 70) at LightEmission 0.5 (section 4); `w4 lava fall muted` extended to them (14).
- plaza 3 (fall in the foot view): the `foot` view must show the fall wherever it lands (15).
- plaza 4 (cool pinks): fireweed C(160, 96, 96), C(178, 118, 110) (3).
- build 2 / A5 (look fills): `w4 look fills` added to WORLD[4] with code; cone, outcrop and mound meet it (14, 7).
- build 3 / A8 (helper order): section 4's shape lists every local (V, DISC, stand, flat, smoke, NOOK, NOOK_ORDER, TOP_ORDER, FALLS, pickFall) before `local kit`; 9.1's block replaces the pickFall line; kit declared, then filled.
- build 5 (Branch parent): both Branch sticks get `Parent = m` and exact world points (6.2, 7.3).
- build 6 (Landmark dispatch): `kit.Landmark` written with the Ball fallback to the Giant look, smoke/light/ember gated so the w4 checks still hold (7.5).
- build 7 (buried ground pieces): the ground cinders/chips of the Giant, Obsidian and Vent dropped; Vent ash patches moved inside the base's top.
- build 8 (A1): skip indexes named and checked 0-based in 4.5's order (6.1).
- build 9 (A6): egg positions recorded before the build; pickFall's error says how to pick a new spot and log it (9.1).
- build 10 (A2): worst window stated instead of the zone average (15, 16).
- Counts updated: nooks 4-5 (42 parts max), dressing <= 167, obstacles 106-134, new parts about 440 (max 482), Lively <= 49, sway movers >= 13; Neon 22, glows 11, lights 2, emitters 4 unchanged.
- Fixed in passing: the first Large egg is 100 (not 70) from the first fall candidate.
