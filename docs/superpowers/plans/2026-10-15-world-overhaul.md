# World Overhaul Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the stadium-on-grey-rock map into a walled cartoon world with biome soil and grass, natural track obstacles, sized eggs spread around every area, and smaller plots that upgrade upward by floors, without breaking saving, rolling or hatching.

**Architecture:** The map is built entirely by the edit-mode script `build/map.luau`, so every world change is a builder change verified by a new edit-mode checker, `build/mapcheck.luau`. Gameplay changes (egg sizes, floors) put their pure maths in `Util.lua` (checked by `build/selftest.luau`), wire them into the existing server modules, and are verified in a live playtest by `tools/playtest.py`, which runs small server-side check scripts in `build/checks/`.

**Tech Stack:** Roblox Luau. Studio is driven through `tools/push.py`, which talks to the robloxstudio MCP bridge at `localhost:58741`. Python 3 for tooling.

**Spec:** `docs/superpowers/specs/2026-10-15-world-overhaul-design.md`

## Global Constraints

- DataStore name stays `DragonRollBrainrots_v1`. Every old save must load, and keep all brainrots, money and at least the spots it bought.
- These tags and attributes must survive every rebuild:
  - Tags: `Gate` (MinSpeed, World, SurfaceGui with TextLabel `Label`), `EggPedestal` (World), `StartPad` (World), `Obstacle` (Kind), `TrackFloor`, `TrackWall`, `Treadmill`, `ShopStand`, `MutationMachine`, `MachineCore`, `MachineRing` (BaseCF), `Slider`.
  - Spawn points: `Map/Track/Spawns/World1..5`.
  - Plot parts: `Floor` (PrimaryPart), `Sign` (TextLabel `Label`), `Slots/1..30`, `TreadmillSpots/1..6`, `Spawn`, and the `Brainrots` and `Treadmills` folders.
- Unchanged: rarity odds, incomes, treadmill prices and stats, mutation machine, `Rolling.DamageFor`, `Config.Damage`, gate `MinSpeed` values, per-world obstacle `Spacing`.
- Allowed materials for parts under `workspace.Map` and `workspace.Plots`: `SmoothPlastic`, `Neon`, `Glass`, `ForceField` (gates only).
- Decoration (everything under `Map/Stadium` and all wall tufts) has `CanCollide`, `CanTouch` and `CanQuery` all false. Draw decoration randomness from `drng`, never from `rng`.
- Egg sizes:
  - `Small`: Scale 0.8, BallSize 8, Luck 0.
  - `Medium`: Scale 1, BallSize 10, Luck 0.10.
  - `Large`: Scale 1.35, BallSize 13, Luck 0.25.
  - 6 eggs per world: 2 of each size.
- Floors: 10 spots per floor, max 3 floors. Floor 2 costs 500000 and floor 3 costs 30000000.
- Wall: at least 60 studs tall around the hub and plots. Along the mountain, at least 40 studs above the highest walkable surface.
- Void: no `workspace.Baseplate`, `workspace.Terrain:Clear()` called, and nothing outside the wall.
- Studio quirks:
  - Stop a playtest with `game:GetService("StudioTestService"):EndTest("<reason>")`. It needs an argument.
  - Keep every server snippet under ~8 s; long ones get re-run.
  - Studio playtests do not save, because Studio API access is off.

## Review Focus

1. **Old save with 13 slots.** It must load with `Floors = 2` and `Slots = 20`, and brainrots 11–13 must sit on floor-2 pads. Pinned in Task 9 (`Util.FloorsForSlots`) and Task 11 (runtime check).
2. **Someone else's upgrade sign.** Triggering another player's sign must not charge anyone. Pinned in Task 10 (owner check in the runtime check).
3. **Large egg width.** A 13-stud Large egg must fit through every `RockRow` gap, and its jump ray must use its own radius. Pinned in Task 4 (gap ≥ 16 in mapcheck) and Task 7 (ball size and jump radius).
4. **Wall at the top.** A player standing on Sky Peak (y = 300) must not be able to get over the side or back wall. Pinned in Task 5 (wall height samples at the top plateau).
5. **Eggs inside things.** Eggs must not spawn inside trees, rocks or the START ROLL pad, or nobody can grab them. Pinned in Task 8 (overlap and distance checks).

