_G.VampirismBuildFrame = nil
local BuildFrame = nil

function CloseBuildMenu()
    if IsValid(BuildFrame) then
        BuildFrame:Remove()
        BuildFrame = nil
        _G.VampirismBuildFrame = nil
    end
end

function ToggleBuildMenu()
    if IsValid(BuildFrame) then
        CloseBuildMenu()
    else
        OpenBuildMenu()
    end
end


function CreateBuildMenu()

    local weaponsSheet = vgui.Create("DPropertySheet", BuildFrame)
    weaponsSheet:SetPos(10, goldLabel:GetY() + 25)
    weaponsSheet:SetSize(menuWidth - 20, menuHeight - 100)
    
    local buildingPanel = vgui.Create("DScrollPanel")
    buildingPanel:SetSize(menuWidth - 40, menuHeight - 140)
    
    weaponsSheet:AddSheet("Bâtiments", buildingPanel, "icon16/building.png")
    
    local weaponPanel = vgui.Create("DScrollPanel")
    weaponPanel:SetSize(menuWidth - 40, menuHeight - 140)
    
    local weaponY = 10
    for weaponType, weaponInfo in pairs(VAMPIRISM_WEAPONS) do
        local weaponContainer = vgui.Create("DPanel", weaponPanel)
        weaponContainer:SetPos(10, weaponY)
        weaponContainer:SetSize(menuWidth - 60, 80)
        weaponContainer.Paint = function(self, w, h)
            local canAfford = (GetClientGold() or 0) >= weaponInfo.cost
            local bgColor = canAfford and Color(40, 40, 60, 200) or Color(60, 40, 40, 200)
            draw.RoundedBox(8, 0, 0, w, h, bgColor)
            
            if canAfford then
                draw.RoundedBox(8, 2, 2, w-4, h-4, Color(50, 50, 80, 100))
            end
        end
        
        local weaponIcon = vgui.Create("DImage", weaponContainer)
        weaponIcon:SetPos(10, 10)
        weaponIcon:SetSize(32, 32)
        weaponIcon:SetImage(weaponInfo.icon or "icon16/gun.png")
        
        local weaponName = vgui.Create("DLabel", weaponContainer)
        weaponName:SetPos(50, 10)
        weaponName:SetSize(200, 20)
        weaponName:SetText(weaponInfo.name)
        weaponName:SetFont("DermaDefaultBold")
        weaponName:SetTextColor(Color(255, 255, 255))
        
        local weaponDesc = vgui.Create("DLabel", weaponContainer)
        weaponDesc:SetPos(50, 30)
        weaponDesc:SetSize(200, 20)
        weaponDesc:SetText(weaponInfo.description)
        weaponDesc:SetFont("DermaDefault")
        weaponDesc:SetTextColor(Color(200, 200, 200))
        
        local weaponCost = vgui.Create("DLabel", weaponContainer)
        weaponCost:SetPos(50, 50)
        weaponCost:SetSize(100, 20)
        weaponCost:SetText("Coût: " .. weaponInfo.cost .. " or")
        weaponCost:SetFont("DermaDefault")
        local canAfford = (GetClientGold() or 0) >= weaponInfo.cost
        weaponCost:SetTextColor(canAfford and Color(100, 255, 100) or Color(255, 100, 100))
        
        local buyButton = vgui.Create("DButton", weaponContainer)
        buyButton:SetPos(menuWidth - 150, 25)
        buyButton:SetSize(80, 30)
        buyButton:SetText("Acheter")
        buyButton:SetEnabled(canAfford)
        buyButton.DoClick = function()
            net.Start("VampirismBuyWeapon")
            net.WriteString(weaponType)
            net.SendToServer()
            
            timer.Simple(0.1, function()
                if IsValid(BuildFrame) then
                    CloseBuildMenu()
                end
            end)
        end
        
        weaponY = weaponY + 90
    end
    
    weaponsSheet:AddSheet("Armes", weaponPanel, "icon16/gun.png")
end

