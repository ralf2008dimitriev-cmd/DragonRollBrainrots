### Task 4: Wooden decks, rug, railings with lights, walkways

**Files:** `build/map.luau`, `build/mapcheck.luau`.

**Interfaces:** `Floors/FloorN`: `Platform` (wood colour, same size/position), `Rug` (deco), wooden `Rail` posts + rails (the floor-2 back-left segment's parts all `HideFrom = 3`), `Bulb` neon balls along front/back rails, `Ramp` = sloped walkway part (6 × 0.8 × √(14²+21²), same climb and ends), `RampRail`, `Stilt`, `Landing` unchanged.

- [ ] Step 1: mapcheck: each floor's `Ramp` is a Part (not a WedgePart) whose top surface rises 14 over 21 (angle 33.7° ± 0.5) between the same end points; no `Bulb` carries the Glow tag.
- [ ] Step 2: run → FAIL.
- [ ] Step 3: implement (mockup numbers: walkway centre (x, y0 + 7 − 0.48, 18.5), rotated −dir × 33.69° about X; stilts at 35 % and 70 % along; hand-rails 1.7 above the surface at x ± 2.85; railings posts every ~2.6 with rails at +1.0 and +1.85; bulbs every ~1.3 along front/back rails).
- [ ] Step 4: push, rebuild, run mapcheck; playtest plotfloors, then plotwalk alone → PASS.

