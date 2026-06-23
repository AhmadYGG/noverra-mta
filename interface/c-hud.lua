local voiceActive = false

local JOB_NAMES = {}
for name, id in pairs(JOB_TYPES) do
    JOB_NAMES[id] = name
end

local function fmt(amount)
    if not amount then return "0" end
    local s = tostring(math.floor(tonumber(amount) or 0))
    local r = ""
    while #s > 3 do
        r = "," .. string.sub(s, -3) .. r
        s = string.sub(s, 1, #s - 3)
    end
    return s .. r
end

function renderTopRight()
    local sx, sy = guiGetScreenSize()
    local charId = getElementData(localPlayer, "char:id")
    if not charId then return end

    local cash = getElementData(localPlayer, "char:cash") or 0
    local bank = getElementData(localPlayer, "char:bank") or 0
    local charName = getElementData(localPlayer, "char:full_name") or ""
    local pid = charId
    local jobId = getElementData(localPlayer, "char:job") or 0
    local jobName = JOB_NAMES[jobId] or ""

    local cx, cy = sx * 0.68, sy * 0.032
    local cw = sx * 0.32
    dxDrawText(charName .. "  #" .. pid, cx, cy, cx + cw, cy + sy * 0.035, tocolor(255, 255, 255, 240), 1.0, "default-bold", "right", "center")
    if jobName ~= "" then
        dxDrawText(jobName, cx, cy + sy * 0.035, cx + cw, cy + sy * 0.060, tocolor(160, 180, 220, 200), 0.7, "default-bold", "right", "center")
    end
    dxDrawText("$" .. fmt(cash), cx, cy + sy * 0.055, cx + cw, cy + sy * 0.088, tocolor(102, 187, 106, 230), 1.3, "default-bold", "right", "center")
    dxDrawText("BANK $" .. fmt(bank), cx, cy + sy * 0.088, cx + cw, cy + sy * 0.120, tocolor(66, 165, 245, 210), 0.9, "default-bold", "right", "center")
end

function renderStatusCircles()
    local sx, sy = guiGetScreenSize()
    local charId = getElementData(localPlayer, "char:id")
    if not charId then return end

    local hp = getElementHealth(localPlayer)
    local armor = getPedArmor(localPlayer)
    local hunger = getElementData(localPlayer, "char:hunger") or 100
    local thirst = getElementData(localPlayer, "char:thirst") or 100

    local ringR = 30 * (sx / 1920)
    local ringW = 5 * (sx / 1920)
    local gap = 14 * (sx / 1920)
    local totalW = 4 * ringR * 2 + 3 * gap
    local cx = sx * 0.5 - totalW / 2 + ringR
    local cy = sy * 0.90
    local rings = {
        { hp, tocolor(220, 40, 40, 255) },
        { armor, tocolor(220, 220, 230, 255) },
        { hunger, tocolor(60, 190, 60, 255) },
        { thirst, tocolor(50, 140, 230, 255) },
    }

    -- Background
    local pad = 10 * (sx / 1920)
    local bgx = cx - ringR - pad
    local bgy = cy - ringR - pad
    local bgw = totalW + pad * 2
    local bgh = ringR * 2 + ringR * 0.5 + pad * 2
    dxDrawRectangle(bgx, bgy, bgw, bgh, tocolor(0, 0, 0, 140))

    for i, ring in ipairs(rings) do
        local x = cx + (i - 1) * (ringR * 2 + gap)
        local pct = math.min(1, math.max(0, ring[1] / 100))

        dxDrawCircle(x, cy, ringR, 0, 360, tocolor(30, 35, 55, 180), tocolor(30, 35, 55, 180), 48, false)
        if pct > 0 then
            local startAngle = 270
            local endAngle = startAngle + (360 * pct)
            dxDrawCircle(x, cy, ringR, startAngle, endAngle, ring[2], ring[2], 48, false)
        end
        dxDrawCircle(x, cy, ringR - ringW, 0, 360, tocolor(18, 22, 34, 255), tocolor(18, 22, 34, 255), 48, false)

        dxDrawText(math.floor(ring[1]), x - ringR + 4, cy + ringR + 2, x + ringR - 4, cy + ringR + ringR * 0.5, tocolor(255, 255, 255, 180), 0.45, "default-bold", "center", "center")
    end
end

function renderSpeedometer()
    local sx, sy = guiGetScreenSize()
    local veh = getPedOccupiedVehicle(localPlayer)
    if not veh then return end
    local vx, vy, vz = getElementVelocity(veh)
    local speed = math.floor(math.sqrt(vx^2 + vy^2 + vz^2) * 180 + 0.5)
    local maxSpeed = 240

    local cx, cy = sx * 0.86, sy * 0.78
    local R = 65 * (sx / 1920)
    local minAngle = 180
    local maxAngle = 360
    local needleAngle = minAngle + (math.min(speed, maxSpeed) / maxSpeed) * (maxAngle - minAngle)

    -- Outer ring
    dxDrawCircle(cx, cy, R, minAngle, maxAngle, tocolor(30, 35, 55, 180), tocolor(30, 35, 55, 180), 64, false)
    dxDrawCircle(cx, cy, R - 3, minAngle, maxAngle, tocolor(50, 55, 75, 100), tocolor(50, 55, 75, 100), 64, false)

    -- Tick marks & numbers (every 40 km/h)
    for kmh = 0, maxSpeed, 40 do
        local a = minAngle + (kmh / maxSpeed) * (maxAngle - minAngle)
        local rad = a * math.pi / 180
        local x1 = cx + math.cos(rad) * (R - 4)
        local y1 = cy + math.sin(rad) * (R - 4)
        local x2 = cx + math.cos(rad) * (R - 14)
        local y2 = cy + math.sin(rad) * (R - 14)
        dxDrawLine(x1, y1, x2, y2, tocolor(180, 190, 210, 200), 2)

        -- Number outside
        local nx = cx + math.cos(rad) * (R + 14)
        local ny = cy + math.sin(rad) * (R + 14)
        dxDrawText(kmh, nx - 14, ny - 8, nx + 14, ny + 8, tocolor(180, 190, 210, 200), 0.5, "default-bold", "center", "center")
    end

    -- Small tick marks (every 10 km/h)
    for kmh = 0, maxSpeed, 10 do
        if kmh % 40 ~= 0 then
            local a = minAngle + (kmh / maxSpeed) * (maxAngle - minAngle)
            local rad = a * math.pi / 180
            local x1 = cx + math.cos(rad) * (R - 4)
            local y1 = cy + math.sin(rad) * (R - 4)
            local x2 = cx + math.cos(rad) * (R - 10)
            local y2 = cy + math.sin(rad) * (R - 10)
            dxDrawLine(x1, y1, x2, y2, tocolor(130, 140, 160, 150), 1)
        end
    end

    -- Needle
    local rad = needleAngle * math.pi / 180
    local nx = cx + math.cos(rad) * (R - 18)
    local ny = cy + math.sin(rad) * (R - 18)
    dxDrawLine(cx, cy, nx, ny, tocolor(220, 50, 50, 230), 3)

    -- Center cap
    dxDrawCircle(cx, cy, 8, 0, 360, tocolor(40, 45, 65, 220), tocolor(40, 45, 65, 220), 16, false)
    dxDrawCircle(cx, cy, 4, 0, 360, tocolor(200, 50, 50, 230), tocolor(200, 50, 50, 230), 12, false)

    -- Digital speed
    dxDrawText(speed, cx - 18, cy - 14, cx + 18, cy + 10, tocolor(255, 255, 255, 240), 1.1, "default-bold", "center", "center")
    dxDrawText("KM/H", cx - 20, cy + 8, cx + 20, cy + 22, tocolor(160, 170, 190, 180), 0.5, "default-bold", "center", "center")

    -- Fuel bar
    local fuel = getElementData(veh, "vehicle:fuel") or 100
    local fuelPct = fuel / 100
    local fuelColor = fuelPct > 0.3 and tocolor(60, 190, 60, 230) or tocolor(220, 50, 50, 230)
    local fbX, fbY = cx - 40, cy + 32
    local fbW, fbH = 80, 6
    dxDrawRectangle(fbX, fbY, fbW, fbH, tocolor(30, 35, 55, 180))
    dxDrawRectangle(fbX, fbY, fbW * fuelPct, fbH, fuelColor)
    dxDrawText("FUEL " .. math.floor(fuel), fbX, fbY + fbH, fbX + fbW, fbY + fbH + 14, tocolor(160, 170, 190, 180), 0.4, "default-bold", "center", "top")
end

function renderVoice()
    if not voiceActive then return end
    local sx, sy = guiGetScreenSize()
    local vw, vh = 100 * (sx / 1920), 22 * (sy / 1080)
    local vx = sx * 0.5 - vw / 2
    local vy = sy * 0.95 + 9
    dxDrawRectangle(vx, vy, vw, vh, tocolor(220, 140, 30, 220))
    dxDrawText("TALKING", vx, vy, vx + vw, vy + vh, tocolor(255, 255, 255, 255), 0.6, "default-bold", "center", "center")
end

function render()
    setPlayerMoney(0, false)
    showPlayerHudComponent("ammo", false)
    showPlayerHudComponent("weapon", false)
    showPlayerHudComponent("health", false)
    showPlayerHudComponent("breath", false)
    showPlayerHudComponent("armor", false)
    showPlayerHudComponent("money", false)
    showPlayerHudComponent("wanted", false)
    showPlayerHudComponent("clock", false)
    showPlayerHudComponent("vehicle_name", false)
    showPlayerHudComponent("area_name", false)
    showPlayerHudComponent("radio", false)
    showPlayerHudComponent("crosshair", false)
    local inVehicle = getPedOccupiedVehicle(localPlayer) ~= nil
    showPlayerHudComponent("radar", inVehicle)
    renderTopRight()
    renderStatusCircles()
    renderSpeedometer()
    renderVoice()
end

addEventHandler("onClientPlayerVoiceStart", root, function(player)
    if player == localPlayer then voiceActive = true end
end)
addEventHandler("onClientPlayerVoiceStop", root, function(player)
    if player == localPlayer then voiceActive = false end
end)

local fullRed = false
local radarCover = nil
local radarCoverDone = false

function createRadarCover()
    local sx, sy = guiGetScreenSize()
    local rt = dxCreateRenderTarget(1, 1, true)
    if not rt then return end
    dxSetRenderTarget(rt, true)
    dxDrawRectangle(0, 0, 1, 1, tocolor(0, 0, 0, 255))
    dxSetRenderTarget(rt, false)
    radarCover = guiCreateStaticImage(0, sy * 0.6, sx * 0.3, sy * 0.4, rt, false)
    radarCoverDone = true
end

function updateRadarCover()
    if not radarCoverDone then
        createRadarCover()
    end
    local show = not getPedOccupiedVehicle(localPlayer)
    if radarCover then
        guiSetVisible(radarCover, show)
    end
end

function redTest()
    if fullRed then
        local sx, sy = guiGetScreenSize()
        dxDrawRectangle(0, 0, sx, sy, tocolor(255, 0, 0, 255))
    end
end

addEventHandler("onClientResourceStart", resourceRoot, function()
    addEventHandler("onClientRender", root, render)
    addEventHandler("onClientPostRender", root, function()
        local inv = getPedOccupiedVehicle(localPlayer) ~= nil
        showPlayerHudComponent("radar", inv)
        updateRadarCover()
    end)
    bindKey("F9", "down", function()
        fullRed = not fullRed
    end)
    addCommandHandler("testradar", function()
        local radar = isPlayerHudComponentVisible("radar")
        local inv = getPedOccupiedVehicle(localPlayer) ~= nil
        outputChatBox("Radar visible: " .. tostring(radar) .. " | InVehicle: " .. tostring(inv) .. " | Cover exists: " .. tostring(radarCover ~= nil), 255, 255, 255)
    end)
end)

addEventHandler("onClientResourceStop", resourceRoot, function()
    removeEventHandler("onClientRender", root, render)
    if radarCover then
        destroyElement(radarCover)
        radarCover = nil
    end
end)
