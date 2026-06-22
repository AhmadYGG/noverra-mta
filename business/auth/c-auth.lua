local AuthGUI = {}
local loginWindow, registerWindow = nil, nil
local showingUI = false

function AuthGUI.createLoginWindow()
    if loginWindow then destroyElement(loginWindow) end
    loginWindow = guiCreateWindow(0.35, 0.30, 0.30, 0.30, "Mochi Roleplay - Login", true)
    guiWindowSetMovable(loginWindow, false)
    guiWindowSetSizable(loginWindow, false)

    guiCreateLabel(0.10, 0.15, 0.35, 0.08, "Username:", true, loginWindow)
    local userField = guiCreateEdit(0.45, 0.15, 0.45, 0.08, "", true, loginWindow)

    guiCreateLabel(0.10, 0.30, 0.35, 0.08, "Password:", true, loginWindow)
    local passField = guiCreateEdit(0.45, 0.30, 0.45, 0.08, "", true, loginWindow)
    guiEditSetMasked(passField, true)

    local loginBtn = guiCreateButton(0.15, 0.55, 0.30, 0.12, "Login", true, loginWindow)
    local regBtn = guiCreateButton(0.55, 0.55, 0.30, 0.12, "Register", true, loginWindow)

    addEventHandler("onClientGUIClick", loginBtn, function()
        local user = guiGetText(userField)
        local pass = guiGetText(passField)
        if user == "" or pass == "" then
            outputChatBox("#FF4444[ERROR] Isi semua field.", 255, 255, 255, true)
            return
        end
        triggerServerEvent("mochi:login", localPlayer, user, pass)
    end, false)

    addEventHandler("onClientGUIClick", regBtn, function()
        AuthGUI.destroyLoginWindow()
        AuthGUI.createRegisterWindow()
    end, false)
end

function AuthGUI.createRegisterWindow()
    if registerWindow then destroyElement(registerWindow) end
    registerWindow = guiCreateWindow(0.35, 0.25, 0.30, 0.40, "Mochi Roleplay - Register", true)
    guiWindowSetMovable(registerWindow, false)
    guiWindowSetSizable(registerWindow, false)

    guiCreateLabel(0.10, 0.10, 0.35, 0.07, "Username:", true, registerWindow)
    local userField = guiCreateEdit(0.45, 0.10, 0.45, 0.07, "", true, registerWindow)

    guiCreateLabel(0.10, 0.22, 0.35, 0.07, "Password:", true, registerWindow)
    local passField = guiCreateEdit(0.45, 0.22, 0.45, 0.07, "", true, registerWindow)
    guiEditSetMasked(passField, true)

    guiCreateLabel(0.10, 0.34, 0.35, 0.07, "Email:", true, registerWindow)
    local emailField = guiCreateEdit(0.45, 0.34, 0.45, 0.07, "", true, registerWindow)

    local regBtn = guiCreateButton(0.15, 0.60, 0.30, 0.10, "Register", true, registerWindow)
    local backBtn = guiCreateButton(0.55, 0.60, 0.30, 0.10, "Back", true, registerWindow)

    addEventHandler("onClientGUIClick", regBtn, function()
        local user, pass, email = guiGetText(userField), guiGetText(passField), guiGetText(emailField)
        if user == "" or pass == "" then
            outputChatBox("#FF4444[ERROR] Isi username dan password.", 255, 255, 255, true)
            return
        end
        triggerServerEvent("mochi:register", localPlayer, user, pass, email)
    end, false)

    addEventHandler("onClientGUIClick", backBtn, function()
        AuthGUI.destroyRegisterWindow()
        AuthGUI.createLoginWindow()
    end, false)
end

function AuthGUI.destroyLoginWindow()
    if loginWindow then destroyElement(loginWindow); loginWindow = nil end
end

function AuthGUI.destroyRegisterWindow()
    if registerWindow then destroyElement(registerWindow); registerWindow = nil end
end

function AuthGUI.hideAll()
    AuthGUI.destroyLoginWindow()
    AuthGUI.destroyRegisterWindow()
    showingUI = false
end

addEvent("mochi:auth-login-success", true)
addEventHandler("mochi:auth-login-success", root, function()
    AuthGUI.hideAll()
    showCursor(false)
end)

addEventHandler("onClientResourceStart", resourceRoot, function()
    AuthGUI.createLoginWindow()
    showCursor(true)
    guiSetInputEnabled(true)
end)

addEventHandler("onClientPlayerQuit", root, function()
    AuthGUI.hideAll()
end)
