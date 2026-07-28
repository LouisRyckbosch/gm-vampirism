-- Vampirism Mod - Placement de bâtiments (Client)

-- Variables pour le système de construction
local isPlacingBuilding = false
local currentBuildingType = nil
local buildingGhost = nil
local lastClickTime = 0
local CLICK_DELAY = 0.3

-- Commencer le placement d'un bâtiment
function StartBuildingPlacement(buildingType)
    if not VAMPIRISM_BUILDINGS[buildingType] then return end
    
    isPlacingBuilding = true
    currentBuildingType = buildingType
    
    if IsValid(buildingGhost) then
        buildingGhost:Remove()
        buildingGhost = nil
    end
    
    buildingGhost = ClientsideModel(VAMPIRISM_BUILDINGS[buildingType].model, RENDERGROUP_TRANSLUCENT)
    buildingGhost:SetRenderMode(RENDERMODE_TRANSALPHA)
    buildingGhost:SetColor(Color(100, 255, 100, 200))  -- Vert plus visible
    buildingGhost:SetMaterial("models/wireframe")       -- Wireframe pour être plus visible
    buildingGhost.PlacementYaw = 0
    
    chat.AddText(Color(0, 200, 255), "Cliquez pour placer le bâtiment. Clic droit pour annuler.")
end

hook.Add("Think", "VampirismBuildingPlacement", function()
    if not isPlacingBuilding or not IsValid(buildingGhost) then return end
    
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    local trace = util.TraceLine({
        start = ply:EyePos(),
        endpos = ply:EyePos() + ply:GetAimVector() * VAMPIRISM_CONFIG.BUILDING_PLACEMENT_RANGE,
        filter = ply,
        mask = MASK_SOLID
    })
    
    if not trace.Hit then return end
    
    local canPlace = trace.HitWorld
    local placementPos = trace.HitPos
    local modelOffset = VAMPIRISM_BUILDINGS[currentBuildingType].modelOffset or Vector(0, 0, 0)
    
    buildingGhost:SetPos(placementPos + modelOffset)
    
    local playerYaw = ply:EyeAngles().y
    local ang = Angle(0, playerYaw, 0)
    local angleOffset = VAMPIRISM_BUILDINGS[currentBuildingType].angleOffset or Angle(0, 0, 0)
    
    buildingGhost:SetAngles(ang + angleOffset)
    
    if canPlace then
        buildingGhost:SetColor(Color(100, 200, 150, 150))
    else
        buildingGhost:SetColor(Color(200, 100, 100, 150))
    end
    
    buildingGhost.canPlace = canPlace
end)

-- HUD pendant le placement
hook.Add("HUDPaint", "VampirismBuildingPlacementHUD", function()
    if not isPlacingBuilding or not currentBuildingType then return end
    
    local buildingInfo = VAMPIRISM_BUILDINGS[currentBuildingType]
    if not buildingInfo then return end
    
    draw.RoundedBox(8, ScrW()/2 - 150, 20, 300, 60, Color(0, 0, 0, 180))
    draw.SimpleText("Placement: " .. buildingInfo.name, "DermaDefaultBold", ScrW()/2, 30, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText("Clic gauche pour placer, clic droit pour annuler", "DermaDefault", ScrW()/2, 50, Color(200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    
    local centerX, centerY = ScrW()/2, ScrH()/2
    local size = 10
    
    surface.SetDrawColor(255, 255, 255, 150)
    surface.DrawLine(centerX - size, centerY, centerX + size, centerY)
    surface.DrawLine(centerX, centerY - size, centerX, centerY + size)
end)

-- Contrôles pour placer ou annuler
hook.Add("CreateMove", "VampirismBuildingPlacementControls", function(cmd)
    if not isPlacingBuilding then return end
    
    if cmd:KeyDown(IN_ATTACK) then
        if CurTime() - lastClickTime < CLICK_DELAY then return end
        lastClickTime = CurTime()
        
        if not IsValid(buildingGhost) or not buildingGhost.canPlace then
            surface.PlaySound("common/wpn_denyselect.wav")
            chat.AddText(Color(255, 100, 100), "Placement impossible! Vous devez placer le bâtiment sur le sol.")
            cmd:RemoveKey(IN_ATTACK)
            return
        end
        
        local trace = util.TraceLine({
            start = LocalPlayer():EyePos(),
            endpos = LocalPlayer():EyePos() + LocalPlayer():GetAimVector() * VAMPIRISM_CONFIG.BUILDING_PLACEMENT_RANGE,
            filter = LocalPlayer(),
            mask = MASK_SOLID
        })
        
        if trace.Hit and trace.HitWorld then
            cmd:RemoveKey(IN_ATTACK)
            surface.PlaySound("ui/buttonclickrelease.wav")
            
            local placementPos = trace.HitPos
            local playerYaw = LocalPlayer():EyeAngles().y
            local baseAng = Angle(0, playerYaw, 0)
            local angleOffset = VAMPIRISM_BUILDINGS[currentBuildingType].angleOffset or Angle(0, 0, 0)
            local ang = baseAng + angleOffset

            local modelOffset = VAMPIRISM_BUILDINGS[currentBuildingType].modelOffset or Vector(0, 0, 0)

            net.Start("VampirismPlaceBuildingFinish")
            net.WriteString(currentBuildingType)
            net.WriteVector(placementPos)
            net.WriteAngle(ang)
            net.WriteBool(true)
            net.SendToServer()
            
            if IsValid(buildingGhost) then
                buildingGhost:Remove()
                buildingGhost = nil
            end
            isPlacingBuilding = false
            currentBuildingType = nil
        end
    end
    
    if cmd:KeyDown(IN_ATTACK2) then
        if CurTime() - lastClickTime < CLICK_DELAY then return end
        lastClickTime = CurTime()
        
        surface.PlaySound("buttons/button10.wav")
        
        if IsValid(buildingGhost) then
            buildingGhost:Remove()
            buildingGhost = nil
        end
        isPlacingBuilding = false
        currentBuildingType = nil
        chat.AddText(Color(255, 100, 100), "Placement annulé.")
        
        cmd:RemoveKey(IN_ATTACK2)
    end
end)

-- Exposer les fonctions globalement
_G.StartBuildingPlacement = StartBuildingPlacement
