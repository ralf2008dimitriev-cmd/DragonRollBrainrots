# Map redesign: design

Date: 2026-10-21. Status: draft for owner approval.

## Intent

The brainrots are now chunky voxel characters (docs/superpowers/specs/2026-10-21-voxel-brainrots-design.md). The
owner wants the map to fit them, and to be tighter: no dead space around the base, the mountain's own sides as the
map's edge, and new obstacles.

## What the owner asked for

- **Plot walls close to the side plots.** The base's left and right walls stand right beside the outermost plots, and
  its front wall right behind them. No empty grass around the base.
- **The mountain's side walls are the map's walls.** No separate outer wall: the canyon cliffs beside the path are
  the edge of the map, and the base walls join straight onto them.
- **Grass on the walls is flat and covers the whole top.** No more row of green bumps: every wall has a flat layer of
  grass over its entire top.
- **Redesign all the obstacles** in the voxel style, matching the brainrots.
- **Stud texture on everything**, like classic Roblox.
- **The running arena moves onto the mountain:** a flat section at the bottom of the path.

## How it fits together (builder's calls, marked as such)

### Layout

- **Base:** the plots stay where they are, six in a row (`build/map.luau` PLOTS, x ±130, z 98–135).
  - The base walls sit about 6 studs outside the outer plots' trims and about 6 studs behind their back edge.
  - The hub stays in the middle of the base.
  - Builder's call: if the hub's shop or mutation machine pokes past the new walls, nudge it inward. Don't shrink it.
- **Arena terrace:** a new flat stretch at the foot of the mountain, between the hub and the start of the slope.
  - It holds the running arena: treadmills in a row across the path width, kiosks in front of them, and the sign.
  - Builder's call on how: move `Config.Map.FootZ` and `FinishZ` further from the hub by the terrace's length (about 100
    studs), so the slope, zones, gates and eggs all shift with them.
  - The finish line stays at the bottom of the slope, uphill of the terrace. Eggs hatch as they cross it and never
    roll into the arena.
- **One wall loop:** the base walls and the canyon cliffs are a single wall, the edge of the map.
  - The terrace and canyon keep the current width (220 around the 120-wide path).
  - The old outer wall section around the base and arena (x −172…310) goes away.
  - Wall heights stay as they are now: 70 around the base, 70 above the path along the mountain.
- **Ground:** one grass floor inside the walls only. Outside stays void.

### Look

- **Wall tops:** a flat grass slab covering each wall's whole top, in that zone's grass colour (green around the
  base), slightly overhanging the cliff faces.
- **Studs:**
  - Every map part (path, walls, ground, hub, arena, plots, signs' frames, gates' frames) gets `SurfaceType.Studs` on
    all six faces, with `Material` Plastic. Studio still draws these; tested.
  - Imported meshes can't use surfaces, so they get a tiling stud `Texture` on their visible faces. That covers the
    Blender props, eggs, hub models and the new obstacles.
  - The texture is one stud tile uploaded as a decal (the robloxstudio `upload_decal` tool).
  - Builder's call: brainrots don't get studs, because their pixel faces must stay readable.
  - Builder's call: ForceField gates, glass and neon keep their materials.
- **Obstacles:** remade in Blender in the brainrot voxel style (`assets/blender/voxel.py`), chunky and colourful,
  coloured per zone. Each kind keeps its gameplay job and its collider:
  - Rock: a single block-out; some become brainrot-world objects, such as a giant meatball or a toppled coffee cup.
  - Log: a fallen voxel log, or a giant baguette.
  - Tree: a voxel tree with a blocky canopy, tinted per zone.
  - RockRow: a band of mixed voxel stones with the same one gap.
  - RollingBoulder: a voxel boulder, or a giant rolling pizza wheel.
  - Builder's call which brainrot-themed variants to use, at most two per kind, mixed in with the plain ones.

## Constraints

- Gameplay doesn't change:
  - obstacle kinds, spacing, damage, gap widths and collider sizes (`Config.Worlds[].Obstacles`, Spacing, Damage)
  - eggs, gates, speed requirements, plots, floors and the treadmill economy
- The full check suite passes: `tools/check.py` edit checks and `tools/playtest.py` playtest checks.
  - Checks that hard-code positions follow the new layout: gate z comes from Config already; adjust any others.
  - `serversize` stays the owner's Max Players setting.
- New imports go through the existing Blender → Import 3D route: osascript clicks, with the Mac unlocked.
- Part count stays reasonable. Collapse decorative chunks where possible; the cliff walls today are about 1,900 parts.

## Goals

1. A base that ends right at the plots, and one wall around the whole map that is the mountain's sides.
2. Flat grass over every wall top.
3. The running arena on a flat terrace at the foot of the mountain.
4. Every obstacle in the voxel style, with some brainrot-themed variants.
5. Studs on every map surface.

## Non-goals

- New obstacle kinds, new zones or new gameplay.
- Redesigning the plots themselves, the hub layout, the eggs or the brainrots.
- Publishing.

## Anti-goals

- Players able to climb or fall out of the map.
- Eggs rolling into the arena, or obstacles that hit harder or block more than today.
- A map so busy with studs and colour that the brainrots stop standing out.

## Left to the builder

- Exact wall offsets, terrace length and arena placement on it.
- The stud texture image, and which faces of meshes get it.
- Obstacle voxel designs and themed variants.
- Whether the cliffs keep their chunky stacked look (with flat tops) or become straight voxel walls. Keep the
  current chunky look unless it fights the flat grass top.
