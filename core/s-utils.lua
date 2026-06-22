Util = {}

function Util.generatePhoneNumber()
    local prefix = "555"
    local num = math.random(1000, 9999)
    local number = prefix .. "-" .. tostring(num)
    local exists = db.exists("characters", "phone_number = ?", number)
    if exists then return Util.generatePhoneNumber() end
    return number
end

function Util.generatePlate()
    local letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local nums = "0123456789"
    local plate = ""
    for _ = 1, 3 do
        plate = plate .. letters[math.random(1, #letters)]
    end
    for _ = 1, 3 do
        plate = plate .. nums[math.random(1, #nums)]
    end
    local exists = db.exists("vehicles", "plate = ?", plate)
    if exists then return Util.generatePlate() end
    return plate
end

function Util.isValidPhoneNumber(num)
    return num and string.match(num, "^555%-%d%d%d%d$") ~= nil
end

function Util.getPlayerFromName(name)
    local lower = string.lower(name)
    for _, player in ipairs(getElementsByType("player")) do
        local pname = string.lower(getPlayerName(player))
        if pname == lower then
            return player
        end
    end
    for _, player in ipairs(getElementsByType("player")) do
        local pname = string.lower(getPlayerName(player))
        if string.find(pname, lower, 1, true) then
            return player
        end
    end
    return nil
end

function Util.getPlayersInRange(x, y, z, range)
    local result = {}
    for _, player in ipairs(getElementsByType("player")) do
        local px, py, pz = getElementPosition(player)
        if distance3D(x, y, z, px, py, pz) <= range then
            result[#result + 1] = player
        end
    end
    return result
end

function Util.getNearbyPlayers(source, range)
    local x, y, z = getElementPosition(source)
    return Util.getPlayersInRange(x, y, z, range)
end

function Util.getCharacterName(source)
    local first = getElementData(source, "char:first_name") or "Unknown"
    local last = getElementData(source, "char:last_name") or "Player"
    return first .. "_" .. last
end

function Util.getFullName(source)
    local first = getElementData(source, "char:first_name") or "Unknown"
    local last = getElementData(source, "char:last_name") or "Player"
    return first .. " " .. last
end

function Util.setPlayerSkinSafe(source, skin)
    if type(skin) ~= "number" then return false end
    if skin < 0 or skin > 311 then return false end
    setElementModel(source, skin)
    return true
end

function Util.isValidSkin(skin)
    return type(skin) == "number" and skin >= 0 and skin <= 311
end

function Util.getTimestamp()
    return getRealTime().timestamp
end

function Util.formatTime(ts)
    if not ts then ts = Util.getTimestamp() end
    local t = getRealTime(ts)
    return string.format("%02d/%02d/%d %02d:%02d",
        t.monthday, t.month + 1, t.year + 1900,
        t.hour, t.minute
    )
end

function Util.giveMoney(source, amount, reason)
    local cash = getElementData(source, "char:cash") or 0
    cash = cash + amount
    setElementData(source, "char:cash", cash)
    if amount > 0 then
        sendMessage(source, "success", string.format("+%s %s (%s)", getConfig("economy").currency, amount, reason or "income"))
    end
    return cash
end

function Util.takeMoney(source, amount, reason)
    local cash = getElementData(source, "char:cash") or 0
    if cash < amount then return false end
    cash = cash - amount
    setElementData(source, "char:cash", cash)
    sendMessage(source, "info", string.format("-%s %s (%s)", getConfig("economy").currency, amount, reason or "expense"))
    return true
end

function Util.giveBank(source, amount, reason)
    local bank = getElementData(source, "char:bank") or 0
    bank = bank + amount
    setElementData(source, "char:bank", bank)
    return bank
end

function Util.takeBank(source, amount, reason)
    local bank = getElementData(source, "char:bank") or 0
    if bank < amount then return false end
    bank = bank - amount
    setElementData(source, "char:bank", bank)
    return true
end

function Util.savePlayerData(source)
    local charId = getCharacterId(source)
    if not charId then return end
    local x, y, z = getElementPosition(source)
    local int = getElementInterior(source)
    local dim = getElementDimension(source)
    local health = getElementHealth(source)
    local armor = getPedArmor(source)
    local cash = getElementData(source, "char:cash") or 0
    local bank = getElementData(source, "char:bank") or 0
    db.update("characters", {
        x = x, y = y, z = z,
        interior = int, dimension = dim,
        health = health, armor = armor,
        cash = cash, bank = bank,
        last_seen = Util.getTimestamp()
    }, { "id = ?" }, { charId })
end

local autoSaveTimer = nil
function Util.startAutoSave(interval)
    interval = interval or 60000
    autoSaveTimer = setTimer(function()
        for _, player in ipairs(getElementsByType("player")) do
            if getCharacterId(player) then
                Util.savePlayerData(player)
            end
        end
    end, interval, 0)
end

function Util.stopAutoSave()
    if autoSaveTimer then
        killTimer(autoSaveTimer)
        autoSaveTimer = nil
    end
end

-- === Functions from core_server/utils.lua ===

function Util.sendMessage(player, mtype, msg)
    local prefix = {
        info = "#4488FF[INFO]",
        success = "#44FF44[+]",
        error = "#FF4444[-]",
        server = "#FFD700[SERVER]",
        economy = "#44DD44[$]",
        job = "#FFAA00[JOB]"
    }
    outputChatBox((prefix[mtype] or "#FFFFFF") .. " " .. msg, player, 255, 255, 255, true)
end

function Util.sendToAll(mtype, msg)
    local prefix = {
        info = "#4488FF[INFO]",
        success = "#44FF44[+]",
        server = "#FFD700[SERVER]",
        economy = "#44DD44[$]"
    }
    outputChatBox((prefix[mtype] or "#FFFFFF") .. " " .. msg, root, 255, 255, 255, true)
end

function Util.getCharacterId(player)
    return getElementData(player, "char:id") or nil
end

function Util.getAccountId(player)
    return getElementData(player, "account:id") or nil
end

function Util.getPlayerById(id)
    for _, p in ipairs(getElementsByType("player")) do
        if getElementData(p, "char:id") == id then return p end
    end
    return nil
end

function Util.distance(x1, y1, z1, x2, y2, z2)
    return math.sqrt((x2 - x1)^2 + (y2 - y1)^2 + (z2 - z1)^2)
end

function Util.round(num, dec)
    local m = 10^(dec or 0)
    return math.floor(num * m + 0.5) / m
end

function Util.saveCharacter(player)
    local id = Util.getCharacterId(player)
    if not id then return end
    local x, y, z = getElementPosition(player)
    local int = getElementInterior(player)
    local dim = getElementDimension(player)
    local hp = getElementHealth(player)
    local arm = getPedArmor(player)
    DB.update("characters", {
        x = x, y = y, z = z,
        interior = int, dimension = dim,
        health = hp, armor = arm,
        cash = getElementData(player, "char:cash") or 0,
        bank = getElementData(player, "char:bank") or 0,
        job = getElementData(player, "char:job") or 0,
        job_rank = getElementData(player, "char:job_rank") or 0,
        job_exp = getElementData(player, "char:job_exp") or 0,
        last_seen = Util.timestamp()
    }, "id = ?", { id })
end

function Util.logEconomy(charId, etype, amount, before, after, desc)
    DB.insert("economy_logs", {
        character_id = charId, type = etype, amount = amount,
        balance_before = before, balance_after = after,
        description = desc or "", timestamp = Util.timestamp()
    })
end

function Util.logAuth(accountId, username, action, ip)
    DB.insert("auth_logs", {
        account_id = accountId or 0, username = username or "",
        action = action, ip = ip or "", timestamp = Util.timestamp()
    })
end

function Util.logJob(charId, jobId, action, reward)
    DB.insert("job_logs", {
        character_id = charId, job_id = jobId,
        action = action, reward = reward or 0,
        timestamp = Util.timestamp()
    })
end

function Util.isValidUsername(str)
    if not str or #str < 3 or #str > 32 then return false end
    return string.match(str, "^[A-Za-z][A-Za-z0-9_]*$") ~= nil
end

function Util.getPlayerByName(name)
    local lower = string.lower(name)
    for _, p in ipairs(getElementsByType("player")) do
        local pn = string.lower(getPlayerName(p))
        if pn == lower then return p end
    end
    for _, p in ipairs(getElementsByType("player")) do
        local pn = string.lower(getPlayerName(p))
        if string.find(pn, lower, 1, true) then return p end
    end
    return nil
end

Util.timestamp = Util.getTimestamp
