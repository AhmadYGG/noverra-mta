Vehicles = {}
local spawnedVehicles = {}

function Vehicles.getPlayerVehicles(charId)
    return db.query("SELECT * FROM vehicles WHERE owner_id = ? AND state != ?", charId, VEHICLE_STATES.sold)
end

function Vehicles.create(charId, model, color1, color2)
    local count = db.query("SELECT COUNT(*) as cnt FROM vehicles WHERE owner_id = ? AND state != ?", charId, VEHICLE_STATES.sold)
    if count and count[1] and count[1].cnt >= getConfig("limits").vehiclesPerCharacter then
        return false, "Maksimal " .. getConfig("limits").vehiclesPerCharacter .. " kendaraan."
    end
    local plate = Util.generatePlate()
    local id = db.insert("vehicles", {
        owner_id = charId,
        model = model,
        plate = plate,
        color1 = color1 or 0,
        color2 = color2 or 0,
        created_at = getRealTime().timestamp
    })
    if id then
        Logger.info("VEHICLES", "Vehicle created (ID: %d, Model: %d, Plate: %s)", id, model, plate)
        return true, id, plate
    end
    return false, "Database error."
end

function Vehicles.spawn(vehicleId)
    local v = db.row("SELECT * FROM vehicles WHERE id = ?", vehicleId)
    if not v then return false end
    if spawnedVehicles[vehicleId] and isElement(spawnedVehicles[vehicleId]) then
        destroyElement(spawnedVehicles[vehicleId])
    end
    local veh = createVehicle(v.model, v.x, v.y, v.z, 0, 0, v.rot, v.plate)
    if not veh then return false end
    setVehicleColor(veh, v.color1, v.color2, v.color3, v.color4)
    setElementInterior(veh, v.interior or 0)
    setElementDimension(veh, v.dimension or 0)
    setElementData(veh, "vehicle:owner", v.owner_id)
    setElementData(veh, "vehicle:id", v.id)
    setElementData(veh, "vehicle:plate", v.plate)
    setElementData(veh, "vehicle:locked", v.locked == 1)
    setElementData(veh, "vehicle:fuel", v.fuel)
    setVehicleLocked(veh, v.locked == 1)
    spawnedVehicles[vehicleId] = veh
    return veh
end

function Vehicles.despawn(vehicleId)
    if spawnedVehicles[vehicleId] and isElement(spawnedVehicles[vehicleId]) then
        local veh = spawnedVehicles[vehicleId]
        local vx, vy, vz = getElementPosition(veh)
        local vrot = getVehicleRotation(veh)
        local health = getElementHealth(veh)
        local color1, color2, color3, color4 = getVehicleColor(veh)
        db.update("vehicles", {
            x = vx, y = vy, z = vz,
            rot = vrot,
            health = health,
            color1 = color1, color2 = color2, color3 = color3, color4 = color4
        }, { "id = ?" }, { vehicleId })
        destroyElement(veh)
        spawnedVehicles[vehicleId] = nil
    end
end

function Vehicles.park(vehicleElement)
    local vid = getElementData(vehicleElement, "vehicle:id")
    if not vid then return false end
    Vehicles.despawn(vid)
    return true
end

function Vehicles.toggleLock(vehicleElement, source)
    local locked = getElementData(vehicleElement, "vehicle:locked")
    if locked ~= nil then
        locked = not locked
        setElementData(vehicleElement, "vehicle:locked", locked)
        setVehicleLocked(vehicleElement, locked)
        local vid = getElementData(vehicleElement, "vehicle:id")
        if vid then
            db.exec("UPDATE vehicles SET locked = ? WHERE id = ?", locked and 1 or 0, vid)
        end
        sendMessage(source, "info", "Kendaraan " .. (locked and "dikunci" or "dibuka") .. ".")
        EventBus.emit(EventBus.EVENTS.VEHICLE_LOCK, source, vehicleElement, locked)
    end
end

addEvent("mochi:vehicle-lock", true)
addEventHandler("mochi:vehicle-lock", root, function()
    local veh = getPedOccupiedVehicle(client)
    if veh then
        Vehicles.toggleLock(veh, client)
    else
        sendMessage(client, "error", "Kamu tidak berada di kendaraan.")
    end
end)

addEventHandler("onVehicleEnter", root, function(player, seat)
    local vid = getElementData(source, "vehicle:id")
    if vid then
        setElementData(player, "char:current_vehicle", vid)
        EventBus.emit(EventBus.EVENTS.VEHICLE_ENTER, player, source, seat)
    end
end)

addEventHandler("onVehicleExit", root, function(player, seat)
    local vid = getElementData(source, "vehicle:id")
    if vid then
        setElementData(player, "char:current_vehicle", nil)
        EventBus.emit(EventBus.EVENTS.VEHICLE_EXIT, player, source, seat)
    end
end)

-- Fuel consumption timer
local fuelTimer = setTimer(function()
    for _, veh in ipairs(getElementsByType("vehicle")) do
        local fuel = getElementData(veh, "vehicle:fuel") or 100
        if fuel > 0 and getVehicleEngineState(veh) then
            fuel = math.max(0, fuel - 0.05)
            setElementData(veh, "vehicle:fuel", fuel)
            if fuel <= 0 then
                setVehicleEngineState(veh, false)
            end
        end
    end
end, 5000, 0)

function Vehicles.setFuel(veh, amount)
    if not isElement(veh) then return end
    local fuel = math.max(0, math.min(100, amount))
    setElementData(veh, "vehicle:fuel", fuel)
    local vid = getElementData(veh, "vehicle:id")
    if vid then db.exec("UPDATE vehicles SET fuel = ? WHERE id = ?", fuel, vid) end
end

addCommandHandler("refuel", function(player)
    local veh = getPedOccupiedVehicle(player)
    if not veh then sendMessage(player, "error", "Kamu tidak di kendaraan."); return end
    Vehicles.setFuel(veh, 100)
    sendMessage(player, "success", "Kendaraan diisi penuh. ($0)")
end)

addEventHandler("onResourceStop", resourceRoot, function()
    if fuelTimer then killTimer(fuelTimer) end
    for id, _ in pairs(spawnedVehicles) do
        Vehicles.despawn(id)
    end
end)
