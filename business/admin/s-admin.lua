Admin = {}

function Admin.hasPermission(source, level)
    return hasAdminLevel(source, level)
end

function Admin.getRankName(level)
    for _, rank in ipairs(ADMIN_RANKS) do
        if rank.permission <= level then
            return rank.name
        end
    end
    return "None"
end

function Admin.setAdmin(source, target, level)
    if not Admin.hasPermission(source, 100) then
        sendMessage(source, "error", "Kamu tidak memiliki izin.")
        return false
    end
    local targetAdmin = getElementData(target, "char:admin_level") or 0
    local myAdmin = getElementData(source, "char:admin_level") or 0
    if targetAdmin >= myAdmin then
        sendMessage(source, "error", "Tidak bisa mengubah admin player dengan level >= kamu.")
        return false
    end
    local charId = getCharacterId(target)
    if not charId then return false end
    db.exec("UPDATE characters SET admin_level = ? WHERE id = ?", level, charId)
    setElementData(target, "char:admin_level", level)
    local rankName = Admin.getRankName(level)
    sendMessage(source, "success", string.format("%s sekarang %s", Util.getFullName(target), rankName))
    sendMessage(target, "admin", string.format("Kamu sekarang %s oleh %s", rankName, Util.getFullName(source)))
    Admin.log(source, "setadmin", "character", charId, string.format("Set level %d (%s)", level, rankName))
    return true
end

function Admin.kick(source, target, reason)
    if not Admin.hasPermission(source, 10) then
        sendMessage(source, "error", "Kamu tidak memiliki izin.")
        return false
    end
    reason = reason or "Tidak ada alasan"
    local targetAdmin = getElementData(target, "char:admin_level") or 0
    local myAdmin = getElementData(source, "char:admin_level") or 0
    if targetAdmin >= myAdmin then
        sendMessage(source, "error", "Tidak bisa kick admin dengan level >= kamu.")
        return false
    end
    sendToAdmins(string.format("%s mengkick %s (%s)", Util.getFullName(source), Util.getFullName(target), reason))
    sendMessage(target, "error", string.format("Kamu dikick oleh %s: %s", Util.getFullName(source), reason))
    Admin.log(source, "kick", "player", getCharacterId(target) or 0, reason)
    kickPlayer(target, source, reason)
    return true
end

function Admin.ban(source, target, reason, days)
    if not Admin.hasPermission(source, 50) then
        sendMessage(source, "error", "Kamu tidak memiliki izin.")
        return false
    end
    reason = reason or "Melanggar aturan"
    days = days or 0
    local targetAdmin = getElementData(target, "char:admin_level") or 0
    local myAdmin = getElementData(source, "char:admin_level") or 0
    if targetAdmin >= myAdmin then
        sendMessage(source, "error", "Tidak bisa ban admin dengan level >= kamu.")
        return false
    end
    local accountId = getAccountId(target)
    if accountId then
        db.exec("UPDATE accounts SET banned = 1, ban_reason = ? WHERE id = ?", reason, accountId)
    end
    sendToAdmins(string.format("%s memban %s (%s)", Util.getFullName(source), Util.getFullName(target), reason))
    Admin.log(source, "ban", "player", getCharacterId(target) or 0, reason .. " (" .. days .. " hari)")
    kickPlayer(target, source, "Banned: " .. reason)
    return true
end

function Admin.banIP(source, ip, reason)
    if not Admin.hasPermission(source, 100) then return false end
    reason = reason or "IP Ban"
    Admin.log(source, "banip", "ip", 0, ip .. " - " .. reason)
    sendToAdmins(string.format("%s memban IP %s (%s)", Util.getFullName(source), ip, reason))
    for _, player in ipairs(getElementsByType("player")) do
        if getPlayerIP(player) == ip then
            kickPlayer(player, source, "IP Banned: " .. reason)
        end
    end
    return true
end

function Admin.teleport(source, target)
    if not Admin.hasPermission(source, 10) then return false end
    local x, y, z = getElementPosition(target)
    setElementPosition(source, x, y, z)
    sendMessage(source, "success", string.format("Teleport ke %s", Util.getFullName(target)))
    Admin.log(source, "tp", "player", getCharacterId(target) or 0, "")
    return true
end

