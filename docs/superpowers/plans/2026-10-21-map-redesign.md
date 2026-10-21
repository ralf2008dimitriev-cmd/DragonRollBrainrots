# Map Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A tighter map that matches the voxel brainrots:
- base walls hugging the plots, and one wall loop that is the mountain's cliffs
- flat grass over every wall top
- the running arena on a flat terrace at the foot of the mountain
- voxel obstacles
- studs on every map surface

**Architecture:** `build/map.luau` rebuilds Map and Plots in edit mode, and this plan changes it in place.
- The wall loop moves into `Config.Map.WallLoop`, so the map and `build/mapcheck.luau` share one outline.
- Moving `Config.Map.FootZ` and `FinishZ` makes room for the terrace. Everything on the path already derives from them.
- Studs come from one pass at the end of `map.luau`: stud surfaces on Parts, a stud Texture on meshes.
- Voxel obstacles are new Blender props built with `assets/blender/voxel.py`, keeping today's prop names so
  `map.luau`'s `placeProp` picks them up. Brainrot-themed variants get new names.

**Tech Stack:** Luau via `tools/push.py`, `tools/check.py`, `tools/playtest.py`; Blender 5.2 Python via the blender MCP; Studio Import 3D via osascript.

**Spec:** `docs/superpowers/specs/2026-10-21-map-redesign-design.md`

## Global Constraints

- Gameplay doesn't change:
  - obstacle kinds, spacing, collider sizes, damage and the RockRow gap (no stone within 12 studs of the gap centre)
  - eggs, gates, speed requirements, plots, floors and the treadmill economy
- Eggs never roll into the arena. The finish (hatch) line stays on the slope, uphill of the terrace.
- Nothing can be climbed out of or fallen out of:
  - walls are at least 70 tall around the base and terrace
  - along the mountain they're 70 above the path
  - nothing stands outside the wall loop
- Brainrots get no studs. ForceField, Glass and Neon parts keep their materials.
- New Blender imports go through Import 3D (osascript, Mac unlocked; check `ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`).
  Push `ModelPalette.lua` before running `build/models.luau`.
- Every task ends with `python3 tools/check.py build/selftest.luau build/mapcheck.luau` green. The last task runs the full suite.
  `serversize` stays the owner's Max Players setting.

## Review Focus

1. **A player squeezing between the new base wall and a plot's floor-2/3 ramp or landing** (ramps stick out 15 studs
   from the plot centre). Expected: nobody gets stuck. Test in Task 1: the base wall's inner face is at least 4 studs
   from every plot part, ramps included.
2. **Rolling eggs that miss the finish** (they cross it at the path edge, or overshoot onto the terrace). Expected:
   every egg crossing `FinishZ` within the path width hatches, and the terrace has no Obstacle. Test in Task 1:
   hatch.luau still passes at the new FinishZ, and a mapcheck assert that no Obstacle-tagged part sits on the terrace.
3. **Stud surfaces on parts players see through or that glow.** Expected: Glass, ForceField, Neon and fully
   transparent parts are untouched. Test in Task 3.
4. **Too many Texture instances from studding meshes.** Expected: fewer than 6,000 stud Textures map-wide. Test in Task 3.
5. **Voxel obstacle visuals that don't match their colliders** (a meatball twice the size of the rock it stands for).
   Expected: each visual's footprint is within 25% of its collider's. Test in Task 4.

---

### Task 1: Layout — base walls hug the plots, one wall loop, arena terrace

**Files:**
- Modify: `src/ReplicatedStorage/Config.lua:104-111` (`Config.Map`: `FootZ`, `FinishZ`, new `WallLoop`, new `TerraceZ`)
- Modify: `build/map.luau`
  - the hub path sign
  - the RUNNING ARENA section (`AX`, `AZ` → terrace)
  - the WALL & GROUND section (`WALL_LOOP` → `M.WallLoop`, ground slabs)
- Modify: `build/mapcheck.luau:262-300`
  - `LOOP` → `M.WallLoop`
  - the wall-ray sample points
  - new layout asserts

**Interfaces:**
- Produces:
  - `Config.Map.WallLoop: { Vector2 }`: the inner-face outline of the map, clockwise, as cliff column centres. The
    cliff chunks are about 22 deep, so their inner face sits about 12 inside the line.
  - `Config.Map.TerraceZ: { number, number }`: the z range of the flat arena terrace, from `{ -70, FootZ }`.
- Values:
  - `FootZ = -180` (was -80)
  - `FinishZ = -195` (was -95)
  - `WallLoop`:
    - base: x ±149 (outer plot edge ±130.5, + 6 gap, + 12.5 to the column centre), from z 154 (plot back edge
      135.5, + 6, + 12.5) back to z -70
    - canyon: x ±110, from z -70 to `Util.TopZ - 25`, today's canyon width

