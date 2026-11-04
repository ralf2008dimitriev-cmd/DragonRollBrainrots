### Task 5: Coin pops and quiet Studio sounds

**Files:** Create `src/StarterPlayer/StarterPlayerScripts/Coins.client.lua`; Modify `src/ServerScriptService/Main.server.lua` (Studio-only `Net.Func("DevCoins")`), `build/map.luau` (`loopSound` Volume 0); Create `build/checks/coins.luau`.

**Interfaces:** Coins.client.lua: every 2.5 s (random phase per brainrot) a "+" .. `Util.Money(income × 2.5)` text rises 3 studs and fades over 1.2 s above each brainrot with an `Income` attribute within 120 studs of the camera; nothing when `UI.Settings.Animations` is off; Studio-only `DevCoins` answers with the number of pops started in the last 5 s.

- [ ] Step 1: coins.luau (DevCam pattern): with the player home and ≥ 1 brainrot, `DevCoins` reports > 0 pops; FAIL otherwise.
- [ ] Step 2: run → FAIL (no script).
- [ ] Step 3: implement (one Heartbeat loop, one BillboardGui per brainrot reused).
- [ ] Step 4: push, run coins.luau → PASS; map rebuild leaves every WorldSound at Volume 0 with its `Volume` attribute (mapcheck line).

