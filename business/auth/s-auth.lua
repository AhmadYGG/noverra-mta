Auth = {}

local loggedInPlayers = {}

function Auth.isLoggedIn(source)
    return loggedInPlayers[source] ~= nil
end

function Auth.login(source, username, password)
    if Auth.isLoggedIn(source) then
        sendMessage(source, "error", "Anda sudah login.")
        return false
    end
    local hash = hashPassword(password)
    local row = db.row("SELECT * FROM accounts WHERE username = ? AND password = ?", username, hash)
    if not row then
        sendMessage(source, "error", "Username atau password salah.")
        Logger.info("AUTH", "Failed login attempt for '%s' (IP: %s)", username, getPlayerIP(source))
        return false
    end
    if row.banned == 1 then
        sendMessage(source, "error", "Akun Anda telah di-ban. Alasan: " .. (row.ban_reason or "Tidak ada alasan"))
        return false
    end
    loggedInPlayers[source] = row.id
    setElementData(source, "account:id", row.id)
    setElementData(source, "account:username", row.username)
    setElementData(source, "account:banned", row.banned)
    setElementData(source, "logged_in", true)
    db.exec("UPDATE accounts SET last_ip = ?, last_login = ? WHERE id = ?",
        getPlayerIP(source), getRealTime().timestamp, row.id)
    sendMessage(source, "success", "Selamat datang kembali, " .. row.username .. "!")
    Logger.info("AUTH", "'%s' logged in (ID: %d)", row.username, row.id)
    triggerClientEvent(source, "mochi:auth-login-success", source)
    EventBus.emit(EventBus.EVENTS.PLAYER_LOGIN, source, row)
    Characters.showSelector(source)
    return true
end

function Auth.register(source, username, password, email)
    if Auth.isLoggedIn(source) then
        sendMessage(source, "error", "Anda sudah login. Logout terlebih dahulu.")
        return false, "already_logged_in"
    end
    if not username or #username < 3 or #username > 32 then
        sendMessage(source, "error", "Username harus 3-32 karakter.")
        return false, "invalid_username"
    end
    if not password or #password < 4 then
        sendMessage(source, "error", "Password minimal 4 karakter.")
        return false, "invalid_password"
    end
    if not isValidName(username) then
        sendMessage(source, "error", "Username hanya boleh huruf, angka, dan underscore.")
        return false, "invalid_chars"
    end
    local exists = db.exists("accounts", "username = ?", username)
    if exists then
        sendMessage(source, "error", "Username sudah digunakan.")
        return false, "exists"
    end
    local hash = hashPassword(password)
    local id = db.insert("accounts", {
        username = username,
        password = hash,
        email = email or "",
        last_ip = getPlayerIP(source),
        last_login = getRealTime().timestamp,
        created_at = getRealTime().timestamp
    })
    if not id then
        sendMessage(source, "error", "Gagal mendaftarkan akun.")
        return false, "db_error"
    end
    sendMessage(source, "success", "Akun berhasil dibuat! Silakan login.")
    Logger.info("AUTH", "New account '%s' (ID: %d)", username, id)
    EventBus.emit(EventBus.EVENTS.PLAYER_REGISTER, source, id, username)
    return true, id
end

function Auth.logout(source)
    if not Auth.isLoggedIn(source) then return false end
    local accountId = loggedInPlayers[source]
    local charId = getCharacterId(source)
    if charId then
        Util.savePlayerData(source)
        EventBus.emit(EventBus.EVENTS.PLAYER_LOGOUT, source, charId)
    end
    loggedInPlayers[source] = nil
    local data = getElementData(source)
    if data then
        for k, _ in pairs(data) do
            if string.find(k, "account:") or string.find(k, "char:") then
                setElementData(source, k, nil)
            end
        end
    end
    setElementData(source, "logged_in", false)
    sendMessage(source, "info", "Anda telah logout.")
    Logger.info("AUTH", "Account %d logged out", accountId)
end

function Auth.getAccountId(source)
    return loggedInPlayers[source]
end

addEvent("mochi:login", true)
addEventHandler("mochi:login", root, function(username, password)
    Auth.login(client, username, password)
end)

addEvent("mochi:register", true)
addEventHandler("mochi:register", root, function(username, password, email)
    Auth.register(client, username, password, email)
end)

addEventHandler("onPlayerQuit", root, function(reason)
    local source = source
    if Auth.isLoggedIn(source) then
        local charId = getCharacterId(source)
        if charId then Util.savePlayerData(source) end
        Auth.logout(source)
    end
    loggedInPlayers[source] = nil
end)
