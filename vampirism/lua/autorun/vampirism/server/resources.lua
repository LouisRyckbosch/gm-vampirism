-- Vampirism Mod - Système de ressources (Serveur)

-- Stockage des objets de ressources sur la carte
local resourceEntities = {}

-- Fonction pour créer une entité de ressource
local function SpawnResourceEntity()
    local spawnPoints = ents.FindByClass("info_player_start")
    local randomPos
    
    if #spawnPoints > 0 then
        local randomSpawn = spawnPoints[math.random(1, #spawnPoints)]
        randomPos = randomSpawn:GetPos() + Vector(math.random(-1500, 1500), math.random(-1500, 1500), 0)
    else
        randomPos = Vector(math.random(-5000, 5000), math.random(-5000, 5000), 0)
    end
    
    -- Ajuster la hauteur
    local tr = util.TraceLine({
        start = randomPos + Vector(0, 0, 1000),
        endpos = randomPos - Vector(0, 0, 1000),
        mask = MASK_SOLID
    })
    
    if tr.Hit then
        randomPos = tr.HitPos + Vector(0, 0, 10)
    end
    
    -- Créer l'entité
    local resource = ents.Create("prop_physics")
    if not IsValid(resource) then return nil end
    
    resource:SetModel("models/props_lab/box01a.mdl")
    resource:SetPos(randomPos)
    resource:SetAngles(Angle(0, math.random(0, 360), 0))
    resource:Spawn()
    resource:SetRenderMode(RENDERMODE_TRANSALPHA)
    resource:SetColor(Color(0, 200, 255, 200))
    resource:GetPhysicsObject():EnableMotion(false)
    
    resource.RenderOverride = function(self)
        self:DrawModel()
    end
    
    resource.IsResource = true
    resource.GoldAmount = math.random(5, 15)
    
    table.insert(resourceEntities, resource)
    
    return resource
end

-- Spawner l'or périodiquement
timer.Create("VampirismGoldSpawner", VAMPIRISM_CONFIG.GOLD_SPAWN_INTERVAL, 0, function()
    -- Nettoyer les entités invalides
    for i = #resourceEntities, 1, -1 do
        if not IsValid(resourceEntities[i]) then
            table.remove(resourceEntities, i)
        end
    end
    
    -- Limiter le nombre d'entités d'or sur la carte
    if #resourceEntities >= VAMPIRISM_CONFIG.GOLD_MAX_ENTITIES then return end
    
    -- Spawner un nouvel or
    local newResource = SpawnResourceEntity()
    
    -- Annoncer aux joueurs
    if IsValid(newResource) then
        for _, ply in ipairs(player.GetAll()) do
            if ply:Team() == TEAM_VILLAGER then
                ply:ChatPrint("De l'or est apparu sur la carte!")
            end
        end
    end
end)

-- Spawner de l'or au démarrage
hook.Add("InitPostEntity", "VampirismInitialGold", function()
    for i = 1, VAMPIRISM_CONFIG.INITIAL_GOLD_COUNT do
        SpawnResourceEntity()
    end
end)

-- Détecter quand un joueur touche de l'or
hook.Add("PlayerUse", "VampirismCollectGold", function(ply, ent)
    if not IsValid(ent) or not ent.IsResource or not ply:Alive() or ply:Team() ~= TEAM_VILLAGER then return end
    
    local goldAmount = ent.GoldAmount or 10
    AddPlayerGold(ply, goldAmount)
    
    ply:ChatPrint("Vous avez collecté " .. goldAmount .. " or!")
    
    -- Effet sonore et visuel
    ent:EmitSound("items/battery_pickup.wav")
    local effectData = EffectData()
    effectData:SetOrigin(ent:GetPos())
    effectData:SetScale(1)
    util.Effect("cball_explode", effectData)
    
    -- Supprimer la ressource
    for i, resource in ipairs(resourceEntities) do
        if resource == ent then
            table.remove(resourceEntities, i)
            break
        end
    end
    
    ent:Remove()
end)
