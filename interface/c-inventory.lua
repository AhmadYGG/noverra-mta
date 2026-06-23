local Inv = {
    isOpen = false,
    items = {},
    slots = 30,
    scrollY = 0,
    maxScroll = 0,
    cols = 5,
    cellSize = 0,
    cellGap = 4,
    panelX = 0, panelY = 0, panelW = 0, panelH = 0,
    equipX = 0, equipY = 0, equipW = 0,
    gridX = 0, gridY = 0, gridW = 0, gridH = 0,
    modalItem = nil,
    modalType = nil,
    modalInput = {},
    equipSlots = {
        { id = 1, name = "Head" },
        { id = 2, name = "Top" },
        { id = 3, name = "Pants" },
        { id = 4, name = "Shoes" },
        { id = 5, name = "Acc" },
    },
}

local ITEM_COLORS = {
    [0] = { 180, 180, 180 },
    [1] = { 255, 160, 50 },
    [2] = { 100, 200, 100 },
    [3] = { 60, 200, 190 },
    [4] = { 220, 80, 80 },
    [5] = { 180, 130, 210 },
    [6] = { 255, 200, 80 },
    [7] = { 200, 100, 220 },
    [8] = { 255, 220, 60 },
    [9] = { 140, 180, 220 },
    [10] = { 255, 200, 150 },
    [11] = { 220, 220, 200 },
    [12] = { 100, 220, 255 },
    [13] = { 100, 200, 150 },
    [14] = { 100, 220, 100 },
}

local function getItemEquipSlot(item)
    if not item or not item.data then return 0 end
    local ok, d = pcall(fromJSON, item.data)
    if ok and type(d) == "table" then
        return d.equip_slot or 0
    end
    return 0
end

local function getItemTypeName(t)
    local names = { [0]="MISC", "WEAPON", "FOOD", "DRINK", "MEDICAL", "CLOTHING", "TOOL", "DRUG", "AMMO", "COMPONENT", "KEY", "DOCUMENT", "PHONE", "RADIO", "MONEY" }
    return names[t] or "UNKNOWN"
end

local function findItemBySlot(slot, equippedOnly)
    for _, it in ipairs(Inv.items) do
        if it.slot == slot then
            local es = getItemEquipSlot(it)
            if equippedOnly and es > 0 then return it end
            if not equippedOnly and es == 0 then return it end
        end
    end
    return nil
end

local function findEquippedItem(eslot)
    for _, it in ipairs(Inv.items) do
        if getItemEquipSlot(it) == eslot then return it end
    end
    return nil
end

local function refresh()
    triggerServerEvent("mochi:inventory-open", localPlayer)
end

local function close()
    Inv.isOpen = false
    showCursor(false)
    guiSetInputMode("allow_binds")
    Inv.modalItem = nil
    removeEventHandler("onClientRender", root, Inv.render)
end

function Inv.toggle()
    if Inv.isOpen then close(); return end
    Inv.isOpen = true
    Inv.scrollY = 0
    showCursor(true)
    guiSetInputMode("no_binds_when_off")
    addEventHandler("onClientRender", root, Inv.render)
    refresh()
end

function Inv.updateLayout()
    local sx, sy = guiGetScreenSize()
    local scale = math.min(sx / 1920, sy / 1080)
    Inv.panelW = math.max(500, sx * 0.45)
    Inv.panelH = math.max(400, sy * 0.78)
    Inv.panelX = (sx - Inv.panelW) / 2
    Inv.panelY = (sy - Inv.panelH) / 2
    Inv.equipW = 100 * scale
    Inv.equipX = Inv.panelX + 8
    Inv.equipY = Inv.panelY + 36
    local gap = 8
    Inv.gridX = Inv.equipX + Inv.equipW + gap
    Inv.gridY = Inv.panelY + 36
    Inv.gridW = Inv.panelX + Inv.panelW - 8 - Inv.gridX
    Inv.gridH = Inv.panelY + Inv.panelH - 8 - Inv.gridY
    local totalGap = Inv.cellGap * (Inv.cols - 1)
    Inv.cellSize = math.floor((Inv.gridW - totalGap) / Inv.cols)
    Inv.cellSize = math.min(Inv.cellSize, 80 * scale)
    Inv.gridW = Inv.cellSize * Inv.cols + totalGap
    local rows = math.ceil(Inv.slots / Inv.cols)
    local totalH = rows * (Inv.cellSize + Inv.cellGap)
    Inv.maxScroll = math.max(0, totalH - Inv.gridH)
    if Inv.scrollY > Inv.maxScroll then Inv.scrollY = Inv.maxScroll end
