local Gacha = {}

function Gacha.spin(source)
    local charId = Util.getCharacterId(source)
    if not charId then return false end
    local cash = Economy.getCash(source)
    if cash < GACHA_COST then
        Util.sendMessage(source, "error", "Butuh $" .. GACHA_COST .. " untuk spin.")
        return false
    end
    Economy.removeCash(source, GACHA_COST, "gacha_spin")
    local totalWeight = 0
    for _, item in ipairs(GACHA_ITEMS) do totalWeight = totalWeight + item.weight end
    local roll = math.random(1, totalWeight)
    local cumulative = 0
    local won = nil
    for _, item in ipairs(GACHA_ITEMS) do
        cumulative = cumulative + item.weight
        if roll <= cumulative then won = item; break end
    end
    if not won then return false end
    local resultStr
    if won.type == "cash" then
        Economy.addCash(source, won.value, "gacha_win")
        resultStr = "$" .. won.value
        Util.sendMessage(source, "success", "Kamu menang $" .. won.value)
    elseif won.type == "item" then
        Inventory.addItem(charId, won.name, won.item_type, 1, 0.1, 0, {})
        resultStr = won.name
        Util.sendMessage(source, "success", "Kamu mendapatkan " .. won.name)
    elseif won.type == "skin" then
        setElementModel(source, won.skin_id)
        DB.exec("UPDATE characters SET skin = ? WHERE id = ?", won.skin_id, charId)
        resultStr = won.name
        Util.sendMessage(source, "success", "Kamu mendapatkan " .. won.name)
    elseif won.type == "vehicle_voucher" then
        Inventory.addItem(charId, won.name, "vehicle_voucher", 1, 0.1, 0, { model = won.model })
        resultStr = won.name
        Util.sendMessage(source, "success", "Kamu mendapatkan " .. won.name)
    else
        return false
    end
    DB.insert("gacha_logs", { character_id = charId, item_name = won.name, result = resultStr, cost = GACHA_COST, timestamp = getRealTime().timestamp })
    return true, won, resultStr
end

function Gacha.history(charId)
    return DB.query("SELECT * FROM gacha_logs WHERE character_id = ? ORDER BY timestamp DESC LIMIT 20", charId) or {}
end

addEvent("core:gacha-spin", true)
addEventHandler("core:gacha-spin", root, function()
    local ok, won, result = Gacha.spin(client)
    if ok then triggerClientEvent(client, "core:gacha-result", client, { won = won, result = result }) end
end)

addEvent("core:gacha-history", true)
addEventHandler("core:gacha-history", root, function()
    local charId = Util.getCharacterId(client)
    if charId then triggerClientEvent(client, "core:gacha-history-data", client, Gacha.history(charId)) end
end)