- [ ] **Step 1: Write the failing mapcheck asserts.**
  - "base wall hugs the plots": raycast from each outer plot's outer edge sideways and backward. Each must hit the
    wall within 4–10 studs.
  - "wall clear of plots": no Wall part within 4 studs of any plot part, ramps and landings included.
  - "arena on the terrace": every `Treadmill` and `TreadmillShop` tagged part has z inside `M.TerraceZ` and y below 2.
  - "terrace clear": no `Obstacle` tagged part has z inside `M.TerraceZ`.

  Replace `LOOP` with `M.WallLoop`. Change the ray samples to the base centre, the terrace centre and each outer plot.
- [ ] **Step 2: Run it.** `python3 tools/check.py build/mapcheck.luau`. Expected: FAIL, because `M.WallLoop` is missing.
- [ ] **Step 3: Implement.**
  - Config values as above.
  - `map.luau`:
    - the arena uses `AX = 0`, `AZ = (M.TerraceZ[1] + M.TerraceZ[2]) / 2`. Treadmills run along x as now; kiosks sit
      on the hub side (+Z) of them.
    - the arena sign faces the hub.
    - the wall loop comes from `M.WallLoop`.
    - ground: one base slab inside the base walls, plus one slab under the terrace and canyon.
  - Move the path signpost to the terrace edge at z = -70, x = -44.
- [ ] **Step 4: Rebuild and run.** `python3 tools/push.py src/ReplicatedStorage/Config.lua build/map.luau`, then
  `python3 tools/check.py build/selftest.luau build/mapcheck.luau`. Expected: PASS.
- [ ] **Step 5: Playtest the moved pieces.**
  `python3 tools/playtest.py build/checks/smoke.luau build/checks/hatch.luau build/checks/gate.luau build/checks/train.luau build/checks/eggs.luau build/checks/errors.luau`.
  Expected: all PASS.
- [ ] **Step 6: Commit:** `feat: base walls hug the plots, the canyon is the map edge, arena on a terrace`.

### Task 2: Flat grass over every wall top

**Files:**
- Modify: `build/map.luau` WALL & GROUND: replace the `CliffTuft` loop.
- Modify: `build/mapcheck.luau:188-200`: replace the tuft asserts.

**Interfaces:**
- Produces: `WallGrass` parts in `Map.Wall`. Each is a flat Part slab 2 thick, top at `wallHeight(z) + 1`, covering
  its column's full chunk footprint plus 2 studs of overhang. The zone's `Theme.Grass` colour; green around the base
  and terrace.

- [ ] **Step 1: Write the failing asserts.**
  - "flat grass top": for every Cliff column, a raycast straight down from 30 above the column centre first hits a
    `WallGrass` part, and its top normal is within 2° of up.
  - "no tufts": no `CliffTuft` left.
- [ ] **Step 2: Run** mapcheck. Expected: FAIL (tufts exist).
- [ ] **Step 3: Implement.** One `WallGrass` slab per cliff column, created in `cliffColumn`. Delete the tuft loop.
  Delete the tuft asserts.
- [ ] **Step 4: Rebuild and run** map.luau and mapcheck. Expected: PASS.
- [ ] **Step 5: Commit:** `feat: flat grass covers every wall top`.

### Task 3: Studs on everything

**Files:**
- Create: `assets/textures/stud.png`. A 64×64 grayscale stud tile with a round raised stud, light top-left and
  shadow bottom-right, and an alpha so it multiplies over the part colour. Write it with a small Python zlib PNG
  writer (no PIL in the repo).
- Modify: `src/ReplicatedStorage/Config.lua`: `Config.Look.StudTexture = "rbxassetid://<id>"` (id from upload).
- Modify: `build/map.luau`: new final pass `studify(root)` over `workspace.Map` and `workspace.Plots`.
- Modify: `build/mapcheck.luau`: stud asserts.

**Interfaces:**
- Produces `studify(root: Instance) -> (parts: number, textures: number)` in map.luau:
  - Every BasePart that isn't a MeshPart, whose Material isn't ForceField, Glass or Neon, and whose Transparency is
    below 1: Material Plastic, all six `*Surface` = Studs.
  - Every MeshPart passing the same filter: one `Texture` named `Studs` on its Top face, plus one on each of its four
    side faces when the part is taller than 2 studs. `Texture = Config.Look.StudTexture`,
    `StudsPerTileU/V = 1`, `Transparency = 0.6`.
  - Skips anything under `ReplicatedStorage.Brainrots` (never in Map or Plots anyway) and parts tagged `NoStuds`.

