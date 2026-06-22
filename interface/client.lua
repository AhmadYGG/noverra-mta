local GUI = {}
local activeWindow = nil
local authWindows = {}

function GUI.destroyAll()
    if activeWindow and isElement(activeWindow) then destroyElement(activeWindow) end
    activeWindow = nil
    showCursor(false)
    guiSetInputEnabled(false)
end

--- Login Window
function GUI.showLogin()
    GUI.destroyAll()
    local w = guiCreateWindow(0.35, 0.30, 0.30, 0.28, "Core Server - Login", true)
    guiWindowSetMovable(w, false); guiWindowSetSizable(w, false)
    guiCreateLabel(0.10, 0.15, 0.35, 0.08, "Username:", true, w)
    local uf = guiCreateEdit(0.45, 0.15, 0.45, 0.08, "", true, w)
    guiCreateLabel(0.10, 0.30, 0.35, 0.08, "Password:", true, w)
    local pf = guiCreateEdit(0.45, 0.30, 0.45, 0.08, "", true, w)
    guiEditSetMasked(pf, true)
    local lb = guiCreateButton(0.10, 0.58, 0.35, 0.15, "Login", true, w)
    local rb = guiCreateButton(0.55, 0.58, 0.35, 0.15, "Register", true, w)
    addEventHandler("onClientGUIClick", lb, function()
        local u, p = guiGetText(uf), guiGetText(pf)
        if u == "" or p == "" then outputChatBox("#FF4444[-] Fill all fields.", 255, 255, 255, true) return end
        triggerServerEvent("core:login", localPlayer, u, p)
    end, false)
    addEventHandler("onClientGUIClick", rb, function()
        GUI.destroyAll()
        GUI.showRegister()
    end, false)
    activeWindow = w
    showCursor(true); guiSetInputEnabled(true)
end

--- Register Window
function GUI.showRegister()
    GUI.destroyAll()
    local w = guiCreateWindow(0.35, 0.25, 0.30, 0.35, "Core Server - Register", true)
    guiWindowSetMovable(w, false); guiWindowSetSizable(w, false)
    guiCreateLabel(0.10, 0.10, 0.35, 0.07, "Username:", true, w)
    local uf = guiCreateEdit(0.45, 0.10, 0.45, 0.07, "", true, w)
    guiCreateLabel(0.10, 0.22, 0.35, 0.07, "Password:", true, w)
    local pf = guiCreateEdit(0.45, 0.22, 0.45, 0.07, "", true, w)
    guiEditSetMasked(pf, true)
    guiCreateLabel(0.10, 0.34, 0.35, 0.07, "Email:", true, w)
    local ef = guiCreateEdit(0.45, 0.34, 0.45, 0.07, "", true, w)
    local rb = guiCreateButton(0.10, 0.60, 0.35, 0.12, "Register", true, w)
    local bb = guiCreateButton(0.55, 0.60, 0.35, 0.12, "Back", true, w)
    addEventHandler("onClientGUIClick", rb, function()
        local u, p, e = guiGetText(uf), guiGetText(pf), guiGetText(ef)
        if u == "" or p == "" then outputChatBox("#FF4444[-] Fill required fields.", 255, 255, 255, true) return end
        triggerServerEvent("core:register", localPlayer, u, p, e)
    end, false)
    addEventHandler("onClientGUIClick", bb, function()
        GUI.destroyAll()
        GUI.showLogin()
    end, false)
    activeWindow = w
    showCursor(true); guiSetInputEnabled(true)
end

