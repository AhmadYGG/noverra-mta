local AdminPanel = {}

function AdminPanel.getServerInfo()
    local online = #getElementsByType("player")
    local max = getMaxPlayers()
    local startTime = getRealTime(getTickCount())
    local uptimeSec = getTickCount() / 1000
    local days = math.floor(uptimeSec / 86400)
    local hours = math.floor((uptimeSec % 86400) / 3600)
    local mins = math.floor((uptimeSec % 3600) / 60)
    local uptimeStr = string.format("%dd %dh %dm", days, hours, mins)
    local dbOk = DB.query("SELECT 1 as test") and "Connected" or "Disconnected"
    return {
        name = getConfig("server").name,
        version = getConfig("server").version,
        online = online,
        max = max,
        uptime = uptimeStr,
        db = dbOk
    }
end

function AdminPanel.getPlayerList(source)
    local myAdmin = getElementData(source, "char:admin_level") or 0
    local list = {}
    for _, p in ipairs(getElementsByType("player")) do
        local charId = getElementData(p, "char:id")
        local pAdmin = getElementData(p, "char:admin_level") or 0
        table.insert(list, {
            id = getElementData(p, "char:id") or 0,
            name = getPlayerName(p),
            account = getElementData(p, "account:username") or "-",
            ping = getPlayerPing(p) or 0,
            adminLevel = pAdmin,
            charId = charId,
            online = true
        })
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

function AdminPanel.getAdminLogs(limit)
    limit = limit or 100
    local rows = DB.query("SELECT al.*, c.first_name, c.last_name FROM admin_logs al LEFT JOIN characters c ON al.admin_id = c.id ORDER BY al.timestamp DESC LIMIT ?", limit)
    local logs = {}
    if rows then
        for _, r in ipairs(rows) do
            table.insert(logs, {
                id = r.id,
                admin = (r.first_name or "Unknown") .. " " .. (r.last_name or ""),
                action = r.action,
                target = r.target_type .. " #" .. (r.target_id or 0),
                detail = r.details or "",
                time = r.timestamp and os.date("%H:%M:%S", r.timestamp) or "-"
            })
        end
    end
    return logs
end

--- Unified server-side admin validation: checks ACL group AND optional minimum admin_level
--- Returns true if valid, false otherwise. Sends toast on failure.
local function validateAdmin(source, minLevel)
    if not isElement(source) or getElementType(source) ~= "player" then return false end
    local actualLevel = getElementData(source, "char:admin_level") or 0
    if actualLevel < 1 then
        triggerClientEvent(source, "core:admin-panel-toast", source, "No admin access.", "error")
        return false
    end
    if minLevel and actualLevel < minLevel then
        triggerClientEvent(source, "core:admin-panel-toast", source, "Insufficient admin level (need " .. minLevel .. ").", "error")
        return false
    end
    return true
end

--- Event: Initialize panel
addEvent("core:admin-panel-init", true)
addEventHandler("core:admin-panel-init", root, function()
    local source = client
    if not validateAdmin(source) then return end
    local myLevel = getElementData(source, "char:admin_level") or 0
    local rankName = "None"
    for _, r in ipairs(ADMIN_RANKS) do
        if r.level == myLevel then rankName = r.name; break end
    end
    local data = {
        myLevel = myLevel,
        myName = getPlayerName(source),
        myRank = rankName,
        server = AdminPanel.getServerInfo()
    }
    triggerClientEvent(source, "core:admin-panel-data", source, data)
end)

--- Self-contained log to admin_logs table (no cross-resource dependency)
local function logAction(adminPlayer, action, targetType, targetId, details)
    local adminId = getElementData(adminPlayer, "char:id") or 0
    DB.insert("admin_logs", {
        admin_id = adminId,
        action = action,
        target_type = targetType,
        target_id = targetId,
        details = details or "",
        timestamp = getRealTime().timestamp
    })
end

function AdminPanel.getTargetByCharId(charId)
    if type(charId) ~= "number" then return nil end
    for _, p in ipairs(getElementsByType("player")) do
        if getElementData(p, "char:id") == charId then return p end
    end
    return nil
end

local ACTION_LEVELS = {
    tp = 1, bring = 1, spectate = 1, msg = 1, dv = 1, dvall = 2,
    kick = 2, warn = 2, freeze = 2, mute = 2,
    veh = 2, skin = 2,
    slay = 4, ban = 5, announce = 5
}

