### Task 5: Path gate, greenery, lamps, benches, petals

**Files:**
- Modify: `build/map.luau` HUB section (path signpost block) and LIFE section (`hubLife` fallers); `build/mapcheck.luau`

**Interfaces:**
- Produces: `Map.Hub.PathGate` (Model: 2 `GatePillar` + plinths/capitals, `Lintel`, `PathBoard` with the two labels, 2 `GateLantern` Glow, 2 `Banner` Lively Swing); 8 `HubTree` Models (Lively Sway); 4 `HubLamp` Models (globe Glow); 4 `Bench` Models; hub petals cut to 16.

- [ ] **Step 1: Write the failing checks:** `check("path gate", 2 GatePillar at x ±31.4, z −64 (±0.1) and Lintel bottom >= 14 and PathBoard labels "THE PATH" (toward +z) and "WELCOME BACK" (toward −z))`; `check("old hub signs gone", no PathSign, PathSignPost or ShopSign under Map.Hub)`; `check("hub greenery", 8 HubTree Lively Sway and 4 HubLamp globes tagged Glow)`.
- [ ] **Step 2: Run** mapcheck — expected `FAIL path gate`.
- [ ] **Step 3: Build** plaza.js sections 7 and 8 (banners: a flat cloth part with a SurfaceGui leaf, Swing amp 0.12 about the top edge); remove the old signpost; `fallers(hubLife, …, 16, …)`.
- [ ] **Step 4: Run** push + mapcheck — expected PASS.

