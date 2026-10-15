# Redesign Dragon Roll Brainrots in the style of the reference video, keeping every mechanic

You are working on my Roblox game "Dragon Roll Brainrots" in ~/RobloxProjects/DragonRollBrainrots, with Roblox Studio open and the Studio MCP connected. Make the game look and feel like the reference game described below. Change only how things look and are presented. Every gameplay mechanic, number and saved-data format must stay exactly as it is.

## How this project works
- Files on disk are the source of truth. `src/` mirrors the Studio services.
- `build/map.luau` builds the whole map in edit mode: a mountain with 5 world plateaus, the roll track and obstacles, the hub and 8 plots.
- `build/brainrots.luau` builds the brainrot models into ReplicatedStorage.Brainrots.
- `build/selftest.luau` checks odds, luck, pity and the map math.
- Push scripts with `python3 tools/push.py <files>`. With no arguments it pushes everything in `src/`.
- Run an edit-mode build script with `python3 tools/push.py build/map.luau`. This deletes workspace.Map and workspace.Plots and builds them again.
- Run the self-test with `python3 tools/push.py build/selftest.luau`. It must return PASS.
- Studio quirks:
  - Stop a playtest with `game:GetService("StudioTestService"):EndTest()` on the server target. stop_playtest often does not stop it.
  - Keep execute_luau calls short. Long ones get re-run.
  - Client errors reach you only through the DevLog relay in the server log.
  - ServerStorage.DevHook (Studio only) can give, pick up and roll for testing.

## The reference
The reference is a TikTok of another creator's Roblox game: ~/Downloads/v12044gd0000daui68vog65pla5ujks0.mp4. There are 12 stills in `reference/video/`. Look at all of them before you design anything:
- ref01: level 1 arch and banner; the HUD with BASE and SHOPS buttons and round icon buttons at the top right; an item billboard; butterflies.
- ref02: level 2 banner, grandstands with a crowd, floodlights.
- ref03: a banner font that fits its theme (gold Roman serif for a Colosseum level).
- ref04 and ref05: the fire level arch, its red and orange lighting, three item billboards.
- ref06: the heaven level.
- ref07: the ice level banner (thin icy font, snowflake).
- ref08: a level banner with several item billboards.
- ref09: a leaderboard podium with statues and "YOUR NAME HERE? #2 spot is open!" placeholders.
- ref10: items on glowing pads, and a decorated floor (a clock face).
- ref11 and ref12: a neon space level and a black-and-green grid level.

Copy these qualities. Do not copy its names, text or items.
1. Arches: each level starts with a huge arch over the path. The arch has glowing neon trim and a dark, see-through banner panel. The panel shows a small "LEVEL N" above a big level name, in a font and color that fit the theme.
2. Stadiums: each level is a stadium. It has:
   - grandstands packed with a colorful blocky crowd;
   - floodlight towers and light beams into the sky;
   - field lines and a center circle on the ground;
   - themed props and ambient particles (butterflies, snow, embers, sparkles).
3. Lighting mood: each level has its own strong color mood. The mood switches as soon as you pass the arch.
4. Item display: items stand on round pads with a neon ring. Above each item is a 3-line billboard:
   - the RARITY in its rarity color, in capitals with a thick outline;
   - the name in white;
   - the income as "$X/s" in bright green.
   The values clearly grow from level to level.
5. HUD: two chunky pill buttons at the top center: BASE (green) and SHOPS (blue). They have thick dark outlines, white outlined text and a slight gradient. Round icon buttons with short captions sit at the top right. The rest of the screen stays clean.
6. Overall feel: bouncy, saturated, and thick outlines on everything.

## How it maps onto my game
Keep my 5 worlds, with their names, order, eggs and speed gates. Give each one a level identity:
- LEVEL 1 · GRASSY BASE: a sunny football pitch with white field lines and a center circle, low stands, a cyan and green neon arch, butterflies.
- LEVEL 2 · PINE FOREST: wooden stands, lantern floodlights, a log arch with green neon, warm evening light, fireflies.
- LEVEL 3 · FROZEN CLIFFS: an ice arch, a snowflake on the banner, a thin icy font, falling snow, a white and blue mood.
- LEVEL 4 · VOLCANO RIDGE: basalt stands, glowing lava cracks, embers, a deep red and orange mood.
- LEVEL 5 · SKY PEAK: a white-and-gold marble arch, clouds, golden light beams, a soft heavenly mood.

Specific changes:
- Arches:
  - Each arch frames the existing speed gate at the top of its ramp. It must be readable from the ramp below.
  - Keep the Gate part, its tag and its attributes. The open/closed logic and the "Need X Speed" / "unlocked" text in Movement.client.lua must keep working. You may restyle the gate colors.
  - World 1 has no gate, but it still gets an arch.
  - The arch banner replaces the wooden world sign.
- Egg pedestal: make it the hero item. Give it a glowing pad and a ring in the rarity color. Its billboard shows the egg name, then the existing odds lines in rarity colors.
- Showcase pads (display only):
  - On each plateau, add one pad for each rarity that world's egg can hatch.
  - Clone the first brainrot of that rarity from ReplicatedStorage.Brainrots and anchor it.
  - Its billboard shows the RARITY, the name, "$X/s" from Config, and the chance %.
  - No prompts and no collisions.
  - Keep the pads clear of the egg pedestal, the START ROLL pad, the stairs and the track.
