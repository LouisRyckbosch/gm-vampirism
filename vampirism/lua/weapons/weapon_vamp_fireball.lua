AddCSLuaFile()

SWEP.PrintName       = "Fireball"
SWEP.Author          = "Vampirism"
SWEP.Instructions    = "Launch a blazing fireball that explodes on impact. Don't forget to aim!"
SWEP.Spawnable       = true
SWEP.AdminOnly       = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = true
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize  = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo      = "none"

SWEP.Weight          = 5
SWEP.AutoSwitchTo    = false
SWEP.AutoSwitchFrom  = false

SWEP.Slot            = 1
SWEP.SlotPos         = 2
SWEP.DrawAmmo        = false
SWEP.DrawCrosshair   = true

SWEP.ViewModel       = "models/weapons/c_arms.mdl"
SWEP.WorldModel      = ""
SWEP.ViewModelFOV    = 54
SWEP.UseHands        = true

SWEP.HoldType = "magic"

function SWEP:Initialize()
    self:SetWeaponHoldType( self.HoldType )
end

if SERVER then
    resource.AddFile("particles/vj_fireball_idle.pcf")
    resource.AddFile("particles/vj_explosion2.pcf")
end

game.AddParticles("particles/vj_fireball_idle.pcf")
game.AddParticles("particles/vj_explosion2.pcf")

PrecacheParticleSystem("vj_fireball_idle")
PrecacheParticleSystem("vj_explosion2")

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire( CurTime() + 1 )
    
    self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
    self.Owner:SetAnimation( PLAYER_ATTACK1 )

    self:EmitSound( "player/suit_sprint.wav" )

    if ( SERVER ) then
        local ply = self.Owner
        
        local ball = ents.Create( "prop_physics" )
        ball:SetModel( "models/props_phx/misc/soccerball.mdl" )
        local aimVec = ply:GetAimVector()
        local pos = ply:GetShootPos() + ( aimVec * 50 )
        ball:SetPos( pos )
        ball:SetAngles( ply:EyeAngles() )
        ball:Spawn()
        ball:SetRenderMode( RENDERMODE_TRANSALPHA )
        ball:SetColor( Color( 0, 0, 0, 0) ) 

        ParticleEffectAttach( "env_fire_medium", PATTACH_ABSORIGIN_FOLLOW, ball, 0 )
        ParticleEffectAttach( "vj_fireball_idle", PATTACH_ABSORIGIN_FOLLOW, ball, 0 )

        local phys = ball:GetPhysicsObject()
        if ( IsValid( phys ) ) then
            phys:Wake()
            phys:EnableGravity( true )
            phys:SetMass( 100 )
            phys:ApplyForceCenter( aimVec * 300000 ) 
        end

        ball:AddCallback( "PhysicsCollide", function( ent, colData )
            if ent.HasExploded then return end
            ent.HasExploded = true

            local effectdata = EffectData()
            effectdata:SetOrigin( colData.HitPos )
            ParticleEffect( "vj_explosion2", colData.HitPos, Angle(0,0,0), nil )
            ent:EmitSound("phx/explode06.wav")
            util.BlastDamage( ent, ply, colData.HitPos, 500, 150 )

            SafeRemoveEntityDelayed(ent, 0)
        end )
    end
end

function SWEP:SecondaryAttack()

end