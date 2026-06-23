local Commands = {}

function Commands.register(name, handler, requiredLevel, args)
    if type(handler) == "function" then
        addCommandHandler(name, function(player, cmd, ...)
            local adminLevel = getElementData(player, "char:admin_level") or 0
            if requiredLevel and adminLevel < requiredLevel then
                sendMessage(player, "error", "Kamu tidak memiliki izin untuk command ini.")
                return
            end
            local success, err = pcall(handler, player, cmd, ...)
            if not success then
                Logger.error("CMD", "Command '%s' error from %s: %s", cmd, getPlayerName(player), tostring(err))
                sendMessage(player, "error", "Terjadi error pada command.")
            end
        end)
        Logger.info("CMDS", "Registered command: /%s", name)
    end
end

function Commands.helpCommand(player)
    local adminLevel = getElementData(player, "char:admin_level") or 0
    local lines = {
        "#FFD700=== Mochi Roleplay Commands ===",
        "#FFFFFF/me [action] - Lakukan aksi",
        "#FFFFFF/do [action] - Deskripsikan aksi",
        "#FFFFFF/ooc [msg] - Out of character chat",
        "#FFFFFF/b [msg] - OOC lokal",
        "#FFFFFF/inv - Buka inventory",
        "#FFFFFF/advert [msg] - Iklan ($50)",
        "#FFFFFF/sms [nomor] [pesan] - Kirim SMS",
        "#FFFFFF/gps [tujuan] - GPS",
    }
    if adminLevel >= 1 then
        lines[#lines + 1] = "#FF44FF=== Admin Commands ==="
        lines[#lines + 1] = "#FF44FF/a [msg] - Admin chat"
        lines[#lines + 1] = "#FF44FF/kick [player] [reason]"
        lines[#lines + 1] = "#FF44FF/freeze [player]"
        lines[#lines + 1] = "#FF44FF/tp [player]"
        lines[#lines + 1] = "#FF44FF/veh [model]"
        lines[#lines + 1] = "#FF44FF/spectate [player]"
        lines[#lines + 1] = "#FF44FF/goto [x] [y] [z]"
        lines[#lines + 1] = "#FF44FF/warn [player] [reason]"
        lines[#lines + 1] = "#FF44FF/announce [msg]"
    end
    if adminLevel >= 2 then
        lines[#lines + 1] = "#FF44FF/slay [player]"
        lines[#lines + 1] = "#FF44FF/setadmin [player] [level]"
        lines[#lines + 1] = "#FF44FF/ban [player] [reason]"
    end
    for _, line in ipairs(lines) do
        outputChatBox(line, player, 255, 255, 255, true)
    end
end

function Commands.meCommand(player, _, ...)
    if select("#", ...) < 1 then
        sendMessage(player, "error", "Gunakan: /me [aksi]")
        return
    end
    local text = table.concat({ ... }, " ")
    local name = Util.getFullName(player)
    local x, y, z = getElementPosition(player)
    local nearby = Util.getPlayersInRange(x, y, z, 20)
    for _, p in ipairs(nearby) do
        outputChatBox("* " .. name .. " " .. text, p, 194, 162, 218, true)
    end
end

function Commands.actionCommand(player, _, ...)
    if select("#", ...) < 1 then
        sendMessage(player, "error", "Gunakan: /do [deskripsi]")
        return
    end
    local text = table.concat({ ... }, " ")
    local name = Util.getFullName(player)
    local x, y, z = getElementPosition(player)
    local nearby = Util.getPlayersInRange(x, y, z, 20)
    for _, p in ipairs(nearby) do
        outputChatBox("* " .. text .. " (( " .. name .. " ))", p, 194, 162, 218, true)
    end
end

function Commands.oocCommand(player, _, ...)
    if select("#", ...) < 1 then
        sendMessage(player, "error", "Gunakan: /ooc [pesan]")
        return
    end
    local text = table.concat({ ... }, " ")
    local name = getPlayerName(player)
    local x, y, z = getElementPosition(player)
    local nearby = Util.getPlayersInRange(x, y, z, 30)
    for _, p in ipairs(nearby) do
        outputChatBox("[OOC] " .. name .. ": " .. text, p, 148, 204, 255, true)
    end
end

function Commands.bCommand(player, _, ...)
    if select("#", ...) < 1 then return end
    local text = table.concat({ ... }, " ")
    local x, y, z = getElementPosition(player)
    local nearby = Util.getPlayersInRange(x, y, z, 15)
    for _, p in ipairs(nearby) do
        outputChatBox("[OOC] " .. text, p, 200, 200, 200, true)
    end
end

function Commands.invCommand(player)
    triggerEvent("mochi:inventory-open", player)
end

function Commands.smsCommand(player, _, number, ...)
    if not number or select("#", ...) < 1 then
        sendMessage(player, "error", "Gunakan: /sms [nomor] [pesan]")
        return
    end
    local msg = table.concat({ ... }, " ")
    triggerEvent("mochi:phone-sms", player, number, msg)
end

function Commands.advertCommand(player, _, ...)
    if select("#", ...) < 1 then
        sendMessage(player, "error", "Gunakan: /advert [pesan]")
        return
    end
    local cash = getElementData(player, "char:cash") or 0
    if cash < 50 then
        sendMessage(player, "error", "Biaya $50. Uang tidak cukup.")
        return
    end
    setElementData(player, "char:cash", cash - 50)
    local text = table.concat({ ... }, " ")
    sendToAll("news", "[AD] " .. text)
end

function Commands.adminChat(player, _, ...)
    if select("#", ...) < 1 then return end
    local adminLevel = getElementData(player, "char:admin_level") or 0
    if adminLevel < 1 then
        sendMessage(player, "error", "Kamu bukan admin.")
        return
    end
    local text = table.concat({ ... }, " ")
    local name = Util.getFullName(player)
    for _, p in ipairs(getElementsByType("player")) do
        local lvl = getElementData(p, "char:admin_level") or 0
        if lvl > 0 then
            outputChatBox("[ADMIN] " .. name .. ": " .. text, p, 255, 68, 255, true)
        end
    end
end

function Commands.kickCommand(player, _, targetName, ...)
    if not targetName then
        sendMessage(player, "error", "Gunakan: /kick [player] [reason]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    local reason = select("#", ...) > 0 and table.concat({ ... }, " ") or "Kicked by admin"
    triggerEvent("mochi:admin-kick", player, target, reason)
end

function Commands.freezeCommand(player, _, targetName)
    if not targetName then
        sendMessage(player, "error", "Gunakan: /freeze [player]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    Admin.freeze(player, target)
end

function Commands.tpCommand(player, _, targetName)
    if not targetName then
        sendMessage(player, "error", "Gunakan: /tp [player]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    Admin.teleport(player, target)
end

function Commands.vehCommand(player, _, model)
    if not model then
        sendMessage(player, "error", "Gunakan: /veh [model]")
        return
    end
    Admin.veh(player, model)
end

function Commands.spectateCommand(player, _, targetName)
    if not targetName then
        sendMessage(player, "error", "Gunakan: /spectate [player]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    Admin.spectate(player, target)
end

function Commands.gotoCommand(player, _, x, y, z)
    if not x or not y then
        sendMessage(player, "error", "Gunakan: /goto [x] [y] [z]")
        return
    end
    Admin.goto(player, tonumber(x), tonumber(y), tonumber(z))
end

function Commands.warnCommand(player, _, targetName, ...)
    if not targetName or select("#", ...) < 1 then
        sendMessage(player, "error", "Gunakan: /warn [player] [reason]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    Admin.warn(player, target, table.concat({ ... }, " "))
end

function Commands.announceCommand(player, _, ...)
    if select("#", ...) < 1 then
        sendMessage(player, "error", "Gunakan: /announce [msg]")
        return
    end
    Admin.announce(player, table.concat({ ... }, " "))
end

function Commands.slayCommand(player, _, targetName)
    if not targetName then
        sendMessage(player, "error", "Gunakan: /slay [player]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    Admin.slay(player, target)
end

function Commands.setadminCommand(player, _, targetName, level)
    if not targetName or not level then
        sendMessage(player, "error", "Gunakan: /setadmin [player] [level]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    Admin.setAdmin(player, target, tonumber(level) or 0)
end

function Commands.banCommand(player, _, targetName, ...)
    if not targetName then
        sendMessage(player, "error", "Gunakan: /ban [player] [reason]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    local reason = select("#", ...) > 0 and table.concat({ ... }, " ") or "Banned"
    Admin.ban(player, target, reason)
end

function Commands.helpCommand(player)
    local lines = {
        "#FFD700=== Mochi Roleplay Commands ===",
        "#FFFFFF/help - Bantuan",
        "#FFFFFF/me [aksi] - Lakukan aksi",
        "#FFFFFF/do [deskripsi] - Deskripsikan aksi",
        "#FFFFFF/ooc [msg] - Out of character chat",
        "#FFFFFF/b [msg] - OOC lokal",
        "#FFFFFF/inv - Buka inventory",
        "#FFFFFF/sms [nomor] [pesan] - Kirim SMS",
        "#FFFFFF/advert [msg] - Iklan ($50)",
        "#FFFFFF/gps [tujuan] - GPS",
        "#FFFFFF/report [msg] - Lapor ke admin"
    }
    local adminLevel = getElementData(player, "char:admin_level") or 0
    if adminLevel >= 1 then
        lines[#lines + 1] = "#FF44FF=== Admin Commands ==="
        lines[#lines + 1] = "#FF44FF/a [msg] - Admin chat"
        lines[#lines + 1] = "#FF44FF/kick [player] [reason]"
        lines[#lines + 1] = "#FF44FF/freeze [player]"
        lines[#lines + 1] = "#FF44FF/tp [player]"
        lines[#lines + 1] = "#FF44FF/veh [model]"
        lines[#lines + 1] = "#FF44FF/spectate [player]"
        lines[#lines + 1] = "#FF44FF/goto [x] [y] [z]"
        lines[#lines + 1] = "#FF44FF/warn [player] [reason]"
        lines[#lines + 1] = "#FF44FF/announce [msg]"
    end
    if adminLevel >= 3 then
        lines[#lines + 1] = "#FF44FF/slay [player]"
        lines[#lines + 1] = "#FF44FF/setadmin [player] [level]"
        lines[#lines + 1] = "#FF44FF/ban [player] [reason]"
    end
    for _, line in ipairs(lines) do
        outputChatBox(line, player, 255, 255, 255, true)
    end
end

function Commands.gpsCommand(player, _, ...)
    local args = table.concat({ ... }, " ")
    local locations = getConfig("spawn").locations
    if args == "" then
        sendMessage(player, "info", "Lokasi GPS tersedia:")
        for _, loc in ipairs(locations) do
            outputChatBox("#FFFFFF  " .. loc.name, player, 255, 255, 255, true)
        end
        sendMessage(player, "info", "Gunakan: /gps [nama lokasi]")
        return
    end
    for _, loc in ipairs(locations) do
        if string.find(string.lower(loc.name), string.lower(args), 1, true) then
            triggerClientEvent(player, "mochi:gps-set-waypoint", player, loc.x, loc.y, loc.z, loc.name)
            sendMessage(player, "success", "GPS: Menuju " .. loc.name)
            return
        end
    end
    sendMessage(player, "error", "Lokasi tidak ditemukan. Ketik /gps untuk daftar.")
end

function Commands.reportCommand(player, _, ...)
    if select("#", ...) < 1 then
        sendMessage(player, "error", "Gunakan: /report [pesan]")
        return
    end
    local text = table.concat({ ... }, " ")
    local name = Util.getFullName(player)
    sendToAdmins(string.format("REPORT dari %s: %s", name, text))
    sendMessage(player, "success", "Report terkirim ke admin.")
end

function Commands.logoutCommand(player)
    if getCharacterId(player) then
        Util.savePlayerData(player)
    end
    triggerEvent("mochi:logout", player)
    triggerClientEvent(player, "mochi:logout", player)
end

function Commands.jobCommand(player, _, jobName)
    if not jobName then
        sendMessage(player, "info", "Pekerjaan: taxi, mechanic, trucker, fisher, lumberjack, miner, delivery")
        return
    end
    local jobMap = {
        taxi = JOB_TYPES.TAXI, mechanic = JOB_TYPES.MECHANIC, trucker = JOB_TYPES.TRUCKER,
        fisher = JOB_TYPES.FISHER, lumberjack = JOB_TYPES.LUMBERJACK, miner = JOB_TYPES.MINER,
        delivery = JOB_TYPES.DELIVERY, quit = JOB_TYPES.UNEMPLOYED
    }
    local jobType = jobMap[jobName]
    if not jobType then
        sendMessage(player, "error", "Pekerjaan tidak valid.")
        return
    end
    if jobType == 0 then
        Jobs.quit(player)
    else
        Jobs.start(player, jobType)
    end
end

function Commands.quitjobCommand(player)
    Jobs.quit(player)
end

function Commands.lockCommand(player)
    local veh = getPedOccupiedVehicle(player)
    if veh then
        Vehicles.toggleLock(veh, player)
    else
        sendMessage(player, "error", "Kamu tidak di kendaraan.")
    end
end

function Commands.friskCommand(player, _, targetName)
    if not targetName then
        sendMessage(player, "error", "Gunakan: /frisk [player]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    triggerEvent("mochi:police-frisk", player, target)
end

function Commands.wantedCommand(player, _, targetName, level, ...)
    if not targetName then
        sendMessage(player, "error", "Gunakan: /wanted [player] [level] [reason]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    local reason = select("#", ...) > 0 and table.concat({ ... }, " ") or "Tidak ada alasan"
    triggerEvent("mochi:police-wanted", player, target, reason, tonumber(level) or 1)
end

function Commands.healCommand(player, _, targetName)
    if not targetName then
        sendMessage(player, "error", "Gunakan: /heal [player]")
        return
    end
    local target = Util.getPlayerFromName(targetName)
    if not target then
        sendMessage(player, "error", "Player tidak ditemukan.")
        return
    end
    triggerEvent("mochi:ems-heal", player, target)
end

function Commands.skinCommand(player, _, skinId)
    if not skinId then
        sendMessage(player, "error", "Gunakan: /skin [id]")
        return
    end
    triggerEvent("mochi:clothing-change-skin", player, tonumber(skinId) or 0)
end

Commands.register("help", Commands.helpCommand)
Commands.register("me", Commands.meCommand)
Commands.register("do", Commands.actionCommand)
Commands.register("ooc", Commands.oocCommand)
Commands.register("b", Commands.bCommand)
Commands.register("inv", Commands.invCommand)
Commands.register("sms", Commands.smsCommand)
Commands.register("advert", Commands.advertCommand)
Commands.register("a", Commands.adminChat, 1)
Commands.register("kick", Commands.kickCommand, 10)
Commands.register("freeze", Commands.freezeCommand, 10)
Commands.register("tp", Commands.tpCommand, 10)
Commands.register("veh", Commands.vehCommand, 10)
Commands.register("spectate", Commands.spectateCommand, 10)
Commands.register("goto", Commands.gotoCommand, 10)
Commands.register("warn", Commands.warnCommand, 10)
Commands.register("announce", Commands.announceCommand, 50)
Commands.register("slay", Commands.slayCommand, 50)
Commands.register("setadmin", Commands.setadminCommand, 100)
Commands.register("ban", Commands.banCommand, 50)
Commands.register("gps", Commands.gpsCommand)
Commands.register("report", Commands.reportCommand)
Commands.register("logout", Commands.logoutCommand)
Commands.register("quit", Commands.logoutCommand)
Commands.register("job", Commands.jobCommand)
Commands.register("quitjob", Commands.quitjobCommand)
Commands.register("lock", Commands.lockCommand)
Commands.register("frisk", Commands.friskCommand)
Commands.register("wanted", Commands.wantedCommand)
Commands.register("heal", Commands.healCommand)
Commands.register("skin", Commands.skinCommand)
