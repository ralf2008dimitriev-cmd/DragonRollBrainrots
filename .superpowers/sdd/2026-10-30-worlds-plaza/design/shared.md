IN PROGRESS (not yet critiqued; do not build from this yet)

# Worlds in the Plaza way: the shared framework

Status: all nine sections written (2026-11-04). Line numbers refer to today's `build/map.luau` (2,407 lines) and `build/mapcheck.luau`
(1,213 lines) unless a section says otherwise.

Every world task (world 1 to 5) builds on this document. The Mac builder starts Task 0 (Studio groundwork) from this
doc alone, and builds world K from this doc plus worldK.md. Tasks: Task 0 (9.1), world 1 (with area 0, the base's
walls), worlds 2-5 (9.2), then the cleanup (1.5). The eggs are a separate task (4.11).

## 1. Rollout: one area at a time, all tests green

### 1.1 Areas and the switch
There are six areas. Area 0 is the base's walls (everything on the wall loop with z > -70). Areas 1 to 5 are the worlds:
zone k runs from z = -70 - 280(k-1) down to z0 - 280. An instance belongs to the area `Util.WorldAt(pos)` of its position
(a BasePart's `Position`; a Model's bounding-box centre). `Util.WorldAt` already returns 0 for z > -70.

The one switch lives in `src/ReplicatedStorage/Config.lua`, right after `Config.Map.WallLoop` is set (inside the same
`do` block is fine):

```lua
-- the map remake, one area at a time (build/map.luau and build/mapcheck.luau read it; removed when all are true):
-- true = that area is built the Plaza way. 0 = the base's walls, 1-5 = the worlds.
Config.Map.PlazaAreas = { [0] = false, [1] = false, [2] = false, [3] = false, [4] = false, [5] = false }
```

Both scripts already clone `RS.Config`, so they always agree. To switch an area: set its entry to `true`, push Config
(`python3 tools/push.py src/ReplicatedStorage/Config.lua`), rebuild (`tools/push.py build/map.luau`), then run the checks.
No runtime script reads `PlazaAreas`.

Order: area 1, then area 0 (both in the world 1 task, as two steps with their own screenshots), then 2, 3, 4, 5. Then the
cleanup task (1.5). Every step ends with all checks green and the fingerprint equal (section 9).

### 1.2 How map.luau switches an area: legacy runs, then strip, then build
The old code keeps running for every area, unchanged. A new section, `PLAZA AREAS`, then takes away the old looks of each
switched area and builds its Plaza look. Why this way:
- Every old random stream (rng 7, drng 11, erng 13, wrng 17, grng 19, brng 23, lrng 29) makes exactly the same draws as
  today, so no collider, egg spot, canyon wall or other area can move. This is true by construction, not by care.
- The new looks draw only from their own streams (2.3), so an area's look never depends on another area's.

Section order in `build/map.luau` after Task 0 (new or changed parts in bold):
PATH, LEVEL DRESSING (**`local Plaza = {}` and the moved helpers sit just after `glow`, see 3**), OBSTACLES, EGGS,
**HUB and TREADMILLS inside one `do ... end` block**, WALL & GROUND, WALL DESIGN, PLOTS, LIFE, **PLAZA AREAS (new)**, STUDS.

PLAZA AREAS runs after LIFE (so LIFE's by-name passes MOVES, GLOWS and `puff` never see a Plaza part, and lrng is done)
and before STUDS (so Plaza parts get studs, and the CastShadow pass at the old line 2394 turns their shadows off). Its
shape (Task 0 writes exactly this; world tasks only add `Plaza.build[k]` functions and shared helpers above the loop):

```lua
---------------------------------------------------------------- PLAZA AREAS (visual only)
-- The whole-map remake, one area at a time (Config.Map.PlazaAreas: 0 = the base's walls, 1-5 the worlds; design in
-- .superpowers/sdd/2026-10-30-worlds-plaza/design/). Every builder above still runs for every area, so every random
-- stream, obstacle collider, egg spot and canyon wall is exactly what it was. Here the old looks of each switched area
-- are taken away and its Plaza look is built from the area's own random streams (Plaza.rng). After LIFE, so its
-- by-name passes never touch a Plaza part; before STUDS, so Plaza parts get studs and lose their shadows too.
do
	local AREAS = M.PlazaAreas or {}
	local function areaOf(x) -- 0 = the base, else the world under it
		local pos = x:IsA("Model") and x:GetBoundingBox().Position or x.Position
		return Util.WorldAt(pos)
	end
	-- 1. strip: the old looks of every switched area go; no gameplay part is ever touched (see 2.4)
	for k = 0, NW do
		if not AREAS[k] then continue end
		local sf = k > 0 and stadium:FindFirstChild("World" .. k)
		for _, x in ipairs(sf and sf:GetChildren() or {}) do x:Destroy() end
		for _, x in ipairs(k > 0 and obstacles:GetChildren() or {}) do
			if areaOf(x) ~= k then continue end
			if CS:HasTag(x, "Obstacle") then -- the collider stays; the look riding on it (boulder look, ice cap) goes
				for _, c in ipairs(x:GetChildren()) do if c:IsA("Model") or c:IsA("BasePart") then c:Destroy() end end
			else
				x:Destroy() -- props, pebbles, Footing, Cover, SweepTrack, fallback canopies
			end
		end
		for _, x in ipairs(design:GetChildren()) do -- features, ledges, cascades, builds; the strata stay
			if x.Name ~= "Strata" and areaOf(x) == k then x:Destroy() end
		end
	end
	-- 2. the shared Plaza builders and palettes (section 4, 5.2) and each area's own builder (Plaza.build[k], its task),
	-- each in its own do ... end block: shared, 1, 0, 2, 3, 4, 5
	for k = 0, NW do
		if AREAS[k] then
			assert(Plaza.build[k], ("Config.Map.PlazaAreas[%d] is on but Plaza.build[%d] is missing"):format(k, k))
			Plaza.build[k](k)
		end
	end
	local on = {}
	for k = 0, NW do if AREAS[k] then table.insert(on, k) end end
	map:SetAttribute("PlazaAreas", table.concat(on, ","))
end
```

`stadium`, `obstacles`, `design` are the existing top-level folder locals (still in scope). The `PlazaAreas` attribute on
`workspace.Map` records what was built (for screenshots and for the reviewer; mapcheck reads Config, not this).

What the strip never touches: `Map/Path` (floor, soil, gates, TopCap), `Map/Wall` (Cliff, WallGrass, WallGrassEdge),
`Map/Ground`, any part tagged `Obstacle` (only its Model/BasePart children go), `Map/Eggs`, `Map/Hub`, `Map/Treadmills`,
`Map/Stadium/Hub` (the hub's clouds and petals: the hub is done), `Map/Track/FinishLine`, `Plots`, the strata.

### 1.3 How mapcheck.luau switches an area
At the top of `build/mapcheck.luau`, right after line 13 (`local function zoneStart`), add:

```lua
-- the map remake's rollout (Config.Map.PlazaAreas): a Plaza area skips its old look checks and gets the Plaza ones
local PLAZA = M.PlazaAreas or {}
local function plaza(k) return PLAZA[k] == true end
local anyPlaza = false
for k = 0, NW do anyPlaza = anyPlaza or plaza(k) end
```

Then every old look check that is about one area's dressing gets a guard (`if plaza(k) then continue end` inside its
per-area loop, or `if not plaza(Util.WorldAt(x.Position)) then ... end` around a per-part test). Section 7 lists each
one with its line number and the guard. The Plaza checks (section 7.3) live in one new block at the end of the file,
just before `return failure or "PASS"`, and run only for areas where `plaza(k)` is true. With all switches false, mapcheck
does exactly what it does today.

### 1.4 Order inside the rollout
- Task 0 (groundwork, Mac): sections 2.5 (fingerprint additions and new baseline), 3 (Plaza table, hub block, stream
  parameters), 1.2 (PLAZA AREAS with the strip, the palettes of 5.2 and an empty build table), 1.3 and 7.2 (mapcheck
  guards), 7.3 (the Plaza check block, idle while all switches are false), the 7 new views of 8.2 and their
  before-shots. Steps in 9.1. Task 0 changes nothing in the built map: the fingerprint is equal before and after,
  mapcheck passes, every screenshot is the same.
- World 1 task: writes the shared look helpers of section 4 (they are specified here, built and first seen there), the
  world 1 builder `Plaza.build[1]`, then area 0's builder `Plaza.build[0]` (the base's walls).
- World 2 to 5 tasks: each writes `Plaza.build[k]` from worldK.md with the shared helpers.

### 1.5 The cleanup at the end (its own task, after all six switches are true and the owner has seen every area)
1. `build/map.luau`:
   - Delete the strip loop and the `AREAS` guard: PLAZA AREAS calls `Plaza.build[k]` for k = 0..5 always.
   - Delete the old look code: `skyBeam`, `beamHalf`, `bannerFace`, `fontOf`, `buildBanner`, `buildOdds`,
     `buildProps`, `buildParticles`, `FLOATS`, `wallTop`, `buildDecor` and the driver loop at old lines 450-461 (keep
     `signZ`, `stadium` and the `World<k>` folders); in OBSTACLES `dressRock`, `pebbles`, the prop placing in
     `builders.Log`, `.Tree`, `.Giant`, `.RollingBoulder` and every `footing`/`cover`/`sweepTrack` call (`patchColour`,
     `cover`, `footing`, `sweepTrack`, `grng` go); in WALL DESIGN the feature, ledge and build loops, `FEATURES`, `hang`,
     `zigzag`, `ledge`, `BUILD`, `BUILDS`, `build`, `brng` (keep `cascade`, `CASCADE`, `STREAK`, `rayWall`, `wrng` if a
     Plaza builder still calls `cascade`); in LIFE the `MOVES`, `GROUNDED`, windmill, `GLOWS`, `puff`/`top` passes and
     the old per-world cloud and faller loop (keep egg Hover, `skyCloud`, `fallers`, the hub's clouds and petals).
   - Keep exactly: `PARTICLES` (used by `Plaza.particles`); every `rng` draw (the obstacle layout, `rockColor` in
     `stone`); `builders.Landmark` with its prop template and `plant` (the hitbox comes from them); `themedCount`,
     `themed` and `prop` (the draws below use them); `erng` and the eggs; the cliffs with `drng`.
   - Put the LEGACY DRAWS block of 2.6 where the LEVEL DRESSING driver loop was, and keep the four one-line drng draws
     inside `builders.Rock`, `.Tree`, `.Giant` shown in 2.6. They make the same drng draws in the same order, so every
     cliff keeps its place.
2. `build/mapcheck.luau`: delete `PLAZA`, `plaza`, `anyPlaza`; delete every old look check that 7.2 guards (the guarded
   branch for legacy areas); make the Plaza block unconditional (for k = 0..5).
3. `Config.lua`: delete `Config.Map.PlazaAreas`. Keep every `Config.Themes` key that a remaining line still reads (grep
   each key; the LEGACY DRAWS block reads `Sign.Extra`, `Props`, `Decor`; `builders.Landmark` reads `Landmarks`;
   `builders.Tree`/`.Giant` read `Tree`/`Giant` for the prop check; mapcheck reads `Particles`, `Fall`, `Wall.Cascade`,
   `Grass`, `Soil`).
4. Done when: fingerprint equal to the baseline (all 9 lines, 2.5), mapcheck PASS, all playtest checks PASS, and the
   35 world after-shots and 2 hub shots unchanged, with one known exception: deleting the old LIFE passes changes what
   `lrng` has drawn before the hub's two sky clouds and 16 petals (`Stadium/Hub`), so those get new random places, and
   the hub's motions get new start phases (kind, amplitude and period range stay). Looks only; accepted.

## 2. Gameplay pinning

### 2.1 What must not move, and who relies on it
| Thing | Where | Read by |
|---|---|---|
| Path: 140 `Floor` strips (tag `TrackFloor`, attr `World`), `Base`, `Fill`, `TopCap` (`TrackWall`) | `Map/Path` | Rolling (floor), mapcheck |
| 4 speed `Gate`s: 220 x 26 x 1.5, ForceField, `MinSpeed`, `World` | `Map/Path/World2..5` | Movement.client (colour, CanCollide per player) |
| 72 obstacle colliders: tag `Obstacle`, `Kind`, `Moving`, `Row`, `RowZ`, `Look`; sliders tag `Slider` + `BaseCF`, `Range`, `Freq`, `Phase`, `Glide` | `Map/Track/Obstacles` | Rolling (damage), Obstacles.lua (moves sliders) |
| 30 eggs: `EggPedestal` on the model's PrimaryPart, `World`, `Size`, prompt 0.3 s / 8 studs | `Map/Eggs/World<k>` | Rolling (the roll starts at the egg's X and Z) |
| Canyon walls: 495 `Cliff` chunks (`MapWall`, `TrackWall` at z <= -70) and 159 `WallGrass` slabs, all collide | `Map/Wall` | Rolling (wall damage), the collision boundary |
| 2 `Ground` slabs, the `FinishLine` (queryable and touchable) | `Map/Ground`, `Map/Track` | collision; hatching is `Util.AtFinish` (z >= -85) |
| Plots, hub gameplay parts | `Plots`, `Map/Hub`, `Map/Treadmills` | Plots, Economy, Hud |