function Admin.goto(source, x, y, z)
    if not Admin.hasPermission(source, 10) then return false end
    setElementPosition(source, x, y, z)
    sendMessage(source, "success", "Teleport selesai.")
    return true
end

function Admin.freeze(source, target)
    if not Admin.hasPermission(source, 10) then return false end
    local frozen = getElementData(target, "admin:frozen") or false
    setElementData(target, "admin:frozen", not frozen)
    setElementFrozen(target, not frozen)
    sendMessage(source, "info", string.format("%s %s", Util.getFullName(target), frozen and "unfreeze" or "freeze"))
    Admin.log(source, "freeze", "player", getCharacterId(target) or 0, tostring(not frozen))
    return true
end

function Admin.slay(source, target)
    if not Admin.hasPermission(source, 50) then return false end
    local targetAdmin = getElementData(target, "char:admin_level") or 0
    local myAdmin = getElementData(source, "char:admin_level") or 0
    if targetAdmin >= myAdmin then
        sendMessage(source, "error", "Tidak bisa slay admin dengan level >= kamu.")
        return false
    end
    setElementHealth(target, 0)
    sendMessage(source, "success", string.format("Slay %s", Util.getFullName(target)))
    Admin.log(source, "slay", "player", getCharacterId(target) or 0, "")
    return true
end

function Admin.spectate(source, target)
    if not Admin.hasPermission(source, 10) then return false end
    setCameraTarget(source, target)
    sendMessage(source, "info", string.format("Spectate %s", Util.getFullName(target)))
    return true
end

function Admin.veh(source, model)
    if not Admin.hasPermission(source, 10) then return false end
    if not model then
        sendMessage(source, "error", "Gunakan: /veh [model]")
        return false
    end
    local x, y, z = getElementPosition(source)
    local veh = createVehicle(tonumber(model) or model, x + 3, y, z)
    if veh then
        warpPedIntoVehicle(source, veh)
        sendMessage(source, "success", "Kendaraan spawn.")
    else
        sendMessage(source, "error", "Model kendaraan tidak valid.")
    end
end

function Admin.warn(source, target, reason)
    if not Admin.hasPermission(source, 10) then return false end
    reason = reason or "Peringatan"
    sendMessage(target, "admin", string.format("PERINGATAN dari %s: %s", Util.getFullName(source), reason))
    sendMessage(source, "success", string.format("Warning %s", Util.getFullName(target)))
    Admin.log(source, "warn", "player", getCharacterId(target) or 0, reason)
    return true
end

function Admin.announce(source, msg)
    if not Admin.hasPermission(source, 50) then return false end
    sendToAll("server", msg)
    Admin.log(source, "announce", "server", 0, msg)
    return true
end

function Admin.log(adminSource, action, targetType, targetId, details)
    local adminId = getCharacterId(adminSource) or 0
    db.insert("admin_logs", {
        admin_id = adminId,
        action = action,
        target_type = targetType,
        target_id = targetId,
        details = details or "",
        timestamp = getRealTime().timestamp
    })
    EventBus.emit(EventBus.EVENTS.ADMIN_ACTION, adminSource, action, targetType, targetId, details)
end

addEvent("mochi:admin-setadmin", true)
addEventHandler("mochi:admin-setadmin", root, function(target, level)
    Admin.setAdmin(client, target, level)
end)

addCommandHandler("setadmin", function(console, _, targetName, level)
    if console ~= root then return end
    if not targetName or not level then
        outputConsole("Gunakan: setadmin [nama_player] [level]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        outputConsole("Player tidak ditemukan.")
        return
    end
    level = tonumber(level) or 0
    local charId = getCharacterId(target)
    if not charId then
        outputConsole("Player belum pilih karakter.")
        return
    end
    db.exec("UPDATE characters SET admin_level = ? WHERE id = ?", level, charId)
    setElementData(target, "char:admin_level", level)
    local rankName = Admin.getRankName(level)
    outputConsole(string.format("%s sekarang %s (level %d)", Util.getFullName(target), rankName, level))
    sendMessage(target, "admin", string.format("Kamu sekarang %s oleh Server Console", rankName))
end)

addEvent("mochi:admin-kick", true)
addEventHandler("mochi:admin-kick", root, function(target, reason)
    Admin.kick(client, target, reason)
end)
