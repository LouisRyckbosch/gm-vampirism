-- Vampirism Mod - Système d'or (Serveur)

-- Stockage de l'or des joueurs (clé = SteamID)
local playerGold = {}

-- Fonction pour obtenir l'or d'un joueur
function GetPlayerGold(ply)
    if not IsValid(ply) then return 0 end
    return playerGold[ply:SteamID()] or 0
end

-- Fonction pour définir l'or d'un joueur
function SetPlayerGold(ply, amount)
    if not IsValid(ply) then return end
    playerGold[ply:SteamID()] = math.max(0, amount)
    
    net.Start("VampirismUpdateGold")
    net.WriteInt(playerGold[ply:SteamID()], 32)
    net.Send(ply)
end

-- Fonction pour ajouter de l'or à un joueur
function AddPlayerGold(ply, amount)
    if not IsValid(ply) then return end
    SetPlayerGold(ply, GetPlayerGold(ply) + amount)
end

-- Fonction pour retirer de l'or à un joueur
function RemovePlayerGold(ply, amount)
    if not IsValid(ply) then return false end
    local currentGold = GetPlayerGold(ply)
    if currentGold >= amount then
        SetPlayerGold(ply, currentGold - amount)
        return true
    end
    return false
end

-- Initialiser l'or d'un joueur
hook.Add("PlayerInitialSpawn", "VampirismInitGold", function(ply)
    playerGold[ply:SteamID()] = VAMPIRISM_CONFIG.INITIAL_GOLD_COUNT
    
    timer.Simple(2, function()
        if IsValid(ply) then
            net.Start("VampirismUpdateGold")
            net.WriteInt(VAMPIRISM_CONFIG.INITIAL_GOLD_COUNT, 32)
            net.Send(ply)
        end
    end)
end)

-- Exposer les fonctions globalement pour les autres modules
_G.GetPlayerGold = GetPlayerGold
_G.SetPlayerGold = SetPlayerGold
_G.AddPlayerGold = AddPlayerGold
_G.RemovePlayerGold = RemovePlayerGold