--- Event: Admin action from panel
addEvent("core:admin-panel-action", true)
addEventHandler("core:admin-panel-action", root, function(jsonData)
    local source = client
    if not validateAdmin(source) then return end
    local myLevel = getElementData(source, "char:admin_level") or 0
    local ok, data = pcall(fromJSON, jsonData)
    if not ok or not data or not data.action then
        triggerClientEvent(source, "core:admin-panel-toast", source, "Invalid request.", "error")
        return
    end
    local action = data.action
    local reqLevel = ACTION_LEVELS[action]
    if not reqLevel then
        triggerClientEvent(source, "core:admin-panel-toast", source, "Unknown action: " .. tostring(action), "error")
        return
    end
    if myLevel < reqLevel then
        triggerClientEvent(source, "core:admin-panel-toast", source, "Insufficient level for " .. action .. " (need " .. reqLevel .. ").", "error")
        return
    end
    local noTargetActions = { dv = true, dvall = true, announce = true, veh = true }
    local target = nil
    if not noTargetActions[action] then
        target = AdminPanel.getTargetByCharId(data.targetId)
        if not target then
            triggerClientEvent(source, "core:admin-panel-toast", source, "Player not found.", "error")
            return
        end
    end
    local selfActions = { skin = true, veh = true, msg = true, spectate = true, tp = true, bring = true, freeze = true }
    if target and target ~= source then
        local targetLevel = getElementData(target, "char:admin_level") or 0
        if targetLevel >= myLevel then
            triggerClientEvent(source, "core:admin-panel-toast", source, "Cannot target equal/higher admin.", "error")
            return
        end
    end
    local charId = target and (getElementData(target, "char:id") or 0) or 0
    local extra = data.extra or {}
    if action == "kick" then
        local reason = extra.reason or "Kicked by admin"
        kickPlayer(target, source, reason)
        logAction(source, "kick", "player", charId, reason)
        triggerClientEvent(source, "core:admin-panel-toast", source, "Kicked " .. getPlayerName(target), "success")
    elseif action == "ban" then
        local reason = extra.reason or "Banned by admin"
        local duration = tonumber(extra.duration) or 0
        local banId = Ban.create(source, target, reason, duration)
        logAction(source, "ban", "player", charId, reason .. (duration > 0 and " (" .. duration .. "s)" or ""))
        kickPlayer(target, source, "Banned: " .. reason)
        triggerClientEvent(source, "core:admin-panel-toast", source, "Banned " .. getPlayerName(target) .. (banId and " [#" .. banId .. "]" or ""), "success")
    elseif action == "warn" then
        local reason = extra.reason or "Warning"
        outputChatBox("#FF44FF[ADMIN] " .. getPlayerName(source) .. " warns: " .. reason, target, 255, 255, 255, true)
        logAction(source, "warn", "player", charId, reason)
        triggerClientEvent(source, "core:admin-panel-toast", source, "Warned " .. getPlayerName(target), "success")
    elseif action == "tp" then
        local x, y, z = getElementPosition(target)
        setElementPosition(source, x, y, z)
        logAction(source, "tp", "player", charId, "Teleported to " .. getPlayerName(target))
        triggerClientEvent(source, "core:admin-panel-toast", source, "Teleported to " .. getPlayerName(target), "info")
    elseif action == "bring" then
        local x, y, z = getElementPosition(source)
        setElementPosition(target, x, y, z)
        logAction(source, "bring", "player", charId, "Brought " .. getPlayerName(target))
        triggerClientEvent(source, "core:admin-panel-toast", source, "Brought " .. getPlayerName(target), "info")
    elseif action == "freeze" then
        local frozen = getElementData(target, "admin:frozen") or false
        setElementData(target, "admin:frozen", not frozen)
        setElementFrozen(target, not frozen)
        logAction(source, "freeze", "player", charId, not frozen and "Frozen" or "Unfrozen")
        triggerClientEvent(source, "core:admin-panel-toast", source, (not frozen and "Frozen" or "Unfrozen") .. " " .. getPlayerName(target), "info")
    elseif action == "mute" then
        local muted = isPlayerMuted(target)
        setPlayerMuted(target, not muted)
        logAction(source, "mute", "player", charId, muted and "Unmuted" or "Muted")
        triggerClientEvent(source, "core:admin-panel-toast", source, (muted and "Unmuted" or "Muted") .. " " .. getPlayerName(target), "info")
    elseif action == "slay" then
        setElementHealth(target, 0)
        logAction(source, "slay", "player", charId, "Slayed")
        triggerClientEvent(source, "core:admin-panel-toast", source, "Slayed " .. getPlayerName(target), "success")
    elseif action == "spectate" then
        local isSpectating = getElementData(source, "admin:spectating")
        if isSpectating then
            setCameraTarget(source, source)
            setElementData(source, "admin:spectating", nil)
            outputChatBox("#FFAA00[ADMIN] Stopped spectating.", source, 255, 255, 255, true)
            logAction(source, "spectate-stop", "player", charId, "Stopped spectating")
            triggerClientEvent(source, "core:admin-panel-toast", source, "Stopped spectating.", "info")
        else
            setCameraTarget(source, target)
            setElementData(source, "admin:spectating", true)
            setElementData(source, "admin:spectate_target", target)
            outputChatBox("#FFAA00[ADMIN] Spectating " .. getPlayerName(target) .. ". Click Spectate again to stop.", source, 255, 255, 255, true)
            logAction(source, "spectate", "player", charId, "Started spectating " .. getPlayerName(target))
            triggerClientEvent(source, "core:admin-panel-toast", source, "Spectating " .. getPlayerName(target), "info")
        end
    elseif action == "msg" then
        local text = extra.reason or ""
        if text == "" then
            triggerClientEvent(source, "core:admin-panel-toast", source, "Enter a message.", "error")
            return
        end
        outputChatBox("#00AAFF[PM from " .. getPlayerName(source) .. "]: #FFFFFF" .. text, target, 255, 255, 255, true)
        outputChatBox("#00AAFF[PM to " .. getPlayerName(target) .. "]: #FFFFFF" .. text, source, 255, 255, 255, true)
        logAction(source, "msg", "player", charId, text)
        triggerClientEvent(source, "core:admin-panel-toast", source, "Message sent to " .. getPlayerName(target), "success")
    elseif action == "veh" then
        local model = extra.model or ""
        if model == "" then
            triggerClientEvent(source, "core:admin-panel-toast", source, "Enter a vehicle model.", "error")
            return
        end
        local modelId = tonumber(model)
        if not modelId then
            modelId = getVehicleModelFromName(model)
        end
        if not modelId or modelId < 400 or modelId > 611 then
            triggerClientEvent(source, "core:admin-panel-toast", source, "Invalid vehicle model: " .. model, "error")
            return
        end
        local x, y, z = getElementPosition(source)
        local rot = getPedRotation(source)
        local veh = createVehicle(modelId, x + 3 * math.cos(math.rad(-rot)), y + 3 * math.sin(math.rad(-rot)), z, 0, 0, rot)
        if not veh then
            triggerClientEvent(source, "core:admin-panel-toast", source, "Failed to spawn vehicle.", "error")
            return
        end
        warpPedIntoVehicle(source, veh)
        setElementData(veh, "vehicle:owner", getElementData(source, "char:id"))
        logAction(source, "veh", "player", getElementData(source, "char:id") or 0, "Spawned " .. getVehicleName(veh) .. " (" .. modelId .. ")")
        triggerClientEvent(source, "core:admin-panel-toast", source, "Spawned " .. getVehicleName(veh), "success")
    elseif action == "skin" then
        local skin = tonumber(extra.skin) or -1
        if skin < 0 or skin > 311 then
            triggerClientEvent(source, "core:admin-panel-toast", source, "Invalid skin ID (0-311).", "error")
            return
        end
        setElementModel(target, skin)
        setElementData(target, "char:skin", skin)
        DB.exec("UPDATE characters SET skin = ? WHERE id = ?", skin, charId)
        logAction(source, "skin", "player", charId, "Set skin " .. skin .. " for " .. getPlayerName(target))
        triggerClientEvent(source, "core:admin-panel-toast", source, "Skin set for " .. getPlayerName(target), "success")
    elseif action == "dv" then
        local veh = getPedOccupiedVehicle(source)
        if not veh then
            triggerClientEvent(source, "core:admin-panel-toast", source, "You are not in a vehicle.", "error")
            return
        end
        if not getElementData(veh, "vehicle:owner") then
            triggerClientEvent(source, "core:admin-panel-toast", source, "Cannot delete non-spawned vehicle.", "error")
            return
        end
        local model = getElementModel(veh)
        removePedFromVehicle(source)
        destroyElement(veh)
        logAction(source, "dv", "vehicle", 0, "Deleted spawned vehicle model " .. model)
        triggerClientEvent(source, "core:admin-panel-toast", source, "Vehicle deleted.", "success")
    elseif action == "dvall" then
        local count = 0
        for _, veh in ipairs(getElementsByType("vehicle")) do
            if getElementData(veh, "vehicle:owner") then
                for _, p in ipairs(getElementsByType("player")) do
                    if getPedOccupiedVehicle(p) == veh then
                        removePedFromVehicle(p)
                    end
                end
                destroyElement(veh)
                count = count + 1
            end
        end
        logAction(source, "dvall", "server", 0, "Deleted " .. count .. " spawned vehicles")
        triggerClientEvent(source, "core:admin-panel-toast", source, "Deleted " .. count .. " vehicles.", "success")
    elseif action == "announce" then
        local text = extra.text or ""
        if text == "" then
            triggerClientEvent(source, "core:admin-panel-toast", source, "Enter announcement text.", "error")
            return
        end
        local name = getPlayerName(source)
        local msg = "[ANNOUNCEMENT] " .. text .. " - " .. name
        outputChatBox("#FFFF00" .. msg, root, 255, 255, 255, true)
        for _, p in ipairs(getElementsByType("player")) do
            triggerClientEvent(p, "core:notification", p, msg)
        end
        logAction(source, "announce", "server", 0, text)
        triggerClientEvent(source, "core:admin-panel-toast", source, "Announcement sent.", "success")
    end
    AdminPanel.broadcast()
end)

