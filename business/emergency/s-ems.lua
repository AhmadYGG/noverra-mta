local EMS = {}

function EMS.heal(source, target)
    if not Police.isEMS(source) then
        sendMessage(source, "error", "Kamu bukan EMS.")
        return false
    end
    local sx, sy, sz = getElementPosition(source)
    local tx, ty, tz = getElementPosition(target)
    if distance3D(sx, sy, sz, tx, ty, tz) > 3 then
        sendMessage(source, "error", "Terlalu jauh.")
        return false
    end
    local health = getElementHealth(target)
    setElementHealth(target, math.min(health + 50, 100))
    sendMessage(source, "success", string.format("Menyembuhkan %s (+50 HP)", Util.getFullName(target)))
    sendMessage(target, "success", string.format("Disembuhkan oleh %s (+50 HP)", Util.getFullName(source)))
    return true
end

function EMS.revive(source, target)
    if not Police.isEMS(source) then
        sendMessage(source, "error", "Kamu bukan EMS.")
        return false
    end
    if isPedDead(target) then
        local x, y, z = getElementPosition(target)
        spawnPlayer(target, x, y, z, 0, getElementModel(target), 0, 0)
        setElementHealth(target, 50)
        setCameraTarget(target, target)
        fadeCamera(target, true, 1)
        sendMessage(source, "success", string.format("Membangkitkan %s", Util.getFullName(target)))
        sendMessage(target, "success", "Kamu dibangkitkan oleh EMS.")
        Logger.info("EMS", "%s revived %s", Util.getFullName(source), Util.getFullName(target))
        return true
    else
        sendMessage(source, "error", "Target masih hidup.")
        return false
    end
end

addEvent("mochi:ems-heal", true)
addEventHandler("mochi:ems-heal", root, function(target)
    EMS.heal(client, target)
end)

addEvent("mochi:ems-revive", true)
addEventHandler("mochi:ems-revive", root, function(target)
    EMS.revive(client, target)
end)
