local Chat = { system = "chat", browser = nil }

function Chat.init()
    if Chat.browser then return end
    local cw, ch = 800, 300
    Chat.browser = createBrowser(cw, ch, true, true)
    if not Chat.browser then return end
    addEventHandler("onClientBrowserCreated", Chat.browser, function()
        local url = string.format("http://mta/local/%s/interface/chat/panel.html", getResourceName(getThisResource()))
        loadBrowserURL(Chat.browser, url)
    end, false)
    addEventHandler("onClientRender", root, Chat.render)
end

function Chat.render()
    if Chat.browser and isElement(Chat.browser) then
        local sx, sy = guiGetScreenSize()
        local cw, ch = sx * 0.42, sy * 0.27
        dxDrawImage(0, sy - ch, cw, ch, Chat.browser, 0, 0, 0, tocolor(255,255,255,255), false)
    end
end

addEvent("mochi:chat-cef", true)
addEventHandler("mochi:chat-cef", root, function(text, r, g, b)
    if not Chat.browser or not isElement(Chat.browser) then return end
    executeBrowserJavascript(Chat.browser,
        string.format("window.addChatMessage('%s',%d,%d,%d)",
            text:gsub("\\", "\\\\"):gsub("'", "\\'"):gsub("\n", "\\n"),
            r or 255, g or 255, b or 255
        )
    )
end)

addEventHandler("onClientResourceStart", resourceRoot, Chat.init)

addEventHandler("onClientResourceStop", resourceRoot, function()
    if Chat.browser and isElement(Chat.browser) then destroyElement(Chat.browser) end
    Chat.browser = nil
end)