---

## Part 0 — Test harness

### Task 1: Map checker and playtest runner

**Files:**
- Create: `build/mapcheck.luau`
- Create: `build/fingerprint.luau`
- Create: `tools/playtest.py`
- Create: `build/checks/smoke.luau`

**Interfaces:**
- Produces: `build/mapcheck.luau`, an edit-mode script that returns `"PASS"` or the first failing check as `"FAIL <name>: <detail>"`. Later tasks add checks to it.
- Produces: `build/fingerprint.luau`, an edit-mode script that returns one line per folder (`Map/Mountain`, `Map/Track`, `Map/Hub`, `Map/Decor`, `Plots`) as `<name>=<part count>:<sum>`. The sum is over parts of `1.3x + 3.7y + 0.7z + 11.1sx + 13.3sy + 17.7sz`, with every value rounded to 0.01. Comparing the output before and after a rebuild proves the geometry didn't move.
- Produces: `python3 tools/playtest.py <check.luau> [...]`, which:
  - starts a playtest (`start_playtest` mode `play`) and waits up to 30 s for one player;
  - runs each file on the server target, 3 s apart;
  - ends with `EndTest("playtest.py")`;
  - prints each file's return value and exits 1 if any return value starts with `FAIL`.
- Produces: check-file convention. A file in `build/checks/` is a server snippet whose last statement returns `"PASS ..."` or `"FAIL ..."`. It reaches the dev hook through `game.ServerStorage.DevHook` and the player through `game.Players:GetPlayers()[1]`.

- [ ] **Step 1: Write `build/mapcheck.luau` with today's invariants.** Use the selftest pattern: clone `Config` and `Util` into a temp folder. Checks:
  - every tag in Global Constraints has ≥ 1 instance, except `Slider` (≥ 0);
  - all 5 `Map/Track/Spawns/WorldK` exist;
  - every BasePart under `Map/Stadium` has CanCollide, CanTouch and CanQuery off.
- [ ] **Step 2: Run it.** Run `python3 tools/push.py build/mapcheck.luau`. Expected: `PASS`.
- [ ] **Step 3: Write `tools/playtest.py`.** Reuse `call` and `luau` from `tools/push.py`.
- [ ] **Step 4: Write and run a smoke check.** `build/checks/smoke.luau` returns `PASS` when the player has a `Plot` attribute. Run `python3 tools/playtest.py build/checks/smoke.luau`. Expected: `smoke.luau: PASS`, exit 0.
- [ ] **Step 5: Commit.** `git add build/mapcheck.luau build/checks/smoke.luau tools/playtest.py && git commit` (message `test: add map checker and playtest runner`).

---

## Part A — World look

### Task 2: Config for soil, grass, natural obstacles and cheerful moods

**Files:**
- Modify: `src/ReplicatedStorage/Config.lua` (`Config.Worlds[k].Obstacles`, `Config.Themes`, `Config.HubMood`)
- Test: `build/selftest.luau`

**Interfaces:**
- Produces: `Config.Themes[k].Soil` and `Config.Themes[k].Grass` (Color3), used by Tasks 3 and 5.
- Produces: `Config.ObstacleKinds = { "Rock", "Log", "Tree", "RockRow", "RollingBoulder" }`, used by Tasks 4 and 5.

