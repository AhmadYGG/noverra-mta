local Gacha = { isOpen = false, system = "gacha" }

function Gacha.open()
    if Gacha.isOpen then return end
    local bw, bh = 800, 700
    local browser = Bridge.get(Gacha.system)
    if not browser then
        local url = string.format("http://mta/local/%s/interface/gacha/panel.html", getResourceName(getThisResource()))
        local map = {
            spin = { server = "core:gacha-spin" },
            history = { server = "core:gacha-history" },
            close = "close"
        }
        browser = Bridge.createBrowser(Gacha.system, url, bw, bh, map)
        if not browser then
            outputChatBox("#FF4444[-] CEF not supported.", 255, 255, 255, true)
            return
        end
    end
    local w, h = guiGetScreenSize()
    Gacha.x, Gacha.y = (w - bw) / 2, (h - bh) / 2
    guiSetInputMode("no_binds_when_off"); showCursor(true)
    Gacha.isOpen = true
    addEventHandler("onClientRender", root, Gacha.render)
end

function Gacha.close()
    Gacha.isOpen = false; showCursor(false); guiSetInputMode("allow_binds")
    removeEventHandler("onClientRender", root, Gacha.render)
    Bridge.destroy(Gacha.system)
end

function Gacha.render()
    local browser = Bridge.get(Gacha.system)
    if not browser or not Gacha.isOpen then return end
    dxDrawImage(Gacha.x, Gacha.y, 800, 700, browser, 0, 0, 0, tocolor(255,255,255,255), false)
end

function Gacha.toggle()
    if Gacha.isOpen then Gacha.close() else Gacha.open() end
end

addEvent("core:gacha-result", true)
addEventHandler("core:gacha-result", root, function(data)
    Bridge.call(Bridge.get(Gacha.system), "showResult", data)
end)

addEvent("core:gacha-history-data", true)
addEventHandler("core:gacha-history-data", root, function(history)
    Bridge.call(Bridge.get(Gacha.system), "showHistory", history)
end)

addCommandHandler("gacha", Gacha.toggle)
addCommandHandler("casino", Gacha.toggle)

addEventHandler("onClientResourceStop", resourceRoot, Bridge.destroyAll)
