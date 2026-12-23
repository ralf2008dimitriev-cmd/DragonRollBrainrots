# Mac review of the draft shared.md (Studio feasibility)

Written on the owner's Mac by a read-only critic that checked the draft against the real code and Studio's quirks.
Apply every critical and important item in your revise step of shared.md; minor ones where cheap.

## 1. [critical] section 1.3, 7.2, 7.3, 7.4, 1.5 (mapcheck switch helper)

Issue: The new helper `local function plaza(k)` goes in after mapcheck.luau:13, but mapcheck.luau:649 already declares a top-level `local plaza = hubF and hubF:FindFirstChild("SpawnPlaza")`, which shadows it. Every guard after line 649 calls the SpawnPlaza instance or nil instead of the helper, so mapcheck errors with 'attempt to call a Instance value' even when every switch is false. That covers the guards at 901-905, 1011, 1012-1015, 1042, 1163-1165, the world-sounds replacement, 1198 and 1206-1211, plus the whole 7.3 block (`if not plaza(k) then continue end`). check.py then prints 'FAIL error: ...', so Task 0 step 6 cannot pass.

Fix: Rename the helper wherever the doc uses it, e.g. `local function isPlaza(k) return PLAZA[k] == true end` (keep `PLAZA` and `anyPlaza`). Replace every `plaza(k)`, `plaza(lavaK)` and `plaza(Util.WorldAt(...))` in 1.3, 7.2, 7.3 and 7.4 with `isPlaza(...)`, and list `isPlaza` in the 1.5 cleanup. Add one line: "mapcheck.luau:649 already has a local `plaza` (the hub's SpawnPlaza): never reuse that name."

## 2. [critical] section 3.3 (optional stream on cascade)

Issue: The doc says `local function cascade(on, d, g, top, w, r)` with `r = r or wrng` and every `wrng:` in the body becoming `r:`. But cascade already declares `local r = width / 2 + 3` at map.luau:1500 (the pool radius), right after its first wrng draw at 1499. Every later draw (1525, 1527, 1528, 1540-1541, 1558-1569) would call `r:NextNumber` on a number and fail with 'attempt to index number with NextNumber'. Lines 18-21 have already destroyed workspace.Map by then, so the Task 0 rebuild stops halfway and leaves Studio with a half-built map.

Fix: Give cascade's stream parameter another name: `local function cascade(on, d, g, top, w, rs)`, first line `rs = rs or wrng`, and every `wrng:` in old lines 1488-1584 becomes `rs:` (the pool radius `r` stays as it is). Add a note: "cascade already has a local `r` (the pool radius at old 1500): do not name the stream `r` there." Update the call in 4.9 to match (the last argument stays `rw`).

## 3. [important] section 7.2 (wall-top decor guard)

Issue: `onWallIn[Util.WorldAt(p.Position)] += 1` does compound assignment on a nil table field, which raises 'attempt to perform arithmetic on nil'. `onWallIn` is also never declared. Today every area has OnWall decorations, so mapcheck errors at line 1028 with all switches false. The new rule (at least 6 per non-Plaza area) also replaces the old one (at least 30 in total), so the claim 'with all switches false mapcheck does exactly what it does today' is not guaranteed.

Fix: Write it out exactly. Line 1022: `local pools, onWall, onWallIn = {}, 0, {}`. Next to `onWall += 1` at 1028: `local wk = Util.WorldAt(p.Position); onWallIn[wk] = (onWallIn[wk] or 0) + 1`. Line 1042: `if not anyPlaza then check("wall-top decor", onWall >= 30, onWall .. " wall-top decorations marked OnWall") else for k = 1, NW do if not isPlaza(k) then check("wall-top decor", (onWallIn[k] or 0) >= 6, ("area %d: %d"):format(k, onWallIn[k] or 0)) end end end`.

## 4. [important] section 9.1 step 6, 9.2 step 7, 9.3 (test suite)

Issue: 'All playtest checks PASS (tools/playtest.py, every file in build/checks/)' cannot be met as written. build/checks/serversize.luau always FAILs in Studio because Players.MaxPlayers reads the published place. plotwalk.luau must run in its own playtest (LoadCharacter yields), and the earlier hub task ran rollcam.luau alone too (.superpowers/sdd/2026-10-29-hub-plaza/task-6-brief.md:11). The doc also leaves out the edit-mode suite the hub task used, which includes audiocheck.luau (it answers WAIT and polls).