- [ ] **Step 1: Write the failing asserts in selftest.** Every kind in every `Config.Worlds[k].Obstacles` is in `Config.ObstacleKinds`. Every theme has Color3 `Soil` and `Grass`.
- [ ] **Step 2: Run selftest.** Run `python3 tools/push.py src/ReplicatedStorage/Config.lua build/selftest.luau`. Expected: an error mentioning `ObstacleKinds`.
- [ ] **Step 3: Add the values.**
  - Obstacle lists:
    - W1 `{ "Rock", "Log", "Tree" }`
    - W2 `{ "Rock", "Log", "Tree" }`
    - W3 `{ "Rock", "Log", "Tree", "RockRow" }`
    - W4 `{ "Rock", "Log", "Tree", "RockRow", "RollingBoulder" }`
    - W5 `{ "Tree", "RockRow", "RollingBoulder", "Log" }`
  - Soil / Grass (RGB):
    - W1 `(150,100,60)` / `(110,210,80)`
    - W2 `(115,75,45)` / `(60,165,80)`
    - W3 `(120,140,170)` / `(235,245,255)`
    - W4 `(90,50,45)` / `(105,120,55)`
    - W5 `(235,205,150)` / `(175,240,170)`
  - Moods, cheerful pass. In every `Mood` and `HubMood`:
    - `Contrast` ≤ 0.10;
    - `Saturation` ≥ 0.15, except Frozen Cliffs ≥ 0.05;
    - `Brightness` +0.2 from today's value;
    - Volcano `ClockTime` stays 16.4.
- [ ] **Step 4: Run selftest again.** Same command. Expected: `PASS`.
- [ ] **Step 5: Commit** with the message `feat: biome soil/grass colours, natural obstacle lists, cheerful moods`.

### Task 3: Soil-and-grass ground, cartoon materials, stands removed

**Files:**
- Modify: `build/map.luau`, these sections:
  - MOUNTAIN: Slope, Path, Base, Fill, Step, PlateauBody, Plateau and world decor.
  - STADIUM: delete `buildStands`, `buildTowers` and the crowd constants.
  - TRACK: floor, walls and runout.
  - HUB.
- Test: `build/mapcheck.luau`

**Interfaces:**
- Consumes: `Config.Themes[k].Soil`, `.Grass` (Task 2).
- Produces: no new names. The `TrackFloor`/`TrackWall` tags and all part positions and sizes are unchanged.

- [ ] **Step 1: Add the failing checks to mapcheck.**
  - Material: no BasePart under `workspace.Map` uses a material outside the allowed list.
  - Stands gone: no part named `StandRow`, `StandBase`, `StandBack`, `Fan`, `LightPole` or `Floodlight` exists.
  - Mountain colours: in `Mountain/WorldK`, every `Slope` and `Plateau` colour equals `Themes[k].Grass`, and every `Base`, `Fill` and `PlateauBody` colour equals `Themes[k].Soil`.
- [ ] **Step 2: Run mapcheck.** Expected: `FAIL material: …`
- [ ] **Step 3: Implement the restyle.** Keep `rng` draws identical in count and order; only visual properties change.
  - Stairs: SmoothPlastic, soil colour lightened 15%.
  - Pines: the trunk plus three canopy balls replace the three blocks, using the same `h`.
  - Crystals: Glass.
  - Track: floor `(235,205,150)`, walls `(150,125,105)`.
  - Hub and shop: SmoothPlastic in bright colours.
- [ ] **Step 4: Rebuild and check.** Run `python3 tools/push.py build/fingerprint.luau` before the rebuild and keep the output. Then run `python3 tools/push.py src/ReplicatedStorage/Config.lua build/map.luau build/mapcheck.luau build/selftest.luau build/fingerprint.luau`. Expected: map summary, `PASS`, `PASS`, and `Map/Mountain` and `Map/Track` lines identical to the saved output. Screenshot one plateau per world.
- [ ] **Step 5: Commit** with the message `feat: cartoon soil-and-grass ground, remove grandstands`.

### Task 4: Natural track obstacles

**Files:**
- Modify: `build/map.luau` (OBSTACLES `builders`)
- Modify: `src/ServerScriptService/Game/Obstacles.lua` (drop the `Spinner` and `Swinger` loops)
- Test: `build/mapcheck.luau`

