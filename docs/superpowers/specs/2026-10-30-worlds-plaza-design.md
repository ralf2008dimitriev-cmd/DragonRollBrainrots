# Worlds, walls and eggs in the Plaza way: the decided design

Date: 2026-11-05. Plan: `docs/superpowers/plans/2026-10-30-worlds-plaza.md`. Ledger: `.superpowers/sdd/2026-10-30-worlds-plaza/progress.md`.
This is the short version. The full designs, with every size, colour and line of code, are in
`.superpowers/sdd/2026-10-30-worlds-plaza/design/`: `shared.md` (the framework, FINAL, amendments A1-A10), `world1.md` ...
`world5.md`, `eggs.md` (FINAL); the reasoning is in `design/critiques/`. Where this summary and a design doc differ,
the design doc wins. The parent spec, with the owner's rules and anti-goals, is
`docs/superpowers/specs/2026-10-29-map-plaza-design.md`.

## What the owner asked
Remake the whole map "in the plaza way", like the rebuilt hub: calm, natural, uncrowded; fewer, well-made pieces built
by hand from plain parts; open ground; gentle movement; a muted palette per area; cream sign boards with walnut
letters and a short red dash. No creatures of any kind. Nothing where players walk or eggs roll. No gameplay change.
Light enough for phones. One area at a time, with screenshots to the owner after each area.

