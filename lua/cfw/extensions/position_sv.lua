local CLASS     = CFW.Classes.Contraption
local VEC_0     = Vector(0, 0, 0)

function CLASS:GetPos()
    -- TODO: Optimize this

    local pos = VEC_0

    for ent in pairs(self.ents) do
        pos = pos + ent:GetPos()
    end

    return pos / self.count
end

do -- AABB
    local HUGE   = math.huge
    local abs    = math.abs
    local middle = Vector()

    local ENTITY = FindMetaTable("Entity")
    local ANGLE  = FindMetaTable("Angle")
    local VECTOR = FindMetaTable("Vector")

    local ENTITY_GetAngles              = ENTITY.GetAngles
    local ENTITY_GetCollisionBounds     = ENTITY.GetCollisionBounds
    local ENTITY_LocalToWorld           = ENTITY.LocalToWorld
    local ANGLE_Forward                 = ANGLE.Forward
    local ANGLE_Right                   = ANGLE.Right
    local ANGLE_Up                      = ANGLE.Up
    local VECTOR_Unpack                 = VECTOR.Unpack
    local VECTOR_SetUnpacked            = VECTOR.SetUnpacked

    function CLASS:GetAABB(filter)
        local minX, minY, minZ = HUGE, HUGE, HUGE
        local maxX, maxY, maxZ = -HUGE, -HUGE, -HUGE

        for ent in pairs(self.ents) do
            if filter and not filter(ent) then continue end
            local obbMins, obbMaxs = ENTITY_GetCollisionBounds(ent)
            local x1, y1, z1 = VECTOR_Unpack(obbMins)
            local x2, y2, z2 = VECTOR_Unpack(obbMaxs)

            VECTOR_SetUnpacked(middle, (x1 + x2) * 0.5, (y1 + y2) * 0.5, (z1 + z2) * 0.5)

            local x, y, z = VECTOR_Unpack(ENTITY_LocalToWorld(ent, middle))
            local halfX, halfY, halfZ = (x2 - x1) * 0.5, (y2 - y1) * 0.5, (z2 - z1) * 0.5

            local ang = ENTITY_GetAngles(ent)
            local fx, fy, fz = VECTOR_Unpack(ANGLE_Forward(ang))
            local rx, ry, rz = VECTOR_Unpack(ANGLE_Right(ang))
            local ux, uy, uz = VECTOR_Unpack(ANGLE_Up(ang))

            -- How far the rotated box reaches along each world axis
            local extX = abs(fx) * halfX + abs(rx) * halfY + abs(ux) * halfZ
            local extY = abs(fy) * halfX + abs(ry) * halfY + abs(uy) * halfZ
            local extZ = abs(fz) * halfX + abs(rz) * halfY + abs(uz) * halfZ

            if x - extX < minX then minX = x - extX end
            if y - extY < minY then minY = y - extY end
            if z - extZ < minZ then minZ = z - extZ end
            if x + extX > maxX then maxX = x + extX end
            if y + extY > maxY then maxY = y + extY end
            if z + extZ > maxZ then maxZ = z + extZ end
        end

        local mins, maxs = Vector(minX, minY, minZ), Vector(maxX, maxY, maxZ)
        local center = (mins + maxs) * 0.5

        -- debugoverlay.Cross(mins, 12, 0.1, Color(255, 0, 0), true)
        -- debugoverlay.Cross(maxs, 12, 0.1, Color(0, 255, 0), true)
        -- debugoverlay.Box(center, mins - center, maxs - center, 0.1, self.color)

        return mins, maxs, center
    end
end