**Interfaces:**
- Consumes: `Config.ObstacleKinds` (Task 2).
- Produces: obstacle parts tagged `Obstacle` with `Kind` ∈ `Config.ObstacleKinds`.
  - `RollingBoulder` keeps tag `Slider` and attributes `Moving`, `BaseCF`, `Range`, `Freq`, `Phase`.
  - A `Tree` is a collidable trunk cylinder (diameter 3, height 10, Kind `Tree`) plus canopy balls that are decoration only, with no tag.
  - A `RockRow` is a line of rounded rocks (ball parts, diameter 4.5–5.5) across the track, with one gap ≥ 16 studs wide. Draw the gap's centre X from `rng`, since obstacle layout belongs to `rng`.

- [ ] **Step 1: Add the failing checks to mapcheck.**
  - Every `Obstacle` Kind ∈ `Config.ObstacleKinds`.
  - Zero parts tagged `Spinner` or `Swinger`.
  - In every `RockRow`, the widest clear span between neighbouring rocks, and between a rock and a wall, is ≥ 16 studs.
- [ ] **Step 2: Run mapcheck.** Expected: `FAIL obstacle kind: SpinningBar`.
- [ ] **Step 3: Implement `builders.Tree(z)` and `builders.RockRow(z)`.** Delete `builders.SpinningBar`, `.SwingingAxe`, `.IceSpikes` and `.LavaPit`. Make `Rock`, `Log` and `RollingBoulder` SmoothPlastic in cartoon colours.
- [ ] **Step 4: Rebuild, check and playtest.**
  - Run `python3 tools/push.py src/ServerScriptService/Game/Obstacles.lua build/map.luau build/mapcheck.luau`. Expected: `PASS`.
  - Run `python3 tools/playtest.py build/checks/smoke.luau`. Expected: `PASS` with no server errors.
- [ ] **Step 5: Commit** with the message `feat: natural tree and rock obstacles`.

### Task 5: Cliff wall, inner ground, void outside

**Files:**
- Modify: `build/map.luau`. Add a WALL & GROUND section after HUB, and delete `workspace.Baseplate` at the top of the script.
- Test: `build/mapcheck.luau`

**Interfaces:**
- Produces: tag `MapWall` on every collidable wall chunk, and folder `Map/Wall`.
- Produces: parts named `Ground` in `Map/Ground`, SmoothPlastic, colour `(110,210,80)`, top at y = −0.05.
- Wall loop, as closed XZ polygon points, clockwise: `(-310,196) (310,196) (310,-70) (95,-70) (95,-1505) (-105,-1505) (-105,-70) (-310,-70)`.
- Height rule at a point with Z coordinate `z`: `H(z) = 70` when `z > -70`, otherwise `math.max(70, Util.TrackY(z) + 70)`.

- [ ] **Step 1: Add the failing checks to mapcheck.**
  - `workspace.Baseplate` is nil.
  - Every BasePart under `workspace` (except Terrain, the Camera, `Map/Wall` and `Map/Ground`) has its centre inside the wall polygon.
  - From 12 sample points, a horizontal ray in each of 4 directions hits a `MapWall` part within 400 studs. The samples are the 5 plateau centres at y + 5, the hub at (0,5,85), (-250,5,150), (250,5,150), and 4 points spaced along the track at y = TrackY + 5.
  - At Sky Peak's centre (y 300), a ray toward −Z, +X and −X hits a `MapWall` part whose top is ≥ 340.
- [ ] **Step 2: Run mapcheck.** Expected: `FAIL baseplate: …`
- [ ] **Step 3: Implement `buildWall()`.** This is the algorithm the checks don't determine. Walk each polygon edge in 24-stud steps, and at every step and every vertex place one cliff column:
  - Stack `ceil(H/75)` rock chunks: Part blocks of width 26–34, depth 18–26 and height 70–80.
  - Jitter each chunk's rotation ±8° on all axes, using `drng`.
  - Colour each chunk from the palette `(150,120,95) (130,105,85) (165,135,105) (120,100,90)`.
  - Cap the column with one grass tuft: a decoration ball, colour `(110,210,80)`.
  - Add the `Ground` parts covering the polygon, and call `workspace.Terrain:Clear()`.
- [ ] **Step 4: Rebuild, check and playtest.** Run the Task 4 commands. Expected: `PASS`. Take an aerial screenshot.
- [ ] **Step 5: Commit** with the message `feat: rock-cliff wall around the map, void outside`.

