### Task 3: Market-stall upgrade

**Files:** `build/map.luau`, `src/ServerScriptService/Game/Plots.lua`, `build/mapcheck.luau`.

**Interfaces:** `UpgradeSign` = the stall's green board part (tag `PlotUpgrade`, `ProximityPrompt`, RichText `Label`); `Stall` model; `Arrow` part Lively "Spin".

- [ ] Step 1: mapcheck: `UpgradeSign` centre within 3 studs of (cx + 11, z −4.6) and in front of the plot (z < 0), prompt on it, `Arrow` Lively Spin above it.
- [ ] Step 2: run → FAIL.
- [ ] Step 3: implement stall (counter, four posts, red/white striped awning, green board, gold neon arrow); `applyFloors` label text `"FLOOR n\n<font color=\"#FFD23F\">$X</font>"` (RichText) or exactly "MAX FLOORS"; prompt `ObjectText` stays plain "FLOOR n · $X".
- [ ] Step 4: push, rebuild, run mapcheck, plotfloors, floors → PASS.

