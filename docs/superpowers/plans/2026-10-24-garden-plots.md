# Garden Cottage Plots Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild all six plots in the Garden Cottage look with a stone path down the middle, brainrots facing it, an arch with a swinging name + income sign, a market-stall upgrade, wooden decks and walkways, and coins popping off brainrots.

**Architecture:** Geometry stays in `build/map.luau`'s PLOTS section (parts, tagged for the existing Life system: `lively(...)` / `glow(...)`); `Plots.lua` keeps finding `Sign`, `UpgradeSign`, `Slots`, `Floors`, `Spawn` by name and gains facing, income on the sign, and an `Income` attribute per brainrot; one new client script draws the coin pops.

**Tech Stack:** Luau in Roblox Studio, pushed with `tools/push.py`; checks with `tools/check.py` (edit mode) and `tools/playtest.py` (server snippets).

**Spec:** `docs/superpowers/specs/2026-10-24-garden-plots-design.md` (mockup: https://claude.ai/artifact/8Ci7CpRPtkQRAr4zTCzpnw, Garden Cottage).

## Global Constraints

- Plot-local coordinates: centre x = cx, front edge z = 0, back z = 35, floor top y = 1. Plots stay 30 × 35, 46 apart.
- Spot columns at x = cx ± 5.5 (were ± 4.5); rows, Y values, sizes, `Floor` attributes unchanged.
- Every plot part stays ≥ 4 studs from `Map.Wall` (mapcheck "wall clear of plots"); in practice nothing past z = 36 or beyond x = cx ± 18 on the outer plots.
- Everything under `Floors/FloorN` is built with `floorPart` (ShownTransparency, starts hidden). Parts on unbought floors carry no `Glow` tag (Life would fight the hide/show), so deck string lights are steady neon.
- `studify(plots)` turns plain parts into studded Plastic: colours carry the look; Neon stays Neon.
- `plot.UpgradeSign` keeps tag `PlotUpgrade`, a `ProximityPrompt` and a `Label` whose text contains "FLOOR n" and reads exactly "MAX FLOORS" when maxed.
- No animals; decorations never block walking (all dressing via `deco`, CanCollide false; railings and walk surfaces solid).
- Map world-loop sounds are built at Volume 0 (owner wanted Studio quiet; Music.client.lua sets the real volume from the `Volume` attribute in game).

## Review Focus

- A brainrot in the right column must face left and one in the left column face right, on every floor (plotgarden.luau checks all owned brainrots).
- Selling or adding a brainrot updates the sign's income line (plotgarden.luau adds one and compares).
- Walking spawn → ramp 2 → floor 2 → ramp 3 → floor 3 still works with walkways and wooden railings (plotwalk.luau).
- Floor 2's back-left railing gap closed before floor 3, open after (plotfloors.luau gap check).
- A released plot reads "Empty Base" with no income line (plotgarden.luau releases via a fresh lookup of another plot's sign).

---

### Task 1: Middle path and brainrots facing it

**Files:** Modify `build/map.luau` (PLOTS: slot x, path, curbs, step, path lights, pedestals); `src/ServerScriptService/Game/Plots.lua` (facing, pad transparency); `build/mapcheck.luau` (plot section); Create `build/checks/plotgarden.luau`.

**Interfaces:** Produces plot children `Path`, `PathStep`, `PathCurb` ×2, folder `Garden` (dressing), slot pads with attribute `ShownTransparency` = 0; `Plots.Refresh` pivots a brainrot with yaw `+π/2` when its pad is left of the plot centre, `-π/2` when right.

- [ ] Step 1: mapcheck: per plot, both slot columns at |x − cx| = 5.5 (±0.01) on every floor; `Path` exists, centred on cx (±0.01), ≥ 3.4 wide, spans z ≤ 0.5 to ≥ 34.5, top ≥ floor top; no slot pad's disc overlaps the path's x range.
- [ ] Step 2: `build/checks/plotgarden.luau` (WAIT/PASS pattern of music.luau): add 4 brainrots via DevHook `addbrainrot`, then for each model in the owner's `Brainrots`: its facing (model `GetPivot().LookVector` after the yaw, flattened) points toward x = cx (dot ≥ 0.9); fails listing slot and look vector.
- [ ] Step 3: run `tools/check.py build/mapcheck.luau` and `tools/playtest.py build/checks/plotgarden.luau` → both FAIL (columns at 4.5, faces −z).
- [ ] Step 4: implement: slot x `cx - 5.5 + col * 11`; pads stone colour, Transparency 0 with `ShownTransparency` 0 on floor 1 (upper hidden as now); stone `Pedestal` deco under each pad (floor 1 in `Garden`, upper ones as floorParts); `Path` 3.6 × 0.4 × 35.6 at (cx, 1.22, 17.3), `PathStep` 3.6 × 0.5 × 1.4 at (cx, 0.25, −1.2), `PathCurb` 0.35 × 0.55 × 35.6 at x = cx ± 1.97; path lights at x = cx ± 2.4, z = 8.7/15.1/21.5/27.9 (post + neon top with `glow`). `applyFloors`: pad shown transparency = `ShownTransparency` attribute (default 0.35). `Refresh`: yaw as in Interfaces.
- [ ] Step 5: push Plots.lua, run `tools/push.py build/map.luau`, re-run both → PASS; `tools/playtest.py build/checks/plotfloors.luau` and plotwalk.luau alone → PASS.

### Task 2: Arch, swinging name + income sign, fence and garden dressing

**Files:** `build/map.luau`, `src/ServerScriptService/Game/Plots.lua`, `build/mapcheck.luau`, `build/checks/plotgarden.luau`.

**Interfaces:** `plot.Sign` becomes a Model (board part `Board` with SurfaceGui labels `Label` = title and `Income`, two ropes) tagged Lively "Swing" with `Pivot` at the rope tops; `Arch` model; `Pinwheel` model Lively "Turn" pivoting on its hub (facing −z). `Plots.setSign(plot, title, income)`; `Refresh` sets `Income` attribute (= `Util.Income(entry)`) on each brainrot model and the sign's income to the sum.

- [ ] Step 1: mapcheck: `Sign` is a Model tagged Lively with Motion "Swing" and a `Pivot`, has `Label` and `Income` text labels; `Arch` and `Pinwheel` (Lively "Turn") exist; fence `Garden` pickets on left/right/back and front either side of the entrance gap |x − cx| ≥ 6; existing "wall clear of plots" / "base wall hugs the plots" still pass.
- [ ] Step 2: plotgarden.luau: sign `Label` = DisplayName .. "'s Base", `Income` = `Util.Money(sum) .. "/s"` (sum over data.Brainrots of `Util.Income`), each brainrot model's `Income` attribute = its `Util.Income`; adding one more brainrot updates the sign.
- [ ] Step 3: run → FAIL.
- [ ] Step 4: implement per spec layout (arch posts x = cx ± 5.8 at z = −0.7, ~10 tall, red two-tier cap, pinwheel on top; board ≈ 8.8 × 3.4 hanging on two ropes; picket fence at x = cx ± 15.7 and z = 35.7, front pieces z = −0.7; lantern posts at the two front corners only (back ones would crowd the cliff); flower box left of the entrance at (cx − 10.9, −2.4) with swaying flowers; bushes outside the side fences at x = cx ± 17 (Lively Sway)); `setSign` updates both labels, "Empty Base" with empty income when released.
- [ ] Step 5: push, rebuild map, run mapcheck, plotgarden, smoke → PASS.

### Task 3: Market-stall upgrade

**Files:** `build/map.luau`, `src/ServerScriptService/Game/Plots.lua`, `build/mapcheck.luau`.

**Interfaces:** `UpgradeSign` = the stall's green board part (tag `PlotUpgrade`, `ProximityPrompt`, RichText `Label`); `Stall` model; `Arrow` part Lively "Spin".

- [ ] Step 1: mapcheck: `UpgradeSign` centre within 3 studs of (cx + 11, z −4.6) and in front of the plot (z < 0), prompt on it, `Arrow` Lively Spin above it.
- [ ] Step 2: run → FAIL.
- [ ] Step 3: implement stall (counter, four posts, red/white striped awning, green board, gold neon arrow); `applyFloors` label text `"FLOOR n\n<font color=\"#FFD23F\">$X</font>"` (RichText) or exactly "MAX FLOORS"; prompt `ObjectText` stays plain "FLOOR n · $X".
- [ ] Step 4: push, rebuild, run mapcheck, plotfloors, floors → PASS.

### Task 4: Wooden decks, rug, railings with lights, walkways

**Files:** `build/map.luau`, `build/mapcheck.luau`.

**Interfaces:** `Floors/FloorN`: `Platform` (wood colour, same size/position), `Rug` (deco), wooden `Rail` posts + rails (the floor-2 back-left segment's parts all `HideFrom = 3`), `Bulb` neon balls along front/back rails, `Ramp` = sloped walkway part (6 × 0.8 × √(14²+21²), same climb and ends), `RampRail`, `Stilt`, `Landing` unchanged.

- [ ] Step 1: mapcheck: each floor's `Ramp` is a Part (not a WedgePart) whose top surface rises 14 over 21 (angle 33.7° ± 0.5) between the same end points; no `Bulb` carries the Glow tag.
- [ ] Step 2: run → FAIL.
- [ ] Step 3: implement (mockup numbers: walkway centre (x, y0 + 7 − 0.48, 18.5), rotated −dir × 33.69° about X; stilts at 35 % and 70 % along; hand-rails 1.7 above the surface at x ± 2.85; railings posts every ~2.6 with rails at +1.0 and +1.85; bulbs every ~1.3 along front/back rails).
- [ ] Step 4: push, rebuild, run mapcheck; playtest plotfloors, then plotwalk alone → PASS.

### Task 5: Coin pops and quiet Studio sounds

**Files:** Create `src/StarterPlayer/StarterPlayerScripts/Coins.client.lua`; Modify `src/ServerScriptService/Main.server.lua` (Studio-only `Net.Func("DevCoins")`), `build/map.luau` (`loopSound` Volume 0); Create `build/checks/coins.luau`.

**Interfaces:** Coins.client.lua: every 2.5 s (random phase per brainrot) a "+" .. `Util.Money(income × 2.5)` text rises 3 studs and fades over 1.2 s above each brainrot with an `Income` attribute within 120 studs of the camera; nothing when `UI.Settings.Animations` is off; Studio-only `DevCoins` answers with the number of pops started in the last 5 s.

- [ ] Step 1: coins.luau (DevCam pattern): with the player home and ≥ 1 brainrot, `DevCoins` reports > 0 pops; FAIL otherwise.
- [ ] Step 2: run → FAIL (no script).
- [ ] Step 3: implement (one Heartbeat loop, one BillboardGui per brainrot reused).
- [ ] Step 4: push, run coins.luau → PASS; map rebuild leaves every WorldSound at Volume 0 with its `Volume` attribute (mapcheck line).

### Task 6: Full verification and hand-over

- [ ] Edit suite: `tools/check.py build/selftest.luau build/mapcheck.luau build/modelstest.luau build/egglook.luau build/audiocheck.luau` → all PASS.
- [ ] Playtest suite (all checks except plotwalk), then plotwalk + rollcam alone → all PASS except serversize (owner's Max Players).
- [ ] Screenshots: in edit mode put sample brainrots on Plot 3's spots (yawed like Plots.Refresh), frame from the hub and from above, look, remove them.
- [ ] Fresh adversarial review of the whole diff; fix what it confirms; start a playtest for the owner.