Fix: Replace the wording with the suite this repo already uses: (1) `python3 tools/check.py build/selftest.luau build/mapcheck.luau build/modelstest.luau build/egglook.luau build/audiocheck.luau`; (2) `python3 tools/playtest.py` with every file in build/checks/ except plotwalk.luau and rollcam.luau; (3) `python3 tools/playtest.py build/checks/plotwalk.luau`, then `python3 tools/playtest.py build/checks/rollcam.luau`, each in its own playtest. Done = all PASS except serversize, which is a known, expected FAIL (owner's Max Players setting) and must not be 'fixed'.

## 5. [important] section 1.1, 2.5, 9.1 steps 1 and 6, 9.2 (running the tools)

Issue: The doc never says how the Mac tools behave. tools/push.py:17 times out after 60 s, and the first bridge call after a map rebuild often times out while Studio is still building. A builder who re-pushes map.luau then runs a second build on top of the first. Nothing mentions wait_studio.sh, which exists only at .superpowers/sdd/2026-10-29-hub-plaza/wait_studio.sh. The fingerprint run is also unclear: `python3 tools/check.py build/fingerprint.luau` exits 1 by design and prints `fingerprint.luau: Path=...` (prefix on the first line). fingerprint-baseline.txt's line 1 is that command comment, so 'its first seven lines equal fingerprint-baseline.txt' does not match the file as it is.

Fix: Add a short 'Running the tools' paragraph to 1.1. Rebuild with `python3 tools/push.py build/map.luau`. If that or the next call times out, do not push again: run `bash .superpowers/sdd/2026-10-29-hub-plaza/wait_studio.sh`, then go on. Run the fingerprint with `python3 tools/check.py build/fingerprint.luau` (exit 1 is normal), strip the `fingerprint.luau: ` prefix, and compare the output with lines 2-8 of fingerprint-baseline.txt (line 1 is the command). In 2.5, append the `Solids=` and `Tags=` lines at the end of the file, after line 8. For a diff, set `local DETAIL = "Walls"` (fingerprint.luau:6) and set it back to nil before committing.

## 6. [important] section 9.1 step 7 (smoke test of the switch)

Issue: The steps are only 'set it back to false and remove the stub'. That leaves the open Studio place with the pushed Config at `PlazaAreas[1] = true` and world 1 stripped until someone pushes Config and rebuilds. The place is the owner's live dev place, and another agent may use Studio. mapcheck is also not mentioned: during the smoke test it will FAIL (the Plaza checks find no LevelSign or OddsBoard), which a builder could take for a real failure.

Fix: Change step 7 to: '... confirm the strip and the fingerprint (all 9 lines equal). mapcheck is expected to FAIL here on the plaza checks; ignore it. Then set PlazaAreas[1] back to false, remove the stub, run `python3 tools/push.py src/ReplicatedStorage/Config.lua` and `python3 tools/push.py build/map.luau`, and rerun the fingerprint (equal) and mapcheck (PASS) before committing. Never save or publish the place while an area is stripped by a stub.'

## 7. [important] section 3.2 (proof), 1.4, 9.1 step 6, 9.3 (screenshot equality)

Issue: The doc wants hub shots to be 'pixel-equal (edit mode, Life idle)' and asks Task 0 to confirm every one of the 37 retaken views 'equals its before-shot'. ParticleEmitters animate in Studio edit mode: each world's Particles box (Pollen, Snow, Embers and others), the cascades' Flow emitters and the smoke puffs. So two shots are never pixel-equal. Also, capture_screenshot returns a white viewport when the Studio window is not on screen (.superpowers/sdd/2026-10-29-hub-plaza/progress.md:20).

Fix: Change 'pixel-equal' and 'equals' to 'looks the same when both PNGs are read side by side (particles and falling streaks aside)'. Add to 8.1: 'Studio's window must be visible on screen; a white or blank viewport is a failed capture, so retake it; never count it as a pass or a before-shot.'

## 8. [minor] section 3.2 / 3.4 (Plaza.plazaBoard)

Issue: Task 0 exports `Plaza.plazaBoard`, but its body is `plazaFaces(part(props), sides)` (map.luau:898-901). That makes a collidable, touchable, queryable part. If a world task uses it for a sign, it breaks rule 2.1 ('never part') and the new Solids fingerprint line changes.

Fix: In 3.4, add: '`Plaza.plazaBoard` is the hub's (it uses part and collides): never call it in PLAZA AREAS. Make the board with `deco{...}` and call `Plaza.plazaFaces(board, sides)`.'

## 9. [minor] section 1.2 / 5.2 / 3.4 (where Task 0 puts the palette)

Issue: 1.2 says 'Task 0 writes exactly this', but its code has no palette. 5.2 says Task 0 writes `Plaza.palette` 'in the shared block of PLAZA AREAS', and 3.4 says that shared block is written by the world 1 task, after the strip loop and before the build loop. A Task 0 builder following 1.2 literally leaves out `Plaza.palette`, and world builders then index nil.

Fix: Add the palette to 1.2's code: between the strip loop and the build loop, write `do -- the area palettes (5.2)` followed by `local PZ = Plaza.PZ` and `Plaza.palette = { ... }`, then `end`. Say that the world 1 task's shared-builders block goes right after it.
