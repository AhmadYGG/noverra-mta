Inventory = {}

function Inventory.getInventory(ownerType, ownerId)
    local inv = db.row("SELECT * FROM inventories WHERE owner_type = ? AND owner_id = ?", ownerType, ownerId)
    if not inv then
        local id = db.insert("inventories", {
            owner_type = ownerType,
            owner_id = ownerId,
            slots = getConfig("limits").inventorySlots,
            max_weight = getConfig("limits").inventoryWeight
        })
        if id then inv = { id = id, slots = getConfig("limits").inventorySlots, max_weight = getConfig("limits").inventoryWeight } end
    end
    return inv
end

function Inventory.getItems(inventoryId)
    local items = db.query("SELECT * FROM inventory_items WHERE inventory_id = ? ORDER BY slot ASC", inventoryId)
    return items or {}
end

function Inventory.getCharInventory(charId)
    local inv = Inventory.getInventory(0, charId)
    if not inv then return nil, {} end
    local items = Inventory.getItems(inv.id)
    return inv, items
end

function Inventory.addItem(charId, itemName, itemType, quantity, weight, slot, data)
    local inv, _ = Inventory.getCharInventory(charId)
    if not inv then return false end
    quantity = quantity or 1
    weight = weight or 0.1
    slot = slot or 0
    data = data or {}
    if slot > 0 then
        local existing = db.row("SELECT * FROM inventory_items WHERE inventory_id = ? AND slot = ?", inv.id, slot)
        if existing then
            sendMessage(source, "error", "Slot sudah terisi.")
            return false
        end
    end
    local existing = db.row("SELECT * FROM inventory_items WHERE inventory_id = ? AND item_name = ? AND item_type = ? AND slot = 0", inv.id, itemName, itemType)
    if existing and weight <= 0.1 then
        db.exec("UPDATE inventory_items SET quantity = quantity + ? WHERE id = ?", quantity, existing.id)
        return true
    end
    if slot == 0 then
        local rows = db.query("SELECT slot FROM inventory_items WHERE inventory_id = ? ORDER BY slot DESC LIMIT 1", inv.id)
        slot = (rows and rows[1]) and (rows[1].slot + 1) or 1
    end
    db.insert("inventory_items", {
        inventory_id = inv.id,
        item_type = itemType,
        item_name = itemName,
        quantity = quantity,
        weight = weight,
        slot = slot,
        data = serialize(data)
    })
    return true
end

function Inventory.removeItem(charId, itemId, quantity)
    local inv, _ = Inventory.getCharInventory(charId)
    if not inv then return false end
    local item = db.row("SELECT * FROM inventory_items WHERE id = ? AND inventory_id = ?", itemId, inv.id)
    if not item then return false end
    quantity = quantity or item.quantity
    if quantity >= item.quantity then
        db.exec("DELETE FROM inventory_items WHERE id = ?", itemId)
    else
        db.exec("UPDATE inventory_items SET quantity = quantity - ? WHERE id = ?", quantity, itemId)
    end
    return true
end

function Inventory.useItem(source, itemId)
    local charId = getCharacterId(source)
    if not charId then return false end
    local inv, _ = Inventory.getCharInventory(charId)
    if not inv then return false end
    local item = db.row("SELECT * FROM inventory_items WHERE id = ? AND inventory_id = ?", itemId, inv.id)
    if not item then
        sendMessage(source, "error", "Item tidak ditemukan.")
        return false
    end
    EventBus.emit(EventBus.EVENTS.INVENTORY_USE, source, item)
    if item.item_type == ITEM_TYPES.FOOD then
        local health = getElementHealth(source)
        setElementHealth(source, math.min(health + 25, 100))
        Inventory.removeItem(charId, itemId, 1)
        sendMessage(source, "success", "Kamu memakan " .. item.item_name)
    elseif item.item_type == ITEM_TYPES.DRINK then
        sendMessage(source, "success", "Kamu meminum " .. item.item_name)
        Inventory.removeItem(charId, itemId, 1)
    elseif item.item_type == ITEM_TYPES.MEDICAL then
        local health = getElementHealth(source)
        setElementHealth(source, math.min(health + 50, 100))
        Inventory.removeItem(charId, itemId, 1)
        sendMessage(source, "success", "Kamu menggunakan " .. item.item_name)
    else
        sendMessage(source, "info", "Item " .. item.item_name .. " tidak bisa digunakan.")
    end
    return true
