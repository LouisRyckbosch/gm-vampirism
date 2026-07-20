AddCSLuaFile()

SWEP.Base        = "weapon_base"
SWEP.PrintName   = "Boom Box"
SWEP.Author      = "Vampirism"
SWEP.Instructions= "Blast some tunes! Vampires love music."
SWEP.Category    = "Vampirism"
SWEP.Spawnable   = false
SWEP.AdminOnly   = false

SWEP.DrawOwner   = true 
SWEP.WorldModel  = "models/custom/boombox.mdl"
SWEP.ViewModel   = "models/custom/boombox.mdl"
SWEP.UseHands    = false

SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.VMPos = Vector(5, -2, -5)
SWEP.VMAng = Angle(0, 0, 0)

SWEP.Primary.Automatic = false
SWEP.Primary.Ammo      = "none"
SWEP.Primary.ClipSize  = -1
SWEP.Primary.DefaultClip = -1

SWEP.MusicTracks = {
    "music/1itstime.wav",
    "music/2palemf.wav",
    "music/3thesunasbleedout.wav",
    "music/4yeahman.wav"
}

SWEP.Secondary = SWEP.Primary

function SWEP:PrimaryAttack()
    if not SERVER then return end

    self:SetNextPrimaryFire(CurTime() + 0.5)

    local isPlaying = self:GetNWBool("IsPlaying", false)

    if isPlaying then
        if self.SoundPatch then
            self.SoundPatch:Stop()
        end
        self:SetNWBool("IsPlaying", false)
    else
        local trackIndex = self:GetNWInt("TrackIndex", 1)
        local soundFile = self.MusicTracks[trackIndex]
        
        if soundFile then
            self.SoundPatch = CreateSound(self, soundFile)
            if self.SoundPatch then
                self.SoundPatch:SetSoundLevel(85)
                self.SoundPatch:Play()
                self:SetNWBool("IsPlaying", true)
            end
        end
    end
end

game.AddParticles("particles/vj_aurora_shockwave_trails.pcf")
game.AddParticles("particles/[5]simple_galaxy.pcf")

if CLIENT then 
    local SPAWN_RATE = 0.7
    
    PrecacheParticleSystem("vj_aurora_shockwave_trails")
    PrecacheParticleSystem("[5]simple_galaxy")

    hook.Add("Think", "BoomboxFireflies_AllPlayers", function()
        for _, ply in ipairs(player.GetAll()) do
            galaxyEffect(ply)
            if IsValid(ply) and ply:Alive() then
                local wep = ply:GetActiveWeapon()
                if IsValid(wep) and wep:GetClass() == "weapon_vamp_boombox" and wep:GetNWBool("IsPlaying", false) then
                    if not wep.NextParticleSpawn then wep.NextParticleSpawn = 0 end
                    if CurTime() > wep.NextParticleSpawn then
                        local part = CreateParticleSystem( ply, "vj_aurora_shockwave_trails", PATTACH_ABSORIGIN_FOLLOW )
	                    timer.Simple( 5, function() part:StopEmission( false, true, false ) end )
                        wep.NextParticleSpawn = CurTime() + SPAWN_RATE
                    end
               end
            end
        end
    end)
end

local mapPlayersGalaxyEffect = {}

function galaxyEffect(ply)
    local effect = mapPlayersGalaxyEffect[ply]
    local wep = ply:GetActiveWeapon()
    if IsValid(wep) and wep:GetClass() == "weapon_vamp_boombox" and wep:GetNWBool("IsPlaying", false) then
        if not IsValid(effect) then
            effect = CreateParticleSystem( ply, "[5]simple_galaxy", PATTACH_ABSORIGIN_FOLLOW )
            mapPlayersGalaxyEffect[ply] = effect
        end
    else 
        if IsValid(effect) then
            effect:StopEmission( false, true, false )
            mapPlayersGalaxyEffect[ply] = nil
        end
    end
end

function SWEP:Holster()
    if SERVER and self.SoundPatch then
        self.SoundPatch:Stop()
        self:SetNWBool("IsPlaying", false)
    end
    return true
end

function SWEP:OnRemove()
    if SERVER and self.SoundPatch then
        self.SoundPatch:Stop()
    end
end

function SWEP:SecondaryAttack()
    if not SERVER then return end

    self:SetNextSecondaryFire(CurTime() + 0.5)

    local isPlaying = self:GetNWBool("IsPlaying", false)
    local trackIndex = self:GetNWInt("TrackIndex", 1)

    trackIndex = trackIndex + 1
    if trackIndex > #self.MusicTracks then
        trackIndex = 1
    end
    self:SetNWInt("TrackIndex", trackIndex)

    if isPlaying then
        if self.SoundPatch then
            self.SoundPatch:Stop()
        end
        
        local soundFile = self.MusicTracks[trackIndex]
        if soundFile then
            self.SoundPatch = CreateSound(self, soundFile)
            if self.SoundPatch then
                self.SoundPatch:SetSoundLevel(85)
                self.SoundPatch:Play()
            end
        end
    end

    local owner = self:GetOwner()
    if IsValid(owner) then
        owner:ChatPrint("Piste: " .. self.MusicTracks[trackIndex])
    end
end

function SWEP:ViewModelDrawn()
    return false
end

if CLIENT then
    local modelPosOffset = Vector(-22, 20, -5) -- (droite, avant, haut)
    local modelAngOffset = Angle(0, 270, 0)   -- Rotation

    hook.Add("HUDPaint", "BoomboxViewModel", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "weapon_vamp_boombox" then return end

        local camPos, camAng = EyePos(), EyeAngles()

        local finalPos = camPos 
            + camAng:Forward() * modelPosOffset.y 
            + camAng:Right() * modelPosOffset.x 
            + camAng:Up() * modelPosOffset.z

        local finalAng = camAng
        finalAng:RotateAroundAxis(finalAng:Up(), modelAngOffset.y)
        finalAng:RotateAroundAxis(finalAng:Right(), modelAngOffset.p)
        finalAng:RotateAroundAxis(finalAng:Forward(), modelAngOffset.r)

        cam.Start3D()
            render.Model({
                model = wep.WorldModel,
                pos = finalPos,
                angle = finalAng,
                size = 1
            })
        cam.End3D()
    end)
end

function SWEP:DrawWorldModel()
    self:SetHoldType("grenade")
    local owner = self:GetOwner()
    if not IsValid(owner) then self:DrawModel(); return end
    local bone = owner:LookupBone("ValveBiped.Bip01_R_Clavicle")
    if not bone then self:DrawModel(); return end

    local pos, ang = owner:GetBonePosition(bone)
    if pos and ang then
        ang:RotateAroundAxis(ang:Right(), -126)
        ang:RotateAroundAxis(ang:Forward(), 280)
        local offset = Vector(-4, 0, 13) 

        pos = pos + ang:Forward() * offset.x + ang:Right() * offset.y + ang:Up() * offset.z

        self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
        self:DrawModel()
    else
        self:DrawModel()
    end
end

if SERVER then
    concommand.Add("particleitup", function(ply, cmd, args)
        PrecacheParticleSystem("vj_fireball_idle")

        local tr = ply:GetEyeTrace()
        ParticleEffect("vj_fireball_idle", tr.HitPos, Angle(0, 0, 0), nil)
        
        print("Effet de particule testé à la position : " .. tostring(tr.HitPos))
    end)
end