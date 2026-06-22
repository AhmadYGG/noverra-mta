local Target = { browser = nil, active = false, hitEntity = nil, hitPos = nil, interactions = {}, scanTimer = nil, hasValidTarget = false }

local MAX_RAY_DIST = 4.0
local MAX_HIT_DIST = 5.0
local LABEL_SCAN_DIST = 2.5

TargetInteractions = { _data = {} }

function TargetInteractions.add(element, actionType, label)
    if not isElement(element) then return end
    if not TargetInteractions._data[element] then
        TargetInteractions._data[element] = {}
        addEventHandler("onClientElementDestroy", element, function()
            TargetInteractions._data[element] = nil
        end, false)
    end
    table.insert(TargetInteractions._data[element], { type = actionType, label = label })
end

function TargetInteractions.remove(element)
    TargetInteractions._data[element] = nil
end

function TargetInteractions.clear()
    TargetInteractions._data = {}
end

function TargetInteractions.getFor(element)
    return TargetInteractions._data[element]
end

function TargetInteractions.has(element)
    local entry = TargetInteractions._data[element]
    return entry and #entry > 0
end

local actionMap = {
    interact = { client = "core:target-interact" },
    cancel = { client = "core:target-cancel" },
}

function Target.show()
    if Target.active then return end
    local w, h = guiGetScreenSize()
    local url = string.format("http://mta/local/%s/interface/target/target.html", getResourceName(getThisResource()))
    Target.browser = createBrowser(w, h, true, true)
    if not Target.browser then return end
    addEventHandler("onClientBrowserCreated", Target.browser, function()
        loadBrowserURL(Target.browser, url)
    end, false)
    addEventHandler("onClientBrowserDocumentReady", Target.browser, function(u)
        if u ~= "about:blank" then
            Bridge.inject(Target.browser, actionMap)
            Target:scan()
            Target.scanTimer = setTimer(function() Target:scan() end, 400, 0)
        end
    end)
    Target.active = true
    showCursor(true)
    addEventHandler("onClientRender", root, Target.render)
end

function Target:hide()
    if not Target.active then return end
    Target.active = false
    Target.hitEntity = nil
    Target.hitPos = nil
    Target.interactions = {}
    showCursor(false)
    if Target.scanTimer then killTimer(Target.scanTimer); Target.scanTimer = nil end
    removeEventHandler("onClientRender", root, Target.render)
    if Target.browser and isElement(Target.browser) then
        destroyElement(Target.browser)
    end
    Target.browser = nil
end

function Target.render()
    if Target.browser and Target.active and isElement(Target.browser) then
        if isInputBlocked() then Target:hide(); return end
        local w, h = guiGetScreenSize()
        dxDrawImage(0, 0, w, h, Target.browser, 0, 0, 0, tocolor(255, 255, 255, 255), false)
    end
end