## How it is built (all areas)
- **One switch:** `Config.Map.PlazaAreas[0..5]` (0 = the base's walls, 1-5 = the worlds). The old map code still runs for
  every area, so every random stream, collider, egg spot and cliff is exactly what it was. A new section of
  `build/map.luau`, PLAZA AREAS, then strips the old looks of each switched area and builds its Plaza look from the
  area's own random streams (`Plaza.rng(k, 1..4)`). The cleanup task deletes the old code and the switch at the end.
- **Decoration only:** every new part is non-colliding, untouchable and unqueryable, carries no gameplay tag, and stays
  out of the roll zone (|x| <= 95, 0.6-30 studs above the slope), out of 15 studs either side of every gate, the bottom
  45 studs of world 1 and 4 studs round every egg. Proof: the 9-line fingerprint (path, gates, colliders, eggs, walls,
  hub, plots, every solid part, every gameplay tag) equals its baseline after every step.
- **Every world gets the same set of pieces**, each built by a shared helper and dressed by the world's kit:
  - a LEVEL sign: a timber beam (216 long) on two stone pads on the wall tops, a 60 x 13 cream-faced board hanging on two
    ropes, swinging 1 degree (11 parts);
  - an egg-odds board on the left wall: timber board on two posts with a small lamp, rarity colours moved to dots
    (7 parts);
  - at each speed gate (worlds 2-5): two stone pillars with lanterns and two cloth banners with a cream plant, flake,
    flame or star emblem (18 parts). World 1 instead gets a quiet finish: the white Neon finish strip becomes stone,
    with two low kerbs and two flat lamps set in plates (6 parts);
  - 8 small nooks at the foot of the cliffs (some skipped where they would face a wall build) and 6 wall-top pieces;
  - hand-built obstacle looks sized from their colliders (the Blender looks and their food variants go), one footing
    slab and 0-2 small cover pieces per standing obstacle, none at logs, a flat track under each sweeper;
  - on the walls: the strata kept; one small feature every 48 studs (was every 18-40); floating ledges gone; one cascade
    per area (was two) with its rim stones lowered flat; two wall builds per area (was eight), one on the ground, one up
    the face;
  - thinner particles, two sky clouds (was three), 24 fallers (was 50) where the world has them.
- **Budgets per area:** dressing <= 260 parts, walls <= 240 (310 at the summit, 130 for the base's walls), obstacles by a
  per-collider cap; about 450-600 new parts per world where today there are about 1,100-1,700. Phone limits: Neon <= 24
  (small lamps only), Glass <= 40, at most 2 soft PointLights, 4 ParticleEmitters, 60 movers, 2-12 glows, no MeshParts,
  Decals or Textures, no sounds but the cascade's.
- **Palettes:** `Config.Themes` (floor, soil, wall grass, cliffs) does not change; new pieces use `Plaza.palette[k]`
  (shared.md 5.2), every colour at most 0.75 saturation. World 1 and the base's walls wear the hub's own colours.

## Area 0: the base's walls
Built: the same ivy strand as world 1 (at most 9 parts, white and pink blossoms) every 48 studs on the base's three
walls, about 10 strands, about 90 parts. Removed: about 30 vine strands and about 15 floating ledges. Kept: cliffs,
grass, strata, the hub's sky clouds and petals. Palette: the hub's `PZ`.

## World 1: Grassy Base (grass and flowers)
Built: the LEVEL board "LEVEL 1 / GRASSY BASE / WALK UP · ROLL DOWN"; the stone finish (kerbs, flat lamps); the odds
board (BASIC EGG); 4 flower-bank nooks (right) and 4 split-rail fence nooks with a brown mushroom (left); 6 wall tops
(round trees and one small windmill whose sails turn once every 24 s); ivy with blossoms on the walls; one waterfall
(right wall, z -245, or left z -200 if an egg is in the way); a `HillDoor` (round door in a grassy bank, right wall,
z -180) and a `Balcony` (timber balcony and white cottage, left wall, 42 up); looks: field stones with moss, logs with
cut ends, stout round-crowned trees, a round clipped topiary (giant), clipped hedges and rail fences (landmarks); one
flowering tuft per standing obstacle; pollen at rate 4; 24 petals. Removed: the old sign and its vines, the old odds
board, about 50 Blender props (incl. the big red-and-white windmill and red mushrooms), about 35 vine strands,
17 ledges, one of two waterfalls, 8 builds, pebbles, the old footing and cover, 26 fallers. Palette: the hub's.
Budget: about 470 new parts (dressing about 195, obstacles about 103, walls about 173).

## World 2: Pine Forest (pines and timber)
Built: the shared sign ("50 SPEED"), gate pillars with green banners and a cream pine; 6 nooks (stump, lantern, log
stack, ferns; the two spots facing the builds skipped); 6 wall-top pairs of tiered pines; looks: mossy granite
stones, logs with cut ends, tiered pines that sway, a giant stump, big pine and log-pile landmarks; one fern or
mushroom per standing obstacle; short roots with two shelf fungi on the walls; one waterfall (placed at build time
from a fixed list, right wall z -490 first); a timber `MineEntrance` on the ground (left, z -437.5) and a `LogCabin` on
a deck up the face (right, z -542.5, 41 up, warm window, thin chimney smoke); the firefly emitter restyled as pale dust
motes (rate 5); 24 falling needles in muted browns. Removed: 14 Neon lantern posts with 14 PointLights, the campfire
(camp theming), about 50 Blender props, the root strands and 15 ledges with orange fungus, one waterfall, 8 builds
(gold ore, "MINE" board, Neon windows), pebbles, orange leaves. Palette: pine greens (58, 110, 72) / (74, 128, 84) /
(46, 92, 60), timber (150, 100, 62) / (96, 64, 40), moss, grey stone, cream and tan accents, one warm lamp colour.
Budget: about 465 new parts (dressing about 187, obstacles about 138, walls about 138); 7 Neon, 1 PointLight.

## World 3: Frozen Cliffs (snow and ice)
<!-- SPEC-W3 -->

## World 4: Volcano Ridge (dark rock and a little lava light)
<!-- SPEC-W4 -->

## World 5: Sky Peak (white stone and gold)
Built: the shared sign ("1.50K SPEED") in pale oak; gate pillars with cream star banners; urn and column nooks; three
small floating isles over the wall tops that bob gently (the only bobbing in the map) and three follies; looks: stout
pale trees with sage crowns and white and gold blossoms, fallen marble columns (logs), a cloud bank come to rest
(giant), two star stones with gold medallions, two resting isles and a low cloud bank (landmarks), pale marble
boulders on the sweepers; one small cloud wisp per standing obstacle; marble pilasters high on the cliffs and a
colonnade across the summit's end wall; one pale-gold Water fall (right wall, z -1314; fallback left z -1300) with its
own sound; a `TempleDoor` at the left cliff's foot (z -1252) and a marble `Belvedere` with a dark-gold door up the right
wall (z -1392, 41 up); sparkles at rate 6; no fallers. Removed: the golden wings with Neon halos (creature parts), the
rainbow, the two sky beams, both Neon "light falls", every Neon slab, purple cotton-candy trees, about 50 Blender props,
the gold zigzags, 23 floating gold ledges, six of eight builds, the cloud puffs round every obstacle. Palette: white
stone (242, 238, 228), pale oak, gold (214, 178, 98) / (176, 142, 74), cloud white, sage greens. Budget: about 490 new
parts (dressing about 178, obstacles about 165, walls about 144); 5 Neon (each <= 1.6 studs), no PointLights.

## The eggs
Built (after all five worlds, all 30 eggs at once): five hand-built egg models with the old names, written into
`ReplicatedStorage.Models.Eggs` by a new script `build/eggs.luau`: an ellipsoid body plus 7-10 plain parts each, in the
world's muted colours (Grassy: cream with a green band, blossoms and a sprout; Forest: moss green under a timber acorn
cap; Ice: deep ice blue with a snow cap and white snowflakes; Lava: ash-grey stone with glowing-orange cracks and one
lit ember on the tip; Celestial: white stone with gold bands, sparkles and a finial), at most one small Neon point; a
low two-disc stone spot under each egg; the label as a small Plaza sign (cream panel, walnut name, red dash, a size dot
and "LARGE · +25% LUCK"); the rolling egg look keeps every piece. Unchanged: every egg's spot, turn, size, prompt, tags,
Hover and the rolling. A new fingerprint line `EggSpots` pins the spots before anything changes. Removed: the Blender egg
templates (96 MeshParts and 96 stud Textures), Celestial's halo and wings, the bright outlined label, the fallback ball,
the Blender egg sources. Budget: 348 parts in `Map/Eggs` (288 egg, 60 spot), 12 Neon.

## Calls made without the owner
Decided by the design work and its critics, not asked of the owner; each can be reverted on request:
1. Every Blender obstacle look and decoration is replaced by hand-built parts, including the food variants
   (`Rock_Meatball`, `Rock_CoffeeCup`, `Log_Baguette`, `Boulder_Pizza`), the brainrot joke the Plaza way drops.
2. Removed as creatures or creature parts: world 3's snowman landmark prop (its hitbox is kept, filled with a non-figure
   piece), world 5's golden wings and halos, the Celestial egg's halo and wings, the `FrozenBrainrot` and `DragonSkull`
   wall builds; the `LairGate` loses its dragon-lair theme.
