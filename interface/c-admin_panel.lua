local AdminPanel = { isOpen = false, bindKey = "F2", players = {}, actions = {}, selectedPlayer = nil, showInput = false, inputLabel = "", inputText = "", inputCallback = nil }

local COLORS = {
    bg = tocolor(15, 15, 25, 230), header = tocolor(42, 125, 225, 220),
    accent = tocolor(42, 125, 225, 255), text = tocolor(220, 220, 220, 255),
    dim = tocolor(140, 140, 140, 255), danger = tocolor(220, 50, 50, 220),
    success = tocolor(50, 220, 50, 220), warn = tocolor(255, 170, 0, 220),
    rowEven = tocolor(25, 30, 45, 180), rowOdd = tocolor(20, 25, 40, 180),
    hover = tocolor(42, 125, 225, 60), input = tocolor(30, 35, 50, 220),
    border = tocolor(60, 65, 80, 200), report = tocolor(255, 170, 0, 60)
}

local reports = {}
local keysPressed = {}

local function drawRect(x, y, w, h, color)
    dxDrawRectangle(x, y, w, h, color)
end

local function drawText(text, x, y, w, h, color, scale, align, valign)
    dxDrawText(text, x, y, x + w, y + h, color, scale or 0.8, "default-bold", align or "left", valign or "top", false, false, false, true)
end

local function isMouseIn(x, y, w, h)
    local mx, my = getCursorPosition()
    if not mx then return false end
    local sx, sy = guiGetScreenSize()
    mx, my = mx * sx, my * sy
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

function AdminPanel.toggle()
    if AdminPanel.isOpen then AdminPanel.close(); return end
    triggerServerEvent("core:admin-panel-try-open", localPlayer)
end

addEvent("core:admin-panel-open", true)
addEventHandler("core:admin-panel-open", root, function(data)
    AdminPanel.players = data and data.players or {}
    AdminPanel.myLevel = (data and data.myLevel) or 0
    AdminPanel.isOpen = true
    AdminPanel.selectedPlayer = nil
    AdminPanel.actions = {}
    AdminPanel.showInput = false
    showCursor(true)
    guiSetInputMode("no_binds_when_off")
    addEventHandler("onClientRender", root, AdminPanel.render)
    addEventHandler("onClientClick", root, AdminPanel.onClick)
end)

function AdminPanel.close()
    AdminPanel.isOpen = false
    AdminPanel.selectedPlayer = nil
    AdminPanel.actions = {}
    AdminPanel.showInput = false
    AdminPanel.inputCallback = nil
    showCursor(false)
    guiSetInputMode("allow_binds")
    removeEventHandler("onClientRender", root, AdminPanel.render)
    removeEventHandler("onClientClick", root, AdminPanel.onClick)
end

local function getPlayerActions(level)
    local all = {
        { name = "TP To", cmd = "tp", minLevel = 1, danger = false },
        { name = "Bring", cmd = "bring", minLevel = 1, danger = false },
        { name = "Spectate", cmd = "spectate", minLevel = 1, danger = false },
        { name = "Freeze/Unf", cmd = "freeze", minLevel = 2, danger = false },
        { name = "Kick", cmd = "kick", minLevel = 2, danger = true },
        { name = "Slay", cmd = "slay", minLevel = 4, danger = true },
        { name = "Ban", cmd = "ban", minLevel = 5, danger = true },
        { name = "Message", cmd = "msg", minLevel = 1, danger = false },
        { name = "Skin", cmd = "skin", minLevel = 2, danger = false },
    }
    local avail = {}
    for _, a in ipairs(all) do
        if level >= a.minLevel then
            table.insert(avail, a)
        end
    end
    return avail
end

local function showInputDialog(label, callback)
    AdminPanel.showInput = true
    AdminPanel.inputLabel = label
    AdminPanel.inputText = ""
    AdminPanel.inputCallback = callback
end

