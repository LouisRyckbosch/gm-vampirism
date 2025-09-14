-- Vampirism Mod - Réseautage (Serveur)

-- Configurer les strings réseau
for _, str in ipairs(VAMPIRISM_NETWORK_STRINGS) do
    util.AddNetworkString(str)
end

-- S'assurer que tous les strings critiques sont ajoutés (au cas où)
util.AddNetworkString("VampirismUpdateGold")
util.AddNetworkString("VampirismOpenBuildMenu")
util.AddNetworkString("VampirismToggleBuildMenu")
util.AddNetworkString("VampirismRequestBuild")
util.AddNetworkString("VampirismPlaceBuildingStart")
util.AddNetworkString("VampirismPlaceBuildingFinish")
util.AddNetworkString("VampirismTeamChange")
util.AddNetworkString("VampirismTeamList")
util.AddNetworkString("PlayerListOnConnect")
