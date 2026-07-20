if SERVER then
    local gameState = {
        phase = "waiting",
        countdownTime = 0,
        preparationTime = 0,
        vampireSpawnPos = nil
    }

    VAMPIRISM_GAME_STATE = gameState

    hook.Add("PlayerSay", "VampirismStartCommand", function(ply, text)
        if string.lower(text) == "!start" and ply:IsSuperAdmin() then
            if gameState.phase == "waiting" then
                StartGameCountdown()
                return ""
            end
        end
    end)

    function StartGameCountdown()
        gameState.phase = "countdown"
        gameState.countdownTime = VAMPIRISM_CONFIG.GAME_START_COUNTDOWN

        net.Start("VampirismGameStart")
        net.WriteInt(gameState.countdownTime, 8)
        net.Broadcast()

        timer.Create("VampirismGameStartCountdown", 1, VAMPIRISM_CONFIG.GAME_START_COUNTDOWN, function()
            gameState.countdownTime = gameState.countdownTime - 1

            net.Start("VampirismCountdownUpdate")
            net.WriteInt(gameState.countdownTime, 8)
            net.Broadcast()

            if gameState.countdownTime <= 0 then
                StartPreparationPhase()
            end
        end)
    end

    function StartPreparationPhase()
        gameState.phase = "preparation"
        gameState.preparationTime = VAMPIRISM_CONFIG.VILLAGER_PREPARATION_TIME
        
        local vamp = getVampire()

        for _, ply in pairs(player.GetAll()) do
            if ply != vamp then 
                ply:SetTeam(TEAM_VILLAGER)
            end
        end
        
        net.Start("VampirismPreparationPhase")
        net.WriteInt(gameState.preparationTime, 8)
        net.Broadcast()
        
        timer.Create("VampirismPreparation", 1, gameState.preparationTime, function()
            gameState.preparationTime = gameState.preparationTime - 1
            
            net.Start("VampirismCountdownUpdate")
            net.WriteInt(gameState.preparationTime, 8)
            net.Broadcast()
            
            if gameState.preparationTime <= 0 then
                StartVampireSpawn()
            end
        end)
    end

    function getVampire()
        local players = player.GetAll()
        if #players == 0 then return nil end
        for _, ply in pairs(players) do
            if IsValid(ply) and ply:Team() == TEAM_VAMPIRE then
                return ply
            end
        end
        local vamp = players[math.random(1, #players)]
        SetPlayerVampire(vamp)
        return vamp
    end

    function getSpawnPosition()
        local spawnPoints = ents.FindByClass("info_player_start")
        if #spawnPoints == 0 then
            return Vector(0, 0, 0)
        end
        local spawnPoint = spawnPoints[math.random(1, #spawnPoints)]
        return spawnPoint:GetPos()
    end

    function StartVampireSpawn()
        gameState.phase = "playing"
        local spawnPos = getSpawnPosition()

        local coffin = ents.Create("prop_physics")
        coffin:SetModel(VAMPIRISM_CONFIG.VAMPIRE_COFFIN_MODEL)
        coffin:SetPos(spawnPos + Vector(0, 0, 10))
        coffin:Spawn()

        local vamp = getVampire()
        vamp:SetPos(spawnPos + Vector(0, 0, 50))

        for _, ply in pairs(player.GetAll()) do
            ply:ChatPrint("[VAMPIRISM] " .. vamp:Nick() .. " est devenu le vampire !")
        end


    end

    hook.Add("ShutDown", "VampirismCleanup", function()
        timer.Remove("VampirismGameStartCountdown")
        timer.Remove("VampirismPreparation")
    end)

end