end

function Inventory.giveItem(source, target, itemId, quantity)
    local charId = getCharacterId(source)
    local targetChar = getCharacterId(target)
    if not charId or not targetChar then
        sendMessage(source, "error", "Player tidak valid.")
        return false
    end
    local inv, _ = Inventory.getCharInventory(charId)
    if not inv then return false end
    local item = db.row("SELECT * FROM inventory_items WHERE id = ? AND inventory_id = ?", itemId, inv.id)
    if not item then
        sendMessage(source, "error", "Item tidak ditemukan.")
        return false
    end
    quantity = quantity or item.quantity
    if quantity > item.quantity then quantity = item.quantity end
    Inventory.addItem(targetChar, item.item_name, item.item_type, quantity, item.weight, 0, deserialize(item.data))
    Inventory.removeItem(charId, itemId, quantity)
    sendMessage(source, "success", string.format("Memberikan %s x%d kepada %s", item.item_name, quantity, Util.getFullName(target)))
    sendMessage(target, "success", string.format("Menerima %s x%d dari %s", item.item_name, quantity, Util.getFullName(source)))
    return true
end

function Inventory.dropItem(source, itemId, quantity)
    local charId = getCharacterId(source)
    if not charId then return false end
    local inv, _ = Inventory.getCharInventory(charId)
    if not inv then return false end
    local item = db.row("SELECT * FROM inventory_items WHERE id = ? AND inventory_id = ?", itemId, inv.id)
    if not item then return false end
    quantity = quantity or item.quantity
    if quantity >= item.quantity then quantity = item.quantity end
    local x, y, z = getElementPosition(source)
    Inventory.removeItem(charId, itemId, quantity)
    local pickup = createPickup(x, y, z - 0.5, 3, 1242, 0)
    if pickup then
        setElementData(pickup, "pickup:item_name", item.item_name)
        setElementData(pickup, "pickup:item_type", item.item_type)
        setElementData(pickup, "pickup:quantity", quantity)
        setElementData(pickup, "pickup:data", item.data)
        setTimer(destroyElement, 300000, 1, pickup)
    end
    sendMessage(source, "info", string.format("Membuang %s x%d", item.item_name, quantity))
    EventBus.emit(EventBus.EVENTS.INVENTORY_DROP, source, item, quantity)
    return true
end

function Inventory.moveItem(charId, itemId, toSlot)
    local inv, _ = Inventory.getCharInventory(charId)
    if not inv then return false end
    local item = db.row("SELECT * FROM inventory_items WHERE id = ? AND inventory_id = ?", itemId, inv.id)
    if not item then return false end
    local occupied = db.row("SELECT * FROM inventory_items WHERE inventory_id = ? AND slot = ? AND id != ?", inv.id, toSlot, itemId)
    if occupied then
        db.exec("UPDATE inventory_items SET slot = ? WHERE id = ?", item.slot, occupied.id)
    end
    db.exec("UPDATE inventory_items SET slot = ? WHERE id = ?", toSlot, itemId)
    return true
end

-- Weapon ID mapping: item_name -> MTA weapon ID
local WEAPON_MAP = {
    ["colt 45"] = 22, ["colt45"] = 22, ["pistol"] = 22,
    ["silenced pistol"] = 23, ["silenced"] = 23,
    ["desert eagle"] = 24, ["deagle"] = 24,
    ["shotgun"] = 25,
    ["combat shotgun"] = 26, ["sawnoff"] = 26,
    ["mp5"] = 29,
    ["ak-47"] = 30, ["ak47"] = 30, ["ak"] = 30,
    ["m4"] = 31, ["m4a1"] = 31,
    ["tec-9"] = 32, ["tec9"] = 32,
    ["rifle"] = 33,
    ["sniper rifle"] = 34, ["sniper"] = 34,
    ["rocket launcher"] = 35, ["rpg"] = 35,
    ["minigun"] = 38,
    ["grenade"] = 16,
    ["molotov"] = 18,
    ["knife"] = 4,
    ["baseball bat"] = 5, ["bat"] = 5,
    ["katana"] = 9, ["sword"] = 9,
    ["nightstick"] = 3,
    ["brass knuckles"] = 1,
}

