# Hub plaza: final review, verified

I checked each finding against the code, the plan, the spec, the mockup and the three shots in `shots/`. I did not use Studio and ran no tools. Line numbers refer to `build/map.luau` unless a line says otherwise.

## Confirmed (10)

### 1. important: the machine sign's south post stands in the 195° planter, inside the dais
The Task 4 ruling changed the sign to `CFrame.lookAt` but left its origin at (-69.2, -40.8) (line 1113). Its right vector is then about (0.13, 0, 0.99). That puts the s = -1 post and its 1.9 footing at (-70.6, -51.5). This point is 10.7 from the machine (dais r 12). Measured in the planter's frame, the post's offset from the 195° planter (centre (-69.85, -52.64), 4.4 x 1.5) is 1.30 along the planter's long axis (half-length 2.2) and 0.45 across it (half-width 0.75). So the post's centre sits inside the planter. The ruling recorded only the cost "reads less from the shop side". No check covers the dais.

Fix:
- `build/map.luau:1113`: `local signAt = CFrame.lookAt(Vector3.new(MX - 15, 0, MZ + 9.2), Vector3.new(0, 0, -50))`. The posts then land at (-76.3, -51.5) and (-73.7, -30.1), 16.4 and 24.2 from the machine. They are clear of the dais, the planters, the apron and the tree at (-64, -20) (14 away). The board still faces the spawn exactly, so the "machine sign" check passes.
- `build/mapcheck.luau`, in the machine `do` block after "machine sign":
  ```lua
  for _, f in ipairs(mmM and mmM:FindFirstChild("MachineSign") and mmM.MachineSign:GetChildren() or {}) do
  	if f.Name == "Footing" then check("machine sign off the dais", Vector3.new(f.Position.X + 60, 0, f.Position.Z + 50).Magnitude > 12.5, f:GetFullName()) end
  end
  ```

### 2. important: no check shows that a player can get onto a belt
In `build/checks/hubwalk.luau:15` the treadmill target is (x, 3, -16). That point is on the grass, 2 studs past the frame's +z end (z -18). `train.luau` teleports the root onto the belt. So a belt that is fenced off still passes both checks. The Task 1 ruling exempts treadmill parts from the zone check because "hubwalk/train would catch a blocked belt", and neither check does.

Fix, in `build/checks/hubwalk.luau`:
- line 15: `Vector3.new((i - (#Config.Treadmills + 1) / 2) * 16, 1.35 + 3, -22)`. This is on the belt (z -31..-19), 3 studs in from its step-on end.
- line 22: change `if not (last and miss < 4) then` to `if not (last and miss < 4 and (not t[1]:find("Treadmill") or last.Y > 1.1)) then`. The frame top is at 0.8 and the belt top at 1.35. A threshold of 1.1 separates them and still allows a waypoint that sits exactly at 1.35, which the finding's "> 1.35" would reject. Every treadmill tier name in Config ends in " Treadmill".
- Update the header comment: "every treadmill's belt (its step-on half)".

### 3. important: the spawn star is a cross
Lines 934-938 build a 0.55 x 6.7 tan bar centred at z -50.35 and a 6 x 0.55 tan bar over two thin green diagonals. `hub-1-spawn-to-treadmills.png` shows a brown cross (a grave marker) on the spawn. The plan (Task 1 step 4) and the spec ask for "a flat star inlay ... the long point toward -z". The mockup (`hub-plaza-mockup.js:93-102`) draws two 4-pointed stars, 8 vertices each. Mockup r = 0.4 x 11.2 = 4.48. The long star has R 3.58, inner radius w 0.67 and rot 0 (one tip toward -z). The small star has R 2.24, w 0.49 and rot 45°.

