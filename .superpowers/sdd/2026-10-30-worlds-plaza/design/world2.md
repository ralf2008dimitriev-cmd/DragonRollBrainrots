IN PROGRESS (not yet critiqued; do not build from this yet)

# World 2, Pine Forest, in the Plaza way

Status: first draft, all sections written (2026-11-05). Builds on `design/shared.md` (FINAL); every section number
written as "shared 4.8" points there. Line numbers are today's `build/map.luau` (2,407 lines) and `build/mapcheck.luau`
(1,213 lines).

## 0. How to use this doc

The Mac builds world 2 from shared.md plus this doc, in the order of shared 9.2. This doc only decides what shared.md
leaves to a world:

- the world 2 block in PLAZA AREAS (shared 3.4, 4.1): its palette additions, its `kit` and `Plaza.build[2]`, written out
  in full as code in section 11 (one `do ... end` block, 21 locals of its own, under the 40 of shared 3.4);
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
`placeProp`, `plazaBoard`, `puff` or `smoke` (the last two are old LIFE and WALL DESIGN locals that the cleanup deletes);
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
| voxel stumps, log piles, red-and-white mushrooms on the floor at x +-86..89 (inside the roll zone) | 8 small nooks at the foot of the cliffs (|x| >= 95.3): a stump, a log stack, ferns, cream and tan mushrooms, two with a lantern |
| 14 lantern posts on the cliff faces, Neon, 14 PointLights (range 18) | 2 nook lanterns, the mine lamp, the cabin window: 4 small warm glows, 1 PointLight (range 10) |
| a campfire on the wall top (flames, smoke, Fire sound) | removed: camp theming (spec anti-goal); the cabin's chimney smoke is the one plume left |
| Roots on the walls every 22 studs (20-46 long, ~26 strands of ~12 parts) and 15 floating ledges with orange fungus | one short root (3-5 segments) with two cream and tan shelf fungi every 48 studs per wall; no ledges |
| 2 waterfalls (one per wall) | 1 waterfall (Water style, muted blue), its rim lying flat |
| 8 wall builds (4 mine entrances, 4 log cabins) with gold ore, a "MINE" board, Neon windows | 2 builds: one timber mine entrance on the ground (left wall), one log cabin on a deck up the face (right wall) |
| LEVEL sign: a 230-long log beam, a dark 90 x 16 banner in yellow LuckiestGuy, moss balls on the beam | the shared Plaza sign: cream board with walnut letters and a red dash, on world 2's timber |
| odds board: dark board, emoji, rarity-coloured text | the shared cream odds board on two timber posts with a lamp |
| gate: a bare ForceField | two stone pillars with lanterns and two green cloth banners with a cream pine |
| fireflies at rate 10, 3 sky clouds, 50 falling leaves (orange, saturation up to 0.83) | glowing specks at rate 5 (the frozen `Fireflies` emitter settings), 2 clouds, 24 leaves in muted autumn colours |
| Blender obstacle looks, incl. `Rock_Meatball`, `Rock_CoffeeCup`, `Log_Baguette`; 2-4 pebbles per rock; 5-12 tufts round every obstacle | hand-built mossy stones, logs with cut ends, tiered pines, a giant stump, a log-pile landmark; one footing patch and one fern or mushroom per standing obstacle; nothing at logs; no pebbles |

Palette in one line: deep and mid pine greens (58, 110, 72) / (74, 128, 84) / (46, 92, 60), timber browns (150, 100, 62) and
(96, 64, 40), cut wood (196, 160, 110), moss (96, 140, 80), grey stone (128, 124, 112), cream and tan accents
(236, 220, 170) / (214, 160, 110), and one warm lamp colour (255, 226, 170). The floor (50, 135, 65), the cliffs and the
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
| -367.5, -437.5, -507.5, -577.5 (each +-6) | `Nook` spots 0, 2, 4, 6 (section 7.1) | right, ground point x 99 | <= 9 |
| -402.5, -472.5, -542.5, -612.5 (each +-6) | `Nook` spots 1, 3, 5, 7 | left, ground point x -99 | <= 9 |
| -437.5 (the spot search moves it up to 12) | `WallBuild` MineEntrance (section 9.5) | left, on the ground | 0 .. 12 over the slope |
| picked at build time, -450 .. -500 (right) | the `Cascade` (section 9.4) | right (left only as a fallback) | wall top to pool |
| -542.5 (+-12) | `WallBuild` LogCabin (section 9.6) | right, up the face | 41 .. 52 over the slope |
| every 48 +- 15% | `Root` features (section 9.3) | both walls | 42 .. 70 over the slope |

Why these spots. Same-side nooks are 70 studs apart (they alternate sides every 35), so each build sits midway between
two of them: then even after the nook jitter (+-6) and the build's spot search (+-12) a nook keeps at least 17 studs
from the build's centre, more than the W/2 + 4 (12 and 14) that would push it away (shared 4.5). The ground build is in
the zone's downhill half and the face build in its uphill half, on opposite walls (shared 4.9); the ground build keeps
69.5 studs from the odds board (needs W/2 + 9 = 17) and 87.5 from the gate (needs W/2 + 6 = 14). The cascade shares the
right wall with the face build: every cascade spot on the right list is at least 30.5 studs from the face build's
nearest spot (-530.5; `avoid` needs W/2 + 14 = 24) and at least 35.5 from anything on the left. The right wall then
carries the fall and the cabin, the left wall the odds board and the mine: two pieces on each wall, and the `wall` view
(it looks at the right wall from z -460) shows the fall, the cabin and the roots.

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
| `fall` | { (196, 122, 66), (214, 172, 98), (160, 88, 60) } | the 24 falling leaves |

