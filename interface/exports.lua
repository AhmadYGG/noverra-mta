local Export = {}

--- ============================================================
--- ECONOMY EXPORTS
--- ============================================================

function Export.getPlayerMoney(player)
    if not isElement(player) or getElementType(player) ~= "player" then return 0 end
    return getElementData(player, "char:cash") or 0
end

function Export.getPlayerBank(player)
    if not isElement(player) or getElementType(player) ~= "player" then return 0 end
    return getElementData(player, "char:bank") or 0
end

function Export.addPlayerMoney(player, amount, reason)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    if type(amount) ~= "number" or amount <= 0 then return false end
    Economy.addCash(player, amount, reason or "external")
    return true
end

function Export.removePlayerMoney(player, amount, reason)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    if type(amount) ~= "number" or amount <= 0 then return false end
    local before = getElementData(player, "char:cash") or 0
    if before < amount then return false end
    Economy.removeCash(player, amount, reason or "external")
    return true
end

function Export.setPlayerMoney(player, amount)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    if type(amount) ~= "number" or amount < 0 then return false end
    local charId = getElementData(player, "char:id")
    if not charId then return false end
    setElementData(player, "char:cash", amount)
    DB.exec("UPDATE characters SET cash = ? WHERE id = ?", amount, charId)
    return true
end

function Export.addPlayerBank(player, amount, reason)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    if type(amount) ~= "number" or amount <= 0 then return false end
    Economy.addBank(player, amount, reason or "external")
    return true
end

function Export.removePlayerBank(player, amount, reason)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    if type(amount) ~= "number" or amount <= 0 then return false end
    local before = getElementData(player, "char:bank") or 0
    if before < amount then return false end
    Economy.removeBank(player, amount, reason or "external")
    return true
end

function Export.setPlayerBank(player, amount)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    if type(amount) ~= "number" or amount < 0 then return false end
    local charId = getElementData(player, "char:id")
    if not charId then return false end
    setElementData(player, "char:bank", amount)
    DB.exec("UPDATE characters SET bank = ? WHERE id = ?", amount, charId)
    return true
end

function Export.transferMoney(fromPlayer, toPlayer, amount)
    if not isElement(fromPlayer) or not isElement(toPlayer) then return false, "invalid_player" end
    if getElementType(fromPlayer) ~= "player" or getElementType(toPlayer) ~= "player" then return false, "invalid_player" end
    if type(amount) ~= "number" or amount <= 0 then return false, "invalid_amount" end
    local fromCash = getElementData(fromPlayer, "char:cash") or 0
    if fromCash < amount then return false, "insufficient_funds" end
    local ok = Economy.transferCash(fromPlayer, toPlayer, amount)
    return ok or false, ok and "ok" or "transfer_failed"
end

--- ============================================================
--- AUTH EXPORTS
--- ============================================================

function Export.isPlayerLoggedIn(player)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    return Auth.isLoggedIn(player)
end

function Export.getAccountId(player)
    if not isElement(player) or getElementType(player) ~= "player" then return nil end
    return getElementData(player, "account:id") or nil
end

function Export.getAccountUsername(player)
    if not isElement(player) or getElementType(player) ~= "player" then return "" end
    return getElementData(player, "account:username") or ""
end

function Export.getAccountData(player, key)
    if not isElement(player) or getElementType(player) ~= "player" then return nil end
    return getElementData(player, "account:" .. tostring(key))
end

--- ============================================================
--- CHARACTER EXPORTS
--- ============================================================

function Export.getCharacterId(player)
    if not isElement(player) or getElementType(player) ~= "player" then return nil end
    return getElementData(player, "char:id") or nil
end

function Export.getCharacterName(player)
    if not isElement(player) or getElementType(player) ~= "player" then return "Unknown" end
    local first = getElementData(player, "char:first_name") or "Unknown"
    local last = getElementData(player, "char:last_name") or "Player"
    return first .. " " .. last
end

function Export.getCharacterFirstName(player)
    if not isElement(player) or getElementType(player) ~= "player" then return "" end
    return getElementData(player, "char:first_name") or ""
end

function Export.getCharacterLastName(player)
    if not isElement(player) or getElementType(player) ~= "player" then return "" end
    return getElementData(player, "char:last_name") or ""
end

function Export.getCharacterData(player, key)
    if not isElement(player) or getElementType(player) ~= "player" then return nil end
    return getElementData(player, "char:" .. tostring(key))
end

