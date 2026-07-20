include("vampirism/shared/config.lua")

if SERVER then
    resource.AddWorkshop("2546450158")
    resource.AddWorkshop("631073891")
    resource.AddWorkshop("2895831461")
    resource.AddWorkshop("2890316061")


    print("Vampirism Mod a été chargé !")

    local searchPath = "sound/music/*.wav"
    local files, directories = file.Find(searchPath, "GAME")

    if #files > 0 then
        MsgC(Color(100, 255, 100), "[Vampirism] Scan de '"..searchPath.."'...\n")
        for _, fileName in ipairs(files) do
            local fullPath = "sound/music/" .. fileName
            resource.AddFile(fullPath)
            MsgC(Color(100, 255, 100), "  -> Fichier son ajouté : " .. fullPath .. "\n")
        end
    else
        MsgC(Color(255, 0, 0), "[Vampirism] ERREUR: Aucun fichier .wav trouvé dans le dossier 'sound/music/' de l'addon.\n")
        MsgC(Color(255, 200, 0), "  -> Vérifiez que vos fichiers sont bien dans : addons/vampirism/sound/music/\n")
    end

    include("vampirism/server/networking.lua")
    include("vampirism/server/gold.lua")
    include("vampirism/server/teams.lua")
    include("vampirism/server/resources.lua")
    include("vampirism/server/buildings.lua")
    include("vampirism/server/commands.lua")
    include("vampirism/server/game_start.lua") 
    
    AddCSLuaFile("vampirism/shared/config.lua")
    AddCSLuaFile("vampirism/client/hud.lua")
    AddCSLuaFile("vampirism/client/building_placement.lua")
    AddCSLuaFile("vampirism/client/menus.lua")
    AddCSLuaFile("vampirism/client/networking.lua")
    AddCSLuaFile("vampirism/client/game_start_hud.lua")
end

if CLIENT then
    include("vampirism/client/hud.lua")
    include("vampirism/client/building_placement.lua")
    include("vampirism/client/menus.lua")
    include("vampirism/client/networking.lua")
    include("vampirism/client/game_start_hud.lua")
    
    chat.AddText(Color(150, 0, 0), "Vampirism Mod", Color(255, 255, 255), " version modulaire est prêt !")
end
