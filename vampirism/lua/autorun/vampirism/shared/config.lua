-- Vampirism Mod - Configuration partagée
-- Constantes et configuration utilisées par le serveur et le client

-- Définition des équipes
TEAM_VILLAGER = 1
TEAM_VAMPIRE = 2

-- Vitesses pour chaque équipe
VAMPIRISM_CONFIG = {
    VAMPIRE_WALK_SPEED = 260,
    VAMPIRE_RUN_SPEED = 400,
    VILLAGER_WALK_SPEED = 300,
    VILLAGER_RUN_SPEED = 450,
    
    -- Configuration de l'or
    GOLD_SPAWN_INTERVAL = 60,
    GOLD_MAX_ENTITIES = 20,
    INITIAL_GOLD_COUNT = 10,
    
    -- Configuration des bâtiments
    BUILDING_PLACEMENT_RANGE = 2000,
    BUILDING_PLACEMENT_SIZE = Vector(20, 20, 40),
}

-- Configuration des bâtiments constructibles (partagée entre client et serveur)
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
        modelOffset = Vector(0, 0, 0)
    },
    ["antipersonnel_mine"] = {
        name = "Mine Antipersonnel",
        model = "models/weapons/w_slam.mdl",
        cost = 25,
        health = 50,
        description = "Mine explosive qui explose quand un vampire s'approche",
        damage = 30,
        explosionRange = 150,
        modelOffset = Vector(0, 0, 0)
    },
    ["generator"] = {
        name = "Générateur d'Or",
        model = "models/props_lab/reciever01a.mdl",
        cost = 75,
        health = 50,
        description = "Générateur qui produit plus d'or mais est plus fragile",
        generationAmount = 10,
        generationDelay = 40,
        initialDelay = 20,
        modelOffset = Vector(0, 0, 0)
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
        description = "Un bâton électrique qui ralentit les ennemis.",
        icon = "icon16/lightbulb.png" 
    },
    ["crossbow"] = {
        name = "Crossbow",
        class = "weapon_crossbow", 
        cost = 2000,
        description = "Une arbalette au tir puissant.",
        icon = "icon16/lightbulb.png" 
    },
    
}

-- Strings réseau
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
    "VampirismWeaponPurchased"
}
