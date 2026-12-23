### Task 6: Walk test, full suite, screenshots, hand-off

**Files:**
- Create: `build/checks/hubwalk.luau`

**Interfaces:**
- Consumes: everything above.

- [ ] **Step 1: Write the check** `hubwalk.luau`: PathfindingService (AgentRadius 2, AgentHeight 5, AgentCanJump true) from (0, 3, −50) to each treadmill's step-on point (x, 3, −16), the counter front (62, 3, −31), the panel front (−60, 3, −63) and up the canyon (0, Util.TrackY(−95) + 3, −95); `PASS` when all are `Success`, else `FAIL <target>`. ComputeAsync yields: run it in `task.spawn` and report through a player attribute with `WAIT` (as `coins.luau` does).
- [ ] **Step 2: Run** `python3 tools/playtest.py build/checks/hubwalk.luau` — expected PASS.
- [ ] **Step 3: Full suite:** `tools/check.py build/selftest.luau build/mapcheck.luau build/modelstest.luau build/egglook.luau build/audiocheck.luau`; `tools/playtest.py` on every check except plotwalk and rollcam, then plotwalk and rollcam alone — all PASS except `serversize` (owner's Max Players).
- [ ] **Step 4: Screenshots** in edit mode (`capture_screenshot`): from the spawn toward the treadmills, from the canyon mouth over the hub, from above; save them in the ledger and send them to the owner.
