### Task 4: The machine on its dais

**Files:**
- Modify: `build/map.luau` HUB section (mutation machine block); `build/mapcheck.luau`

**Interfaces:**
- Produces: `Map.Hub.MutationMachine` Model: `Dais`, 7 `Planter` (flower groups `Lively` Sway), `Plinth`, glass `Case`/`Dome` (Glass, transparency ~0.75), `Rib` parts, `Crown`, `Finial`, `Stem`, `Core` (`MachineCore`, Neon, PointLight Range 20 Brightness 3, tagged `Glow`), `Ring1`/`Ring2` (`MachineRing`, `BaseCF` = built CFrame), `Body` (the panel: `MutationMachine`, "Use Machine" prompt range 14), `Button` (Glow), `MachineSign` Model.

- [ ] **Step 1: Write the failing checks:** `check("hand-built machine", no MeshPart under the machine and Core at (−60, 7.6, −50) ±0.3 tagged MachineCore with a PointLight)`; `check("machine rings", 2 MachineRing parts whose BaseCF.Position is within 0.1 of Core.Position)`; `check("machine panel", Body 16 × 3 × 4 at (−60, 4.5, −58) ±0.1, tagged MutationMachine, prompt "Use Machine" range 14)`; `check("machine dais", Dais radius >= 11.4, top <= 0.55, centred on (−60, −50))`; `check("machine sign", a label reading "MUTATION MACHINE" whose board faces within 15° of the direction to (0, −50))`.
- [ ] **Step 2: Run** mapcheck — expected `FAIL hand-built machine`.
- [ ] **Step 3: Build** from plaza.js sections 5 and 6 (glass case: an open cylinder becomes 12 thin glass panels round r 5.6; the dome a Glass ball half sunk into the case top; ribs as parts); drop the `prop("MutationMachine")` branch.
- [ ] **Step 4: Run** push + mapcheck (PASS), then `python3 tools/playtest.py build/checks/machine.luau` — expected PASS.

