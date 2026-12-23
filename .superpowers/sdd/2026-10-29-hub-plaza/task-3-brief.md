### Task 3: The shop kiosk

**Files:**
- Modify: `build/map.luau` HUB section (shop block); `build/mapcheck.luau` (replace the `if props and props:FindFirstChild("Shop")` block, ~line 161)

**Interfaces:**
- Produces: `Map.Hub.ShopKiosk` (Model: deck, posts, walls, roof, gable ends, `ShopBoard` ×2 with label "SHOP" + "PLOTS & TREADMILLS", `Weathervane` Model, pots with `Lively` Sway shrubs); `Map.Hub.ShopCounter` stays the collider and prompt holder, now visible white boards.

- [ ] **Step 1: Write the failing checks** (replacing the Blender-shop block): `check("shop kiosk", ShopKiosk exists and no Map.Hub.Shop and no Map.Hub.ShopSign)`; `check("shop counter", counter tagged ShopStand, CanCollide, size 14 × · × 5 at (62, ·, −25) ±0.1, prompt "Open Shop" range 12)`; `check("shop boards", 2 ShopBoard labels reading "SHOP")`; `check("weathervane swings", Weathervane Lively, Motion "Swing", |Pivot.XVector.Y| > 0.99)`.
- [ ] **Step 2: Run** mapcheck — expected `FAIL shop kiosk`.
- [ ] **Step 3: Build** the kiosk from plaza.js section 4 (roof pitch atan(3.8/6.2), ridge 12.6; the front roof plane's eave kept out of the counter-front zone); the side board faces −x; drop the `prop("Shop")` branch and the old `ShopSign`.
- [ ] **Step 4: Run** push + mapcheck — expected PASS.