Fix: replace lines 934-938 with the code below and keep line 939 (the red dot). Each star is a flat square (corners at the inner radius) and 4 points. Each point is two right-triangle WedgeParts, laid flat (local X vertical), right angle on the point's axis at the square's edge. The code follows the stock Roblox wedge (full back face at +Z), like the kiosk gables. The build prints `wedgeHighAtPlusZ` to confirm it. 18 parts instead of 4.
```lua
local function star(R, w, rot, colour, y) -- a flat 4-point star: tips at R, inner corners at w, first tip at rot from -z
	local c, h = Vector3.new(0, y, -50), w * math.sqrt(0.5)
	local u0 = Vector3.new(math.sin(rot), 0, -math.cos(rot))
	deco({ Name = "Inlay", Size = Vector3.new(w * math.sqrt(2), 0.02, w * math.sqrt(2)), CFrame = CFrame.lookAt(c, c + u0), Color = colour, Parent = plaza })
	for k = 0, 3 do
		local a = rot + k * math.pi / 2
		local u = Vector3.new(math.sin(a), 0, -math.cos(a))
		for _, s in ipairs({ -1, 1 }) do
			local p = Vector3.new(-u.Z, 0, u.X) * s
			deco({ Class = "WedgePart", Name = "Inlay", Size = Vector3.new(0.02, h, R - h), Color = colour, Parent = plaza,
				CFrame = CFrame.fromMatrix(c + u * (h + (R - h) / 2) + p * h / 2, u:Cross(p), p, -u) })
		end
	end
end
star(2.24, 0.49, math.pi / 4, C(169, 196, 151), 1.02) -- the small diagonal star
star(3.58, 0.67, 0, C(196, 164, 118), 1.025)         -- the long star, its top point toward the path
```

### 4. important: the core's PointLight floods the machine corner with pink
The light is set at line 1088: Range 20, Brightness 3. `hub-2-canyon-mouth.png` and `hub-3-above.png` show pink over the dais, panel, apron and the east end of the cross walk. The mockup has no light here: "its core and rings are the one bright thing" (mockup:223, 395). The plan's Produces line does say "PointLight Range 20 Brightness 3", so this change departs from the plan's value. The mapcheck (`mapcheck.luau:675`) asks only that a PointLight exists.

Fix, line 1088: `glowL.Range = 9; glowL.Brightness = 0.8`. This keeps the light inside the glass case (r 5.6) with a little spill. The light stays, so mapcheck still passes. Tell the owner this changes a value the plan set.

### 5. minor: the cross walk runs through both gate plinths
The walk at line 955 spans x -71..33.8, z -66.2..-61.8. Each 4.4 x 4.4 plinth at x ±31.4, z -64 covers its full width. The west plinth cuts the walk between the spawn and the machine. The east plinth caps the walk's end. `hub-2` shows the paving running into both pillars. The layout comes from the spec and the mockup, so this is the owner's call.

Fix (owner to choose): the smallest change is a paved bypass on the hub side of the west plinth. Add `walk(-35, -28, -61.8, -59.6)` after line 957, and add `{ -35, -28, -61.8, -59.6 }` to `WALKS` in `mapcheck.luau:657`. The other option is to stop the walk at the plinths: `walk(-71, -33.6, ...)` and `walk(-29.2, 29.2, ...)`, with the matching `WALKS` rows and both walk lines in the spec.

### 6. minor: ring1 lies flat, so its spin can't be seen
`Hud.client.lua:321` sets `CFrame.new(pos) * Angles(0, angle, 0) * base.Rotation`, a spin about world Y. Ring1's base `CORE_AT * A(rad(90), 0, 0)` (line 1090) lays its hoop in the XZ plane. A flat ring of 16 identical segments turning in its own plane looks still, in Fast mode too. The mockup tilts r1 (`rotation.x = sin(t*0.6)*0.3`).

Fix, line 1090: change ring1's rotation to `A(rad(90 - 17), 0, 0)`. The Y-spin then shows as a precessing hoop. Leave Hud.client and the "machine rings" check as they are (the check tests only BaseCF.Position).

