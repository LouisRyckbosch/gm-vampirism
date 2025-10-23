-- Test de la configuration Vampirism
-- Utilisez cette commande dans la console : lua_run include("autorun/vampirism/test_config.lua")

print("=== Test Configuration Vampirism ===")

if VAMPIRISM_BUILDINGS then
    print("✓ VAMPIRISM_BUILDINGS défini")
    print("Nombre de bâtiments: " .. table.Count(VAMPIRISM_BUILDINGS))
    
    for id, building in pairs(VAMPIRISM_BUILDINGS) do
        print("- " .. id .. ": " .. building.name .. " (Coût: " .. building.cost .. " or)")
    end
else
    print("✗ VAMPIRISM_BUILDINGS non défini!")
end

if VAMPIRISM_CONFIG then
    print("✓ VAMPIRISM_CONFIG défini")
else
    print("✗ VAMPIRISM_CONFIG non défini!")
end

if VAMPIRISM_NETWORK_STRINGS then
    print("✓ VAMPIRISM_NETWORK_STRINGS défini")
    print("Nombre de network strings: " .. #VAMPIRISM_NETWORK_STRINGS)
else
    print("✗ VAMPIRISM_NETWORK_STRINGS non défini!")
end

print("=== Fin du test ===")
