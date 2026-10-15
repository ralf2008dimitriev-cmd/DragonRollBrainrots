-- Config: every tunable number in the game lives here.
local Config = {}

---------------------------------------------------------------- RARITIES
Config.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }

Config.Rarities = {
	-- Income = $/s. Scale/Glow/Particles drive the look. SpinCost = mutation machine price.
	Common    = { Income = 1,    Color = Color3.fromRGB(170,170,170), Scale = 1.0,  Glow = 0,   Particles = 0,  SpinCost = 50 },
	Uncommon  = { Income = 3,    Color = Color3.fromRGB(85,200,85),   Scale = 1.1,  Glow = 0.5, Particles = 2,  SpinCost = 200 },
	Rare      = { Income = 10,   Color = Color3.fromRGB(60,140,255),  Scale = 1.2,  Glow = 1,   Particles = 4,  SpinCost = 1000 },
	Epic      = { Income = 35,   Color = Color3.fromRGB(170,80,255),  Scale = 1.35, Glow = 2,   Particles = 8,  SpinCost = 5000 },
	Legendary = { Income = 120,  Color = Color3.fromRGB(255,150,30),  Scale = 1.5,  Glow = 3,   Particles = 14, SpinCost = 25000 },
	Mythic    = { Income = 500,  Color = Color3.fromRGB(255,50,50),   Scale = 1.7,  Glow = 4,   Particles = 22, SpinCost = 150000 },
	Secret    = { Income = 2500, Color = Color3.fromRGB(255,255,255), Scale = 2.0,  Glow = 6,   Particles = 35, SpinCost = 1000000, Rainbow = true },
}

---------------------------------------------------------------- BRAINROTS
-- Blocky Italian-brainrot characters, built by build/brainrots.luau into ReplicatedStorage.Brainrots.
-- Look = which design the builder uses.
Config.BrainrotBaseScale = 0.9 -- size multiplier for a Common brainrot; rarity Scale multiplies it

Config.Brainrots = {
	{ Name = "Sardinello Scarpetto",     Rarity = "Common",    Look = "SneakerSardine" },
	{ Name = "Toastino Saltellino",      Rarity = "Common",    Look = "Toast" },
	{ Name = "Patatino Pensierino",      Rarity = "Common",    Look = "Potato" },

	{ Name = "Pinguino Pizzaiolo",       Rarity = "Uncommon",  Look = "PizzaPenguin" },
	{ Name = "Frigorifero Camminero",    Rarity = "Uncommon",  Look = "WalkingFridge" },
	{ Name = "Bananita Ballerina",       Rarity = "Uncommon",  Look = "BananaBallerina" },

	{ Name = "Espressino Ninjino",       Rarity = "Rare",      Look = "NinjaCoffee" },
	{ Name = "Squalo Ciabatta",          Rarity = "Rare",      Look = "FlipFlopShark" },
	{ Name = "Gattino Lavatrice",        Rarity = "Rare",      Look = "WasherCat" },

	{ Name = "Coccodrillo Aeroplano",    Rarity = "Epic",      Look = "PlaneCroc" },
	{ Name = "Anguria Gorilla",          Rarity = "Epic",      Look = "MelonGorilla" },
	{ Name = "Polpo Telefono",           Rarity = "Epic",      Look = "PhoneOctopus" },

	{ Name = "Giraffa Spaghettona",      Rarity = "Legendary", Look = "PastaGiraffe" },
	{ Name = "Rinoceronte Tostapane",    Rarity = "Legendary", Look = "ToasterRhino" },
	{ Name = "Elefantino Cactusino",     Rarity = "Legendary", Look = "CactusElephant" },

	{ Name = "Bombardone Pizzicone",     Rarity = "Mythic",    Look = "PizzaBomber" },
	{ Name = "Leone Lampadina",          Rarity = "Mythic",    Look = "BulbLion" },
	{ Name = "Tartaruga Razzo",          Rarity = "Mythic",    Look = "RocketTurtle" },

	{ Name = "Mucca Galattica Spaziale", Rarity = "Secret",    Look = "GalaxyCow" },
	{ Name = "Re Tungolo Mazzone",       Rarity = "Secret",    Look = "LogKing" },
	{ Name = "Imperatore Lasagnone",     Rarity = "Secret",    Look = "LasagnaEmperor" },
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
	{ Name = "Grassy Base",   Egg = "Basic Egg",     MinSpeed = 0,    EggColor = Color3.fromRGB(255,245,220),
	  Ground = Color3.fromRGB(90,170,70),   Material = Enum.Material.Grass,
	  Odds = { Common = 70, Uncommon = 25, Rare = 5 },
	  Obstacles = { "Rock", "Log" }, Spacing = 45 },
	{ Name = "Pine Forest",   Egg = "Forest Egg",    MinSpeed = 50,   EggColor = Color3.fromRGB(120,190,90),
	  Ground = Color3.fromRGB(50,110,55),   Material = Enum.Material.LeafyGrass,
	  Odds = { Common = 40, Uncommon = 35, Rare = 20, Epic = 5 },
	  Obstacles = { "Rock", "Log", "SpinningBar" }, Spacing = 38 },
	{ Name = "Frozen Cliffs", Egg = "Ice Egg",       MinSpeed = 150,  EggColor = Color3.fromRGB(170,225,255),
	  Ground = Color3.fromRGB(225,240,255), Material = Enum.Material.Snow,
	  Odds = { Uncommon = 35, Rare = 35, Epic = 22, Legendary = 8 },
	  Obstacles = { "Rock", "Log", "SpinningBar", "IceSpikes", "SwingingAxe" }, Spacing = 32 },
	{ Name = "Volcano Ridge", Egg = "Lava Egg",      MinSpeed = 500,  EggColor = Color3.fromRGB(255,110,40),
	  Ground = Color3.fromRGB(60,45,40),    Material = Enum.Material.Basalt,
	  Odds = { Rare = 35, Epic = 35, Legendary = 22, Mythic = 8 },
	  Obstacles = { "Rock", "SpinningBar", "SwingingAxe", "LavaPit", "RollingBoulder" }, Spacing = 28 },
	{ Name = "Sky Peak",      Egg = "Celestial Egg", MinSpeed = 1500, EggColor = Color3.fromRGB(255,240,160),
	  Ground = Color3.fromRGB(235,235,255), Material = Enum.Material.Marble,
	  Odds = { Epic = 40, Legendary = 35, Mythic = 22, Secret = 3 },
	  Obstacles = { "SpinningBar", "SwingingAxe", "IceSpikes", "LavaPit", "RollingBoulder" }, Spacing = 24 },
}

