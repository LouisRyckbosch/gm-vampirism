-- Vampirism Mod - Commandes administrateur (Serveur)

-- Commande pour donner de l'or
concommand.Add("vampirism_give_gold", function(ply, cmd, args)
    if (IsValid(ply) and (ply:IsAdmin() or ply:IsSuperAdmin())) or not IsValid(ply) then
        local target
        local amount = tonumber(args[2]) or 100
        
        if args[1] then
            local targetId = tonumber(args[1])
            if targetId then
                target = player.GetByID(targetId)
            else
                local targetName = string.lower(args[1])
                for _, p in ipairs(player.GetAll()) do
                    if string.find(string.lower(p:Nick()), targetName, 1, true) then
                        target = p
                        break
                    end
                end
            end
        else
            target = ply
        end
        
        if IsValid(target) then
            AddPlayerGold(target, amount)
            
            if IsValid(ply) then
                ply:ChatPrint("Vous avez donné " .. amount .. " or à " .. target:Nick())
            end
            target:ChatPrint("Vous avez reçu " .. amount .. " or!")
            
            print("[Vampirism] " .. (IsValid(ply) and ply:Nick() or "Console") .. " a donné " .. amount .. " or à " .. target:Nick())
        else
            if IsValid(ply) then
                ply:ChatPrint("Joueur introuvable!")
            else
                print("[Vampirism] Joueur introuvable!")
            end
        end
    else
        ply:ChatPrint("Vous devez être administrateur pour utiliser cette commande.")
    end
end)

-- Commande pour vérifier l'or
concommand.Add("vampirism_check_gold", function(ply, cmd, args)
    if (IsValid(ply) and (ply:IsAdmin() or ply:IsSuperAdmin())) or not IsValid(ply) then
        local target
        
        if args[1] then
            local targetId = tonumber(args[1])
            if targetId then
                target = player.GetByID(targetId)
            else
                local targetName = string.lower(args[1])
                for _, p in ipairs(player.GetAll()) do
                    if string.find(string.lower(p:Nick()), targetName, 1, true) then
                        target = p
                        break
                    end
                end
            end
        else
            target = ply
        end
        
        if IsValid(target) then
            local gold = GetPlayerGold(target)
            
            if IsValid(ply) then
                ply:ChatPrint(target:Nick() .. " possède " .. gold .. " or.")
            else
                print("[Vampirism] " .. target:Nick() .. " possède " .. gold .. " or.")
            end
        else
            if IsValid(ply) then
                ply:ChatPrint("Joueur introuvable!")
            else
                print("[Vampirism] Joueur introuvable!")
            end
        end
    else
        ply:ChatPrint("Vous devez être administrateur pour utiliser cette commande.")
    end
end)

-- Commande pour devenir vampire
concommand.Add("vampirism_become_vampire", function(ply, cmd, args)
    if ply:IsAdmin() or ply:IsSuperAdmin() or not IsValid(ply) then
        local target
        
        if args[1] then
            target = player.GetByID(tonumber(args[1])) or ply
        else
            target = ply
        end
        
        SetPlayerVampire(target)
    else
        ply:ChatPrint("Vous devez être administrateur pour utiliser cette commande.")
    end
end)

-- Commande pour devenir villageois
concommand.Add("vampirism_become_villager", function(ply, cmd, args)
    if ply:IsAdmin() or ply:IsSuperAdmin() or not IsValid(ply) then
        local target
        
        if args[1] then
            target = player.GetByID(tonumber(args[1])) or ply
        else
            target = ply
        end
        
        SetPlayerVillager(target)
    else
        ply:ChatPrint("Vous devez être administrateur pour utiliser cette commande.")
    end
end)

hook.Add("PlayerSay", "VampirismChatCommands", function(ply, text, team)
    local lowerText = string.lower(text)
    
    -- Commandes d'équipe
    if lowerText == "!vampire" then
        if ply:IsAdmin() or ply:IsSuperAdmin() then
            SetPlayerVampire(ply)
        else
            ply:ChatPrint("Vous devez être administrateur pour utiliser cette commande.")
        end
        return ""
    elseif lowerText == "!villager" or lowerText == "!villageois" then
        if ply:IsAdmin() or ply:IsSuperAdmin() then
            SetPlayerVillager(ply)
        else
            ply:ChatPrint("Vous devez être administrateur pour utiliser cette commande.")
        end
        return ""
    elseif lowerText == "!teams" or lowerText == "!equipes" then
        SendTeamList(ply)
        return ""
    elseif lowerText == "!listmodels" then
        if not (ply:IsAdmin() or ply:IsSuperAdmin()) then
            ply:ChatPrint("Vous devez être administrateur pour utiliser cette commande.")
            return ""
        end

        local models = {}
        for _, ent in ipairs(ents.GetAll()) do
            local model = ent:GetModel()
            if model and model ~= "" then
                models[model] = true
            end
        end

        ply:ChatPrint("--- Modèles sur la carte ---")
        for model, _ in pairs(models) do
            ply:ChatPrint(model)
        end
        
        return ""
    end
    
    if string.find(lowerText, "!givegold", 1, true) == 1 or string.find(lowerText, "!donneror", 1, true) == 1 then
        if not (ply:IsAdmin() or ply:IsSuperAdmin()) then
            ply:ChatPrint("Vous devez être administrateur pour utiliser cette commande.")
            return ""
        end
        
        local args = string.Explode(" ", text)
        
        if #args < 3 then
            ply:ChatPrint("Usage: !givegold <joueur> <montant>")
            return ""
        end
        
        local targetName = args[2]
        local amount = tonumber(args[3]) or 100000
        local target = nil
        
        for _, p in ipairs(player.GetAll()) do
            if string.find(string.lower(p:Nick()), string.lower(targetName), 1, true) then
                target = p
                break
            end
        end
        
        if IsValid(target) then
            AddPlayerGold(target, amount)
            ply:ChatPrint("Vous avez donné " .. amount .. " or à " .. target:Nick())
            target:ChatPrint("Vous avez reçu " .. amount .. " or de " .. ply:Nick())
        else
            ply:ChatPrint("Joueur introuvable: " .. targetName)
        end
        
        return ""
    end
end)
