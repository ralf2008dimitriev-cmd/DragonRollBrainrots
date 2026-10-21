# Voxel Brainrots Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild all 21 brainrots in the owner-approved voxel style (Blender → Studio), with sparkles and glow only from Epic up and mutation tints that leave faces alone.

**Architecture:**
- `chars.py`'s `Builder` stops emitting smooth meshes. Instead, `add()` records each primitive as an inside-test.
- `done()` samples all of a model's primitives on a voxel grid, 36 voxels tall. The last-added primitive wins a cell.
- Each region is greedy-meshed into the existing `<Model>__<Group>-<Region>_<hex>` meshes, so `export.py`, `ModelPalette.lua` and `build/models.luau` keep working unchanged.
- Rarity effects come from `Config.Rarities`, applied by `models.luau`.
- Face protection is a name filter in `BrainrotVisuals`.

**Tech Stack:** Blender 5.2 Python (bpy, bmesh) via the blender MCP; Luau in Studio via `tools/push.py`, `tools/check.py`, `tools/playtest.py`.

**Spec:** `docs/superpowers/specs/2026-10-21-voxel-brainrots-design.md` (look reference: `docs/superpowers/specs/2026-10-21-voxel-toast-spike.py`)

## Global Constraints

- Voxel style per the spike's second version: big protruding eyes with large pupils and a shine, brows, an open grin with teeth (and a tongue where it fits), cheeks that stand out, white glove hands, rounded shoes with white soles.
- Sparkles and glow: none for Common, Uncommon and Rare. Epic, Legendary and Mythic grow each tier. Secret gets the full effect. Mutations stack on top.
- Rig contract: groups Body/Head/WingL/WingR, `PIVOTS` for Head/WingL/WingR, eye regions named `Eye…`, model size about today's.
- Under 10k triangles per model.
- No new characters, rarities, income or animations. Brainrots only. Do not publish the place.
- The Studio import (File → Import 3D) needs the owner's Mac unlocked: check `ioreg -n Root -d1 | grep CGSSessionScreenIsLocked` before any osascript.
- Every Blender run happens in the real scene, never in `VoxelSpike` (delete that scene in Task 3).

## Review Focus

1. **Thin parts vanish at 36 voxels tall:** a lace, a 0.07-stud brow or a thin sword is narrower than a voxel. Expected: every region a look defines still has at least one voxel. Test in Task 3 (`no region lost`).
2. **Big Secret/Mythic models blow the triangle budget.** Expected: ≤ 10k triangles each after greedy meshing. Test in Task 3 (`tris per model`).
3. **Head/arm groups leave holes when the joint turns:** cells are split between groups at the seam. Expected: no see-through gap at the idle animation's extremes. Covered in Task 4's visual check of the idle animation in a playtest.
4. **Mutation styles that recolour by index (Galaxy, Celestial) hit faces.** Expected: faces keep their colours in every mutation. Test in Task 2 (all 7 mutations, not just Gold).
5. **A rarity with no `SparkleSize` field.** Expected: models.luau defaults it and does not error. Test in Task 1 (sandboxed models.luau run with the field missing on one rarity).

---

### Task 1: Rarity effects start at Epic, Secret gets the full effect

**Files:**
- Modify: `src/ReplicatedStorage/Config.lua:7-15` (the `Config.Rarities` table)
- Modify: `build/models.luau:117-135` (rarity glow and aura block)
- Create: `build/checks/raritylook.luau` (edit-mode check, run with `tools/check.py`)

**Interfaces:**
- Produces: `Config.Rarities[r].SparkleSize: number?` (default 0.5 when nil). Template children `RarityGlow` (PointLight) and `Aura.RarityAura` (ParticleEmitter) exist only when `Glow > 0` / `Particles > 0`.

- [ ] **Step 1: Write the failing check** `build/checks/raritylook.luau`. For every template in `ReplicatedStorage.Brainrots`, look up its rarity via `Util.Brainrot(name)`:
  - Common, Uncommon and Rare must have no `RarityGlow` and no `RarityAura` descendant.
  - Epic, Legendary, Mythic and Secret must have both.
  - `RarityAura.Rate` must strictly increase from Epic to Legendary to Mythic to Secret.
  - Secret's aura colour must equal `Visuals.Rainbow`, compared keypoint by keypoint.

  Return `PASS …` or `FAIL <first offender>`.
