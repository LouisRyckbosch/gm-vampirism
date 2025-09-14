util.AddNetworkString("VampirismToggleBuildMenu")

local builtBuildings = {}

local buildingLogic = {
    ["turret"] = function(building)
        building.nextAttack = 0
        building.attackRange = VAMPIRISM_BUILDINGS["turret"].attackRange
        building.damage = VAMPIRISM_BUILDINGS["turret"].damage
        
        -- Rendre la tourelle de base très noire
        building:SetColor(Color(15, 15, 15, 255))
        building:SetMaterial("models/props_lab/security_screens2")
        
        building.Think = function(self)
            if CurTime() < self.nextAttack then return end
            
            for _, ply in ipairs(player.GetAll()) do
                if IsValid(ply) and ply:Team() == TEAM_VAMPIRE and ply:Alive() then
                    local distance = self:GetPos():Distance(ply:GetPos())
                    
                    if distance <= self.attackRange then
                        local effectData = EffectData()
                        effectData:SetOrigin(ply:GetPos())
                        effectData:SetStart(self:GetPos() + Vector(0, 0, 30))
                        effectData:SetScale(1)
                        util.Effect("ToolTracer", effectData)
                        
                        local dmg = DamageInfo()
                        dmg:SetDamage(self.damage)
                        dmg:SetAttacker(self)
                        dmg:SetDamageType(DMG_BULLET)
                        ply:TakeDamageInfo(dmg)
                        
                        self:EmitSound("weapons/pistol/pistol_fire3.wav")
                        self.nextAttack = CurTime() + VAMPIRISM_BUILDINGS["turret"].attackDelay
                        break
                    end
                end
            end
        end
    end,
    
    ["mine"] = function(building)
        local config = VAMPIRISM_BUILDINGS["mine"]
        building.nextGeneration = CurTime() + config.initialDelay
        building.generationAmount = config.generationAmount
        
        -- Colorer la mine d'or en doré
        building:SetColor(Color(255, 215, 0, 255))
        building:SetMaterial("models/effects/vol_light001")
        
        building.Think = function(self)
            if CurTime() < self.nextGeneration then return end
            
            local ownerSteamID = self.ownerSteamID
            if ownerSteamID then
                local owner = player.GetBySteamID(ownerSteamID)
                if IsValid(owner) then
                    AddPlayerGold(owner, self.generationAmount)
                    owner:ChatPrint("Votre mine a généré " .. self.generationAmount .. " or!")
                    
                    local effectData = EffectData()
                    effectData:SetOrigin(self:GetPos() + Vector(0, 0, 30))
                    effectData:SetScale(1)
                    util.Effect("cball_bounce", effectData)
                end
                
                self.nextGeneration = CurTime() + config.generationDelay
            end
        end
    end,
    
    ["antipersonnel_mine"] = function(building)
        local config = VAMPIRISM_BUILDINGS["antipersonnel_mine"]
        building.damage = config.damage
        building.explosionRange = config.explosionRange
        building.hasExploded = false
        
        building:SetColor(Color(80, 20, 20, 255))
        building:SetMaterial("models/props_lab/security_screens2")
        
        building.Think = function(self)
            if self.hasExploded then return end
            
            for _, ply in ipairs(player.GetAll()) do
                if IsValid(ply) and ply:Team() == TEAM_VAMPIRE and ply:Alive() then
                    local distance = self:GetPos():Distance(ply:GetPos())
                    
                    if distance <= self.explosionRange then
                        self.hasExploded = true
                        
                        for _, target in ipairs(player.GetAll()) do
                            if IsValid(target) and target:Team() == TEAM_VAMPIRE and target:Alive() then
                                local targetDistance = self:GetPos():Distance(target:GetPos())
                                if targetDistance <= self.explosionRange then
                                    local dmg = DamageInfo()
                                    dmg:SetDamage(self.damage * (1 - targetDistance / self.explosionRange))
                                    dmg:SetAttacker(self)
                                    dmg:SetDamageType(DMG_BLAST)
                                    target:TakeDamageInfo(dmg)
                                end
                            end
                        end
                        
                        local effectData = EffectData()
                        effectData:SetOrigin(self:GetPos())
                        effectData:SetScale(2)
                        util.Effect("Explosion", effectData)
                        
                        self:EmitSound("weapons/explode3.wav")

                        for i, building in ipairs(builtBuildings) do
                            if building == self then
                                table.remove(builtBuildings, i)
                                break
                            end
                        end
                        
                        timer.Simple(0.1, function()
                            if IsValid(self) then
                                self:Remove()
                            end
                        end)
                        
                        break
                    end
                end
            end
        end
    end,
    
    ["generator"] = function(building)
        local config = VAMPIRISM_BUILDINGS["generator"]
        building.nextGeneration = CurTime() + config.initialDelay
        building.generationAmount = config.generationAmount
        
        building.Think = function(self)
            if CurTime() < self.nextGeneration then return end
            
            local ownerSteamID = self.ownerSteamID
            if ownerSteamID then
                local owner = player.GetBySteamID(ownerSteamID)
                if IsValid(owner) then
                    AddPlayerGold(owner, self.generationAmount)
                    owner:ChatPrint("Votre générateur a produit " .. self.generationAmount .. " or!")
                    
                    self:EmitSound("ambient/energy/spark" .. math.random(1, 6) .. ".wav")
                    
                    local effectData = EffectData()
                    effectData:SetOrigin(self:GetPos() + Vector(0, 0, 20))
                    effectData:SetScale(1)
                    util.Effect("ElectricSpark", effectData)
                end
                
                self.nextGeneration = CurTime() + config.generationDelay
            end
        end
    end,
    
    ["barricade"] = function(building)
        local phys = building:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
        end
        
        building.Think = function(self) end
        
        building:EmitSound("physics/concrete/concrete_break3.wav")
        
        local effectData = EffectData()
        effectData:SetOrigin(building:GetPos())
        effectData:SetScale(1)
        util.Effect("dust_cloud", effectData)
        
        building:SetColor(Color(200, 100, 50, 255))
    end,
    
    ["cannon"] = function(building)
        -- Rendre le canon rouge très flashy mais pas translucide
        building:SetColor(Color(255, 50, 50, 255))
        building:SetMaterial("models/props_lab/security_screens2") -- Matériau opaque
        
        local config = VAMPIRISM_BUILDINGS["cannon"]
        building.nextAttack = 0
        building.attackRange = config.attackRange
        building.damage = config.damage
        building.projectileSpeed = config.projectileSpeed
        
        building.Think = function(self)
            if CurTime() < self.nextAttack then return end
            
            for _, ply in ipairs(player.GetAll()) do
                if IsValid(ply) and ply:Team() == TEAM_VAMPIRE and ply:Alive() then
                    local distance = self:GetPos():Distance(ply:GetPos())
                    
                    if distance <= self.attackRange then
                        local direction = (ply:GetPos() - self:GetPos()):GetNormalized()
                        
                        local projectile = ents.Create("prop_physics")
                        if IsValid(projectile) then
                            projectile:SetModel("models/props_phx/ball.mdl")
                            projectile:SetPos(self:GetPos() + Vector(0, 0, 30))
                            projectile:Spawn()
                            
                            projectile:SetModelScale(2, 0)
                            projectile:SetColor(Color(255, 100, 0))
                            projectile:SetMaterial("models/effects/vol_light001")
                            
                            local phys = projectile:GetPhysicsObject()
                            if IsValid(phys) then
                                phys:SetVelocity(direction * self.projectileSpeed)
                                phys:EnableGravity(false)
                            end
                            
                            projectile.IsCannonProjectile = true
                            projectile.Damage = self.damage
                            projectile.FiredTime = CurTime()
                            
                            timer.Simple(5, function()
                                if IsValid(projectile) then
                                    projectile:Remove()
                                end
                            end)
                            
                            self:EmitSound("weapons/mortar/mortar_fire1.wav")
                            self.nextAttack = CurTime() + config.attackDelay
                            break
                        end
                    end
                end
            end
        end
    end
}