local function getWeaponId(item)
    if item.item_type ~= ITEM_TYPES.WEAPON then return nil end
    local name = string.lower(item.item_name)
    if WEAPON_MAP[name] then return WEAPON_MAP[name] end
    return nil
end

function Inventory.equipItem(source, itemId, equipSlot)
    local charId = getCharacterId(source)
    if not charId then return false end
    local inv, _ = Inventory.getCharInventory(charId)
    if not inv then return false end
    local item = db.row("SELECT * FROM inventory_items WHERE id = ? AND inventory_id = ?", itemId, inv.id)
    if not item then return false end
    local itemData = deserialize(item.data) or {}
    local current = db.query("SELECT * FROM inventory_items WHERE inventory_id = ?", inv.id)
    for _, other in ipairs(current or {}) do
        if other.id ~= itemId then
            local otherData = deserialize(other.data) or {}
            if otherData.equip_slot == equipSlot then
                otherData.equip_slot = nil
                db.exec("UPDATE inventory_items SET data = ? WHERE id = ?", serialize(otherData), other.id)
                local wid = getWeaponId(other)
                if wid then takeWeapon(source, wid) end
            end
        end
    end
    itemData.equip_slot = equipSlot
    db.exec("UPDATE inventory_items SET data = ? WHERE id = ?", serialize(itemData), itemId)
    local wid = getWeaponId(item)
    if wid then giveWeapon(source, wid, 500, true) end
    return true
end

function Inventory.unequipItem(source, itemId)
    local charId = getCharacterId(source)
    if not charId then return false end
    local inv, _ = Inventory.getCharInventory(charId)
    if not inv then return false end
    local item = db.row("SELECT * FROM inventory_items WHERE id = ? AND inventory_id = ?", itemId, inv.id)
    if not item then return false end
    local itemData = deserialize(item.data) or {}
    itemData.equip_slot = nil
    db.exec("UPDATE inventory_items SET data = ? WHERE id = ?", serialize(itemData), itemId)
    local wid = getWeaponId(item)
    if wid then takeWeapon(source, wid) end
    return true
end

function Inventory.openInventory(source)
    local charId = getCharacterId(source)
    if not charId then return end
    local inv, items = Inventory.getCharInventory(charId)
    if not inv then return end
    local data = {
        slots = inv.slots,
        max_weight = inv.max_weight,
        items = items or {}
    }
    triggerClientEvent(source, "mochi:inventory-open", source, data)
    EventBus.emit(EventBus.EVENTS.INVENTORY_OPEN, source)
end

addEvent("mochi:inventory-open", true)
addEventHandler("mochi:inventory-open", root, function()
    Inventory.openInventory(client)
end)

addEvent("mochi:inventory-use", true)
addEventHandler("mochi:inventory-use", root, function(itemId)
    Inventory.useItem(client, itemId)
end)

addEvent("mochi:inventory-give", true)
addEventHandler("mochi:inventory-give", root, function(targetId, itemId, quantity)
    local target = getPlayerById(targetId)
    if target then
        Inventory.giveItem(client, target, itemId, quantity)
    end
end)

addEvent("mochi:inventory-drop", true)
addEventHandler("mochi:inventory-drop", root, function(itemId, quantity)
    Inventory.dropItem(client, itemId, quantity)
end)

addEvent("mochi:inventory-move", true)
addEventHandler("mochi:inventory-move", root, function(itemId, toSlot)
    local charId = getCharacterId(client)
    if charId then Inventory.moveItem(charId, itemId, toSlot) end
end)

addEvent("mochi:inventory-equip", true)
addEventHandler("mochi:inventory-equip", root, function(itemId, equipSlot)
    if client then Inventory.equipItem(client, itemId, equipSlot) end
end)

addEvent("mochi:inventory-unequip", true)
addEventHandler("mochi:inventory-unequip", root, function(itemId)
    if client then Inventory.unequipItem(client, itemId) end
end)
