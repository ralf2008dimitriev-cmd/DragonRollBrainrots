# Hub plaza: final review, round 2, verified

I checked each finding against the code, the ledger (`progress.md`), the plan, the spec, the mockup and the shots in `shots/`. I did not use Studio and ran no tools. Line numbers refer to `build/map.luau` unless a line says otherwise. The round 1 review is kept unchanged in `final-review-round1.md`.

**State of the tree.** `build/mapcheck.luau` and `build/checks/hubwalk.luau` were edited on 4 Nov at 18:12 with the check side of round 1. `build/map.luau` was last changed on 30 Oct at 14:16 and has none of the round 1 map fixes. As the tree stands, mapcheck FAILs three hub checks: "machine sign off the dais", "hub walks" and "machine rings". Fixes 1 to 3 below make them pass. Do not push mapcheck until `map.luau` has all three.

## Confirmed (8)

### 1. critical: the machine sign's south post stands in the 195° planter, inside the dais (mapcheck FAILs "machine sign off the dais")
This merges three findings: the two "sign in the planter" findings and part (2) of the "half-fixed tree" finding.

Line 1113 sets `signAt = CFrame.lookAt((-69.2, 0, -40.8), (0, 0, -50))`. Its RightVector is (0.132, 0, 0.991). The s = -1 footing and post are therefore at (-70.6, -51.5). That point is 10.7 from the machine centre, inside the dais (r 12). In the frame of the 195° planter (centre (-69.85, -52.64), 4.4 x 1.5), the post is 1.29 along the long axis (half-length 2.2) and 0.45 across it (half-width 0.75). So the post's centre is inside the planter. The new loop at `mapcheck.luau:695-697` requires every Footing to be more than 12.5 from (-60, -50), so this footing FAILs. The mockup's -45° turn (mockup.js:277) put both posts 16.9 from the centre. The Task 4 ruling (square facing) changed the turn but kept the origin. The ruling stands: only the origin moves.

Fix, `build/map.luau:1113`:
```lua
local signAt = CFrame.lookAt(Vector3.new(MX - 15, 0, MZ + 9.2), Vector3.new(0, 0, -50))
```
The posts land at (-76.3, -51.5) and (-73.7, -30.1), 16.4 and 24.2 from the machine. They are clear of the dais, the planters, the apron, the panel-front zone, and the tree at (-64, -20) (14.0 away). The board still faces the spawn exactly, so "machine sign" still passes. I checked the two other proposals. (MX - 12, MZ + 12) gives 13.8, so the footing's near corner is only 0.5 outside the dais kerb. (MX - 13, MZ + 13) gives 15.1 and 26.1, not the 23 its finding states. Use only the value above, so the two reviews agree.

### 2. important: WALKS has a 6th row that map.luau never builds (mapcheck FAILs "hub walks", "5 of 6 walks")
This merges the "6th WALKS row" finding with part (1) of the "half-fixed tree" finding. It also covers the gate-plinth clash; see the rejected list.

`mapcheck.luau:657` adds `{ -35, -28, -61.8, -59.6 }`. This is the bypass round 1 #5 offered round the west gate plinth. `map.luau:954-958` builds only the 5 spec walks. The clash is real: the plinth at x -33.6..-29.2, z -66.2..-61.8 fills the cross walk's full width. The check side has already chosen the bypass, so finish it on the map side.

Fix, `build/map.luau`, after line 958 (the shop forecourt):
```lua
walk(-35, -28, -61.8, -59.6)       -- a step round the west gate plinth, on the hub side
```
The walk's top is 0.25, below the floor (1.2) of the "spawn to the path" zone, so the zone check stays clear. The banner cloth above it ends at y 6.55, so the walk has head room. If the owner rejects the bypass, delete the 6th WALKS row instead. Either way, keep the map and the check in step. If the walk stays, add it to the spec's walk list.

### 3. important: ring1 lies flat, so its spin can't be seen (mapcheck FAILs "machine rings", "1 rings round the core")
This is part (3) of the "half-fixed tree" finding.

Ring1's base is `CORE_AT * A(rad(90), 0, 0)` (line 1090). Its LookVector is (0, 1, 0). The new check at `mapcheck.luau:680` requires `math.abs(BaseCF.LookVector.Y) < 0.99`, so only ring2 counts. `Hud.client.lua:322` sets `CFrame.new(pos) * Angles(0, angle, 0) * base.Rotation`, which spins the ring about world Y. A flat hoop of 16 identical segments that turns in its own plane looks still.

Fix, line 1090: change ring1's rotation from `A(rad(90), 0, 0)` to `A(rad(90 - 17), 0, 0)`. The LookVector Y is then 0.956, so the check passes. The hoop then rises and falls ±1.11 about y 7.6. It stays clear of the stem (top 6.1) and the dome. It never meets ring2, because the two rings share a centre and their radii (3.8 and 3.25) differ by 0.55, more than the 0.22 segment. Leave Hud.client as it is.

### 4. important: the core's PointLight floods the machine corner with pink
Line 1088 sets `Range = 20; Brightness = 3`. From (-60, 7.6, -50), that range reaches the panel, the dais, the apron, the cross walk, the promenade's west end and the pergola's x = -48 posts. `hub-2-canyon-mouth.png` shows a strong pink wash over the dais, the panel and the cross walk. `hub-1-spawn-to-treadmills.png` shows pink on the pergola's right end and the promenade's turn. The mockup has no light here: the Neon core and the aura are "the one bright thing" (mockup.js:254-255). The spec asks for calm colours. The plan's Produces line (plan:86) does say "PointLight Range 20 Brightness 3", so this fix changes a value the plan set. Tell the owner.

