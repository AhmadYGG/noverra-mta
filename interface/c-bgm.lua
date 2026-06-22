local BGM = { system = "bgm", browser = nil, shown = false }

local BGM_WIDTH = 200
local BGM_HEIGHT = 100

function BGM.create()
    if BGM.browser then return end
    local url = string.format("http://mta/local/%s/interface/bgm/bgm.html", getResourceName(getThisResource()))
    BGM.browser = createBrowser(BGM_WIDTH, BGM_HEIGHT, true, true)
    if not BGM.browser then return end
    addEventHandler("onClientBrowserCreated", BGM.browser, function()
        loadBrowserURL(BGM.browser, url)
    end, false)
    addEventHandler("onClientBrowserDocumentReady", BGM.browser, function()
        local v = getElementData(localPlayer, "bgm:volume")
        if v then
            executeBrowserJavascript(BGM.browser, string.format("window.setVolume && window.setVolume(%d)", v))
        end
    end)
    BGM.shown = true
    addEventHandler("onClientRender", root, BGM.render)
end

function BGM.render()
    if not BGM.browser or not isElement(BGM.browser) or not BGM.shown then return end
    local w, h = guiGetScreenSize()
    dxDrawImage(0, h - BGM_HEIGHT, BGM_WIDTH, BGM_HEIGHT, BGM.browser, 0, 0, 0, tocolor(255, 255, 255, 255), false)
end

function BGM.setVolume(val)
    if BGM.browser and isElement(BGM.browser) then
        executeBrowserJavascript(BGM.browser, string.format("window.setVolume && window.setVolume(%d)", val))
    end
    setElementData(localPlayer, "bgm:volume", val)
end

function BGM.toggle()
    BGM.shown = not BGM.shown
    if not BGM.shown then
        removeEventHandler("onClientRender", root, BGM.render)
    else
        addEventHandler("onClientRender", root, BGM.render)
    end
end

function BGM.destroy()
    BGM.shown = false
    removeEventHandler("onClientRender", root, BGM.render)
    if BGM.browser and isElement(BGM.browser) then
        destroyElement(BGM.browser)
    end
    BGM.browser = nil
end

addEventHandler("onClientResourceStart", resourceRoot, function()
    BGM.create()
end)

addEventHandler("onClientResourceStop", resourceRoot, function()
    BGM.destroy()
end)

addEvent("core:bgm-volume", true)
addEventHandler("core:bgm-volume", root, function(val)
    setElementData(localPlayer, "bgm:volume", val)
end)

bindKey("F3", "down", function()
    BGM.toggle()
    outputChatBox("#2a7de1[BGM] #ffffff" .. (BGM.shown and "Player visible" or "Player hidden"), 255, 255, 255, true)
end)