- [ ] **Step 1: Write the failing asserts.**
  - "studs": every eligible Part under Map and Plots has `TopSurface == Studs`.
  - "stud textures": every eligible MeshPart has a `Studs` Texture using `Config.Look.StudTexture`.
  - "see-through untouched": no Glass, ForceField or Neon part has Studs.
  - "stud budget": fewer than 6000 `Studs` Textures.
- [ ] **Step 2: Run** mapcheck. Expected: FAIL.
- [ ] **Step 3: Make the tile and upload it.** Write `assets/textures/stud.png` and upload it with the robloxstudio
  `upload_decal` tool. Put the returned asset id in Config.
- [ ] **Step 4: Implement `studify`.** Call it last in map.luau; the return line adds `studs=%d/%d`.
- [ ] **Step 5: Rebuild and run** map.luau and mapcheck. Expected: PASS. Look at the hub and path in a Studio
  screenshot to check the tile isn't too strong.
- [ ] **Step 6: Commit:** `feat: classic studs on every map surface`.

### Task 4: Voxel obstacles

**Files:**
- Create: `assets/blender/obstacles.py`, run after `kit.py`, `voxel.py` and `props.py`.
  - It replaces the `Rock`, `Boulder`, `Log` and `Tree_*` props with voxel versions of the same names, at the same
    footprints (a rock 2 across with its pivot at the bottom centre, a log 33 long along X, and so on), so
    `map.luau`'s scales still fit the colliders.
  - Themed variants: `Rock_Meatball`, `Rock_CoffeeCup`, `Boulder_Pizza`, `Log_Baguette`.
  - The voxel look reuses `voxel.py`: `inside`, `voxelize`, `shade`, `greedy`.
- Modify: `assets/blender/export.py`: exec `obstacles.py` after `props.py`.
- Modify: `build/map.luau` OBSTACLES:
  - `dressRock` and `builders.Log` / `builders.RollingBoulder` pick a themed variant about 1 time in 4 (on `drng`, the
    decoration RNG, so the obstacle layout doesn't change).
  - Trees keep `Config.Themes[k].Tree`.
- Modify: `build/mapcheck.luau`: obstacle visual asserts.

**Interfaces:**
- Consumes: `voxel.py` as in the brainrot work; `placeProp(template, cf, s, parent, colours)` in map.luau.
- Produces Props models: `Rock`, `Rock_Meatball`, `Rock_CoffeeCup`, `Boulder`, `Boulder_Pizza`, `Log`,
  `Log_Baguette`, `Tree_Grassy`, `Tree_Forest`, `Tree_Ice`, `Tree_Lava`, `Tree_Sky`. Each is voxel, colour regions
  through the palette, and under 4k triangles.

- [ ] **Step 1: Write the failing asserts.**
  - "obstacle looks": every `Obstacle` collider whose Transparency is 1 has a prop model whose bounding-box footprint
    (X·Z) is within 25% of the collider's (Review Focus 5).
  - "voxel props": every prop under `ReplicatedStorage.Models.Props` named above exists, and its MeshParts carry the
    attribute `Voxel = true`, which models.luau sets from a palette flag.
  - "themed variants used": at least one of each themed variant is placed on the map.
- [ ] **Step 2: Run** mapcheck. Expected: FAIL.
- [ ] **Step 3: Write `obstacles.py`.** Run kit, voxel, props and obstacles in Blender. Look at a lineup of the 12
  props (front and three-quarter views). Every one must be at most 4000 tris (asserted in obstacles.py).
- [ ] **Step 4: Export, push the palette, import `assets/props.fbx`, run `build/models.luau`, then rebuild map.luau.**
  - The palette flag: `write_palette` adds `Voxel = true` for regions made by voxel.py.
  - models.luau copies it to a MeshPart attribute.
- [ ] **Step 5: Run** mapcheck and the obstacle playtests:
  `python3 tools/playtest.py build/checks/eggs.luau build/checks/jump.luau build/checks/gate.luau build/checks/errors.luau`.
  Expected: PASS.
- [ ] **Step 6: Commit:** `feat: voxel obstacles with brainrot-themed variants`.

### Task 5: Full verification and owner look

- [ ] **Step 1: Run the full edit suite.**
  `python3 tools/check.py build/selftest.luau build/mapcheck.luau build/modelstest.luau build/egglook.luau build/checks/raritylook.luau build/checks/facesafe.luau build/checks/faceanim.luau build/checks/facerig.luau build/checks/idleanim.luau build/checks/voxelmodels.luau`.
  Expected: all PASS.
- [ ] **Step 2: Run the full playtest suite** (the 13 checks in `build/checks/` that run in a playtest). Expected: all
  PASS except serversize.
- [ ] **Step 3: Screenshots for the owner** (edit-mode camera):
  - the base from above
  - the terrace and arena
  - a stretch of path with obstacles
  - a wall top
- [ ] **Step 4: Commit any check fixes.** Ledger, final review, finish the branch.
