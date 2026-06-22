local Clothing = {}

function Clothing.changeSkin(source, skin)
    local charId = getCharacterId(source)
    if not charId then return false end
    if not Util.isValidSkin(skin) then
        sendMessage(source, "error", "Skin tidak valid.")
        return false
    end
    setElementModel(source, skin)
    setElementData(source, "char:skin", skin)
    db.exec("UPDATE characters SET skin = ? WHERE id = ?", skin, charId)
    Logger.info("CLOTHING", "Character %d changed skin to %d", charId, skin)
    return true
end

function Clothing.saveOutfit(source, name, skin, clothes)
    local charId = getCharacterId(source)
    if not charId then return false end
    if not name or name == "" then name = "Outfit" end
    local outfits = getElementData(source, "char:outfits") or {}
    outfits[name] = { skin = skin or getElementModel(source), clothes = clothes or {} }
    setElementData(source, "char:outfits", outfits)
    sendMessage(source, "success", "Outfit " .. name .. " disimpan.")
    return true
end

function Clothing.loadOutfit(source, name)
    local outfits = getElementData(source, "char:outfits") or {}
    local outfit = outfits[name]
    if not outfit then
        sendMessage(source, "error", "Outfit tidak ditemukan.")
        return false
    end
    if outfit.skin then
        setElementModel(source, outfit.skin)
        setElementData(source, "char:skin", outfit.skin)
    end
    sendMessage(source, "success", "Outfit " .. name .. " dipakai.")
    return true
end

addEvent("mochi:clothing-change-skin", true)
addEventHandler("mochi:clothing-change-skin", root, function(skin)
    Clothing.changeSkin(client, skin)
end)

addEvent("mochi:clothing-save-outfit", true)
addEventHandler("mochi:clothing-save-outfit", root, function(name, skin, clothes)
    Clothing.saveOutfit(client, name, skin, clothes)
end)

addEvent("mochi:clothing-load-outfit", true)
addEventHandler("mochi:clothing-load-outfit", root, function(name)
    Clothing.loadOutfit(client, name)
end)
