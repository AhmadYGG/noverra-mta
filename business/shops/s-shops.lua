local Shops = {}

CLOTHING_ITEMS = {
    { id = 1, name = "Casual Outfit", model = 250, price = 500, category = "clothing" },
    { id = 2, name = "Business Suit", model = 217, price = 2500, category = "clothing" },
    { id = 3, name = "Tracksuit", model = 59, price = 800, category = "clothing" },
    { id = 4, name = "Leather Jacket", model = 155, price = 1500, category = "clothing" },
    { id = 5, name = "Police Uniform", model = 284, price = 3000, category = "clothing" },
    { id = 6, name = "Paramedic", model = 274, price = 2000, category = "clothing" },
    { id = 7, name = "Mechanic Jumpsuit", model = 50, price = 1200, category = "clothing" },
    { id = 8, name = "Formal Dress", model = 63, price = 3500, category = "clothing" },
    { id = 9, name = "Biker Leather", model = 254, price = 1800, category = "clothing" },
    { id = 10, name = "Hawaiian Shirt", model = 100, price = 600, category = "clothing" },
}

VEHICLE_ITEMS = {
    { id = 101, name = "Faggio", model = 462, price = 5000, category = "vehicle" },
    { id = 102, name = "Manana", model = 410, price = 15000, category = "vehicle" },
    { id = 103, name = "Sentinel", model = 405, price = 35000, category = "vehicle" },
    { id = 104, name = "Elegy", model = 562, price = 50000, category = "vehicle" },
    { id = 105, name = "Sultan", model = 560, price = 65000, category = "vehicle" },
    { id = 106, name = "Buffalo", model = 402, price = 80000, category = "vehicle" },
    { id = 107, name = "Infernus", model = 411, price = 150000, category = "vehicle" },
    { id = 108, name = "Cheetah", model = 415, price = 120000, category = "vehicle" },
    { id = 109, name = "Patriot", model = 470, price = 90000, category = "vehicle" },
    { id = 110, name = "Rancher", model = 489, price = 55000, category = "vehicle" },
}

function Shops.getItems(category)
    if category == "clothing" then return CLOTHING_ITEMS end
    if category == "vehicle" then return VEHICLE_ITEMS end
    local all = {}; for _, v in ipairs(CLOTHING_ITEMS) do table.insert(all, v) end; for _, v in ipairs(VEHICLE_ITEMS) do table.insert(all, v) end; return all
end

function Shops.buy(source, itemId)
    local charId = Util.getCharacterId(source)
    if not charId then return end
    local item = nil
    for _, v in ipairs(CLOTHING_ITEMS) do if v.id == itemId then item = v; break end end
    if not item then for _, v in ipairs(VEHICLE_ITEMS) do if v.id == itemId then item = v; break end end end
    if not item then Util.sendMessage(source, "error", "Item tidak ditemukan."); return end
    local cash = Economy.getCash(source)
    if cash < item.price then Util.sendMessage(source, "error", "Uang tidak cukup. Butuh $" .. item.price); return end
    Economy.removeCash(source, item.price, "shop_purchase")
    if item.category == "clothing" then
        setElementModel(source, item.model)
        DB.exec("UPDATE characters SET skin = ? WHERE id = ?", item.model, charId)
        Util.sendMessage(source, "success", "Membeli " .. item.name .. " seharga $" .. item.price)
    elseif item.category == "vehicle" then
        local plate = string.upper(string.char(math.random(65,90)) .. math.random(100,999))
        DB.insert("vehicles_core", { owner_id = charId, model = item.model, plate = plate, color1 = math.random(0,125), color2 = math.random(0,125), created_at = getRealTime().timestamp })
        Util.sendMessage(source, "success", "Membeli " .. item.name .. " (plat " .. plate .. ") seharga $" .. item.price)
    end
end

addEvent("core:shop-buy", true)
addEventHandler("core:shop-buy", root, function(itemId) Shops.buy(client, itemId) end)

addEvent("core:shop-items", true)
addEventHandler("core:shop-items", root, function(category)
    triggerClientEvent(client, "core:shop-items-data", client, Shops.getItems(category))
end)