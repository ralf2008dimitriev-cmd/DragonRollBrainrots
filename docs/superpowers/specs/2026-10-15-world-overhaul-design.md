# World overhaul — design (approved 2026-10-15)

## Why
The owner wants Dragon Roll Brainrots to read as a cheerful cartoon world instead of stadiums on grey rock, with eggs to find around every area and bases that grow upward, while every system that works today keeps working.

## Requests (owner's words, condensed)
1. Platforms: "Remove the platforms between the areas." Clarified: "make it different colored soil for each biome and add grass on top."
2. Style: cartoony. Bright, saturated colours, soft rounded shapes, smooth materials (no realistic textures), cheerful lighting.
3. Plots: smaller. Players upgrade to add floors on top, with a way up to each floor, a clear upgrade button or prompt that shows the cost, and the floor level saved across rejoins.
4. Eggs: different sizes, spread around all the areas, not grouped in one spot.
5. Wall: one big wall around the whole map, including the mountain, so players can't leave. It looks like natural rock cliffs, not a flat block wall.
6. Obstacles: remove all the colourful blocks. Replace the obstacles with natural trees and rocks, still cartoony.
7. Outside the wall: empty void. No baseplate, ground or objects past the wall.

Keep everything that works today: scripts, saving, UI, hatching, mutation machine, treadmills.

## Decisions
Chosen by the owner:
- Obstacles: the roll-track hazards (spinning bars, swinging axes, ice spikes, lava pits) become trees and rows of rocks. Rocks, fallen logs and rolling boulders stay. Same obstacle spacing per world and the same damage rules. The colourful crowd blocks are removed.
- Floors replace slot buying: every floor holds 10 brainrot spots, up to 3 floors (30 spots, the same maximum as today). Old saves keep at least the spots they bought.
- Egg size means luck: bigger eggs are luckier but roll as a bigger ball, which is harder to steer.

Builder's calls, shown to the owner before approval:
- The grey rock body of the mountain becomes soil in each biome's colour, and every walkable top becomes that biome's grass (snow on Frozen Cliffs). Shapes and heights stay exactly the same.
- The side grandstands, crowd blocks, the rock pillars under them and the floodlight towers go. Arches, level banners, pitch lines, props, particles and showcase stands stay.
- Each area gets 6 eggs (2 Small, 2 Medium, 2 Large) of that area's egg type. Small: no luck bonus, ball 8 studs. Medium: +10% luck, ball 10 studs (today's egg). Large: +25% luck, ball 13 studs. The single pedestal goes. START ROLL pads stay.
- Floor 2 costs $500,000 and floor 3 costs $30,000,000, which matches today's total slot costs. Each plot has an upgrade sign with a prompt showing the price, and the shop has an upgrade row.
- The wall is at least 60 studs tall around the hub and plots. Along the mountain it reaches at least 40 studs above the highest walkable surface next to it.
- The Baseplate is deleted and Terrain cleared. The inside of the wall gets its own grass ground.

## Non-goals
- Building the new Figma HUD into the game (separate project).
- New currencies, boosts, stealing or progression.
- Changes to rarity odds, incomes, treadmill prices, the mutation machine, the damage formula or speed-gate requirements.

## Anti-goals
- Anyone losing brainrots, money or spots they bought.
- Breaking hatching, saving or the roll.
- Eggs nobody can reach, floors nobody can get to, or gaps in the wall.