---

## Part B — Sized eggs spread around each area

### Task 6: Egg-size config and maths

**Files:**
- Modify: `src/ReplicatedStorage/Config.lua` (add `Config.EggSizes` and `Config.EggSizeOrder = { "Small", "Medium", "Large" }`)
- Modify: `src/ReplicatedStorage/Util.lua`
- Test: `build/selftest.luau`

**Interfaces:**
- Produces: `Util.EggLuck(size: string?): number`. Returns `Config.EggSizes[size].Luck`, or 0 for nil or an unknown size.
- Produces: `Util.EggBallSize(size: string?): number`. Returns `Config.EggSizes[size].BallSize`, or `Config.Egg.BallSize` for nil or an unknown size.

- [ ] **Step 1: Write the failing asserts in selftest.**
  - `Util.EggLuck("Small") == 0`
  - `Util.EggLuck("Medium") == 0.10`
  - `Util.EggLuck("Large") == 0.25`
  - `Util.EggLuck(nil) == 0`
  - `Util.EggBallSize("Large") == 13`
  - `Util.EggBallSize("Medium") == Config.Egg.BallSize`
  - `Util.EggBallSize("Huge") == 10`
- [ ] **Step 2: Run selftest.** Expected: an error calling a nil `EggLuck`.
- [ ] **Step 3: Implement.** Add `Config.EggSizes` with the Global Constraints values, plus the two functions.
- [ ] **Step 4: Run selftest again.** Expected: `PASS`.
- [ ] **Step 5: Commit** with the message `feat: egg size luck and ball size`.

### Task 7: Size-aware pickup, roll and hatch

**Files:**
- Modify: `src/ServerScriptService/Game/Rolling.lua`: `carrying`, `pickup`, `clearHeldEgg`, `addCracks`, `shatter`, `startRoll`, `finish`, `onJump`, `bindPedestal`, `bindPad`.
- Modify: `src/StarterPlayer/StarterPlayerScripts/Hud.client.lua` (`refreshCarry`)
- Create: `build/checks/eggs.luau`

**Interfaces:**
- Consumes: `Util.EggLuck`, `Util.EggBallSize` (Task 6).
- Produces:
  - `carrying[player]` is `{ World = number, Size = string }`.
  - `Rolling.Pickup(player, world, size?)`.
  - Player attribute `CarryingSize` (string or nil), alongside `CarryingEgg`.
  - Roll state gains `s.r` (ball radius) and `s.size`.
  - The `Hatched` payload gains `Size`.
  - The module-level `R` is removed.
  - Luck at hatch is `Rolling.LuckFor(s.hp) + Util.EggLuck(s.size)`.
  - The held egg is `3 * Scale` studs.
  - The carry hint text is `"🥚 Carrying <Size> <Egg> (+<luck%>% luck) → step on START ROLL"`.

- [ ] **Step 1: Write `build/checks/eggs.luau` (fails today).**
  - `DevHook:Invoke("pickup", p, 1, "Large")`; assert `p:GetAttribute("CarryingSize") == "Large"`.
  - `DevHook:Invoke("roll", p, 1)`; assert the `p.Name.."_Egg"` part's `Size.X == 13`.
- [ ] **Step 2: Run it.** Run `python3 tools/playtest.py build/checks/eggs.luau`. Expected: `FAIL CarryingSize: nil`.
- [ ] **Step 3: Implement the interfaces above.** A DevHook `roll` without a carried egg uses `"Medium"`.
- [ ] **Step 4: Run it again.** Push the two files, then run the playtest command. Expected: `PASS`. Also run `selftest`. Expected: `PASS`.
- [ ] **Step 5: Commit** with the message `feat: egg size changes ball size and hatch luck`.

### Task 8: Eggs spread around each plateau

**Files:**
- Modify: `build/map.luau`. Delete the pedestal block in MOUNTAIN and `buildHeroPad` in STADIUM. Add `buildEggs(k, world)` called from the stadium loop, with eggs in `Map/Eggs/WorldK`.
- Test: `build/mapcheck.luau`

