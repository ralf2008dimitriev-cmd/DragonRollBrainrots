### Task 2: Arch, swinging name + income sign, fence and garden dressing

**Files:** `build/map.luau`, `src/ServerScriptService/Game/Plots.lua`, `build/mapcheck.luau`, `build/checks/plotgarden.luau`.

**Interfaces:** `plot.Sign` becomes a Model (board part `Board` with SurfaceGui labels `Label` = title and `Income`, two ropes) tagged Lively "Swing" with `Pivot` at the rope tops; `Arch` model; `Pinwheel` model Lively "Turn" pivoting on its hub (facing −z). `Plots.setSign(plot, title, income)`; `Refresh` sets `Income` attribute (= `Util.Income(entry)`) on each brainrot model and the sign's income to the sum.

- [ ] Step 1: mapcheck: `Sign` is a Model tagged Lively with Motion "Swing" and a `Pivot`, has `Label` and `Income` text labels; `Arch` and `Pinwheel` (Lively "Turn") exist; fence `Garden` pickets on left/right/back and front either side of the entrance gap |x − cx| ≥ 6; existing "wall clear of plots" / "base wall hugs the plots" still pass.
- [ ] Step 2: plotgarden.luau: sign `Label` = DisplayName .. "'s Base", `Income` = `Util.Money(sum) .. "/s"` (sum over data.Brainrots of `Util.Income`), each brainrot model's `Income` attribute = its `Util.Income`; adding one more brainrot updates the sign.
- [ ] Step 3: run → FAIL.
- [ ] Step 4: implement per spec layout (arch posts x = cx ± 5.8 at z = −0.7, ~10 tall, red two-tier cap, pinwheel on top; board ≈ 8.8 × 3.4 hanging on two ropes; picket fence at x = cx ± 15.7 and z = 35.7, front pieces z = −0.7; lantern posts at the two front corners only (back ones would crowd the cliff); flower box left of the entrance at (cx − 10.9, −2.4) with swaying flowers; bushes outside the side fences at x = cx ± 17 (Lively Sway)); `setSign` updates both labels, "Empty Base" with empty income when released.
- [ ] Step 5: push, rebuild map, run mapcheck, plotgarden, smoke → PASS.

