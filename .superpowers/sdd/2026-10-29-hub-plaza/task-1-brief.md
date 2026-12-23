### Task 1: Walk zones, budget, spawn plaza and walks

**Files:**
- Modify: `build/map.luau` HUB section (starts `---------------------------------------------------------------- HUB`, ~line 857)
- Modify: `build/mapcheck.luau` (new block after the treadmill/shop block, ~line 584)

**Interfaces:**
- Produces: `Map.Hub.SpawnPlaza` (Model: `Kerb`, `Paving` cylinders, `Inlay` deco parts, `GlowRing` tagged `Glow`); `Map.Hub.Walks` (Folder of parts named `Walk`, kerbs named `Kerb`); the mapcheck helper `local function inZone(part)` returning the first zone name a part's world box enters, used by later tasks' checks; the zone list `HUB_ZONES` exactly as the spec's "Walk zones".

- [ ] **Step 1: Setup.** `git switch -c map-plaza` (carries the uncommitted garden-plots work); create the ledger `.superpowers/sdd/2026-10-29-hub-plaza/progress.md`.
- [ ] **Step 2: Write the failing checks** in mapcheck:
  - `check("hub walk zones clear", inZone(p) == nil, p:GetFullName() .. " in " .. zone)` for every BasePart under `Map.Hub`, `Map.Treadmills`, `Map.Stadium.Hub` except parts with `Motion == "Fall"`, the treadmill models' own `Belt`/`Frame`, `workspace.SpawnLocation`. A part's box is the AABB of its 8 corners; the canyon zone's heights add `Util.TrackY(box centre z)`.
  - `check("hub part budget", n <= 800, n .. " parts")` over the same three folders.
  - `check("spawn plaza", plaza and plaza.Paving and |Paving centre − (0, −50)| < 0.5 (x, z) and Paving radius >= 12 and Paving top <= 0.45 and plaza:FindFirstChild("GlowRing") and CS:HasTag(GlowRing, "Glow"))`.
  - `check("spawn pad", sl.Size.X == 12 and sl.Size.Z == 12 and |sl.Position − (0, ·, −50)| < 0.1 and sl.Neutral and top <= 1.15)`.
  - `check("hub walks", 5 Walk parts whose rectangles (x0, x1, z0, z1) match the spec's five within 0.1 and whose tops are <= 0.3)`.
- [ ] **Step 3: Run** `python3 tools/check.py build/mapcheck.luau` — expected: `FAIL spawn plaza` (zones and budget already pass on today's hub).
- [ ] **Step 4: Build** in the HUB section: the spawn plaza (kerb cylinder r 13 × 0.34, paving r 12.3 × 0.4, inlay rings r 11.5/11.15 and 9.65/9.4 plus 24 rays as thin flat deco parts, `GlowRing` Neon r 11.85 tagged Glow); restyle `SpawnLocation` (stone colour, darker 12.8 × 0.3 plinth under it, a flat star inlay of deco parts with the long point toward −z); the five walks with kerbs (values in the spec).
- [ ] **Step 5: Run** `python3 tools/push.py build/map.luau`, wait for Studio, `python3 tools/check.py build/mapcheck.luau` — expected `mapcheck.luau: PASS`.

