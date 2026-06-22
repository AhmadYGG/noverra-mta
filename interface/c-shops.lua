local Shop = { isOpen = false, system = "shops", currentCat = "all" }

function Shop.open(cat)
    if Shop.isOpen then Shop.close(); return end
    Shop.currentCat = cat or "all"
    local bw, bh = 960, 700
    local browser = Bridge.get(Shop.system)
    if not browser then
        local url = string.format("http://mta/local/%s/interface/shops/panel.html", getResourceName(getThisResource()))
        local map = {
            buy = { server = "core:shop-buy" },
            close = "close"
        }
        browser = Bridge.createBrowser(Shop.system, url, bw, bh, map)
        if not browser then
            outputChatBox("#FF4444[-] CEF not supported.", 255, 255, 255, true)
            return
        end
        addEventHandler("onClientBrowserDocumentReady", browser, function(url)
            if url ~= "about:blank" then triggerServerEvent("core:shop-items", localPlayer, Shop.currentCat) end
        end)
    end
    local w, h = guiGetScreenSize()
    Shop.x, Shop.y = (w - bw) / 2, (h - bh) / 2
    guiSetInputMode("no_binds_when_off"); showCursor(true)
    Shop.isOpen = true
    addEventHandler("onClientRender", root, Shop.render)
    if cat == "clothing" and isElement(localPlayer) and getElementData(localPlayer, "char:selected") then
        Camera:orbit(localPlayer, 210, 3.5, 1.0, 1000)
    end
end

function Shop.close()
    Shop.isOpen = false; showCursor(false); guiSetInputMode("allow_binds")
    removeEventHandler("onClientRender", root, Shop.render)
    Bridge.destroy(Shop.system)
    Camera:restore(300)
end

function Shop.render()
    local browser = Bridge.get(Shop.system)
    if not browser or not Shop.isOpen then return end
    dxDrawImage(Shop.x, Shop.y, 960, 700, browser, 0, 0, 0, tocolor(255,255,255,255), false)
end

addEvent("core:shop-items-data", true)
addEventHandler("core:shop-items-data", root, function(items)
    Bridge.call(Bridge.get(Shop.system), "showItems", items)
end)

addCommandHandler("shop", function() Shop.open("all") end)
addCommandHandler("clothing", function() Shop.open("clothing") end)
addCommandHandler("vehicleshop", function() Shop.open("vehicle") end)

addEventHandler("onClientResourceStop", resourceRoot, Bridge.destroyAll)