--- Character Selector
function GUI.showCharSelect(chars, maxChars)
    GUI.destroyAll()
    local w = guiCreateWindow(0.30, 0.20, 0.40, 0.50, "Core Server - Select Character", true)
    guiWindowSetMovable(w, false); guiWindowSetSizable(w, false)
    local grid = guiCreateGridList(0.05, 0.08, 0.90, 0.50, true, w)
    local col = guiGridListAddColumn(grid, "Name", 0.50)
    guiGridListAddColumn(grid, "Cash", 0.20)
    guiGridListAddColumn(grid, "Job", 0.20)
    for _, c in ipairs(chars) do
        local r = guiGridListAddRow(grid)
        guiGridListSetItemText(grid, r, 1, c.name, false, false)
        guiGridListSetItemText(grid, r, 2, "$" .. tostring(c.cash), false, false)
        guiGridListSetItemText(grid, r, 3, JOB_NAMES[c.job] or "None", false, false)
    end
    local sb = guiCreateButton(0.05, 0.65, 0.42, 0.10, "Play", true, w)
    local cb = guiCreateButton(0.53, 0.65, 0.42, 0.10, "Create", true, w)
    local db = guiCreateButton(0.05, 0.80, 0.42, 0.10, "Delete", true, w)
    local lb = guiCreateButton(0.53, 0.80, 0.42, 0.10, "Logout", true, w)
    addEventHandler("onClientGUIClick", sb, function()
        local row = guiGridListGetSelectedItem(grid)
        if row == -1 then outputChatBox("#FF4444[-] Select a character.", 255, 255, 255, true) return end
        triggerServerEvent("core:char-select", localPlayer, chars[row + 1].id)
        GUI.destroyAll()
    end, false)
    addEventHandler("onClientGUIClick", cb, function()
        GUI.destroyAll()
        GUI.showCharCreate()
    end, false)
    addEventHandler("onClientGUIClick", db, function()
        local row = guiGridListGetSelectedItem(grid)
        if row == -1 then return end
        triggerServerEvent("core:char-delete", localPlayer, chars[row + 1].id)
    end, false)
    addEventHandler("onClientGUIClick", lb, function()
        triggerServerEvent("core:logout", localPlayer)
    end, false)
    activeWindow = w
    showCursor(true); guiSetInputEnabled(true)
end

--- Character Creation
function GUI.showCharCreate()
    GUI.destroyAll()
    local w = guiCreateWindow(0.35, 0.25, 0.30, 0.38, "Core Server - New Character", true)
    guiWindowSetMovable(w, false); guiWindowSetSizable(w, false)
    guiCreateLabel(0.10, 0.08, 0.35, 0.07, "First Name:", true, w)
    local ff = guiCreateEdit(0.45, 0.08, 0.45, 0.07, "", true, w)
    guiCreateLabel(0.10, 0.20, 0.35, 0.07, "Last Name:", true, w)
    local lf = guiCreateEdit(0.45, 0.20, 0.45, 0.07, "", true, w)
    guiCreateLabel(0.10, 0.32, 0.35, 0.07, "Age:", true, w)
    local af = guiCreateEdit(0.45, 0.32, 0.45, 0.07, "25", true, w)
    local cb = guiCreateButton(0.10, 0.60, 0.35, 0.12, "Create", true, w)
    local bb = guiCreateButton(0.55, 0.60, 0.35, 0.12, "Back", true, w)
    addEventHandler("onClientGUIClick", cb, function()
        local first, last = guiGetText(ff), guiGetText(lf)
        if first == "" or last == "" then outputChatBox("#FF4444[-] Fill name.", 255, 255, 255, true) return end
        local age = tonumber(guiGetText(af)) or 25
        triggerServerEvent("core:char-create", localPlayer, { firstName = first, lastName = last, age = age })
        GUI.destroyAll()
    end, false)
    addEventHandler("onClientGUIClick", bb, function()
        triggerServerEvent("core:request-chars", localPlayer)
    end, false)
    activeWindow = w
    showCursor(true); guiSetInputEnabled(true)
end

--- Event Handlers
addEvent("core:show-auth", true)
addEventHandler("core:show-auth", root, function()
    GUI.showLogin()
end)

addEvent("core:show-char-select", true)
addEventHandler("core:show-char-select", root, GUI.showCharSelect)

addEvent("core:login-success", true)
addEventHandler("core:login-success", root, function()
    GUI.destroyAll()
    triggerServerEvent("core:request-chars", localPlayer)
end)

local HUD_COMPONENTS = { "ammo", "armour", "breath", "clock", "health", "money", "radio", "vehicle_name", "wanted", "weapon", "crosshair", "area_name" }

function disableDefaultHud()
    for _, comp in ipairs(HUD_COMPONENTS) do
        setPlayerHudComponentVisible(comp, false)
    end
    setPlayerBlurLevel(0)
end

--- Init
addEventHandler("onClientResourceStart", resourceRoot, function()
    disableDefaultHud()
    GUI.showLogin()
end)
