Police = {}

function Police.isPolice(source)
    local job = getElementData(source, "char:job") or 0
    return job == JOB_TYPES.POLICE
end

function Police.isEMS(source)
    local job = getElementData(source, "char:job") or 0
    return job == JOB_TYPES.EMS
end

function Police.frisk(source, target)
    if not Police.isPolice(source) then
        sendMessage(source, "error", "Kamu bukan polisi.")
        return false
    end
    local tx, ty, tz = getElementPosition(target)
    local sx, sy, sz = getElementPosition(source)
    if distance3D(sx, sy, sz, tx, ty, tz) > 5 then
        sendMessage(source, "error", "Terlalu jauh.")
        return false
    end
    local cash = getElementData(target, "char:cash") or 0
    local bank = getElementData(target, "char:bank") or 0
    local name = Util.getFullName(target)
    sendMessage(source, "info", string.format("[FRISK] %s: Cash $%d | Bank $%d", name, cash, bank))
    sendMessage(target, "info", "Kamu sedang digeledah oleh polisi.")
    return true
end

function Police.wanted(source, target, reason, level)
    if not Police.isPolice(source) then
        sendMessage(source, "error", "Kamu bukan polisi.")
        return false
    end
    level = level or 1
    reason = reason or "Tidak ada alasan"
    setElementData(target, "char:wanted", level)
    setElementData(target, "char:wanted_reason", reason)
    setElementData(target, "char:wanted_by", getElementData(source, "char:id"))
    sendToAll("news", string.format("BURON: %s (Level %d) - %s", Util.getFullName(target), level, reason))
    return true
end

function Police.clearWanted(source, target)
    if not Police.isPolice(source) and not hasAdminLevel(source, 1) then
        sendMessage(source, "error", "Kamu bukan polisi/admin.")
        return false
    end
    setElementData(target, "char:wanted", nil)
    setElementData(target, "char:wanted_reason", nil)
    setElementData(target, "char:wanted_by", nil)
    sendMessage(target, "success", "Status buronmu telah dihapus.")
    sendToAdmins(string.format("%s menghapus status buron %s", Util.getFullName(source), Util.getFullName(target)))
    return true
end

function Police.impound(vehicleElement, source)
    if not Police.isPolice(source) then
        sendMessage(source, "error", "Kamu bukan polisi.")
        return false
    end
    local vid = getElementData(vehicleElement, "vehicle:id")
    if not vid then
        sendMessage(source, "error", "Kendaraan tidak terdaftar.")
        return false
    end
    db.exec("UPDATE vehicles SET state = ? WHERE id = ?", VEHICLE_STATES.impounded, vid)
    destroyElement(vehicleElement)
    sendMessage(source, "success", "Kendaraan diimpound.")
    return true
end

addEvent("mochi:police-frisk", true)
addEventHandler("mochi:police-frisk", root, function(target)
    Police.frisk(client, target)
end)

addEvent("mochi:police-wanted", true)
addEventHandler("mochi:police-wanted", root, function(target, reason, level)
    Police.wanted(client, target, reason, level)
end)

addEvent("mochi:police-clear-wanted", true)
addEventHandler("mochi:police-clear-wanted", root, function(target)
    Police.clearWanted(client, target)
end)
