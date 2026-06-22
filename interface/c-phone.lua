local Phone = { isOpen = false, system = "phone" }

function Phone.open()
    if Phone.isOpen then return end
    local bw, bh = 480, 800
    local browser = Bridge.get(Phone.system)
    if not browser then
        local url = string.format("http://mta/local/%s/interface/phone/panel.html", getResourceName(getThisResource()))
        local map = {
            sms = { server = "core:phone-sms" },
            addContact = { server = "core:phone-add-contact" },
            removeContact = { server = "core:phone-remove-contact" },
            close = "close"
        }
        browser = Bridge.createBrowser(Phone.system, url, bw, bh, map)
        if not browser then
            outputChatBox("#FF4444[-] CEF not supported.", 255, 255, 255, true)
            return
        end
        addEventHandler("onClientBrowserDocumentReady", browser, function(url)
            if url ~= "about:blank" then triggerServerEvent("core:phone-open", localPlayer) end
        end)
    end
    local w, h = guiGetScreenSize()
    Phone.x, Phone.y = (w - bw) / 2, (h - bh) / 2
    guiSetInputMode("no_binds_when_off"); showCursor(true)
    Phone.isOpen = true
    addEventHandler("onClientRender", root, Phone.render)
end

function Phone.close()
    Phone.isOpen = false; showCursor(false); guiSetInputMode("allow_binds")
    removeEventHandler("onClientRender", root, Phone.render)
    Bridge.destroy(Phone.system)
end

function Phone.render()
    local browser = Bridge.get(Phone.system)
    if not browser or not Phone.isOpen then return end
    dxDrawImage(Phone.x, Phone.y, 480, 800, browser, 0, 0, 0, tocolor(255,255,255,255), false)
end

function Phone.toggle()
    if Phone.isOpen then Phone.close() else Phone.open() end
end

addEvent("core:phone-data", true)
addEventHandler("core:phone-data", root, function(data)
    Bridge.update(Bridge.get(Phone.system), data)
end)

addEvent("core:phone-sms-receive", true)
addEventHandler("core:phone-sms-receive", root, function(from, message, ts)
    Bridge.call(Bridge.get(Phone.system), "recvSMS", from, message, ts)
end)

addCommandHandler("phone", Phone.toggle)

addEventHandler("onClientResourceStop", resourceRoot, Bridge.destroyAll)
