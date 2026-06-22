local CharGUI = {}
local charSelectWindow = nil
local charCreateWindow = nil
local spawnSelectWindow = nil

function CharGUI.showSelector(chars, maxChars)
    CharGUI.hideAll()
    charSelectWindow = guiCreateWindow(0.30, 0.20, 0.40, 0.55, "Mochi Roleplay - Pilih Karakter", true)
    guiWindowSetMovable(charSelectWindow, false)
    guiWindowSetSizable(charSelectWindow, false)

    local grid = guiCreateGridList(0.05, 0.08, 0.90, 0.55, true, charSelectWindow)
    local col = guiGridListAddColumn(grid, "Nama", 0.40)
    guiGridListAddColumn(grid, "Uang", 0.20)
    guiGridListAddColumn(grid, "Pekerjaan", 0.20)

    for _, char in ipairs(chars) do
        local row = guiGridListAddRow(grid)
        guiGridListSetItemText(grid, row, col, char.name, false, false)
    end

    local selectBtn = guiCreateButton(0.05, 0.68, 0.42, 0.10, "Main", true, charSelectWindow)
    local createBtn = guiCreateButton(0.53, 0.68, 0.42, 0.10, "Buat Karakter", true, charSelectWindow)
    local deleteBtn = guiCreateButton(0.05, 0.82, 0.42, 0.10, "Hapus", true, charSelectWindow)
    local quitBtn = guiCreateButton(0.53, 0.82, 0.42, 0.10, "Logout", true, charSelectWindow)

    addEventHandler("onClientGUIClick", selectBtn, function()
        local row, _ = guiGridListGetSelectedItem(grid)
        if row == -1 then
            outputChatBox("#FF4444[ERROR] Pilih karakter terlebih dahulu.", 255, 255, 255, true)
            return
        end
        triggerServerEvent("mochi:character-select", localPlayer, chars[row + 1].id)
        CharGUI.hideAll()
    end, false)

    addEventHandler("onClientGUIClick", createBtn, function()
        CharGUI.hideAll()
        CharGUI.showCreate()
    end, false)

    addEventHandler("onClientGUIClick", deleteBtn, function()
        local row, _ = guiGridListGetSelectedItem(grid)
        if row == -1 then
            outputChatBox("#FF4444[ERROR] Pilih karakter.", 255, 255, 255, true)
            return
        end
        triggerServerEvent("mochi:character-delete", localPlayer, chars[row + 1].id)
        CharGUI.hideAll()
        triggerServerEvent("mochi:request-characters", localPlayer)
    end, false)

    addEventHandler("onClientGUIClick", quitBtn, function()
        CharGUI.hideAll()
        triggerServerEvent("mochi:logout", localPlayer)
    end, false)

    showCursor(true)
    guiSetInputEnabled(true)
end

