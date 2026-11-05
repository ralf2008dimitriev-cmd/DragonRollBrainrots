-- Config: every tunable number in the game lives here.
local Config = {}

---------------------------------------------------------------- RARITIES
Config.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }

Config.Rarities = {
	-- Income = $/s. Scale/Glow/Particles/SparkleSize/Wisps/Stars drive the look (BrainrotVisuals.ApplyRarity): from Epic. SpinCost = mutation machine price.
	Common    = { Income = 1,    Color = Color3.fromRGB(170,170,170), Scale = 1.0,  Glow = 0,   Particles = 0,  SpinCost = 50 },
	Uncommon  = { Income = 3,    Color = Color3.fromRGB(85,200,85),   Scale = 1.1,  Glow = 0,   Particles = 0,  SpinCost = 200 },
	Rare      = { Income = 10,   Color = Color3.fromRGB(60,140,255),  Scale = 1.2,  Glow = 0,   Particles = 0,  SpinCost = 1000 },
	Epic      = { Income = 35,   Color = Color3.fromRGB(170,80,255),  Scale = 1.35, Glow = 2,   Particles = 10, SparkleSize = 1.0,  SpinCost = 5000 },
	Legendary = { Income = 120,  Color = Color3.fromRGB(255,150,30),  Scale = 1.5,  Glow = 3,   Particles = 18, SparkleSize = 1.3, SpinCost = 25000 },
	Mythic    = { Income = 500,  Color = Color3.fromRGB(255,50,50),   Scale = 1.7,  Glow = 4,   Particles = 28, SparkleSize = 1.6, Wisps = true, SpinCost = 150000 },
	Secret    = { Income = 2500, Color = Color3.fromRGB(255,255,255), Scale = 2.0,  Glow = 6,   Particles = 60, SparkleSize = 2.0, Wisps = true, Stars = true, SpinCost = 1000000, Rainbow = true },
}

---------------------------------------------------------------- BRAINROTS
-- Blocky Italian-brainrot characters, built by build/brainrots.luau into ReplicatedStorage.Brainrots.
-- Look = which design the builder uses. Idle = its whole-body idle animation (BrainrotVisuals.IdlePose).
Config.BrainrotBaseScale = 0.9 -- size multiplier for a Common brainrot; rarity Scale multiplies it

Config.Brainrots = {
	{ Name = "Sardinello Scarpetto",     Rarity = "Common",    Look = "SneakerSardine", Idle = "jog" },
	{ Name = "Toastino Saltellino",      Rarity = "Common",    Look = "Toast", Idle = "hop" },
	{ Name = "Patatino Pensierino",      Rarity = "Common",    Look = "Potato", Idle = "ponder" },

	{ Name = "Pinguino Pizzaiolo",       Rarity = "Uncommon",  Look = "PizzaPenguin", Idle = "waddle" },
	{ Name = "Frigorifero Camminero",    Rarity = "Uncommon",  Look = "WalkingFridge", Idle = "chill" },
	{ Name = "Bananita Ballerina",       Rarity = "Uncommon",  Look = "BananaBallerina", Idle = "twirl" },

	{ Name = "Espressino Ninjino",       Rarity = "Rare",      Look = "NinjaCoffee", Idle = "ninja" },
	{ Name = "Squalo Ciabatta",          Rarity = "Rare",      Look = "FlipFlopShark", Idle = "chomp" },
	{ Name = "Gattino Lavatrice",        Rarity = "Rare",      Look = "WasherCat", Idle = "spin" },

	{ Name = "Coccodrillo Aeroplano",    Rarity = "Epic",      Look = "PlaneCroc", Idle = "fly" },
	{ Name = "Anguria Gorilla",          Rarity = "Epic",      Look = "MelonGorilla", Idle = "pound" },
	{ Name = "Polpo Telefono",           Rarity = "Epic",      Look = "PhoneOctopus", Idle = "chat" },

	{ Name = "Giraffa Spaghettona",      Rarity = "Legendary", Look = "PastaGiraffe", Idle = "derp" },
	{ Name = "Rinoceronte Tostapane",    Rarity = "Legendary", Look = "ToasterRhino", Idle = "stomp" },
	{ Name = "Elefantino Cactusino",     Rarity = "Legendary", Look = "CactusElephant", Idle = "shy" },

	{ Name = "Bombardone Pizzicone",     Rarity = "Mythic",    Look = "PizzaBomber", Idle = "zoom" },
	{ Name = "Leone Lampadina",          Rarity = "Mythic",    Look = "BulbLion", Idle = "proud" },
	{ Name = "Tartaruga Razzo",          Rarity = "Mythic",    Look = "RocketTurtle", Idle = "hover" },

	{ Name = "Mucca Galattica Spaziale", Rarity = "Secret",    Look = "GalaxyCow", Idle = "float" },
	{ Name = "Re Tungolo Mazzone",       Rarity = "Secret",    Look = "LogKing", Idle = "menace" },
	{ Name = "Imperatore Lasagnone",     Rarity = "Secret",    Look = "LasagnaEmperor", Idle = "regal" },
}