- [ ] **Step 2: Run it.** `python3 tools/check.py build/checks/raritylook.luau`. Expected: `FAIL` naming an Uncommon brainrot with a RarityGlow.
- [ ] **Step 3: Change Config.**
  - Uncommon and Rare: `Glow = 0, Particles = 0`.
  - Epic: `Glow = 2, Particles = 10, SparkleSize = 0.5`.
  - Legendary: `Glow = 3, Particles = 18, SparkleSize = 0.6`.
  - Mythic: `Glow = 4, Particles = 28, SparkleSize = 0.75`.
  - Secret: `Glow = 6, Particles = 60, SparkleSize = 1.0`.
  - Update the comment on line 8 to say effects start at Epic.
- [ ] **Step 4: Change models.luau.**
  - The aura uses `NumberSequence.new(rarity.SparkleSize or 0.5, 0)`.
  - When `rarity.Rainbow`, use the colour `Visuals.Rainbow`. Add `require` for BrainrotVisuals beside Config, and include it in the modelstest sandbox clone list.
  - Secret's aura also gets `LightEmission = 1` and `Lifetime = NumberRange.new(1.5, 3)`.
- [ ] **Step 5: Add the missing-field check.** Extend `build/modelstest.luau`: before the sandboxed run, set `SparkleSize = nil` on the fake Config's Epic entry, and assert that the run doesn't error. The existing PASS line gains `; rarity without SparkleSize ok`.
- [ ] **Step 6: Re-rig the current templates.**
  1. Push with `python3 tools/push.py src/ReplicatedStorage/Config.lua`.
  2. Re-rig: the existing models.luau redo route. See the memory file: rename MeshParts back to `<Model>__<Region>`, move them to Workspace, delete the template, run models.luau. Or use an existing helper in `build/` if one does this; check `build/cleanup.luau` first.
  3. Run `python3 tools/check.py build/checks/raritylook.luau build/modelstest.luau`. Expected: both PASS.
- [ ] **Step 7: Commit:** `feat: rarity sparkles start at Epic, Secret gets the rainbow aura`.

### Task 2: Mutations leave faces alone

**Files:**
- Modify: `src/ReplicatedStorage/BrainrotVisuals.lua:27-36` (`bodyParts`)
- Create: `build/checks/facesafe.luau`

**Interfaces:**
- Produces: `Visuals.IsFace(part: BasePart) -> boolean`. True when the name starts with `Eye`, `Brow`, `Mouth`, `Teeth`, `Tongue` or `Cheek`. Task 3 names its face regions with exactly these prefixes.

- [ ] **Step 1: Write the failing check** `build/checks/facesafe.luau`.
  - For each mutation in `Config.Mutations`, call `Visuals.Create("Toastino Saltellino", m.Name)`.
  - Compare every part where `Visuals.IsFace(p)` against the template's part with the same name and position: `Color` and `Material` must be unchanged.
  - Return `FAIL <mutation> <part>` or `PASS faces keep their colours in all 7 mutations`.
- [ ] **Step 2: Run it.** `python3 tools/check.py build/checks/facesafe.luau`. Expected: FAIL (Gold Mouth, or `IsFace` missing).
- [ ] **Step 3: Implement it.** Add `Visuals.IsFace`, and have `bodyParts` skip parts where it returns true, replacing the `^Eye` test. Push `BrainrotVisuals.lua`.
- [ ] **Step 4: Run** facesafe plus the playtest checks that use mutations: `python3 tools/playtest.py build/checks/hatch.luau build/checks/machine.luau`. Expected: all PASS.
- [ ] **Step 5: Commit:** `feat: mutations keep brainrot faces readable`.

### Task 3: Voxel builder in Blender

**Files:**
- Create: `assets/blender/voxel.py`. Grid sampling, shading and greedy meshing; no bpy scene changes.
- Create: `assets/blender/voxel_test.py`. Assert-based self-test; prints `PASS …`.
- Modify: `assets/blender/chars.py`.
  - `Builder.add` and `Builder.done`, lines 85-160.
  - `eyes`, `smile`, `arm` and `legs` for the bigger features.
  - `smile` gets a `tongue=True` parameter.
  - The header comment describes the voxel style.
