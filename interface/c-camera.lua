local Camera = { active = false, timer = nil, progress = 0 }

local function easeInOutCubic(t)
    if t < 0.5 then return 4 * t * t * t end
    return 1 - math.pow(-2 * t + 2, 3) / 2
end

function Camera:lerpVec(a, b, t)
    return a + (b - a) * t
end

function Camera:stop()
    self.active = false
    if self.timer then killTimer(self.timer); self.timer = nil end
    self.progress = 0
end

function Camera:pointAt(entity, ox, oy, oz, lookAtZ, duration)
    if not isElement(entity) then return end
    self:stop()
    local ex, ey, ez = getElementPosition(entity)
    local tx, ty, tz = ex + ox, ey + oy, ez + oz
    local lx, ly, lz = ex, ey, ez + (lookAtZ or 0.5)
    local cmx, cmy, cmz, clx, cly, clz = getCameraMatrix()
    self.startPos = { cmx, cmy, cmz }
    self.startLook = { clx, cly, clz }
    self.endPos = { tx, ty, tz }
    self.endLook = { lx, ly, lz }
    self.duration = duration or 1200
    self.progress = 0
    self.active = true
    self.timer = setTimer(function() self:update() end, 16, 0)
    return self
end

function Camera:orbit(entity, angle, dist, heightOffset, duration)
    if not isElement(entity) then return end
    self:stop()
    local ex, ey, ez = getElementPosition(entity)
    local rad = math.rad(angle)
    local tx = ex + dist * math.sin(rad)
    local ty = ey + dist * math.cos(rad)
    local tz = ez + (heightOffset or 1.2)
    local cmx, cmy, cmz, clx, cly, clz = getCameraMatrix()
    self.startPos = { cmx, cmy, cmz }
    self.startLook = { clx, cly, clz }
    self.endPos = { tx, ty, tz }
    self.endLook = { ex, ey, ez + 0.5 }
    self.duration = duration or 1200
    self.progress = 0
    self.active = true
    self.timer = setTimer(function() self:update() end, 16, 0)
    return self
end

function Camera:update()
    if not self.active then return end
    self.progress = self.progress + (16 / self.duration)
    if self.progress >= 1 then
        self.progress = 1
        self.active = false
        if self.timer then killTimer(self.timer); self.timer = nil end
        setCameraMatrix(
            self.endPos[1], self.endPos[2], self.endPos[3],
            self.endLook[1], self.endLook[2], self.endLook[3]
        )
        return
    end
    local t = easeInOutCubic(self.progress)
    setCameraMatrix(
        self:lerpVec(self.startPos[1], self.endPos[1], t),
        self:lerpVec(self.startPos[2], self.endPos[2], t),
        self:lerpVec(self.startPos[3], self.endPos[3], t),
        self:lerpVec(self.startLook[1], self.endLook[1], t),
        self:lerpVec(self.startLook[2], self.endLook[2], t),
        self:lerpVec(self.startLook[3], self.endLook[3], t)
    )
end

function Camera:restore(duration)
    if not self.active then setCameraTarget(localPlayer); return end
    self:stop()
    fadeCamera(localPlayer, false, (duration or 400) / 1000)
    setTimer(function()
        if isElement(localPlayer) then
            setCameraTarget(localPlayer)
            fadeCamera(localPlayer, true, 0.3)
        end
    end, (duration or 400), 1)
end

function Camera:isBusy()
    return self.active
end

function Camera:reset()
    self:stop()
    setCameraTarget(localPlayer)
end

function Camera:getPositionBehind(entity, dist, heightOffset)
    local x, y, z = getElementPosition(entity)
    local _, _, rz = getElementRotation(entity)
    local rad = math.rad(rz)
    local bx = x - dist * math.sin(rad)
    local by = y - dist * math.cos(rad)
    return bx, by, z + (heightOffset or 1.5)
end
