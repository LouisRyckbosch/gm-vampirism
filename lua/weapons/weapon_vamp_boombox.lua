AddCSLuaFile()

SWEP.Base        = "weapon_base"
SWEP.PrintName   = "Boom Box"
SWEP.Author      = "Vampirism"
SWEP.Instructions= "Stylish shoulder music (effects WIP)."
SWEP.Category    = "Vampirism"
SWEP.Spawnable   = false
SWEP.AdminOnly   = false

SWEP.DrawOwner   = true 
SWEP.WorldModel  = "models/custom/boombox.mdl"
SWEP.ViewModel   = ""
SWEP.UseHands    = false
SWEP.HoldType    = "slam" 

SWEP.Primary.Automatic = false
SWEP.Primary.Ammo      = "none"
SWEP.Primary.ClipSize  = -1
SWEP.Primary.DefaultClip = -1

SWEP.Secondary = SWEP.Primary

function SWEP:Initialize()
    print("[VAMP] Initializing Boombox SWEP")
    self:SetHoldType("slam")
end

function SWEP:Deploy()
    if IsValid(self:GetOwner()) then
        self:GetOwner():DrawViewModel(false)
    end
    return true
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end

function SWEP:CalcView(ply, origin, angles, fov)
    if ply:GetViewEntity() != ply then return end 

    print("[VAMP] CalcView called for Boombox SWEP")
    local view = {}
    view.origin = origin
    view.angles = angles
    view.fov = fov

    local back_offset = 12
    local side_offset = 6
    local up_offset = -1

    view.origin = view.origin - view.angles:Forward() * back_offset
    view.origin = view.origin + view.angles:Right() * side_offset
    view.origin = view.origin + view.angles:Up() * up_offset

    return view
end

function SWEP:PostDrawViewModel(vm)
    self:DrawWorldModel()
end

function SWEP:DrawWorldModel()
    local owner = self:GetOwner()
    if not IsValid(owner) then self:DrawModel(); return end
    local bone = owner:LookupBone("ValveBiped.Bip01_R_Clavicle")
    if not bone then self:DrawModel(); return end

    local pos, ang = owner:GetBonePosition(bone)
    if pos and ang then
        ang:RotateAroundAxis(ang:Up(), 90)
        ang:RotateAroundAxis(ang:Forward(), 180)
        local offset = Vector(4, -5, 2) 

        pos = pos + ang:Forward() * offset.x + ang:Right() * offset.y + ang:Up() * offset.z

        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)
        render.MaterialOverride(nil)

        self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
        self:DrawModel()
    else
        self:DrawModel()
    end
end