function CharGUI.showCreate()
    charCreateWindow = guiCreateWindow(0.35, 0.20, 0.30, 0.45, "Mochi Roleplay - Buat Karakter", true)
    guiWindowSetMovable(charCreateWindow, false)
    guiWindowSetSizable(charCreateWindow, false)

    guiCreateLabel(0.10, 0.08, 0.35, 0.07, "Nama Depan:", true, charCreateWindow)
    local firstName = guiCreateEdit(0.45, 0.08, 0.45, 0.07, "", true, charCreateWindow)

    guiCreateLabel(0.10, 0.20, 0.35, 0.07, "Nama Belakang:", true, charCreateWindow)
    local lastName = guiCreateEdit(0.45, 0.20, 0.45, 0.07, "", true, charCreateWindow)

    guiCreateLabel(0.10, 0.32, 0.35, 0.07, "Tanggal Lahir:", true, charCreateWindow)
    local dobField = guiCreateEdit(0.45, 0.32, 0.45, 0.07, "01/01/1990", true, charCreateWindow)

    guiCreateLabel(0.10, 0.44, 0.35, 0.07, "Gender:", true, charCreateWindow)
    local genderCombo = guiCreateComboBox(0.45, 0.44, 0.45, 0.30, "Pilih Gender", true, charCreateWindow)
    guiComboBoxAddItem(genderCombo, "Laki-laki")
    guiComboBoxAddItem(genderCombo, "Perempuan")

    local createBtn = guiCreateButton(0.15, 0.65, 0.30, 0.10, "Buat", true, charCreateWindow)
    local backBtn = guiCreateButton(0.55, 0.65, 0.30, 0.10, "Kembali", true, charCreateWindow)

    addEventHandler("onClientGUIClick", createBtn, function()
        local first = guiGetText(firstName)
        local last = guiGetText(lastName)
        local dob = guiGetText(dobField)
        local gender = guiComboBoxGetSelected(genderCombo)
        if first == "" or last == "" then
            outputChatBox("#FF4444[ERROR] Isi nama karakter.", 255, 255, 255, true)
            return
        end
        triggerServerEvent("mochi:character-create", localPlayer, {
            firstName = first,
            lastName = last,
            dob = dob,
            gender = gender
        })
        CharGUI.hideAll()
        triggerServerEvent("mochi:request-characters", localPlayer)
    end, false)

    addEventHandler("onClientGUIClick", backBtn, function()
        CharGUI.hideAll()
        triggerServerEvent("mochi:request-characters", localPlayer)
    end, false)

    showCursor(true)
    guiSetInputEnabled(true)
end

function CharGUI.hideAll()
    if charSelectWindow then destroyElement(charSelectWindow); charSelectWindow = nil end
    if charCreateWindow then destroyElement(charCreateWindow); charCreateWindow = nil end
    if spawnSelectWindow then destroyElement(spawnSelectWindow); spawnSelectWindow = nil end
    showCursor(false)
    guiSetInputEnabled(false)
end

addEvent("mochi:show-character-select", true)
addEventHandler("mochi:show-character-select", root, CharGUI.showSelector)

addEvent("mochi:character-spawned", true)
addEventHandler("mochi:character-spawned", root, function()
    CharGUI.hideAll()
end)

-- Spawn Selection
function CharGUI.showSpawnSelect(spawns, charData)
    CharGUI.hideAll()
    spawnSelectWindow = guiCreateWindow(0.30, 0.25, 0.40, 0.40, "Mochi Roleplay - Pilih Spawn", true)
    guiWindowSetMovable(spawnSelectWindow, false)
    guiWindowSetSizable(spawnSelectWindow, false)

    guiCreateLabel(0.10, 0.06, 0.80, 0.06, "Pilih lokasi spawn:", true, spawnSelectWindow)

    local grid = guiCreateGridList(0.05, 0.14, 0.90, 0.50, true, spawnSelectWindow)
    local col = guiGridListAddColumn(grid, "Lokasi", 0.90)

    for _, loc in ipairs(spawns) do
        local row = guiGridListAddRow(grid)
        guiGridListSetItemText(grid, row, col, loc.name, false, false)
    end

    local spawnBtn = guiCreateButton(0.15, 0.72, 0.30, 0.10, "Spawn", true, spawnSelectWindow)
    local backBtn = guiCreateButton(0.55, 0.72, 0.30, 0.10, "Kembali", true, spawnSelectWindow)

    addEventHandler("onClientGUIClick", spawnBtn, function()
        local row = guiGridListGetSelectedItem(grid)
        if row == -1 then
            outputChatBox("#FF4444[ERROR] Pilih lokasi spawn.", 255, 255, 255, true)
            return
        end
        triggerServerEvent("mochi:spawn-select", localPlayer, row + 1, charData)
        CharGUI.hideAll()
    end, false)

    addEventHandler("onClientGUIClick", backBtn, function()
        CharGUI.hideAll()
        triggerServerEvent("mochi:request-characters", localPlayer)
    end, false)

    showCursor(true)
    guiSetInputEnabled(true)
end

addEvent("mochi:show-spawn-select", true)
addEventHandler("mochi:show-spawn-select", root, CharGUI.showSpawnSelect)
