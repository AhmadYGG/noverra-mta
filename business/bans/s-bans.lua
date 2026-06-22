Ban = {}

function Ban.create(admin, target, reason, duration)
    if not isElement(target) or getElementType(target) ~= "player" then return nil end
    local adminId = getElementData(admin, "char:id") or 0
    local adminName = getPlayerName(admin)
    local targetAcc = getPlayerAccount(target)
    local accountId = getElementData(target, "account:id")
    local charId = getElementData(target, "char:id")
    local ip = getPlayerIP(target)
    local serial = getPlayerSerial(target)
    local banDate = getRealTime().timestamp
    local expires = duration and (banDate + duration) or 0
    if not accountId then
        local accName = targetAcc and not isGuestAccount(targetAcc) and getAccountName(targetAcc) or ""
        local row = accName ~= "" and DB.row("SELECT id FROM accounts WHERE username = ?", accName)
        if row then accountId = row.id end
    end
    local banId = DB.insert("bans", {
        account_id = accountId,
        character_id = charId,
        ip = ip,
        serial = serial,
        admin_id = adminId,
        admin_name = adminName,
        reason = reason or "Banned by admin",
        ban_date = banDate,
        expires_at = expires,
        active = 1
    })
    local targetName = targetAcc and not isGuestAccount(targetAcc) and getAccountName(targetAcc) or getPlayerName(target)
    addBan(admin, target, ip, targetName, serial, reason or "Banned by admin", duration or 0)
    if accountId then
        DB.exec("UPDATE accounts SET banned = 1, ban_reason = ? WHERE id = ?", reason, accountId)
    end
    return banId
end

function Ban.isPlayerBanned(player)
    if not isElement(player) or getElementType(player) ~= "player" then return false, nil end
    local accountId = getElementData(player, "account:id")
    local charId = getElementData(player, "char:id")
    local ip = getPlayerIP(player)
    local serial = getPlayerSerial(player)
    local ts = getRealTime().timestamp
    local conditions = {}
    local params = {}
    if accountId then
        table.insert(conditions, "(account_id = ?)")
        table.insert(params, accountId)
    end
    if charId then
        table.insert(conditions, "(character_id = ?)")
        table.insert(params, charId)
    end
    if ip and ip ~= "" then
        table.insert(conditions, "(ip = ?)")
        table.insert(params, ip)
    end
    if serial and serial ~= "" then
        table.insert(conditions, "(serial = ?)")
        table.insert(params, serial)
    end
    if #conditions == 0 then return false, nil end
    local where = table.concat(conditions, " OR ")
    local row = DB.row(string.format("SELECT * FROM bans WHERE (%s) AND active = 1 AND (expires_at = 0 OR expires_at > ?) ORDER BY ban_date DESC LIMIT 1", where), unpack(params), ts)
    if row then
        local expired = row.expires_at > 0 and ts >= row.expires_at
        if expired then
            DB.exec("UPDATE bans SET active = 0 WHERE id = ?", row.id)
            return false, nil
        end
        return true, row
    end
    return false, nil
end

function Ban.isAccountBanned(accountId)
    if not accountId then return false, nil end
    local ts = getRealTime().timestamp
    local row = DB.row("SELECT * FROM bans WHERE account_id = ? AND active = 1 AND (expires_at = 0 OR expires_at > ?) ORDER BY ban_date DESC LIMIT 1", accountId, ts)
    if row then
        local expired = row.expires_at > 0 and ts >= row.expires_at
        if expired then
            DB.exec("UPDATE bans SET active = 0 WHERE id = ?", row.id)
            return false, nil
        end
        return true, row
    end
    return false, nil
end

function Ban.unban(admin, banId, reason)
    local row = DB.row("SELECT * FROM bans WHERE id = ?", banId)
    if not row or row.active ~= 1 then return false, "not_found" end
    local adminId = getElementData(admin, "char:id") or 0
    DB.exec("UPDATE bans SET active = 0, unbanned_by = ?, unbanned_at = ?, unbanned_reason = ? WHERE id = ?",
        adminId, getRealTime().timestamp, reason or "Unbanned by admin", banId)
    if row.account_id then
        DB.exec("UPDATE accounts SET banned = 0, ban_reason = NULL WHERE id = ?", row.account_id)
    end
    if row.ip and row.ip ~= "" then
        local mtaBans = getBans()
        if mtaBans then
            for _, b in ipairs(mtaBans) do
                if getBanIP(b) == row.ip then
                    removeBan(b, admin)
                end
            end
        end
    end
    if row.serial and row.serial ~= "" then
        local mtaBans = getBans()
        if mtaBans then
            for _, b in ipairs(mtaBans) do
                if getBanSerial(b) == row.serial then
                    removeBan(b, admin)
                end
            end
        end
    end
    return true, nil
end

function Ban.search(query, page, perPage)
    page = page or 1
    perPage = perPage or 50
    local offset = (page - 1) * perPage
    local where = "active = 1"
    local params = {}
    if query and query ~= "" then
        where = where .. " AND (account_id = ? OR ip LIKE ? OR serial LIKE ? OR reason LIKE ?)"
        local like = "%" .. query .. "%"
        table.insert(params, tonumber(query) or 0)
        table.insert(params, like)
        table.insert(params, like)
        table.insert(params, like)
    end
    local total = DB.scalar("SELECT COUNT(*) FROM bans WHERE " .. where, unpack(params)) or 0
    local rows = DB.query("SELECT * FROM bans WHERE " .. where .. " ORDER BY ban_date DESC LIMIT ? OFFSET ?", unpack(params), perPage, offset)
    local bans = {}
    if rows then
        for _, r in ipairs(rows) do
            table.insert(bans, {
                id = r.id,
                account_id = r.account_id,
                ip = r.ip or "",
                serial = r.serial and string.sub(r.serial, 1, 16) .. "..." or "",
                admin_name = r.admin_name or "",
                reason = r.reason or "",
                ban_date = r.ban_date,
                expires_at = r.expires_at,
                active = r.active
            })
        end
    end
    return bans, total
end

function Ban.reapplyAll()
    local ts = getRealTime().timestamp
    local rows = DB.query("SELECT * FROM bans WHERE active = 1 AND (expires_at = 0 OR expires_at > ?)", ts)
    if not rows then return end
    local count = 0
    for _, r in ipairs(rows) do
        if r.ip and r.ip ~= "" then
            local exists = false
            for _, b in ipairs(getBans()) do
                if getBanIP(b) == r.ip then
                    exists = true; break
                end
            end
            if not exists then
                addBan(nil, nil, r.ip, nil, r.serial, r.reason, r.expires_at > 0 and (r.expires_at - ts) or 0)
                count = count + 1
            end
        elseif r.serial and r.serial ~= "" then
            local exists = false
            for _, b in ipairs(getBans()) do
                if getBanSerial(b) == r.serial then
                    exists = true; break
                end
            end
            if not exists then
                addBan(nil, nil, nil, nil, r.serial, r.reason, r.expires_at > 0 and (r.expires_at - ts) or 0)
                count = count + 1
            end
        end
    end
    Logger.info("BAN", "Re-applied %d bans from database", count)
end

Logger.info("BAN", "Ban module loaded")