---------------------------------------------------------------- MAP LAYOUT (used by the map builder and the server)
Config.Map = {
	FootZ = -80,          -- where the mountain starts (bottom of the track)
	SlopeLength = 200,    -- flat distance of each climb slope
	PlateauDepth = 80,    -- depth of each world's flat area
	WorldHeight = 60,     -- height gained per world
	PlateauMinX = -80, PlateauMaxX = 30,
	TrackX = 50,          -- centre line of the roll track
	TrackWidth = 36,
	FinishZ = -95,        -- crossing this (rolling toward +Z) hatches the egg
	RunoutEndZ = -10,
}

---------------------------------------------------------------- RUNNING
Config.Movement = {
	StartSpeed = 10,          -- Speed stat for new players
	BaseWalkSpeed = 16,       -- Humanoid.WalkSpeed at 0 Speed
	WalkSpeedPerSpeed = 0.03, -- WalkSpeed = Base + Speed * this
	MaxWalkSpeed = 90,
	SprintMultiplier = 1.6,
}

Config.Stamina = {
	Max = 100,
	DrainPerSecond = 20,
	RegenPerSecond = 15,
	MinToSprint = 10,         -- need this much to start sprinting again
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

Config.Damage = {
	MinImpactSpeed = 8,       -- below this, no damage
	MaxImpactSpeed = 120,     -- at or above this, max damage
	ObstacleMin = 5,
	ObstacleMax = 60,
	WallMultiplier = 0.35,    -- walls do 35% of obstacle damage
	MovingObstacleMinImpact = 30, -- spinning bars, axes, boulders always hit at least this hard
	LavaDamage = 25,          -- flat damage per lava touch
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
	BasePrice = 5000,
	PriceGrowth = 1.5,        -- price = BasePrice * PriceGrowth ^ (slots bought so far)
}

Config.SellValueSeconds = 60  -- selling gives 60 seconds of that brainrot's income

Config.TreadmillBeltSpeed = 14 -- how fast the belt pushes you back (studs/s)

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

return Config
