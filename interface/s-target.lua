addEvent("core:target-player-interact", true)
addEventHandler("core:target-player-interact", root, function(target)
    if not isElement(target) or getElementType(target) ~= "player" then return end
    local srcName = getPlayerName(source):gsub("_", " ")
    local tgtName = getPlayerName(target):gsub("_", " ")
    outputChatBox(string.format("%s approaches you.", srcName), target, 255, 255, 255, true)
    outputChatBox(string.format("You approach %s.", tgtName), source, 200, 200, 255, true)
end)

addEvent("core:target-vehicle-check", true)
addEventHandler("core:target-vehicle-check", root, function(vehicle)
    if not isElement(vehicle) or getElementType(vehicle) ~= "vehicle" then return end
    local vname = getVehicleName(vehicle)
    local health = getElementHealth(vehicle)
    local engine = getVehicleEngineState(vehicle) and "ON" or "OFF"
    local locked = getVehicleLocked(vehicle) and "Locked" or "Unlocked"
    local plate = getVehiclePlateText(vehicle) or "N/A"
    local x, y, z = getElementPosition(vehicle)
    local zone = getZoneName(x, y, z) or "Unknown"
    outputChatBox(string.format("=== %s Check ===", vname), source, 255, 215, 0, true)
    outputChatBox(string.format("Plate: %s | Engine: %s | Status: %s", plate, engine, locked), source, 200, 200, 255, true)
    outputChatBox(string.format("Health: %.0f%% | Location: %s", health, zone), source, 200, 200, 255, true)
end)

addEvent("core:target-ped-interact", true)
addEventHandler("core:target-ped-interact", root, function(ped)
    if not isElement(ped) or getElementType(ped) ~= "ped" then return end
    local pedName = getElementData(ped, "name") or "Stranger"
    outputChatBox(string.format("%s greets you.", getPlayerName(source):gsub("_", " ")), ped, 255, 255, 255, true)
end)

addEvent("core:target-object-interact", true)
addEventHandler("core:target-object-interact", root, function(obj)
    if not isElement(obj) or getElementType(obj) ~= "object" then return end
    local objName = getElementData(obj, "name") or getElementID(obj) or "Object"
    local x, y, z = getElementPosition(obj)
    local zone = getZoneName(x, y, z) or "Unknown"
    outputChatBox(string.format("You examine %s in %s.", objName, zone), source, 200, 200, 255, true)
end)

addEvent("core:target-label-interact", true)
addEventHandler("core:target-label-interact", root, function(labelText)
    outputChatBox(string.format("Interaction: %s", tostring(labelText)), source, 200, 200, 255, true)
end)

addEvent("core:target-custom-action", true)
addEventHandler("core:target-custom-action", root, function(actionType, label)
    outputChatBox(string.format("Action: %s (%s)", tostring(label), tostring(actionType)), source, 200, 200, 255, true)
end)