**Interfaces:**
- Consumes: `Config.EggSizes`, `itemPad` (STADIUM).
- Produces: each egg is a Ball part with:
  - a sphere `SpecialMesh` scaled (1, 1.3, 1) and size `4.5 * Scale`;
  - colour `world.EggColor`, SmoothPlastic, anchored;
  - tag `EggPedestal` and attributes `World = k`, `Size`;
  - a `ProximityPrompt` with ActionText `"Grab Egg"`, ObjectText `"<Size> <Egg> (+<luck%>% luck)"`, HoldDuration 0.3 and MaxActivationDistance 10;
  - a billboard showing `<SIZE> <EGG>` and `+<luck%>% LUCK`;
  - an `itemPad` underneath, with ring colour Small `(200,200,200)`, Medium `(80,200,255)` and Large `(255,200,40)`.
- Spots, as `(X, Z − zc)` pairs, where `zc = Util.PlateauCenterZ(k)`:
  - Small: `(-50,-24)` and `(-12,26)`
  - Medium: `(-30,-6)` and `(2,8)`
  - Large: `(-50,24)` and `(-12,-28)`

- [ ] **Step 1: Add the failing checks to mapcheck.**
  - For each world k: exactly 6 `EggPedestal` parts with `World == k`, 2 of each size.
  - Each egg is inside the plateau's XZ bounds.
  - Each egg is ≥ 12 studs (XZ) from that world's `StartPad` centre and ≥ 10 studs from every `ItemPad` under `Map/Stadium/WorldK` (the showcase pads).
  - `workspace:GetPartsInPart(egg)` returns no collidable part other than its own pad.
  - No part named `PedestalBase` or `PedestalEgg` exists, and no `ItemPad` sits within 3 studs of the old pedestal spot `(-45, y1, zc)` (the hero pad is gone).
- [ ] **Step 2: Run mapcheck.** Expected: `FAIL eggs world 1: 1`.
- [ ] **Step 3: Implement `buildEggs`.** Remove the pedestal and hero pad.
- [ ] **Step 4: Rebuild, check and playtest.**
  - Rebuild and run mapcheck. Expected: `PASS`.
  - Run `python3 tools/playtest.py build/checks/eggs.luau`. Expected: `PASS`.
  - Take a screenshot of one plateau.
- [ ] **Step 5: Commit** with the message `feat: six sized eggs spread around each area`.

---

## Part C — Plot floors

### Task 9: Floor config and maths

**Files:**
- Modify: `src/ReplicatedStorage/Config.lua`. Add `Config.Floors = { SlotsPerFloor = 10, Max = 3, Price = { [2] = 500000, [3] = 30000000 } }`. Delete `Config.Slots.BasePrice` and `PriceGrowth`.
- Modify: `src/ReplicatedStorage/Util.lua`. Delete `Util.SlotPrice`.
- Test: `build/selftest.luau`. Replace the `slot price` assert.

**Interfaces:**
- Produces: `Util.FloorPrice(floor: number): number?`
- Produces: `Util.FloorsForSlots(slots: number?): number`. This is `math.clamp(math.ceil((slots or 10) / 10), 1, Config.Floors.Max)`.

- [ ] **Step 1: Write the failing asserts in selftest.**
  - `FloorPrice(2) == 500000`
  - `FloorPrice(3) == 30000000`
  - `FloorPrice(4) == nil`
  - `FloorsForSlots(10) == 1`
  - `FloorsForSlots(11) == 2`
  - `FloorsForSlots(13) == 2`
  - `FloorsForSlots(20) == 2`
  - `FloorsForSlots(21) == 3`
  - `FloorsForSlots(30) == 3`
  - `FloorsForSlots(nil) == 1`
  - `Config.Floors.Max * Config.Floors.SlotsPerFloor == Config.Slots.Max`
