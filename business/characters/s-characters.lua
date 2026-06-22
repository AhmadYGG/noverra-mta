Characters = {}

function Characters.getCharacters(accountId)
    return db.query("SELECT * FROM characters WHERE account_id = ? AND deleted = 0", accountId)
end

function Characters.create(source, data)
    local accountId = getAccountId(source)
    if not accountId then
        sendMessage(source, "error", "Anda harus login terlebih dahulu.")
        return false
    end
    local chars = Characters.getCharacters(accountId)
    if chars and #chars >= getConfig("limits").charactersPerAccount then
        sendMessage(source, "error", string.format("Maksimal %d karakter per akun.", getConfig("limits").charactersPerAccount))
        return false
    end
    if not data.firstName or not data.lastName then
        sendMessage(source, "error", "Nama karakter harus diisi.")
        return false
    end
    local fullName = data.firstName .. " " .. data.lastName
    if not isValidName(data.firstName) or not isValidName(data.lastName) then
        sendMessage(source, "error", "Nama tidak valid. Hanya huruf dan spasi.")
        return false
    end
    if utf8len(fullName) < 3 or utf8len(fullName) > 64 then
        sendMessage(source, "error", "Nama karakter harus 3-64 karakter.")
        return false
    end
    local phoneNum = Util.generatePhoneNumber()
    local cfg = getConfig("spawn")
    local charId = db.insert("characters", {
        account_id = accountId,
        first_name = data.firstName,
        last_name = data.lastName,
        dob = data.dob or "Unknown",
        gender = data.gender or 0,
        skin = data.skin or cfg.skin,
        cash = getConfig("economy").startBalance,
        bank = 0,
        x = cfg.x, y = cfg.y, z = cfg.z,
        interior = cfg.interior, dimension = cfg.dimension,
        health = 100, armor = 0,
        phone_number = phoneNum,
        created_at = getRealTime().timestamp,
        last_seen = getRealTime().timestamp
    })
    if not charId then
        sendMessage(source, "error", "Gagal membuat karakter.")
        return false
    end
    local invId = db.insert("inventories", {
        owner_type = 0, owner_id = charId,
        slots = getConfig("limits").inventorySlots,
        max_weight = getConfig("limits").inventoryWeight
    })
    Logger.info("CHARACTERS", "Character '%s' created (ID: %d, Inv: %s)", fullName, charId, tostring(invId))
    sendMessage(source, "success", "Karakter " .. fullName .. " berhasil dibuat!")
    return true, charId
end

local function getSpawnLocations(char)
    local spawns = {}
    for _, loc in ipairs(getConfig("spawn").locations) do
        table.insert(spawns, loc)
    end
    if char.x and char.x ~= getConfig("spawn").x then
        table.insert(spawns, 1, { name = "Last Location", x = char.x, y = char.y, z = char.z })
    end
    return spawns
end

function Characters.select(source, charId)
    local accountId = getAccountId(source)
    if not accountId then
        sendMessage(source, "error", "Anda harus login.")
        return false
    end
    local char = db.row("SELECT * FROM characters WHERE id = ? AND account_id = ? AND deleted = 0", charId, accountId)
    if not char then
        sendMessage(source, "error", "Karakter tidak ditemukan.")
        return false
    end
    local spawns = getSpawnLocations(char)
    triggerClientEvent(source, "mochi:show-spawn-select", source, spawns, char)
    EventBus.emit(EventBus.EVENTS.CHARACTER_SELECT, source, char)
    return true
end

addEvent("mochi:spawn-select", true)
addEventHandler("mochi:spawn-select", root, function(spawnIdx, charData)
    local char = charData
    local spawns = getSpawnLocations(char)
    local loc = spawns[spawnIdx] or spawns[1]
    local source = client
    setElementData(source, "char:spawn_x", loc.x)
    setElementData(source, "char:spawn_y", loc.y)
    setElementData(source, "char:spawn_z", loc.z)
    Characters.spawn(source, char)
end)

