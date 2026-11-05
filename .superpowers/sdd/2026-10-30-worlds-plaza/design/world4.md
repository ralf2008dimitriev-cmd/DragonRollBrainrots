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

(pending)

## 4. The kit and the builder (code shape)

(pending)

## 5. LEVEL sign, gate surroundings, odds board

(pending)

## 6. Path-edge nooks and wall tops

(pending)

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