Two more rules make "no gameplay change" complete:
- Nothing new may collide, be touched or be hit by rays and spatial queries. The egg jump (Rolling.lua:286) counts any
  queryable part under the ball, `clearSpot` (map.luau:784) and mapcheck use `GetPartBoundsInRadius`. So every Plaza
  part is made with `deco` (CanCollide, CanTouch, CanQuery all false). `part` is never used in PLAZA AREAS.
- No Plaza instance carries a gameplay tag or attribute: `TrackFloor`, `TrackWall`, `MapWall`, `Gate`, `Obstacle`,
  `Slider`, `EggPedestal`, `ShopStand`, `MutationMachine`, `MachineCore`, `MachineRing`, `Treadmill`, `PlotUpgrade`,
  `MinSpeed`, `Kind`, `Moving`, `BaseCF`. (Look tags are fine: `Lively`, `Glow`, `FallStreak`, `PoolRipple`,
  `WorldSound`.)

### 2.2 The random-stream traps, and the rule that defuses all of them
Today's streams and what depends on them:
- `rng` (seed 7): the obstacle layout (every collider's place, size, yaw, slider settings) and `rockColor` inside
  `stone`. A landmark whose prop is missing falls back to `stone`, which draws `rng` too. So the obstacle layout also
  depends on which props exist in `ReplicatedStorage.Models.Props`.
- `drng` (seed 11): in this order the LEVEL sign extras (Vines 14 x 3 draws, Moss 10 x 2, Icicles 29, Drips 8 x 2,
  Clouds 8 x 3), world 4's lava, `buildDecor` (whose draws depend on which `Deco_` props exist), then inside the
  obstacle builders the rock yaw (`dressRock`), the pebbles, the tree yaw and the giant yaw (each only when its prop
  exists), and last the canyon walls: every `Cliff`'s tilt, turn, width, depth and colour, every `WallGrass` size and
  every `WallGrassEdge`. So any change to the dressing or to the obstacle looks moves the canyon wall colliders.
- `erng` (seed 13): egg spots, through `clearSpot`, which also tests the colliders and the sliders' sweeps. Egg spots
  change if any collider changes.
- Landmark hitboxes: a solid box 0.92 x the bounding box of the placed and planted Blender prop. A different prop or
  scale gives a different hitbox.
- `wrng` 17 (wall design), `grng` 19 (footing and cover), `brng` 23 (wall builds), `lrng` 29 (every `lively`/`glow`:
  10 draws from the five signs before the hub, then the hub, then LIFE): looks only, but shared across areas, so
  changing one area's draws would shuffle the looks of every area after it.

The rule (it holds for every world task):
1. All old code keeps running for every area until the cleanup (1.2). No old line that draws from rng, drng, erng,
   wrng, grng, brng or lrng is edited, moved or skipped, except Task 0's optional stream argument (3.3), which defaults
   to the old stream and so draws the same. The strip only destroys instances after all of them ran.
2. A Plaza builder never draws from an old stream. It uses `Plaza.rng(k, purpose)` (2.3) and passes that stream to
   `lively`, `glow`, `skyCloud`, `fallers` and `cascade` (Task 0 gives each an optional last argument, see 3.3).
3. Frozen until the cleanup: every `Config.Themes` value (Grass, Soil, Tree, Giant, Landmarks, Decor, Sign, Props,
   Particles, Cover, Fall, Wall), `Config.Worlds` (obstacles, spacing, eggs), `Config.EggSizes`, and every model in
   `ReplicatedStorage.Models.Props` and `.Eggs`. Their names and sizes steer old draws and the landmark hitboxes.
4. Landmarks keep their Blender prop only as a sizing template: the old `builders.Landmark` places and plants it and
   sizes the hitbox from it exactly as today; the strip then destroys the prop (it is not tagged `Obstacle`), and the
   Plaza look is built to fill the hitbox. A landmark prop that shows a creature (`Deco_Snowman`) is never seen.
5. Nothing gameplay-relevant changes, so there is nothing to argue as "safe": cliff tilts, sizes and colours, wall grass,
   colliders, egg spots and sizes all stay bit-identical. Allowed changes to existing gameplay parts are only these
   look properties: a collider's `Color`, `Material` and `Transparency` (body() in the fingerprint ignores them; the
   IceBlock is a visible Glass collider and may keep or change its look, world 3 decides), and the `FinishLine`'s
   `Color` and `Material` (world 1). Size, CFrame, Shape, CanCollide, CanTouch, CanQuery, Anchored, Name, tags and
   attributes of every part in 2.1 never change.

### 2.3 The Plaza streams
Task 0 adds this field in the `Plaza` block (3.2):

```lua
-- an area's own random stream for one purpose, so no area's look ever moves another's: 1 dressing (signs, gate, edges,
-- wall tops, sky, fallers), 2 life (Period and Phase of every lively/glow), 3 obstacle looks and their footing, 4 walls
function Plaza.rng(k, purpose) return Random.new(1000 + 100 * k + purpose) end
```

Each `Plaza.build[k]` makes its four streams once, at its start, in this order, and passes them down:
`local rd, rl, ro, rw = Plaza.rng(k, 1), Plaza.rng(k, 2), Plaza.rng(k, 3), Plaza.rng(k, 4)`.
Every `lively(...)`/`glow(...)` call in a Plaza builder ends with `rl`. Area 0 uses k = 0 (seeds 1001-1004).

### 2.4 What the strip removes (and why that cannot touch gameplay)
For a switched area k (code in 1.2): all children of `Map/Stadium/World<k>`; every untagged child of
`Map/Track/Obstacles` in zone k (Blender looks, pebbles, `Footing`, `Cover`, `SweepTrack`, fallback `TreeCanopy`);
the Model and BasePart children of each `Obstacle` collider in zone k (the welded boulder look, `IceBlockSnow`); every
direct child of `Map/WallDesign` in area k except `Strata` (features, ledges, `Cascade`, `WallBuild`). It runs after
everything else, so no stream, raycast or `clearSpot` can see the difference. It never destroys a part that carries
a gameplay tag (2.1), nor anything under Path, Wall, Ground, Eggs, Hub, Treadmills, Stadium/Hub or Plots.

### 2.5 The fingerprint: coverage, and two required additions (Task 0)
`build/fingerprint.luau` covers: Path (body of every part), Gates (CFrame, size, MinSpeed, World), Obstacles (body,
Kind, Moving, slider settings), Eggs (position, World, Size, prompt, model box), Walls (every collidable part under
`Map/Wall` = Cliff and WallGrass, plus every `TrackWall` part, with its flag), Hub (12 key parts), Plots.

Not covered today, and needed here:
1. Parts outside those folders that collide, are touched or are queried: the two `Ground` slabs, the `FinishLine`, the
   hub's and treadmills' solid parts, and above all any new decoration built with `part` instead of `deco`. Also the
   CanTouch, CanQuery and Anchored flags of colliders and walls (body() only has CanCollide).
2. Gameplay tags: a lost `TrackFloor`, or a decoration that copied a collider's `Obstacle` tag.

Add these two categories in `build/fingerprint.luau`, right after the `emit("Plots", ...)` call (old line 96) and before
`if DETAIL then`. Do not change the seven existing categories (their old baseline lines must stay comparable):

```lua
-- (map remake) every part under Map that collides, is touched or is hit by rays and queries (the egg jump counts any
-- queryable part under the ball), so a decoration built with part() instead of deco() shows up; eggs have their line
local eggsF = Map and Map:FindFirstChild("Eggs")
emit("Solids", map(parts(Map, function(d)
	return (d.CanCollide or d.CanTouch or d.CanQuery) and not (eggsF and d:IsDescendantOf(eggsF))
end), function(p)
	return p.Name .. "|" .. body(p) .. "|" .. tostring(p.CanTouch) .. "|" .. tostring(p.CanQuery) .. "|" .. tostring(p.Anchored)
end))
-- (map remake) how many instances carry each gameplay tag
local tagCounts = {}
for _, tag in ipairs({ "TrackFloor", "TrackWall", "MapWall", "Gate", "Obstacle", "Slider", "EggPedestal", "ShopStand",
	"MutationMachine", "MachineCore", "MachineRing", "Treadmill", "PlotUpgrade" }) do
	tagCounts[#tagCounts + 1] = tag .. "=" .. #CS:GetTagged(tag)
end
emit("Tags", tagCounts)
```

New baseline (Task 0, before touching map.luau): rebuild the untouched map (`tools/push.py build/map.luau`), run the new
fingerprint, check that its first seven lines equal `fingerprint-baseline.txt`, then append the `Solids=` and `Tags=`
lines to `fingerprint-baseline.txt` (same file, same format). From then on "fingerprint equal" means all nine lines.
`Solids` and `Tags` include the hub, so they also prove the hub's solid parts did not move in Task 0.

What "equal" proves for a world task: path, gates, colliders (and their flags), eggs, cliffs, wall grass, ground,
finish line, hub, plots and tag counts are unchanged, and no new solid or tagged part exists. What it does not see:
looks. Those are checked by mapcheck (section 7) and the screenshots (section 8).

### 2.6 The cleanup's LEGACY DRAWS (exact code; used only in task 1.5)
When the old dressing and obstacle looks are deleted, these lines replace them so the drng stream reaches the cliffs in
the same state. They mirror the old code draw for draw, with the same arguments (verified against map.luau lines
252-282, 350-374, 418-446, 491-505, 621-624, 646-649). Put the block where the LEVEL DRESSING driver loop was (old line
450), after `signZ`:

