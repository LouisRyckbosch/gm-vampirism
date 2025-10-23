include("vampirism/shared/config.lua")

if SERVER then
    resource.AddWorkshop("2546450158")
    resource.AddWorkshop("631073891")

    print("Vampirism Mod a été chargé !")
    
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
end

if CLIENT then
    include("vampirism/client/hud.lua")
    include("vampirism/client/building_placement.lua")
    include("vampirism/client/menus.lua")
    include("vampirism/client/networking.lua")
    include("vampirism/client/game_start_hud.lua")
    
    chat.AddText(Color(150, 0, 0), "Vampirism Mod", Color(255, 255, 255), " version modulaire est prêt !")
end
