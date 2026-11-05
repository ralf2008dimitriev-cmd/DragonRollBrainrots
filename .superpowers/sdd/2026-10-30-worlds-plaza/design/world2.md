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
`m, w, d` with `w, d` = what `plant` returned (the look's bottom, for `Plaza.footing`; extra return values are harmless
where they are not read). A crown that sways is a child Model `Crown`, made Lively after `plant`, with its pivot at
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
the trunk). The trunk is the collider exactly, so an egg hits what it sees. The tree stands 13.2 to 20 studs tall.
`lively(Crown, "Sway", 0.025, 6, { Pivot = m:GetPivot() }, rl)`.

### 8.4 Giant (Ball collider s = 14-18): a giant stump, 9 parts
Frame: `foot = CFrame.new((c.CFrame * CFrame.new(0, -0.3 * s, 0)).Position)` (upright, world-aligned). Upright cylinders
centred on the axis unless an offset is given:

| Part | Shape, size | Position (over `foot`) | Colour |
|---|---|---|---|
| `StumpBark` | upright cylinder height 0.9s, d 0.98s | 0 .. 0.9s | `pal.bark` |
| `StumpFlare` | upright cylinder height 0.16s, d 1.04s | 0 .. 0.16s | `pal.barkDk` (78, 54, 36) |
| `StumpTop` | upright cylinder height 0.12, d 0.86s | top 0.06 above the bark's top | `pal.cut` |
| `StumpRing` | upright cylinder height 0.12, d 0.5s | top 0.09 above the bark's top | `pal.ring` (172, 136, 88) |
| `StumpCore` | upright cylinder height 0.12, d 0.14s | top 0.12 above the bark's top | `pal.cut` |
| `Moss` | Ball 0.26s | (-0.3s, 0.88s, 0.22s) | `pal.moss` |
| `Moss` | Ball 0.2s | (0.32s, 0.86s, -0.1s) | `pal.moss` |
| `Shelf` | upright cylinder height 0.3, d 0.16s | radius 0.44s at 120 degrees, height 0.35s | `pal.bloom[1]` |
| `Shelf` | upright cylinder height 0.3, d 0.16s | radius 0.44s at 300 degrees, height 0.55s | `pal.bloom[2]` (214, 160, 110) |

(Angle a puts a shelf at x = 0.44s cos a, z = 0.44s sin a.) The three discs on top step up 0.03 each, so the cut face shows
its rings, like the hub's inlays. Footprint: X and Z spans 1.04s (the flare), ratio 1.08; nothing reaches past 0.52s
(the limit is 0.5s + 0.4, at least 0.522s for s <= 18). After `plant` the top is about 0.8s over the ground point, level
with the collider ball's top (0.79s). Still: a stump does not sway.