- Plot brainrots: change the billboard in Plots.lua `label()` to the 3-line style. Secret keeps its rainbow gradient. Keep the mutation line. Occupied slots get a glowing ring in the rarity color.
- Finish line: a big stadium arch with a "FINISH" banner. Add a client-side confetti burst when an egg hatches, hooked into the hatch reveal in Roll.client.lua.
- Hub: use the same bright stadium style for the shop, the mutation machine and the mountain entrance. Keep their tags and prompts.
- Numbers: `Util.Money` already formats values like $1.2K, so use it.

## Do not change
- Gameplay values: no existing value in Config.lua changes. That covers odds, incomes, prices, speeds, HP, damage, luck, pity, slots, treadmills and mutations. You may add visual-only data, such as a theme table per world.
- Gameplay code: Rolling, Economy, Mutations, Obstacles and Data stay as they are. Plots.lua stays as it is, except for the billboard and the slot-ring visuals.
- Saves: `Config.DataStoreName` and the shape of the saved data.
- What the scripts rely on in the map:
  - The Config.Map geometry: plateaus, ramps, stairs, track, finish line and run-out.
  - These CollectionService tags: Gate, EggPedestal, StartPad, Obstacle, TrackFloor, TrackWall, Treadmill, ShopStand, MutationMachine, MachineCore, MachineRing, Spinner, Swinger and Slider.
  - Their attributes:
    - Gate: MinSpeed, World, and a SurfaceGui holding a TextLabel named "Label".
    - EggPedestal and StartPad: World.
    - MachineRing: BaseCF.
  - The spawn points Track/Spawns/World1 to World5.
  - Each plot's structure: Floor as the PrimaryPart, Sign, Slots, TreadmillSpots, Spawn, Brainrots and Treadmills.
- The track:
  - Add no parts inside the track walls, on the walking ramps or on the stairs.
  - Put no stands between a plateau and the track.
  - Any decoration near the track has CanCollide, CanTouch and CanQuery set to false, so the egg physics and raycasts behave exactly as before.
- No new mechanics: no stealing, boosts, daily rewards, new currencies, Robux purchases or new progression.
- Don't bring back the removed intro or the dragon.
- Don't copy the reference game's names, item names or text.

## Performance and devices
- Build crowds from rows of colored blocks, not character models.
- Keep each level's added decoration under about 300 parts.
- Use Beams, ParticleEmitters and lights in moderation.
- Keep FredokaOne as the HUD font. Level banners may use other built-in fonts that fit their theme, but check that each Enum.Font name exists.
- The HUD must work on a phone-sized screen without overlapping the Roblox top bar, the jump button or the thumbstick.

## Work in phases
After each phase:
1. Push your changes.
2. Run the self-test. It must return PASS.
3. Do a short playtest.
4. Take a screenshot.
5. List the files you changed.
6. Stop and wait for my OK.

The phases:

0. Safety first. The project has no version control yet.
   - Run `git init` and commit everything with the message "before redesign".
   - Remind me to save a copy of the place in Studio before you rebuild the map.
   - Read Config.lua, build/map.luau, Movement.client.lua, Hud.client.lua, UIKit.lua, Plots.lua and Roll.client.lua.
   - Then go straight on to phase 1.
1. Level arches, banners and stadium dressing, in build/map.luau.
2. Per-level lighting.
   - Write a client script that finds the current level from the camera focus, so it also works during a roll.
   - Move `worldAt()` from Hud.client.lua into Util, so there is only one copy.
   - Tween Lighting (ColorCorrection, Bloom, Atmosphere, the sky and the time of day) to that level's mood.
   - The hub and the plots get a bright default mood.
3. Item presentation: the egg hero pad, the showcase pads, the plot billboards and slot rings, the finish arch and the hatch confetti.
4. HUD, in UIKit.lua and Hud.client.lua. Extend the existing UIKit builders (gradient, thicker outline, bounce) instead of adding a second UI system.
   - Add BASE and SHOPS pill buttons at the top center.
     - BASE teleports you to your plot's Spawn. Use the player's Plot attribute.
     - Refuse BASE with a toast while you carry an egg (CarryingEgg attribute) or while your egg ball exists.
     - SHOPS opens the existing Shop panel.
   - Add round icon buttons with captions at the top right, for Inventory and Settings.
   - Restyle the stat pills, panels and toasts.
   - Move the carrying-egg hint below the new buttons.
5. Optional. Ask me before you start this phase. Add a podium in the hub for the top 3 players by income per second.
   - Use a separate OrderedDataStore, written inside a pcall during autosave, so it can never affect the main save.
   - Empty spots show statues with "YOUR NAME HERE? #N spot is open!".

## Done means
- The self-test returns PASS.
- There are no errors in the server output or in the DevLog relay.
- The full loop works in a playtest:
  1. Train on a treadmill.
  2. The gate opens at the right Speed.
  3. Grab an egg and press START ROLL.
  4. Obstacles still damage the egg.
  5. Cross the finish line and hatch.
  6. The brainrot appears on your plot with the right income.
  7. Buy something in the shop.
  8. Spin the mutation machine.
- You have taken screenshots of every level arch, one plateau with showcase pads, a plot and the HUD.
- You have listed every file you changed.
