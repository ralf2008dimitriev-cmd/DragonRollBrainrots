### Task 2: Treadmills and the pergola

**Files:**
- Modify: `build/map.luau` TREADMILLS section (the `treadmill(def, cf)` function and its loop)
- Modify: `build/mapcheck.luau`

**Interfaces:**
- Consumes: `inZone` (Task 1).
- Produces: each `Map.Treadmills.<def.Name>` Model with `Frame` (8 × 0.8 × 14), `Belt` (6.1 wide, top 1.35, tagged `Treadmill`, `Tier`, `SpeedPerSecond`), `Console` (tilted −8°) carrying SurfaceGuis on Front and Back with the label; `Map.Treadmills.Pergola` (Model: 8 `Post`, `Footing`, `Beam`, `Rafter`, `Slat`, `TreadmillsBoard`, vines with `Lively` Sway blossom groups).

- [ ] **Step 1: Write the failing checks:** `check("treadmill frames", Frame size 8 × 0.8 × 14 and Belt top within 0.05 of 1.35 and no MeshPart in the model)` per treadmill; `check("treadmill labels", Console has two SurfaceGui labels, Front and Back, both reading def.Name:gsub(" Treadmill", "") .. "  +" .. def.SpeedPerSecond .. " Speed/s")`; `check("pergola", 8 Post parts at x ∈ {−48, −16, 16, 48} × z ∈ {−33.5, −14.5} (±0.1) and a TreadmillsBoard whose label reads "TREADMILLS")`.
- [ ] **Step 2: Run** mapcheck — expected `FAIL treadmill frames` (the Blender model is there).
- [ ] **Step 3: Build** the timber treadmill exactly as plaza.js section 3 (base, side rails, belt, motor hood at z − 6.9, two console posts, tilted board with the tier-colour stripe, cap, hand rails) and the pergola as section 2 and the vines as section 9 (blossom groups `lively(..., "Sway", 0.08, 6)`); drop the `prop("Treadmill")` branch.
- [ ] **Step 4: Run** push + mapcheck (PASS), then `python3 tools/playtest.py build/checks/train.luau` — expected `PASS +… Speed`.