```lua
-- LEGACY DRAWS (pins the canyon walls). Until the map remake the level dressing and the obstacle looks drew from drng
-- before the canyon cliffs, so each cliff's size, tilt and colour came out of the numbers they left. These lines draw
-- the same numbers in the same order and build nothing; with the draws kept in builders.Rock, .Tree and .Giant every
-- cliff (a TrackWall collider) keeps its place. Check any edit here with the fingerprint (Walls).
do
	local function N(a, b) return drng:NextNumber(a, b) end
	local FLOATS = { Deco_Cloud = true, Deco_Star = true, Deco_Island = true }
	local function put(name) -- an old decoration's own draws (none when its prop was never imported)
		if not prop(name) then return end
		if FLOATS[name] then N(4, 12) end
		N(0, math.pi * 2)
	end
	for k = 1, NW do
		local theme, zTop, zBottom = Config.Themes[k], zoneStart(k + 1), zoneStart(k)
		local extra = theme.Sign.Extra -- the old LEVEL sign's extras
		if extra == "Vines" or extra == "Moss" then
			for _ = 1, extra == "Vines" and 14 or 10 do
				N(-CANYON_W / 2 + 8, CANYON_W / 2 - 8)
				if extra == "Vines" then N(3, 9); N(-1, 1) else N(3, 6) end
			end
		elseif extra == "Icicles" then
			for _ = 0, 28 do N(1.5, 5) end
		elseif extra == "Drips" then
			for _ = 1, 8 do N(-42, 42); N(1.2, 3.2) end
		elseif extra == "Clouds" then
			for _ = 1, 8 do N(6, 10); N(-2, 2); N(-2, 2) end
		end
		if theme.Props == "Lava" then -- the old lava streams, their plates and pools
			for f = 1, 9 do
				N(-hw + 12, hw - 12); N(zTop + 20, zBottom - 20); N(0, math.pi * 2); N(1.6, 3)
				for _ = 1, drng:NextInteger(6, 11) do
					N(0.12, 0.45); drng:NextNumber(); N(-0.5, 0.5); N(3, 6)
					if drng:NextNumber() < 0.15 then N(0.6, 1); N(0, math.pi) end
				end
				if f <= 4 or drng:NextNumber() < 0.5 then
					local r = N(3.5, 5.5)
					for _ = 1, drng:NextInteger(2, 4) do N(0, math.pi * 2); N(0, r * 0.6); N(0.8, 1.8); N(0.6, 1); N(0, math.pi) end
				end
			end
		end
		local set = theme.Decor -- the old decorations: path edges, wall tops, landmarks
		local z = zBottom - 12
		while z > zTop + 12 do
			for _ = 1, 2 do
				if drng:NextNumber() < 0.75 then
					local name = set.Edge[drng:NextInteger(1, #set.Edge)]
					N(6, 9); N(1.6, 2.4); put(name)
				end
			end
			z -= 14 * N(0.8, 1.3)
		end
		z = zBottom - 10
		while z > zTop + 10 do
			for _ = 1, 2 do
				local name = set.Top[drng:NextInteger(1, #set.Top)]
				N(101, 107); N(2.2, 3.2); put(name)
			end
			z -= 26 * N(0.8, 1.2)
		end
		for _, name in ipairs(set.Big or {}) do N(-15, 15); put(name) end
	end
end
```

And inside the obstacle builders, in place of the deleted look code, at the same spot in each function:
- `builders.Rock`, where `dressRock(p, ground, s, k)` and `pebbles(...)` were:
  `if themed("Rock", { "Rock_Meatball", "Rock_CoffeeCup" }) then drng:NextNumber(0, math.pi * 2) end`
  `if prop("Rock") then for _ = 1, drng:NextInteger(2, 4) do drng:NextNumber(0, math.pi * 2); drng:NextNumber(0.7, 1.2); drng:NextNumber(0, math.pi * 2); drng:NextNumber(0.35, 0.75) end end`
- `builders.Tree`: `if prop(Config.Themes[k].Tree) then drng:NextNumber(0, math.pi * 2) end`
- `builders.Giant`: `if prop(Config.Themes[k].Giant) then drng:NextNumber(0, math.pi * 2) end`
- `builders.Log` and `builders.RollingBoulder` draw no drng (their `themed` calls only count) and lose their look code.
`themed`, `themedCount` and `prop` stay. The props named by these lines stay in `ReplicatedStorage.Models.Props`.
If the Walls line still differs after this, diff with `DETAIL = "Walls"` and compare the first differing cliff's z
with the draw order above; do not finish the cleanup with a differing Walls line.

## 3. Where the shared Plaza helpers live

### 3.1 The 200-local limit, measured
Luau's compiler refuses a function with 200 or more locals alive at once (`kMaxLocalCount`). The main chunk of
`build/map.luau` declares 216 top-level local names today (every column-0 `local` line; there are no top-level `do`
blocks). At -O1 Luau drops locals whose value is a compile-time constant and never reassigned, when every name in that
`local` statement is one: `BLEND, STRIP`, `EGG_H`, `ROW_Z, ROW_GAP`, `KF, KB`, `KM`, `MX, MZ`, `PZ_PANEL`,
`GZ, GX, GLY`, `PF, PB, PTOP`, `S`, `PW, PD, PZ0` = 21 names. (That the file runs at all proves the drop happens.) So
about 195 locals are alive at the end of the chunk: 5 below the limit.

Decisions:
- No world task and no shared helper adds a top-level local. Everything new lives in the one table `Plaza` (1 local,
  added by Task 0) or inside `do ... end` blocks.
- Task 0 puts HUB and TREADMILLS in one `do ... end` block. Their 54 names (40 registers after the constant drop) then
  die at its `end`. After Task 0: about 195 - 40 + 1 = 156 alive at the end, about 124 at the peak inside the hub block,
  about 147 when PLAZA AREAS starts. Each `Plaza.build[k]` is a function, so it has its own 200.
- mapcheck.luau has 123 top-level locals; its new code still goes in `do ... end` blocks.

### 3.2 Task 0: the `Plaza` table, with the hub's helpers moved up unchanged
Insert right after `glow` (old line 167, after the stream parameter of 3.3 is added), so it sits with `deco`, `with`,
`lively` and `glow`, and is in scope for every later section:

```lua
-- The Plaza way's shared pieces (docs/superpowers/specs/2026-10-29-map-plaza-design.md): its palette, discs, signs and
-- sticks, used by the hub and by every area built the Plaza way (PLAZA AREAS). One table, because this chunk is close
-- to Luau's 200-local limit: the hub block borrows these as its own locals, and new builders live in it as fields.
local Plaza = {}
do
	<old lines 860-863: local PZ = { ... }                      moved here byte for byte>
	<old lines 864-869: the disc comment and local function disc moved here byte for byte>
	<old lines 870-873: the sign comment and local INK, SUB = ...  moved here byte for byte>
	<old lines 874-901: local function plazaFaces and plazaBoard   moved here byte for byte>
	<old lines 902-906: the stick comment and local function stick moved here byte for byte>
	Plaza.PZ, Plaza.disc, Plaza.INK, Plaza.SUB = PZ, disc, INK, SUB
	Plaza.plazaFaces, Plaza.plazaBoard, Plaza.stick = plazaFaces, plazaBoard, stick
	-- an area's own random stream for one purpose (see 2.3)
	function Plaza.rng(k, purpose) return Random.new(1000 + 100 * k + purpose) end
	Plaza.build = {}
end
```

(Indent the moved lines one tab inside the `do`; only whitespace changes.) Everything they use (`part`, `C`, `A`, `rad`)
is defined above line 167.

Then the HUB section becomes (comment lines 857-859 stay where they are):

```lua
---------------------------------------------------------------- HUB
-- Plaza (...): a calm village green. (old comment, unchanged)
do -- the hub and its treadmills in one block: their locals give back their registers when it ends (see Plaza)
local PZ, disc, INK, SUB = Plaza.PZ, Plaza.disc, Plaza.INK, Plaza.SUB
local plazaFaces, plazaBoard, stick = Plaza.plazaFaces, Plaza.plazaBoard, Plaza.stick
<old line 907 (local spawn = ...) to old line 1290 (the end of the pergola's vine loop), unchanged, not re-indented>
end -- (the hub and treadmills block)
```

