team.SetUp(TEAM_VILLAGER, "Villageois", Color(0, 150, 255))
team.SetUp(TEAM_VAMPIRE, "Vampire", Color(150, 0, 0))

local playerSpeeds = {}

local villagerModels = {
    "models/player/Group01/male_01.mdl",
    "models/player/Group01/male_02.mdl", 
    "models/player/Group01/male_03.mdl",
    "models/player/Group01/male_04.mdl",
    "models/player/Group01/female_01.mdl",
    "models/player/Group01/female_02.mdl",
    "models/player/Group01/female_03.mdl",
    "models/player/Group01/female_04.mdl"
}


-- lua_run for k,v in pairs(player.GetAll()) do if v:GetModel() then print(v:Nick() .. " : " .. v:GetModel()) end end
local vampireModel = "models/player/vampir/vampire.mdl"

function SetPlayerVampire(ply)
    if not IsValid(ply) then return end
    
    ply:SetTeam(TEAM_VAMPIRE)
    ply:SetHealth(150)
    ply:SetMaxHealth(150)
    ply:SetWalkSpeed(VAMPIRISM_CONFIG.VAMPIRE_WALK_SPEED)
    ply:SetRunSpeed(VAMPIRISM_CONFIG.VAMPIRE_RUN_SPEED)
    
    playerSpeeds[ply:SteamID()] = {
        walk = VAMPIRISM_CONFIG.VAMPIRE_WALK_SPEED,
        run = VAMPIRISM_CONFIG.VAMPIRE_RUN_SPEED
    }
    
    ply:SetModel(vampireModel)

    net.Start("VampirismTeamChange")
    net.WriteEntity(ply)
    net.WriteString("vampire")
    net.Broadcast()
    
    ply:ChatPrint("Vous êtes maintenant un Vampire! Utilisez vos pouvoirs pour chasser les villageois.")
end

function SetPlayerVillager(ply)
    if not IsValid(ply) then return end
    
    ply:SetTeam(TEAM_VILLAGER)
    ply:SetHealth(100)
    ply:SetMaxHealth(100)
    ply:SetWalkSpeed(VAMPIRISM_CONFIG.VILLAGER_WALK_SPEED)
    ply:SetRunSpeed(VAMPIRISM_CONFIG.VILLAGER_RUN_SPEED)
    
    playerSpeeds[ply:SteamID()] = {
        walk = VAMPIRISM_CONFIG.VILLAGER_WALK_SPEED,
        run = VAMPIRISM_CONFIG.VILLAGER_RUN_SPEED
    }
    
    net.Start("VampirismTeamChange")
    net.WriteEntity(ply)
    net.WriteString("villager")
    net.Broadcast()

    local randomModel = villagerModels[math.random(1, #villagerModels)]
    ply:SetModel(randomModel)
    
    ply:ChatPrint("Vous êtes maintenant un Villageois! Méfiez-vous des vampires qui rôdent dans l'ombre.")
end

-- Hook pour maintenir les vitesses
hook.Add("Think", "VampirismSpeedCheck", function()
    if CurTime() % 1 < 0.1 then
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) and playerSpeeds[ply:SteamID()] then
                local speeds = playerSpeeds[ply:SteamID()]
                
                if ply:GetWalkSpeed() ~= speeds.walk or ply:GetRunSpeed() ~= speeds.run then
                    ply:SetWalkSpeed(speeds.walk)
                    ply:SetRunSpeed(speeds.run)
                end
            end
        end
    end
end)

-- Hook pour préserver les vitesses après respawn
hook.Add("PlayerSpawn", "VampirismPreserveSpeed", function(ply)
    timer.Simple(0.1, function()
        if IsValid(ply) and playerSpeeds[ply:SteamID()] then
            local speeds = playerSpeeds[ply:SteamID()]
            ply:SetWalkSpeed(speeds.walk)
            ply:SetRunSpeed(speeds.run)
        end
    end)
end)

-- À la connexion, tous les joueurs sont villageois par défaut
hook.Add("PlayerInitialSpawn", "VampirismSetDefaultTeam", function(ply)
    timer.Simple(1, function()
        if IsValid(ply) then
            SetPlayerVillager(ply)
            SendPlayerList(ply)
        end
    end)
end)

hook.Add("PlayerSpawn", "VampirismRemoveInitialWeapons", function(ply)
    timer.Simple(0.1, function()
        if IsValid(ply) then
            ply:StripWeapons()
        end
    end)
end)

-- Fonction pour envoyer la liste des équipes
function SendTeamList(ply)
    local vampires = {}
    local villagers = {}
    
    for _, p in ipairs(player.GetAll()) do
        if p:Team() == TEAM_VAMPIRE then
            table.insert(vampires, p:Nick())
        elseif p:Team() == TEAM_VILLAGER then
            table.insert(villagers, p:Nick())
        end
    end
    
    net.Start("VampirismTeamList")
    net.WriteTable(vampires)
    net.WriteTable(villagers)
    net.Send(ply)
end

-- Fonction pour envoyer la liste des joueurs
function SendPlayerList(ply)
    local players = player.GetAll()
    local playerNames = {}
    
    for _, p in ipairs(players) do
        table.insert(playerNames, p:Nick())
    end
    
    net.Start("PlayerListOnConnect")
    net.WriteTable(playerNames)
    net.Send(ply)
end