function OpenBuildMenu()
    if IsValid(BuildFrame) then
        BuildFrame:Remove()
    end
    
    local screenW, screenH = ScrW(), ScrH()
    local menuWidth = math.max(screenW * 0.6, 600) 
    local menuHeight = math.max(screenH * 0.7, 500) 
    
    BuildFrame = vgui.Create("DFrame")
    _G.VampirismBuildFrame = BuildFrame 
    BuildFrame:SetTitle("Menu de Construction - Appuyez sur F2 pour fermer")
    BuildFrame:SetSize(menuWidth, menuHeight)
    BuildFrame:Center()
    BuildFrame:SetDraggable(true)
    BuildFrame:ShowCloseButton(true)
    BuildFrame:MakePopup()
    
    BuildFrame.OnClose = function()
        BuildFrame = nil
        _G.VampirismBuildFrame = nil
    end
    
    local goldLabel = vgui.Create("DLabel", BuildFrame)
    goldLabel:SetPos(10, 30)
    goldLabel:SetSize(menuWidth - 20, 30)
    goldLabel:SetFont("DermaLarge")
    goldLabel:SetText("Or disponible: " .. (GetClientGold and GetClientGold() or 0))
    goldLabel:SetTextColor(Color(255, 215, 0))
    
    local debugLabel = vgui.Create("DLabel", BuildFrame)
    debugLabel:SetPos(10, 60)
    debugLabel:SetSize(menuWidth - 20, 20)
    debugLabel:SetFont("DermaDefault")
    debugLabel:SetText("Bâtiments: " .. table.Count(VAMPIRISM_BUILDINGS) .. " - Armes: " .. table.Count(VAMPIRISM_WEAPONS))
    debugLabel:SetTextColor(Color(200, 200, 200))
    
    -- NOUVEAU : Créer les onglets
    local propertySheet = vgui.Create("DPropertySheet", BuildFrame)
    propertySheet:SetPos(10, 90)
    propertySheet:SetSize(menuWidth - 20, menuHeight - 100)
    
    -- ONGLET BÂTIMENTS
    local buildingPanel = vgui.Create("DScrollPanel")
    buildingPanel:SetSize(menuWidth - 40, menuHeight - 140)
    
    local y = 10
    for buildingID, buildingInfo in pairs(VAMPIRISM_BUILDINGS) do
        local buildingContainer = vgui.Create("DPanel", buildingPanel)
        buildingContainer:SetPos(0, y)
        buildingContainer:SetSize(menuWidth - 60, 100)
        buildingContainer.Paint = function(self, w, h)
            local canAfford = (GetClientGold() or 0) >= buildingInfo.cost
            local bgColor = canAfford and Color(40, 60, 40, 200) or Color(60, 40, 40, 200)
            draw.RoundedBox(8, 0, 0, w, h, bgColor)
        end
        
        local modelPanel = vgui.Create("DModelPanel", buildingContainer)
        modelPanel:SetPos(10, 10)
        modelPanel:SetSize(80, 80)
        modelPanel:SetModel(buildingInfo.model)
        
        local mn, mx = modelPanel.Entity:GetRenderBounds()
        local size = 0
        size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
        size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
        size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
        modelPanel:SetFOV(50)
        modelPanel:SetCamPos(Vector(size, size, size))
        modelPanel:SetLookAt((mn + mx) * 0.5)
        
        local nameLabel = vgui.Create("DLabel", buildingContainer)
        nameLabel:SetPos(100, 10)
        nameLabel:SetSize(menuWidth - 220, 20) 
        nameLabel:SetFont("DermaDefaultBold")
        nameLabel:SetText(buildingInfo.name)
        nameLabel:SetTextColor(Color(255, 255, 255))
        
        local descLabel = vgui.Create("DLabel", buildingContainer)
        descLabel:SetPos(100, 30)
        descLabel:SetSize(menuWidth - 220, 40) 
        descLabel:SetText(buildingInfo.description)
        descLabel:SetWrap(true)
        descLabel:SetTextColor(Color(200, 200, 200))
        
        local costLabel = vgui.Create("DLabel", buildingContainer)
        costLabel:SetPos(100, 70)
        costLabel:SetSize(100, 20)
        costLabel:SetText("Coût: " .. buildingInfo.cost .. " or")
        local canAfford = (GetClientGold() or 0) >= buildingInfo.cost
        costLabel:SetTextColor(canAfford and Color(100, 255, 100) or Color(255, 100, 100))
        
        local buildButton = vgui.Create("DButton", buildingContainer)
        buildButton:SetPos(menuWidth - 140, 35)
        buildButton:SetSize(120, 30)
        buildButton:SetText("Construire")
        buildButton:SetEnabled(canAfford)
        
        buildButton.DoClick = function()
            net.Start("VampirismRequestBuild")
            net.WriteString(buildingID)
            net.SendToServer()
            CloseBuildMenu()
        end
        
        y = y + 110
    end
    
    local weaponPanel = vgui.Create("DScrollPanel")
    weaponPanel:SetSize(menuWidth - 40, menuHeight - 140)
    
    local weaponY = 10
    for weaponType, weaponInfo in pairs(VAMPIRISM_WEAPONS) do
        local weaponContainer = vgui.Create("DPanel", weaponPanel)
        weaponContainer:SetPos(0, weaponY)
        weaponContainer:SetSize(menuWidth - 60, 80)
        weaponContainer.Paint = function(self, w, h)
            local canAfford = (GetClientGold() or 0) >= weaponInfo.cost
            local bgColor = canAfford and Color(40, 40, 60, 200) or Color(60, 40, 40, 200)
            draw.RoundedBox(8, 0, 0, w, h, bgColor)
        end

        local weaponIcon = vgui.Create("DImage", weaponContainer)
        weaponIcon:SetPos(10, 10)
        weaponIcon:SetSize(32, 32)
        weaponIcon:SetImage(weaponInfo.icon or "icon16/gun.png")

        local weaponName = vgui.Create("DLabel", weaponContainer)
        weaponName:SetPos(50, 10)
        weaponName:SetSize(200, 20)
        weaponName:SetText(weaponInfo.name)
        weaponName:SetFont("DermaDefaultBold")
        weaponName:SetTextColor(Color(255, 255, 255))
        
        local weaponDesc = vgui.Create("DLabel", weaponContainer)
        weaponDesc:SetPos(50, 30)
        weaponDesc:SetSize(300, 20)
        weaponDesc:SetText(weaponInfo.description)
        weaponDesc:SetFont("DermaDefault")
        weaponDesc:SetTextColor(Color(200, 200, 200))

        local weaponCost = vgui.Create("DLabel", weaponContainer)
        weaponCost:SetPos(50, 50)
        weaponCost:SetSize(100, 20)
        weaponCost:SetText("Coût: " .. weaponInfo.cost .. " or")
        weaponCost:SetFont("DermaDefault")
        local canAfford = (GetClientGold() or 0) >= weaponInfo.cost
        weaponCost:SetTextColor(canAfford and Color(100, 255, 100) or Color(255, 100, 100))

        local buyButton = vgui.Create("DButton", weaponContainer)
        buyButton:SetPos(menuWidth - 150, 25)
        buyButton:SetSize(80, 30)
        buyButton:SetText("Acheter")
        buyButton:SetEnabled(canAfford)
        buyButton.DoClick = function()
            net.Start("VampirismBuyWeapon")
            net.WriteString(weaponType)
            net.SendToServer()
            
            timer.Simple(0.1, function()
                if IsValid(BuildFrame) then
                    CloseBuildMenu()
                end
            end)
        end
        
        weaponY = weaponY + 90
    end
    
    -- Ajouter les onglets au PropertySheet
    propertySheet:AddSheet("Bâtiments", buildingPanel, "icon16/building.png")
    propertySheet:AddSheet("Armes", weaponPanel, "icon16/gun.png")
