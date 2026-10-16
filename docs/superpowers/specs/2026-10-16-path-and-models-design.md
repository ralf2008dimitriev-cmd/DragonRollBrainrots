# One path, scattered themed eggs, small plots, running arena, Blender models — design (2026-10-16)

## Owner's requests (verbatim, condensed)
1. Plots: 10 spots per floor "in a row of five vertically"; the whole plot area 75% smaller; 6 plots per map.
2. "Eggs roll down the same path where you walked up"; "make it one straight path up no stops".
3. "Shops for treadmills"; "running is a separate minigame".
4. "ALL OF THE MODELS redone in a more detailed way" — "make models in blender".
5. Remove the rings under eggs; eggs scattered around the different areas; eggs themed per area; eggs half the size of a normal Roblox avatar.
6. Remove the START ROLL button and the stamina bar.

The owner skipped the questions ("start working"), so every interpretation below is the builder's call and is marked as one.

## Decisions (builder's calls)
**Path.** The mountain (slopes, plateaus, stairs) and the separate roll track become one straight path, 60 studs wide, centred on X = 0, climbing at a constant slope from the hub (Z −80, y 0) to the summit (Z −1480, y 300) — the old track's line, so `Util.TrackY` / `TrackFrame` stay valid. No flat stops. It is split into 5 zones of 280 studs (one per world) coloured with that world's grass and soil. Players walk up it and eggs roll down it. Low side walls keep eggs on it. Speed gates stay at zone boundaries (they are progression barriers, not stops); gates collide only on the client of a player who lacks the speed, never on the server, so rolling eggs pass. Each zone keeps an arch with its LEVEL banner and gains a sign with its egg odds. Obstacles stay per zone with the same spacing and damage rules.

**Eggs.** 6 per zone (2 Small, 2 Medium, 2 Large), scattered across the zone at seeded positions clear of obstacles, gates and each other. No pads, no rings. A Medium egg in the world is 2.6 studs tall (half an avatar); Small ×0.8, Large ×1.35. Each world's egg has its own Blender-made design (Grassy: cream with green spots and a sprout; Forest: leafy green; Ice: frosted crystal; Lava: basalt with glowing cracks; Celestial: gold with stars, halo and wings). Eggs never run out and don't block anyone.

**Rolling.** Grabbing an egg starts the roll right there: 3-2-1, then you ride it down the path to the finish line at the bottom. No START ROLL pads, no carrying. The rolling ball keeps its sizes (8/10/13 studs) and wears the same themed egg design, scaled up. Rolling eggs pass through players.

**Plots.** 6 plots, each 30 × 35 studs (25% of the old 60 × 70). Each floor holds 10 spots in two columns of five running front to back. Floors stay 3 (prices unchanged). A ramp on the right strip climbs from the front to floor 2 at the back; a ramp on the left strip climbs from floor 2 at the back to floor 3 at the front. Treadmills leave the plots.

**Running minigame.** A Running Arena in the hub holds one treadmill per tier, each with its own small shop kiosk (prompt to buy; the HUD shop still sells them too). Running on a treadmill you own gives its Speed per second, times a streak bonus that grows from ×1 to ×2 over 20 seconds of continuous running and resets when you step off. There is no sprint or stamina anywhere.

**Models.** Made in Blender (Python-driven, low-poly cartoon, smooth shading), split into named sub-meshes per colour region so the game colours them (mutation tints keep working). Exported as FBX to `assets/`; the owner imports each batch once with Studio's Import 3D (no upload credentials exist on this machine); the builders then use the imported meshes, with the old part-built versions as fallbacks until a batch is imported. Batches: (1) eggs; (2) treadmill, kiosk, mutation machine, trees, rocks, log, boulder; (3) the 21 brainrots, with head/wing/tail meshes rigged to the existing idle-animation joints. Level geometry (path, walls, plots, gates) stays part-built.

## Keep
Saving (`DragonRollBrainrots_v1`, all fields), rarity odds, incomes, mutation machine, damage formula, gate MinSpeed values, floor prices, treadmill prices and stats, hatching, the HUD panels.

## Anti-goals
Anyone losing brainrots, money, floors or treadmills. Eggs nobody can reach. Floors nobody can get to. Rolling eggs stuck on players or gates.