hook.Add("PlayerButtonDown", "VampirismBuildMenuKey", function(ply, button)
    if button == KEY_F2 and IsValid(ply) and ply:Alive() and ply:Team() == TEAM_VILLAGER then
        net.Start("VampirismToggleBuildMenu")
        net.WriteInt(GetPlayerGold(ply), 32)
        net.Send(ply)
    end
end)

net.Receive("VampirismToggleBuildMenu", function(len, ply)
    if not IsValid(ply) or not ply:Alive() or ply:Team() ~= TEAM_VILLAGER then return end
    
    net.Start("VampirismToggleBuildMenu")
    net.WriteInt(GetPlayerGold(ply), 32)
    net.Send(ply)
end)

net.Receive("VampirismRequestBuild", function(len, ply)
    if not IsValid(ply) or not ply:Alive() or ply:Team() ~= TEAM_VILLAGER then return end
    
    local buildingType = net.ReadString()
    
    if not VAMPIRISM_BUILDINGS[buildingType] then return end
    
    local buildingInfo = VAMPIRISM_BUILDINGS[buildingType]
    local cost = buildingInfo.cost
    
    if GetPlayerGold(ply) < cost then
        ply:ChatPrint("Vous n'avez pas assez d'or pour construire cet objet!")
        return
    end
    
    net.Start("VampirismPlaceBuildingStart")
    net.WriteString(buildingType)
    net.Send(ply)
end)