function AdminPanel.render()
    local sx, sy = guiGetScreenSize()
    local px, py, pw, ph = sx * 0.15, sy * 0.1, sx * 0.7, sy * 0.8

    drawRect(px, py, pw, ph, COLORS.bg)
    drawRect(px, py, pw, 35, COLORS.header)
    drawText("MOCHI ADMIN PANEL", px + 10, py, pw - 20, 35, tocolor(255, 255, 255, 255), 1.0, "left", "center")
    drawText("Level: " .. (AdminPanel.myLevel or 0) .. " | ESC to close", px + 10, py, pw - 20, 35, tocolor(200, 200, 200, 200), 0.7, "right", "center")

    local cy = py + 40

    -- Left: Player List
    local lx, ly, lw = px + 10, cy, pw * 0.35
    drawText("Players (" .. #AdminPanel.players .. ")", lx, ly, lw, 22, COLORS.accent, 0.8)
    local refX, refY, refW, refH = lx + lw - 55, ly, 55, 18
    local refHovered = isMouseIn(refX, refY, refW, refH)
    drawRect(refX, refY, refW, refH, refHovered and tocolor(60, 150, 60, 220) or tocolor(40, 110, 40, 180))
    drawText("REFRESH", refX, refY, refW, refH, tocolor(255, 255, 255, 200), 0.6, "center", "center")
    ly = ly + 25

    local rh = 22
    for i, p in ipairs(AdminPanel.players) do
        local rowColor = (i % 2 == 0) and COLORS.rowEven or COLORS.rowOdd
        if AdminPanel.selectedPlayer and AdminPanel.selectedPlayer.charId == p.charId then
            rowColor = COLORS.accent
        elseif isMouseIn(lx, ly + (i - 1) * rh, lw, rh) then
            rowColor = COLORS.hover
        end
        drawRect(lx, ly + (i - 1) * rh, lw, rh, rowColor)
        drawText(p.name .. "  [" .. (p.adminLevel or 0) .. "]", lx + 5, ly + (i - 1) * rh, lw - 10, rh, COLORS.text, 0.7, "left", "center")
    end

    -- Right: Action Panel
    local rx, ry, rw = lx + lw + 15, cy, pw * 0.6 - 15

    -- Self Actions bar (compact, always visible)
    local saW = 65
    local selfActions = {
        { name = "DV", cmd = "dv", minLevel = 1 },
        { name = "Veh", cmd = "veh_self", minLevel = 2 },
        { name = "DV All", cmd = "dvall", minLevel = 2 },
        { name = "Announce", cmd = "announce", minLevel = 5 },
    }
    local saX = rx
    for i, a in ipairs(selfActions) do
        if AdminPanel.myLevel >= a.minLevel then
            local hovered = isMouseIn(saX, ry, saW, 20)
            local col = hovered and tocolor(255, 120, 60, 255) or tocolor(200, 80, 40, 200)
            drawRect(saX, ry, saW, 20, col)
            drawText(a.name, saX, ry, saW, 20, tocolor(255, 255, 255, 255), 0.55, "center", "center")
            saX = saX + saW + 5
        end
    end
    ry = ry + 25

    drawText("Quick Actions", rx, ry, rw, 22, COLORS.accent, 0.8)

    if AdminPanel.selectedPlayer and not AdminPanel.showInput then
        ry = ry + 30
        local sp = AdminPanel.selectedPlayer
        drawText("Selected: " .. sp.name, rx, ry, rw, 18, COLORS.text, 0.8)
        drawText("Admin Level: " .. (sp.adminLevel or 0) .. " | Ping: " .. (sp.ping or 0), rx, ry + 18, rw, 18, COLORS.dim, 0.7)
        ry = ry + 40

        local actions = getPlayerActions(AdminPanel.myLevel)
        local bx, by = rx, ry
        local bw, bh = (rw - 10) / 2, 30
        for i, a in ipairs(actions) do
            local isDanger = a.danger
            local r, g, b = isDanger and 220 or 42, isDanger and 50 or 125, isDanger and 50 or 225
            local ax = bx + ((i - 1) % 2) * (bw + 5)
            local ay = by + math.floor((i - 1) / 2) * (bh + 5)
            local hovered = isMouseIn(ax, ay, bw, bh)
            local col = hovered and tocolor(math.min(255, r + 40), math.min(255, g + 40), math.min(255, b + 40), 255) or tocolor(r, g, b, 220)
            drawRect(ax, ay, bw, bh, col)
            if hovered then
                drawRect(ax, ay, bw, bh, tocolor(255, 255, 255, 20))
            end
            drawText(a.name, ax, ay, bw, bh, tocolor(255, 255, 255, 255), 0.65, "center", "center")
        end
        AdminPanel.actions = actions
    end

    -- Input Dialog
    if AdminPanel.showInput then
        local ix, iy, iw, ih = sx * 0.35, sy * 0.40, sx * 0.30, sy * 0.20
        drawRect(ix, iy, iw, ih, COLORS.bg)
        drawRect(ix, iy, iw, 30, COLORS.header)
        drawText(AdminPanel.inputLabel, ix + 10, iy, iw - 20, 30, tocolor(255, 255, 255, 255), 0.8, "left", "center")
        drawRect(ix + 10, iy + 40, iw - 20, 28, COLORS.input)
        drawText(AdminPanel.inputText .. (getTickCount() % 1000 < 500 and "_" or ""), ix + 15, iy + 40, iw - 30, 28, COLORS.text, 0.8, "left", "center")

        local btnY = iy + 80
        local okHovered = isMouseIn(ix + 10, btnY, (iw - 25) / 2, 26)
        local cnHovered = isMouseIn(ix + 15 + (iw - 25) / 2, btnY, (iw - 25) / 2, 26)
        drawRect(ix + 10, btnY, (iw - 25) / 2, 26, okHovered and tocolor(60, 160, 60, 220) or tocolor(40, 110, 40, 180))
        drawText("OK", ix + 10, btnY, (iw - 25) / 2, 26, tocolor(255, 255, 255, 255), 0.8, "center", "center")
        drawRect(ix + 15 + (iw - 25) / 2, btnY, (iw - 25) / 2, 26, cnHovered and tocolor(180, 60, 60, 220) or tocolor(130, 40, 40, 180))
        drawText("CANCEL", ix + 15 + (iw - 25) / 2, btnY, (iw - 25) / 2, 26, tocolor(255, 255, 255, 255), 0.8, "center", "center")
    end

    -- Reports Section
    if #reports > 0 then
        local rrY = py + ph - 25 * math.min(#reports, 4) - 10
        drawText("REPORTS", px + 10, rrY, lw, 18, COLORS.warn, 0.7)
        rrY = rrY + 20
        for i = 1, math.min(#reports, 4) do
            local r = reports[#reports - i + 1]
            drawRect(px + 10, rrY, pw - 20, 22, COLORS.report)
            drawText(r.text, px + 15, rrY, pw - 50, 22, COLORS.text, 0.65)
            local clHovered = isMouseIn(px + pw - 50, rrY + 2, 35, 18)
            drawRect(px + pw - 50, rrY + 2, 35, 18, clHovered and tocolor(200, 50, 50, 220) or tocolor(150, 40, 40, 180))
            drawText("X", px + pw - 50, rrY + 2, 35, 18, tocolor(255, 255, 255, 255), 0.7, "center", "center")
            rrY = rrY + 24
        end
    end

end

function AdminPanel.onClick(button, state, absX, absY)
    if button ~= "left" or state ~= "up" then return end
    local sx, sy = guiGetScreenSize()
    local px, py, pw, ph = sx * 0.15, sy * 0.1, sx * 0.7, sy * 0.8

    if not isMouseIn(px, py, pw, ph) and not AdminPanel.showInput then
        AdminPanel.close()
        return
    end

    local lx, ly, lw = px + 10, py + 65, pw * 0.35
    local rh = 22

    -- Input dialog clicks
    if AdminPanel.showInput then
        local ix, iy, iw, ih = sx * 0.35, sy * 0.40, sx * 0.30, sy * 0.20
        local btnY = iy + 80
        local okHovered = isMouseIn(ix + 10, btnY, (iw - 25) / 2, 26)
        local cnHovered = isMouseIn(ix + 15 + (iw - 25) / 2, btnY, (iw - 25) / 2, 26)
        if okHovered then
            if AdminPanel.inputCallback then
                AdminPanel.inputCallback(AdminPanel.inputText)
            end
            AdminPanel.showInput = false
            AdminPanel.inputCallback = nil
        elseif cnHovered then
            AdminPanel.showInput = false
            AdminPanel.inputCallback = nil
        end
        return
    end

    -- Refresh button click
    local refX, refY, refW, refH = lx + lw - 55, py + 65, 55, 18
    if isMouseIn(refX, refY, refW, refH) then
        triggerServerEvent("core:admin-panel-refresh", localPlayer)
        return
    end

    for i, p in ipairs(AdminPanel.players) do
        if isMouseIn(lx, ly + (i - 1) * rh, lw, rh) then
            AdminPanel.selectedPlayer = p
            return
        end
    end

    -- Report dismiss
    if #reports > 0 then
        local rrY = py + ph - 25 * math.min(#reports, 4) - 10 + 20
        for i = 1, math.min(#reports, 4) do
            local clX, clY, clW, clH = px + pw - 50, rrY + 2, 35, 18
            if isMouseIn(clX, clY, clW, clH) then
                table.remove(reports, #reports - i + 1)
                return
            end
            rrY = rrY + 24
        end
    end

    -- Self action click (DV, DV All, Announce) - compact bar at top of right panel
    local cy = py + 40
    local rx, rw = lx + lw + 15, pw * 0.6 - 15
    local selfY = cy
    local saW = 65
    local selfActions = {
        { name = "DV", cmd = "dv", minLevel = 1 },
        { name = "Veh", cmd = "veh_self", minLevel = 2 },
        { name = "DV All", cmd = "dvall", minLevel = 2 },
        { name = "Announce", cmd = "announce", minLevel = 5 },
    }
    local saX = rx
    for i, a in ipairs(selfActions) do
        if AdminPanel.myLevel >= a.minLevel then
            if isMouseIn(saX, selfY, saW, 20) then
                if a.cmd == "dvall" then
                    triggerServerEvent("core:admin-panel-action", localPlayer, toJSON({
                        action = "dvall", targetId = 0, extra = {}
                    }))
                elseif a.cmd == "veh_self" then
                    showInputDialog("Vehicle model (ID or name):", function(text)
                        if text and text ~= "" then
                            triggerServerEvent("core:admin-panel-action", localPlayer, toJSON({
                                action = "veh", targetId = 0, extra = { model = text }
                            }))
                        end
                    end)
                    return
                elseif a.cmd == "announce" then
                    showInputDialog("Announcement text:", function(text)
                        if text and text ~= "" then
                            triggerServerEvent("core:admin-panel-action", localPlayer, toJSON({
                                action = "announce", targetId = 0, extra = { text = text }
                            }))
                        end
                    end)
                    return
                else
                    triggerServerEvent("core:admin-panel-action", localPlayer, toJSON({
                        action = a.cmd, targetId = 0, extra = {}
                    }))
                end
                AdminPanel.close()
                return
            end
            saX = saX + saW + 5
        end
    end

    -- Action click
    if AdminPanel.selectedPlayer then
        local rx, ry, rw = lx + lw + 15, py + 95, pw * 0.6 - 15
        local actions = getPlayerActions(AdminPanel.myLevel)
        local bx, by = rx, ry
        local bw, bh = (rw - 10) / 2, 30
        for i, a in ipairs(actions) do
            local ax = bx + ((i - 1) % 2) * (bw + 5)
            local ay = by + math.floor((i - 1) / 2) * (bh + 5)
            if isMouseIn(ax, ay, bw, bh) then
                if a.cmd == "msg" then
                    showInputDialog("Message to " .. AdminPanel.selectedPlayer.name, function(text)
                        if text and text ~= "" then
                            triggerServerEvent("core:admin-panel-action", localPlayer, toJSON({
                                action = "msg", targetId = AdminPanel.selectedPlayer.charId, extra = { reason = text }
                            }))
                        end
                    end)
                elseif a.cmd == "ban" then
                    showInputDialog("Ban " .. AdminPanel.selectedPlayer.name .. " - Reason:", function(text)
                        triggerServerEvent("core:admin-panel-action", localPlayer, toJSON({
                            action = "ban", targetId = AdminPanel.selectedPlayer.charId, extra = { reason = text or "Banned" }
                        }))
                        AdminPanel.close()
                    end)
                elseif a.cmd == "kick" then
                    showInputDialog("Kick " .. AdminPanel.selectedPlayer.name .. " - Reason:", function(text)
                        triggerServerEvent("core:admin-panel-action", localPlayer, toJSON({
                            action = "kick", targetId = AdminPanel.selectedPlayer.charId, extra = { reason = text or "Kicked" }
                        }))
                        AdminPanel.close()
                    end)
                elseif a.cmd == "skin" then
                    showInputDialog("Skin ID for " .. AdminPanel.selectedPlayer.name .. ":", function(text)
                        if text and text ~= "" then
                            triggerServerEvent("core:admin-panel-action", localPlayer, toJSON({
                                action = "skin", targetId = AdminPanel.selectedPlayer.charId, extra = { skin = text }
                            }))
                            AdminPanel.close()
                        end
                    end)
                else
                    triggerServerEvent("core:admin-panel-action", localPlayer, toJSON({
                        action = a.cmd, targetId = AdminPanel.selectedPlayer.charId, extra = {}
                    }))
                    if a.cmd ~= "spectate" then
                        AdminPanel.close()
                    end
                end
                return
            end
        end
    end
end

-- Text input from keyboard
addEventHandler("onClientKey", root, function(key, press)
    if not AdminPanel.showInput then return end
    if not press then return end

    if key == "backspace" then
        AdminPanel.inputText = AdminPanel.inputText:sub(1, -2)
    elseif key == "enter" then
        if AdminPanel.inputCallback then
            AdminPanel.inputCallback(AdminPanel.inputText)
        end
        AdminPanel.showInput = false
        AdminPanel.inputCallback = nil
    elseif #AdminPanel.inputText < 200 then
        if #key == 1 then
            AdminPanel.inputText = AdminPanel.inputText .. key
        end
    end
end)

-- Reports
addEvent("core:admin-panel-report", true)
addEventHandler("core:admin-panel-report", root, function(playerName, text)
    table.insert(reports, { text = playerName .. ": " .. text, time = getTickCount() })
    if #reports > 10 then table.remove(reports, 1) end
end)

function AdminPanel.updatePlayers(players)
    AdminPanel.players = players or {}
end

addEvent("core:admin-panel-playerlist", true)
addEventHandler("core:admin-panel-playerlist", root, function(players)
    AdminPanel.updatePlayers(players)
end)

-- Toast notifications
local toasts = {}
addEvent("core:admin-panel-toast", true)
addEventHandler("core:admin-panel-toast", root, function(msg, typ)
    table.insert(toasts, { msg = msg, typ = typ or "info", time = getTickCount() })
    if #toasts > 5 then table.remove(toasts, 1) end
end)

addEventHandler("onClientRender", root, function()
    local now = getTickCount()
    for i = #toasts, 1, -1 do
        local t = toasts[i]
        if now - t.time > 4000 then
            table.remove(toasts, i)
        end
    end
    local sx, sy = guiGetScreenSize()
    local ty = sy * 0.85
    for i, t in ipairs(toasts) do
        local alpha = math.min(255, (4000 - (now - t.time)) / 4000 * 255)
        local r, g, b = 255, 255, 255
        if t.typ == "error" then r, g, b = 255, 60, 60
        elseif t.typ == "success" then r, g, b = 60, 255, 60
        elseif t.typ == "info" then r, g, b = 60, 180, 255
        end
        local tw = dxGetTextWidth(t.msg, 0.7, "default-bold") + 20
        dxDrawRectangle(sx / 2 - tw / 2, ty - (i - 1) * 30, tw, 26, tocolor(15, 15, 25, alpha * 0.85))
        dxDrawText(t.msg, sx / 2 - tw / 2, ty - (i - 1) * 30, tw, 26, tocolor(r, g, b, alpha), 0.7, "default-bold", "center", "center")
    end
end)

-- FiveM-style notifications
local notifications = {}
addEvent("core:notification", true)
addEventHandler("core:notification", root, function(msg)
    table.insert(notifications, { msg = msg, time = getTickCount(), alpha = 0 })
    if #notifications > 5 then table.remove(notifications, 1) end
end)

addEventHandler("onClientRender", root, function()
    local now = getTickCount()
    for i = #notifications, 1, -1 do
        local n = notifications[i]
        local elapsed = now - n.time
        if elapsed > 7000 then
            table.remove(notifications, i)
        elseif elapsed > 6000 then
            n.alpha = math.max(0, (7000 - elapsed) / 1000 * 255)
        elseif elapsed < 300 then
            n.alpha = math.min(255, elapsed / 300 * 255)
        else
            n.alpha = 255
        end
    end
    local sx, sy = guiGetScreenSize()
    local nx, ny = sx - 350, sy * 0.15
    for i, n in ipairs(notifications) do
        local ay = ny + (i - 1) * 75
        local w = 320
        local h = 65
        local a = math.floor(n.alpha)
        dxDrawRectangle(nx, ay, w, h, tocolor(20, 20, 35, a * 0.9))
        dxDrawRectangle(nx, ay, 4, h, tocolor(255, 170, 0, a))
        dxDrawText(n.msg, nx + 14, ay + 8, nx + w - 14, ay + h - 8, tocolor(255, 255, 255, a), 0.7, "default-bold", "left", "center", true, false, false, true)
    end
end)

addEventHandler("onClientResourceStart", resourceRoot, function()
    bindKey(AdminPanel.bindKey, "down", AdminPanel.toggle)
end)

addEventHandler("onClientResourceStop", resourceRoot, function()
    unbindKey(AdminPanel.bindKey, "down", AdminPanel.toggle)
end)