### 7. minor: the ribs block both sightlines, and the case has no rim or arches
At lines 1074-1076 the ribs sit at 0/90/180/270°. The 0° rib (+x) stands between the spawn and the core, and the 270° rib stands between the panel front and the core. The mockup (mockup:244) uses (k + 0.5)·90° and adds a white rim at y 8.3, r 5.66, and two white half-arches over the dome (mockup:246-248).

Fix:
- line 1075: `local a = (k + 0.5) / 4 * 2 * math.pi`.
- line 1070: `local a = k / 12 * 2 * math.pi`. The pane joins move to 15° + 30°·n, so 45/135/225/315 are joins and the ribs still land on them.
- Optional: a rim of 16 white deco segments at r 5.66, y 8.3, size (0.2, 2π·5.66/16 + 0.06, 0.2). Use the RingSegment pattern from line 1094 with `CORE_AT.Position + (0, 0.7, 0)` and `A(rad(90), 0, 0)`, anchored deco, not welded. Skip the arches.

### 8. minor: the console face fills the whole board edge to edge
In `consoleFace` (lines 1207-1208) the cream panel is `UDim2.fromScale(1, 1)` of the 7.6 x 1.8 console. The mockup paints a 7.2 x 1.45 face (mockup:160) and leaves a timber border.

Fix, line 1208: `panel.AnchorPoint = Vector2.new(0.5, 0.5); panel.Position = UDim2.fromScale(0.5, 0.5); panel.Size = UDim2.fromScale(7.2 / 7.6, 1.45 / 1.8)`. The stripe, dot and label are children of the panel, so they scale with it.

### 9. minor: the spawn pad's size is assumed, not set
Line 910 says "12 x 12 with its top at 1", and mapcheck:655 asserts that size. Line 910 sets only the CFrame. The plinth and inlay heights also assume a pad 1 stud tall.

Fix: before line 910, add `spawn.Size = Vector3.new(12, 1, 12)`.

### 10. minor: the retired Blender hub props still build and import
`map.luau` no longer calls `prop("Shop" | "MutationMachine" | "Treadmill")`, and the plan says those props "stop being used in the hub". They still ship, though. `assets/blender/props.py:266` MODELS builds Treadmill, TreadmillKiosk and MutationMachine (builders `treadmill`/`kiosk`/`machine` at lines 18/53/91). `assets/blender/structures.py:335` builds Shop (`shop` at line 281). `src/ReplicatedStorage/ModelPalette.lua:65,69-71` holds their palettes, and `build/models.luau:210-215` reports the treadmill console's orientation.

Fix:
- Delete those four MODELS entries and their builder functions.
- Delete the `models.luau:210-215` block.
- Re-run `assets/blender/export.py` to regenerate ModelPalette (it is generated, so don't hand-edit it).
- On the next models push, delete `RS.Models.Props.{Shop,Treadmill,TreadmillKiosk,MutationMachine}`. Do this only after the other agent has finished with Studio.

## Rejected (3)

- **machine.luau never touches the world.** The spin, choose and sell hooks are what that check is meant to test. Prompt reach is already fixed by constants: mapcheck pins Body at (-60, 4.5, -58) with range 14, and ShopCounter at (62, ·, -25) with range 12. The hubwalk targets are fixed too, so the distances are always 5.2 and 6.1.
- **Kiosk gable wedges guess the high side.** The guess is right: a stock Roblox WedgePart has its full face at +Z, which is the same fact the probe measures. The claim that the probe's user was removed is also wrong, because `wedgeRot` is still used at line 105 (path soil). No defect.
- **Pergola uses fixed numbers.** Config has 6 treadmills and the plan pins posts at ±16/±48, so there is no current defect. The zone check would catch a post on a belt. The proposed `±half/3` puts posts on belts for any other count: for n = 7 a post lands at 18.7, inside the 12..20 treadmill.
