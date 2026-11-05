FINAL (critiqued by gameplay, plaza and build critics; revised)

# World 2, Pine Forest, in the Plaza way

Status: revised after the gameplay, plaza and build critiques and shared.md's amendments A1-A8 (2026-11-05). Builds on `design/shared.md` (FINAL); every section number
written as "shared 4.8" points there. Line numbers are today's `build/map.luau` (2,407 lines) and `build/mapcheck.luau`
(1,213 lines).

## 0. How to use this doc

The Mac builds world 2 from shared.md plus this doc, in the order of shared 9.2. This doc only decides what shared.md
leaves to a world:

- the world 2 block in PLAZA AREAS (shared 3.4, 4.1): its palette additions, its `kit` and `Plaza.build[2]`, written out
  in full as code in section 11 (one `do ... end` block, 25 locals of its own, under the 40 of shared 3.4);
- in `build/mapcheck.luau`, inside the Plaza check block of shared 7.3: `PLAZA_BUILDS[2]`, `PLAZA_FALLS[2]` and
  `WORLD[2]` (section 14, exact code);
- the screenshots that prove it (section 15).

Everything else is the shared helpers, called exactly as shared 4.1 shows: `Plaza.levelSign`, `Plaza.oddsBoard`,
`Plaza.gatePillars`, `Plaza.walls`, `Plaza.looks` (with `Plaza.footing`), `Plaza.nooks`, `Plaza.wallTops`, `Plaza.sky`.
The world 1 task writes them; this doc never redefines one. Sections 4 to 6 restate what they build in world 2 with
world 2's numbers, so the Mac can check the shots against them.

Rules this doc keeps (shared 2.1-2.3, 3.4, 4.0): every part is made with `deco` (or `with`, or a shared helper that uses
`deco`); nothing draws from an old stream (`rng`, `drng`, `erng`, `wrng`, `grng`, `brng`, `lrng`); every
`lively`/`glow` ends with the life stream `rl` (or `kit.rl`, the same stream, section 11); no `part`, `stone`, `prop`,
`placeProp`, `plazaBoard`, `puff` or `smoke` (`puff` is LIFE's and goes at the cleanup; WALL DESIGN's `smoke` parents its
emitter straight to a part, which mapcheck does not count as a puff, so the cabin makes its own `Smoke` attachment);
no Blender props, MeshParts, Decals or Textures; only SmoothPlastic (studded by STUDS), Neon for small lamps, Glass only in
the cascade's water.