3. Removed as camp/carnival theming or loud: world 2's campfire and its fire sound, world 2's 14 Neon cliff lanterns,
   world 5's rainbow, sky beams and Neon light falls, world 4's lava streams, pools and crust plates on the path.
4. One cascade per area instead of two; world 5's light fall becomes a pale-gold Water fall; world 4 keeps one Lava-style
   fall in a muted lava colour, the one Neon slab left in the map.
5. Two wall builds per area instead of eight; floating wall ledges removed everywhere.
6. World 1's finish line turns from a white Neon strip to stone, with flat lamps instead of bollards (bollards would
   stand in the lane where wall-hugging eggs roll and hatch).
7. World 2's firefly particles become pale dust motes (fireflies read as insects); its falling leaves become muted
   needle browns.
8. Fewer movers: particles thinned (Pollen 4, Fireflies 5-6, Snow 40, Embers 12, Sparkles 6), 2 sky clouds per world,
   24 fallers where a world has them.
9. Area 0 (the base's walls) is restyled too, with world 1's ivy, so the hub-to-world seam reads as one wall.
10. `Config.Themes` is not changed at all (it steers the old random draws and paints the floor and cliffs); new colours
    live only in `Plaza.palette`.
11. At the cleanup, Life's random `Period`/`Phase` values of the hub, plots and eggs and the places of the hub's two sky
    clouds and 16 petals change once (the old dressing stops drawing from the shared life stream). Kind, amplitude and
    period range stay. Accepted as looks only.
12. The eggs' fingerprint line `Eggs` is re-baselined once (new model boxes); the new `EggSpots` line proves the spots,
    turns, sizes and prompts did not move.
13. `serversize.luau` stays a known FAIL in Studio (it reads the published place's Max Players, the owner's setting).
<!-- SPEC-CALLS-34 -->