end

-- Commande d'aide
concommand.Add("vampirism_help", function()
    chat.AddText(Color(255, 255, 255), "----- Vampirism Mod - Aide -----")
    chat.AddText(Color(255, 200, 0), "Commandes Chat:")
    chat.AddText(Color(255, 255, 255), "!vampire - Devenir vampire (admin)")
    chat.AddText(Color(255, 255, 255), "!villageois - Devenir villageois (admin)")
    chat.AddText(Color(255, 255, 255), "!equipes - Voir la liste des équipes")
    chat.AddText(Color(255, 255, 255), "!givegold <joueur> <montant> - Donner de l'or à un joueur (admin)")
    
    chat.AddText(Color(255, 200, 0), "Commandes Console:")
    chat.AddText(Color(255, 255, 255), "vampirism_become_vampire [id] - Devenir vampire ou transformer un joueur (admin)")
    chat.AddText(Color(255, 255, 255), "vampirism_become_villager [id] - Devenir villageois ou transformer un joueur (admin)")
    chat.AddText(Color(255, 255, 255), "vampirism_give_gold [joueur] [montant] - Donner de l'or à un joueur (admin)")
    chat.AddText(Color(255, 255, 255), "vampirism_check_gold [joueur] - Vérifier l'or d'un joueur (admin)")
    chat.AddText(Color(255, 255, 255), "vampirism_help - Afficher cette aide")
    
    chat.AddText(Color(255, 200, 0), "Système de Construction (Villageois):")
    chat.AddText(Color(255, 255, 255), "F2 - Ouvrir le menu de construction")
    chat.AddText(Color(255, 255, 255), "L'or apparaît sur la carte - Approchez-vous et appuyez sur E pour le collecter")
    chat.AddText(Color(255, 255, 255), "Constructions disponibles:")
    chat.AddText(Color(255, 255, 255), "- Tourelle Anti-Vampire: Attaque automatiquement les vampires à proximité")
    chat.AddText(Color(255, 255, 255), "- Mine d'Or: Génère de l'or toutes les minutes")
    chat.AddText(Color(255, 255, 255), "- Mine Antipersonnel: Explose quand un vampire s'approche")
    chat.AddText(Color(255, 255, 255), "- Générateur d'Or: Génère plus d'or mais est plus fragile")
    chat.AddText(Color(255, 255, 255), "- Barricade Anti-Vampire: Barricade solide qui bloque le passage")
    chat.AddText(Color(255, 255, 255), "- Canon à Projectiles: Lance des projectiles lents mais puissants")
end)

_G.OpenBuildMenu = OpenBuildMenu
_G.CloseBuildMenu = CloseBuildMenu
_G.ToggleBuildMenu = ToggleBuildMenu