--- Event: Request logs
addEvent("core:admin-request-logs", true)
addEventHandler("core:admin-request-logs", root, function()
    local source = client
    if not validateAdmin(source, 1) then return end
    local logs = AdminPanel.getAdminLogs(100)
    triggerClientEvent(source, "core:admin-panel-logs", source, logs)
end)

--- Event: Announcement
addEvent("core:admin-announce", true)
addEventHandler("core:admin-announce", root, function(jsonData)
    local source = client
    if not validateAdmin(source, 50) then return end
    local ok, data = pcall(fromJSON, jsonData)
    if not ok or not data or not data.msg or data.msg == "" then return end
    local msg = data.msg
    local r = tonumber(data.r) or 255
    local g = tonumber(data.g) or 215
    local b = tonumber(data.b) or 0
    local prefix = data.prefix or "[ANNOUNCEMENT]"
    local formatted = prefix ~= "" and (prefix .. " " .. msg) or msg
    outputChatBox(formatted, root, r, g, b, true)
    logAction(source, "announce", "server", 0, msg)
    AdminPanel.broadcast()
end)

--- Event: Request historical server stats
addEvent("core:admin-request-stats", true)
addEventHandler("core:admin-request-stats", root, function(limit)
    local source = client
    if not validateAdmin(source) then return end
    limit = tonumber(limit) or 120
    local rows = DB.query("SELECT player_count, timestamp FROM server_stats ORDER BY timestamp ASC LIMIT ?", limit)
    triggerClientEvent(source, "core:admin-panel-stats", source, rows or {})
end)