- [ ] **Step 2: Run selftest.** Expected: an error calling a nil `FloorPrice`.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run selftest again.** Expected: `PASS`. Then grep `SlotPrice` across `src` and `build`. Expected: matches only in `Hud.client.lua` and `Economy.lua`, which Tasks 10 and 11 replace.
- [ ] **Step 5: Commit** with the message `feat: plot floor prices and slot migration maths`.

### Task 10: Saved floors and buying a floor

**Files:**
- Modify: `src/ServerScriptService/Game/Data.lua` (`default`, `reconcile`, `Data.Sync`)
- Modify: `src/ServerScriptService/Game/Economy.lua`. Delete `buySlot` and `Net.Func("BuySlot")`. Add `Economy.BuyFloor` and the prompt binding.
- Modify: `src/ServerScriptService/Main.server.lua`. Add a DevHook command `"buyfloor"` that returns `Economy.BuyFloor(player)`.
- Create: `build/checks/floors.luau`

**Interfaces:**
- Consumes: `Util.FloorPrice`, `Util.FloorsForSlots` (Task 9).
- Produces in `Data.lua`:
  - `data.Floors` (1..3) is saved.
  - Before the default-fill, `reconcile` sets `data.Floors = Util.FloorsForSlots(data.Slots)` when it is nil.
  - `data.Slots` always equals `data.Floors * 10`.
  - The state payload gains `Floors`.
- Produces `Economy.BuyFloor(player): (boolean, string)`:
  - `(false, "Max floors reached")` at 3 floors.
  - `(false, "Not enough money")` when the player can't afford it.
  - Otherwise subtracts the price, increments `Floors`, updates `Slots`, calls `Plots.Refresh` and `Data.Sync`, and returns `(true, "Floor <n> built!")`.
  - Exposed as `Net.Func("BuyFloor")`.
- Produces the `PlotUpgrade` prompt binding: the server binds each tagged part's `ProximityPrompt.Triggered`. Only the plot's owner (`plot:GetAttribute("Owner") == player.UserId`) can buy. Anyone else gets the toast `"This isn't your base"`.

- [ ] **Step 1: Write `build/checks/floors.luau`.**
  - Reset with `DevHook give(-money)`.
  - `buyfloor` → `(false, "Not enough money")`.
  - `give(600000)`, then `buyfloor` → true. Data has `Floors == 2` and `Slots == 20`, and money dropped by 500000.
  - `give(30000000)`, `buyfloor` → true, then `buyfloor` again → `(false, "Max floors reached")`.
- [ ] **Step 2: Run it.** Expected: `FAIL` (unknown DevHook command).
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it again.** Push the four source files and run the playtest command. Expected: `PASS`.
- [ ] **Step 5: Commit** with the message `feat: saved plot floors and floor purchase`.

### Task 11: Smaller multi-floor plots and the upgrade UI

**Files:**
- Modify: `build/map.luau` (PLOTS rewrite)
- Modify: `src/ServerScriptService/Game/Plots.lua` (`Plots.Refresh`)
- Modify: `src/StarterPlayer/StarterPlayerScripts/Hud.client.lua` (shop slot row becomes the floor row)
- Modify: `src/StarterPlayer/StarterPlayerScripts/UIKit.lua` (`UI.State.Floors = 1`)
- Create: `build/checks/plotfloors.luau`
- Test: `build/mapcheck.luau`