function Target:scan()
    if not Target.browser or not isElement(Target.browser) then Target:hide(); return end
    if isInputBlocked() then Target:hide(); return end

    local camX, camY, camZ, lookX, lookY, lookZ = getCameraMatrix(localPlayer)
    local dx, dy, dz = lookX - camX, lookY - camY, lookZ - camZ
    local len = math.sqrt(dx * dx + dy * dy + dz * dz)
    if len == 0 then return end

    local ex = camX + (dx / len) * MAX_RAY_DIST
    local ey = camY + (dy / len) * MAX_RAY_DIST
    local ez = camZ + (dz / len) * MAX_RAY_DIST

    local hit, hx, hy, hz, hitElement = processLineOfSight(camX, camY, camZ, ex, ey, ez,
        true, true, true, true, true, false, false, localPlayer
    )

    local list = {}
    local hasValid = false
    local primaryLabel = ""

    if hit then
        local px, py, pz = getElementPosition(localPlayer)
        local charDist = getDistanceBetweenPoints3D(px, py, pz, hx, hy, hz)
        if charDist > MAX_HIT_DIST then hit = false end
    end

    if hit then
        Target.hitPos = { hx, hy, hz }

        if hitElement then
            Target.hitEntity = hitElement

            local registered = TargetInteractions.getFor(hitElement)
            if registered then
                hasValid = true
                for _, act in ipairs(registered) do
                    table.insert(list, { type = act.type, ref = hitElement, label = act.label, dist = 0 })
                end
            else
                local eType = getElementType(hitElement)
                if eType == "player" then
                    local name = getPlayerName(hitElement):gsub("_", " ")
                    table.insert(list, { type = "player", ref = hitElement, label = "Talk to " .. name, dist = 0 })
                    hasValid = true
                elseif eType == "vehicle" then
                    local vname = getVehicleName(hitElement)
                    if getVehicleOccupant(hitElement, 0) == nil then
                        table.insert(list, { type = "vehicle_enter", ref = hitElement, label = "Enter " .. vname, dist = 0 })
                    end
                    table.insert(list, { type = "vehicle_check", ref = hitElement, label = "Check " .. vname, dist = 1 })
                    hasValid = true
                elseif eType == "ped" then
                    local pedName = getElementData(hitElement, "name") or "Stranger"
                    table.insert(list, { type = "ped", ref = hitElement, label = "Talk to " .. pedName, dist = 0 })
                    hasValid = true
                elseif eType == "object" then
                    local objName = getElementData(hitElement, "name") or getElementID(hitElement) or "Object"
                    table.insert(list, { type = "object", ref = hitElement, label = "Check " .. objName, dist = 0 })
                    hasValid = true
                end
            end
        else
            Target.hitEntity = nil
        end

        for _, lbl in pairs(HUD_3D and HUD_3D.getLabels() or {}) do
            if lbl.visible then
                local d = getDistanceBetweenPoints3D(hx, hy, hz, lbl.x, lbl.y, lbl.z)
                if d <= LABEL_SCAN_DIST then
                    table.insert(list, { type = "label", ref = lbl, label = lbl.text, dist = d })
                    if not hasValid then hasValid = true end
                end
            end
        end
    else
        Target.hitEntity = nil
        Target.hitPos = nil
    end

    table.sort(list, function(a, b) return a.dist < b.dist end)
    Target.interactions = list
    Target.hasValidTarget = hasValid
    primaryLabel = (#list > 0) and list[1].label or ""

    local display = {}
    for i, v in ipairs(list) do
        display[i] = { index = i, type = v.type, label = v.label }
    end
    Bridge.call(Target.browser, "updateInteractions", display, hasValid, primaryLabel)
end

local function isInputBlocked()
    return isChatBoxInputActive() or isMainMenuActive() or isConsoleActive()
end

addEventHandler("onClientResourceStart", resourceRoot, function()
    bindKey("lalt", "down", function()
        if getElementData(localPlayer, "char:selected") ~= true then return end
        if isInputBlocked() then return end
        Target.show()
    end)
    bindKey("lalt", "up", function()
        Target:hide()
    end)
end)

addEventHandler("onClientResourceStop", resourceRoot, function()
    Target:hide()
    unbindKey("lalt", "down")
    unbindKey("lalt", "up")
end)

addEventHandler("onClientKey", root, function(button, pressed)
    if button == "lalt" then return end
    if Target.active and isInputBlocked() then
        Target:hide()
    end
end)

addEvent("core:target-interact", true)
addEventHandler("core:target-interact", root, function(index)
    local idx = tonumber(index)
    if not idx then return end
    local interaction = Target.interactions[idx]
    if not interaction then return end
    Target:hide()
    local eType = interaction.type
    local ref = interaction.ref

    if eType == "player" then
        local name = getPlayerName(ref):gsub("_", " ")
        setPedAnimation(localPlayer, "ped", "IDLE_chat", -1, true, false, false)
        triggerServerEvent("core:target-player-interact", localPlayer, ref)
        outputChatBox(string.format("Approaching %s...", name), 255, 255, 255, true)

    elseif eType == "vehicle_enter" then
        local seat = getVehicleFreeSeat(ref)
        if seat and seat ~= false then
            local px, py, pz = getElementPosition(localPlayer)
            local vx, vy, vz = getElementPosition(ref)
            if getDistanceBetweenPoints3D(px, py, pz, vx, vy, vz) <= 6 then
                setPedAnimation(localPlayer, "ped", "IDLE_tired", 800, false, false, false)
                setTimer(function()
                    if isElement(ref) and isElement(localPlayer) and not isPedInVehicle(localPlayer) then
                        setPedIntoVehicle(localPlayer, ref, seat)
                    end
                end, 800, 1)
            end
        end

    elseif eType == "vehicle_check" then
        setPedAnimation(localPlayer, "cop_ambient", "Coplook_loop", -1, true, false, false)
        triggerServerEvent("core:target-vehicle-check", localPlayer, ref)

    elseif eType == "ped" then
        local pedName = getElementData(ref, "name") or "Stranger"
        setPedAnimation(localPlayer, "ped", "IDLE_chat", -1, true, false, false)
        triggerServerEvent("core:target-ped-interact", localPlayer, ref)
        outputChatBox(string.format("You greet %s.", pedName), 255, 255, 255, true)

    elseif eType == "object" then
        setPedAnimation(localPlayer, "pickup", "pickup_box", 1500, false, false, false)
        triggerServerEvent("core:target-object-interact", localPlayer, ref)

    elseif eType == "label" then
        setPedAnimation(localPlayer, "cop_ambient", "Coplook_loop", 2000, false, false, false)
        triggerServerEvent("core:target-label-interact", localPlayer, interaction.label)

    else
        triggerServerEvent("core:target-custom-action", localPlayer, eType, interaction.label)
    end
end)

addEvent("core:target-cancel", true)
addEventHandler("core:target-cancel", root, function()
    Target:hide()
end)
