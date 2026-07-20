AddCSLuaFile()

SWEP.PrintName       = "Electric Arc"
SWEP.Author          = "Vampirism"
SWEP.Instructions    = "Arc lightning to stun enemies temporarily."
SWEP.Spawnable       = true
SWEP.AdminOnly       = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize  = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo      = "none"

SWEP.Weight          = 5
SWEP.Slot            = 2
SWEP.SlotPos         = 1
SWEP.DrawCrosshair   = true

SWEP.ViewModel       = "models/weapons/c_irifle.mdl"
SWEP.WorldModel      = "models/weapons/w_irifle.mdl"
SWEP.UseHands        = true
SWEP.HoldType        = "magic"

local STUN_DURATION = 8

function SWEP:Initialize()
    self:SetWeaponHoldType( self.HoldType )
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire( CurTime() + 2 )
    self:EmitSound( "weapon_stunstick.activate" )
    self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
    self.Owner:SetAnimation( PLAYER_ATTACK1 )

    if ( CLIENT ) then return end

    local bullet = {}
    bullet.Num = 1
    bullet.Src = self.Owner:GetShootPos()
    bullet.Dir = self.Owner:GetAimVector()
    bullet.Spread = Vector( 0, 0, 0 )
    bullet.Tracer = 1
    bullet.TracerName = "AR2Tracer"
    bullet.Force = 50
    bullet.Damage = 5

    bullet.Callback = function( attacker, tr, dmginfo )
        local ent = tr.Entity
        
        if ( IsValid( ent ) and ent:IsPlayer() ) then
            
            if ent.IsStunned then return end

            ent:EmitSound( "ambient/energy/zap1.wav" )

            local effectdata = EffectData()
            effectdata:SetOrigin( tr.HitPos )
            util.Effect( "Sparks", effectdata )

            StunPlayer( ent, STUN_DURATION, attacker:GetAimVector() * 5000 ) 
        end
    end

    self.Owner:FireBullets( bullet )
end

function SWEP:SecondaryAttack()
end

if SERVER then
    function StunPlayer( ply, time, pushForce )
        if not IsValid(ply) or not ply:Alive() then return end
        
        ply.IsStunned = true
        
        local ragdoll = ents.Create("prop_ragdoll")
        ragdoll:SetModel(ply:GetModel())
        ragdoll:SetPos(ply:GetPos())
        ragdoll:SetAngles(ply:GetAngles())
        ragdoll:Spawn()

        ragdoll:SetVelocity( ply:GetVelocity() )
        local num = ragdoll:GetPhysicsObjectCount() - 1
        for i=0, num do
            local boneID = ragdoll:TranslatePhysBoneToBone(i)
            local pos, ang = ply:GetBonePosition(boneID)
            local phys = ragdoll:GetPhysicsObjectNum(i)
            if IsValid(phys) then
                phys:SetPos(pos)
                phys:SetAngles(ang)
                phys:ApplyForceCenter( pushForce / 5 ) 
            end
        end

        ply:StripWeapons()
        ply:Spectate( OBS_MODE_CHASE )
        ply:SpectateEntity( ragdoll )
        
        timer.Simple( time, function()
            if IsValid(ply) then
                ply.IsStunned = false
                ply:UnSpectate()

                local wakePos = ply:GetPos()
                if IsValid(ragdoll) then
                    wakePos = ragdoll:GetPos()
                    ragdoll:Remove()
                end

                ply:Spawn() 
                ply:SetPos( wakePos + Vector(0,0,10) )

                ply:Give("weapon_crowbar") 
            else
                if IsValid(ragdoll) then ragdoll:Remove() end
            end
        end )
    end
end