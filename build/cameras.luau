-- Camera views for the worlds-plaza before/after shots: [world] = { view = { eye, target } }.
-- Computed in Studio 2026-11-04 from Util.TrackY, Stadium.World<k>.SignBoard.Banner and Map.Eggs.World<k>.LargeEgg (first one).
-- odds (2026-11-05): eye (-72, Y+8, zo), target (-95.6, Y+7.1, zo), zo = signZ(k)-14, Y = Util.TrackY(zo).
-- Shoot with FieldOfView 70, CFrame.lookAt(eye, target). W3/W5 foot sit at x=-25 to dodge a snowman/mushroom; W5 top sits inside the end wall (z=-1462).
return {
	[1] = {
		foot = { eye = Vector3.new(0.0, 16.6, -82.0), target = Vector3.new(0.0, 44.3, -230.0) },
		top = { eye = Vector3.new(0.0, 85.0, -365.0), target = Vector3.new(0.0, 21.4, -170.0) },
		above = { eye = Vector3.new(0.0, 230.0, 70.0), target = Vector3.new(0.0, 30.0, -230.0) },
		sign = { eye = Vector3.new(0.0, 52.9, -43.5), target = Vector3.new(0.0, 56.9, -98.5) },
		wall = { eye = Vector3.new(20.0, 48.6, -180.0), target = Vector3.new(110.0, 71.4, -240.0) },
		egg = { eye = Vector3.new(28.8, 14.2, -114.2), target = Vector3.new(34.8, 11.2, -122.2) },
		odds = { eye = Vector3.new(-72.0, 17.9, -116.0), target = Vector3.new(-95.6, 17.0, -116.0) },
	},
	[2] = {
		foot = { eye = Vector3.new(0.0, 76.6, -362.0), target = Vector3.new(0.0, 104.3, -510.0) },
		top = { eye = Vector3.new(0.0, 145.0, -645.0), target = Vector3.new(0.0, 81.4, -450.0) },
		above = { eye = Vector3.new(0.0, 290.0, -210.0), target = Vector3.new(0.0, 90.0, -510.0) },
		sign = { eye = Vector3.new(0.0, 106.9, -295.5), target = Vector3.new(0.0, 110.9, -350.5) },
		wall = { eye = Vector3.new(20.0, 108.6, -460.0), target = Vector3.new(110.0, 131.4, -520.0) },
		egg = { eye = Vector3.new(56.1, 104.5, -535.9), target = Vector3.new(62.1, 101.5, -543.9) },
		odds = { eye = Vector3.new(-72.0, 71.9, -368.0), target = Vector3.new(-95.6, 71.0, -368.0) },
	},
	[3] = {
		foot = { eye = Vector3.new(-25.0, 136.6, -642.0), target = Vector3.new(-10.0, 164.3, -790.0) },
		top = { eye = Vector3.new(0.0, 205.0, -925.0), target = Vector3.new(0.0, 141.4, -730.0) },
		above = { eye = Vector3.new(0.0, 350.0, -490.0), target = Vector3.new(0.0, 150.0, -790.0) },
		sign = { eye = Vector3.new(0.0, 166.9, -575.5), target = Vector3.new(0.0, 170.9, -630.5) },
		wall = { eye = Vector3.new(20.0, 168.6, -740.0), target = Vector3.new(110.0, 191.4, -800.0) },
		egg = { eye = Vector3.new(-4.0, 161.2, -800.1), target = Vector3.new(2.0, 158.2, -808.1) },
		odds = { eye = Vector3.new(-72.0, 131.9, -648.0), target = Vector3.new(-95.6, 131.0, -648.0) },
	},
	[4] = {
		foot = { eye = Vector3.new(0.0, 196.6, -922.0), target = Vector3.new(0.0, 224.3, -1070.0) },
		top = { eye = Vector3.new(0.0, 265.0, -1205.0), target = Vector3.new(0.0, 201.4, -1010.0) },
		above = { eye = Vector3.new(0.0, 410.0, -770.0), target = Vector3.new(0.0, 210.0, -1070.0) },
		sign = { eye = Vector3.new(0.0, 226.9, -855.5), target = Vector3.new(0.0, 230.9, -910.5) },
		wall = { eye = Vector3.new(20.0, 228.6, -1020.0), target = Vector3.new(110.0, 251.4, -1080.0) },
		egg = { eye = Vector3.new(-8.8, 215.4, -1053.2), target = Vector3.new(-14.8, 212.4, -1061.2) },
		odds = { eye = Vector3.new(-72.0, 191.9, -928.0), target = Vector3.new(-95.6, 191.0, -928.0) },
	},
	[5] = {
		foot = { eye = Vector3.new(-25.0, 256.6, -1202.0), target = Vector3.new(-10.0, 284.3, -1350.0) },
		top = { eye = Vector3.new(0.0, 330.0, -1462.0), target = Vector3.new(0.0, 261.4, -1290.0) },
		above = { eye = Vector3.new(0.0, 470.0, -1050.0), target = Vector3.new(0.0, 270.0, -1350.0) },
		sign = { eye = Vector3.new(0.0, 286.9, -1135.5), target = Vector3.new(0.0, 290.9, -1190.5) },
		wall = { eye = Vector3.new(20.0, 288.6, -1300.0), target = Vector3.new(110.0, 311.4, -1360.0) },
		egg = { eye = Vector3.new(58.4, 298.2, -1439.8), target = Vector3.new(64.4, 295.2, -1447.8) },
		odds = { eye = Vector3.new(-72.0, 251.9, -1208.0), target = Vector3.new(-95.6, 251.0, -1208.0) },
	},
	-- area 0 (the base's walls): walls looks from just inside world 1 over the finish and the hub (also the seam view);
	-- side looks at the east base wall over the shop
	hub = {
		walls = { eye = Vector3.new(0.0, 22.0, -100.0), target = Vector3.new(0.0, 30.0, 40.0) },
		side = { eye = Vector3.new(-60.0, 12.0, -40.0), target = Vector3.new(149.0, 40.0, -10.0) },
	},
}