function Export.setCharacterData(player, key, value)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    if type(key) ~= "string" or key == "" then return false end
    local charId = getElementData(player, "char:id")
    if not charId then return false end
    setElementData(player, "char:" .. key, value)
    local dbColumnMap = {
        cash = "cash", bank = "bank", job = "job", job_rank = "job_rank",
        skin = "skin", health = "health", armor = "armor"
    }
    local col = dbColumnMap[key]
    if col then
        DB.exec(string.format("UPDATE characters SET %s = ? WHERE id = ?", col), value, charId)
    end
    return true
end

function Export.saveCharacter(player)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    local charId = getElementData(player, "char:id")
    if not charId then return false end
    Util.saveCharacter(player)
    return true
end

function Export.hasCharacterSelected(player)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    return getElementData(player, "char:selected") == true
end

function Export.getCharacterPhoneNumber(player)
    if not isElement(player) or getElementType(player) ~= "player" then return "" end
    return getElementData(player, "char:phone_number") or ""
end

--- ============================================================
--- JOB EXPORTS
--- ============================================================

function Export.getPlayerJob(player)
    if not isElement(player) or getElementType(player) ~= "player" then return 0 end
    return getElementData(player, "char:job") or 0
end

function Export.getPlayerJobRank(player)
    if not isElement(player) or getElementType(player) ~= "player" then return 0 end
    return getElementData(player, "char:job_rank") or 0
end

function Export.getPlayerJobName(player)
    if not isElement(player) or getElementType(player) ~= "player" then return "Unemployed" end
    local jobId = getElementData(player, "char:job") or 0
    local names = { [0] = "Unemployed", [1] = "Taxi Driver", [2] = "Mechanic", [3] = "Trucker", [4] = "Fisher", [5] = "Lumberjack", [6] = "Miner", [7] = "Delivery" }
    return names[jobId] or "Unemployed"
end

function Export.getPlayerJobExp(player)
    if not isElement(player) or getElementType(player) ~= "player" then return 0 end
    return getElementData(player, "char:job_exp") or 0
end

function Export.setPlayerJob(player, jobId, rank)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    local charId = getElementData(player, "char:id")
    if not charId then return false end
    jobId = tonumber(jobId) or 0
    rank = tonumber(rank) or 1
    setElementData(player, "char:job", jobId)
    setElementData(player, "char:job_rank", rank)
    setElementData(player, "char:job_exp", 0)
    DB.exec("UPDATE characters SET job = ?, job_rank = ?, job_exp = 0 WHERE id = ?", jobId, rank, charId)
    return true
end

function Export.completeJobTask(player, reward)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    if not getElementData(player, "char:id") then return false end
    return Jobs.completeTask(player, reward and tonumber(reward) or nil)
end

--- ============================================================
--- STATUS EXPORTS (Hunger/Thirst)
--- ============================================================

function Export.getPlayerHunger(player)
    if not isElement(player) or getElementType(player) ~= "player" then return 0 end
    return Status.getHunger(player)
end

function Export.getPlayerThirst(player)
    if not isElement(player) or getElementType(player) ~= "player" then return 0 end
    return Status.getThirst(player)
end

function Export.setPlayerHunger(player, val)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    Status.setHunger(player, val)
    return true
end

function Export.setPlayerThirst(player, val)
    if not isElement(player) or getElementType(player) ~= "player" then return false end
    Status.setThirst(player, val)
    return true
end

--- ============================================================
--- 3D INTERACTION TEXT EXPORTS
--- ============================================================

function Export.add3DLabel(id, x, y, z, text, color, dist)
    if type(id) ~= "string" and type(id) ~= "number" then return false end
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then return false end
    triggerClientEvent(root, "core:3d-add-label", root, id, x, y, z, text, color, dist)
    return true
end

function Export.remove3DLabel(id)
    triggerClientEvent(root, "core:3d-remove-label", root, id)
    return true
end

function Export.clear3DLabels()
    triggerClientEvent(root, "core:3d-clear-labels", root)
    return true
end

--- ============================================================
--- ADMIN EXPORTS
--- ============================================================

function Export.getPlayerAdminLevel(player)
    if not isElement(player) or getElementType(player) ~= "player" then return 0 end
    return getElementData(player, "char:admin_level") or 0
end

function Export.isPlayerAdmin(player)
    return (Export.getPlayerAdminLevel(player) or 0) > 0
end

function Export.isAdminLevel(player, level)
    return (Export.getPlayerAdminLevel(player) or 0) >= (tonumber(level) or 0)
end

