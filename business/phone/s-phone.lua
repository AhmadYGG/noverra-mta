Phone = {}

function Phone.sendSMS(source, targetNumber, message)
    local charId = getCharacterId(source)
    if not charId then return false end
    local senderNum = getElementData(source, "char:phone_number") or ""
    if senderNum == "" then
        sendMessage(source, "error", "Kamu tidak punya nomor telepon.")
        return false
    end
    if not message or #message < 1 or #message > 500 then
        sendMessage(source, "error", "Pesan 1-500 karakter.")
        return false
    end
    local targetPlayer = nil
    for _, player in ipairs(getElementsByType("player")) do
        local num = getElementData(player, "char:phone_number") or ""
        if num == targetNumber then
            targetPlayer = player
            break
        end
    end
    if not targetPlayer then
        sendMessage(source, "error", "Nomor tidak ditemukan.")
        return false
    end
    local targetCharId = getCharacterId(targetPlayer)
    db.insert("phone_messages", {
        sender_id = charId,
        receiver_id = targetCharId,
        message = message,
        timestamp = getRealTime().timestamp,
        read = 0
    })
    sendMessage(source, "info", string.format("[SMS ke %s] %s", targetNumber, message))
    triggerClientEvent(targetPlayer, "mochi:phone-sms-receive", targetPlayer, senderNum, message, getRealTime().timestamp)
    sendMessage(targetPlayer, "info", string.format("[SMS dari %s] %s", senderNum, message))
    Logger.info("PHONE", "SMS from %s to %s: %s", senderNum, targetNumber, message)
    return true
end

function Phone.getMessages(charId)
    return db.query("SELECT * FROM phone_messages WHERE sender_id = ? OR receiver_id = ? ORDER BY timestamp DESC LIMIT 50", charId, charId)
end

function Phone.addContact(source, name, number)
    local charId = getCharacterId(source)
    if not charId then return false end
    if not name or name == "" then return false end
    if not Util.isValidPhoneNumber(number) then
        sendMessage(source, "error", "Format nomor tidak valid.")
        return false
    end
    local exists = db.exists("phone_contacts", "owner_id = ? AND phone_number = ?", charId, number)
    if exists then
        sendMessage(source, "error", "Kontak sudah ada.")
        return false
    end
    db.insert("phone_contacts", { owner_id = charId, contact_name = name, phone_number = number })
    sendMessage(source, "success", "Kontak " .. name .. " ditambahkan.")
    return true
end

function Phone.getContacts(charId)
    return db.query("SELECT * FROM phone_contacts WHERE owner_id = ?", charId)
end

addEvent("mochi:phone-sms", true)
addEventHandler("mochi:phone-sms", root, function(number, message)
    Phone.sendSMS(client, number, message)
end)

addEvent("mochi:phone-add-contact", true)
addEventHandler("mochi:phone-add-contact", root, function(name, number)
    Phone.addContact(client, name, number)
end)