**Interfaces:**
- Consumes: `Economy.BuyFloor` via `Net.Func("BuyFloor")`, `data.Floors`, `Config.Floors`.
- Produces this plot layout. Plot i has centre `cx = (i - 4.5) * 72` and front edge `PZ0 = 100`.
  - **Ground floor:** `Floor` 60 × 1 × 70 at `(cx, 0.5, PZ0 + 35)`.
  - **Signs:**
    - `Sign` stays at `(cx, 9, PZ0 - 1)`.
    - `UpgradeSign` 12 × 4 × 0.5 at `(cx + 22, 6, PZ0 - 1)`. It is tagged `PlotUpgrade` and has a `ProximityPrompt` with ActionText `"Upgrade Plot"` and a SurfaceGui `Label`.
  - **Spawn:** `(cx, 1.1, PZ0 + 5)`.
  - **Treadmill spots:** X `cx + {-18, 0, 18}`, Z `PZ0 + {18, 34}`, numbered row by row.
  - **Slots:** slot `i` has `Floor = ceil(i/10)`. With `j = (i-1) % 10`, it sits at X `cx - 25.5 + (j % 5) * 11`, Z `PZ0 + 50 + floor(j / 5) * 11`, and Y 1.1 / 16.6 / 32.6 for floors 1 / 2 / 3.
  - **`Floors/Floor2` and `Floors/Floor3`:**
    - Platform 53 × 1 × 26 at `(cx - 3.5, 16 | 32, PZ0 + 55)`.
    - 4 corner posts.
    - 2-stud railings on the back edge, the left edge and the front edge from `cx - 30` to `cx + 15`.
    - A 6 × 1 × 6 landing on the right strip at `X cx + 26.5`.
    - A ramp (WedgePart, 6 wide, high end toward +Z). Floor 2 runs Z `PZ0+18..PZ0+42`, y 0→16. Floor 3 runs Z `PZ0+48..PZ0+66`, y 16→32.
  - Every part in a floor folder stores attribute `ShownTransparency` (number).
- Produces in `Plots.Refresh`:
  - For floor f ≤ `data.Floors`: parts restore `ShownTransparency` and CanCollide true.
  - Otherwise: Transparency 1, CanCollide false, CanQuery false.
  - Slot pads with `Floor > data.Floors` get Transparency 1.
  - The `UpgradeSign` label and prompt ObjectText read `"FLOOR <n> · <Util.Money(price)>"`, or `"MAX FLOORS"` with the prompt disabled.
- Produces the HUD shop row: `"🏠 Upgrade Plot"`, subtitle `"Floor <F> of 3 · +10 spots"`, button price or `MAXED`. It invokes `BuyFloor`.

- [ ] **Step 1: Add the failing checks.**
  - mapcheck:
    - 8 plots, centres 72 apart.
    - Each plot has `Slots/1..30` with the right `Floor` attribute, non-empty `Floors/Floor2` and `Floors/Floor3`, and an `UpgradeSign` with a prompt and the tag.
    - Every plot part is inside the wall polygon.
  - `build/checks/plotfloors.luau`:
    - `give(600000)`, `buyfloor`, then `Plots.Refresh` happens via the purchase.
    - `Floors/Floor2/Platform.CanCollide == true`, and pad 15 transparency < 1.
    - `Floors/Floor3/Platform.CanCollide == false`.
    - The sign label contains `"FLOOR 3"`.
- [ ] **Step 2: Run both.** Expected: `FAIL plots: …` and `FAIL …`.
- [ ] **Step 3: Implement the layout, Refresh and the HUD row.**
- [ ] **Step 4: Rebuild and run both again.** Rebuild the map, push the source files, then run mapcheck, selftest and `python3 tools/playtest.py build/checks/plotfloors.luau build/checks/floors.luau`. Expected: all `PASS`. Take a screenshot of one plot with 3 floors shown, by temporarily setting `data.Floors = 3` via DevHook in a playtest.
- [ ] **Step 5: Commit** with the message `feat: smaller plots that grow by floors`.

---

## Task 12: Full-loop verification

**Files:** none new.

- [ ] **Step 1: Run every check.** Run `selftest`, `mapcheck` and `python3 tools/playtest.py build/checks/smoke.luau build/checks/eggs.luau build/checks/floors.luau build/checks/plotfloors.luau`. Expected: all `PASS`.
- [ ] **Step 2: Run the full loop.** Use the DevHook for a manual loop: grab a Large egg on world 1, roll, hatch. The brainrot appears on the plot with a ring and label. Buy floor 2. A brainrot hatched with 10+ already owned lands on a floor-2 pad. Read the server log through LogService: no errors besides the Studio DataStore one.
- [ ] **Step 3: Take screenshots.** Hub with wall, each plateau, track obstacles, a 3-floor plot. Save them to `screenshots/overhaul/`.
- [ ] **Step 4: Commit any stragglers.** Then report changed files and results to the owner.