- Modify: `assets/blender/export.py:8`. Exec `voxel.py` after `kit.py`.

**Interfaces:**
- Produces, in `voxel.py`:
  - `inside(shape: str, M_inv: Matrix, size: Vector) -> Callable[[Vector], bool]`. Shapes: `block`, `ball`, `cyl`/`cylx`/`cylz` (Roblox cylinder: axis local X, length `size.x`, diameters `size.y`/`size.z`), `wedge` (inside when `(y+hy)/(2hy) <= (z+hz)/(2hz)`, matching `chars.wedge`'s vertices).
  - `voxelize(shapes: list[tuple[str, Callable, tuple[float, float, float]]], voxels_tall: int = 36) -> tuple[dict[tuple[int, int, int], str], float, Vector]`. Each shape tuple is region key, test, bbox lo/hi; a later shape wins a cell. Returns cells, voxel size and grid origin.
  - `shade(cells, base_colors: dict[str, tuple], seed: str) -> dict[cell, str]`. It re-keys cells to shaded region keys:
    - silhouette-edge cells (any of the 6 neighbours empty and the cell also on an outer edge, i.e. ≥ 2 empty neighbours) go to the base colour × 0.78
    - a deterministic 30% of the remaining cells, seeded by `seed`, go to × 0.90
    - face regions (`Eye…`, `Brow…`, `Mouth…`, `Teeth…`, `Tongue…`, `Cheek…`) and `Sole…` are never shaded
    - the key's `_<hex>` suffix is the shaded colour's hex, so `region()` and `write_palette` need no change
  - `greedy(cells_of_region: set, size: float, origin: Vector, bm: BMesh) -> int`. Writes the merged exposed quads (exposed = neighbour cell empty in the whole model, not just this region) and returns the quad count.
  - `saturate(rgb) -> rgb`. HSV with s × 1.25 and v × 1.10, each clamped to 1. Applied to non-face base colours.

- [ ] **Step 1: Write `voxel_test.py`** asserting:
  - A ball of diameter 2 at voxel 0.1 has between 3980 and 4400 cells (exact: 4189).
  - A 3×3×3 solid block greedy-meshes to exactly 6 quads.
  - In a 10×10×10 block shaded with seed `"t"`, the edge cells use colour × 0.78 and some interior-face cells use × 0.90.
  - The same seed gives the same keys twice.
  - A region `Head-EyeWhite` is never shaded.
  - A `wedge` of size (2,2,2) holds about half the cells of a block of the same size (±10%).

  It ends `print("PASS voxel")`.
- [ ] **Step 2: Run it in Blender** (blender MCP `execute_blender_code`):

  `ROOT="/Users/appletest/RobloxProjects/DragonRollBrainrots/assets/blender/"; [exec(open(ROOT+f).read()) for f in ("kit.py","voxel.py","voxel_test.py")]`

  Expected: NameError or AssertionError.
- [ ] **Step 3: Implement `voxel.py`** to the interfaces above. Prefilter each shape by its world bbox.
- [ ] **Step 4: Run the test again.** Expected: `PASS voxel`.
- [ ] **Step 5: Switch `Builder` to voxels.**
  - `add()` appends `(region key, inside-test, bbox)` instead of building geometry. `region()` keeps its key format. Colours go through `saturate` unless the region is a face region.
  - `done()` runs `voxelize`, then `shade` with seed = model name, then `greedy` per region into `self.region(...)` bmeshes, then the existing `finish` loop and pivots. Pass `smooth=False` so the cubes stay crisp.
- [ ] **Step 6: Make the features bigger, matching the spike's proportions.**
  - `eyes(group, center, gap, d, iris)`:
    - eye whites d × 1.5, protruding so the front sits d × 0.5 in front of the face
    - pupil d × 0.8 dark, plus the shine
    - brows above each eye (`Brow` region, dark brown `C(90,45,15)`, tilted ±10°)
    - cheeks (`Cheek` region, `C(255,105,150)`) below the outer corners
  - `smile(group, at, w, tongue=True)`: an open half-ellipse grin w × 1.3 wide (`Mouth`, `C(18,18,24)`), an upper row of `Teeth` (`C(255,255,255)`), and a `Tongue` (`C(230,60,80)`) at the bottom middle when `tongue`. Looks that already add their own `Mouth` ball keep it; it gets `Teeth` added.
  - `arm`: the hand becomes a white glove (`Glove` region, `C(255,255,255)`, ball d × 2.2).
  - `legs`: an ellipsoid shoe (d + 1.2 wide, d + 1.6 long) over a flat `Sole`. Laces are dropped; they're too thin to survive voxelizing.
- [ ] **Step 7: Run `chars.py` in Blender** (after kit and voxel). Add to its final print, per model: tris and region count, plus `lost` (regions with 0 cells). Expected: every model ≤ 10000 tris and `lost` empty. If not, raise the offending part's size in that look, or lower `voxels_tall` for that model only through a `VOXELS_TALL = {look: n}` override. Then re-run.
- [ ] **Step 8: Check the look.** Delete scene `VoxelSpike`. Use `look` (angles front + three_quarter, material shading) on `Brainrot_Toast` and compare with the spike picture.
  - Then render a lineup of all 21 (front view of the Brainrots collection, which is laid out in 3 rows of 7).
  - Save it to `docs/superpowers/specs/2026-10-21-voxel-lineup.png`.
- [ ] **Step 9: Owner go/no-go.** Open the lineup for the owner (`open <png>`) and ask whether to import. Apply per-character fixes they ask for, then repeat Steps 7–9. **Do not start Task 4 without their yes.**
- [ ] **Step 10: Commit:** `feat: voxel brainrots in Blender`. Include voxel.py, voxel_test.py, chars.py, export.py and the lineup png.

### Task 4: Export, import into Studio, rig, verify

**Files:**
- Regenerated: `assets/brainrots.fbx`, `src/ReplicatedStorage/ModelPalette.lua`, `assets/blender/models.blend`
- Create: `build/checks/voxelmodels.luau`

**Interfaces:**
- Consumes: Task 3's exported models; Task 1's rarity effects; Task 2's `Visuals.IsFace`.

- [ ] **Step 1: Write the failing check** `build/checks/voxelmodels.luau`. For each of the 21 `Config.Brainrots` entries:
  - a template exists
  - it has `Pivot_Head`, at least one `Eye…` part and at least one `Teeth…` part
  - it has at least 3 `MeshPart`s whose names end in a shade hex differing from the base by ×0.78
  - its bounding-box height is within ±25% of the value recorded now (paste the 21 current heights into the check as a table before importing)

  The `Teeth` and shade requirements are what fail on today's models. Run it: expected `FAIL` on Teeth.
- [ ] **Step 2: Export.** Run `export.py` in Blender. Expected: its printed sizes dict includes `brainrots.fbx`, and the palette count is printed.
- [ ] **Step 3: Push the palette first:** `python3 tools/push.py src/ReplicatedStorage/ModelPalette.lua`. Pushing after the import leaves the models uncoloured Plastic.
- [ ] **Step 4: Import.** Confirm the Mac is unlocked. Import `assets/brainrots.fbx` with File → Import 3D: the osascript menu, then Cmd-Shift-G to the path, then the CoreGraphics click on Import at (1042, 788). Then run `build/models.luau` with `tools/push.py`. Expected: 21 brainrots replaced, no errors in the output.
- [ ] **Step 5: Run the full suite.**
  - `python3 tools/check.py build/selftest.luau build/mapcheck.luau build/modelstest.luau build/egglook.luau build/checks/raritylook.luau build/checks/facesafe.luau build/checks/voxelmodels.luau`
  - `python3 tools/playtest.py build/checks/*.luau`

  Expected: all PASS except `serversize` (Max Players, owner setting).
- [ ] **Step 6: Visual check in Studio.**
  - Start a playtest and rebuild the out-of-bounds lineup (folder `BrainrotLineup` at x=1150, as before), with one Gold and one Galaxy copy.
  - Screenshot with `screencapture` after framing the camera on it. Watch a few idle-animation cycles for gaps at the Head/arm seams (Review Focus 3).
  - Show the owner.
- [ ] **Step 7: Commit:** `feat: voxel brainrots in game`. Include the fbx, the palette, models.blend and voxelmodels.luau.
