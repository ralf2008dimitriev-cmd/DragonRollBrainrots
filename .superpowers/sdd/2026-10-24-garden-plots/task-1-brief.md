### Task 1: Middle path and brainrots facing it

**Files:** Modify `build/map.luau` (PLOTS: slot x, path, curbs, step, path lights, pedestals); `src/ServerScriptService/Game/Plots.lua` (facing, pad transparency); `build/mapcheck.luau` (plot section); Create `build/checks/plotgarden.luau`.

**Interfaces:** Produces plot children `Path`, `PathStep`, `PathCurb` ×2, folder `Garden` (dressing), slot pads with attribute `ShownTransparency` = 0; `Plots.Refresh` pivots a brainrot with yaw `+π/2` when its pad is left of the plot centre, `-π/2` when right.

- [ ] Step 1: mapcheck: per plot, both slot columns at |x − cx| = 5.5 (±0.01) on every floor; `Path` exists, centred on cx (±0.01), ≥ 3.4 wide, spans z ≤ 0.5 to ≥ 34.5, top ≥ floor top; no slot pad's disc overlaps the path's x range.
- [ ] Step 2: `build/checks/plotgarden.luau` (WAIT/PASS pattern of music.luau): add 4 brainrots via DevHook `addbrainrot`, then for each model in the owner's `Brainrots`: its facing (model `GetPivot().LookVector` after the yaw, flattened) points toward x = cx (dot ≥ 0.9); fails listing slot and look vector.
- [ ] Step 3: run `tools/check.py build/mapcheck.luau` and `tools/playtest.py build/checks/plotgarden.luau` → both FAIL (columns at 4.5, faces −z).
- [ ] Step 4: implement: slot x `cx - 5.5 + col * 11`; pads stone colour, Transparency 0 with `ShownTransparency` 0 on floor 1 (upper hidden as now); stone `Pedestal` deco under each pad (floor 1 in `Garden`, upper ones as floorParts); `Path` 3.6 × 0.4 × 35.6 at (cx, 1.22, 17.3), `PathStep` 3.6 × 0.5 × 1.4 at (cx, 0.25, −1.2), `PathCurb` 0.35 × 0.55 × 35.6 at x = cx ± 1.97; path lights at x = cx ± 2.4, z = 8.7/15.1/21.5/27.9 (post + neon top with `glow`). `applyFloors`: pad shown transparency = `ShownTransparency` attribute (default 0.35). `Refresh`: yaw as in Interfaces.
- [ ] Step 5: push Plots.lua, run `tools/push.py build/map.luau`, re-run both → PASS; `tools/playtest.py build/checks/plotfloors.luau` and plotwalk.luau alone → PASS.