Coordinates. Zone 2 runs from its gate at z = -350 (its downhill edge) up to z = -630 (world 3's gate). The floor is at
`Util.TrackY(z) = 300 * (-70 - z) / 1400`: 60.0 at z -350, 78.75 at -437.5, 90.0 at -490, 101.25 at -542.5, 120.0 at
-630. Across the canyon: the playable floor is |x| <= 95 (`hw`), the canyon walls' line is x = +-110 (`CANYON_W` = 220),
the rock faces stand at about |x| 97-101 near the ground, the wall tops (`WallGrass`) at `Util.TrackY(z) + 71`. "Left"
is x < 0 (wall-loop segment 6, `inward` = +x), "right" is x > 0 (segment 4, `inward` = -x). "Over the slope" means
measured square to the slope, as mapcheck's `inRollZone` does.

## 1. Identity: what stays, what calms down

World 2 is "pines and timber". The Plaza version keeps every part of that identity and drops the clutter, the loud
colours and the camp props.

| Today (before-shots) | Plaza (this doc) |
|---|---|
| ~25 voxel pines on the path's edges and ~22 on the wall tops, in saturated greens | 6 wall-top groups of 2 hand-built tiered pines (12 pines), in three muted forest greens; tree obstacles and 3 pine landmarks are the same tiered pine |
| voxel stumps, log piles, red-and-white mushrooms on the floor at x +-86..89 (inside the roll zone) | 6 small nooks at the foot of the cliffs (|x| >= 95.3; the 2 spots facing the builds are skipped, `kit.nookSkip`): a stump, a log stack, ferns, cream and tan mushrooms, two with a lantern |
| 14 lantern posts on the cliff faces, Neon, 14 PointLights (range 18) | 2 nook lanterns, the mine lamp, the cabin window: 4 small warm glows, 1 PointLight (range 10) |
| a campfire on the wall top (flames, smoke, Fire sound) | removed: camp theming (spec anti-goal); the cabin's chimney smoke is the one plume left |
| Roots on the walls every 22 studs (20-46 long, ~26 strands of ~12 parts) and 15 floating ledges with orange fungus | one short root (3-5 segments) with two cream and tan shelf fungi every 48 studs per wall; no ledges |
| 2 waterfalls (one per wall) | 1 waterfall (Water style, muted blue), its rim lying flat |
| 8 wall builds (4 mine entrances, 4 log cabins) with gold ore, a "MINE" board, Neon windows | 2 builds: one timber mine entrance on the ground (left wall), one log cabin on a deck up the face (right wall) |
| LEVEL sign: a 230-long log beam, a dark 90 x 16 banner in yellow LuckiestGuy, moss balls on the beam | the shared Plaza sign: cream board with walnut letters and a red dash, on world 2's timber |
| odds board: dark board, emoji, rarity-coloured text | the shared cream odds board on two timber posts with a lamp |
| gate: a bare ForceField | two stone pillars with lanterns and two green cloth banners with a cream pine |
| fireflies at rate 10, 3 sky clouds, 50 falling leaves (orange, saturation up to 0.83) | pale dust motes at rate 5 (the kept emitter restyled, shared A3: the old yellow-green glow reads as insects), 2 clouds, 24 falling needles in muted needle browns |
| Blender obstacle looks, incl. `Rock_Meatball`, `Rock_CoffeeCup`, `Log_Baguette`; 2-4 pebbles per rock; 5-12 tufts round every obstacle | hand-built mossy stones, logs with cut ends, tiered pines, a giant stump, a log-pile landmark; one footing patch and one fern or mushroom per standing obstacle; nothing at logs; no pebbles |

Palette in one line: deep and mid pine greens (58, 110, 72) / (74, 128, 84) / (46, 92, 60), timber browns (150, 100, 62) and
(96, 64, 40), cut wood (196, 160, 110), moss (96, 140, 80), grey stone (128, 124, 112), cream and tan accents
(236, 220, 170) / (214, 160, 110), needle browns for the fallers (150, 112, 72) / (176, 144, 100) / (128, 96, 64), and one
warm lamp colour (255, 226, 170). The floor (50, 135, 65), the cliffs and the
strata stay exactly as they are (frozen, shared 5.1).

## 2. Where things are (zone 2 coordinates)

Every standing piece of the world, from the gate up. "Side" -1 is the left wall, +1 the right.

| z | What | Side, x | Height |
|---|---|---|---|
| -350 | the `Gate` (gameplay, untouched) and `GatePillars` (section 5) | both, pillars at x = +-97.8 | pillars 27.4 tall from y 59.36 |
| -350.5 | `LevelSign` (section 4) | across, beam on the wall tops at x +-104 | board centre y 110.86 |
| -368 | `OddsBoard` (section 6) | left, x -95.6 .. -97 | board 66.46 .. 75.46 |
| -373, -466.4, -559.8 | `WallTop` 0, 2, 4 (section 7.2) | left, x = -(103 +- 2) | on the WallGrass top |
| -419.7, -513.1, -606.5 | `WallTop` 1, 3, 5 | right, x = 103 +- 2 | on the WallGrass top |
| -367.5, -507.5, -577.5 (each +-6) | `Nook` spots 0, 4, 6 (section 7.1); spot 2 (-437.5, across from the mine) is skipped (`kit.nookSkip`) | right, ground point x 99 | <= 9 |
| -402.5, -472.5, -612.5 (each +-6) | `Nook` spots 1, 3, 7; spot 5 (-542.5, across from the cabin) is skipped | left, ground point x -99 | <= 9 |
| -437.5 (the spot search moves it up to 12) | `WallBuild` MineEntrance (section 9.5) | left, on the ground | 0 .. 12 over the slope |
| picked at build time, -480 .. -500 (right) | the `Cascade` (section 9.4) | right (left, same z range, as a fallback) | wall top to pool |
| -542.5 (+-12) | `WallBuild` LogCabin (section 9.6) | right, up the face | 32 .. 52 over the slope (deck at 41) |
| every 48 +- 15% | `Root` features (section 9.3) | both walls | 42 .. 70 over the slope |

Why these spots. Same-side nooks are 70 studs apart (they alternate sides every 35), so each build sits midway between
two of them: then even after the nook jitter (+-6) and the build's spot search (+-12) a nook keeps at least 17 studs
from the build's centre, more than the W/2 + 4 (12 and 14) that would push it away (shared 4.5). The ground build is in
the zone's downhill half and the face build in its uphill half, on opposite walls (shared 4.9); the ground build keeps
69.5 studs from the odds board (needs W/2 + 9 = 17) and 87.5 from the gate (needs W/2 + 6 = 14). The cascade shares the
right wall with the face build: every cascade spot on the right list is at least 30.5 studs from the face build's
nearest spot (-530.5; `avoid` needs W/2 + 14 = 24); the mine stands on the other wall. The right wall then
carries the fall and the cabin, the left wall the odds board and the mine: two pieces on each wall, and the `wall` view
(it looks at the right wall from z -460) shows the fall, the cabin and the roots.

Crowding, per 100-stud window (shared A2; counted by shared 8.4 rule 2 on both walls: nooks, wall tops, builds, the
cascade, the gate, the odds board; the LEVEL sign is not on that list). Each build used to face a nook at the same z
(the mine and spot 2 at -437.5, the cabin and spot 5 at -542.5), which put 8-9 pieces in some windows although the zone
holds 19 (6.8 per 100). So `kit.nookSkip = { 2, 5 }` (shared A1; 0-based in 4.5's order, which is this table's: spot 2
is the right wall's -437.5, spot 5 the left wall's -542.5) leaves 6 nooks and 17 pieces (6.1 per 100), and the
cascade's spots are limited to z -480 .. -500 (9.4), away from wall top 2 (-466.4) and nook 3 (-472.5). At the
nominal positions (nook jitter 0, builds at their z, fall at -480 to -500) the worst window holds 7: z -350 .. -450
(gate, odds board, nook 0, wall tops 0 and 1, nook 1, the mine); every other window holds 7 or fewer (worked out over
every window start, the fall at -480, -490 or -500). One jitter case reaches 8: nook 3's draw within 1.5 studs of its
+6 limit (z above -468, about one build in eight) puts it in the window -368 .. -468 with the odds board, nook 0, wall
tops 0-2, nook 1 and the mine. The streams are fixed, so the builder sees this once: if the built `foot` / `top` count
finds 8 in any window, add 3 to `kit.nookSkip` (`{ 2, 3, 5 }`, the left wall keeps nooks 1 and 7) and say so in the
report. (A fall at -470, the old first pick, gave 8 at the nominal positions; at -510 .. -530, 8 round the cabin.)

The colliders (gameplay, frozen; derived from map.luau 741-771, the build was not run). World 2 has 7 rows, `Spacing` 38,
at z = -615, -577, -539, -501, -463, -425, -387 (global rows 6-12; world 1 has rows 1-5). Lanes are 34.8 wide, centred at
x = -69.6, -34.8, 0, 34.8, 69.6 (+-4 jitter). Kinds by slot (the landmark and giant slots follow from the counting, the
singles from `rng`):

| Row z | first slot (lane) | second slot (lane) |
|---|---|---|
| -615 | single (2) | Landmark `Deco_Pine` (4) |
| -577 | single (3) | single (5) |
| -539 | Landmark `Deco_LogPile` (4) | single (1) |
| -501 | single (5) | Landmark `Deco_Pine` (2) |
| -463 | Giant (1) | single (3) |
| -425 | Landmark `Deco_LogPile` (2) | single (4) |
| -387 | single (3) | Landmark `Deco_Pine` (5) |

So: 14 colliders, 8 singles (each a Rock, Log or Tree; the split comes from `rng` and is not known without a build),
1 Giant (a ball 14-18 across, at x about -70, z -463), 3 Pine landmarks (box 0.92s x 1.6s x 0.92s, s = 14-20, any yaw),
2 LogPile landmarks (box 0.92s x 0.5s x 0.46s, any yaw). Lane 5 (x about 70, the right side) has a collider at z -577,
-501 and -387; lane 1 (left) at -539 and -463 (the giant). The six eggs come from `erng` and `clearSpot`; the first
`LargeEgg` stands at (62.1, -543.9) (`build/cameras.luau` aims the `egg` view at it).

## 3. The palette and the kit

`Plaza.palette[2]` is shared 5.2's entry, unchanged:

| key | colour | used for |
|---|---|---|
| `stone` / `stoneDk` | (176, 170, 152) / (140, 135, 118) | gate pillars, sign pads, chimney |
| `kerb` | (150, 140, 118) | (not used in world 2) |
| `wood` / `woodDk` | (150, 100, 62) / (96, 64, 40) | timber: boards, beams, posts, deck, cabin logs |
| `rope` / `metal` / `brass` | (175, 150, 105) / (70, 64, 58) / (190, 150, 84) | sign ropes, hoist rope; lamp caps and hooks; lantern finials |
| `glow` | (255, 226, 170), Neon only | every lamp and the cabin window |
| `cloth` | (96, 128, 86) | gate banners |
| `patch` | (92, 96, 52) | `Footing` under standing obstacles |
| `track` | (64, 120, 60) | (no sweepers in world 2) |
| `rock` / `rockDk` | (128, 124, 112) / (100, 98, 90) | stones, ore, nook rocks |
| `bark` / `cut` | (96, 64, 40) / (196, 160, 110) | trunks, logs, roots / cut ends |
| `leaf` / `leaf2` / `leaf3` | (58, 110, 72) / (74, 128, 84) / (46, 92, 60) | pine tiers, ferns |
| `bloom` | { (236, 220, 170), (214, 160, 110) } | mushroom stems and caps, shelf fungi |
| `moss` | (96, 140, 80) | moss on stones, logs, the stump and the cabin roof |
| `water` / `rim` | (100, 170, 210) / (128, 124, 112) | the cascade (its pool comes out (72, 138, 206)) and its rim |
| `fall` | { (196, 122, 66), (214, 172, 98), (160, 88, 60) } in shared 5.2; replaced by the block (below) | the 24 fallers |

World-only keys, added by the world 2 block itself as its first lines (shared 5.2 allows a world to add keys; Task 0's
table stays byte for byte). Saturations checked: 0.54, 0.49, 0.26, 0.10, 0.51, all under `plaza palette`'s 0.75. The
block also replaces `pal.fall` (the field of the same palette table, set at build time; Task 0's source line is not
edited): shared 5.2's (196, 122, 66) and (160, 88, 60) (saturation 0.66 and 0.63) are broadleaf autumn colours, and
pines shed brown needles. The new list is three needle browns, saturation 0.52, 0.43 and 0.50; it is still a list of
three, so `fallers` draws exactly as before (shared 4.7).

```lua
local pal = Plaza.palette[2]
pal.barkDk = C(78, 54, 36)   -- the giant stump's root flare
pal.ring = C(172, 136, 88)   -- growth ring on cut wood
pal.shaft = C(38, 32, 28)    -- the dark of the mine's mouth
pal.iron = C(84, 80, 76)     -- the ore cart
pal.clay = C(170, 112, 84)   -- the flower pot on the cabin deck
pal.fall = { C(150, 112, 72), C(176, 144, 100), C(128, 96, 64) } -- needle browns for the fallers (10.1)
```

The kit (shared 4.1), with what each field is and where it is specified:

| field | value | section |
|---|---|---|
| `pal` | `Plaza.palette[2]` (with the keys above) | 3 |
| `emblem(gui)` | a cream pine of three stacked diamonds and a trunk | 5 |
| `nook(at, side, rd, rl)` | one of four nooks, in a fixed order | 7.1 |
| `nookSkip` | `{ 2, 5 }`: the nook spots facing the mine and the cabin are not built (shared A1) | 2, 7.1 |
| `wallTop(at, side, rd, rl)` | a tall and a small tiered pine | 7.2 |
| `feature(on, d, g, top, rw, rl)` | a short root with two shelf fungi | 9.3 |
| `Rock`, `Log`, `Tree`, `Giant`, `Landmark` | the five kinds in zone 2 (no `RollingBoulder`, no `IceBlock`) | 8 |
| `cover(at, ro)` | one fern (2 parts) or one mushroom (2 parts) | 8.7 |
| `coverCount` | 1 | 8.7 |
| `cascade` | `{ side = 1, z = -490, style = "Water", water = pal.water, rim = pal.rim }`; side and z are set at build time by `fallSpot` | 9.4 |
| `builds` | MineEntrance (left, z -437.5, W 16, H 11, up 0, out 3) and LogCabin (right, z -542.5, W 20, H 10, up 41, out 6) | 9.5, 9.6 |
| `rate` | 5 (the shared Fireflies rate 6, minus a sixth; shared 4.6 allows +-50%); the emitter is then restyled as dust motes (shared A3) | 10.1 |
| `rl` | the area's life stream, set by `Plaza.build[2]` before `Plaza.walls`, so the builds' `draw` can glow their lamps | 11 |

## 4. The LEVEL sign and its support

Built by `Plaza.levelSign(sf, 2, kit, rl)` (shared 4.2) into Model `LevelSign` in `Map/Stadium/World2`. World 2 adds
nothing to it. With world 2's numbers:

- `zs` = `signZ(2) + 3.5` = -350.5 (as today, so the `sign` camera frames it); board centre `yb` = `Util.TrackY(-354) + 50`
  = 110.86.
- Support: two rays straight down at x = -104 and x = 104, z -350.5, from y `Util.TrackY(-350.5) + 150` = 210.1, 200 long,
  against `wall` only. They hit the WallGrass tops of the columns there, about y 131 (a ray that finds nothing counts as
  131.1). `top` = the higher hit. `SignPad` x2: 5 x (top + 0.8 - hit.Y) x 5 stone blocks standing on each hit at
  x = +-104, `pal.stoneDk` (140, 135, 118). `SignBeam` 216 x 2.4 x 2.4 at (0, top + 2.0, -350.5), `pal.wood`
  (150, 100, 62), resting on both pads. `BeamCap` x2 0.4 x 2.8 x 2.8 at x = +-108.2, `pal.woodDk` (96, 64, 40).
- Hanging Model `SignHang`: `LevelBoard` 60 x 13 x 0.6 at (0, 110.86, -350.5), `pal.wood`, made with `Plaza.board`;
  `BoardCap` 61.2 x 0.5 x 1.1 on its top edge (centre y 117.61), `pal.woodDk`; `SignRope` x2 0.35 x L x 0.35 at
  x = +-24 from the cap's top (117.86) to the beam's underside (top + 0.8, about 131.9, so L is about 14),
  `pal.rope` (175, 150, 105); `RopeHook` x2 0.5 x 0.6 x 0.5 at the rope tops, `pal.metal` (70, 64, 58).
  `lively(SignHang, "Swing", rad(1), 6, { Pivot = CFrame.new(0, top + 0.8, -350.5) }, rl)`: the pivot is at z -350.5,
  inside area 2, so it is area 2's one swing (mapcheck `lively area`).
- Faces (both sides the same, `PixelsPerStud` 18): "LEVEL 2" in FredokaOne `SUB` (110, 90, 68) at 0.2; "PINE FOREST" in
  LuckiestGuy `INK` (59, 42, 29), 0.4 tall at 0.5; "50 SPEED" (`Util.Format(50)`) in FredokaOne `INK` at 0.85; the red
  dash `PZ.red` (217, 71, 60) at 0.72. No icon, no gradient, not the theme's font.
- 11 parts. Removed with the old sign: the 230-long log `SignBeam`, the 90 x 16 `Banner` in its `SignBoard` Model, 4
  `SignTrim`, 2 rope `SignHanger`, 10 moss-ball `SignDecor`.

## 5. The gate surroundings (gate at z = -350)

The `Gate` part (220 x 26 x 1.5 ForceField at y 73, z -350, tag `Gate`, `MinSpeed` 50, `World` 2) is gameplay and is not
touched; Movement.client colours it per player. `Plaza.gatePillars(sf, 2, kit, rl)` (shared 4.3) builds Model
`GatePillars` in `World2`, every part centred at z = -350 exactly:

- Two pillars at x = -97.8 and 97.8 (inner faces at |x| 95.3 and 96.1), bottom at `Util.TrackY(-347.5) - 0.1` = 59.36.
  Stacked from the bottom: `Plinth` 5 x 1.4 x 5 `pal.stoneDk` (140, 135, 118); `GatePillar` 3.4 x 22 x 3.4 `pal.stone`
  (176, 170, 152); `Capital` 4.6 x 1 x 4.6 `pal.stoneDk`; `LanternBase` 1.8 x 0.35 x 1.8 `pal.metal` (70, 64, 58);
  `GateLantern` 1.2 x 1.6 x 1.2 Neon `pal.glow` (255, 226, 170), `glow(lantern, 5, 0.3, rl)`; `LanternCap` 1.7 x 0.45 x 1.7
  `pal.metal`; `LanternTop` Ball 0.45 `pal.brass` (190, 150, 84). The lantern's top is about 27.3 over the plinth's
  bottom (y about 86.6), well under the LEVEL board's bottom edge (y 104.4).
- On each pillar's downhill face: `BannerBar` 2.8 x 0.18 x 0.18 `pal.metal` at y 59.36 + 17 = 76.36, z -348.15; Model
  `GateBanner` with its `Cloth` 2.4 x 8 x 0.1 in `pal.cloth` (96, 128, 86) hanging from the bar, a SurfaceGui on the
  cloth's +z face (`Face = Back`, `PixelsPerStud` 40, `LightInfluence` 0) drawn by `kit.emblem`, and
  `lively(GateBanner, "Swing", 0.12, 4.5, { Pivot = CFrame.new(+-97.8, 76.36, -348.15) }, rl)`.
- 18 parts, 2 glows, 2 swings (the banners' pivots lie just downhill of the border, in area 1; mapcheck skips
  `GateBanner` by name in its lively tally and `plaza gate pillars` checks them, shared 7.2).

`kit.emblem(gui)`, world 2's cream mark: a pine, from three squares turned 45 degrees (diamonds) stacked so they overlap,
and a short trunk, all `Frame`s in (247, 240, 225) with `BorderSizePixel` 0 and `AnchorPoint` (0.5, 0.5), positioned in
pixels on the cloth's 96 x 320 px face (2.4 x 8 studs at 40 px per stud):

| Frame | Size (px) | Position | Rotation |
|---|---|---|---|
| tier 1 (top) | 26 x 26 | `UDim2.new(0.5, 0, 0, 98)` | 45 |
| tier 2 | 36 x 36 | `UDim2.new(0.5, 0, 0, 122)` | 45 |
| tier 3 | 46 x 46 | `UDim2.new(0.5, 0, 0, 150)` | 45 |
| trunk | 10 x 22 | `UDim2.new(0.5, 0, 0, 186)` | 0 |

It reads as a little stepped pine 0.8 of the cloth wide (65 px of 96) from y 80 to 197 px, where the hub's leaf sits
(centre 134 px). A plant, as shared 4.3 asks; nothing figurative.

Nothing else stands in the gate band (|z + 350| < 15 over the floor): nook spot 0 (right, z -367.5 +- 6) moves 12 studs
uphill when it comes within 20 of the gate line (shared 4.5), and nooks stand at |x| >= 95.3 anyway.

## 6. The odds board

`Plaza.oddsBoard(sf, 2, kit, rl)` (shared 4.4) builds Model `OddsBoard` at `zo` = `signZ(2) - 14` = -368, on the left
wall, facing +x:

- `OddsSign` 0.5 x 9 x 13 at x = -95.6, z = -368, bottom 4 over `Util.TrackY(-361.5)` = 62.46, so it spans y 66.46 to
  75.46 (centre 70.96); `pal.wood` (150, 100, 62).
- `OddsPost` x2 0.8 x h x 0.8 at x = -96.5, z = -361.1 and -374.9, from the ground to y 76.46 (h about 14.3 and 11.3),
  `pal.woodDk`; `OddsCap` 1.4 x 0.5 x 15.2 across their tops at x = -96.0, `pal.woodDk`; on the cap's middle the lamp:
  `LampBase` 0.9 x 0.25 x 0.9 `pal.metal`, `LampGlass` 0.7 x 0.9 x 0.7 Neon `pal.glow` (`glow(glass, 5, 0.3, rl)`),
  `LampHat` 1 x 0.3 x 1 `pal.metal`. 7 parts, 1 glow.
- Its panel (SurfaceGui on the `Right` face): "FOREST EGG" in LuckiestGuy `INK`, the red dash, then four rows (world 2's
  odds in `Config.RarityOrder`): COMMON 40%, UNCOMMON 35%, RARE 20%, EPIC 5%, each with its rarity's colour as a round dot.
- Removed: the old dark `OddsSign` (0.6 x 9 x 13, `Sign.Board` (120, 80, 50), an egg emoji, rarity-coloured LuckiestGuy text).

The ground build (the mine) keeps at least 57.5 studs from it, nook spot 1 (left) at least 28.5 (it needs 10).

## 7. Path-edge and wall-top dressing

### 7.1 Nooks (`kit.nook`, placed by `Plaza.nooks`, shared 4.5)
Eight spots, four per wall (section 2), of which `kit.nookSkip = { 2, 5 }` skips two (shared A1: `Plaza.nooks` still
makes every spot's draws in order, then does not build a listed spot, so no other spot moves). Six nooks are built.
`kit.nook(at, side, rd, rl)` builds the next nook of this fixed sequence (a counter in the block, reset each build; it
counts calls, so a skipped spot, or one dropped by 4.5's rules, takes nothing and the later ones shift by one):

`Stump, Lantern, Logs, Lantern, Ferns, Stump`

With no spot dropped that is: spot 0 (right, -367.5 then moved to about -379.5 by the gate rule) Stump, 1 (left, -402.5)
Lantern, 3 (left, -472.5) Logs, 4 (right, -507.5) Lantern, 6 (right, -577.5) Ferns, 7 (left, -612.5 then about -600.5)
Stump. Each wall has a stump, a lantern and one more nook; at most two lanterns. (If the builder adds 3 to `nookSkip`
(section 2), the calls are 0 Stump, 1 Lantern, 4 Logs, 6 Lantern, 7 Ferns: still one lantern per wall.)

The nook's frame: `p` = the ground point `at` gives (side x 99, `Util.TrackY(z)`, z) (`at` may be a Vector3 or a CFrame;
the code takes its `Position`). A piece is placed by `o`, how far it stands out from the x = +-99 line toward the path
(its world x = side x (99 - o)), and `a`, its offset along the wall (world z = p.Z + a). Every piece keeps
o + (its half-width in x) <= 3.7, so its inner face stays at |x| >= 95.3 (shared 4.0); its centre is at |x| <= 99.
Upright pieces stand with their bottom at `Util.TrackY(z + depth / 2) - 0.1 + lift` (shared 4.0; `lift` below is
negative where a piece is meant to grow out of the ground). The whole nook is one Model `Nook` (WorldPivot `CFrame.new(p)`)
in `World2`; its ferns and mushrooms are a child Model `Plants`, and
`lively(Plants, "Sway", 0.05, 6, { Pivot = CFrame.new(p) }, rl)`. Every part has `CastShadow = false`.

Two small pieces recur (all parts upright cylinders have Size = (height, d, d) turned `A(0, 0, rad(90))`):
- a fern, 2 parts: `Fern` Block 0.3 x 1.5 x 2.0 (`pal.leaf3`) and `Fern` Block 1.8 x 1.3 x 0.3 (`pal.leaf2`), crossed,
  both at (o, a), `lift` -0.3 (so it stands about 1.1 tall); half-width 0.9, so o <= 2.8;
- a mushroom, 2 parts: `MushroomStem` upright cylinder height 0.9, d 0.36 (`pal.bloom[1]` (236, 220, 170)), `lift` -0.2;
  `MushroomCap` upright cylinder height 0.35, d 1.1 (`pal.bloom[2]` (214, 160, 110)), its bottom 0.1 under the stem's top
  (about 0.95 tall in all); half-width 0.55, so o <= 3.15.

| Nook | Pieces (o, a in studs) | Parts |
|---|---|---|
| Stump | `Stump` upright cylinder height 1.7, d 2.6, `pal.bark`, at (1.6, 0), `lift` -0.1; on its top `StumpTop` height 0.12, d 2.2, `pal.cut`, top 0.06 above the stump's top, and `StumpRing` height 0.12, d 1.1, `pal.ring`, top 0.09 above it; a fern at (0.8, 2.6) and one at (1.2, -2.4); a mushroom at (2.6, 1.5) | 9 |
| Logs | three `NookLog` cylinders 4.6 long, d 1.2, `pal.bark`, lying along the wall on the slope: `CFrame = Util.TrackFrame(x, p.Z) * CFrame.new(0, 0.45, 0) * A(0, rad(90), 0)` at o = 1.0 and o = 2.25, and one on top of them at o = 1.625, 1.49 up the slope's normal instead of 0.45; each with a `NookLogEnd` cylinder 4.9 long, d 0.95, `pal.cut`, at the same CFrame (its ends show 0.15 past the bark: the cut faces); a fern at (0.9, 3.9); a mushroom at (2.4, -3.4) | 10 |
| Lantern | `LampPost` Block 0.5 x 5.6 x 0.5 `pal.woodDk` at (0.9, 0), bottom y0 = `Util.TrackY(p.Z + 0.25) - 0.5`; `LampArm` Block 1.9 x 0.3 x 0.3 `pal.woodDk` at o = 1.85, y0 + 5.35; hanging under its end at o = 2.5: `LampHook` 0.15 x 0.5 x 0.15 `pal.metal` at y0 + 4.95, `LampCap` 0.8 x 0.25 x 0.8 `pal.metal` at y0 + 4.6, `NookLamp` 0.6 x 0.8 x 0.6 Neon `pal.glow` at y0 + 4.075 with `glow(lamp, 5, 0.3, rl)`, `LampBase` 0.7 x 0.15 x 0.7 `pal.metal` at y0 + 3.6; a fern at (1.3, 1.8); `NookRock` Ball 1.5 `pal.rock` at (1.9, -1.5), `lift` -0.5 | 9 |
| Ferns | ferns at (1.0, -1.4) and (1.6, 1.6); mushrooms at (2.6, 0.1) and (2.9, -0.9); `NookRock` Ball 1.8 `pal.rock` at (1.5, 3.6), `lift` -0.6, with `NookMoss` Ball 1.2 `pal.moss` 0.55 above the rock's centre | 10 |

Sizes against shared 4.5's limits: at most 10 parts (limit 12); at most 5.6 tall (limit 9); at most 9 studs long in z
(limit 10); every inner face at |x| >= 95.3, every centre at |x| <= 99 (limit 109). Each nook has exactly one `Lively`
(its `Plants`), and the lantern nook one glow.

### 7.2 Wall tops (`kit.wallTop`, placed by `Plaza.wallTops`, shared 4.5)
Six spots (section 2), three per wall, each a tall and a small pine standing on the WallGrass: the skyline of the canyon,
calm and spaced (today about 22 voxel pines and stumps up there).

`kit.wallTop(at, side, rd, rl)`: `p` = the ground point (the WallGrass top under the spot). Two scale draws first, in
this order: `g = rd:NextNumber(1.05, 1.35)` (the tall pine), `q = rd:NextNumber(0.85, 1.1)` (the small one). Every part is
an upright disc made with `Plaza.disc(deco, props, r, h, x, top, z)` (world-aligned, top at `top`):

| Part | r | h | top | x, z | colour |
|---|---|---|---|---|---|
| `Trunk` | 0.65g | 3.2g | p.Y + 3.0g | p.X, p.Z | `pal.bark` |
| `Tier` | 3.6g | 2.6g | p.Y + 5.4g | p.X, p.Z | `pal.leaf3` |
| `Tier` | 2.8g | 2.5g | p.Y + 7.6g | p.X, p.Z | `pal.leaf` |
| `Tier` | 2.0g | 2.4g | p.Y + 9.7g | p.X, p.Z | `pal.leaf2` |
| `Tier` | 1.25g | 2.2g | p.Y + 11.6g | p.X, p.Z | `pal.leaf` |
| `Tip` | 0.5g | 1.8g | p.Y + 13.2g | p.X, p.Z | `pal.leaf2` |
| `Trunk` | 0.45q | 2.2q | y2 + 2.0q | p.X + side x 3.5, p.Z - 3 | `pal.bark` |
| `Tier` | 2.4q | 1.9q | y2 + 3.7q | p.X + side x 3.5, p.Z - 3 | `pal.leaf3` |
| `Tier` | 1.7q | 1.8q | y2 + 5.2q | p.X + side x 3.5, p.Z - 3 | `pal.leaf` |
| `Tier` | 1.0q | 1.7q | y2 + 6.6q | p.X + side x 3.5, p.Z - 3 | `pal.leaf2` |

`y2` is the small pine's own ground: a ray straight down at its spot from p.Y + 30, 60 long, against `rayWall` (the
WallGrass tops step up the slope column by column, about 5 studs every 24, so it must not borrow the tall pine's).
10 parts, 13.9 to 17.8 tall (13.2g; shared: 8-18; taller than the first draft's 0.9-1.2 so the skyline reads as pines
above a 70-stud wall); centres at |x| 101-108.5 (shared: 99-109.5). One Model `WallTop`, WorldPivot
`CFrame.new(p)` (so `plaza nooks and wall tops` finds it on the grass), in `World2`, and
`lively(WallTop, "Sway", 0.03, 7, { Pivot = CFrame.new(p) }, rl)`: the tall pine rocks from its own foot, the small one
with it. The lowest tier is 2.8g (2.9-3.8) over the grass, so the trunks show under the skirts, as a pine's do.

The tiered pine is world 2's one tree shape: wall tops, tree obstacles (8.3) and pine landmarks (8.5) are all stacked
discs of decreasing width in the three pine greens, darkest at the bottom, on a bark trunk.

## 8. Obstacle looks, footing and cover

`Plaza.looks(2, kit, ro, rl)` (shared 4.8) calls `kit[Kind](c, ro, rl)` for each of zone 2's 14 colliders (in `Row`, then
x order), names the returned Model `Look`, parents it to the collider and sets the collider's `Transparency` to 1.
The colliders never change (size, CFrame, flags, tags, attributes: shared 2.2 rule 5). Every look below is built in its
collider's own frame from Balls, Cylinders and Blocks that are never turned about the vertical inside that frame (an
upright cylinder is turned `A(0, 0, rad(90))` about its frame's Z only), so mapcheck's footprint measure is exact. Looks
keep the default `CastShadow` (shared 6: they ground the obstacle); nothing in a look is a gameplay part. Names avoid the
banned old names (`Rock*`, `Log*`, `Tree_*`, `Giant_*`): `Stone`, `Moss`, `Bark`, `CutEnd`, `Shelf`, `Trunk`, `Tier`,
`Tip`, `Crown`, `Stump*`.

Upright looks (Tree, Giant, Landmark) are built round `foot` (below), get `m.WorldPivot = foot`, then `plant(m)` (old
OBSTACLES helper, no draws: the downhill edge of the look's bottom ends 0.15 under the slope), and return
`m, w, d` with `w, d` = what `plant` returned. By world 1's footing rule (shared A4) `Plaza.looks` uses those for a
Tree and an upright Landmark, and `c.Size.X` square for a Rock and the Giant (so the Giant's extra returns are simply
not read). Every Giant and Landmark look also fills its collider in height and in each quarter (shared A5), checked
by `w2 look fills` (14). A crown that sways is a child Model `Crown`, made Lively after `plant`, with its pivot at
`m:GetPivot()` (the planted foot). No look draws from `ro` except the cover (8.7), so the looks are the same every build.

### 8.1 Rock (Ball collider, s = `c.Size.X` = 4-9): a mossy granite stone, 4 parts
Frame: `base = c.CFrame * CFrame.new(0, -0.3 * s, 0)` (the collider's ground point on the slope; the collider's centre
is 0.3s above it).

| Part | Shape, size | At (in `base`) | Colour |
|---|---|---|---|
| `Stone` | Ball s | (0, 0.3s, 0): exactly the collider | `pal.rock` (128, 124, 112) |
| `Stone` | Ball 0.5s | (0.24s, 0.08s, -0.18s) | `pal.rockDk` (100, 98, 90) |
| `Stone` | Ball 0.4s | (-0.28s, 0.02s, 0.2s) | `pal.rockDk` |
| `Moss` | Ball 0.7s | (0, 0.5s, 0) | `pal.moss` (96, 140, 80) |

The moss ball pokes out of the stone's top as a cap about 0.55s across. Footprint: X and Z spans are both s (the small
stones stay inside +-0.49s), ratio 1.00. Sunk like its collider (bottom 0.2s under the slope). Still.

### 8.2 Log (Cylinder collider 36 x 3.4 x 3.4 along its X, on the slope, yaw 12-32 degrees): 6 parts
Frame: `base = c.CFrame` (its X runs along the log, Y is the slope's normal).

| Part | Shape, size | At (in `base`) | Colour |
|---|---|---|---|
| `Bark` | Cylinder 36 x 3.2 x 3.2 | (0, -0.1, 0): its underside on the slope | `pal.bark` (96, 64, 40) |
| `CutEnd` x2 | Cylinder 0.3 x 3.0 x 3.0 | (+-18.0, -0.1, 0) | `pal.cut` (196, 160, 110) |
| `Moss` | Block 10 x 0.5 x 1.8 | (-6, 1.45, 0) | `pal.moss` |
| `Moss` | Block 5 x 0.45 x 1.5 | (9, 1.43, 0) | `pal.moss` |
| `Shelf` | upright Cylinder: height 0.3, d 1.3 (`A(0, 0, rad(90))` about base's Z) | (3, 0.3, 1.4) | `pal.bloom[1]` (236, 220, 170) |

Two moss patches and a shelf fungus are its three details, all within 0.4 of the bark (shared 4.8). Footprint: X span
36.3, Z span 3.65 (bark -1.6 to the shelf's edge 2.05), ratio 36.3 x 3.65 / (36 x 3.4) = 1.08. Still. No footing and
no cover at a log (shared 4.8). The `Log_Baguette` variant is gone: every log is this one.

### 8.3 Tree (an upright Cylinder collider 10s tall, 3s across, s = `c.Size.X / 10` = 0.85-1.3): a tiered pine, 6 parts
Frame: `foot = CFrame.new(c.Position - Vector3.new(0, c.Size.X / 2, 0))` (upright; the collider has no yaw).
All parts are upright cylinders (height, d) centred on the axis:

| Part | d | from .. to (over `foot`, before planting) | Colour |
|---|---|---|---|
| `Trunk` | 3s (the collider's `Size.Y`) | 0 .. 10s | `pal.bark` |
| `Crown`/`Tier` | 7.2s | 6.6s .. 9.0s | `pal.leaf3` (46, 92, 60) |
| `Crown`/`Tier` | 5.6s | 8.7s .. 11.0s | `pal.leaf` (58, 110, 72) |
| `Crown`/`Tier` | 4.0s | 10.7s .. 12.9s | `pal.leaf2` (74, 128, 84) |
| `Crown`/`Tier` | 2.4s | 12.6s .. 14.6s | `pal.leaf` |
| `Crown`/`Tip` | 0.9s | 14.4s .. 15.8s | `pal.leaf2` |

`plant` lowers it by 0.32s + 0.15 (the trunk's downhill edge), so the crown's bottom ends 6.28s - 0.15 over the ground
at the tree's centre: at least 6s for every s >= 0.54 (shared 4.8: bottom at least 6s up, 6-8s across; below that only
the trunk). The trunk's width is the collider's, so below the crown an egg hits what it sees; `plant` lowers the look
0.32s + 0.15, so the collider's top stands up to 0.57 above the trunk's top, hidden inside the crown. The tree stands 13.2 to 20 studs tall.
`lively(Crown, "Sway", 0.025, 6, { Pivot = m:GetPivot() }, rl)`.

### 8.4 Giant (Ball collider s = 14-18): a giant stump, 10 parts
Frame: `foot = CFrame.new((c.CFrame * CFrame.new(0, -0.3 * s, 0)).Position)` (upright, world-aligned). Upright cylinders
centred on the axis unless an offset is given:

| Part | Shape, size | Position (over `foot`, before planting) | Colour |
|---|---|---|---|
| `StumpBark` | upright cylinder height 0.66s, d 0.86s | 0 .. 0.66s | `pal.bark` |
| `StumpFlare` | upright cylinder height 0.14s, d 0.88s | 0 .. 0.14s | `pal.barkDk` (78, 54, 36) |
| `StumpShoulder` | upright cylinder height 0.14s, d 0.72s | 0.66s .. 0.8s (the rounded top edge) | `pal.bark` |
| `StumpTop` | upright cylinder height 0.12, d 0.62s | top 0.06 above the shoulder's top (0.8s) | `pal.cut` |
| `StumpRing` | upright cylinder height 0.12, d 0.36s | top 0.09 above it | `pal.ring` (172, 136, 88) |
| `StumpCore` | upright cylinder height 0.12, d 0.1s | top 0.12 above it | `pal.cut` |
| `Moss` | Ball 0.26s | (-0.22s, 0.8s, 0.16s) | `pal.moss` |
| `Moss` | Ball 0.2s | (0.24s, 0.79s, -0.08s) | `pal.moss` |
| `Shelf` | upright cylinder height 0.3, d 0.16s | radius 0.4s at 120 degrees, height 0.35s | `pal.bloom[1]` |
| `Shelf` | upright cylinder height 0.3, d 0.16s | radius 0.4s at 300 degrees, height 0.55s | `pal.bloom[2]` (214, 160, 110) |

(Angle a puts a shelf at x = 0.4s cos a, z = 0.4s sin a.) The three discs on top step up 0.03 each, so the cut face shows
its rings, like the hub's inlays; the shoulder steps the top edge in, so the stump follows the collider ball's curve.
`plant` lowers it by 0.214 x 0.44s + 0.15 = 0.094s + 0.15 (the flare's downhill edge), so the top ends about
0.71s - 0.15 over the ground point.
Measured in the collider's own frame (the Ball's frame is turned 12.1 degrees with the slope, so an upright piece
leans in it): X span 0.88s (the flare); Z span about 0.99s (-0.48s at the bark's top on the uphill side, +0.51s + 0.03
at the flare's sunk downhill corner); footprint ratio about 0.87 (0.75-1.25); nothing reaches past 0.51s + 0.03 (the
limit 0.5s + 0.4 is at least 0.522s for s <= 18). Shared A5: the look reaches about 0.9s of the ball's height s
(at least 0.85) and the bark (to about 0.77s of the height, all four quarters) fills every quarter past 0.45. Where the
ball rises over the stump's top it is a cap at most 0.29s across and 0.1s high (an egg rides over it); above 0.6s the
shoulder stands at most 0.07s (about 1 stud) outside the ball: visual only. Still: a stump does not sway.

### 8.5 Landmark `Deco_Pine` (the collider is a Block 0.92 x the old prop's box, about 0.92s x 1.6s x 0.92s, s = 14-20, any yaw): a big pine, 8 parts
Frame: `foot = c.CFrame * CFrame.new(0, -c.Size.Y / 2, 0)` (the collider's bottom centre, upright, with its yaw). Let
`W = math.min(c.Size.X, c.Size.Z)`, `H = c.Size.Y` (W about 12.9-18.4, H about 22.4-32). Upright cylinders on the axis:

| Part | d | from .. to (over `foot`, before planting) | Colour |
|---|---|---|---|
| `Trunk` | 0.16W | 0 .. 0.1H | `pal.bark` |
| `Crown`/`Tier` | 1.0W | 0.6 studs .. 0.28H | `pal.leaf3` |
| `Crown`/`Tier` | 0.92W | 0.26H .. 0.46H | `pal.leaf3` |
| `Crown`/`Tier` | 0.76W | 0.44H .. 0.62H | `pal.leaf` |
| `Crown`/`Tier` | 0.58W | 0.6H .. 0.76H | `pal.leaf2` |
| `Crown`/`Tier` | 0.4W | 0.74H .. 0.88H | `pal.leaf` |
| `Crown`/`Tier` | 0.24W | 0.86H .. 0.97H | `pal.leaf2` |
| `Crown`/`Tip` | 0.1W | 0.95H .. 1.03H | `pal.leaf` |

A full spruce whose lowest skirt sweeps the ground: the bottom tier starts 0.6 studs over the foot, within a stud of the
trunk's bottom, so `plant` sees the whole W x W skirt (the footing patch is (W + 2.5) square and the cover lands
outside the skirt, not inside the invisible box), and the egg meets the full-width skirt and then the 0.92W tier up to
0.34H or more (a Large egg's centre, about 6.5 up, faces the 0.92W tier: 0.04W, under a stud, inside the box's face).
`plant` lowers the look by at most 0.6 + 0.152W + 0.15 (the skirt's box corner downhill, any yaw), at most 0.12H, so
after planting the tip reaches at least 0.91H (shared A5: 0.85) and the 0.76W tier, centred on the axis and in all four
quarters, reaches at least 0.5H (A5: 0.45). Footprint W x W against `c.Size.X x c.Size.Z`: 0.9-1.0.
Ruling (gameplay 2, the box's corners): the round tiers leave the collider's four corners, 0.21W deep on the diagonal,
invisible at every height; a square Block skirt turned with the box would fill them but read as a clipped hedge, not a
pine, so the corners stay as they are (an egg rolling at a face's middle meets the skirt itself; the gap grows
only toward a corner, where it is at most 0.21W).
`lively(Crown, "Sway", 0.02, 7, { Pivot = m:GetPivot() }, rl)` (a big tree sways less).

### 8.6 Landmark `Deco_LogPile` (the collider is about 0.92s x 0.5s x 0.46s, s = 14-20, any yaw): a stacked log pile, 13 parts
Frame: `foot` as in 8.5. Let `X, Y, Z = c.Size.X, c.Size.Y, c.Size.Z` and `d = (Z + 0.6) / 3` (2.35-3.27). Six logs along
the collider's X in a 3-2-1 stack, each a pair of cylinders at one centre:

- `Bark` Cylinder (X - 0.6) x d x d, `pal.bark`, and `CutEnd` Cylinder (X - 0.3) x 0.8d x 0.8d, `pal.cut` (its ends show
  0.15 past the bark at both ends: the cut faces with a bark rim);
- centres (z, y) over `foot`: bottom row (-d, d/2), (0, d/2), (d, d/2); middle row (-d/2, 1.366d), (d/2, 1.366d);
  top (0, 2.232d).

On the top log lies one `Moss` Block (X - 6) x 0.8 x 0.5d, `pal.moss`, its centre 0.5d + 0.1 over the top log's
centre (it shows 0.5 over the log's crown and sinks 0.3 into it). 13 parts (limit 14).

The stack is 2.73d tall, 2.73d + 0.5 with the moss (0.94-0.98 of the box's height), and 3d deep (Z + 0.6, so 0.3 past
each side: within the 0.4 limit). Footprint (X - 0.3) x (Z + 0.6) against X x Z: 1.05-1.07. `plant(m)`: the pile's
bottom is about the old prop's planted bottom, so it moves by at most about 0.5; then the top still reaches at least
0.87 of the box's height and the middle row (to 1.87d, about 0.62) fills all four quarters (shared A5: 0.85 and 0.45).
Still.

### 8.7 Footing and cover
`Plaza.footing(c, 2, kit, ro)` (shared 4.8) lays one `Footing` slab, 0.3 thick, (w + 2.5) x (d + 2.5), turned with the
obstacle, 0.05 over the slope, in `pal.patch` (92, 96, 52) (a patch of needle litter), under every standing obstacle:
Rocks, Trees, the Giant and the 5 Landmarks. A Log gets none. The `w x d` is world 1's footing rule (shared A4): a
Tree's and a Landmark's from `plant` (a tree's trunk; a pine landmark's W x W skirt; a log pile's bottom row), a Rock's
and the Giant's `c.Size.X` square. Then `kit.coverCount` = 1 `Cover` piece from
`kit.cover(at, ro)`, placed by the shared rule (angle, distance, the band and egg tests).

`kit.cover(at, ro)`: `p` = the position of `at`; `turn = A(0, ro:NextNumber(0, 2 * math.pi), 0)`; then
`ro:NextNumber() < 0.6` picks a fern, else a mushroom (these two draws, in this order, every call):
- fern: `Cover` Block 0.3 x 1.3 x 1.7 `pal.leaf3` at `CFrame.new(p) * turn * CFrame.new(0, 0.4, 0)` and `Cover` Block
  1.5 x 1.1 x 0.3 `pal.leaf2` at `CFrame.new(p) * turn * CFrame.new(0, 0.3, 0)` (bottoms 0.25 under the ground point);
- mushroom: `Cover` upright cylinder height 0.8, d 0.32, `pal.bloom[1]`, centre 0.15 over `p`; `Cover` upright cylinder
  height 0.3, d 0.95, `pal.bloom[2]`, centre 0.6 over `p`.
Both parts are named exactly `Cover`, parented to `Map/Track/Obstacles`, `CastShadow = false`. At most 1.05 tall and
within 0.95 of `p` (shared: 2.2 tall, a 3.2-stud circle).

Why one piece and not two: the hub's lawn has no scatter at all; one fern or mushroom at an obstacle's foot ties it to
the forest floor without dotting the path. Pebbles: none (the old 2-4 Blender pebbles per rock go).

## 9. The canyon walls: feature, strata, ledges, wall grass, cascade, the two builds

`Plaza.walls(2, kit, rw, rl)` (shared 4.9) does all of it, in this order: the two builds, the cascade, the features.

### 9.1 What stays as it is (frozen)
- `Cliff` chunks (`Map/Wall`, colliders, `TrackWall`), their sizes, tilts and colours (the four cliff browns lerped 60%
  toward the soil (115, 75, 45)): drng, gameplay.
- `WallGrass` slabs (collide) in the floor's green (50, 135, 65), and their `WallGrassEdge` tongues (about 96 in area 2).
- `Strata` (under `Map/WallDesign`, the strip skips them): three bands on every chunk face at 12, 27 and 46 over the
  ground, 3, 1.6 and 4 thick, in `Wall.Bands` (90, 60, 40), (140, 100, 65), (70, 50, 35); about 74 in area 2. They are the
  calm horizontal lines of the walls and need nothing added.

### 9.2 What goes (the strip, shared 2.4)
The `Roots` feature (`WallRoot` strands 20-46 long every 22 studs, with two orange `WallShelf` discs each), every
`WallLedge` with its `WallLedgeTop` and `WallLedgeTuft` (about 15 floating shelves), both old `Cascade` Models (one per
wall) and all eight old `WallBuild`s (four `MineEntrance`, four `LogCabin`, with their `BuildRock`s, "MINE" boards, gold
ore, Neon `Lantern`s and `Window`s, and their smoke).

### 9.3 The feature: a short root with two shelf fungi (`kit.feature`)
Placed by `Plaza.walls` every `48 * rw:NextNumber(0.85, 1.15)` studs along each canyon wall of zone 2, 20 studs in from
each end, skipped within 14 studs of the cascade's sheet and within W/2 + 6 of a build's centre on the same wall:
about 5 spots on the left wall (one lost to the mine) and 4 on the right (one lost to the fall, one to the cabin).
`kit.feature(on, d, g, top, rw, rl)`, with `top` = `wallHeight(z)` = the ground + 70:

1. `n = rw:NextInteger(3, 5)` root segments, going down from y = top - 3.2 in steps of 5.4: each
   `on.stick({ Name = "Root", Size = Vector3.new(i == 1 and 1.6 or 1.3, 6, 1), Color = pal.bark }, d, y, 0.45)`, then
   `d += rw:NextNumber(-1.2, 1.2)` (the root wanders a little along the face). The lowest segment's bottom is at most
   27.8 under the wall top: 42 or more over the ground.
2. Two shelf fungi beside the root, for j = 1, 2: `local s, dd, dy = rw:NextNumber(2.2, 3.2), rw:NextNumber(2.5, 4.5),
   rw:NextNumber(10, 22)` (in that order), then `on.stick({ Name = "Shelf", Shape = Enum.PartType.Cylinder,
   Size = Vector3.new(0.5, s, s), Color = pal.bloom[j] }, d0 + (j == 1 and -dd or dd), top - dy, 0, A(0, 0, rad(90)))`
   with `d0` the root's first `d`: a flat disc half sunk in the rock, 48 to 60 over the ground, cream (236, 220, 170) on
   one side and tan (214, 160, 110) on the other.

5 to 7 parts (limit 10). `on.stick` puts each part under `design` with `CastShadow = false`, and makes nothing where its
ray finds no cliff. Every part is 42 or more over the ground, so the rule "below 30 over the slope, |x| >= 95.3" never
comes into play, and their centres sit on the rock at |x| >= 90 (mapcheck `wall design hugs the cliffs` wants >= 89).
Nothing moves (roots and fungi are still). Today: about 26 strands of about 12 parts on world 2's walls (about 312
parts); now about 9 roots of about 6 (about 54).

### 9.4 The cascade (one, Water)
`kit.cascade = { side = 1, z = -490, style = "Water", water = pal.water, rim = pal.rim }`; `Plaza.build[2]` overwrites
`side` and `z` with `fallSpot()` before `Plaza.walls` runs. The shared code then calls the old `cascade()` on segment 4
(right) or 6 (left) with `{ Cascade = "Water", CascadeColor = (100, 170, 210), Bands = { rim, rim, rim } }` on the
area's wall stream `rw`, and lowers the 14 `PoolRim` stones flat (shared 4.9). What that builds: a Glass sheet 8-11 wide
(`Transparency` 0.25) from the wall top to the pool, a Glass spout over the lip, 6 `FallStreak`s (240, 250, 255) sliding
down at 22 studs/s (Falls.client), a Glass pool of radius r = 7-8.5 in (72, 138, 206) about 83-88 studs out on its side,
14 flat rim stones in (128, 124, 112), 2 `PoolRipple`s, 5 foam `PoolSplash` balls (245, 252, 255), a `Flow` emitter on
the sheet, a `Mist` emitter on the pool and the `Waterfall` loop sound (Volume 0.7, heard within 140): about 30 parts,
0 Neon, 3 Glass, 2 emitters, 1 sound.

`fallSpot()` (world 2's own picker, in the block, draws nothing): the first entry of

`FALLS = { {1, -490}, {1, -480}, {1, -485}, {1, -495}, {1, -500}, {-1, -490}, {-1, -495}, {-1, -500}, {-1, -485}, {-1, -480} }`

(side, z) for which, with x0 = side x 85.5: no part tagged `Obstacle` has its XZ box (from its eight corners, at its
`BaseCF` for a slider) within 16 studs of (x0, z); no `Slider` has its `RowZ` within 19 studs of z; and no
`EggPedestal` is within 21 studs (XZ) of (x0, z). These are shared 4.9's picking numbers. The pool's centre lands
within about 3 studs of (x0, z): `cascade()` sets the sheet `depth` = max(16.8, the rock's reach + 0.5) in from the
wall line and the pool's centre r - 2 further out (map.luau 1515-1519, 1556), so a depth of 21 and r 8.5 put it at
x 82.5, 3.0 off; a rock jutting further could put it further off. So the builder re-checks the built pool right after
`Plaza.walls` (section 11, `checkPool`): no `Obstacle` part in `workspace:GetPartBoundsInRadius(pool.Position, r + 4)`
and every `EggPedestal` at least r + 9 (XZ) from its centre, the distances `plaza cascade` asserts; if either fails it
stops with `error("world 2: the cascade at (side, z) is too near a collider or an egg (design/world2.md 9.4)")`, at
build time, before any shot. World 2 has no sliders, so the `RowZ` test never fires here. If no FALLS entry is clear
`fallSpot` stops with `error("world 2: no clear spot for the cascade on FALLS (design/world2.md 9.4)")`: never a silent
fall in a bad place. Last resort (shared A6): the builder records the six egg positions of `Map/Eggs/World2` before the
area is built; if every entry fails (or the built pool fails `checkPool`), it picks a new (side, z) from those
positions by 4.9's numbers, keeping z in -480 .. -500 if it can (section 2's windows), adds it to the front of
`FALLS`, and says so in the ledger.

Why this list. Only z -480 .. -500 keeps every 100-stud window at 7 pieces or fewer (section 2: a fall at -470 or
nearer the gate gives 8 below it, one at -510 or beyond 8 round the cabin). The right entries are at least 30.5 from the
cabin's nearest spot (-530.5; `avoid` needs 24), and the mine stands on the other wall. The zone's colliders near
x 85 on the right are lane 5's at z -501 and -387 (section 2); a Rock, Tree or Log at -501 usually blocks -485 .. -500
and may block -490, but -480 is clear of a Rock or a Tree there (a Log turned 12-32 degrees, whose box reaches
z -490 and x 91, blocks it too). The left entries are the fallback (at least 30.5 from the mine's most uphill spot,
-449.5; needs 22): lane 1's giant at -463 (box to about z -472) usually blocks -480 but leaves -490 .. -500 clear, and lane 1's
next collider is the log pile at -539; so with a Log at -501 the pick is the left wall's -490 unless an egg is near.
The colliders and eggs are frozen, so the pick is the same every build; the builder writes the pick in the task
report, and the `wall` and `foot` shots show it.

### 9.5 The ground build: `MineEntrance` (left wall, z -437.5)
`{ side = -1, z = -437.5, style = "MineEntrance", W = 16, H = 11, up = 0, out = 3.0, draw = drawMine }`. A timber-framed
adit into the rock, a lamp under its lintel, a little ore cart on short rails, and props stacked beside it. Builder units
are studs (no `S`); x runs along the wall, y up from the ground at the build's centre, z out of the rock toward the
path; `f(x)` is `b.floor(x)`, the ground's height at x (on the left wall +x is downhill, so f(x) = -0.214x).
`Plaza.wallBuild` makes the `BuildRock` slab 18 x 15 x 8 at (0, 4.5, -4) in the rock's colour, then `drawMine(b)`:

| Piece | Made with | Size | At (x, y, z) | Colour |
|---|---|---|---|---|
| `MineShaft` | `b.put` | 6 x (8 - lo) x 1.2, lo = min(f(-3), f(3)) - 0.25 | (0, (8 + lo) / 2, 0.6) | `pal.shaft` (38, 32, 28) |
| `MinePost` x2 | `b.put` | 1.2 x (8.8 - f(x) + 0.3) x 1.2 | (+-3.6, (8.8 + f(x) - 0.3) / 2, 1.3) | `pal.woodDk` |
| `MineBeam` | `b.put` | 9.6 x 1.2 x 1.6 | (0, 9.4, 1.4) | `pal.wood` |
| `MineBrace` x2 | `b.span`, 0.6 x 0.6 | from (+-3.6, 6.4, 1.3) to (+-1.6, 8.8, 1.3) | | `pal.woodDk` |
| `LampHook` | `b.put` | 0.2 x 0.6 x 0.2 | (2.0, 8.5, 1.9) | `pal.metal` |
| `LampCap` | `b.put` | 0.8 x 0.25 x 0.8 | (2.0, 8.075, 1.9) | `pal.metal` |
| `MineLamp` | `b.put`, Neon | 0.6 x 0.8 x 0.6 | (2.0, 7.55, 1.9) | `pal.glow` |
| `LampBase` | `b.put` | 0.7 x 0.15 x 0.7 | (2.0, 7.075, 1.9) | `pal.metal` |
| `Rail` x2 | `b.put` | 0.3 x 0.3 x 3.0 | (+-0.7, f(+-0.7) + 0.15, 1.5) | `pal.metal` |
| `Sleeper` x2 | `b.span`, 0.5 x 0.2 | from (-1.3, f(-1.3) + 0.02, z) to (1.3, f(1.3) + 0.02, z), z = 0.8 and 2.3 | | `pal.woodDk` |
| `Cart` | `b.put` | 2.0 x 1.4 x 2.4 | (0, f(0) + 1.1, 1.6) | `pal.iron` (84, 80, 76) |
| `CartRim` | `b.put` | 2.3 x 0.3 x 2.7 | (0, f(0) + 1.95, 1.6) | `pal.metal` |
| `Ore` | `b.put`, Ball | 0.9 | (-0.4, f(0) + 2.15, 1.4) | `pal.rock` |
| `Ore` | `b.put`, Ball | 0.8 | (0.45, f(0) + 2.1, 1.85) | `pal.rockDk` |
| `Wheel` x2 | `b.put`, Cylinder (axis along x) | 0.25 x 0.8 x 0.8 | (+-1.05, f(+-1.05) + 0.4, 2.3) | `pal.metal` |
| `PropLog` x3 | `b.put`, Cylinder, `Turn = A(0, rad(90), 0)` (axis out of the rock) | 2.4 x 0.9 x 0.9 | (5.4, f(5.4) + 0.4, 1.3), (6.4, f(6.4) + 0.4, 1.3), (5.9, f(5.9) + 1.15, 1.3) | `pal.wood` |

Then `glow(MineLamp, 5, 0.3, kit.rl)` and one `PointLight` in the `MineLamp`: `Range` 10, `Brightness` 0.8, `Color`
`pal.glow` (the area's only light; shared allows 2 of Range <= 16, Brightness <= 1). 24 parts with the slab (shared:
20-40). Its outermost face is the rails' end, 3.0 out of the rock, so `out = 3.0`: `Plaza.wallBuild` sets the build's
face plane no nearer the path than |x| = 95.6 + 3.0 = 98.6, and every piece stays at |x| >= 95.3 (out of the roll zone,
as a ground build must be). Where the rock juts nearer than 98.6 the slab and the shaft's back sink into it; the shaft is
1.2 deep and the frame and cart stand 1.3-3.0 out, so the mouth still reads. Gone from today's mine: the "MINE" board,
the gold ore, the old `Lantern`.

### 9.6 The face build: `LogCabin` (right wall, z -542.5, 41 up)
`{ side = 1, z = -542.5, style = "LogCabin", W = 20, H = 10, up = 41, out = 6.0, draw = drawCabin }`. A small log cabin
on a plank deck up the cliff face: stacked log walls, a door, one warm window, a mossy roof, a stone chimney with a thin
plume of smoke, a crate hanging from a hoist and a potted fern. `up = 41` (not shared 4.1's sample 30) so that the whole
build, its slab included, is above the roll zone wherever the rock juts: the slab's lowest corner (y -7, at the uphill
end where the ground is 2.36 higher) is 31.6 over the ground, 30.9 square to the slope; the struts' feet 34.2; the crate
40.5. `Plaza.wallBuild` makes the `BuildRock` slab 22 x 18 x 8 at (0, 2, -4), then `drawCabin(b)` (on the right wall +x
is uphill):

| Piece | Made with | Size | At (x, y, z) | Colour |
|---|---|---|---|---|
| `Deck` | `b.put` | 16 x 0.8 x 6 | (0, -0.4, 3.0) | `pal.wood` |
| `Strut` x2 | `b.span`, 0.8 x 0.8 | from (+-5.5, -5.6, 0.2) to (+-5.5, -0.8, 5.0) | | `pal.woodDk` |
| `DeckRail` | `b.put` | 16 x 0.35 x 0.35 | (0, 2.3, 5.8) | `pal.woodDk` |
| `RailPost` x4 | `b.put` | 0.4 x 2.3 x 0.4 | (x, 1.15, 5.8), x = -7.8, -2.6, 2.6, 7.8 | `pal.woodDk` |
| `CabinLog` x3 (front) | `b.put`, Cylinder (axis along x) | 11 x 1.7 x 1.7 | (0, 0.85 + 1.6i, 3.4), i = 0, 1, 2 | `pal.wood` |
| `CabinLog` x6 (ends) | `b.put`, Cylinder, `Turn = A(0, rad(90), 0)` | 3.6 x 1.6 x 1.6 | (+-5.3, 1.0 + 1.6i, 1.6), i = 0, 1, 2 | `pal.wood` |
| `CabinDoor` | `b.put` | 1.8 x 3.2 x 0.3 | (-2.4, 1.6, 4.3) | `pal.woodDk` |
| `WindowFrame` | `b.put` | 2.3 x 1.8 x 0.2 | (2.2, 2.8, 4.25) | `pal.woodDk` |
| `CabinWindow` | `b.put`, Neon | 1.8 x 1.3 x 0.25 | (2.2, 2.8, 4.32) | `pal.glow` |
| `Roof` | `b.span`, 13 x 0.8 | from (0, 7.0, -0.4) to (0, 5.0, 5.2) | | `pal.woodDk` |
| `RoofMoss` | `b.span`, 12.2 x 0.4 | from (0, 7.57, -0.2) to (0, 5.74, 4.9) | | `pal.moss` |
| `Chimney` | `b.put` | 1.4 x 3.6 x 1.4 | (3.6, 7.0, 1.2) | `pal.stone` |
| `ChimneyTop` | `b.put` | 1.7 x 0.45 x 1.7 | (3.6, 9.0, 1.2) | `pal.stoneDk` |
| `HoistArm` | `b.span`, 0.5 x 0.5 | from (-9.2, 3.8, 0) to (-9.2, 3.8, 5.0) | | `pal.woodDk` |
| `HoistRope` | `b.put` | 0.2 x 4.6 x 0.2 | (-9.2, 1.4, 4.8) | `pal.rope` |
| `Crate` | `b.put` | 1.6 x 1.6 x 1.6 | (-9.2, -1.7, 4.8) | `pal.wood` |
| `Pot` | `b.put`, Cylinder, `Turn = A(0, 0, rad(90))` (upright) | 0.8 x 0.9 x 0.9 | (6.8, 0.4, 4.6) | `pal.clay` (170, 112, 84) |
| `PotFern` | `b.put`, Ball | 1.3 | (6.8, 1.35, 4.6) | `pal.leaf` |

Then `glow(CabinWindow, 5, 0.3, kit.rl)`, and the chimney's smoke: an `Attachment` named `Smoke` in `ChimneyTop` at
`WorldCFrame = CFrame.new(ChimneyTop.Position + Vector3.new(0, 0.25, 0))` holding a `ParticleEmitter` named `Smoke`:
`Texture` "rbxasset://textures/particles/smoke_main.dds", `Color` (200, 198, 195), `Rate` 1.2, `Lifetime` 3-5, `Speed`
1.5-2.5, `SpreadAngle` (12, 12), `EmissionDirection` Top, `Size` 1 to 3, `Transparency` 0.4 to 1, `LightInfluence` 1.
(mapcheck counts an Attachment named `Smoke` with an emitter as a lively puff; the old `smoke(p)` helper parented its
emitter straight to the part and is not used.) 30 parts with the slab. Its outermost faces are the deck's and the rail
posts' fronts at 6.0, so `out = 6.0`; shared's reach line for a face build (`hw - 12` = 83) keeps every piece at
|x| >= 83, all of it 31 or more over the slope. Changed from today's cabin: drawn at full size instead of 1.5x (a
little smaller), the bright `Window` (255, 220, 140) becomes the warm `CabinWindow`, the roof moss takes the palette's
moss instead of the theme's bright `Ledge` green (70, 140, 70), and the smoke is one thin plume.

## 10. Particles, sky clouds, fallers, motion, glow and sounds

### 10.1 Particles, sky clouds, fallers (`Plaza.sky(sf, 2, kit, rd)`, shared 4.6-4.7)
- `Particles`: one invisible box 184 x 1 x 266.4 at `Util.TrackFrame(0, -490) * CFrame.new(0, 6, 0)` with the frozen
  `PARTICLES.Fireflies` settings (map.luau 135) at `Rate = kit.rate` = 5 (today 10). Those settings are yellow-green
  (230, 255, 120) to (255, 220, 90), `LightEmission` 1, drifting 0.3-1 studs/s over the floor: they read as fireflies,
  insects, which the spec bans everywhere (and shared 7.3's BAN list names). So right after `Plaza.sky` the block
  restyles the kept emitter (shared A3: properties only, no draws, no parts): `Color` (240, 232, 205) to
  (222, 212, 182), `LightEmission` 0.2, `Size` 0.22, `Speed` 0.15-0.5, `Acceleration` (0, -0.04, 0); `Rate` stays
  `kit.rate` = 5, and `Lifetime`, `Texture` and the box stay. Pale dust motes drifting slowly down through the light
  between the pines. Detail.client still cuts the rate to 0.35x on low detail. Nothing figurative is built.
- Two `SkyCloud`s (today 3): at z = -420 +- 15 and -560 +- 15, x in -70..70, 100-125 over the floor; 4-6 white puffs
  each; Drift 15-30 studs over 120 s, `Reach` 1500.
- 24 falling needles (today 50 leaves): `Faller` 0.9 x 0.12 x 0.7 in world 2's `pal.fall` (section 3): (150, 112, 72),
  (176, 144, 100), (128, 96, 64) (saturations 0.52, 0.43, 0.50; the theme's own leaves reach 0.83), over x -90..90,
  z -625..-355, falling 16-28 studs every 8-13 s. The only Plaza parts that drift through the roll zone (no collision, shared 4.7).

### 10.2 Everything that moves in area 2 (Life.client; every Period gets lively's +-15%, every Phase from `rl`)
| What | Motion | Amp | Period | Pivot | Count |
|---|---|---|---|---|---|
| `SignHang` (the LEVEL board) | Swing | rad(1) | 6 | the beam's underside, z -350.5 | 1 |
| `GateBanner` | Swing | 0.12 | 4.5 | the bar's top, z -348.15 | 2 |
| a nook's `Plants` | Sway | 0.05 | 6 | the nook's ground point | 6 (5 if a spot drops) |
| `WallTop` (two pines) | Sway | 0.03 | 7 | its ground point | 6 |
| a tree's `Crown` | Sway | 0.025 | 6 | the planted foot | one per Tree collider (0-8) |
| a pine landmark's `Crown` | Sway | 0.02 | 7 | the planted foot | 3 |
| `SkyCloud` | Drift | 15-30 | 120 | - | 2 |
| `Faller` | Fall | 17-29 | 8-13 | - | 24 |
| the cabin chimney's `Smoke` | (a particle puff) | - | - | - | 1 |

Tagged `Lively` in area 2's roots: 44-52 (limit 60). mapcheck's `lively area` for area 2: sway 15-23 plus 1 smoke puff
(needs 8), the 6 eggs' `Hover` (unchanged), exactly 1 swing (`SignHang`; the banners are skipped by name). Nothing bobs,
spins or turns: rocks, logs, stumps, the log piles, the lanterns and the builds are still. No look is a slider, so no
`Lively` part rides a collider.

### 10.3 Glows and light
| Part | Where | `glow(p, period, depth, rl)` | Count |
|---|---|---|---|
| `GateLantern` | gate pillars, z -350 exactly (area 2) | 5, 0.3 | 2 |
| `LampGlass` | odds board | 5, 0.3 | 1 |
| `NookLamp` | the two lantern nooks | 5, 0.3 | 2 |
| `MineLamp` | under the mine's lintel | 5, 0.3 (`kit.rl`) | 1 |
| `CabinWindow` | the cabin's front wall | 5, 0.3 (`kit.rl`) | 1 |

7 glows (`plaza glows` wants 2-12). These 7 are area 2's only Neon parts outside the cascade (which has none in the Water
style); the largest side is the window's 1.8 (`plaza small lights`: at most 2.5). One `PointLight`, in the `MineLamp`
(Range 10, Brightness 0.8, colour (255, 226, 170)), so the mine's mouth is warm; today 14 lanterns cast 14 lights of
range 18. ParticleEmitters in area 2: the `Particles` box, the cascade's `Flow` and `Mist`, the chimney's `Smoke` = 4
(the limit).

### 10.4 Sounds
Kept: the one cascade's `Waterfall` loop ("Waterfall Steady Stream 1", made inside `cascade()` on the pool: Volume
attribute 0.7, heard within 140, tagged `WorldSound`, built at Volume 0), and the area's music "Mischievous Elves" and
forest ambience (`Config.Themes[2].Music` and `.Ambience`, frozen, played by Music.client as today). Removed: the second
`Waterfall` (today's left-wall fall) and the campfire's `Fire` loop. No other sound is made (`plaza phone limits`: no
Sound outside a `Cascade`). mapcheck's world-sounds rule (shared 7.2) then needs `Fire` only from world 4's lair-gate
braziers while world 4 is legacy, and `Waterfall` from world 1 or this fall.

## 11. The builder: Plaza.build[2] in full

The world 2 block, exactly. It goes in PLAZA AREAS after the world 0 block (shared 3.4: shared, 1, 0, 2, 3, 4, 5). It
declares 25 locals of its own (limit 40); helpers inside functions have their own scope. Names it uses from above:
`deco`, `lively`, `glow`, `plant`, `Util`, `C`, `A`, `rad`, `CS`, `stadium`, `obstacles`, `rayWall`, `design` (WALL
DESIGN's folder, map.luau 1318), `Plaza`. The
streams: `rd` draws in `kit.wallTop` (2 per wall top) and in the shared helpers; `ro` only in `kit.cover`; `rw` in
`kit.feature` and the shared wall code; `rl` in every `lively`/`glow`. The order of `Plaza.build[2]`'s calls is fixed,
so every draw comes in the same order every build.

```lua
do -- world 2, Pine Forest (design/world2.md): pines and timber, calm
	local pal = Plaza.palette[2]
	pal.barkDk = C(78, 54, 36)   -- the giant stump's root flare
	pal.ring = C(172, 136, 88)   -- growth ring on cut wood
	pal.shaft = C(38, 32, 28)    -- the dark of the mine's mouth
	pal.iron = C(84, 80, 76)     -- the ore cart
	pal.clay = C(170, 112, 84)   -- the flower pot on the cabin deck
	local UP, ALONG = A(0, 0, rad(90)), A(0, rad(90), 0) -- a cylinder stood upright; a cylinder's axis turned to Z
	local kit -- (filled at the end of the block; the builds' draw functions read kit.rl)
	local function posOf(at) return typeof(at) == "CFrame" and at.Position or at end
	-- an upright part at (x, z) on the slope, its bottom `lift` over the ground at its downhill edge less 0.1 (shared
	-- 4.0); an upright cylinder is given as Size = (height, d, d)
	local function stand(props, x, z, lift)
		local cyl = props.Shape == Enum.PartType.Cylinder
		local h = cyl and props.Size.X or props.Size.Y
		local bottom = Util.TrackY(z + props.Size.Z / 2) - 0.1 + (lift or 0)
		props.CFrame = CFrame.new(x, bottom + h / 2, z) * (cyl and UP or CFrame.identity)
		props.CastShadow = false
		return deco(props)
	end
	local function fern(parent, x, z) -- two crossed fronds, about 1.1 tall
		stand({ Name = "Fern", Size = Vector3.new(0.3, 1.5, 2), Color = pal.leaf3, Parent = parent }, x, z, -0.3)
		stand({ Name = "Fern", Size = Vector3.new(1.8, 1.3, 0.3), Color = pal.leaf2, Parent = parent }, x, z, -0.3)
	end
	local function mushroom(parent, x, z) -- a cream stem under a tan cap, about 0.95 tall
		local stem = stand({ Name = "MushroomStem", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.9, 0.36, 0.36), Color = pal.bloom[1],
			Parent = parent }, x, z, -0.2)
		deco({ Name = "MushroomCap", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.35, 1.1, 1.1),
			CFrame = CFrame.new(x, stem.Position.Y + 0.45 - 0.1 + 0.175, z) * UP, Color = pal.bloom[2], CastShadow = false, Parent = parent })
	end

	-- the path-edge nooks (7.1), in a fixed order; a skipped or dropped spot takes nothing
	local NOOKS, nookN = { "Stump", "Lantern", "Logs", "Lantern", "Ferns", "Stump" }, 0 -- six built spots (nookSkip 2, 5)
	local function nook(at, side, rd, rl)
		nookN += 1
		local kind, p = NOOKS[(nookN - 1) % #NOOKS + 1], posOf(at)
		local m = Instance.new("Model"); m.Name = "Nook"; m.WorldPivot = CFrame.new(p)
		local plants = Instance.new("Model"); plants.Name = "Plants"; plants.Parent = m
		local function X(o) return side * (99 - o) end -- o studs out from the x = +-99 line, toward the path
		local CYL = Enum.PartType.Cylinder
		if kind == "Stump" then
			local st = stand({ Name = "Stump", Shape = CYL, Size = Vector3.new(1.7, 2.6, 2.6), Color = pal.bark, Parent = m }, X(1.6), p.Z, -0.1)
			local t = st.Position.Y + 0.85
			deco({ Name = "StumpTop", Shape = CYL, Size = Vector3.new(0.12, 2.2, 2.2), CFrame = CFrame.new(X(1.6), t, p.Z) * UP, Color = pal.cut,
				CastShadow = false, Parent = m })
			deco({ Name = "StumpRing", Shape = CYL, Size = Vector3.new(0.12, 1.1, 1.1), CFrame = CFrame.new(X(1.6), t + 0.03, p.Z) * UP, Color = pal.ring,
				CastShadow = false, Parent = m })
			fern(plants, X(0.8), p.Z + 2.6); fern(plants, X(1.2), p.Z - 2.4); mushroom(plants, X(2.6), p.Z + 1.5)
		elseif kind == "Logs" then
			for _, l in ipairs({ { 1, 0.45 }, { 2.25, 0.45 }, { 1.625, 1.49 } }) do
				local cf = Util.TrackFrame(X(l[1]), p.Z) * CFrame.new(0, l[2], 0) * ALONG -- lying along the wall, on the slope
				deco({ Name = "NookLog", Shape = CYL, Size = Vector3.new(4.6, 1.2, 1.2), CFrame = cf, Color = pal.bark, CastShadow = false, Parent = m })
				deco({ Name = "NookLogEnd", Shape = CYL, Size = Vector3.new(4.9, 0.95, 0.95), CFrame = cf, Color = pal.cut, CastShadow = false, Parent = m })
			end
			fern(plants, X(0.9), p.Z + 3.9); mushroom(plants, X(2.4), p.Z - 3.4)
		elseif kind == "Lantern" then
			local y0, xl = Util.TrackY(p.Z + 0.25) - 0.5, X(2.5)
			local function bit(name, size, x, y, colour, neon)
				return deco({ Name = name, Size = size, CFrame = CFrame.new(x, y0 + y, p.Z), Color = colour,
					Material = neon and Enum.Material.Neon or nil, CastShadow = false, Parent = m })
			end
			bit("LampPost", Vector3.new(0.5, 5.6, 0.5), X(0.9), 2.8, pal.woodDk)
			bit("LampArm", Vector3.new(1.9, 0.3, 0.3), X(1.85), 5.35, pal.woodDk)
			bit("LampHook", Vector3.new(0.15, 0.5, 0.15), xl, 4.95, pal.metal)
			bit("LampCap", Vector3.new(0.8, 0.25, 0.8), xl, 4.6, pal.metal)
			local lamp = bit("NookLamp", Vector3.new(0.6, 0.8, 0.6), xl, 4.075, pal.glow, true)
			bit("LampBase", Vector3.new(0.7, 0.15, 0.7), xl, 3.6, pal.metal)
			glow(lamp, 5, 0.3, rl)
			fern(plants, X(1.3), p.Z + 1.8)
			stand({ Name = "NookRock", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.5, Color = pal.rock, Parent = m }, X(1.9), p.Z - 1.5, -0.5)
		else -- Ferns
			fern(plants, X(1), p.Z - 1.4); fern(plants, X(1.6), p.Z + 1.6)
			mushroom(plants, X(2.6), p.Z + 0.1); mushroom(plants, X(2.9), p.Z - 0.9)
			local rock = stand({ Name = "NookRock", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.8, Color = pal.rock, Parent = m }, X(1.5), p.Z + 3.6, -0.6)
			deco({ Name = "NookMoss", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.2, CFrame = rock.CFrame * CFrame.new(0, 0.55, 0), Color = pal.moss,
				CastShadow = false, Parent = m })
		end
		m.Parent = stadium:FindFirstChild("World2")
		lively(plants, "Sway", 0.05, 6, { Pivot = CFrame.new(p) }, rl)
		return m
	end

	-- a wall top (7.2): a tall and a small tiered pine on the WallGrass
	local function wallTop(at, side, rd, rl)
		local p = posOf(at)
		local g, q = rd:NextNumber(1.05, 1.35), rd:NextNumber(0.85, 1.1)
		local m = Instance.new("Model"); m.Name = "WallTop"; m.WorldPivot = CFrame.new(p)
		local x2, z2 = p.X + side * 3.5, p.Z - 3 -- the small pine stands on its own grass (the tops step up the slope)
		local hit = workspace:Raycast(Vector3.new(x2, p.Y + 30, z2), Vector3.new(0, -60, 0), rayWall)
		local y2 = hit and hit.Position.Y or p.Y
		for _, t in ipairs({ -- name, r, h, top over the ground, x, z, ground, colour
			{ "Trunk", 0.65 * g, 3.2 * g, 3 * g, p.X, p.Z, p.Y, pal.bark }, { "Tier", 3.6 * g, 2.6 * g, 5.4 * g, p.X, p.Z, p.Y, pal.leaf3 },
			{ "Tier", 2.8 * g, 2.5 * g, 7.6 * g, p.X, p.Z, p.Y, pal.leaf }, { "Tier", 2 * g, 2.4 * g, 9.7 * g, p.X, p.Z, p.Y, pal.leaf2 },
			{ "Tier", 1.25 * g, 2.2 * g, 11.6 * g, p.X, p.Z, p.Y, pal.leaf }, { "Tip", 0.5 * g, 1.8 * g, 13.2 * g, p.X, p.Z, p.Y, pal.leaf2 },
			{ "Trunk", 0.45 * q, 2.2 * q, 2 * q, x2, z2, y2, pal.bark }, { "Tier", 2.4 * q, 1.9 * q, 3.7 * q, x2, z2, y2, pal.leaf3 },
			{ "Tier", 1.7 * q, 1.8 * q, 5.2 * q, x2, z2, y2, pal.leaf }, { "Tier", 1 * q, 1.7 * q, 6.6 * q, x2, z2, y2, pal.leaf2 },
		}) do
			Plaza.disc(deco, { Name = t[1], Color = t[8], CastShadow = false, Parent = m }, t[2], t[3], t[5], t[7] + t[4], t[6])
		end
		m.Parent = stadium:FindFirstChild("World2")
		lively(m, "Sway", 0.03, 7, { Pivot = CFrame.new(p) }, rl)
		return m
	end

	-- the wall feature (9.3): a short root down the rock from under the grass, two shelf fungi beside it
	local function feature(on, d, g, top, rw, rl)
		local d0, y = d, top - 3.2
		for i = 1, rw:NextInteger(3, 5) do
			on.stick({ Name = "Root", Size = Vector3.new(i == 1 and 1.6 or 1.3, 6, 1), Color = pal.bark }, d, y, 0.45)
			d += rw:NextNumber(-1.2, 1.2); y -= 5.4
		end
		for j = 1, 2 do
			local s, dd, dy = rw:NextNumber(2.2, 3.2), rw:NextNumber(2.5, 4.5), rw:NextNumber(10, 22)
			on.stick({ Name = "Shelf", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, s, s), Color = pal.bloom[j] },
				d0 + (j == 1 and -dd or dd), top - dy, 0, UP)
		end
	end

	-- the obstacle looks (8): built in each collider's frame, never turned about its vertical
	local function crown(m, foot, tiers) -- upright discs { d, from, to, colour } over `foot`, the last one the tip
		local c = Instance.new("Model"); c.Name = "Crown"; c.Parent = m
		for i, t in ipairs(tiers) do
			deco({ Name = i == #tiers and "Tip" or "Tier", Shape = Enum.PartType.Cylinder, Size = Vector3.new(t[3] - t[2], t[1], t[1]),
				CFrame = foot * CFrame.new(0, (t[2] + t[3]) / 2, 0) * UP, Color = t[4], Parent = c })
		end
		return c
	end
	local function Rock(c, ro, rl) -- 8.1: a mossy granite stone, the collider's own ball
		local s, m = c.Size.X, Instance.new("Model")
		local base = c.CFrame * CFrame.new(0, -0.3 * s, 0)
		for _, b in ipairs({ { "Stone", 1, 0, 0.3, 0, pal.rock }, { "Stone", 0.5, 0.24, 0.08, -0.18, pal.rockDk },
			{ "Stone", 0.4, -0.28, 0.02, 0.2, pal.rockDk }, { "Moss", 0.7, 0, 0.5, 0, pal.moss } }) do
			deco({ Name = b[1], Shape = Enum.PartType.Ball, Size = Vector3.one * b[2] * s, CFrame = base * CFrame.new(b[3] * s, b[4] * s, b[5] * s),
				Color = b[6], Parent = m })
		end
		return m
	end
	local function Log(c, ro, rl) -- 8.2: bark, cut ends, two moss patches, a shelf fungus
		local m, CYL = Instance.new("Model"), Enum.PartType.Cylinder
		for _, b in ipairs({ { "Bark", CYL, Vector3.new(36, 3.2, 3.2), Vector3.new(0, -0.1, 0), pal.bark },
			{ "CutEnd", CYL, Vector3.new(0.3, 3, 3), Vector3.new(-18, -0.1, 0), pal.cut }, { "CutEnd", CYL, Vector3.new(0.3, 3, 3), Vector3.new(18, -0.1, 0), pal.cut },
			{ "Moss", Enum.PartType.Block, Vector3.new(10, 0.5, 1.8), Vector3.new(-6, 1.45, 0), pal.moss },
			{ "Moss", Enum.PartType.Block, Vector3.new(5, 0.45, 1.5), Vector3.new(9, 1.43, 0), pal.moss },
			{ "Shelf", CYL, Vector3.new(0.3, 1.3, 1.3), Vector3.new(3, 0.3, 1.4), pal.bloom[1], UP } }) do
			deco({ Name = b[1], Shape = b[2], Size = b[3], CFrame = c.CFrame * CFrame.new(b[4]) * (b[6] or CFrame.identity), Color = b[5], Parent = m })
		end
		return m
	end
	local function Tree(c, ro, rl) -- 8.3: the collider's trunk under a tiered crown from 6.6s up
		local s = c.Size.X / 10
		local foot = CFrame.new(c.Position - Vector3.new(0, c.Size.X / 2, 0))
		local m = Instance.new("Model"); m.WorldPivot = foot
		deco({ Name = "Trunk", Shape = Enum.PartType.Cylinder, Size = c.Size, CFrame = foot * CFrame.new(0, 5 * s, 0) * UP, Color = pal.bark, Parent = m })
		local top = crown(m, foot, { { 7.2 * s, 6.6 * s, 9 * s, pal.leaf3 }, { 5.6 * s, 8.7 * s, 11 * s, pal.leaf },
			{ 4 * s, 10.7 * s, 12.9 * s, pal.leaf2 }, { 2.4 * s, 12.6 * s, 14.6 * s, pal.leaf }, { 0.9 * s, 14.4 * s, 15.8 * s, pal.leaf2 } })
		local w, d = plant(m)
		lively(top, "Sway", 0.025, 6, { Pivot = m:GetPivot() }, rl)
		return m, w, d
	end
	local function Giant(c, ro, rl) -- 8.4: a giant stump with its rings on top
		local s = c.Size.X
		local foot = CFrame.new((c.CFrame * CFrame.new(0, -0.3 * s, 0)).Position)
		local m = Instance.new("Model"); m.WorldPivot = foot
		local function disc(name, d, from, to, colour, x, z) -- an upright cylinder from `from` to `to` over the foot
			deco({ Name = name, Shape = Enum.PartType.Cylinder, Size = Vector3.new(to - from, d, d), CFrame = foot * CFrame.new(x or 0, (from + to) / 2, z or 0) * UP,
				Color = colour, Parent = m })
		end
		local t = 0.8 * s -- the shoulder's top
		disc("StumpBark", 0.86 * s, 0, 0.66 * s, pal.bark)
		disc("StumpFlare", 0.88 * s, 0, 0.14 * s, pal.barkDk)
		disc("StumpShoulder", 0.72 * s, 0.66 * s, t, pal.bark)
		disc("StumpTop", 0.62 * s, t - 0.06, t + 0.06, pal.cut)
		disc("StumpRing", 0.36 * s, t - 0.03, t + 0.09, pal.ring)
		disc("StumpCore", 0.1 * s, t, t + 0.12, pal.cut)
		for i, a in ipairs({ 120, 300 }) do
			local y = (i == 1 and 0.35 or 0.55) * s
			disc("Shelf", 0.16 * s, y - 0.15, y + 0.15, pal.bloom[i], 0.4 * s * math.cos(rad(a)), 0.4 * s * math.sin(rad(a)))
		end
		for _, b in ipairs({ { 0.26, -0.22, 0.8, 0.16 }, { 0.2, 0.24, 0.79, -0.08 } }) do
			deco({ Name = "Moss", Shape = Enum.PartType.Ball, Size = Vector3.one * b[1] * s, CFrame = foot * CFrame.new(b[2] * s, b[3] * s, b[4] * s),
				Color = pal.moss, Parent = m })
		end
		local w, d = plant(m)
		return m, w, d
	end
	local function Landmark(c, ro, rl) -- 8.5 a big pine, 8.6 a stacked log pile, filling the old prop's box
		local foot = c.CFrame * CFrame.new(0, -c.Size.Y / 2, 0)
		local m = Instance.new("Model"); m.WorldPivot = foot
		if c:GetAttribute("Look") == "Deco_LogPile" then
			local d = (c.Size.Z + 0.6) / 3
			for _, at in ipairs({ { -d, 0.5 }, { 0, 0.5 }, { d, 0.5 }, { -d / 2, 1.366 }, { d / 2, 1.366 }, { 0, 2.232 } }) do
				local cf = foot * CFrame.new(0, at[2] * d, at[1])
				deco({ Name = "Bark", Shape = Enum.PartType.Cylinder, Size = Vector3.new(c.Size.X - 0.6, d, d), CFrame = cf, Color = pal.bark, Parent = m })
				deco({ Name = "CutEnd", Shape = Enum.PartType.Cylinder, Size = Vector3.new(c.Size.X - 0.3, 0.8 * d, 0.8 * d), CFrame = cf, Color = pal.cut, Parent = m })
			end
			deco({ Name = "Moss", Size = Vector3.new(c.Size.X - 6, 0.8, 0.5 * d), CFrame = foot * CFrame.new(0, 2.732 * d + 0.1, 0), Color = pal.moss, Parent = m })
			local w, d2 = plant(m)
			return m, w, d2
		end
		local W, H = math.min(c.Size.X, c.Size.Z), c.Size.Y -- (Deco_Pine)
		deco({ Name = "Trunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.1 * H, 0.16 * W, 0.16 * W), CFrame = foot * CFrame.new(0, 0.05 * H, 0) * UP,
			Color = pal.bark, Parent = m })
		local top = crown(m, foot, { { W, 0.6, 0.28 * H, pal.leaf3 }, { 0.92 * W, 0.26 * H, 0.46 * H, pal.leaf3 }, { 0.76 * W, 0.44 * H, 0.62 * H, pal.leaf },
			{ 0.58 * W, 0.6 * H, 0.76 * H, pal.leaf2 }, { 0.4 * W, 0.74 * H, 0.88 * H, pal.leaf }, { 0.24 * W, 0.86 * H, 0.97 * H, pal.leaf2 },
			{ 0.1 * W, 0.95 * H, 1.03 * H, pal.leaf } }) -- (the skirt sweeps the ground, so plant sees W x W: 8.5)
		local w, d = plant(m)
		lively(top, "Sway", 0.02, 7, { Pivot = m:GetPivot() }, rl)
		return m, w, d
	end
	local function cover(at, ro) -- 8.7: one fern (60%) or one small mushroom at a standing obstacle's foot
		local p = posOf(at)
		local turn = CFrame.new(p) * A(0, ro:NextNumber(0, 2 * math.pi), 0)
		local function piece(props, y)
			props.Name, props.CFrame = "Cover", turn * CFrame.new(0, y, 0) * (props.Shape and UP or CFrame.identity)
			props.CastShadow, props.Parent = false, obstacles
			return deco(props)
		end
		if ro:NextNumber() < 0.6 then
			piece({ Size = Vector3.new(0.3, 1.3, 1.7), Color = pal.leaf3 }, 0.4)
			piece({ Size = Vector3.new(1.5, 1.1, 0.3), Color = pal.leaf2 }, 0.3)
		else
			piece({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.8, 0.32, 0.32), Color = pal.bloom[1] }, 0.15)
			piece({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 0.95, 0.95), Color = pal.bloom[2] }, 0.6)
		end
	end

	-- the two wall builds (9.5, 9.6), drawn at full size in the build's frame: x along the wall, y up, z out of the rock
	local function drawMine(b)
		local f, V3 = b.floor, Vector3.new
		local lo = math.min(f(-3), f(3)) - 0.25
		b.put({ Name = "MineShaft", Size = V3(6, 8 - lo, 1.2), At = V3(0, (8 + lo) / 2, 0.6), Color = pal.shaft })
		for _, x in ipairs({ -3.6, 3.6 }) do
			local y0 = f(x) - 0.3
			b.put({ Name = "MinePost", Size = V3(1.2, 8.8 - y0, 1.2), At = V3(x, (8.8 + y0) / 2, 1.3), Color = pal.woodDk })
			b.span({ Name = "MineBrace", Size = V3(0.6, 0.6, 0), Color = pal.woodDk }, V3(x, 6.4, 1.3), V3(x > 0 and 1.6 or -1.6, 8.8, 1.3))
		end
		b.put({ Name = "MineBeam", Size = V3(9.6, 1.2, 1.6), At = V3(0, 9.4, 1.4), Color = pal.wood })
		b.put({ Name = "LampHook", Size = V3(0.2, 0.6, 0.2), At = V3(2, 8.5, 1.9), Color = pal.metal })
		b.put({ Name = "LampCap", Size = V3(0.8, 0.25, 0.8), At = V3(2, 8.075, 1.9), Color = pal.metal })
		local lamp = b.put({ Name = "MineLamp", Size = V3(0.6, 0.8, 0.6), At = V3(2, 7.55, 1.9), Color = pal.glow, Material = Enum.Material.Neon })
		b.put({ Name = "LampBase", Size = V3(0.7, 0.15, 0.7), At = V3(2, 7.075, 1.9), Color = pal.metal })
		for _, x in ipairs({ -0.7, 0.7 }) do b.put({ Name = "Rail", Size = V3(0.3, 0.3, 3), At = V3(x, f(x) + 0.15, 1.5), Color = pal.metal }) end
		for _, z in ipairs({ 0.8, 2.3 }) do
			b.span({ Name = "Sleeper", Size = V3(0.5, 0.2, 0), Color = pal.woodDk }, V3(-1.3, f(-1.3) + 0.02, z), V3(1.3, f(1.3) + 0.02, z))
		end
		b.put({ Name = "Cart", Size = V3(2, 1.4, 2.4), At = V3(0, f(0) + 1.1, 1.6), Color = pal.iron })
		b.put({ Name = "CartRim", Size = V3(2.3, 0.3, 2.7), At = V3(0, f(0) + 1.95, 1.6), Color = pal.metal })
		b.put({ Name = "Ore", Shape = Enum.PartType.Ball, Size = V3(0.9, 0.9, 0.9), At = V3(-0.4, f(0) + 2.15, 1.4), Color = pal.rock })
		b.put({ Name = "Ore", Shape = Enum.PartType.Ball, Size = V3(0.8, 0.8, 0.8), At = V3(0.45, f(0) + 2.1, 1.85), Color = pal.rockDk })
		for _, x in ipairs({ -1.05, 1.05 }) do
			b.put({ Name = "Wheel", Shape = Enum.PartType.Cylinder, Size = V3(0.25, 0.8, 0.8), At = V3(x, f(x) + 0.4, 2.3), Color = pal.metal })
		end
		for _, l in ipairs({ { 5.4, 0.4 }, { 6.4, 0.4 }, { 5.9, 1.15 } }) do
			b.put({ Name = "PropLog", Shape = Enum.PartType.Cylinder, Size = V3(2.4, 0.9, 0.9), At = V3(l[1], f(l[1]) + l[2], 1.3), Turn = ALONG, Color = pal.wood })
		end
		glow(lamp, 5, 0.3, kit.rl)
		local light = Instance.new("PointLight"); light.Range = 10; light.Brightness = 0.8; light.Color = pal.glow; light.Parent = lamp
	end
	local function drawCabin(b)
		local V3 = Vector3.new
		b.put({ Name = "Deck", Size = V3(16, 0.8, 6), At = V3(0, -0.4, 3), Color = pal.wood })
		for _, x in ipairs({ -5.5, 5.5 }) do
			b.span({ Name = "Strut", Size = V3(0.8, 0.8, 0), Color = pal.woodDk }, V3(x, -5.6, 0.2), V3(x, -0.8, 5))
		end
		b.put({ Name = "DeckRail", Size = V3(16, 0.35, 0.35), At = V3(0, 2.3, 5.8), Color = pal.woodDk })
		for _, x in ipairs({ -7.8, -2.6, 2.6, 7.8 }) do b.put({ Name = "RailPost", Size = V3(0.4, 2.3, 0.4), At = V3(x, 1.15, 5.8), Color = pal.woodDk }) end
		for i = 0, 2 do
			b.put({ Name = "CabinLog", Shape = Enum.PartType.Cylinder, Size = V3(11, 1.7, 1.7), At = V3(0, 0.85 + 1.6 * i, 3.4), Color = pal.wood })
			for _, x in ipairs({ -5.3, 5.3 }) do
				b.put({ Name = "CabinLog", Shape = Enum.PartType.Cylinder, Size = V3(3.6, 1.6, 1.6), At = V3(x, 1 + 1.6 * i, 1.6), Turn = ALONG, Color = pal.wood })
			end
		end
		b.put({ Name = "CabinDoor", Size = V3(1.8, 3.2, 0.3), At = V3(-2.4, 1.6, 4.3), Color = pal.woodDk })
		b.put({ Name = "WindowFrame", Size = V3(2.3, 1.8, 0.2), At = V3(2.2, 2.8, 4.25), Color = pal.woodDk })
		local window = b.put({ Name = "CabinWindow", Size = V3(1.8, 1.3, 0.25), At = V3(2.2, 2.8, 4.32), Color = pal.glow, Material = Enum.Material.Neon })
		b.span({ Name = "Roof", Size = V3(13, 0.8, 0), Color = pal.woodDk }, V3(0, 7, -0.4), V3(0, 5, 5.2))
		b.span({ Name = "RoofMoss", Size = V3(12.2, 0.4, 0), Color = pal.moss }, V3(0, 7.57, -0.2), V3(0, 5.74, 4.9))
		b.put({ Name = "Chimney", Size = V3(1.4, 3.6, 1.4), At = V3(3.6, 7, 1.2), Color = pal.stone })
		local cap = b.put({ Name = "ChimneyTop", Size = V3(1.7, 0.45, 1.7), At = V3(3.6, 9, 1.2), Color = pal.stoneDk })
		b.span({ Name = "HoistArm", Size = V3(0.5, 0.5, 0), Color = pal.woodDk }, V3(-9.2, 3.8, 0), V3(-9.2, 3.8, 5))
		b.put({ Name = "HoistRope", Size = V3(0.2, 4.6, 0.2), At = V3(-9.2, 1.4, 4.8), Color = pal.rope })
		b.put({ Name = "Crate", Size = V3(1.6, 1.6, 1.6), At = V3(-9.2, -1.7, 4.8), Color = pal.wood })
		b.put({ Name = "Pot", Shape = Enum.PartType.Cylinder, Size = V3(0.8, 0.9, 0.9), At = V3(6.8, 0.4, 4.6), Turn = UP, Color = pal.clay })
		b.put({ Name = "PotFern", Shape = Enum.PartType.Ball, Size = V3(1.3, 1.3, 1.3), At = V3(6.8, 1.35, 4.6), Color = pal.leaf })
		glow(window, 5, 0.3, kit.rl)
		local a = Instance.new("Attachment"); a.Name = "Smoke"; a.Parent = cap; a.WorldCFrame = CFrame.new(cap.Position + Vector3.new(0, 0.25, 0))
		local e = Instance.new("ParticleEmitter")
		e.Name = "Smoke"; e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(C(200, 198, 195)); e.Rate = 1.2
		e.Lifetime = NumberRange.new(3, 5); e.Speed = NumberRange.new(1.5, 2.5); e.SpreadAngle = Vector2.new(12, 12); e.EmissionDirection = Enum.NormalId.Top
		e.Size = NumberSequence.new(1, 3); e.Transparency = NumberSequence.new(0.4, 1); e.LightInfluence = 1; e.Parent = a
	end

	-- where the one cascade goes (9.4; draws nothing): the first entry whose spot (side x 85.5, z) is 16 studs (XZ) from
	-- every collider's box, 19 from every slider's row and 21 from every egg
	local FALLS = { { 1, -490 }, { 1, -480 }, { 1, -485 }, { 1, -495 }, { 1, -500 },
		{ -1, -490 }, { -1, -495 }, { -1, -500 }, { -1, -485 }, { -1, -480 } } -- z -480 .. -500 only (2: the windows)
	local function fallSpot()
		for _, f in ipairs(FALLS) do
			local x0, z0, clear = f[1] * 85.5, f[2], true
			for _, o in ipairs(CS:GetTagged("Obstacle")) do
				local cf = o:GetAttribute("BaseCF") or o.CFrame
				local s, x1, x2, z1, z2 = o.Size / 2, math.huge, -math.huge, math.huge, -math.huge
				for i = 0, 7 do
					local c = cf * Vector3.new((i % 2 * 2 - 1) * s.X, (i // 2 % 2 * 2 - 1) * s.Y, (i // 4 * 2 - 1) * s.Z)
					x1, x2, z1, z2 = math.min(x1, c.X), math.max(x2, c.X), math.min(z1, c.Z), math.max(z2, c.Z)
				end
				local dx, dz = math.max(x1 - x0, 0, x0 - x2), math.max(z1 - z0, 0, z0 - z2)
				if dx * dx + dz * dz < 16 * 16 or CS:HasTag(o, "Slider") and math.abs((o:GetAttribute("RowZ") or math.huge) - z0) < 19 then
					clear = false
					break
				end
			end
			for _, e in ipairs(CS:GetTagged("EggPedestal")) do
				if Vector2.new(e.Position.X - x0, e.Position.Z - z0).Magnitude < 21 then clear = false end
			end
			if clear then return f[1], f[2] end
		end
		error("world 2: no clear spot for the cascade on FALLS (design/world2.md 9.4; shared A6)")
	end
	local function checkPool() -- (9.4) the built pool, by plaza cascade's own distances: r + 4 from colliders, r + 9 from eggs
		local pool
		for _, m in ipairs(design:GetChildren()) do
			local q = m.Name == "Cascade" and m:FindFirstChild("CascadePool")
			if q and q.Position.Z < -350 and q.Position.Z > -630 then pool = q end
		end
		local bad, r = pool == nil, pool and pool.Size.Y / 2
		for _, q in ipairs(pool and workspace:GetPartBoundsInRadius(pool.Position, r + 4) or {}) do bad = bad or CS:HasTag(q, "Obstacle") end
		for _, e in ipairs(pool and CS:GetTagged("EggPedestal") or {}) do
			bad = bad or Vector2.new(e.Position.X - pool.Position.X, e.Position.Z - pool.Position.Z).Magnitude < r + 9
		end
		if bad then
			error(("world 2: the cascade at (%d, %d) is too near a collider or an egg (design/world2.md 9.4)"):format(kit.cascade.side, kit.cascade.z))
		end
	end

	kit = {
		pal = pal,
		emblem = function(gui) -- a cream pine on the gate banners: three stacked diamonds and a trunk (5)
			for _, t in ipairs({ { 26, 26, 98, 45 }, { 36, 36, 122, 45 }, { 46, 46, 150, 45 }, { 10, 22, 186, 0 } }) do
				local fr = Instance.new("Frame")
				fr.AnchorPoint = Vector2.new(0.5, 0.5); fr.Position = UDim2.new(0.5, 0, 0, t[3]); fr.Size = UDim2.fromOffset(t[1], t[2])
				fr.Rotation = t[4]; fr.BackgroundColor3 = C(247, 240, 225); fr.BorderSizePixel = 0; fr.Parent = gui
			end
		end,
		nook = nook, nookSkip = { 2, 5 }, wallTop = wallTop, feature = feature, -- (skip: the spots facing the builds, 2)
		Rock = Rock, Log = Log, Tree = Tree, Giant = Giant, Landmark = Landmark,
		cover = cover, coverCount = 1,
		cascade = { side = 1, z = -490, style = "Water", water = pal.water, rim = pal.rim }, -- (side and z: fallSpot)
		builds = {
			{ side = -1, z = -437.5, style = "MineEntrance", W = 16, H = 11, up = 0, out = 3, draw = drawMine },
			{ side = 1, z = -542.5, style = "LogCabin", W = 20, H = 10, up = 41, out = 6, draw = drawCabin },
		},
		rate = 5,
	}
	Plaza.build[2] = function(k) -- (the build loop calls it with k = 2)
		local rd, rl, ro, rw = Plaza.rng(k, 1), Plaza.rng(k, 2), Plaza.rng(k, 3), Plaza.rng(k, 4)
		local sf = stadium:FindFirstChild("World" .. k)
		nookN, kit.rl = 0, rl
		kit.cascade.side, kit.cascade.z = fallSpot() -- before the walls, which read it
		Plaza.levelSign(sf, k, kit, rl)
		Plaza.oddsBoard(sf, k, kit, rl)
		Plaza.gatePillars(sf, k, kit, rl)
		Plaza.walls(k, kit, rw, rl)        -- strata kept; the mine, the cabin, the cascade, the roots
		checkPool()                        -- the built pool keeps its distances, or the build stops (9.4)
		Plaza.looks(k, kit, ro, rl)        -- obstacle looks, footing, cover
		Plaza.nooks(sf, k, kit, rd, rl)    -- after walls: nooks keep off the pool and the builds
		Plaza.wallTops(sf, k, kit, rd, rl)
		Plaza.sky(sf, k, kit, rd)          -- the box at rate 5, two clouds, 24 falling needles
		local e = sf:FindFirstChild("Particles"):FindFirstChildOfClass("ParticleEmitter") -- dust motes (10.1; shared A3, no draws)
		e.Color = ColorSequence.new(C(240, 232, 205), C(222, 212, 182)); e.LightEmission = 0.2; e.Size = NumberSequence.new(0.22)
		e.Speed = NumberRange.new(0.15, 0.5); e.Acceleration = Vector3.new(0, -0.04, 0)
	end
end
```

Notes for the builder:
- `stand`'s cylinders: Roblox draws a cylinder's diameter from the smaller of `Size.Y` and `Size.Z`, and a Ball from its
  smallest side; every size above keeps Y = Z for cylinders and all three equal for balls, so nothing depends on that.
- The kit functions parent their own Models (`Nook`, `WallTop` to `World2`); if `Plaza.nooks` / `Plaza.wallTops` also
  set the parent, it is the same folder. A look's Model is parented by `Plaza.looks`. Every part of a look, nook, wall
  top, feature and build is a `deco` part: CanCollide, CanTouch and CanQuery false.
- World 1 (FINAL) pinned the forms (shared A4): `kit.cover(at, ro)` gets a CFrame (`Util.TrackFrame(px, pz)`), and
  `posOf` takes its `Position` (it also takes a Vector3, so `kit.nook` / `kit.wallTop` work with either). `Plaza.looks`
  reads the extra returns `w, d` for a Tree and an upright Landmark and uses `c.Size.X` square for a Rock and the
  Giant; `Plaza.nooks` / `Plaza.wallTops` set `m.Parent = sf` on what the kit returns, the folder the kit already chose.
- `local kit` is declared before the functions that read `kit.rl` and filled at the end (shared A8): no function reads
  the kit inside its own initializer, and every read happens at build time, after `kit = { ... }`.
- `checkPool` and the dust-mote lines read only what `Plaza.walls` and `Plaza.sky` built; neither draws.
- `error` in `fallSpot` stops the rebuild on purpose (shared 4.9: a piece with no clear spot fails loudly). With the
  frozen layout it is not expected to fire (9.4).

## 12. What is removed (by name)

All of it goes by the shared strip (shared 1.2, 2.4) when `PlazaAreas[2]` is on; the old code still runs first, so no
stream moves. Nothing gameplay is removed.

From `Map/Stadium/World2` (every child):
- the old LEVEL sign: `SignBeam` (a 230 x 4 x 4 log cylinder), Model `SignBoard` with its `Banner` (90 x 16 x 1.2) and 4
  `SignTrim`, 2 rope `SignHanger`, 10 moss-ball `SignDecor`;
- the old `OddsSign` (dark board, egg emoji, rarity-coloured LuckiestGuy lines);
- the lanterns: 14 `LanternPost` and 14 Neon `Lantern`s with their 14 `PointLight`s (range 18), every 40 studs on both
  cliff faces (fewer where old builds cleared them);
- the old `Particles` box (Fireflies at rate 10);
- about 50 Blender decorations: `Deco_Stump`, `Deco_Mushroom` (red and white), `Deco_LogPile`, `Deco_Pine` along the path's
  edges (about 27), `Deco_Pine` and `Deco_Stump` on the wall tops (about 22), and the `Deco_Campfire` (its `Flames` and
  `Smoke` attachments and its `Fire` sound);
- LIFE's 3 `SkyCloud` and 50 `Faller` (orange leaves).

From `Map/Track/Obstacles` in zone 2 (the 14 colliders stay, tags and attributes untouched):
- every Blender look: `Rock` (and the themed `Rock_Meatball` / `Rock_CoffeeCup`), `Log` (and `Log_Baguette`),
  `Tree_Forest`, `Giant_Stump`, the 5 landmark props `Deco_Pine` (3) and `Deco_LogPile` (2) (used only to size the
  hitboxes, which stay);
- the 2-4 Blender `Rock` pebbles round each rock;
- the old `Footing` (2 slabs per standing obstacle) and every old `Cover` tuft (5-12 per standing obstacle, 6 along each
  log, 2 parts each). World 2 has no sweepers, so no `SweepTrack`.

From `Map/WallDesign` in area 2 (the `Strata` stay):
- the `Roots` feature: every `WallRoot` strand and `WallShelf` disc;
- every `WallLedge`, `WallLedgeTop`, `WallLedgeTuft` (about 15 floating shelves);
- both `Cascade` Models (one per wall, each about 30 parts, each with a `Waterfall` sound);
- all 8 `WallBuild`s: 4 `MineEntrance` (shaft, posts, braces, beam, "MINE" `MineBoard`, Neon `Lantern`, rails, sleepers,
  cart with gold `Ore`, wheels) and 4 `LogCabin` (deck, struts, logs, door, Neon `Window`, roof, `RoofMoss`, chimney with
  smoke, hoist and crate), each with its 2 `BuildRock`s.

Not built again in world 2: lanterns on the cliff faces, a campfire, floating ledges, a second fall, red mushrooms, gold,
the "MINE" board, any pebble, any themed food variant.

## 13. The BasePart budget

Counted from sections 4-11 (shared 6's groups; caps from shared 6 and 7.3).

**Dressing** (`Map/Stadium/World2`), cap 260:

| Piece | Parts each | Count | Parts |
|---|---|---|---|
| `LevelSign` | 11 | 1 | 11 |
| `OddsBoard` | 7 | 1 | 7 |
| `GatePillars` | 18 | 1 | 18 |
| `Nook` Stump / Lantern / Logs / Ferns | 9 / 9 / 10 / 10 | 2 / 2 / 1 / 1 | 56 |
| `WallTop` | 10 | 6 | 60 |
| `Particles` box | 1 | 1 | 1 |
| `SkyCloud` | 4-6 | 2 | 8-12 |
| `Faller` | 1 | 24 | 24 |
| **dressing** | | | **185-189** (fewer if a nook spot drops; 175-179 if spot 3 is skipped too) |

**Obstacles** (the 14 `Look`s plus `Footing` and `Cover`), cap = sum of the per-kind caps = 194-234:

| Collider | Look | Footing | Cover | Each | Count | Parts |
|---|---|---|---|---|---|---|
| Rock | 4 | 1 | 2 | 7 | 8 singles in all, each a Rock, Tree or Log | 48-72 |
| Tree | 6 | 1 | 2 | 9 | (see above) | |
| Log | 6 | 0 | 0 | 6 | (see above) | |
| Giant (stump) | 10 | 1 | 2 | 13 | 1 | 13 |
| Landmark `Deco_Pine` | 8 | 1 | 2 | 11 | 3 | 33 |
| Landmark `Deco_LogPile` | 13 | 1 | 2 | 16 | 2 | 32 |
| **obstacles** | | | | | | **126-150** |

(A Cover piece left out where no spot is clear makes it 2 fewer. The cap is 194 if all eight singles are logs and 234
if none are, so the look always fits: at worst 150 against 194.)

**Walls** (`Map/WallDesign` in area 2 without the strata), cap 240:

| Piece | Parts | Count | Parts |
|---|---|---|---|
| `Root` features | 5-7 | 9-11 spots after the skips (12 at most) | 45-84, about 54 |
| `Cascade` (Water) | 30 | 1 | 30 |
| `WallBuild` MineEntrance | 24 | 1 | 24 |
| `WallBuild` LogCabin | 30 | 1 | 30 |
| **walls** | | | **129-168, about 138** |

**Kept** (not capped, frozen): about 74 `Strata` and 96 `WallGrassEdge` in area 2, about 170.

| | Parts |
|---|---|
| new parts (dressing + obstacles + walls) | 440-507, about 465 |
| with the kept parts | about 635 |
| today (old dressing about 340, old obstacle looks, pebbles, footing and cover about 350, roots, ledges, two falls and eight builds about 650, kept about 170; estimated from the code) | about 1,500 |

Phone limits (shared 6, `plaza phone limits`): Neon 7 (limit 24); Glass 3, the fall's (limit 40); PointLights 1 (limit 2,
Range 10 <= 16, Brightness 0.8 <= 1); ParticleEmitters 4 (limit 4); `Lively` 44-52 (limit 60); Glow 7 (2-12); no
MeshPart, Texture or Decal; one Sound (the fall's). Stud textures: world 2's Blender props go, so mapcheck's stud-texture
count (< 6000) drops.

## 14. The new mapcheck lines (WORLD[2])

With `PlazaAreas[2]` on, every shared Plaza check of shared 7.3 runs for area 2 (`plaza decor flags`, `plaza roll zone
clear`, `plaza cover`, `plaza look`, `plaza look covers its collider`, `plaza look planted`, `plaza level sign`, `plaza
odds board`, `plaza gate pillars`, `plaza cascade`, `plaza wall builds`, `plaza nooks and wall tops`, `plaza falling`,
`plaza glows`, `plaza palette`, `plaza small lights`, `no creatures`, `plaza budget`, `plaza phone limits`), the old checks
of shared 7.1 keep binding, and 7.2's guards turn off area 2's old look checks. World 2 adds these, in the same commit as
its builder:

| Check | Asserts |
|---|---|
| `w2 pines sway` | every area-2 collider has a `Look`; a Tree's look and a `Deco_Pine` landmark's look have one child Model `Crown`, tagged `Lively`, Motion `Sway`, Amp 0.02-0.03, a CFrame `Pivot`; no other look has a `Crown`; nothing else in any look is tagged `Lively` |
| `w2 crown up high` | for every Tree (s = `Size.X / 10`): every `Crown` part's bottom is at least 6s - 0.05 over `Util.TrackY` at the tree's centre, and the only other part of its look is the `Trunk`, no wider than the collider |
| `w2 builds` | exactly one `WallBuild` of Style `MineEntrance`, centred at x < 0 and reaching down into the ground (its lowest corner under 4 over the slope), and exactly one `LogCabin`, centred at x > 0, every part of it 30 or more over the slope (square to the slope) |
| `w2 chimney smoke` | exactly one `Attachment` named `Smoke` with a ParticleEmitter in area 2's roots, in the cabin's `ChimneyTop` |
| `w2 lamps` | every Neon part outside the `Cascade` is a `GateLantern`, `LampGlass`, `NookLamp`, `MineLamp` or `CabinWindow` tagged `Glow`; at most 2 `NookLamp`; exactly one PointLight, in the `MineLamp`, Range <= 10, Brightness <= 0.81 |
| `w2 no campfire` | nothing in area 2's roots is named `Campfire`, `Deco_Campfire`, `Flames`, `Fire` or `Brazier` (no camp theming) |
| `w2 roots up high` | every `Root` and `Shelf` part of the walls is 30 or more over the slope (square to it) and at |x| >= 89 |
| `w2 sky` | `World2` holds exactly 24 `Faller`s, 2 `SkyCloud`s and one `Particles` box whose emitter's Rate is 5 and is restyled as dust motes (LightEmission <= 0.2, its first colour's saturation <= 0.2: no firefly glow) |
| `w2 cascade in the middle` | the area's `Cascade` has its `CascadePool` at z -476 .. -504 (`FALLS`' range -480 .. -500, the pool within 3 of its spot, 9.4; `plaza cascade` checks its clearances) |
| `w2 nooks` | every `Nook` has a child Model `Plants` tagged `Lively` with Motion `Sway`; at most 6 `Nook`s (the two skipped spots stay empty) |
| `w2 look fills` | shared A5, for every area-2 Giant and Landmark: in the collider's frame, its look's parts reach at least 0.85 of the collider's height over its bottom, and each quarter of the box (split at its centre in X and Z) holds a part reaching 0.45 of that height |

The code, in `build/mapcheck.luau`'s Plaza check block (shared 7.3), after its helpers (`creature`, `areaOf`, `slope`,
`up`, `inRollZone`, `inBand`) and before its `for k = 0, NW do` loop. It assumes `roots.dressing`, `.obstacles`, `.walls`
and `.kept` are lists of instances, as shared 7.3 describes them. It adds no top-level local (`WORLD`, `PLAZA_BUILDS`,
`PLAZA_FALLS` are the block's tables).

```lua
	-- world 2, Pine Forest (design/world2.md section 14)
	PLAZA_BUILDS[2] = { "MineEntrance", "LogCabin" }
	PLAZA_FALLS[2] = "Water"
	WORLD[2] = function(k, roots)
		local function overSlope(p) -- a part's lowest corner over the slope, measured square to it (as inRollZone does)
			local s, low = p.Size / 2, math.huge
			for i = 0, 7 do
				local c = p.CFrame * Vector3.new((i % 2 * 2 - 1) * s.X, (i // 2 % 2 * 2 - 1) * s.Y, (i // 4 * 2 - 1) * s.Z)
				low = math.min(low, (c - slope):Dot(up))
			end
			return low
		end
		local function each(fn) -- every instance in or under the area's roots
			for _, list in ipairs({ roots.dressing, roots.obstacles, roots.walls, roots.kept }) do
				for _, x in ipairs(list) do
					fn(x)
					for _, d in ipairs(x:GetDescendants()) do fn(d) end
				end
			end
		end
		-- the pines sway and nothing else in a look moves; a tree's crown starts 6s up, only its trunk stands below
		for _, o in ipairs(CS:GetTagged("Obstacle")) do
			if areaOf(o) ~= k then continue end
			local kind, look = o:GetAttribute("Kind"), o:FindFirstChild("Look")
			local crown = look and look:FindFirstChild("Crown")
			local pine = kind == "Tree" or kind == "Landmark" and o:GetAttribute("Look") == "Deco_Pine"
			local amp = crown and crown:GetAttribute("Amp") or 0
			check("w2 pines sway", look ~= nil and (crown ~= nil) == pine and (crown == nil or CS:HasTag(crown, "Lively")
				and crown:GetAttribute("Motion") == "Sway" and amp >= 0.02 and amp <= 0.03 and typeof(crown:GetAttribute("Pivot")) == "CFrame"),
				o:GetFullName())
			for _, d in ipairs(look and look:GetDescendants() or {}) do
				check("w2 pines sway", d == crown or not CS:HasTag(d, "Lively"), d:GetFullName())
				if kind == "Tree" and d:IsA("BasePart") then
					local s, g = o.Size.X / 10, Util.TrackY(o.Position.Z)
					if crown and d:IsDescendantOf(crown) then -- (crown parts are upright cylinders: their height is Size.X)
						check("w2 crown up high", d.Position.Y - d.Size.X / 2 - g >= 6 * s - 0.05, d:GetFullName())
					else
						check("w2 crown up high", d.Name == "Trunk" and d.Size.Y <= o.Size.Y + 0.01, d:GetFullName())
					end
				end
			end
		end
		-- the two builds: the mine on the left wall's ground, the cabin up the right wall, above the roll zone
		local mine, cabin = 0, 0
		for _, m in ipairs(roots.walls) do
			if m:IsA("Model") and m.Name == "WallBuild" then
				local cf, low = m:GetBoundingBox(), math.huge
				for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then low = math.min(low, overSlope(p)) end end
				local style = m:GetAttribute("Style")
				if style == "MineEntrance" then mine += 1 elseif style == "LogCabin" then cabin += 1 end
				check("w2 builds", style == "MineEntrance" and cf.X < 0 and low < 4 or style == "LogCabin" and cf.X > 0 and low >= 30,
					m:GetFullName() .. (" %s at x %.1f, lowest %.1f over the slope"):format(tostring(style), cf.X, low))
			end
		end
		check("w2 builds", mine == 1 and cabin == 1, ("%d mine entrances, %d log cabins"):format(mine, cabin))
		-- lamps, the one light, the one plume; no campfire
		local LAMPS = { GateLantern = true, LampGlass = true, NookLamp = true, MineLamp = true, CabinWindow = true }
		local CAMP = { Campfire = true, Deco_Campfire = true, Flames = true, Fire = true, Brazier = true }
		local nookLamps, lights, smokes = 0, 0, 0
		each(function(d)
			check("w2 no campfire", not CAMP[d.Name], d:GetFullName())
			if d:IsA("BasePart") and d.Material == Enum.Material.Neon and not d:FindFirstAncestor("Cascade") then
				check("w2 lamps", LAMPS[d.Name] == true and CS:HasTag(d, "Glow"), d:GetFullName())
				if d.Name == "NookLamp" then nookLamps += 1 end
			elseif d:IsA("PointLight") then
				lights += 1
				check("w2 lamps", d.Parent.Name == "MineLamp" and d.Range <= 10.01 and d.Brightness <= 0.81, d:GetFullName())
			elseif d:IsA("Attachment") and d.Name == "Smoke" and d:FindFirstChildOfClass("ParticleEmitter") then
				smokes += 1
				check("w2 chimney smoke", d.Parent.Name == "ChimneyTop" and d:FindFirstAncestor("WallBuild") ~= nil, d:GetFullName())
			end
		end)
		check("w2 lamps", nookLamps <= 2 and lights == 1, ("%d nook lamps, %d lights"):format(nookLamps, lights))
		check("w2 chimney smoke", smokes == 1, smokes .. " smoke plumes")
		-- the roots hang high, the fall is in the zone's middle
		for _, x in ipairs(roots.walls) do
			if x:IsA("BasePart") and (x.Name == "Root" or x.Name == "Shelf") then
				check("w2 roots up high", overSlope(x) >= 30 and math.abs(x.Position.X) >= 89, x:GetFullName())
			elseif x:IsA("Model") and x.Name == "Cascade" then
				local pool = x:FindFirstChild("CascadePool")
				check("w2 cascade in the middle", pool ~= nil and pool.Position.Z <= -476 and pool.Position.Z >= -504, x:GetFullName())
			end
		end
		-- the sky and the nooks
		local leaves, clouds, boxes, nooks = 0, 0, 0, 0
		for _, x in ipairs(roots.dressing) do
			if x.Name == "Faller" then leaves += 1
			elseif x.Name == "SkyCloud" then clouds += 1
			elseif x.Name == "Particles" then
				boxes += 1
				local e = x:FindFirstChildOfClass("ParticleEmitter")
				local _, sat = (e and e.Color.Keypoints[1].Value or Color3.new()):ToHSV()
				check("w2 sky", e ~= nil and e.Rate == 5 and e.LightEmission <= 0.2 and sat <= 0.2, x:GetFullName())
			elseif x:IsA("Model") and x.Name == "Nook" then
				nooks += 1
				local plants = x:FindFirstChild("Plants")
				check("w2 nooks", plants ~= nil and CS:HasTag(plants, "Lively") and plants:GetAttribute("Motion") == "Sway", x:GetFullName())
			end
		end
		check("w2 sky", leaves == 24 and clouds == 2 and boxes == 1, ("%d leaves, %d clouds, %d particle boxes"):format(leaves, clouds, boxes))
		check("w2 nooks", nooks <= 6, nooks .. " nooks")
		-- shared A5: a Giant's or Landmark's look fills its collider in height and in every quarter
		for _, o in ipairs(CS:GetTagged("Obstacle")) do
			local kind, look = o:GetAttribute("Kind"), o:FindFirstChild("Look")
			if areaOf(o) ~= k or (kind ~= "Giant" and kind ~= "Landmark") then continue end
			local H, top, quarter = o.Size.Y, -math.huge, {}
			local bottom = -H / 2
			for _, p in ipairs(look and look:GetDescendants() or {}) do
				if not p:IsA("BasePart") then continue end
				local s, lo, hi = p.Size / 2, Vector3.one * math.huge, -Vector3.one * math.huge
				for i = 0, 7 do
					local c = o.CFrame:PointToObjectSpace(p.CFrame * Vector3.new((i % 2 * 2 - 1) * s.X, (i // 2 % 2 * 2 - 1) * s.Y, (i // 4 * 2 - 1) * s.Z))
					lo, hi = lo:Min(c), hi:Max(c)
				end
				top = math.max(top, hi.Y)
				if hi.Y >= bottom + 0.45 * H then
					for q = 0, 3 do -- quarter q: +X or -X, then +Z or -Z
						if (q % 2 == 0 and hi.X > 0 or q % 2 == 1 and lo.X < 0) and (q < 2 and hi.Z > 0 or q >= 2 and lo.Z < 0) then quarter[q] = true end
					end
				end
			end
			check("w2 look fills", look ~= nil and top >= bottom + 0.85 * H and quarter[0] and quarter[1] and quarter[2] and quarter[3],
				o:GetFullName() .. (" reaches %.2f of its height"):format((top - bottom) / H))
		end
	end
```

Run it as shared 7.4 says: once with `PlazaAreas[2]` false (WORLD[2] never runs; exactly `PASS`), once true (every check
above and every shared Plaza check PASS; mapcheck prints `plaza 2: dressing ..., obstacles ... (cap ...), walls ...,
kept ..., new ...` above its PASS: expect about 187, 126-150 (cap 194-234), about 138, about 170, about 465).

## 15. The screenshots that prove it

Shot as shared 8.1 says: the views of `build/cameras.luau` (world 2) and the `odds` view Task 0 adds (shared 8.2),
FieldOfView 70, `CFrame.lookAt(eye, target)`, the Studio window at 2260 x 768 and on screen, edit mode right after a full
rebuild with `PlazaAreas[2]` on. Each after-shot `.superpowers/sdd/2026-10-30-worlds-plaza/shots/world2-<view>.png` is
read side by side with its `world2-<view>-before.png` and gets one line in the task report (shared 8.4).

| Shot | Eye | Target | It proves (pass if all hold) |
|---|---|---|---|
| `world2-foot` | (0, 76.6, -362) | (0, 104.3, -510) | the zone up the slope from just past the gate: the odds board at the left edge, the mine (left, about 75 ahead), the fall and the cabin on the right, roots and fungi on both walls, the wall-top pines on both skylines; obstacles in their old places in their new looks; the floor open (nothing standing on it but obstacles, each with one patch and at most one fern or mushroom). Count: at most 17 standing pieces over the zone (6 nooks, 6 wall tops, 2 builds, 1 fall, the gate, the odds board), 6.1 per 100 studs, and no 100-stud window over 7 (shared 8.4 rule 2, A2; the worst is z -350 .. -450 with 7, section 2; if one shows 8, add 3 to `kit.nookSkip`). Pines: at least 3 pines read at path level (the 3 pine landmarks, plus any tree obstacles), and the skyline reads as pines over the wall tops |
| `world2-top` | (0, 145, -645) | (0, 81.4, -450) | the zone from world 3's gate looking down: the same count and windows; muted greens and timber; the LEVEL board and gate pillars at the far end; no Neon but small lamps |
| `world2-above` | (0, 290, -210) | (0, 90, -510) | the canyon from above: 6 evenly spaced pine pairs on the wall tops (today a crowded row of about 22 voxel pines and stumps), one fall, two builds, 6 nooks (none across from a build), the beam across at -350.5 on its stone pads |
| `world2-sign` | (0, 106.9, -295.5) | (0, 110.9, -350.5) | the LEVEL board readable: "LEVEL 2", "PINE FOREST", "50 SPEED", the red dash, cream panel on timber; the beam on its pads; the gate pillars with their lanterns and the two green banners with the cream pine |
| `world2-wall` | (20, 108.6, -460) | (110, 131.4, -520) | the right wall: the fall (from the wall top into its flat-rimmed pool), the cabin on its deck 41 up with its warm window and thin smoke, roots with cream and tan shelf fungi, the strata, the wall grass, pines on the top; no ledges, no lanterns on the face. (If `fallSpot` fell back to the left wall, the report says so and `world2-foot` shows the fall.) |
| `world2-egg` | (56.1, 104.5, -535.9) | (62.1, 101.5, -543.9) | the Large egg exactly where it stood (shared 8.4 rule 7); no red mushroom, no gold cart behind it; nothing new on the floor near it |
| `world2-odds` | (-72, 71.9, -368) | (-95.6, 71.0, -368) | the odds board readable: "FOREST EGG", the dash, COMMON 40%, UNCOMMON 35%, RARE 20%, EPIC 5% with their coloured dots; its posts, cap and lamp |
| `world1-top` (retake) | (0, 85, -365) | (0, 21.4, -170) | its eye stands in area 2 (shared 8.3): world 1 below looks as it did (its own before- or after-shot); world 2's gate pillars and the back of the LEVEL board are the only world 2 pieces in it |

Also in the report (shared 9.2 step 9): the fingerprint (all 9 lines equal), the full suite (mapcheck PASS with the
`plaza 2: ...` counts above it; every playtest check PASS but `serversize`; `gate.luau` checks the 15 studs each side of
z -350 and -630), which `FALLS` entry `fallSpot` picked, the Rock / Log / Tree split of the 8 singles (from `rng`, known
only after the build), the worst 100-stud window counted on the built map (shared A2) and whether spot 3 had to be
skipped.

## 16. Why it is calmer than before

Compared with `world2-*-before.png` and `.superpowers/recon/shots/world2-before.png`:

1. **Far fewer pieces.** The before-shots show, in one zone: about 27 voxel props along the path's edges, about 22 more
   on the wall tops, a campfire, 14 lantern posts, about 15 floating ledges with orange fungus, 8 builds and 2 falls:
   close to 90 standing pieces over 280 studs (about 32 per 100). After: 17 (6.1 per 100, no 100-stud window over 7),
   each one hand-built and placed with room round it; no nook stands across the path from a build. The `above` pair shows it most: a solid row of voxel pines on both wall tops becomes six
   spaced pairs.
2. **The floor is open.** Today's edge props stand on the floor at x +-86..89, inside the roll zone, and every obstacle
   sits in a ring of 5-12 grass tufts and 2-4 pebbles (`foot` and `top` before-shots). After: nothing stands on the
   floor but the obstacles; the nooks keep to the cliffs' feet (|x| >= 95.3); an obstacle gets one patch of litter and
   at most one fern or mushroom, a log none.
3. **Muted colour.** Out go the saturated voxel greens, the red-and-white mushrooms (224, 46, 38), the orange fungus
   (215, 125, 55), the orange leaves (saturation up to 0.83), the yellow banner letters and the rainbow odds text. In:
   three deep pine greens, timber browns, grey stone, moss, cream and tan accents, every part at saturation 0.75 or
   less, and the hub's cream signs.
4. **Gentle light and motion.** 14 flickering lanterns (period 0.7) and 14 PointLights become 7 small lamps breathing
   slowly (period 5) and 1 light; 50 leaves become 24 falling needles, the fireflies (10 a second, glowing
   yellow-green) become 5 pale dust motes a second, 3 clouds become 2; the
   campfire's flames go; one thin chimney plume stays. Pines and ferns sway softly (0.02-0.05 rad over 6-7 s).
5. **Hand-built, like the hub.** Blender voxel meshes give way to plain studded parts: the hub's stone pillars,
   lanterns and cloth banners at the gate, its cream boards for the LEVEL sign and the odds, timber builds in the
   plots' manner. No food variants, no gold, no camp props, nothing figurative.
6. **Still the Pine Forest.** Pines everywhere (the wall tops, the trees, the landmarks, the banners' emblem), timber
   everywhere (the beam, the boards, the mine's frame, the cabin, the log piles, the logs' cut ends), roots and shelf
   fungi on the rock, mushrooms and ferns at the cliffs' feet, warm lamps, the mine and the log cabin, the waterfall,
   falling brown needles and dust motes in the light.
7. **Lighter for phones.** About 635 parts instead of about 1,500, no MeshParts or stud Textures, 7 Neon parts, 1 light,
   4 emitters, 1 sound.

## Revision log

- plaza 1 (important, crowding 8-9 per window): `kit.nookSkip = { 2, 5 }` (shared A1; 0-based indexes checked against 4.5's order = section 2's table: spot 2 right -437.5, spot 5 left -542.5); 6 nooks, sequence `Stump, Lantern, Logs, Lantern, Ferns, Stump` (one lantern per wall); FALLS limited to z -480 .. -500 with -490 and -480 first; worst window stated (A2): 7 at nominal positions (z -350 .. -450), 8 only if nook 3's jitter lands above -468, then add 3 to `nookSkip`; sections 1, 2, 3, 7.1, 9.4, 10.2, 11, 13, 14, 15, 16 updated.
- plaza 2 (important, fireflies): after `Plaza.sky` the block restyles the kept emitter as pale dust motes (shared A3: Color (240, 232, 205)-(222, 212, 182), LightEmission 0.2, Size 0.22, Speed 0.15-0.5, Acceleration (0, -0.04, 0), rate 5); `w2 sky` checks LightEmission and colour; 1, 3, 10.1, 16 renamed.
- plaza 3 (minor, pine identity): wall-top `g` now 1.05-1.35 (tall pines 13.9-17.8, under 18); `foot` pass line asks for at least 3 pines at path level and a pine skyline; the report gives the Rock / Log / Tree split.
- plaza 4 (minor, fall colours): `pal.fall` replaced in the block by needle browns (150, 112, 72), (176, 144, 100), (128, 96, 64) (sat 0.43-0.52), still three colours so `fallers` draws the same.
- gameplay 1 (minor, pool offset): text says "within about 3"; new `checkPool` after `Plaza.walls` re-checks the built pool (r + 4 from colliders by `GetPartBoundsInRadius`, r + 9 from eggs) and errors naming the spot; A6 last resort added; `w2 cascade in the middle` range now -476 .. -504.
- gameplay 2 / build 2 (minor, Deco_Pine fill and footing) and shared A5: pine landmark rebuilt with a full-width skirt from 0.6 studs and a 0.92W second tier (8 parts), so `plant` sees W x W, the cover lands outside the skirt, the tip reaches >= 0.91H and every quarter >= 0.5H after planting; Ruling kept for the box corners (a square skirt would read as a hedge); new `w2 look fills` check (A5) for Giant and Landmark looks.
- shared A5 (log pile): one `Moss` block on the top log (13 parts) so the pile reaches >= 0.87 of its box after planting; quarters filled by the middle row.
- gameplay 3 / build 1 (minor, Giant): stump rebuilt (bark d 0.86s to 0.66s, flare 0.88s, a 0.72s shoulder to 0.8s, top discs 0.62s / 0.36s / 0.1s, shelves at radius 0.4s; 10 parts); measured in the tilted Ball frame: ratio about 0.87, reach 0.51s + 0.03 (limit 0.5s + 0.4), shoulder at most 0.07s outside the ball.
- gameplay 4 / build 3 (minor, "trunk is the collider exactly"): reworded in 8.3 (width matches; the collider's top is hidden in the crown, up to 0.57 above the trunk).
- build 4 (minor, `each`): iterates `{ roots.dressing, roots.obstacles, roots.walls, roots.kept }`.
- shared A4: footing rule stated in 8 and 8.7 (Giant uses `c.Size.X` square, its extra returns unread); builder notes updated (cover's `at` is a CFrame; `m.Parent = sf`).
- shared A8: noted that `local kit` is declared first and filled at the end; nothing reads it in its own initializer.
- budgets: dressing 185-189, obstacles 126-150 (cap 194-234), walls unchanged, new about 465, all about 635; Lively 44-52, sway 15-23; block locals 25 (adds `checkPool`; uses `design`).