World-only keys, added by the world 2 block itself as its first lines (shared 5.2 allows a world to add keys; Task 0's
table stays byte for byte). Saturations checked: 0.54, 0.49, 0.26, 0.10, 0.51, all under `plaza palette`'s 0.75.

```lua
local pal = Plaza.palette[2]
pal.barkDk = C(78, 54, 36)   -- the giant stump's root flare
pal.ring = C(172, 136, 88)   -- growth ring on cut wood
pal.shaft = C(38, 32, 28)    -- the dark of the mine's mouth
pal.iron = C(84, 80, 76)     -- the ore cart
pal.clay = C(170, 112, 84)   -- the flower pot on the cabin deck
```

The kit (shared 4.1), with what each field is and where it is specified:

| field | value | section |
|---|---|---|
| `pal` | `Plaza.palette[2]` (with the keys above) | 3 |
| `emblem(gui)` | a cream pine of three stacked diamonds and a trunk | 5 |
| `nook(at, side, rd, rl)` | one of four nooks, in a fixed order | 7.1 |
| `wallTop(at, side, rd, rl)` | a tall and a small tiered pine | 7.2 |
| `feature(on, d, g, top, rw, rl)` | a short root with two shelf fungi | 9.3 |
| `Rock`, `Log`, `Tree`, `Giant`, `Landmark` | the five kinds in zone 2 (no `RollingBoulder`, no `IceBlock`) | 8 |
| `cover(at, ro)` | one fern (2 parts) or one mushroom (2 parts) | 8.7 |
| `coverCount` | 1 | 8.7 |
| `cascade` | `{ side = 1, z = -470, style = "Water", water = pal.water, rim = pal.rim }`; side and z are set at build time by `fallSpot` | 9.4 |
| `builds` | MineEntrance (left, z -437.5, W 16, H 11, up 0, out 3) and LogCabin (right, z -542.5, W 20, H 10, up 41, out 6) | 9.5, 9.6 |
| `rate` | 5 (the shared Fireflies rate 6, minus a sixth; shared 4.6 allows +-50%) | 10 |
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
Eight spots, four per wall (section 2). `kit.nook(at, side, rd, rl)` builds the next nook of this fixed sequence (a
counter in the block, reset each build; a dropped spot just takes nothing, so the later ones shift by one):

`Stump, Lantern, Logs, Ferns, Lantern, Logs, Ferns, Stump`

With no spot dropped that is: spot 0 (right, -367.5 then moved to about -379.5 by the gate rule) Stump, 1 (left, -402.5)
Lantern, 2 (right, -437.5) Logs, 3 (left, -472.5) Ferns, 4 (right, -507.5) Lantern, 5 (left, -542.5) Logs, 6 (right,
-577.5) Ferns, 7 (left, -612.5 then about -600.5) Stump. So at most two lanterns, one on each wall.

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
this order: `g = rd:NextNumber(0.9, 1.2)` (the tall pine), `q = rd:NextNumber(0.85, 1.1)` (the small one). Every part is
an upright disc made with `Plaza.disc(deco, props, r, h, x, top, z)` (world-aligned, top at `top`):

| Part | r | h | top | x, z | colour |
|---|---|---|---|---|---|
| `Trunk` | 0.65g | 3.2g | p.Y + 3.0g | p.X, p.Z | `pal.bark` |
| `Tier` | 3.6g | 2.6g | p.Y + 5.4g | p.X, p.Z | `pal.leaf3` |
| `Tier` | 2.8g | 2.5g | p.Y + 7.6g | p.X, p.Z | `pal.leaf` |
| `Tier` | 2.0g | 2.4g | p.Y + 9.7g | p.X, p.Z | `pal.leaf2` |
| `Tier` | 1.25g | 2.2g | p.Y + 11.6g | p.X, p.Z | `pal.leaf` |
| `Tip` | 0.5g | 1.8g | p.Y + 13.2g | p.X, p.Z | `pal.leaf2` |
| `Trunk` | 0.45q | 2.2q | p.Y + 2.0q | p.X + side x 3, p.Z - 4.5 | `pal.bark` |
| `Tier` | 2.4q | 1.9q | p.Y + 3.7q | p.X + side x 3, p.Z - 4.5 | `pal.leaf3` |
| `Tier` | 1.7q | 1.8q | p.Y + 5.2q | p.X + side x 3, p.Z - 4.5 | `pal.leaf` |
| `Tier` | 1.0q | 1.7q | p.Y + 6.6q | p.X + side x 3, p.Z - 4.5 | `pal.leaf2` |

10 parts, 11.9 to 15.8 tall (shared: 8-18); centres at |x| 101-108 (shared: 99-109.5). One Model `WallTop`, WorldPivot
`CFrame.new(p)` (so `plaza nooks and wall tops` finds it on the grass), in `World2`, and
`lively(WallTop, "Sway", 0.03, 7, { Pivot = CFrame.new(p) }, rl)`: the tall pine rocks from its own foot, the small one
with it. The lowest tier is 2.8g over the grass, so the trunks show under the skirts, as a pine's do.

The tiered pine is world 2's one tree shape: wall tops, tree obstacles (8.3) and pine landmarks (8.5) are all stacked
discs of decreasing width in the three pine greens, darkest at the bottom, on a bark trunk.

## 8. Obstacle looks, footing and cover

(pending)

## 9. The canyon walls: feature, strata, ledges, wall grass, cascade, the two builds

(pending)

## 10. Particles, sky clouds, fallers, motion, glow and sounds

(pending)

## 11. The builder: Plaza.build[2] in full

(pending)

## 12. What is removed (by name)

(pending)

## 13. The BasePart budget

(pending)

## 14. The new mapcheck lines (WORLD[2])

(pending)

## 15. The screenshots that prove it

(pending)

## 16. Why it is calmer than before

(pending)