### 8.5 Landmark `Deco_Pine` (the collider is a Block 0.92 x the old prop's box, about 0.92s x 1.6s x 0.92s, s = 14-20, any yaw): a big pine, 7 parts
Frame: `foot = c.CFrame * CFrame.new(0, -c.Size.Y / 2, 0)` (the collider's bottom centre, upright, with its yaw). Let
`W = math.min(c.Size.X, c.Size.Z)`, `H = c.Size.Y`. Upright cylinders on the axis:

| Part | d | from .. to (over `foot`) | Colour |
|---|---|---|---|
| `Trunk` | 0.16W | 0 .. 0.14H | `pal.bark` |
| `Crown`/`Tier` | 1.0W | 0.08H .. 0.28H | `pal.leaf3` |
| `Crown`/`Tier` | 0.8W | 0.26H .. 0.45H | `pal.leaf` |
| `Crown`/`Tier` | 0.6W | 0.43H .. 0.61H | `pal.leaf2` |
| `Crown`/`Tier` | 0.42W | 0.59H .. 0.76H | `pal.leaf` |
| `Crown`/`Tier` | 0.25W | 0.74H .. 0.89H | `pal.leaf2` |
| `Crown`/`Tip` | 0.1W | 0.88H .. 0.98H | `pal.leaf` |

The lowest tier starts 0.08H (1.8-2.6 studs) up and spans the whole box, so the invisible box is filled where an egg
meets it. Footprint W x W against `c.Size.X x c.Size.Z`: 0.9-1.0. The collider's bottom is the old prop's planted bottom,
so `plant` moves this look by almost nothing. `lively(Crown, "Sway", 0.02, 7, { Pivot = m:GetPivot() }, rl)` (a big tree
sways less).

### 8.6 Landmark `Deco_LogPile` (the collider is about 0.92s x 0.5s x 0.46s, s = 14-20, any yaw): a stacked log pile, 12 parts
Frame: `foot` as in 8.5. Let `X, Y, Z = c.Size.X, c.Size.Y, c.Size.Z` and `d = (Z + 0.6) / 3` (2.35-3.27). Six logs along
the collider's X in a 3-2-1 stack, each a pair of cylinders at one centre:

- `Bark` Cylinder (X - 0.6) x d x d, `pal.bark`, and `CutEnd` Cylinder (X - 0.3) x 0.8d x 0.8d, `pal.cut` (its ends show
  0.15 past the bark at both ends: the cut faces with a bark rim);
- centres (z, y) over `foot`: bottom row (-d, d/2), (0, d/2), (d, d/2); middle row (-d/2, 1.366d), (d/2, 1.366d);
  top (0, 2.232d).

The stack is 2.73d tall (0.89-0.92 of the box's height) and 3d deep (Z + 0.6, so 0.3 past each side: within the 0.4
limit). Footprint (X - 0.3) x (Z + 0.6) against X x Z: 1.05-1.07. `plant(m)`; still.

### 8.7 Footing and cover
`Plaza.footing(c, 2, kit, ro)` (shared 4.8) lays one `Footing` slab, 0.3 thick, (w + 2.5) x (d + 2.5), turned with the
obstacle, 0.05 over the slope, in `pal.patch` (92, 96, 52) (a patch of needle litter), under every standing obstacle:
Rocks, Trees, the Giant and the 5 Landmarks. A Log gets none. Then `kit.coverCount` = 1 `Cover` piece from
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
`kit.cascade = { side = 1, z = -470, style = "Water", water = pal.water, rim = pal.rim }`; `Plaza.build[2]` overwrites
`side` and `z` with `fallSpot()` before `Plaza.walls` runs. The shared code then calls the old `cascade()` on segment 4
(right) or 6 (left) with `{ Cascade = "Water", CascadeColor = (100, 170, 210), Bands = { rim, rim, rim } }` on the
area's wall stream `rw`, and lowers the 14 `PoolRim` stones flat (shared 4.9). What that builds: a Glass sheet 8-11 wide
(`Transparency` 0.25) from the wall top to the pool, a Glass spout over the lip, 6 `FallStreak`s (240, 250, 255) sliding
down at 22 studs/s (Falls.client), a Glass pool of radius r = 7-8.5 in (72, 138, 206) about 83-88 studs out on its side,
14 flat rim stones in (128, 124, 112), 2 `PoolRipple`s, 5 foam `PoolSplash` balls (245, 252, 255), a `Flow` emitter on
the sheet, a `Mist` emitter on the pool and the `Waterfall` loop sound (Volume 0.7, heard within 140): about 30 parts,
0 Neon, 3 Glass, 2 emitters, 1 sound.

`fallSpot()` (world 2's own picker, in the block, draws nothing): the first entry of

`FALLS = { {1, -470}, {1, -460}, {1, -480}, {1, -450}, {1, -490}, {1, -500}, {-1, -500}, {-1, -510}, {-1, -490}, {-1, -520}, {-1, -530}, {-1, -480} }`

(side, z) for which, with x0 = side x 85.5: no part tagged `Obstacle` has its XZ box (from its eight corners, at its
`BaseCF` for a slider) within 16 studs of (x0, z); no `Slider` has its `RowZ` within 19 studs of z; and no
`EggPedestal` is within 21 studs (XZ) of (x0, z). These are shared 4.9's picking numbers: the pool's centre lands within
2.5 of (x0, z), so the built pool then keeps r + 4 from every collider box, r + 9 from every egg (`plaza cascade` checks
the built pool). If no entry is clear the builder stops with
`error("world 2: no clear spot for the cascade on FALLS (design/world2.md 9.4)")`: never a silent fall in a bad place.

Why this list. The right entries (-450 to -500) are the middle of the zone, at least 30.5 from the cabin's nearest spot
(-530.5) and at least 35.5 from the mine (other wall); the zone's colliders near x 85 are lane 5's at z -501 and -387
(section 2): at -470 even a Log at -501 turned 32 degrees (its box reaches z -490) is 20 away, so -470 fails only if an
egg lies within 21 studs. The left entries are a fallback (-480 to -530: at least 30.5 from the mine's furthest spot,
-449.5; lane 1's giant at -463 blocks the nearer ones). The colliders and eggs are frozen, so the pick is the same every
build; the builder writes the pick in the task report, and the `wall` and `foot` shots show it.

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
  `PARTICLES.Fireflies` settings (tiny warm specks (230, 255, 120) to (255, 220, 90), size 0.3, life 4-7 s, drifting
  0.3-1 studs/s, `LightEmission` 1) at `Rate = kit.rate` = 5 (today 10). Detail.client still cuts it to 0.35x on low
  detail. They read as the forest's glowing specks; nothing figurative is built.
- Two `SkyCloud`s (today 3): at z = -420 +- 15 and -560 +- 15, x in -70..70, 100-125 over the floor; 4-6 white puffs
  each; Drift 15-30 studs over 120 s, `Reach` 1500.
- 24 falling leaves (today 50): `Faller` 0.9 x 0.12 x 0.7 in `pal.fall` (196, 122, 66), (214, 172, 98), (160, 88, 60)
  (saturations 0.66, 0.54, 0.63; the theme's own leaves reach 0.83), over x -90..90, z -625..-355, falling 16-28 studs
  every 8-13 s. The only Plaza parts that drift through the roll zone (no collision, shared 4.7).

### 10.2 Everything that moves in area 2 (Life.client; every Period gets lively's +-15%, every Phase from `rl`)
| What | Motion | Amp | Period | Pivot | Count |
|---|---|---|---|---|---|
| `SignHang` (the LEVEL board) | Swing | rad(1) | 6 | the beam's underside, z -350.5 | 1 |
| `GateBanner` | Swing | 0.12 | 4.5 | the bar's top, z -348.15 | 2 |
| a nook's `Plants` | Sway | 0.05 | 6 | the nook's ground point | 8 (7-8 if a spot drops) |
| `WallTop` (two pines) | Sway | 0.03 | 7 | its ground point | 6 |
| a tree's `Crown` | Sway | 0.025 | 6 | the planted foot | one per Tree collider (0-8) |
| a pine landmark's `Crown` | Sway | 0.02 | 7 | the planted foot | 3 |
| `SkyCloud` | Drift | 15-30 | 120 | - | 2 |
| `Faller` | Fall | 17-29 | 8-13 | - | 24 |
| the cabin chimney's `Smoke` | (a particle puff) | - | - | - | 1 |

Tagged `Lively` in area 2's roots: 46-54 (limit 60). mapcheck's `lively area` for area 2: sway 17-25 plus 1 smoke puff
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