Fix, line 1088: `glowL.Range = 9; glowL.Brightness = 0.8`. Keep the light, because the "hand-built machine" check (`mapcheck.luau:674-675`) requires a PointLight on the core. The panel face is about 10.5 from the core, so it is outside the new range. 0.8 is the value round 1 gave. The round 2 finding proposed 1, and either value works.

### 5. minor: hubwalk's belt test also passes on a side rail
`checks/hubwalk.luau:26` accepts any last waypoint within 4 studs (horizontal) of (x, 4.35, -22) with Y > 1.1. The side rails (top 1.30, x ±3.1..4.0, line 1225) meet both limits. Treadmill parts are exempt from the zone check (Task 1 ruling), and `train.luau` teleports onto the belt. So a path that ends on a rail beside a blocked belt is not caught. This is unlikely with AgentRadius 2 on a 0.9-wide rail, but the Task 1 ruling relies on this check.

Fix, `build/checks/hubwalk.luau`: add `local CS = game:GetService("CollectionService")` after line 4. Then replace line 26 (`if not (last and miss < 4 and (...)) then`) with the code below. It uses the same downward ray as Economy (`Economy.lua:28-29`).
```lua
		local onBelt = true
		if t[1]:find("Treadmill") then
			local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = CS:GetTagged("Treadmill")
			local hit = last and workspace:Raycast(last + Vector3.new(0, 3, 0), Vector3.new(0, -6, 0), rp)
			onBelt = hit ~= nil and hit.Instance:GetAttribute("Tier") == t[1]
		end
		if not (last and miss < 4 and onBelt) then
```
Change the comment on line 25 to: "a treadmill path must end over that treadmill's own belt".

### 6. minor: the z-kerbs run across the walks that join them
`walk(..., "z")` (lines 944-948) lays a kerb along the whole z0 and z1 edges. The promenade's z1 kerb (z -34.4) crosses the mouth of the shop forecourt (x 53..71). The cross walk's z1 kerb (z -61.8) crosses the machine apron (x -71..-49) and, after fix 2, the bypass (x -35..-28). Each crossing leaves a darker bar, 0.07 higher than the paving, where the pavings should meet. The mockup (mockup.js:108) does the same, so this is a finish detail, not a deviation. mapcheck has no Kerb checks, so no check needs to change.

Fix: replace lines 954-955 with the code below, and leave the other walks as they are. The outer ends keep the original 0.225 overhang, and the split ends stop flush with the joining walk.
```lua
local function kerbZ(x0, x1, z) -- a kerb along a z edge, over x0..x1
	part({ Name = "Kerb", Size = Vector3.new(x1 - x0, 0.32, 0.45), CFrame = CFrame.new((x0 + x1) / 2, 0.16, z), Color = PZ.kerb, Parent = walks })
end
walk(-50, 73, -38.6, -34.4)        -- the promenade along the treadmills to the shop (kerbs open to the forecourt)
kerbZ(-50.225, 73.225, -38.6); kerbZ(-50.225, 53, -34.4); kerbZ(71, 73.225, -34.4)
walk(-71, 33.8, -66.2, -61.8)      -- the cross walk: the machine, the plaza and the path gate (kerbs open to the apron and bypass)
kerbZ(-71.225, 34.025, -66.2); kerbZ(-49, -35, -61.8); kerbZ(-28, 34.025, -61.8)
```
The WALKS rows match only the Walk parts, so "hub walks" is unaffected.

### 7. minor (optional): the WELCOME BACK subline can't be read
The PathBoard's canyon-side line `SHOP  ·  TREADMILLS  ·  MUTATION MACHINE` (line 1160) is 0.13 of the 6.4-stud panel inside the 7-stud board, so the letters are about 0.83 studs tall. In `hub-2-canyon-mouth.png`, the shot from that side, it reads as a grey smear. The size matches the mockup (mockup.js:317), so this is a legibility note, not a deviation from the spec.

Fix, line 1160: change that line's size from `0.13` to `0.17`, the same as "⬆ LEVELS 1–5" on the other face. The line then spans y 0.635..0.805 and does not touch the title or the dash. Optionally shorten the text to `SHOP  ·  TREADMILLS  ·  MACHINE`, so TextScaled is limited by height, not width.

### 8. minor: a stale comment on bannerFace
Line 196 says "Also used for the hub signs." The hub now uses `plazaBoard`/`plazaFaces`. `bannerFace` is called only at lines 290-291, for the LEVEL signs.

Fix, line 196: delete " Also used for the hub signs."

## Rejected (1)

- **The gate plinth fills the cross walk (map.luau:1131), fix GZ = -68.6.** The clash is real, but it duplicates confirmed #2, and the bypass fixes it. The proposed fix also breaks two checks. "path gate" pins the pillars at z -64 (`mapcheck.luau:706`), the value the spec sets. A plinth at z -70.8..-66.4 would also enter the "canyon mouth" walk zone (z < -67).

Merged, not rejected: the "half-fixed tree" finding is split into #1, #2 and #3. The two "machine sign in the planter" findings are folded into #1, and the "6th WALKS row" finding into #2.
