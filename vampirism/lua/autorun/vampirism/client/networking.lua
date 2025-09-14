-- Vampirism Mod - Réseautage (Client)

-- Réception de la liste des joueurs
net.Receive("PlayerListOnConnect", function()
    local playerNames = net.ReadTable()
    
    chat.AddText(Color(0, 150, 255), "Joueurs connectés au serveur:")
    
    for _, name in ipairs(playerNames) do
        chat.AddText(Color(255, 255, 255), "- " .. name)
    end
end)

-- Réception des mises à jour d'or
net.Receive("VampirismUpdateGold", function()
    local gold = net.ReadInt(32)
    UpdatePlayerGold(gold)
end)

-- Ouvrir le menu de construction
net.Receive("VampirismOpenBuildMenu", function()
    local gold = net.ReadInt(32)
    UpdatePlayerGold(gold)
    OpenBuildMenu()
end)

-- Basculer le menu de construction (ouvrir/fermer)
net.Receive("VampirismToggleBuildMenu", function()
    local gold = net.ReadInt(32)
    UpdatePlayerGold(gold)
    
    -- Vérifier si le menu est déjà ouvert
    if _G.VampirismBuildFrame and IsValid(_G.VampirismBuildFrame) then
        -- Menu ouvert, le fermer
        CloseBuildMenu()
        print("Menu fermé via F2") -- Debug
    else
        -- Menu fermé, l'ouvrir
        OpenBuildMenu()
        print("Menu ouvert via F2") -- Debug
    end
end)

-- Commencer le placement d'un bâtiment
net.Receive("VampirismPlaceBuildingStart", function()
    local buildingType = net.ReadString()
    StartBuildingPlacement(buildingType)
end)

-- Réception des changements d'équipe
net.Receive("VampirismTeamChange", function()
    local ply = net.ReadEntity()
    local team = net.ReadString()
    
    if not IsValid(ply) then return end
    
    if team == "vampire" then
        chat.AddText(Color(150, 0, 0), ply:Nick(), Color(255, 255, 255), " est devenu un Vampire!")
    elseif team == "villager" then
        chat.AddText(Color(0, 150, 255), ply:Nick(), Color(255, 255, 255), " est devenu un Villageois!")
    end
end)

-- Réception de la liste des équipes
net.Receive("VampirismTeamList", function()
    local vampires = net.ReadTable()
    local villagers = net.ReadTable()
    
    chat.AddText(Color(255, 255, 255), "--- Équipes Vampirism ---")
    
    chat.AddText(Color(150, 0, 0), "Vampires (" .. #vampires .. "):")
    if #vampires > 0 then
        for _, name in ipairs(vampires) do
            chat.AddText(Color(255, 100, 100), "- " .. name)
        end
    else
        chat.AddText(Color(255, 255, 255), "Aucun vampire pour le moment.")
    end
    
    chat.AddText(Color(0, 150, 255), "Villageois (" .. #villagers .. "):")
    if #villagers > 0 then
        for _, name in ipairs(villagers) do
            chat.AddText(Color(100, 200, 255), "- " .. name)
        end
    else
        chat.AddText(Color(255, 255, 255), "Aucun villageois pour le moment.")
    end
    
    chat.AddText(Color(255, 255, 255), "-----------------------")
end)

net.Receive("VampirismWeaponPurchased", function()
    local weaponType = net.ReadString()
    local weaponInfo = VAMPIRISM_WEAPONS[weaponType]
    if weaponInfo then
        chat.AddText(Color(100, 255, 100), "Arme achetée: ", Color(255, 255, 255), weaponInfo.name .. "!")
        surface.PlaySound("ui/buttonclickrelease.wav")
    end
end)