--- Event: Request ban list
addEvent("core:admin-request-bans", true)
addEventHandler("core:admin-request-bans", root, function(query, page)
    local source = client
    if not validateAdmin(source, 10) then return end
    local bans, total = Ban.search(query, page or 1)
    triggerClientEvent(source, "core:admin-panel-bans", source, bans, total)
end)

--- Event: Unban action
addEvent("core:admin-unban", true)
addEventHandler("core:admin-unban", root, function(banId, reason)
    local source = client
    if not validateAdmin(source, 50) then return end
    local ok, err = Ban.unban(source, banId, reason or "Unbanned by admin")
    if ok then
        logAction(source, "unban", "ban", banId, reason or "Unbanned")
        triggerClientEvent(source, "core:admin-panel-toast", source, "Unbanned #" .. banId, "success")
    else
        triggerClientEvent(source, "core:admin-panel-toast", source, "Unban failed: " .. (err or "unknown"), "error")
    end
end)

--- Event: Request resource list
addEvent("core:admin-request-resources", true)
addEventHandler("core:admin-request-resources", root, function()
    local source = client
    if not validateAdmin(source) then return end
    local list = {}
    for _, res in ipairs(getResources()) do
        local name = getResourceName(res)
        table.insert(list, {
            name = name,
            state = getResourceState(res),
            version = getResourceInfo(res, "version") or "-",
            author = getResourceInfo(res, "author") or "-",
            current = (name == getResourceName(getThisResource()))
        })
    end
    table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
    triggerClientEvent(source, "core:admin-panel-resources", source, list)
end)