--- ============================================================
--- UTILITY EXPORTS
--- ============================================================

function Export.getOnlinePlayers()
    return getElementsByType("player")
end

function Export.getCharacterIdFromIdentifier(identifier)
    if type(identifier) == "number" then return identifier end
    if type(identifier) == "string" then
        local parts = split(identifier, " ")
        if #parts >= 2 then
            local row = DB.row("SELECT id FROM characters WHERE first_name = ? AND last_name = ? AND deleted = 0", parts[1], parts[2])
            if row then return row.id end
        end
        local row = DB.row("SELECT id FROM characters WHERE id = ? AND deleted = 0", tonumber(identifier))
        if row then return row.id end
    end
    return nil
end

function Export.getPlayerByCharacterId(charId)
    for _, p in ipairs(getElementsByType("player")) do
        if getElementData(p, "char:id") == charId then return p end
    end
    return nil
end

function Export.getCharacterDB(charId)
    if type(charId) ~= "number" then return nil end
    return DB.row("SELECT * FROM characters WHERE id = ? AND deleted = 0", charId)
end

function Export.getAccountDB(accountId)
    if type(accountId) ~= "number" then return nil end
    return DB.row("SELECT * FROM accounts WHERE id = ?", accountId)
end

function Export.executeQuery(sql, ...)
    if type(sql) ~= "string" then return nil end
    return DB.query(sql, ...)
end

function Export.executeExec(sql, ...)
    if type(sql) ~= "string" then return nil end
    return DB.exec(sql, ...)
end

--- ============================================================
--- INVENTORY EXPORTS
--- ============================================================

function Export.addItemToChar(charId, name, type, qty, weight)
    if type(charId) ~= "number" then return false end
    return Inventory.addItem(charId, name, type, qty or 1, weight or 0.1, 0, {})
end

function Export.removeItemFromChar(charId, itemId, qty)
    if type(charId) ~= "number" then return false end
    return Inventory.removeItem(charId, itemId, qty)
end

function Export.getCharItems(charId)
    if type(charId) ~= "number" then return {} end
    local inv, items = Inventory.getCharInventory(charId)
    if not inv then return {} end
    return items
end

--- ============================================================
--- GACHA EXPORTS
--- ============================================================

function Export.getGachaCost()
    return GACHA_COST
end

--- ============================================================
--- PHONE EXPORTS
--- ============================================================

function Export.getPhoneNumber(charId)
    if type(charId) ~= "number" then return nil end
    local row = DB.row("SELECT phone_number FROM characters WHERE id = ? AND deleted = 0", charId)
    return row and row.phone_number or nil
end

function Export.sendSMS(source, targetNum, message)
    if not isElement(source) then return false end
    local ok, err = Phone.sendSMS(source, targetNum, message)
    return ok
end

--- ============================================================
--- VOICE EXPORTS
--- ============================================================

function Export.getVoiceRange()
    return Voice.getRange()
end

function Export.getVoiceAttenuation(dist)
    return Voice.getAttenuation(dist)
end

--- ============================================================
--- BAN EXPORTS
--- ============================================================

function Export.banPlayer(admin, target, reason, duration)
    if not isElement(admin) or not isElement(target) then return false end
    return Ban.create(admin, target, reason, duration) ~= nil
end

function Export.unbanPlayer(admin, banId, reason)
    local ok = Ban.unban(admin, banId, reason)
    return ok
end

function Export.isPlayerBanned(player)
    return Ban.isPlayerBanned(player)
end

function Export.getBanList(query, page)
    return Ban.search(query, page)
end

function Export.getAccountBan(accountId)
    return Ban.isAccountBanned(accountId)
end

--- ============================================================
--- RESOURCE MANAGER EXPORTS
--- ============================================================

function Export.getServerResources()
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
    return list
end

function Export.controlResource(name, action)
    if type(name) ~= "string" or type(action) ~= "string" then return false, "invalid_args" end
    local res = getResourceFromName(name)
    if not res then return false, "not_found" end
    if name == getResourceName(getThisResource()) and action ~= "restart" then return false, "core_protected" end
    if action == "start" then
        return startResource(res), nil
    elseif action == "stop" then
        return stopResource(res), nil
    elseif action == "restart" then
        return restartResource(res), nil
    end
    return false, "unknown_action"
end

-- Register all Export functions as globals so they are accessible as MTA exports
for name, func in pairs(Export) do
    _G[name] = func
end

Logger.info("EXPORT", "%d export functions registered", tableSize(Export))
