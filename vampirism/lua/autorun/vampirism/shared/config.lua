TEAM_VILLAGER = 1
TEAM_VAMPIRE = 2

VAMPIRISM_CONFIG = {
    VAMPIRE_WALK_SPEED = 260,
    VAMPIRE_RUN_SPEED = 400,
    VILLAGER_WALK_SPEED = 300,
    VILLAGER_RUN_SPEED = 450,
    
    GOLD_SPAWN_INTERVAL = 60,
    GOLD_MAX_ENTITIES = 20,
    INITIAL_GOLD_COUNT = 10,
    
    BUILDING_PLACEMENT_RANGE = 2000,
    BUILDING_PLACEMENT_SIZE = Vector(20, 20, 40),

    GAME_START_COUNTDOWN = 10,
    VILLAGER_PREPARATION_TIME = 30,
    VAMPIRE_COFFIN_MODEL = "models/props_halloween/coffin_01.mdl"
}

VAMPIRISM_BUILDINGS = {
    ["turret"] = {
        name = "Tourelle Anti-Vampire",
        model = "models/combine_turrets/floor_turret.mdl",
        cost = 50,
        health = 100,
        description = "Tourelle automatique qui tire sur les vampires à proximité",
        attackRange = 500,
        damage = 5,
        attackDelay = 1,
        modelOffset = Vector(0, 0, 0)
    },
    ["mine"] = {
        name = "Mine d'Or",
        model = "models/props_lab/citizenradio.mdl",
        cost = 30,
        health = 75,
        description = "Mine automatique qui génère de l'or",
        generationAmount = 5,
        generationDelay = 60,
        initialDelay = 30,
        modelOffset = Vector(0, 0, 0),
        angleOffset = Angle(0, 180, 0)
    },
    ["antipersonnel_mine"] = {
        name = "Mine Antipersonnel",
        model = "models/weapons/w_slam.mdl",
        cost = 25,
        health = 50,
        description = "Mine explosive qui explose quand un vampire s'approche",
        damage = 30,
        explosionRange = 150,
        modelOffset = Vector(0, 0, 2)
    },
    ["generator"] = {
        name = "Crypto Miner",
        model = "models/props_lab/reciever01a.mdl",
        cost = 75,
        health = 50,
        description = "It's time to get rich.",
        generationAmount = 10,
        generationDelay = 40,
        initialDelay = 20,
        modelOffset = Vector(0, 0, 2)
    },
    ["barricade"] = {
        name = "Barricade Anti-Vampire",
        model = "models/props_building_details/Storefront_Template001a_Bars.mdl",
        cost = 40,
        health = 200,
        description = "Barricade solide qui bloque le passage des vampires",
        modelOffset = Vector(0, 0, 27) 
    },
    ["cannon"] = {
        name = "Canon à Projectiles",
        model = "models/combine_turrets/floor_turret.mdl",
        cost = 65,
        health = 120,
        description = "Lance des projectiles lents mais puissants que les vampires peuvent esquiver",
        attackRange = 800,
        damage = 15,
        attackDelay = 3,
        projectileSpeed = 300,
        modelOffset = Vector(0, 0, 0)
    }
}

VAMPIRISM_WEAPONS = {
    ["stun_stick"] = {
        name = "Stun Stick",
        class = "weapon_stunstick", 
        cost = 1000,
        description = "Stick that stuns vampires. He will not like it.",
        icon = "icon16/lightbulb.png" 
    },
    ["crossbow"] = {
        name = "Crossbow",
        class = "weapon_crossbow", 
        cost = 2000,
        description = "Silent and deadly. Perfect for vampire hunting.",
        icon = "icon16/lightbulb.png" 
    },
    ["boombox"] = {
        name = "Boombox",
        class = "weapon_vamp_boombox", 
        cost = 15000,
        description = "Buff your friends with the power of music.",
        icon = "icon16/lightbulb.png" 
    }
}

VAMPIRISM_NETWORK_STRINGS = {
    "VampirismUpdateGold",
    "VampirismOpenBuildMenu",
    "VampirismToggleBuildMenu",
    "VampirismRequestBuild",
    "VampirismPlaceBuildingStart",
    "VampirismPlaceBuildingFinish",
    "VampirismTeamChange",
    "VampirismTeamList",
    "PlayerListOnConnect",
    "VampirismBuyWeapon",
    "VampirismWeaponPurchased",
    "VampirismGameStart",
    "VampirismCountdownUpdate",
    "VampirismPreparationPhase",
    "VampirismVampireSpawn"
}