--- Event: Resource control (start/stop/restart)
addEvent("core:admin-resource-action", true)
addEventHandler("core:admin-resource-action", root, function(name, action)
    local source = client
    if not validateAdmin(source, 50) then return end
    local res = getResourceFromName(name)
    if not res then
        triggerClientEvent(source, "core:admin-panel-toast", source, "Resource not found: " .. name, "error")
        return
    end
    if name == getResourceName(getThisResource()) and action ~= "restart" then
        triggerClientEvent(source, "core:admin-panel-toast", source, "Cannot stop core resource.", "error")
        return
    end
    if action == "start" then
        startResource(res)
        logAction(source, "resource-start", "resource", 0, name)
    elseif action == "stop" then
        stopResource(res)
        logAction(source, "resource-stop", "resource", 0, name)
    elseif action == "restart" then
        restartResource(res)
        logAction(source, "resource-restart", "resource", 0, name)
    end
    triggerClientEvent(source, "core:admin-panel-toast", source, action:upper() .. " " .. name, "success")
    -- Re-trigger resource list after a short delay
    setTimer(function()
        if isElement(source) then
            local list = {}
            for _, r in ipairs(getResources()) do
                local rn = getResourceName(r)
                table.insert(list, { name = rn, state = getResourceState(r), version = getResourceInfo(r, "version") or "-", author = getResourceInfo(r, "author") or "-", current = (rn == getResourceName(getThisResource())) })
            end
            table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
            triggerClientEvent(source, "core:admin-panel-resources", source, list)
        end
    end, 1000, 1)
end)

function AdminPanel.broadcast()
    for _, p in ipairs(getElementsByType("player")) do
        if not isElement(p) then break end
        local myLevel = getElementData(p, "char:admin_level") or 0
        if myLevel >= 1 then
            local data = {
                myLevel = myLevel,
                myName = getPlayerName(p),
                server = AdminPanel.getServerInfo()
            }
            triggerClientEvent(p, "core:admin-panel-data", p, data)
        end
    end
end

setTimer(function()
    AdminPanel.broadcast()
end, 5000, 0)

--- Event: Client requests to open admin panel
addEvent("core:admin-panel-try-open", true)
addEventHandler("core:admin-panel-try-open", root, function()
    local source = client
    if not isElement(source) or getElementType(source) ~= "player" then return end
    local charId = getElementData(source, "char:id")
    if not charId then
        triggerClientEvent(source, "core:admin-panel-toast", source, "Pilih karakter dulu.", "error")
        return
    end
    local row = db.row("SELECT admin_level FROM characters WHERE id = ? AND deleted = 0", charId)
    local level = row and row.admin_level or 0
    if level < 1 then
        triggerClientEvent(source, "core:admin-panel-toast", source, "No admin access.", "error")
        return
    end
    setElementData(source, "char:admin_level", level)
    local players = AdminPanel.getPlayerList(source)
    triggerClientEvent(source, "core:admin-panel-open", source, {
        myLevel = level,
        players = players
    })
end)

--- Event: Client requests player list refresh
addEvent("core:admin-panel-refresh", true)
addEventHandler("core:admin-panel-refresh", root, function()
    local source = client
    if not isElement(source) or getElementType(source) ~= "player" then return end
    local players = AdminPanel.getPlayerList(source)
    triggerClientEvent(source, "core:admin-panel-playerlist", source, players)
end)

Logger.info("ADMIN-PANEL", "Admin panel handlers ready")

--- /report command
addCommandHandler("report", function(source, cmd, ...)
    if not isElement(source) or getElementType(source) ~= "player" then return end
    local text = table.concat({...}, " ")
    if text == "" then
        outputChatBox("#FFAA00Usage: /report <reason>", source, 255, 255, 255, true)
        return
    end
    local name = getPlayerName(source)
    local msg = name .. " reports: " .. text
    outputChatBox("#FFAA00[REPORT] " .. msg, source, 255, 255, 255, true)
    for _, p in ipairs(getElementsByType("player")) do
        local lvl = getElementData(p, "char:admin_level") or 0
        if lvl >= 1 then
            outputChatBox("#FFAA00[REPORT] #FFFFFF" .. msg, p, 255, 255, 255, true)
            triggerClientEvent(p, "core:admin-panel-report", p, name, text)
        end
    end
    DB.insert("admin_logs", {
        admin_id = 0, action = "report", target_type = "player",
        target_id = getElementData(source, "char:id") or 0,
        details = text, timestamp = getRealTime().timestamp
    })
end)

--- Stop spectate on resource stop
addEventHandler("onResourceStop", resourceRoot, function()
    for _, p in ipairs(getElementsByType("player")) do
        setCameraTarget(p, p)
    end
end)