end

function Inv.render()
    local sx, sy = guiGetScreenSize()
    Inv.updateLayout()

    -- Overlay
    dxDrawRectangle(0, 0, sx, sy, tocolor(0, 0, 0, 140))

    -- Panel bg
    dxDrawRectangle(Inv.panelX, Inv.panelY, Inv.panelW, Inv.panelH, tocolor(18, 22, 34, 245))
    dxDrawRectangle(Inv.panelX, Inv.panelY, Inv.panelW, 30, tocolor(30, 40, 60, 255))

    -- Header
    dxDrawText("INVENTORY", Inv.panelX, Inv.panelY, Inv.panelX + Inv.panelW - 60, Inv.panelY + 30, tocolor(100, 180, 255, 230), 0.9, "default-bold", "center", "center")
    dxDrawText("ESC CLOSE", Inv.panelX + Inv.panelW - 70, Inv.panelY, Inv.panelX + Inv.panelW - 8, Inv.panelY + 30, tocolor(180, 180, 180, 180), 0.65, "default-bold", "center", "center")

    -- Equipment panel
    dxDrawRectangle(Inv.equipX - 4, Inv.equipY - 4, Inv.equipW + 8, #Inv.equipSlots * 52 + 4, tocolor(25, 30, 45, 230))
    dxDrawText("EQUIP", Inv.equipX - 4, Inv.equipY - 18, Inv.equipX + Inv.equipW + 4, Inv.equipY - 4, tocolor(150, 150, 180, 180), 0.55, "default-bold", "center", "bottom")
    for i, es in ipairs(Inv.equipSlots) do
        local ey = Inv.equipY + (i - 1) * 52
        local equipped = findEquippedItem(es.id)
        local bgColor = equipped and tocolor(60, 40, 80, 200) or tocolor(35, 40, 55, 200)
        local borderColor = equipped and tocolor(180, 130, 210, 150) or tocolor(50, 55, 75, 150)
        dxDrawRectangle(Inv.equipX, ey, Inv.equipW, 48, bgColor)
        dxDrawRectangle(Inv.equipX, ey, Inv.equipW, 1, borderColor)
        dxDrawText(es.name, Inv.equipX, ey, Inv.equipX + Inv.equipW, ey + 16, tocolor(140, 140, 170, 200), 0.5, "default-bold", "center", "center")
        if equipped then
            dxDrawText(equipped.item_name, Inv.equipX, ey + 14, Inv.equipX + Inv.equipW, ey + 48, tocolor(220, 200, 240, 230), 0.5, "default-bold", "center", "center")
        end
    end

    -- Grid background
    dxDrawRectangle(Inv.gridX, Inv.gridY, Inv.gridW, Inv.gridH, tocolor(20, 24, 36, 180))

    -- Draw only visible rows
    local rows = math.ceil(Inv.slots / Inv.cols)
    local firstRow = math.max(0, math.floor(Inv.scrollY / (Inv.cellSize + Inv.cellGap)))
    local lastRow = math.min(rows - 1, math.ceil((Inv.scrollY + Inv.gridH) / (Inv.cellSize + Inv.cellGap)))

    for r = firstRow, lastRow do
        for c = 0, Inv.cols - 1 do
            local slot = r * Inv.cols + c + 1
            if slot <= Inv.slots then
                local cx = Inv.gridX + c * (Inv.cellSize + Inv.cellGap)
                local cy = Inv.gridY + r * (Inv.cellSize + Inv.cellGap) - Inv.scrollY

                -- Only draw if visible in grid area
                if cy + Inv.cellSize > Inv.gridY and cy < Inv.gridY + Inv.gridH then
                    local item = findItemBySlot(slot, false)
                    local cbg = item and tocolor(35, 42, 60, 230) or tocolor(25, 30, 45, 150)
                    local cbr = item and tocolor(65, 85, 130, 100) or tocolor(40, 45, 60, 80)
                    dxDrawRectangle(cx, cy, Inv.cellSize, Inv.cellSize, cbg)
                    dxDrawRectangle(cx, cy, Inv.cellSize, 1, cbr)
                    if item then
                        local ic = ITEM_COLORS[item.item_type] or { 180, 180, 180 }
                        dxDrawText(string.sub(item.item_name, 1, 14), cx + 2, cy + 2, cx + Inv.cellSize - 2, cy + Inv.cellSize - 14, tocolor(ic[1], ic[2], ic[3], 230), 0.45, "default-bold", "center", "center")
                        if item.quantity > 1 then
                            dxDrawText("x" .. item.quantity, cx + 2, cy + Inv.cellSize - 14, cx + Inv.cellSize - 2, cy + Inv.cellSize - 2, tocolor(200, 200, 200, 180), 0.4, "default-bold", "right", "center")
                        end
                    end
                end
            end
        end
    end

    -- Scrollbar
    if Inv.maxScroll > 0 then
        local sbH = math.max(20, Inv.gridH * Inv.gridH / (rows * (Inv.cellSize + Inv.cellGap)))
        local sbY = Inv.gridY + (Inv.scrollY / Inv.maxScroll) * (Inv.gridH - sbH)
        dxDrawRectangle(Inv.gridX + Inv.gridW - 4, Inv.gridY, 4, Inv.gridH, tocolor(30, 35, 55, 180))
        dxDrawRectangle(Inv.gridX + Inv.gridW - 4, sbY, 4, sbH, tocolor(80, 130, 200, 200))
    end

    -- Panel border
    dxDrawRectangle(Inv.panelX, Inv.panelY + 30, Inv.panelW, 1, tocolor(50, 70, 100, 150))
    dxDrawRectangle(Inv.panelX, Inv.panelY + Inv.panelH - 1, Inv.panelW, 1, tocolor(30, 40, 60, 200))

    -- Tooltip
    if Inv.hoverItem and Inv.hoverX and Inv.hoverY then
        local ttW, ttH = 160, 50
        local ttx = math.min(Inv.hoverX + 12, sx - ttW - 10)
        local tty = math.min(Inv.hoverY + 12, sy - ttH - 10)
        dxDrawRectangle(ttx, tty, ttW, ttH, tocolor(20, 25, 40, 240))
        dxDrawRectangle(ttx, tty, ttW, 1, tocolor(80, 120, 190, 150))
        dxDrawText(Inv.hoverItem.item_name, ttx + 6, tty + 4, ttx + ttW - 6, tty + 20, tocolor(255, 255, 255, 230), 0.55, "default-bold", "left", "center")
        dxDrawText(getItemTypeName(Inv.hoverItem.item_type) .. "  x" .. Inv.hoverItem.quantity, ttx + 6, tty + 20, ttx + ttW - 6, tty + 46, tocolor(160, 160, 180, 200), 0.45, "default-bold", "left", "center")
    end

    -- Modal
    if Inv.modalItem then
        local mW, mH = 280, 220
        local mx, my = (sx - mW) / 2, (sy - mH) / 2
        local ic = ITEM_COLORS[Inv.modalItem.item_type] or { 180, 180, 180 }

        dxDrawRectangle(0, 0, sx, sy, tocolor(0, 0, 0, 100))
        dxDrawRectangle(mx, my, mW, mH, tocolor(22, 28, 44, 250))
        dxDrawRectangle(mx, my, mW, 1, tocolor(80, 120, 190, 180))
        dxDrawRectangle(mx, my + mH - 1, mW, 1, tocolor(40, 50, 70, 200))

        dxDrawText(Inv.modalItem.item_name, mx, my + 8, mx + mW, my + 34, tocolor(ic[1], ic[2], ic[3], 240), 0.8, "default-bold", "center", "center")
        dxDrawText(getItemTypeName(Inv.modalItem.item_type) .. "  x" .. Inv.modalItem.quantity, mx, my + 34, mx + mW, my + 54, tocolor(160, 160, 180, 200), 0.55, "default-bold", "center", "center")

        local btnY = my + 56
        local btnH = 28
        local btnGap = 4

        local btns = {}
        if Inv.modalItem.item_type == 2 or Inv.modalItem.item_type == 3 or Inv.modalItem.item_type == 4 then
            table.insert(btns, { text = "Use", action = "use" })
        end
        if Inv.modalItem.item_type == 5 or Inv.modalItem.item_type == 1 then
            for _, es in ipairs(Inv.equipSlots) do
                local eitem = findEquippedItem(es.id)
                local label = eitem and (es.name .. " *") or es.name
                table.insert(btns, { text = label, action = "equip_" .. es.id })
            end
        end
        table.insert(btns, { text = "Give", action = "give" })
        table.insert(btns, { text = "Drop", action = "drop" })
        table.insert(btns, { text = "Cancel", action = "cancel" })

        local btnPerRow = 3
        local btnW = (mW - 16 - btnGap * (btnPerRow - 1)) / btnPerRow
        for i, btn in ipairs(btns) do
            local row = math.floor((i - 1) / btnPerRow)
            local col = (i - 1) % btnPerRow
            local bx = mx + 8 + col * (btnW + btnGap)
            local by = btnY + row * (btnH + btnGap)
            local color
            if btn.action == "use" then color = tocolor(60, 160, 60, 255)
            elseif btn.action:find("equip_") then color = tocolor(140, 80, 180, 255)
            elseif btn.action == "give" then color = tocolor(60, 120, 200, 255)
            elseif btn.action == "drop" then color = tocolor(200, 60, 60, 255)
            else color = tocolor(100, 100, 100, 200)
            end
            dxDrawRectangle(bx, by, btnW, btnH, color)
            dxDrawText(btn.text, bx, by, bx + btnW, by + btnH, tocolor(255, 255, 255, 240), 0.5, "default-bold", "center", "center")
        end

        -- Input fields
        if Inv.modalType == "give_input" then
            dxDrawText("Target Character ID:", mx + 8, btnY + 60, mx + mW - 8, btnY + 78, tocolor(180, 180, 200, 200), 0.5, "default-bold", "left", "center")
            dxDrawRectangle(mx + 8, btnY + 80, mW - 16, 22, tocolor(40, 48, 70, 230))
            dxDrawText(Inv.modalInput.text or "", mx + 12, btnY + 80, mx + mW - 12, btnY + 102, tocolor(255, 255, 255, 240), 0.5, "default-bold", "left", "center")
            local cBtns = {
                { text = "Confirm", color = tocolor(60, 160, 60, 255), action = "confirm_give" },
                { text = "Cancel", color = tocolor(160, 60, 60, 255), action = "cancel_input" },
            }
            for i, btn in ipairs(cBtns) do
                local bx = mx + 8 + (i - 1) * ((mW - 16 - 4) / 2 + 4)
                local by = my + mH - 38
                dxDrawRectangle(bx, by, (mW - 16 - 4) / 2, btnH, btn.color)
                dxDrawText(btn.text, bx, by, bx + (mW - 16 - 4) / 2, by + btnH, tocolor(255, 255, 255, 240), 0.5, "default-bold", "center", "center")
            end
        elseif Inv.modalType == "drop_input" then
            dxDrawText("Quantity:", mx + 8, btnY + 60, mx + mW - 8, btnY + 78, tocolor(180, 180, 200, 200), 0.5, "default-bold", "left", "center")
            dxDrawRectangle(mx + 8, btnY + 80, mW - 16, 22, tocolor(40, 48, 70, 230))
            dxDrawText(Inv.modalInput.text or "", mx + 12, btnY + 80, mx + mW - 12, btnY + 102, tocolor(255, 255, 255, 240), 0.5, "default-bold", "left", "center")
            local cBtns = {
                { text = "Confirm", color = tocolor(60, 160, 60, 255), action = "confirm_drop" },
                { text = "Cancel", color = tocolor(160, 60, 60, 255), action = "cancel_input" },
            }
            for i, btn in ipairs(cBtns) do
                local bx = mx + 8 + (i - 1) * ((mW - 16 - 4) / 2 + 4)
                local by = my + mH - 38
                dxDrawRectangle(bx, by, (mW - 16 - 4) / 2, btnH, btn.color)
                dxDrawText(btn.text, bx, by, bx + (mW - 16 - 4) / 2, by + btnH, tocolor(255, 255, 255, 240), 0.5, "default-bold", "center", "center")
            end
        end
    end
end

function Inv.handleClick(button, state, _, _, wx, wy)
    if button ~= "left" or state ~= "up" then return end
    if not Inv.isOpen then return end

    local sx, sy = guiGetScreenSize()

    if Inv.modalItem then
        local mW, mH = 280, 220
        local mx, my = (sx - mW) / 2, (sy - mH) / 2

        -- Click outside modal
        if wx < mx or wx > mx + mW or wy < my or wy > my + mH then
            Inv.modalItem = nil; Inv.modalType = nil; Inv.modalInput = {}; refresh(); return
        end

        local btnY = my + 56
        local btnH = 28
        local btnGap = 4
        local btnPerRow = 3
        local btnW = (mW - 16 - btnGap * (btnPerRow - 1)) / btnPerRow

        -- Handle input confirm/cancel buttons
        if Inv.modalType == "give_input" or Inv.modalType == "drop_input" then
            local confirmBtns = {
                { text = "Confirm", action = "confirm" },
                { text = "Cancel", action = "cancel" },
            }
            for i, cbtn in ipairs(confirmBtns) do
                local bx = mx + 8 + (i - 1) * ((mW - 16 - 4) / 2 + 4)
                local by = my + mH - 38
                local bw = (mW - 16 - 4) / 2
                if wx >= bx and wx <= bx + bw and wy >= by and wy <= by + btnH then
                    if cbtn.action == "confirm" then
                        local inputText = Inv.modalInput.text or ""
                        if Inv.modalType == "give_input" then
                            local targetId = tonumber(inputText) or 0
                            if targetId > 0 then
                                triggerServerEvent("mochi:inventory-give", localPlayer, targetId, Inv.modalItem.id, 1)
                            end
                        else
                            local qty = tonumber(inputText) or 1
                            triggerServerEvent("mochi:inventory-drop", localPlayer, Inv.modalItem.id, qty)
                        end
                    end
                    Inv.modalItem = nil; Inv.modalType = nil; Inv.modalInput = {}; refresh(); return
                end
            end
            return
        end

        -- Build buttons list
        local btns = {}
        if Inv.modalItem.item_type == 2 or Inv.modalItem.item_type == 3 or Inv.modalItem.item_type == 4 then
            table.insert(btns, { text = "Use", action = "use" })
        end
        if Inv.modalItem.item_type == 5 or Inv.modalItem.item_type == 1 then
            for _, es in ipairs(Inv.equipSlots) do
                table.insert(btns, { text = es.name, action = "equip_" .. es.id })
            end
        end
        table.insert(btns, { text = "Give", action = "give" })
        table.insert(btns, { text = "Drop", action = "drop" })
        table.insert(btns, { text = "Cancel", action = "cancel" })

        for i, btn in ipairs(btns) do
            local row = math.floor((i - 1) / btnPerRow)
            local col = (i - 1) % btnPerRow
            local bx = mx + 8 + col * (btnW + btnGap)
            local by = btnY + row * (btnH + btnGap)
            if wx >= bx and wx <= bx + btnW and wy >= by and wy <= by + btnH then
                if btn.action == "use" then
                    triggerServerEvent("mochi:inventory-use", localPlayer, Inv.modalItem.id)
                    Inv.modalItem = nil; refresh()
                elseif btn.action:find("equip_") then
                    local es = tonumber(btn.action:sub(7))
                    triggerServerEvent("mochi:inventory-equip", localPlayer, Inv.modalItem.id, es)
                    Inv.modalItem = nil; refresh()
                elseif btn.action == "give" then
                    Inv.modalType = "give_input"; Inv.modalInput = { text = "" }
                elseif btn.action == "drop" then
                    Inv.modalType = "drop_input"; Inv.modalInput = { text = "" }
                elseif btn.action == "cancel" then
                    Inv.modalItem = nil; Inv.modalType = nil; Inv.modalInput = {}
                end
                return
            end
        end
        return
    end

    -- Close button
    if wx >= Inv.panelX + Inv.panelW - 70 and wx <= Inv.panelX + Inv.panelW - 8 and wy >= Inv.panelY and wy <= Inv.panelY + 30 then
        close(); return
    end

    -- Equipment slot clicks
    for i, es in ipairs(Inv.equipSlots) do
        local ey = Inv.equipY + (i - 1) * 52
        if wx >= Inv.equipX and wx <= Inv.equipX + Inv.equipW and wy >= ey and wy <= ey + 48 then
            local equipped = findEquippedItem(es.id)
            if equipped then
                triggerServerEvent("mochi:inventory-unequip", localPlayer, equipped.id)
                refresh(); return
            end
        end
    end

    -- Grid item clicks
    local rows = math.ceil(Inv.slots / Inv.cols)
    for r = 0, rows - 1 do
        for c = 0, Inv.cols - 1 do
            local slot = r * Inv.cols + c + 1
            if slot <= Inv.slots then
                local cx = Inv.gridX + c * (Inv.cellSize + Inv.cellGap)
                local cy = Inv.gridY + r * (Inv.cellSize + Inv.cellGap) - Inv.scrollY
                if wx >= cx and wx <= cx + Inv.cellSize and wy >= cy and wy <= cy + Inv.cellSize then
                    local item = findItemBySlot(slot, false)
                    if item then
                        Inv.modalItem = item; Inv.modalType = nil; Inv.modalInput = {}; return
                    end
                end
            end
        end
    end
end

function Inv.handleWheel(_, delta)
    if not Inv.isOpen or Inv.modalItem then return end
    Inv.scrollY = Inv.scrollY - delta * 30
    Inv.scrollY = math.max(0, math.min(Inv.scrollY, Inv.maxScroll))
end

function Inv.handleMove(_, _, _, wx, wy)
    if not Inv.isOpen or Inv.modalItem then Inv.hoverItem = nil; return end
    Inv.hoverItem = nil
    local rows = math.ceil(Inv.slots / Inv.cols)
    for r = 0, rows - 1 do
        for c = 0, Inv.cols - 1 do
            local slot = r * Inv.cols + c + 1
            if slot <= Inv.slots then
                local cx = Inv.gridX + c * (Inv.cellSize + Inv.cellGap)
                local cy = Inv.gridY + r * (Inv.cellSize + Inv.cellGap) - Inv.scrollY
                if wx >= cx and wx <= cx + Inv.cellSize and wy >= cy and wy <= cy + Inv.cellSize then
                    local item = findItemBySlot(slot, false)
                    if item then Inv.hoverItem = item; Inv.hoverX = wx; Inv.hoverY = wy; return end
                end
            end
        end
    end
end

function Inv.handleKey(button, press)
    if not press then return end
    if button == "escape" and Inv.isOpen then
        if Inv.modalItem then
            Inv.modalItem = nil; Inv.modalType = nil; Inv.modalInput = {}
        else
            close()
        end
    end
    if Inv.modalType == "give_input" or Inv.modalType == "drop_input" then
        if button == "backspace" then
            Inv.modalInput.text = string.sub(Inv.modalInput.text or "", 1, -2)
        elseif #(button) == 1 and button:match("[0-9]") then
            Inv.modalInput.text = (Inv.modalInput.text or "") .. button
        end
    end
end

addEvent("mochi:inventory-open", true)
addEventHandler("mochi:inventory-open", root, function(data)
    if not Inv.isOpen then return end
    Inv.items = data.items or {}
    Inv.slots = data.slots or 30
end)

addEventHandler("onClientClick", root, Inv.handleClick)
addEventHandler("onClientMouseWheel", root, Inv.handleWheel)
addEventHandler("onClientCursorMove", root, Inv.handleMove)
addEventHandler("onClientKey", root, Inv.handleKey)

addCommandHandler("inv", Inv.toggle)
addCommandHandler("inventory", Inv.toggle)
bindKey("F1", "down", Inv.toggle)
