-- Vampirism Mod - Système de ressources (Serveur)

-- Stockage des objets de ressources sur la carte
local resourceEntities = {}

-- Variable pour stocker la limite dynamique
local dynamicMaxGold = 20
local dynamicInitialGold = 10

-- Fonction pour créer une entité de ressource
local function SpawnResourceEntity()
    local mins, maxs = game.GetWorld():GetModelBounds()
    local randomPos
    local validSpawn = false
    
    -- Tenter de trouver une position valide (max 50 essais)
    for i=1, 50 do
        local testX = math.random(mins.x, maxs.x)
        local testY = math.random(mins.y, maxs.y)
        local startPos = Vector(testX, testY, maxs.z)
        
        local tr = util.TraceLine({
            start = startPos,
            endpos = startPos - Vector(0, 0, (maxs.z - mins.z) + 1000),
            mask = MASK_SOLID_BRUSHONLY
        })
        
        -- Si on touche le sol et pas le ciel
        if tr.Hit and not tr.HitSky and not tr.StartSolid then
            randomPos = tr.HitPos + Vector(0, 0, 5)
            validSpawn = true
            break
        end
    end
    
    if not validSpawn then return nil end
    
    -- Créer l'entité
    local resource = ents.Create("prop_physics")
    if not IsValid(resource) then return nil end
    
    resource:SetModel("models/props_phx/wheels/magnetic_small.mdl")
    resource:SetPos(randomPos)
    resource:SetAngles(Angle(90, math.random(0, 360), 0)) -- Tilted to stand up or lay flat, 90 pitch lays it flat
    resource:Spawn()
    
    -- Rendre la pièce brillante et dorée
    resource:SetMaterial("models/shiny")
    resource:SetColor(Color(255, 215, 0, 255))
    resource:GetPhysicsObject():EnableMotion(false)
    
    resource.RenderOverride = function(self)
        self:DrawModel()
    end
    
    resource.IsResource = true
    resource.GoldAmount = math.random(5, 15)
    resource.BaseZ = randomPos.z

    
    table.insert(resourceEntities, resource)
    
    return resource
end

-- Spawner l'or périodiquement
timer.Create("VampirismGoldSpawner", VAMPIRISM_CONFIG.GOLD_SPAWN_INTERVAL, 0, function()
    for i = #resourceEntities, 1, -1 do
        if not IsValid(resourceEntities[i]) then
            table.remove(resourceEntities, i)
        end
    end
    
    if #resourceEntities >= dynamicMaxGold then return end
    
    local newResource = SpawnResourceEntity()
    
    if IsValid(newResource) then
        for _, ply in ipairs(player.GetAll()) do
            if ply:Team() == TEAM_VILLAGER then
                ply:ChatPrint("Une nouvelle pièce d'or est apparue sur la carte!")
            end
        end
    end
end)

-- Calculer la taille de la map et spawner l'or au démarrage
hook.Add("InitPostEntity", "VampirismInitialGold", function()
    local mins, maxs = game.GetWorld():GetModelBounds()
    local width = math.abs(maxs.x - mins.x)
    local length = math.abs(maxs.y - mins.y)
    local area = width * length
    
    -- Une map moyenne a une aire d'environ 30,000,000 unités carrées
    local mapMultiplier = math.Clamp(area / 30000000, 0.5, 5)
    
    dynamicMaxGold = math.floor((VAMPIRISM_CONFIG.GOLD_MAX_ENTITIES or 20) * mapMultiplier)
    dynamicInitialGold = math.floor((VAMPIRISM_CONFIG.INITIAL_GOLD_COUNT or 10) * mapMultiplier)
    
    print("[Vampirism] Map Area: " .. area .. " | Multiplier: " .. mapMultiplier)
    print("[Vampirism] Dynamic Max Gold set to: " .. dynamicMaxGold)
    
    for i = 1, dynamicInitialGold do
        SpawnResourceEntity()
    end
end)

-- Détecter quand un joueur touche de l'or
hook.Add("PlayerUse", "VampirismCollectGold", function(ply, ent)
    if not IsValid(ent) or not ent.IsResource or not ply:Alive() or ply:Team() ~= TEAM_VILLAGER then return end
    if ent.IsBeingCollected then return end
    ent.IsBeingCollected = true
    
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

-- Animation des pièces d'or (Rotation et lévitation)
hook.Add("Think", "VampirismGoldAnimation", function()
    local curTime = CurTime()
    for _, coin in ipairs(resourceEntities) do
        if IsValid(coin) and coin.BaseZ then
            -- Utilise l'EntIndex pour désynchroniser les animations entre les pièces
            local offset = coin:EntIndex() * 45
            
            -- Rotation: 150 degrés par seconde
            local yaw = (curTime * 150 + offset) % 360
            
            -- Lévitation: Mouvement sinusoïdal de haut en bas
            local hoverZ = math.sin(curTime * 2 + offset) * 10
            
            local pos = coin:GetPos()
            coin:SetPos(Vector(pos.x, pos.y, coin.BaseZ + hoverZ + 15)) 
            coin:SetAngles(Angle(90, yaw, 0))
        end
    end
end)