net.Receive("VampirismPlaceBuildingFinish", function(len, ply)
    if not IsValid(ply) or not ply:Alive() or ply:Team() ~= TEAM_VILLAGER then return end
    
    local buildingType = net.ReadString()
    local pos = net.ReadVector()
    local ang = net.ReadAngle()
    local isValidPlacement = net.ReadBool()
    
    if not VAMPIRISM_BUILDINGS[buildingType] then return end
    
    local buildingInfo = VAMPIRISM_BUILDINGS[buildingType]
    local cost = buildingInfo.cost
    
    if GetPlayerGold(ply) < cost then
        ply:ChatPrint("Vous n'avez pas assez d'or pour construire cet objet!")
        return
    end
    
    if not isValidPlacement then
        ply:ChatPrint("Placement invalide! Le bâtiment doit être placé sur le sol.")
        return
    end

    local checkTrace = util.TraceHull({
        start = pos,
        endpos = pos,
        mins = Vector(-20, -20, 0),
        maxs = Vector(20, 20, 40),
        filter = ply,
        mask = MASK_SOLID_BRUSHONLY
    })
    
    if checkTrace.Hit and not checkTrace.HitWorld then
        ply:ChatPrint("Cet emplacement est obstrué!")
        return
    end
    
    RemovePlayerGold(ply, cost)
    
    local building = ents.Create("prop_physics")
    if not IsValid(building) then 
        ply:ChatPrint("Erreur lors de la création du bâtiment. Essayez à nouveau.")
        return 
    end
    
    building:SetModel(buildingInfo.model)
    
    building:SetPos(pos + (buildingInfo.modelOffset or Vector(0, 0, 0)))
    building:SetAngles(ang)
    building:Spawn()
    
    local phys = building:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)
        phys:SetMass(50000)
        phys:Wake()
    end
    
    building:SetUnBreakable(true)
    building:SetSolid(SOLID_VPHYSICS)
    building:SetMoveType(MOVETYPE_NONE)
    
    building.IsBuilding = true
    building.BuildingType = buildingType
    building.ownerSteamID = ply:SteamID()
    building:SetHealth(buildingInfo.health)
    building:SetMaxHealth(buildingInfo.health)
    
    if buildingLogic[buildingType] then
        buildingLogic[buildingType](building)
    end
    
    table.insert(builtBuildings, building)
    
    ply:ChatPrint("Vous avez construit: " .. buildingInfo.name)
    
    building:EmitSound("physics/metal/metal_box_impact_hard3.wav")
    
    local effectData = EffectData()
    effectData:SetOrigin(pos)
    effectData:SetScale(1)
    util.Effect("StunstickImpact", effectData)
