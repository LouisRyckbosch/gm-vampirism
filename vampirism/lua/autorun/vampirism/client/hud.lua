-- Vampirism Mod - Interface utilisateur (Client)

local playerGold = 0

-- Mettre à jour l'or
function UpdatePlayerGold(gold)
    playerGold = gold
end

-- Obtenir l'or actuel
function GetClientGold()
    return playerGold
end

-- Afficher l'or du joueur sur le HUD
hook.Add("HUDPaint", "VampirismGoldHUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or ply:Team() ~= TEAM_VILLAGER then return end
    
    surface.SetFont("DermaDefault")
    local text = "Or: " .. playerGold
    local textW, textH = surface.GetTextSize(text)
    
    draw.RoundedBox(8, ScrW() - textW - 30, 10, textW + 20, textH + 10, Color(0, 0, 0, 180))
    draw.SimpleText(text, "DermaDefault", ScrW() - 20, 15, Color(255, 215, 0), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end)

-- Afficher le statut de l'équipe
hook.Add("HUDPaint", "VampirismTeamHUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    local teamColor
    local teamName
    
    if ply:Team() == TEAM_VILLAGER then
        teamColor = Color(0, 150, 255)
        teamName = "Villageois"
    elseif ply:Team() == TEAM_VAMPIRE then
        teamColor = Color(150, 0, 0)
        teamName = "Vampire"
    else
        return
    end
    
    draw.RoundedBox(8, 10, 10, 200, 30, Color(0, 0, 0, 180))
    draw.SimpleText("Vous êtes un: " .. teamName, "DermaDefault", 20, 25, teamColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)

-- Exposer les fonctions globalement
_G.UpdatePlayerGold = UpdatePlayerGold
_G.GetClientGold = GetClientGold