-- Old (dragon-era) names -> new names. Saved brainrots are renamed on load, same rarity, mutation kept.
Config.RenamedBrainrots = {
	["Draghetto Spaghetto"] = "Sardinello Scarpetto",
	["Sneakerino Draghino"] = "Toastino Saltellino",
	["Occhialino Fiammino"] = "Patatino Pensierino",
	["Fiammino Turbino"] = "Pinguino Pizzaiolo",
	["Pizzarello Dragonello"] = "Frigorifero Camminero",
	["Bananino Scaglino"] = "Bananita Ballerina",
	["Scaglione Cappuccione"] = "Espressino Ninjino",
	["Tostapane Volante"] = "Squalo Ciabatta",
	["Gelatino Ruggitino"] = "Gattino Lavatrice",
	["Dragonzola Formaggiola"] = "Coccodrillo Aeroplano",
	["Bombardiro Fiammardo"] = "Anguria Gorilla",
	["Spaghettone Infernone"] = "Polpo Telefono",
	["Lavazzo Dragazzo"] = "Giraffa Spaghettona",
	["Cornetto Colossetto"] = "Rinoceronte Tostapane",
	["Gondoliero Scaglioso"] = "Elefantino Cactusino",
	["Mammamia Dragonmia"] = "Bombardone Pizzicone",
	["Tortellone Tempestone"] = "Leone Lampadina",
	["Ravioli Apocalioli"] = "Tartaruga Razzo",
	["Il Grande Drago Brainrotto"] = "Mucca Galattica Spaziale",
	["Cappuccino Cosmico"] = "Re Tungolo Mazzone",
	["Lasagnone Supremone"] = "Imperatore Lasagnone",
}

---------------------------------------------------------------- WORLDS & EGGS
-- Odds are percents. MinSpeed = gate requirement. Obstacles = kinds that appear on the
-- stretch of track below this world; Spacing = studs between obstacles (smaller = harder).
Config.Worlds = {
	{ Name = "Grassy Base",   Egg = "Basic Egg", EggModel = "Egg_Grassy",     MinSpeed = 0,    EggColor = Color3.fromRGB(255,245,220),
	  Odds = { Common = 70, Uncommon = 25, Rare = 5 },
	  Obstacles = { "Rock", "Log", "Tree", "Giant" }, Spacing = 45 },
	{ Name = "Pine Forest",   Egg = "Forest Egg", EggModel = "Egg_Forest",    MinSpeed = 50,   EggColor = Color3.fromRGB(120,190,90),
	  Odds = { Common = 40, Uncommon = 35, Rare = 20, Epic = 5 },
	  Obstacles = { "Rock", "Log", "Tree", "Giant" }, Spacing = 38 },
	{ Name = "Frozen Cliffs", Egg = "Ice Egg", EggModel = "Egg_Ice",       MinSpeed = 150,  EggColor = Color3.fromRGB(170,225,255),
	  Odds = { Uncommon = 35, Rare = 35, Epic = 22, Legendary = 8 },
	  Obstacles = { "Rock", "Log", "Tree", "IceBlock", "Giant" }, Spacing = 32 },
	{ Name = "Volcano Ridge", Egg = "Lava Egg", EggModel = "Egg_Lava",      MinSpeed = 500,  EggColor = Color3.fromRGB(255,110,40),
	  Odds = { Rare = 35, Epic = 35, Legendary = 22, Mythic = 8 },
	  Obstacles = { "Rock", "Log", "Tree", "RollingBoulder", "Giant" }, Spacing = 28 },
	{ Name = "Sky Peak",      Egg = "Celestial Egg", EggModel = "Egg_Celestial", MinSpeed = 1500, EggColor = Color3.fromRGB(255,240,160),
	  Odds = { Epic = 40, Legendary = 35, Mythic = 22, Secret = 3 },
	  Obstacles = { "Tree", "RollingBoulder", "Log", "Giant" }, Spacing = 24 },
}