end)

hook.Add("CanTool", "VampirismPreventBuildingManipulation", function(ply, trace, tool)
    if IsValid(trace.Entity) and trace.Entity.IsBuilding then
        return false
    end
end)

hook.Add("PhysgunPickup", "VampirismPreventBuildingPhysgun", function(ply, ent)
    if IsValid(ent) and ent.IsBuilding then
        return false 
    end
end)

hook.Add("CanProperty", "VampirismPreventBuildingProperties", function(ply, property, ent)
    if IsValid(ent) and ent.IsBuilding then
        return false
    end
end)

hook.Add("Think", "VampirismBuildingThink", function()
    for i = #builtBuildings, 1, -1 do
        local building = builtBuildings[i]
        
        if not IsValid(building) then
            table.remove(builtBuildings, i)
        elseif building.Think then
            building:Think()
        end
    end
end)

hook.Add("Think", "VampirismCannonProjectiles", function()
    for _, projectile in ipairs(ents.FindByClass("prop_physics")) do
        if IsValid(projectile) and projectile.IsCannonProjectile then
            for _, ply in ipairs(player.GetAll()) do
                if IsValid(ply) and ply:Team() == TEAM_VAMPIRE and ply:Alive() then
                    local distance = projectile:GetPos():Distance(ply:GetPos())
                    
                    if distance <= 50 then
                        local dmg = DamageInfo()
                        dmg:SetDamage(projectile.Damage or 15)
                        dmg:SetAttacker(projectile)
                        dmg:SetDamageType(DMG_BULLET)
                        ply:TakeDamageInfo(dmg)
                        
                        local effectData = EffectData()
                        effectData:SetOrigin(projectile:GetPos())
                        effectData:SetScale(1)
                        util.Effect("Explosion", effectData)
                        
                        projectile:EmitSound("weapons/crossbow/bolt_fly4.wav")
                        projectile:Remove()
                        break
                    end
                end
            end
            
            if projectile.FiredTime and CurTime() - projectile.FiredTime > 5 then
                projectile:Remove()
            end
        end
    end
end)

-- Gérer les dégâts aux bâtiments
hook.Add("EntityTakeDamage", "VampirismBuildingDamage", function(target, dmgInfo)
    if not IsValid(target) or not target.IsBuilding then return end
    
    target:SetHealth(target:Health() - dmgInfo:GetDamage())
    
    if target:Health() <= 0 then
        local effectData = EffectData()
        effectData:SetOrigin(target:GetPos())
        effectData:SetScale(1)
        util.Effect("Explosion", effectData)
        
        for i, building in ipairs(builtBuildings) do
            if building == target then
                table.remove(builtBuildings, i)
                break
            end
        end
        
        target:Remove()
    end
end)

local function HandleWeaponPurchase(ply, weaponType)
    if not IsValid(ply) or not ply:Alive() then return end
    if ply:Team() ~= TEAM_VILLAGER then return end
    
    local weaponInfo = VAMPIRISM_WEAPONS[weaponType]
    if not weaponInfo then return end
    
    local currentGold = GetPlayerGold(ply)
    
    if currentGold < weaponInfo.cost then
        ply:ChatPrint("Vous n'avez pas assez d'or! Il vous faut " .. weaponInfo.cost .. " or.")
        return
    end
    
    if ply:HasWeapon(weaponInfo.class) then
        ply:ChatPrint("Vous possédez déjà cette arme!")
        return
    end

    SetPlayerGold(ply, currentGold - weaponInfo.cost)
    ply:Give(weaponInfo.class)
    
    ply:ChatPrint("Vous avez acheté: " .. weaponInfo.name .. " pour " .. weaponInfo.cost .. " or!")

    net.Start("VampirismWeaponPurchased")
    net.WriteString(weaponType)
    net.Send(ply)
end

net.Receive("VampirismBuyWeapon", function(len, ply)
    local weaponType = net.ReadString()
    HandleWeaponPurchase(ply, weaponType)
end)