function Characters.spawn(source, char)
    local oldCharId = getCharacterId(source)
    if oldCharId then
        Util.savePlayerData(source)
    end
    for k, _ in pairs(getElementData(source) or {}) do
        if string.find(k, "char:") then
            setElementData(source, k, nil)
        end
    end
    setElementData(source, "char:id", char.id)
    setElementData(source, "char:account_id", char.account_id)
    setElementData(source, "char:first_name", char.first_name)
    setElementData(source, "char:last_name", char.last_name)
    setElementData(source, "char:full_name", char.first_name .. " " .. char.last_name)
    setElementData(source, "char:gender", char.gender)
    setElementData(source, "char:skin", char.skin)
    setElementData(source, "char:cash", char.cash)
    setElementData(source, "char:bank", char.bank)
    setElementData(source, "char:job", char.job)
    setElementData(source, "char:job_rank", char.job_rank)
    setElementData(source, "char:admin_level", char.admin_level)
    setElementData(source, "char:phone_number", char.phone_number)
    setElementData(source, "char:health", char.health)
    setElementData(source, "char:armor", char.armor)
    setElementData(source, "char:selected", true)
    setElementModel(source, char.skin or 0)
    local sx = getElementData(source, "char:spawn_x") or char.x
    local sy = getElementData(source, "char:spawn_y") or char.y
    local sz = getElementData(source, "char:spawn_z") or char.z
    local sint = getElementData(source, "char:spawn_interior") or char.interior or 0
    local sdim = getElementData(source, "char:spawn_dimension") or char.dimension or 0
    spawnPlayer(source, sx, sy, sz, 0, char.skin or 0, sint, sdim)
    setElementData(source, "char:spawn_x", nil)
    setElementData(source, "char:spawn_y", nil)
    setElementData(source, "char:spawn_z", nil)
    setElementData(source, "char:spawn_interior", nil)
    setElementData(source, "char:spawn_dimension", nil)
    setElementHealth(source, char.health or 100)
    setPedArmor(source, char.armor or 0)
    fadeCamera(source, true, 1.0)
    setCameraTarget(source, source)
    triggerClientEvent(source, "mochi:character-spawned", source, char)
    Logger.info("CHARACTERS", "Character %s %s (ID: %d) spawned", char.first_name, char.last_name, char.id)
    EventBus.emit(EventBus.EVENTS.CHARACTER_SPAWN, source, char)
end

function Characters.delete(source, charId)
    local accountId = getAccountId(source)
    if not accountId then return false end
    local ok = db.exec("UPDATE characters SET deleted = 1 WHERE id = ? AND account_id = ?", charId, accountId)
    if ok then
        sendMessage(source, "success", "Karakter dihapus.")
        EventBus.emit(EventBus.EVENTS.CHARACTER_DELETE, source, charId)
    end
    return ok
end

Characters.showSelector = function(source)
    local accountId = getAccountId(source)
    if not accountId then return end
    local chars = Characters.getCharacters(accountId) or {}
    local charsData = {}
    for _, char in ipairs(chars) do
        charsData[#charsData + 1] = {
            id = char.id,
            name = char.first_name .. " " .. char.last_name,
            job = char.job or 0,
            cash = char.cash or 0,
            bank = char.bank or 0,
            hours = math.floor((getRealTime().timestamp - (char.created_at or 0)) / 3600)
        }
    end
    triggerClientEvent(source, "mochi:show-character-select", source, charsData, getConfig("limits").charactersPerAccount)
end

addEvent("mochi:character-create", true)
addEventHandler("mochi:character-create", root, function(data)
    Characters.create(client, data)
end)

addEvent("mochi:character-select", true)
addEventHandler("mochi:character-select", root, function(charId)
    Characters.select(client, charId)
end)

addEvent("mochi:character-delete", true)
addEventHandler("mochi:character-delete", root, function(charId)
    Characters.delete(client, charId)
end)

addEvent("mochi:request-characters", true)
addEventHandler("mochi:request-characters", root, function()
    Characters.showSelector(client)
end)
