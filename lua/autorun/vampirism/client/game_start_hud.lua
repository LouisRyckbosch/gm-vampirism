if CLIENT then
    local gameStartHUD = {
        phase = "waiting",
        countdownTime = 0,
        showCountdown = false,
        countdownText = "",
        phaseText = ""
    }
    
    -- Réception des messages du serveur
    net.Receive("VampirismGameStart", function()
        local time = net.ReadInt(8)
        gameStartHUD.phase = "countdown"
        gameStartHUD.countdownTime = time
        gameStartHUD.showCountdown = true
        gameStartHUD.phaseText = "Démarrage de la partie"
    end)
    
    net.Receive("VampirismCountdownUpdate", function()
        local time = net.ReadInt(8)
        gameStartHUD.countdownTime = time
        
        if gameStartHUD.phase == "countdown" then
            gameStartHUD.countdownText = "Démarrage dans: " .. time .. "s"
        elseif gameStartHUD.phase == "preparation" then
            gameStartHUD.countdownText = "Vampires arrivent dans: " .. time .. "s"
        end
    end)
    
    net.Receive("VampirismPreparationPhase", function()
        local time = net.ReadInt(8)
        gameStartHUD.phase = "preparation"
        gameStartHUD.countdownTime = time
        gameStartHUD.phaseText = "Phase de préparation - Fuyez !"
        
        -- Son d'alerte
        surface.PlaySound("ambient/alarms/warningbell1.wav")
    end)
    
    net.Receive("VampirismVampireSpawn", function()
        local spawnPos = net.ReadVector()
        local vampire = net.ReadEntity()
        
        gameStartHUD.showCountdown = false
        gameStartHUD.phase = "playing"
        
        -- Effet visuel et sonore
        surface.PlaySound("ambient/atmosphere/cave_hit1.wav")
        
        if IsValid(vampire) then
            chat.AddText(Color(255, 0, 0), "[VAMPIRISM] ", 
                        Color(255, 255, 255), vampire:Nick() .. " est maintenant un vampire !")
        end
    end)
    
    -- Affichage HUD
    hook.Add("HUDPaint", "VampirismGameStartHUD", function()
        if not gameStartHUD.showCountdown then return end
        
        local scrW, scrH = ScrW(), ScrH()
        local centerX, centerY = scrW / 2, scrH / 2
        
        -- Fond semi-transparent
        surface.SetDrawColor(0, 0, 0, 150)
        surface.DrawRect(centerX - 200, centerY - 80, 400, 160)
        
        -- Bordure
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawOutlinedRect(centerX - 200, centerY - 80, 400, 160)
        
        -- Texte de phase
        draw.SimpleText(gameStartHUD.phaseText, "DermaLarge", 
                       centerX, centerY - 40, Color(255, 255, 255), 
                       TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Compteur
        local countColor = gameStartHUD.phase == "preparation" and Color(255, 0, 0) or Color(255, 255, 0)
        draw.SimpleText(gameStartHUD.countdownText, "DermaDefault", 
                       centerX, centerY + 10, countColor, 
                       TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Compteur en gros si moins de 5 secondes
        if gameStartHUD.countdownTime <= 5 and gameStartHUD.countdownTime > 0 then
            draw.SimpleText(tostring(gameStartHUD.countdownTime), "DermaLarge", 
                           centerX, centerY + 40, Color(255, 0, 0), 
                           TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end)
end