Not re-indenting keeps those 384 lines byte-identical in the diff. Nothing after old line 1290 uses a hub local (checked:
the later `SX`, `SZ`, `FLOWERS`, `STONE`, `WOOD` are the plots' own declarations; `stick` after it is `on.stick`).

Why the hub's result is byte-for-byte the same: the helper bodies are the same text; the hub calls them in the same
order with the same arguments; `PZ` holds the same colours; and no new code draws from `lrng` before the hub (the
`Plaza` block draws nothing; `Plaza.rng` makes new streams). So every hub part, colour, Period and Phase is unchanged.
Proof in Task 0: fingerprint `Hub=12`, `Solids` and `Tags` equal; mapcheck's hub checks pass; the hub before/after
shots of 8.2 are pixel-equal (edit mode, Life idle).

`walk`, `kerbZ` and `hubTree` stay in the hub block: they write into the hub's own folders and the hub is done. World
helpers that look alike (a tree, a kerb) are new shared helpers of section 4, written for the slope and the area palettes.

### 3.3 Task 0: an optional random stream on five old functions
Each gets one last parameter, defaulting to its old stream, so every old call is unchanged:
- `local function lively(x, motion, amp, period, attrs, r)`: first line `r = r or lrng`; the two `lrng:` in its body
  become `r:`.
- `local function glow(p, period, depth, r)`: same.
- `local function cascade(on, d, g, top, w, r)` (WALL DESIGN, old 1488): first line `r = r or wrng`; every `wrng:` inside
  its body (old lines 1488-1584) becomes `r:`.
- `local function skyCloud(parent, at, r)` (LIFE, old 2325): `r = r or lrng`; its `lrng:` become `r:`, and its
  `lively(m, "Drift", ...)` call passes `r` as the last argument.
- `local function fallers(parent, colours, n, x0, x1, z0, z1, r)` (LIFE, old 2336): same; its `lively(...)` passes
  `nil, r` after the period.
With the defaults these make the very same draws in the same order, so Task 0's fingerprint and shots are unchanged.

### 3.4 Where world code goes
- Shared look helpers (section 4) are fields of `Plaza`, defined by the world 1 task in one `do ... end` block inside
  PLAZA AREAS, after the strip loop and before the build loop, under the comment `-- shared Plaza builders (section 4)`.
- Each area's builder is one `do ... end` block after that, defining `Plaza.build[k] = function(k) ... end` and any
  world-only helpers as locals of that block. Order of blocks: shared, 1, 0, 2, 3, 4, 5.
- In PLAZA AREAS these old top-level names are in scope and may be called: `deco`, `with`, `lively`, `glow`,
  `loopSound`, `folder`, `plant`, `zoneStart`, `signZ`, `wallHeight`, `zoneTheme`, `cascade`, `skyCloud`, `fallers`,
  `CANYON_W`, `hw`, `M`, `NW`, `Config`, `Util`, `C`, `A`, `rad`, `CS`, `map`, `track`, `stadium`, `obstacles`,
  `design`, `wall`, `rayWall`. Never `part`, `stone`, `prop`/`placeProp` (Blender props), `rng`, `drng`, `erng`,
  `wrng`, `grng`, `brng`, `lrng`.

## 4. The Plaza treatment of what every world has

### 4.0 Ground rules for every piece
- Built with `deco` (or `with`), from plain Parts (Block, Ball, Cylinder, Wedge). No MeshParts, no Blender props, no
  Decals or Textures. Signs are SurfaceGui text. Materials: SmoothPlastic (STUDS turns it to studded Plastic), Neon only
  for small glowing points, Glass only for ice (world 3) and still water.
- The roll zone: over the floor at |x| <= 95, from 0.6 to 30 studs above the slope (`Util.TrackY`). No Plaza part's
  world box may enter it, except (a) an obstacle's own look, footing and cover (4.8), (b) flat ground pieces whose top
  is at most 0.5 above the slope, (c) `Fall` fallers, (d) the area's one cascade (sheet, pool, rim stones, splash),
  which the old `cascade()` sets at the wall's foot exactly as today (now one per area instead of two), with its pool
  centre at least 12 studs (XZ) from every egg and every obstacle collider. Below 30 studs every other standing piece
  keeps |x| >= 95.3; above 30 studs the old wall rule applies (wall pieces |x| >= 89, a wall build's high pieces
  |x| >= 83).
- Three bands inside the roll zone where even exception (a) may not put a Cover piece: the gate bands
  (|z - zoneStart(k)| < 15 for k = 2..5), the hatch band (z > -115) and the egg rings (4 studs XZ round each egg). An
  obstacle's look itself may reach into a band where its collider already does (a log near a gate).
- Names: never one of `Arch`, `ArchGlow`, `FinishPost`, `FinishGlow`, `FinishBar`, `Checker`, `FinishBanner`,
  `FlagPole`, `Flag`, `Arch_*`, `Plateau`, `PlateauBody`, `Slope`, `Step`, `StartPad`, `PedestalBase`, `PedestalEgg`,
  `ItemPad`, `ItemRing`, `LavaCrack`, `PathStripe`, `CliffTuft` (mapcheck bans them), and never an old dressing name
  (`Banner`, `SignTrim`, `SignHanger`, `SignDecor`, `SignBoard`, `LanternPost`, `Lantern`, `LavaFlow`, `Core`, `Crust`,
  `CrustPlate`, `LavaPool`, `SkyBeam`, `Deco_*`, `Tree_*`, `Giant_*`, `Rock*`, `Log*`, `Boulder*`, `Wall*` feature
  names, `WallLedge*`), so the old checks of not-yet-switched areas stay honest. Shared on purpose: `Footing`, `Cover`,
  `SweepTrack`, `OddsSign`, `WallBuild`, `BuildRock`, `Strata` and the cascade's own names. No name may contain a
  creature word (7.3, `no creatures`). Plaza pieces never set the `Decor` or `OnWall` attributes.
- Upright pieces on the slope: build the model with its pivot at the ground point (`CFrame.new(x, Util.TrackY(z), z)`),
  then call the old `plant(model)` (no random draws), which sinks it so the downhill edge of its bottom is 0.15 under
  the slope. Single upright parts: bottom at `Util.TrackY(z + depth / 2) - 0.1`.
- Moves only through `lively(x, motion, amp, period, attrs, rl)` and `glow(p, period, depth, rl)` with the area's life
  stream. Motions: `Sway` for plants and trees (amp 0.02-0.06 rad, period 5-9 s, pivot at the foot), `Swing` for
  hanging boards and cloth (board rad(1) / 6 s, cloth 0.12 / 4.5 s), `Drift` for sky clouds, `Fall` for fallers.
  `Bob`, `Spin`, `Turn` only where a world doc says why. Glow period 4-6 s, depth 0.25-0.35. Only the LEVEL board
  (`SignHang`) and the gate banners (`GateBanner`) swing (mapcheck wants exactly one swing per area besides the
  banners). Every area needs at least 8 Sway/Bob/Spin movers or smoke puffs in all (mapcheck "lively area"): its nooks,
  wall tops and tree looks give them.

### 4.1 Each area's kit and builder
A world task writes one `do ... end` block in PLAZA AREAS (3.4) with its kit and builder:

```lua
do -- world k (worldK.md)
	local kit = {
		pal = Plaza.palette[k],                         -- section 5
		emblem = function(gui) end,                     -- the cream mark on the gate banners (4.3)
		nook = function(at, side, rd, rl) end,          -- one path-edge nook (4.5), returns its Model
		wallTop = function(at, side, rd, rl) end,       -- one wall-top piece (4.5), returns its Model
		feature = function(on, d, g, top, rw, rl) end,  -- one wall feature (4.9)
		Rock = function(c, ro, rl) end, Log = ..., Tree = ..., Giant = ..., Landmark = ...,
		RollingBoulder = ..., IceBlock = ...,           -- one Model per collider kind present in the zone (4.8)
		cover = function(at, ro) end,                   -- one Cover piece of 1-2 parts named "Cover" (4.8)
		cascade = { side = 1, z = -210, water = C(...), rim = C(...) },            -- 4.9
		builds = { { side = -1, z = ..., style = "...", W = 18, H = 16, up = 0, out = 2, draw = function(b) end },
			{ side = 1, z = ..., style = "...", W = 22, H = 16, up = 30, out = 7, draw = function(b) end } },
		rate = 4,                                       -- the area's particle rate (4.6)
	}
	Plaza.build[k] = function(k)
		local rd, rl, ro, rw = Plaza.rng(k, 1), Plaza.rng(k, 2), Plaza.rng(k, 3), Plaza.rng(k, 4)
		local sf = stadium:FindFirstChild("World" .. k)
		Plaza.levelSign(sf, k, kit, rl)
		Plaza.oddsBoard(sf, k, kit, rl)
		if k == 1 then Plaza.finish(sf, kit, rl) else Plaza.gatePillars(sf, k, kit, rl) end
		Plaza.walls(k, kit, rw, rl)        -- strata kept; features, the cascade, the two builds
		Plaza.looks(k, kit, ro, rl)        -- obstacle looks, footing, cover, sweep tracks
		Plaza.nooks(sf, k, kit, rd, rl)    -- after walls: nooks keep off the pool and the builds
		Plaza.wallTops(sf, k, kit, rd, rl)
		Plaza.sky(sf, k, kit, rd)          -- particles, two clouds, fallers
		-- world-only extras from worldK.md go last, on rd / rl
	end
end
```

The call order is fixed, so each stream's draws come in the same order every build. Area 0's builder (base walls) only
calls `Plaza.walls(0, kit, rw, rl)` with a kit that has `pal`, `feature` and no cascade or builds (4.10).

### 4.2 The LEVEL sign: a timber beam on the wall tops, the board hanging from it
Today: a 90 x 16 `Banner` on a 230-long `SignBeam` at +66, with trim, hangers and per-world extras (vines, moss,
icicles, neon drips, cloud balls). Plaza: the same idea, calm. `Plaza.levelSign(sf, k, kit, rl)` builds Model
`LevelSign` in `sf`:
- Where: `zs = signZ(k) + 3.5` (unchanged: -98.5, -350.5, -630.5, -910.5, -1190.5, so the `sign` camera frames it) and
  board centre `yb = Util.TrackY(signZ(k)) + 50` (unchanged).
- Beam: raycast straight down at x = -104 and x = 104, z = zs, from `Util.TrackY(zs) + 150`, 200 long, against `wall`
  only (RaycastParams Include { wall }); `top = max(hitL.Y, hitR.Y)` (the two WallGrass tops; a ray that finds
  nothing counts as `Util.TrackY(zs) + 71`). `SignPad` x2: stone
  blocks 5 x (top + 0.8 - hit.Y) x 5 standing on each hit point at x = +-104, colour `pal.stoneDk`. `SignBeam`:
  236 x 2.4 x 2.4 at (0, top + 0.8 + 1.2, zs), colour `pal.wood`. Two `BeamCap` 2.8 x 2.8 x 0.4 end plates at x = +-118,
  `pal.woodDk`.
- Hanging part, Model `SignHang` (it swings): `LevelBoard` 60 x 13 x 0.6 at (0, yb, zs), colour `pal.wood`;
  `BoardCap` 61.2 x 0.5 x 1.1 on its top edge, `pal.woodDk`; two `SignRope` 0.35 x L x 0.35 at x = +-24 from the cap's
  top up to the beam's underside, colour `pal.rope`; two `RopeHook` 0.5 x 0.6 x 0.5 at the rope tops, `pal.metal`.
  `lively(SignHang, "Swing", rad(1), 6, { Pivot = CFrame.new(0, beamBottom, zs) }, rl)` (pivot's X runs across the canyon,
  so it rocks toward and away from the walker, like today's sign). 10 parts in all.
- Faces: `Plaza.plazaFaces(LevelBoard, ...)` on `Front` and `Back` (both read the same):
  `{ { "LEVEL " .. k, 0.16, 0.2, "body", SUB }, { Config.Worlds[k].Name:upper(), 0.4, 0.5 }, { line3, 0.15, 0.85, "body", lineColour } }`,
  `dash = 0.72`. `line3` = `Util.Format(MinSpeed) .. " SPEED"` in `INK` for k >= 2 (mapcheck looks for the number), and
  `"WALK UP  ·  ROLL DOWN"` in `SUB` for k = 1. No icons, no gradients, the theme's font is not used.
  Then set `PixelsPerStud = 18` on the board's two SurfaceGuis: TextScaled letters stop at 100 px, so at plazaFaces'
  40 px per stud the title of a 13-stud board would stop at 2.5 studs; at 18 it is about 5 studs tall (the panel's
  24-px inset then shows 1.3 studs of timber round it). Boards up to 7 studs tall (the hub's) keep 40.
- Removed: `Banner`, `SignTrim` (incl. world 4's Neon trim), `SignHanger` (ropes and chains), every `SignDecor` extra.

### 4.3 The speed gate's surroundings (k = 2..5): two stone pillars and two cloth banners
The `Gate` part stays exactly as built (ForceField, 220 x 26 x 1.5, colour and CanCollide set by Movement.client).
`Plaza.gatePillars(sf, k, kit, rl)` builds Model `GatePillars` at the gate line `z0 = zoneStart(k)`, one pillar at
x = -97.8 and one at x = 97.8 (inner faces at |x| 95.3 and 96.1: outside the roll zone, backed by the rock). Each pillar,
bottom at `Util.TrackY(z0 + 2.5) - 0.1`, sizes (x, y, z):
`Plinth` 5 x 1.4 x 5 `pal.stoneDk`; `GatePillar` 3.4 x 22 x 3.4 `pal.stone`; `Capital` 4.6 x 1 x 4.6 `pal.stoneDk`;
`LanternBase` 1.8 x 0.35 x 1.8 `pal.metal`; `GateLantern` 1.2 x 1.6 x 1.2 Neon `pal.glow`, `glow(..., 5, 0.3, rl)`;
`LanternCap` 1.7 x 0.45 x 1.7 `pal.metal`; `LanternTop` Ball 0.45 `pal.brass`. 7 parts, 27.4 tall.
On each pillar's downhill face (+z, seen by players walking up), Model `GateBanner`: an iron `BannerBar`
2.8 x 0.18 x 0.18 at 17 above the plinth's bottom, 1.85 off the pillar's centre in +z; `Cloth` 2.4 x 8 x 0.1 hanging
from it in `pal.cloth` with a SurfaceGui on its +z face (PixelsPerStud 40, LightInfluence 0) where `kit.emblem(gui)`
draws one cream (247, 240, 225) shape (like the hub's leaf; worldK.md picks it). `lively(GateBanner, "Swing", 0.12, 4.5,
{ Pivot = <the bar's CFrame> }, rl)`. 3 parts. Gate total: 20 parts, 2 glows, 2 swings.
Nothing else stands within the gate band (|z - z0| < 15, |x| <= 95).

### 4.4 The egg-odds board
Today: `OddsSign` 0.6 x 9 x 13 on the left cliff face, 10 up, rarity lines in rarity colours. Plaza:
`Plaza.oddsBoard(sf, k, kit, rl)` builds Model `OddsBoard` at `zo = signZ(k) - 14` (unchanged: -116, then
zoneStart(k) - 18), on the left wall, facing +x:
- `OddsSign` 0.5 x 9 x 13 at x = -95.6, bottom 4 above `Util.TrackY(zo + 6.5)`, colour `pal.wood` (keeps mapcheck's
  "odds board themed" rule: not dark).
- Two `OddsPost` 0.8 x h x 0.8 at x = -96.5, z = zo +- 6.9, from the ground to 1 above the board's top, `pal.woodDk`;
  `OddsCap` 1.4 x 0.5 x 15.2 across their tops at x = -96.0, `pal.woodDk`; on the cap's middle an `OddsLamp`:
  `LampBase` 0.9 x 0.25 x 0.9 `pal.metal`, `LampGlass` 0.7 x 0.9 x 0.7 Neon `pal.glow` (`glow(..., 5, 0.3, rl)`),
  `LampHat` 1 x 0.3 x 1 `pal.metal`. 7 parts, 1 glow.
- Its panel (SurfaceGui on the `Right` face, PixelsPerStud 40, LightInfluence 0): the cream Plaza panel (Frame
  (247, 240, 225), inset 24 px, UICorner 10, a 3-px rule (201, 174, 132)) with: the egg's name `world.Egg:upper()` in
  LuckiestGuy `INK`, 0.18 tall at y 0.14; a red dash (`PZ.red`, 0.12 x 0.03) at y 0.27; then one row per rarity in
  `Config.RarityOrder` that `world.Odds` has, rows 0.13 tall, evenly from y 0.38 to 0.9: a round dot in the rarity's
  colour (0.6 of the row height, at x 0.12; a 2-px `INK` stroke so white Secret shows), the rarity name upper-case
  left-aligned from x 0.2 to 0.68, the percent ("70%") right-aligned from 0.68 to 0.9, both FredokaOne in `INK`.
  (Rarity colours on cream are unreadable as text, so the colour moves to the dot.)

### 4.5 The finish (world 1), path edges and wall tops
Finish (`Plaza.finish(sf, kit, rl)`, k = 1 only): the existing `Map/Track/FinishLine` (190 x 0.2 x 3 at z -85) gets
`Material = SmoothPlastic`, `Color = pal.stone` (it stops being a white Neon strip; size, place and flags stay). Two
`FinishKerb` 190 x 0.26 x 0.45 lie along it at z = -85 +- 1.725 (`Util.TrackFrame(0, z) * CFrame.new(0, 0.13, 0)`),
`pal.kerb`. At its ends two `FinishBollard` 1.6 x 3 x 1.6 at x = +-97, z = -85, `pal.stoneDk`, each with a `BollardCap`
1.9 x 0.35 x 1.9 `pal.stone` and a `FinishLamp` Ball 0.9 Neon `pal.glow` on top (`glow(..., 5, 0.3, rl)`). 8 parts.

Path-edge nooks (`Plaza.nooks(sf, k, kit, rd, rl)`), replacing the ~27 edge decorations at x +-86..89 (inside the
roll zone today): small hand-built groups at the foot of the cliffs.
- 8 per world, 4 per side. Spot i (i = 0..7): `z = zoneStart(k) - 35 * (i + 0.5) + rd:NextNumber(-6, 6)`,
  `side = i % 2 == 0 and 1 or -1`, ground point `(side * 99, Util.TrackY(z), z)`, facing the path.
- A spot that would come within 20 studs of a gate line, inside the hatch band, within 4 studs of an egg, within
  (pool radius + 4) of a `CascadePool`, within W/2 + 4 of a `WallBuild` on that side, within 10 of the odds board
  (left side) or within 8 of a gate pillar moves 12 studs toward the middle of the zone, up to 3 times, then is
  dropped.
- `kit.nook(at, side, rd, rl)` returns a Model `Nook` of at most 12 parts, every part's world box at |x| >= 95.3,
  at most 9 tall, at most 10 long in z; it may sink into the rock. Plants in it sway.

Wall tops (`Plaza.wallTops(sf, k, kit, rd, rl)`), replacing the ~22 wall-top decorations and the big landmark:
- 6 per world: spot i (i = 0..5) at `z = zoneStart(k) - 23 - 46.7 * i`, `side = i % 2 == 0 and -1 or 1`,
  `x = side * (103 + rd:NextNumber(-2, 2))` (inside the wall loop, so mapcheck's "inside wall" holds).
- The ground point is the WallGrass top under it: raycast down from `Util.TrackY(z) + 150` against `wall` only.
- `kit.wallTop(at, side, rd, rl)` returns a Model `WallTop` of at most 12 parts, 8-18 tall (it reads as the skyline
  from the path), every part at 99 <= |x| <= 109.5. Trees and plants in it sway.

### 4.6 Particles
One box emitter per world, as today, thinner. `Plaza.particles(sf, k, rate)` is the body of the old `buildParticles`
(old lines 391-405: the `Particles` box 184 x 1 x (zoneLen - 20), `PARTICLES[Config.Themes[k].Particles]`) with
`pe.Rate = rate`. Rates: Pollen 4 (was 6), Fireflies 6 (10), Snow 40 (70), Embers 12 (30), Sparkles 6 (14); a world doc
may set its `kit.rate` within +-50% of these. Detail.client still cuts them to 0.35x on low detail. (`PARTICLES` stays
at the cleanup; `buildParticles` goes.)

### 4.7 Sky clouds and fallers
`Plaza.sky(sf, k, kit, rd)`: `Plaza.particles(sf, k, kit.rate)`; two sky clouds (was 3), `skyCloud(sf, Vector3.new(
rd:NextNumber(-70, 70), Util.TrackY(z) + rd:NextNumber(100, 125), z), rd)` at `z = zoneStart(k) - 70` and
`zoneStart(k) - 210` (each + `rd:NextNumber(-15, 15)`); and where `Config.Themes[k].Fall` exists (worlds 1, 2, 4) 24
fallers (was 50): `fallers(sf, Config.Themes[k].Fall, 24, -90, 90, zoneStart(k + 1) + 5, zoneStart(k) - 5, rd)`.
Fallers are the only Plaza parts allowed to drift through the roll zone (tiny flakes, Fall motion, no collision).

### 4.8 Obstacle looks, footing, cover and pebbles (hand-built, decided)
Decision: every obstacle look is rebuilt by hand from plain parts; the Blender looks go. Why: the hub and the plots are
hand-built, and voxel meshes next to them read as another game; the food variants (`Rock_Meatball`, `Rock_CoffeeCup`,
`Log_Baguette`, `Boulder_Pizza`) are the loud brainrot joke the Plaza way drops; one landmark prop is a snowman (a
creature); a hand-built look is sized from its collider, so it always matches the hitbox (the +-25% rule holds by
construction) and takes the area's palette; and it is lighter on phones (5-14 plain parts, no stud Textures).

`Plaza.looks(k, kit, ro, rl)`:
- For each part tagged `Obstacle` whose position (a slider: its `BaseCF` position) is in zone k, in the order of
  `CS:GetTagged("Obstacle")` sorted by `Row`, then by x (so the order never depends on the engine): `m = kit[Kind](c, ro, rl)`;
  `m.Name = "Look"`; every part in it is a `deco` part; `m.Parent = c`; `c.Transparency = 1` (except an `IceBlock`
  whose kit keeps the visible ice, see world 3).
- A slider's look rides along: every part `Anchored = false`, `Massless = true`, one `WeldConstraint` (Part0 = c,
  Part1 = part) parented to the part, exactly like today's boulder look (old lines 703-711).
- Upright looks (Tree, Giant, Landmark) are built with their pivot at the collider's ground point and then `plant(m)`.
  A Rock's stones sit into the ground like its collider (whose bottom is 0.2s under the slope); a Log's look lies on
  the slope in the collider's own frame.
- Size rules (the collider is given; the look must cover it). Build each look in the collider's own frame (pivot at
  its ground point with its yaw), from Balls, Cylinders and Blocks that are not turned about the vertical inside it,
  and let nothing reach more than 0.4 past the collider's X and Z extent: mapcheck measures the look's box in the
  collider's frame from part corners, so a turned block grows the box. Rock (Ball, s = 4-9, centre 0.3s above the
  slope): 2-3 rough stones filling about s x 0.75s x 0.95s. Log (Cylinder 36 x 3.4 x 3.4 along its X): a 36 x 3.2 x 3.2
  trunk with two end discs (0.3 thick, 3.0 across, `pal.cut`) and at most 3 small details within 0.4 of the bark.
  Tree (upright cylinder, height 10s, 3s across): the trunk at the collider's size and a canopy of 3-5 parts whose
  bottom is at least 6s above the ground. Giant (Ball s = 14-18): one big piece of the area's kind about s x 0.8s x s.
  Landmark (Block = 0.92 x the old prop's box): a piece of the area's kind filling that box. RollingBoulder (Ball 9):
  a Ball 8.8 in rock colour plus 2-3 welded chunks. IceBlock (Glass cube 9-12): world 3 decides (the collider is
  visible); its Look is at least the welded snow cap. For Rock, RollingBoulder, Log, Giant and Landmark the look's footprint (its bounding box X x Z in the
  collider's frame) is within 0.75-1.25 of the collider's X x Z (mapcheck, 7.3). At most 10 parts per look (Giant and Landmark 14).
- Moves: tree canopies and plants on a look `Sway` (amp 0.02-0.03, period 5-7, pivot at the foot). Rocks, logs and
  boulders do not move except the sliders, which Obstacles.lua carries.

`Plaza.footing(c, k, kit, ro)` (called by `Plaza.looks` for each collider), replacing 2 Footing slabs, 5-12 cover
pieces (2 parts each) and 2-4 pebbles per obstacle:
- A standing obstacle (not a Log, not a slider): one `Footing`, a flat slab 0.3 thick, (w + 2.5) x (d + 2.5) where w x d
  is the look's bottom from `plant` (Rock and Giant: the collider's s x s), turned with the obstacle's yaw, lying on the
  slope 0.05 up, colour `pal.patch`; and 4 `Cover` pieces from `kit.cover(at, ro)` at angles 0, 90, 180, 270 degrees
  (+ `ro:NextNumber(-20, 20)` each) and distance (max(w, d) / 2 + 1) from the centre.
- A Log: no Footing; 4 `Cover` pieces along it at +-0.3 x 36 along its axis, one on each side, 2.3 off the axis.
- A slider: one `SweepTrack`, a flat strip (2 * hw - 2) x 0.3 x 10 (14 under ice) across the path at its row, colour
  `pal.track` (Glass `pal.ice` under ice).
- A Cover piece whose centre falls in a gate band, the hatch band or an egg ring (4.0) is mirrored through the
  obstacle's centre; if it is still inside one it is left out.
- All are direct children of `Map/Track/Obstacles` named exactly `Footing`, `Cover`, `SweepTrack` (mapcheck's
  "obstacle in the ground" counts them by name: at least 1 Footing and 4 Cover per standing obstacle, a track per
  slider). A Cover piece is 1-2 parts, at most 2.2 tall.
- Pebbles: none.

### 4.9 Canyon walls
| Piece today | Plaza |
|---|---|
| `Cliff` chunks (colliders), their colours | unchanged (gameplay; drng) |
| `WallGrass` (collides), `WallGrassEdge` tongues | unchanged |
| `Strata` bands (3 heights, no random draws) | kept as built, colours unchanged (the strip skips them) |
| Features: Vines, Roots, Crystals, Veins, Pillars (every 18-40 studs, ~140-350 parts per area) | one `kit.feature` every 48 studs per wall, at most 10 parts each |
| `WallLedge` floating shelves (15-23 per area) | removed |
| Cascades: one per wall per area (2 per area, ~30 parts each) | one per area |
| Wall builds: 8 per area (4 spots x 2 walls, two kinds) | 2 per area, one of each kind |

`Plaza.walls(k, kit, rw, rl)` does all of it for area k:
- `Plaza.wallSeg(i)` (new, written with these helpers) returns WALL DESIGN's `on` object for wall-loop segment i with
  the same `at(d)`, `rock(d, y)` and `stick(props, d, y, out, extra)` as the old loop (old lines 1909-1923, using
  `rayWall`), plus `on.d(z)` = the distance along a canyon wall at z and `on.inward`. Segment 4 is the right canyon wall
  (x 110, from z -70 uphill), segment 6 the left (x -110, from the summit downhill); 8, 1, 2 and the steps 3 and 7 are
  the base's walls.
- Order inside `Plaza.walls`: the two builds, then the cascade, then the features (so features can keep off both).
- Features: on each wall segment of the area (areas 1-5: segments 4 and 6 within the zone, and for area 5 also
  segment 5, the summit's end wall; area 0: 4.10), `d` starts 20 studs into the stretch and steps
  `48 * rw:NextNumber(0.85, 1.15)` until 20 studs before its end; at each `kit.feature(on, d, g, top, rw, rl)` with
  `g = Util.TrackY(z)` and `top = wallHeight(z)` at that spot. A feature is skipped within 14 studs (in z) of the
  cascade's sheet or within W/2 + 6 of a built `WallBuild`'s centre on the same wall. Every part goes under `design`
  (`on.stick` puts it there), hugs the rock (|x| >= 89; below 30 studs over the slope |x| >= 95.3), and is at most 10
  parts. About 11 per area.
- The cascade: `cascade(on, on.d(c.z), Util.TrackY(c.z), wallHeight(c.z), w, rw)` with `on = Plaza.wallSeg(c.side > 0
  and 4 or 6)`, `c = kit.cascade`, `w = { Cascade = Config.Themes[k].Wall.Cascade, CascadeColor = c.water,
  Bands = { c.rim, c.rim, c.rim } }` (old function, own stream; its style stays the theme's, so mapcheck's cascade
  checks hold). `c.z` lies in the zone's middle half (zoneStart(k) - 70 to zoneStart(k) - 210) and 30+ studs from the
  builds on its side. Its pool lies on the floor at the wall's foot and reaches into the roll zone as a flat disc
  (top 0.4) with a rim of stones 1.2-2 tall: the cascade (rim, splash) is the one standing exception at a wall foot,
  as today, and worldK.md must put it where no egg ring or obstacle is within 12 studs.
- Builds: for each entry of `kit.builds`, `Plaza.wallBuild(k, b.side, b.z, b.style, b.W, b.H, b.up, b.out, b.draw)`.
  The ground build (`up = 0`) stands against the rock in the zone's downhill half, the face build (`up = 30`, so
  nothing of it is below 30 over the slope except struts hugging the rock) in the uphill half, on opposite walls. `wallBuild`
  is the old `build()` (old lines 1840-1903) rewritten for this: no `S` scale (draw at full size), no deleting (the strip
  already did), the reach line is `hw - 12` for `up >= 30` and 95.3 otherwise, and `out` is how far the outermost face
  (not the middle) of any piece reaches off the rock. It makes Model `WallBuild` (attribute `Style`) under `design`,
  one `BuildRock` slab (W + 2) x (H + 1 - foot) x 8 in the hit rock's colour (foot = -7 for a face build, -3 on the
  ground), then calls `draw(b)` with `b.put(props)` (`At`, `Turn`, full-size `Size`), `b.span(props, p0, p1)`,
  `b.at(x, y, z, turn)` and `b.floor(x)` as the old ones. W at most 24, H at most 20, 20-40 parts each.
  No creature builds: `FrozenBrainrot`, `DragonSkull`, `GoldWings` are replaced, and `LairGate` loses its dragon-lair
  theme (worldK.md decides what replaces each).

### 4.10 The base's own walls (area 0)
Today the hub's walls wear world 1's wall design: ~30 vine strands (10 parts each), ~15 floating grass ledges, strata.
Plaza (world 1 task, second step): strata kept; vines and ledges stripped; `Plaza.walls(0, kit0, rw, rl)` places
`kit0.feature` (world 1's climbing plant in the hub's colours, `PZ.leaf`, `PZ.leaf2`, `PZ.leaf3`, blossoms
(255, 255, 255) and (255, 199, 214)) every 48 studs along segments 8, 1 and 2 (the steps 3 and 7 are too short for
the 20-stud margins), about 11 in all; no cascade, no builds. The base's cliffs, grass and edges stay; the hub's sky clouds and petals (`Stadium/Hub`) stay.

### 4.11 What is removed, per world (summary)
The old LEVEL sign and its extras, the old odds board, world 2's 14 lantern posts with lights, world 4's lava streams,
pools and crust plates on the path (about 280 parts), world 5's two sky beams, about 50 Blender decorations, every
Blender obstacle look and its food variants, pebbles, the old footing and cover, the old wall features, every
ledge, one of the two cascades, six of the eight wall builds, one sky cloud and 26 fallers per world. Not touched by
a world task: `Map/Eggs` (the egg models, their labels, the spot under each egg and the rolling egg's look are the
separate eggs task; their places and sizes are pinned like everything in 2.1). A world doc may add
back a small, calm version of its signature (say, a lava channel at the foot of a wall in world 4) only within
section 6's budget and the rules of 4.0.

## 5. Palettes

### 5.1 Config.Themes does not change
No `Config.Themes` value changes in this project (2.2 rule 3). In particular `Grass` and `Soil` stay: they paint the
floor strips and their 40-stud blends (so a change would leak into the next area), the soil under each zone, the wall
grass and its edges (mapcheck 219 wants `WallGrass` = the zone's `Grass`), and the cliff tint (mapcheck 222 compares
cliffs with the zone's `Soil`). They already carry each world's identity, and world 1's grass (110, 210, 80) is the
hub's ground colour (`Map/Ground`, old line 1363). Plaza colours apply to new pieces only.

The hub-to-world-1 seam stays clean because: the ground colour is continuous (hub ground = world 1 floor); world 1's
palette is the hub's `PZ` (stone, kerb, timber, leaf greens); the finish (z -85, 4.5) uses the hub's stone and kerb
colours, 21 studs past the hub's path gate (z -64); the base's walls (area 0) and world 1's walls share their strata and
the same climbing plant (4.10).

### 5.2 The area palettes (Task 0 writes this table, in the shared block of PLAZA AREAS)
Muted versions of each identity. Every non-Neon Plaza part has HSV saturation <= 0.75 (checked, 7.3; the hub's red
roof colour `PZ.red` is 0.72, the most a part may carry); the brightest colours (blooms, `cloth`, `glow`, `ember`) are
small accents, and `ember` and the lava `water` are for Neon parts only. Keys every helper may use: `stone`, `stoneDk`, `kerb`,
`wood`, `woodDk`, `rope`, `metal`, `brass`, `glow`, `cloth`, `patch`, `track`, `rock`, `rockDk`, `bark`, `cut`,
`leaf`, `leaf2`, `leaf3`, `bloom` (a list), `water`, `rim`; world-only keys are listed with them.

```lua
-- the areas' own muted colours (design/shared.md section 5); 0 = the base's walls, which wear the hub's
local PZ = Plaza.PZ
Plaza.palette = {
	[0] = { stone = PZ.stone, stoneDk = PZ.stoneDk, kerb = PZ.kerb, wood = PZ.wood, woodDk = PZ.woodDk, rope = C(190, 165, 120),
		metal = PZ.iron, brass = PZ.brass, glow = PZ.glow, cloth = C(134, 178, 116), leaf = PZ.leaf, leaf2 = PZ.leaf2, leaf3 = PZ.leaf3,
		bloom = { C(255, 255, 255), C(255, 199, 214), C(255, 224, 138) } },
	{ -- 1 Grassy Base: grass and flowers (the hub's own colours)
		stone = PZ.stone, stoneDk = PZ.stoneDk, kerb = PZ.kerb, wood = PZ.wood, woodDk = PZ.woodDk, rope = C(190, 165, 120),
		metal = PZ.iron, brass = PZ.brass, glow = PZ.glow, cloth = C(134, 178, 116), patch = C(136, 139, 67), track = C(124, 180, 74),
		rock = C(150, 145, 140), rockDk = C(124, 120, 116), bark = PZ.woodDk, cut = C(222, 186, 132),
		leaf = PZ.leaf, leaf2 = PZ.leaf2, leaf3 = PZ.leaf3, bloom = { C(255, 255, 255), C(255, 199, 214), C(255, 224, 138) },
		water = C(128, 186, 222), rim = C(150, 145, 140) },
	{ -- 2 Pine Forest: pines and timber
		stone = C(176, 170, 152), stoneDk = C(140, 135, 118), kerb = C(150, 140, 118), wood = C(150, 100, 62), woodDk = C(96, 64, 40),
		rope = C(175, 150, 105), metal = C(70, 64, 58), brass = C(190, 150, 84), glow = C(255, 226, 170), cloth = C(96, 128, 86),
		patch = C(92, 96, 52), track = C(64, 120, 60), rock = C(128, 124, 112), rockDk = C(100, 98, 90), bark = C(96, 64, 40),
		cut = C(196, 160, 110), leaf = C(58, 110, 72), leaf2 = C(74, 128, 84), leaf3 = C(46, 92, 60),
		bloom = { C(236, 220, 170), C(214, 160, 110) }, moss = C(96, 140, 80), water = C(100, 170, 210), rim = C(128, 124, 112) },
	{ -- 3 Frozen Cliffs: snow and ice
		stone = C(196, 204, 214), stoneDk = C(150, 162, 178), kerb = C(170, 180, 194), wood = C(170, 140, 110), woodDk = C(110, 88, 70),
		rope = C(205, 195, 175), metal = C(84, 90, 100), brass = C(190, 170, 120), glow = C(255, 244, 214), cloth = C(150, 180, 205),
		patch = C(206, 219, 234), track = C(200, 226, 240), rock = C(150, 158, 170), rockDk = C(120, 128, 140), bark = C(110, 88, 70),
		cut = C(205, 185, 150), leaf = C(74, 110, 96), leaf2 = C(90, 126, 110), leaf3 = C(60, 96, 84), bloom = {},
		snow = C(244, 247, 250), ice = C(200, 226, 240), iceDk = C(160, 196, 220), water = C(196, 226, 240), rim = C(150, 158, 170) },
	{ -- 4 Volcano Ridge: dark rock and lava
		stone = C(110, 100, 96), stoneDk = C(78, 70, 68), kerb = C(92, 84, 80), wood = C(92, 70, 58), woodDk = C(60, 46, 40),
		rope = C(120, 110, 100), metal = C(58, 54, 56), brass = C(170, 130, 80), glow = C(255, 170, 90), cloth = C(150, 72, 52),
		patch = C(52, 44, 42), track = C(60, 49, 46), rock = C(70, 60, 58), rockDk = C(48, 42, 42), bark = C(60, 46, 40),
		cut = C(150, 110, 80), leaf = C(90, 100, 70), leaf2 = C(104, 112, 80), leaf3 = C(76, 86, 60), bloom = {},
		basalt = C(88, 78, 74), ash = C(110, 104, 100), ember = C(255, 120, 50), water = C(230, 96, 40), rim = C(48, 42, 42) },
	{ -- 5 Sky Peak: white stone and gold
		stone = C(242, 238, 228), stoneDk = C(214, 206, 190), kerb = C(226, 218, 200), wood = C(196, 160, 110), woodDk = C(150, 116, 76),
		rope = C(226, 206, 160), metal = C(150, 128, 90), brass = C(214, 178, 98), glow = C(255, 244, 205), cloth = C(224, 206, 150),
		patch = C(240, 238, 230), track = C(214, 238, 206), rock = C(226, 220, 206), rockDk = C(196, 188, 170), bark = C(150, 116, 76),
		cut = C(230, 206, 160), leaf = C(150, 196, 140), leaf2 = C(170, 210, 160), leaf3 = C(128, 176, 120),
		bloom = { C(255, 255, 255), C(255, 236, 170) }, gold = C(214, 178, 98), goldDk = C(176, 142, 74), cloud = C(250, 250, 252),
		water = C(250, 236, 190), rim = C(226, 220, 206) },
}
```

Sign colours are the same in every area (the hub's): board timber `pal.wood`, cream panel (247, 240, 225), rule
(201, 174, 132), letters `INK` (59, 42, 29) and `SUB` (110, 90, 68), dash `PZ.red` (217, 71, 60). A world doc may add
keys to its own palette entry, never change a shared key's meaning.

## 6. Budgets

An area's look parts are the BaseParts of these groups (gameplay parts are fixed and not counted):
- **dressing**: everything under `Map/Stadium/World<k>`;
- **obstacles**: the parts of every `Look` under a collider in zone k, plus `Footing`, `Cover`, `SweepTrack` in zone k;
- **walls**: everything under `Map/WallDesign` in area k (kept `Strata` included) plus the `WallGrassEdge` parts of
  `Map/Wall` in area k.

| Group | World area (1-5) max | Base walls (area 0) max | Expected |
|---|---|---|---|
| dressing | 260 | - | sign 10, odds 7, gate 20 or finish 8, nooks 8 x <= 12, wall tops 6 x <= 12, particle box 1, clouds 2 x <= 6, fallers 24 |
| obstacles | 15 per collider in the zone (W1 10 colliders: 150; W5 19: 285) | - | look 5-10, footing 1, cover 4 x 1-2 |
| walls | 450 | 400 | kept strata 72-105 and edges 96-140, features ~11 x <= 10, cascade 30-32, builds 2 x <= 40 |
| area total | 900 | 400 | about 700-850 (today about 1,100-1,700 per world) |

Per piece: nook <= 12 parts, wall top <= 12, feature <= 10, look <= 10 (Giant and Landmark <= 14), cover piece <= 2,
wall build 20-40, LEVEL sign 10, gate 20, finish 8, odds board 7.

Phone limits per area (all in mapcheck, 7.3): Neon parts <= 24 (a Lava or Light cascade alone has about 12);
PointLights <= 2 (Range <= 16, Brightness <= 1); ParticleEmitters <= 4 (the box, the cascade's two, one extra);
Glass parts <= 40 (world 3's ice; the IceBlock colliders are gameplay and not counted); `Lively` movers <= 60;
`Glow` parts 2-12; no `WorldSound` other than the cascade's own; no MeshParts, Textures or Decals.

Stud textures: mapcheck's limit is < 6000 `Studs` Textures in Map and Plots (old line 354). Only MeshParts get them, and
Plaza adds none, so every switched area lowers the count (its Blender props go). Plain parts get stud surfaces from
the STUDS pass, which do not count. Shadows: Stadium and WallDesign parts cast none (STUDS-section pass); obstacle
looks keep their shadows (they ground the obstacle; at most 10 x 19 parts in the busiest zone).

## 7. The mapcheck plan

### 7.1 Checks that stay as they are and also bind Plaza areas
Line numbers are today's `build/mapcheck.luau`. These run for every area, legacy or Plaza, and the Plaza build must
pass them unchanged: tags (25-29); decor flags in Stadium (31-35); path, soil, unbroken ground (37-61); leftovers
(62-66); gates (67-74); obstacle kind and on the path (76-83); materials (85-91); eggs (93-151); no arches (153-160);
shop (161-181); flat wall grass (183-199); logs at angles (201-209); zone colours of WallGrass, edges and cliffs
(211-225); fly keys, rigs (227-254); wall loop, inside the wall, wall rays, summit (256-305: Plaza parts outside
WallDesign must have their Position inside the loop, so wall tops stay at |x| <= 109.5); base wall and plots
(307-331); studs and the stud budget (333-354); voxel props in `RS.Models.Props` (356-369: they stay as sizing
templates); no area filters (422-423); lava area in Config (426-428); giant size and one per area (450-456, 461); open
mountain, ground to the cliffs, cliffs are walls, gates span (463-485); ground colours and fades (487-505); ragged
wall grass (507-513); no text on gates (552); odds board not dark (553-555: the Plaza `OddsSign` is timber); hub,
treadmills, plots (557-856); landmarks (858-877); wall design visual, hugs the cliffs, strata >= 20 per area
(879-900); rows and lanes (907-956); each cascade's shape, style, pool, rim, flow, sheet, animation (961-1010: Plaza
cascades come from the old `cascade()`); wall-top decor on the grass and no decor in a pool (1024-1041, old pieces
only); box collision, no shadows (1044-1057); finish reaches the cliffs (1059-1074); obstacle planted (1076-1103, old
models only); obstacle in the ground (1104-1126: Plaza `Footing`/`Cover`/`SweepTrack` keep the names and counts);
lively motions and atomic models, glows (1135-1148); clouds drift (1158); lively area: >= 8 sway/bob/spin/smoke,
6 hovering eggs, exactly 1 swing (1160-1162: a Plaza area meets it with its nooks, wall tops, trees, eggs and its one
`SignHang`); world sound settings (1172-1178); wall build on its rock (1199).

### 7.2 Old look checks that a Plaza area skips (Task 0 adds every guard)
| Check (name in mapcheck) | Lines | Guard |
|---|---|---|
| themed variants used | 370-372 | wrap in `if not anyPlaza then ... end` (the variants disappear area by area) |
| obstacle looks | 376-391 | first line inside the loop: `if plaza(Util.WorldAt(o.Position)) then continue end` |
| decor set, decor in its area's set, decor clear of the path's middle, decor is big, decor is untouchable, decor count | 395-420 | first line inside `for k`: `if plaza(k) then continue end` |
| no straight cracks, lava has a crust, lava winds, lava flows | 429-448 | wrap in `if not plaza(lavaK) then ... end` |
| giant in its theme | 457-458 | `if not plaza(k) then check(...) end` (giant size stays) |
| lava core, lava plates and embers | 516-525 | wrap in `if not plaza(lavaK) then ... end` |
| level sign, sign up high, sign board themed, sign beam reaches the walls, sign hangs from the beam, sign gives the speed | 531-551 | first line inside `for k`: `if plaza(k) then continue end` |
| wall feature | 901-905 | `if not plaza(k) then ... end` inside the loop |
| wall ledges | 1011 | `if not plaza(k) then check(...) end` |
| a cascade down each wall | 1012-1015 | `if not plaza(k) then ... end` inside the loop |
| wall-top decor (>= 30 in the whole map) | 1022, 1027-1028, 1042 | count per area: `onWallIn[Util.WorldAt(p.Position)] += 1` next to `onWall += 1`; line 1042 becomes `for k = 1, NW do if not plaza(k) then check("wall-top decor", (onWallIn[k] or 0) >= 6, ...) end end` |
| lively tally | 1139 | insert before it: `if x.Name == "GateBanner" then continue end` (a gate's banners hang just downhill of the border, in the area below; the Plaza block checks them by name) |
| falling, glows | 1163-1165 | `if not plaza(k) then ... end` around both (Plaza: 24 fallers, 2-12 glows, 7.3) |
| world sounds | 1186-1188 | replaced by the code below |
| wall build in its theme | 1198 | `if not plaza(k) then check(...) end` |
| wall builds | 1206-1211 | `if not plaza(k) then ... end` inside the loop |

World sounds, replacing old lines 1186-1188 (a source kind must exist only while an old area still provides it; a
Plaza cascade keeps its style, so it keeps its Waterfall or LavaFall sound):

```lua
local needs = {}
for k = 1, NW do
	local t = Config.Themes[k]
	if t.Wall.Cascade == "Water" then needs.Waterfall = true end
	if t.Wall.Cascade == "Lava" then needs.LavaFall = true end
	if not plaza(k) and t.Props == "Lava" then needs.LavaPool = true end
	if not plaza(k) and (table.find(t.Decor.Big or {}, "Deco_Campfire") or table.find(t.Wall.Builds, "LairGate")) then needs.Fire = true end
end
for name, n in pairs(sources) do
	check("world sounds", (n > 0 or not needs[name]) and (loops[name] or 0) == n, ("%s: %d sounds for %d sources"):format(name, loops[name] or 0, n))
end
```

With every switch false, each guard is a no-op and mapcheck returns exactly what it returns today.

### 7.3 The Plaza checks (Task 0 writes the block; it is idle until an area is switched)
One block at the end of the file, just before `return failure or "PASS"`:

```lua
-- the map remake (.superpowers/sdd/2026-10-30-worlds-plaza/design/shared.md section 7): the checks of every area built
-- the Plaza way (Config.Map.PlazaAreas); world tasks add their two wall build styles to PLAZA_BUILDS and their own
-- checks to WORLD
do
	local PLAZA_BUILDS = { {}, {}, {}, {}, {} } -- [k] = { "<ground build style>", "<face build style>" }
	local WORLD = {} -- [k] = function(k, roots) ... end
	<helpers below>
	for k = 0, NW do
		if not plaza(k) then continue end
		<the checks below, for area k>
		if WORLD[k] then WORLD[k](k, roots) end
	end
end
```

Helpers (exact; they hold the subtle parts):

```lua
	local BAN = {} -- creature words (the owner's rule: no animals, figures, remains, wings)
	for w in ("skull bone bones skeleton wing wings feather feathers snowman snowmen nostril fang fangs horn horns eye eyes"
		.. " tooth teeth claw claws tail beak paw paws brainrot dragon statue figure mascot animal bird fish bunny rabbit cat"
		.. " dog bear fox deer owl bee butterfly frog duck squirrel creature monster ghost face head mouth nose ear ears halo"):gmatch("%a+") do
		BAN[w] = true
	end
	for _, b in ipairs(Config.Brainrots) do BAN[b.Name:lower()] = true end -- (a brainrot's model keeps its name when cloned)
	local function creature(name) -- by whole words: "GateLantern" is gate + lantern, so "Thorn" never matches "horn"
		if BAN[name:lower()] then return true end
		for w in name:gsub("(%l)(%u)", "%1 %2"):gsub("[^%a]+", " "):lower():gmatch("%a+") do
			if BAN[w] then return true end
		end
		return false
	end
	local function areaOf(x) -- a slider by its BaseCF, a Model by its box, a part by its position
		local base = x:GetAttribute("BaseCF")
		return Util.WorldAt(base and base.Position or x:IsA("Model") and x:GetBoundingBox().Position or x.Position)
	end
	local slope, up = Util.TrackFrame(0, M.FootZ).Position, Util.TrackFrame(0, M.FootZ).UpVector
	-- does a part's box reach the roll zone: over the floor at |x| <= 95, 0.6 to 30 studs over the slope (measured
	-- square to the slope, so a flat slab lying on it never counts)?
	local function inRollZone(p)
		local x0, x1, h0, h1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
		local s = p.Size / 2
		for i = 0, 7 do
			local c = p.CFrame * Vector3.new((i % 2 * 2 - 1) * s.X, (i // 2 % 2 * 2 - 1) * s.Y, (i // 4 * 2 - 1) * s.Z)
			local h = (c - slope):Dot(up)
			x0, x1, h0, h1 = math.min(x0, c.X), math.max(x1, c.X), math.min(h0, h), math.max(h1, h)
			z0, z1 = math.min(z0, c.Z), math.max(z1, c.Z)
		end
		return x1 > M.TrackX - hw and x0 < M.TrackX + hw and h1 > 0.6 and h0 < 30 and z0 < M.FootZ and z1 > Util.TopZ
	end
	local function inBand(pos) -- a gate band, the hatch band or an egg ring: no Cover there
		if pos.Z > M.FootZ - 45 then return true end
		for j = 2, NW do if math.abs(pos.Z - zoneStart(j)) < 15 then return true end end
		for _, e in ipairs(CS:GetTagged("EggPedestal")) do
			if Vector3.new(pos.X - e.Position.X, 0, pos.Z - e.Position.Z).Magnitude < 4 then return true end
		end
		return false
	end
```

`roots` for area k (section 6's groups): `roots.dressing` = the children of `Map.Stadium.World<k>`; `roots.obstacles` =
the `Look` Model of every collider with `areaOf(o) == k` plus the `Footing`, `Cover`, `SweepTrack` children of
`Map.Track.Obstacles` in area k; `roots.walls` = the children of `Map.WallDesign` with `areaOf == k` plus the
`WallGrassEdge` parts of `Map.Wall` in area k. "Plaza parts" below = every BasePart in or under those roots.

| Check name | Areas | Rule (fails with the full name of the first offender) |
|---|---|---|
| `plaza decor flags` | 0-5 | every Plaza part has CanCollide, CanTouch and CanQuery false |
| `plaza roll zone clear` | 1-5 | `inRollZone(p)` is false for every part of `roots.dressing` and `roots.walls` except parts under a `Cascade` Model, parts tagged `Lively` with `Motion` = `Fall`, and invisible parts (Transparency 1: the particle box); and for every `Footing` and `SweepTrack` |
| `plaza cover clear of the bands` | 1-5 | no `Cover` part has `inBand(Position)` |
| `plaza look` | 1-5 | every collider in the area has exactly one child Model `Look` with at least one part, at most 10 parts (14 for Giant and Landmark) |
| `plaza slider look welded` | 1-5 | every part of a slider's `Look` is unanchored, Massless, and has a WeldConstraint whose Part0 is the collider |
| `plaza look covers its collider` | 1-5 | Rock, RollingBoulder, Log, Giant, Landmark: the Look's parts' corners in the collider's frame (`BaseCF` for a slider) span a footprint (X span x Z span) within 0.75-1.25 of the collider's `Size.X * Size.Z` |
| `plaza look planted` | 1-5 | Tree, Giant, Landmark: old lines 1088-1101's gap test on the Look's parts: the downhill edge of its bottom between 0 and 0.5 under the slope |
| `plaza level sign` | 1-5 | `World<k>` has Model `LevelSign` with `SignBeam` (Size.X >= `canyonW`, above the board), `LevelBoard` (centre >= 40 over the slope at its z) carrying a TextLabel "LEVEL k" and, for k >= 2, one containing `Util.Format(MinSpeed)`, and Model `SignHang` tagged `Lively`, Motion `Swing`, CFrame `Pivot` |
| `plaza odds board` | 1-5 | `World<k>` has an `OddsSign` at x < -95 whose labels include `world.Egg:upper()` and exactly one "N%" label per entry of `world.Odds` |
| `plaza gate pillars` | 2-5 | `World<k>` has 2 `GatePillar` parts within 2 studs of z `zoneStart(k)` at |x| >= 96, 2 `GateLantern` parts tagged `Glow`, 2 `GateBanner` Models tagged `Lively` with Motion `Swing` |
| `plaza finish` | 1 | `Map.Track.FinishLine` is still 190 x 0.2 x 3 at z -85 and not Neon; 2 `FinishKerb`, 2 `FinishLamp` tagged `Glow` |
| `plaza cascade` | 1-5 | exactly one `Cascade` Model in the area; its `CascadePool` is 12+ studs (XZ) from every egg and every non-slider collider, and 12+ studs in z from every slider's row |
| `plaza wall builds` | 1-5 | exactly two `WallBuild` Models in the area, one each side of x = 0, each with a `BuildRock`, 20-40 parts, `Style` in `PLAZA_BUILDS[k]` |
| `plaza nooks and wall tops` | 1-5 | 4-8 `Nook` Models (<= 12 parts each) and 3-6 `WallTop` Models (<= 12 parts each) in `World<k>`; each WallTop's pivot within 0.3 of the WallGrass top straight under it (raycast like old line 1029, `wallRay`) |
| `plaza falling` | 1-5 | where `Config.Themes[k].Fall` exists, `life[k].Fall` >= 20; else none |
| `plaza glows` | 1-5 | `glowing[k]` between 2 and 12 |
| `plaza palette` | 0-5 | every Plaza part that is not Neon: `select(2, p.Color:ToHSV()) <= 0.75` |
| `no creatures` | 0-5 | `creature(name)` is false for every Plaza part and every Model in the roots (and the roots themselves) |
| `plaza budget` | 0-5 | section 6: dressing <= 260, obstacles <= 15 x the area's colliders, walls <= 450 (area 0: 400), total <= 900 (area 0: 400) |
| `plaza phone limits` | 0-5 | in the roots: Neon parts <= 24, Glass parts <= 40, PointLights <= 2 (each Range <= 16, Brightness <= 1), ParticleEmitters <= 4, instances tagged `Lively` <= 60, no MeshPart, Texture or Decal, no Sound outside a `Cascade` |

How the clearances the playtests rely on are covered: the 15 studs either side of each gate (`gate.luau`), the
bottom 45 studs of zone 1 (`hatch.luau`), sweeper tracks and egg spots all lie inside the roll zone, where
`plaza roll zone clear` lets nothing stand but an obstacle's own look, footing and cover, the fallers and the one
cascade; `plaza cover clear of the bands` keeps cover out of the gate bands, the hatch band and the egg rings; and
`plaza cascade` keeps the pool 12 studs from eggs and colliders. The colliders themselves never move (fingerprint).

`life`, `glowing`, `canyonW`, `wallRay`, `design` and `obstacleFolder` are mapcheck's existing top-level locals (old
lines 1134, 479, 1019, 882, 1079). After the cleanup (1.5) the block runs for all areas, `PLAZA_BUILDS` and `WORLD`
stay, and `no creatures` also runs over all of `workspace.Map`.

### 7.4 How a world's checks switch on
With its switch false nothing in 7.3 runs for that area and 7.2's guards keep its old checks on. Flipping
`Config.Map.PlazaAreas[k]` turns its old look checks off and every Plaza check on, in the same mapcheck run. The world
task, in the same commit as its builder: fills `PLAZA_BUILDS[k]`, adds `WORLD[k]` with the checks its worldK.md
names (for example world 3's ice look), and runs mapcheck with the switch both off (the old checks still pass: the
builder only runs when switched on) and on.

## 8. Screenshot protocol

### 8.1 The views
Use the Mac's views exactly: `build/cameras.luau` (also listed in `.superpowers/sdd/2026-10-30-worlds-plaza/cameras.md`),
six per world: `foot`, `top`, `above`, `sign`, `wall`, `egg`. Shoot as there: FieldOfView 70,
`CFrame.lookAt(eye, target)`, CameraType Scriptable (back to Fixed after), the same Studio window size as the
before-shots (2260 x 768), edit mode right after a full rebuild (`tools/push.py build/map.luau`), so Life is at rest
and every area shows its build pose.

### 8.2 New views (Task 0 adds them to `build/cameras.luau` and takes their before-shots before touching map.luau)
- `odds`, one per world (the new odds board is not in any of the six): eye `(-72, Y + 8, zo)`, target
  `(-95.6, Y + 7.1, zo)` with `zo = signZ(k) - 14` and `Y = Util.TrackY(zo)`. Numbers: world 1 eye (-72, 17.9, -116)
  target (-95.6, 17.0, -116); world 2 eye (-72, 71.9, -368) target (-95.6, 71.0, -368); world 3 eye (-72, 131.9, -648)
  target (-95.6, 131.0, -648); world 4 eye (-72, 191.9, -928) target (-95.6, 191.0, -928); world 5 eye
  (-72, 251.9, -1208) target (-95.6, 251.0, -1208).
- Two hub views for area 0 (stored as `cameras.hub = { walls = ..., side = ... }`): `walls` eye (0, 22, -100) target
  (0, 30, 40) (from just inside world 1, over the finish and the hub, to the base's back and side walls: also the seam
  view); `side` eye (-60, 12, -40) target (149, 40, -10) (the east base wall over the shop).

### 8.3 Naming and pairing
- Before: `shots/world<k>-<view>-before.png` (the Mac's, already there; Task 0 adds `world<k>-odds-before.png` and
  `hub-walls-before.png`, `hub-side-before.png`).
- After: `shots/world<k>-<view>.png` and `shots/hub-<view>.png`, in the same folder
  `.superpowers/sdd/2026-10-30-worlds-plaza/shots/`. Each after-shot pairs with the before-shot of the same name plus
  `-before`. A retake overwrites the after-shot; before-shots are never overwritten.
- When an area is switched, take its 7 views (6 + `odds`); also retake the previous world's `top` view (its eye
  stands in this area). Area 0: `hub-walls`, `hub-side` and world 1's `above`.

### 8.4 Review rule (the builder does it before calling an area done; the owner then gets the pairs)
Open each pair (Read both PNGs) and write one line per view in the task report: what changed and whether it passes.
A view passes when:
1. the world still reads as itself (its palette and signature: grass and flowers; pines and timber; snow and ice; dark
   rock with a little lava light; white stone and gold);
2. it is calmer than before: fewer pieces, and no more than 8 standing pieces along the edges per 100 studs of path
   in the `foot` and `top` views (count them);
3. nothing stands on the floor where players walk or eggs roll, except obstacles (with their cover) and the one
   cascade's pool at a wall's foot;
4. no creature or creature remains, no saturated colour, Neon only on small lamps and glow points;
5. signs are cream boards with walnut letters and a short red dash, readable in `sign` and `odds`;
6. the materials and finish match the hub shots (`.superpowers/sdd/2026-10-29-hub-plaza/shots/hub-1-...png`,
   `hub-2-...png`, `hub-3-...png`): studded plastic, timber, light stone;
7. obstacles and eggs stand exactly where they stood (compare the `foot`, `top`, `egg` pairs; the fingerprint is the
   real proof).
A view that fails is fixed and retaken before the area is done.

## 9. Order of work inside a world task, and definition of done

### 9.1 Task 0 (groundwork) in order
1. Fingerprint additions (2.5); rebuild the untouched map; run the fingerprint; its first 7 lines must equal
   `fingerprint-baseline.txt`; append the `Solids=` and `Tags=` lines to that file.
2. Cameras (8.2): add the `odds` and `hub` views to `build/cameras.luau` and `cameras.md`; take the 7 new before-shots.
3. `Config.Map.PlazaAreas` (1.1), all false; push Config.
4. map.luau: the stream parameters (3.3); the `Plaza` table with the moved helpers (3.2); the hub-and-treadmills block
   (3.2); the PLAZA AREAS section with the strip, the palette table (5.2) and the build loop (1.2).
5. mapcheck.luau: the `PLAZA` switch (1.3), every guard of 7.2, the Plaza block of 7.3.
6. Rebuild; fingerprint equal (9 lines); mapcheck PASS; all playtest checks PASS (`tools/playtest.py`, every file in
   `build/checks/`); retake every view (30 world views + 5 odds + 2 hub) and confirm each equals its before-shot.
7. Smoke test of the switch, not committed: set `PlazaAreas[1] = true` with a stub `Plaza.build[1] = function() end`,
   rebuild, confirm world 1 is stripped (no Blender props, no old sign) while the fingerprint stays equal, then set it
   back to false and remove the stub.

### 9.2 A world task (k = 1..5; world 1 also does area 0 as a second round of steps 3-9)
1. Read shared.md and worldK.md; open the area's before-shots.
2. World 1 only: write the shared helpers of section 4 (`Plaza.levelSign`, `Plaza.oddsBoard`, `Plaza.gatePillars`,
   `Plaza.finish`, `Plaza.nooks`, `Plaza.wallTops`, `Plaza.particles`, `Plaza.sky`, `Plaza.looks`, `Plaza.footing`,
   `Plaza.wallSeg`, `Plaza.wallBuild`, `Plaza.walls`) in the shared block, exactly as specified.
3. Write the area's block: its kit and `Plaza.build[k]` (4.1), from worldK.md.
4. In mapcheck: fill `PLAZA_BUILDS[k]`, add `WORLD[k]` with worldK.md's own checks.
5. Rebuild with the switch still false: fingerprint equal, mapcheck PASS (the new code is idle).
6. Set `PlazaAreas[k] = true`, push Config, rebuild.
7. Run, in this order, fixing and rebuilding until all are green: the fingerprint (equal to the baseline, all 9 lines),
   mapcheck (PASS), then the playtest checks (all PASS; `gate.luau` and `hatch.luau` matter most here).
8. Take the after-shots (8.3) and review each pair (8.4); fix and retake until every view passes.
9. Report: the per-view lines, the part counts mapcheck's `plaza budget` saw (dressing, obstacles, walls, total), and
   anything worldK.md asked that could not be done. The coordinator commits and sends the pairs to the owner; the
   owner's notes are done in the same task (back to step 3).

### 9.3 Definition of done for an area
- `Config.Map.PlazaAreas[k] = true` is in the commit, with its builder and checks.
- Fingerprint: all 9 lines equal to `fingerprint-baseline.txt` (no gameplay change: path, gates, colliders, eggs,
  cliffs, wall grass, ground, finish line, hub, plots, tag counts).
- mapcheck PASS, including every `plaza ...` check and `no creatures` for the area; every playtest check PASS.
- Budget met (section 6) and phone limits met (`plaza budget`, `plaza phone limits`).
- All the area's after-shots taken, each looked at next to its before-shot, every view passing 8.4.
- No old area changed: the other areas' views retaken in this task (8.3) still match theirs.
- The owner has seen the pairs (the coordinator sends them); their notes, if any, are done.