-- every obstacle kind the map builder knows; world lists may only use these
Config.ObstacleKinds = { "Rock", "Log", "Tree", "RollingBoulder", "Giant", "Landmark", "IceBlock" }

---------------------------------------------------------------- MAP LAYOUT (used by the map builder and the server)
-- One straight path: players walk up it and their eggs roll back down it. World k is the k-th stretch of ZoneLength.
Config.Map = {
	FootZ = -70,          -- bottom of the path, right at the base's front edge
	ZoneLength = 280,     -- flat distance of each world's stretch
	WorldHeight = 60,     -- height gained per world
	TrackX = 0,           -- centre line of the path
	TrackWidth = 190,     -- the playable ground across the canyon, cliff to cliff (the canyon cliffs are its walls)
	FinishZ = -85,        -- crossing this (rolling toward +Z) hatches the egg: on the slope, just above the base
}
-- One cliff wall around the map, as the line its columns stand on (x, z). The base's walls stand ~6 studs off the
-- outer plots (plot edges at x +-130.5, back at z 35.5; a column's inner face is ~12.5 inside the line); from the
-- base's front edge (where the path starts) the canyon cliffs beside the path are the map's edge, up past the summit.
do
	local topZ = Config.Map.FootZ - #Config.Worlds * Config.Map.ZoneLength
	Config.Map.WallLoop = { Vector2.new(-149, 54), Vector2.new(149, 54), Vector2.new(149, -70), Vector2.new(110, -70),
		Vector2.new(110, topZ - 25), Vector2.new(-110, topZ - 25), Vector2.new(-110, -70), Vector2.new(-149, -70) }
	-- the map remake, one area at a time (build/map.luau and build/mapcheck.luau read it; removed when all are true):
	-- true = that area is built the Plaza way. 0 = the base's walls, 1-5 = the worlds.
	Config.Map.PlazaAreas = { [0] = false, [1] = false, [2] = false, [3] = false, [4] = false, [5] = false }
end

---------------------------------------------------------------- RUNNING
Config.Movement = {
	StartSpeed = 10,          -- Speed stat for new players
	BaseWalkSpeed = 16,       -- Humanoid.WalkSpeed at 0 Speed
	WalkSpeedPerSpeed = 0.03, -- WalkSpeed = Base + Speed * this
	MaxWalkSpeed = 90,
}
-- flying (the place's owner and Studio testers): F toggles; keys held to climb and sink (never E: every prompt's key)
Config.Fly = {
	Speed = 80,
	Toggle = Enum.KeyCode.F,
	Up = { Enum.KeyCode.Space },
	Down = { Enum.KeyCode.Q, Enum.KeyCode.LeftControl },
}


---------------------------------------------------------------- ROLLING & DAMAGE
Config.Egg = {
	MaxHP = 100,
	BallSize = 10,            -- studs, diameter of the rolling egg
	SteerAccel = 70,          -- studs/s² of steering from WASD / joystick
	JumpVelocity = 45,
	JumpCooldown = 1.2,
	MaxSpeed = 130,           -- studs/s cap
	StartPush = 20,           -- downhill speed given when ROLL! starts
	MaxRollTime = 240,        -- seconds before a stuck egg breaks
	CrackStages = { 75, 50, 25 }, -- HP % where cracks appear
	HatchSeconds = 5,         -- hatch animation length before respawn
}

-- egg sizes found around each area: bigger eggs are luckier but roll as a bigger, harder-to-steer ball
Config.EggSizes = {
	Small  = { Scale = 0.8,  BallSize = 8,  Luck = 0 },
	Medium = { Scale = 1,    BallSize = 10, Luck = 0.10 },
	Large  = { Scale = 1.35, BallSize = 13, Luck = 0.25 },
}

Config.Damage = {
	MinImpactSpeed = 8,       -- below this, no damage
	MaxImpactSpeed = 120,     -- at or above this, max damage
	ObstacleMin = 5,
	ObstacleMax = 60,
	WallMultiplier = 0.35,    -- walls do 35% of obstacle damage
	MovingObstacleMinImpact = 30, -- spinning bars, axes, boulders always hit at least this hard
	HitCooldown = 0.5,
}

Config.Luck = {
	PerfectBonus = 0.25,      -- finish at 100% HP
	GoodBonus = 0.10,         -- finish at GoodThreshold% HP or more
	GoodThreshold = 75,
}

Config.Countdown = 3          -- "3… 2… 1… ROLL!"

---------------------------------------------------------------- MONEY, BASE, SHOP
Config.StartMoney = 0
Config.IncomeTick = 1         -- seconds between payouts

Config.Slots = {
	Start = 10,
	Max = 30,
}

-- plots grow upward: every floor adds 10 brainrot spots
Config.Floors = { SlotsPerFloor = 10, Max = 3, Price = { [2] = 500000, [3] = 30000000 } }

Config.SellValueSeconds = 60  -- selling gives 60 seconds of that brainrot's income

Config.TreadmillBeltSpeed = 14 -- how fast the belt pushes you back (studs/s)

-- Running is its own minigame on the treadmills in the base: run on one you own for its SpeedPerSecond, multiplied
-- by a streak bonus that climbs from x1 to x2 over TrainStreakSeconds of non-stop running.
Config.TrainStreakSeconds = 20
Config.Treadmills = {
	{ Name = "Wooden Treadmill",  Price = 100,     SpeedPerSecond = 1,   Color = Color3.fromRGB(150,100,60) },
	{ Name = "Iron Treadmill",    Price = 1000,    SpeedPerSecond = 3,   Color = Color3.fromRGB(160,160,170) },
	{ Name = "Gold Treadmill",    Price = 10000,   SpeedPerSecond = 8,   Color = Color3.fromRGB(255,200,40) },
	{ Name = "Diamond Treadmill", Price = 75000,   SpeedPerSecond = 20,  Color = Color3.fromRGB(120,230,255) },
	{ Name = "Lava Treadmill",    Price = 500000,  SpeedPerSecond = 50,  Color = Color3.fromRGB(255,90,20) },
	{ Name = "Galaxy Treadmill",  Price = 5000000, SpeedPerSecond = 150, Color = Color3.fromRGB(90,40,160) },
}

---------------------------------------------------------------- MUTATIONS
-- Order matters: index = tier (higher = better).
Config.Mutations = {
	{ Name = "Gold",      Multiplier = 1.5, Chance = 30, Color = Color3.fromRGB(255,215,0) },
	{ Name = "Frozen",    Multiplier = 2,   Chance = 22, Color = Color3.fromRGB(150,220,255) },
	{ Name = "Lava",      Multiplier = 2.5, Chance = 17, Color = Color3.fromRGB(255,110,20) },
	{ Name = "Diamond",   Multiplier = 3,   Chance = 13, Color = Color3.fromRGB(200,255,255) },
	{ Name = "Rainbow",   Multiplier = 5,   Chance = 9,  Color = Color3.fromRGB(255,0,255) },
	{ Name = "Galaxy",    Multiplier = 8,   Chance = 6,  Color = Color3.fromRGB(140,80,230) },
	{ Name = "Celestial", Multiplier = 12,  Chance = 3,  Color = Color3.fromRGB(255,250,200) },
}

Config.HatchMutationChance = 0.05 -- 5% chance a fresh hatch comes mutated

Config.Pity = {
	Threshold = 10,           -- spins in a row without Rainbow+
	MinTier = 5,              -- index of Rainbow in Config.Mutations
}

---------------------------------------------------------------- LOOK (visual only: nothing here changes gameplay)
-- Map meshes get this stud tile (assets/textures/stud.png, made by tools/studtile.py) as a Texture; plain parts use
-- stud surfaces. The image is the owner's "stud" upload (Asset Manager, Creator Dashboard → Development items).
Config.Look = { StudTexture = "rbxassetid://118737721843971" }
-- One theme per world, in Config.Worlds order. build/map.luau uses it for the level signs, odds boards, props,
-- decorations, obstacles' looks, walls and particles. Font is an Enum.Font name (unknown names fall back to FredokaOne).
-- TitleGradient (top, bottom) overrides Title on the banner.
-- Tree = the Blender tree model (ReplicatedStorage.Models.Props) for that world's trees; Giant = its big themed obstacle.
-- Sign = how its level sign hangs between the canyon walls: Board/Trim colours (TrimNeon glows), a Block or Log Beam
-- across the canyon, Rope or Chain hangers, and an Extra touch (Vines, Moss, Icicles, Drips or Clouds); Title/TitleStroke
-- recolour the lettering on light boards.
-- Decor = that area's voxel decorations (assets/blender/decor.py): Edge along the path's edges, Top on the wall tops,
-- Big one or two landmarks on the wall tops.
-- Landmarks = big pieces of the area's scenery (Blender props) that stand on the path as solid obstacles: every
-- third obstacle is one, taking turns through the list.
-- Wall = how its walls are dressed (the base wears Grassy Base's): rock strata in the Bands colours on
-- every cliff, a Feature (Vines, Roots, Crystals, Veins or Pillars) in FeatureColor with Accent touches, rock ledges
-- topped in Ledge, one Cascade (Water, Frozen, Lava or Light) in CascadeColor down each canyon wall, and its two
-- Builds set into the canyon walls (build/map.luau WALL BUILDS): the first stands on the ground, the second up the face.
-- Cover = what grows round the foot of its obstacles: Tufts of grass, snow Drifts, Ash with embers or cloud Puffs.
-- Fall = the colours of what drifts down over its stretch of path (petals, leaves, ash); none where it snows or sparkles.
-- Music = its background track and Ambience its quieter background sound (Music.client.lua; see SOUND below).
-- HubMood = the one lighting look for the whole map (Mood.client.lua); areas have no filters of their own.
Config.HubMood = { ClockTime = 14.5, Brightness = 2.4, OutdoorAmbient = Color3.fromRGB(150,140,130), TintColor = Color3.fromRGB(255,252,245),
	Saturation = 0.2, Contrast = 0.08, Bloom = 0.8, AtmosphereColor = Color3.fromRGB(215,230,255), Decay = Color3.fromRGB(130,160,200), Density = 0.2, Haze = 0.3, Glare = 0.05 }
Config.Themes = {
	{ Tree = "Tree_Grassy", Sign = { Board = Color3.fromRGB(196,150,96), Trim = Color3.fromRGB(120,80,45), Beam = "Block", BeamColor = Color3.fromRGB(130,88,50), Hanger = "Rope", HangerColor = Color3.fromRGB(190,165,120), Extra = "Vines", ExtraColor = Color3.fromRGB(90,170,60) }, Giant = "Giant_Mushroom", Landmarks = { "Deco_Bush", "Deco_Fence" }, Wall = { Bands = { Color3.fromRGB(185,140,95), Color3.fromRGB(120,85,55), Color3.fromRGB(205,170,120) }, Feature = "Vines", FeatureColor = Color3.fromRGB(60,140,45), Accent = Color3.fromRGB(255,130,180), Ledge = Color3.fromRGB(110,210,80), Cascade = "Water", CascadeColor = Color3.fromRGB(110,190,255), Builds = { "HobbitDoor", "Balcony" } }, Decor = { Edge = { "Deco_Flowers", "Deco_Bush", "Deco_Mushroom", "Deco_Fence" }, Top = { "Deco_Bush", "Deco_Flowers", "Deco_Fence" }, Big = { "Deco_Windmill" } }, Font = "FredokaOne", Title = Color3.fromRGB(140,255,90), TitleStroke = Color3.fromRGB(15,70,25),
	  Lines = Color3.fromRGB(255,255,255), Beam = Color3.fromRGB(215,240,255),
	  Particles = "Pollen",
	  Soil = Color3.fromRGB(150,100,60), Grass = Color3.fromRGB(110,210,80), Cover = "Tufts", Music = "rbxassetid://9047876673",
	  Fall = { Color3.fromRGB(255,170,205), Color3.fromRGB(255,250,245), Color3.fromRGB(255,225,110) }, },
	{ Tree = "Tree_Forest", Sign = { Board = Color3.fromRGB(120,80,50), Trim = Color3.fromRGB(70,45,28), Beam = "Log", BeamColor = Color3.fromRGB(100,68,40), Hanger = "Rope", HangerColor = Color3.fromRGB(175,150,105), Extra = "Moss", ExtraColor = Color3.fromRGB(80,140,60) }, Giant = "Giant_Stump", Landmarks = { "Deco_Pine", "Deco_LogPile" }, Wall = { Bands = { Color3.fromRGB(90,60,40), Color3.fromRGB(140,100,65), Color3.fromRGB(70,50,35) }, Feature = "Roots", FeatureColor = Color3.fromRGB(105,70,42), Accent = Color3.fromRGB(215,125,55), Ledge = Color3.fromRGB(70,140,70), Cascade = "Water", CascadeColor = Color3.fromRGB(90,175,235), Builds = { "MineEntrance", "LogCabin" } }, Decor = { Edge = { "Deco_Stump", "Deco_Mushroom", "Deco_LogPile", "Deco_Pine" }, Top = { "Deco_Pine", "Deco_Pine", "Deco_Stump" }, Big = { "Deco_Campfire" } }, Font = "LuckiestGuy", Title = Color3.fromRGB(255,225,120), TitleStroke = Color3.fromRGB(75,40,15),
	  Lines = Color3.fromRGB(255,240,200), Beam = Color3.fromRGB(255,215,150),
	  Particles = "Fireflies", Props = "Lanterns",
	  Soil = Color3.fromRGB(115,75,45), Grass = Color3.fromRGB(50,135,65), Cover = "Tufts", Music = "rbxassetid://1841594035", Ambience = "rbxassetid://9116258071",
	  Fall = { Color3.fromRGB(230,120,40), Color3.fromRGB(245,190,60), Color3.fromRGB(190,70,40) }, },
	{ Tree = "Tree_Ice", Sign = { Board = Color3.fromRGB(185,225,245), Trim = Color3.fromRGB(240,250,255), Beam = "Block", BeamColor = Color3.fromRGB(160,210,240), Hanger = "Rope", HangerColor = Color3.fromRGB(205,235,255), Extra = "Icicles", ExtraColor = Color3.fromRGB(220,240,255), Title = Color3.fromRGB(25,80,150), TitleStroke = Color3.fromRGB(240,250,255) }, Giant = "Giant_Iceberg", Landmarks = { "Deco_Snowman", "Deco_IceCrystal", "Deco_Igloo" }, Wall = { Bands = { Color3.fromRGB(215,235,250), Color3.fromRGB(150,180,210), Color3.fromRGB(240,248,255) }, Feature = "Crystals", FeatureColor = Color3.fromRGB(150,220,255), Accent = Color3.fromRGB(245,250,255), Ledge = Color3.fromRGB(245,250,255), Cascade = "Frozen", CascadeColor = Color3.fromRGB(185,235,255), Builds = { "IceCave", "FrozenBrainrot" } }, Decor = { Edge = { "Deco_SnowPile", "Deco_IceCrystal", "Deco_Snowman" }, Top = { "Deco_IceCrystal", "Deco_SnowPile", "Deco_Snowman" }, Big = { "Deco_Igloo" } }, Font = "Michroma", Icon = "❄", Title = Color3.fromRGB(205,245,255), TitleStroke = Color3.fromRGB(25,85,150),
	  Lines = Color3.fromRGB(110,215,255), Beam = Color3.fromRGB(190,240,255),
	  Particles = "Snow",
	  Soil = Color3.fromRGB(120,140,170), Grass = Color3.fromRGB(235,245,255), Cover = "Drifts", Music = "rbxassetid://1841593852", Ambience = "rbxassetid://9114057128", },
	{ Tree = "Tree_Lava", Sign = { Board = Color3.fromRGB(70,50,48), Trim = Color3.fromRGB(255,110,30), TrimNeon = true, Beam = "Block", BeamColor = Color3.fromRGB(60,55,58), Hanger = "Chain", HangerColor = Color3.fromRGB(85,82,86), Extra = "Drips", ExtraColor = Color3.fromRGB(255,120,30) }, Giant = "Giant_Volcano", Landmarks = { "Deco_Obsidian", "Deco_Vent" }, Wall = { Bands = { Color3.fromRGB(45,32,30), Color3.fromRGB(80,40,32), Color3.fromRGB(30,24,24) }, Feature = "Veins", FeatureColor = Color3.fromRGB(255,110,30), Accent = Color3.fromRGB(255,190,70), Ledge = Color3.fromRGB(75,70,70), Cascade = "Lava", CascadeColor = Color3.fromRGB(255,110,30), Builds = { "LairGate", "DragonSkull" } }, Decor = { Edge = { "Deco_LavaPool", "Deco_Obsidian", "Deco_Vent" }, Top = { "Deco_Obsidian", "Deco_Vent", "Deco_LavaPool" }, Big = { "Deco_Vent" } }, Font = "Bangers", Title = Color3.fromRGB(255,170,40), TitleStroke = Color3.fromRGB(95,10,0),
	  TitleGradient = { Color3.fromRGB(255,235,90), Color3.fromRGB(255,60,20) },
	  Lines = Color3.fromRGB(255,105,20), LinesNeon = true, Beam = Color3.fromRGB(255,150,60),
	  Particles = "Embers", Props = "Lava",
	  Soil = Color3.fromRGB(90,50,45), Grass = Color3.fromRGB(72,58,54), Cover = "Ash", Music = "rbxassetid://9045937563", Ambience = "rbxassetid://9112822943",
	  Fall = { Color3.fromRGB(120,115,115), Color3.fromRGB(80,75,78), Color3.fromRGB(160,155,150) }, },
	{ Tree = "Tree_Sky", Sign = { Board = Color3.fromRGB(245,240,230), Trim = Color3.fromRGB(255,205,90), Beam = "Block", BeamColor = Color3.fromRGB(230,190,90), Hanger = "Rope", HangerColor = Color3.fromRGB(255,215,120), Extra = "Clouds", ExtraColor = Color3.fromRGB(255,255,255), Title = Color3.fromRGB(170,110,20), TitleStroke = Color3.fromRGB(255,250,235) }, Giant = "Giant_Cloud", Landmarks = { "Deco_Star", "Deco_Island", "Deco_Cloud" }, Wall = { Bands = { Color3.fromRGB(250,245,235), Color3.fromRGB(230,195,120), Color3.fromRGB(240,232,215) }, Feature = "Pillars", FeatureColor = Color3.fromRGB(248,246,240), Accent = Color3.fromRGB(255,205,90), Ledge = Color3.fromRGB(255,255,255), Cascade = "Light", CascadeColor = Color3.fromRGB(255,240,170), Builds = { "TempleFront", "GoldWings" } }, Decor = { Edge = { "Deco_Cloud", "Deco_Star" }, Top = { "Deco_Cloud", "Deco_Island", "Deco_Star" }, Big = { "Deco_Rainbow", "Deco_Island" } }, Font = "Merriweather", Title = Color3.fromRGB(255,225,110), TitleStroke = Color3.fromRGB(120,80,10),
	  TitleGradient = { Color3.fromRGB(255,255,235), Color3.fromRGB(255,200,60) },
	  Lines = Color3.fromRGB(255,210,70), LinesNeon = true, Beam = Color3.fromRGB(255,230,140),
	  Particles = "Sparkles", Props = "SkyBeams",
	  Soil = Color3.fromRGB(235,205,150), Grass = Color3.fromRGB(175,240,170), Cover = "Puffs", Music = "rbxassetid://1841591222", Ambience = "rbxassetid://9114057104", },
}

---------------------------------------------------------------- SOUND
-- Music and ambience follow you from area to area (Music.client.lua: Config.Themes[k].Music and .Ambience, HubMusic
-- around the base). Sounds = the game's effects (UI.Sound in UIKit) and the map's looping sounds (build/map.luau: falls,
-- lava pools, fires). All Roblox library audio (APMOfficial music, ProSoundEffects and Roblox's own sounds), free in any
-- experience; build/audiocheck.luau loads every one of them. The areas' tracks, in order: Happy Adventure, Mischievous
-- Elves, Ice Palace, Volcanoes On Mars, Waltz of the Planets.
Config.HubMusic = "rbxassetid://9044669017" -- Cheerful Children
Config.Sounds = {
	Click = "rbxassetid://15675059323",      -- Roblox_UI_Bright_Click: buttons
	Bad = "rbxassetid://15675075163",        -- Roblox_UI_Delete: a red toast (can't afford it, a refused spin)
	Buy = "rbxassetid://9113728042",         -- Cash Register 1
	Sell = "rbxassetid://9113704038",        -- Candy Machine Coin Drops 4
	Area = "rbxassetid://9116384485",        -- Magic Burst 1: into an area further up the mountain
	Spin = "rbxassetid://9125805579",        -- Rising Whoosh: the mutation machine spins
	Reveal = "rbxassetid://9116395085",      -- Magic Glows Chiming Hits 5: its result
	Roll = "rbxassetid://16480554368",       -- Roblox pinball rolling loop: under a rolling egg, faster as it speeds up
	Pop = "rbxassetid://9113263647",         -- Balloon Pop 4: a hatch up to Rare
	Fanfare = "rbxassetid://1844584698",     -- Winner: an Epic or Legendary hatch
	BigFanfare = "rbxassetid://1845411858",  -- Top Prize: a Mythic or Secret hatch
	Waterfall = "rbxassetid://9120552550",   -- Waterfall Steady Stream 1: at a fall's pool
	LavaFall = "rbxassetid://9112823197",    -- Lava Rumble 1: at a lava fall's pool
	LavaPool = "rbxassetid://9120500963",    -- Water Boil 3: lava pools bubbling
	Fire = "rbxassetid://9112780462",        -- Fireplace Constant Burning Flame 4: fire bowls and the campfire
}

---------------------------------------------------------------- DATA
Config.DataStoreName = "DragonRollBrainrots_v1"
Config.AutosaveInterval = 60

---------------------------------------------------------------- SELF-CHECK
-- Catches typos when you tweak odds: every table must add up to 100.
local function sum(t) local s = 0 for _, v in pairs(t) do s += v end return s end
for i, w in ipairs(Config.Worlds) do
	assert(sum(w.Odds) == 100, ("Config: World %d odds sum to %d, not 100"):format(i, sum(w.Odds)))
	for rarity in pairs(w.Odds) do
		assert(Config.Rarities[rarity], ("Config: World %d has unknown rarity %s"):format(i, rarity))
	end
end
local mutTotal = 0
for _, m in ipairs(Config.Mutations) do mutTotal += m.Chance end
assert(mutTotal == 100, ("Config: mutation odds sum to %d, not 100"):format(mutTotal))
local rarityOf = {}
for _, b in ipairs(Config.Brainrots) do
	assert(Config.Rarities[b.Rarity], "Config: bad rarity on " .. b.Name)
	rarityOf[b.Name] = b.Rarity
end
for old, new in pairs(Config.RenamedBrainrots) do
	assert(rarityOf[new], "Config: rename target missing: " .. old .. " -> " .. new)
end
assert(#Config.Themes == #Config.Worlds, "Config: need exactly one theme per world")

return Config
