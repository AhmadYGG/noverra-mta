local Loading = { system = "loading", browser = nil, shown = false, dlTimer = nil }

local LOADING_STATES = {
    { text = "Downloading assets...", pct = 8 },
    { text = "Verifying files...", pct = 15 },
    { text = "Initializing systems...", pct = 25 },
    { text = "Establishing connection...", pct = 40 },
    { text = "Preparing world...", pct = 55 },
    { text = "Verifying resources...", pct = 68 },
    { text = "Loading character data...", pct = 80 },
    { text = "Almost ready...", pct = 95 }
}

function Loading.show()
    if Loading.shown then return end
    local w, h = guiGetScreenSize()
    local url = string.format("http://mta/local/%s/interface/loading/loading.html", getResourceName(getThisResource()))
    Loading.browser = createBrowser(w, h, true, true)
    if not Loading.browser then return end
    addEventHandler("onClientBrowserCreated", Loading.browser, function()
        loadBrowserURL(Loading.browser, url)
    end, false)
    Loading.shown = true
    addEventHandler("onClientRender", root, Loading.render)
    Loading:runProgress()
end

function Loading:hide()
    if not Loading.shown then return end
    if Loading.dlTimer then killTimer(Loading.dlTimer); Loading.dlTimer = nil end
    if Loading.browser then
        executeBrowserJavascript(Loading.browser, "window.fadeOut && window.fadeOut()")
        setTimer(function()
            Loading._destroy()
        end, 800, 1)
    else
        Loading._destroy()
    end
end

function Loading._destroy()
    Loading.shown = false
    if Loading.dlTimer then killTimer(Loading.dlTimer); Loading.dlTimer = nil end
    removeEventHandler("onClientRender", root, Loading.render)
    if Loading.browser and isElement(Loading.browser) then
        destroyElement(Loading.browser)
    end
    Loading.browser = nil
end

function Loading.render()
    if Loading.browser and Loading.shown then
        local w, h = guiGetScreenSize()
        dxDrawImage(0, 0, w, h, Loading.browser, 0, 0, 0, tocolor(255, 255, 255, 255), false)
    end
end

function Loading:runProgress()
    local idx = 1
    local dlStep = 0
    local dlMax = 6
    local function tick()
        if not Loading.browser or not isElement(Loading.browser) then return end
        if dlStep < dlMax then
            local dlPct = 2 + dlStep * 2
            local rate = getTransferRate()
            local rateText = rate and rate > 0 and string.format(" (%.1f MB/s)", rate / 1048576) or ""
            executeBrowserJavascript(Loading.browser, string.format("window.setProgress && window.setProgress(%d, 'Downloading assets%s')", dlPct, rateText))
            dlStep = dlStep + 1
            return
        end
        if idx > #LOADING_STATES then
            executeBrowserJavascript(Loading.browser, "window.setProgress && window.setProgress(100, 'Welcome')")
            return
        end
        local s = LOADING_STATES[idx]
        executeBrowserJavascript(Loading.browser, string.format("window.setProgress && window.setProgress(%d, '%s')", s.pct, s.text:gsub("'", "\\'")))
        idx = idx + 1
    end
    tick()
    Loading.dlTimer = setTimer(tick, 800, dlMax + #LOADING_STATES)
end

addEventHandler("onClientResourceStart", resourceRoot, function()
    if getElementData(localPlayer, "char:selected") == true then return end
    Loading.show()
end)

addEvent("core:loading-complete", true)
addEventHandler("core:loading-complete", root, function()
    Loading:hide()
end)

addEventHandler("onClientElementDataChange", root, function(pn, key)
    if pn ~= localPlayer then return end
    if key == "logged_in" and getElementData(localPlayer, "logged_in") == true then
        if Loading.browser and isElement(Loading.browser) then
            executeBrowserJavascript(Loading.browser, "window.setProgress && window.setProgress(25, 'Authenticated')")
        end
    end
end)

addEventHandler("onClientResourceStop", resourceRoot, function()
    Loading._destroy()
end)