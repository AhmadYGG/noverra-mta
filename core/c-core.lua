local Core = { loaded = false }

function Core.initialize()
    if Core.loaded then return end
    Core.loaded = true
    addEventHandler("onClientResourceStart", resourceRoot, function()
        triggerServerEvent("mochi:clientReady", localPlayer)
    end)
    Core.setupHUD()
end

function Core.setupHUD()
    -- Disabled: using c-hud.lua instead (RMLUI + DX fallback)
end

function Core.sendNotification(msg, r, g, b, time)
    r, g, b = r or 255, g or 255, b or 255
    time = time or 4000
    local startTick = getTickCount()
    addEventHandler("onClientRender", root, function()
        local elapsed = getTickCount() - startTick
        if elapsed > time then
            removeEventHandler("onClientRender", root, Core.sendNotification)
            return
        end
        local alpha = 255
        if elapsed > time - 500 then
            alpha = 255 - (elapsed - (time - 500)) / 500 * 255
        end
        if elapsed < 500 then
            alpha = elapsed / 500 * 255
        end
        dxDrawText(msg, 0.3, 0.40, 0.7, 0.45, tocolor(r, g, b, alpha), 1.5, "default-bold", "center", "center")
    end)
end

addEvent("mochi:notification", true)
addEventHandler("mochi:notification", root, function(msg, r, g, b, time)
    Core.sendNotification(msg, r, g, b, time)
end)

addEvent("mochi:client-start", true)
addEventHandler("mochi:client-start", root, Core.initialize)

Core.initialize()
