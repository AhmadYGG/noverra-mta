local Housing = {}
local propertyBlips = {}
local propertyMarkers = {}

function Housing.getPlayerProperties(charId)
    return db.query("SELECT * FROM properties WHERE owner_id = ?", charId)
end

function Housing.getAllProperties()
    return db.query("SELECT * FROM properties")
end

function Housing.createProperty(data)
    if not data.entrance_x or not data.entrance_y or not data.entrance_z then return false end
    local id = db.insert("properties", {
        owner_id = data.owner_id or 0,
        type = data.type or PROPERTY_TYPES.house,
        name = data.name or "Property",
        entrance_x = data.entrance_x,
        entrance_y = data.entrance_y,
        entrance_z = data.entrance_z,
        entrance_int = data.entrance_int or 0,
        exit_x = data.exit_x or data.entrance_x,
        exit_y = data.exit_y or data.entrance_y,
        exit_z = data.exit_z or data.entrance_z,
        exit_int = data.exit_int or 0,
        price = data.price or 0,
        rent = data.rent or 0,
        created_at = getRealTime().timestamp
    })
    if id then
        Logger.info("HOUSING", "Property created (ID: %d, Name: %s)", id, data.name)
        Housing.syncMarker(id, data)
    end
    return id
end

function Housing.buyProperty(source, propertyId)
    local charId = getCharacterId(source)
    if not charId then return false end
    local prop = db.row("SELECT * FROM properties WHERE id = ?", propertyId)
    if not prop then
        sendMessage(source, "error", "Property tidak ditemukan.")
        return false
    end
    if prop.owner_id > 0 then
        sendMessage(source, "error", "Property sudah dimiliki.")
        return false
    end
    local cash = getElementData(source, "char:cash") or 0
    if cash < prop.price then
        sendMessage(source, "error", string.format("Uang tidak cukup. Harga: $%d", prop.price))
        return false
    end
    local owned = db.query("SELECT COUNT(*) as cnt FROM properties WHERE owner_id = ?", charId)
    if owned and owned[1] and owned[1].cnt >= getConfig("limits").propertiesPerCharacter then
        sendMessage(source, "error", "Maksimal " .. getConfig("limits").propertiesPerCharacter .. " property.")
        return false
    end
    setElementData(source, "char:cash", cash - prop.price)
    db.exec("UPDATE properties SET owner_id = ? WHERE id = ?", charId, propertyId)
    sendMessage(source, "success", "Property " .. (prop.name or "Unknown") .. " berhasil dibeli! ($" .. prop.price .. ")")
    Logger.info("HOUSING", "Character %d bought property %d", charId, propertyId)
    EventBus.emit(EventBus.EVENTS.PROPERTY_BUY, source, prop)
    return true
end

function Housing.enterProperty(source, propertyId)
    local prop = db.row("SELECT * FROM properties WHERE id = ?", propertyId)
    if not prop then
        sendMessage(source, "error", "Property tidak ditemukan.")
        return false
    end
    if prop.locked == 1 and prop.owner_id ~= getCharacterId(source) then
        sendMessage(source, "error", "Property terkunci.")
        return false
    end
    setElementPosition(source, prop.exit_x, prop.exit_y, prop.exit_z)
    setElementInterior(source, prop.exit_int or 0)
    setElementDimension(source, propertyId + 1000)
    setElementData(source, "char:current_property", propertyId)
    EventBus.emit(EventBus.EVENTS.PROPERTY_ENTER, source, prop)
    return true
end

function Housing.exitProperty(source)
    local propId = getElementData(source, "char:current_property")
    if not propId then
        sendMessage(source, "error", "Kamu tidak di dalam property.")
        return false
    end
    local prop = db.row("SELECT * FROM properties WHERE id = ?", propId)
    if not prop then return false end
    setElementPosition(source, prop.entrance_x, prop.entrance_y, prop.entrance_z)
    setElementInterior(source, prop.entrance_int or 0)
    setElementDimension(source, 0)
    setElementData(source, "char:current_property", nil)
    EventBus.emit(EventBus.EVENTS.PROPERTY_EXIT, source, prop)
    return true
end

function Housing.toggleLock(source, propertyId)
    local charId = getCharacterId(source)
    local prop = db.row("SELECT * FROM properties WHERE id = ?", propertyId)
    if not prop or prop.owner_id ~= charId then
        sendMessage(source, "error", "Bukan property kamu.")
        return false
    end
    local newLock = prop.locked == 1 and 0 or 1
    db.exec("UPDATE properties SET locked = ? WHERE id = ?", newLock, propertyId)
    sendMessage(source, "info", "Property " .. (newLock == 1 and "dikunci" or "dibuka") .. ".")
    EventBus.emit(EventBus.EVENTS.PROPERTY_LOCK, source, prop, newLock)
    return true
end

function Housing.syncMarker(id, data)
    if propertyMarkers[id] and isElement(propertyMarkers[id]) then
        destroyElement(propertyMarkers[id])
    end
    if propertyBlips[id] and isElement(propertyBlips[id]) then
        destroyElement(propertyBlips[id])
    end
    local marker = createMarker(data.entrance_x, data.entrance_y, data.entrance_z - 1, "cylinder", 1.5, 255, 200, 0, 100)
    if marker then
        setElementData(marker, "property:id", id)
        setElementData(marker, "property:name", data.name)
        setElementData(marker, "property:owner", data.owner_id or 0)
        setElementData(marker, "property:price", data.price or 0)
        propertyMarkers[id] = marker
    end
    local blip = createBlipAttachedTo(marker, 31, 2, 255, 200, 0, 255, 0, 99999)
    if blip then propertyBlips[id] = blip end
end

function Housing.loadAll()
    local props = Housing.getAllProperties()
    if not props then return end
    for _, prop in ipairs(props) do
        Housing.syncMarker(prop.id, prop)
    end
    Logger.info("HOUSING", "Loaded %d properties", #props)
end

addEventHandler("onMarkerHit", root, function(hitElement, dim)
    if not dim or getElementType(hitElement) ~= "player" then return end
    local propId = getElementData(source, "property:id")
    if propId then
        Housing.enterProperty(hitElement, propId)
    end
end)

addEventHandler("onResourceStart", resourceRoot, function()
    Housing.loadAll()
end)
