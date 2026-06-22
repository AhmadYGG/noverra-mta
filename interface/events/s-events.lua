local InterfaceEvents = {}

function InterfaceEvents.onPlayerJoin()
    local source = source
    if not source or not isElement(source) then return end
    setElementData(source, "logged_in", false)
    setElementData(source, "char:selected", false)
    Logger.info("EVENTS", "Player joined: %s (IP: %s)", getPlayerName(source), getPlayerIP(source))
    EventBus.emit(EventBus.EVENTS.PLAYER_JOIN, source)
end

function InterfaceEvents.onPlayerQuit(reason)
    local source = source
    Logger.info("EVENTS", "Player quit: %s (%s)", getPlayerName(source), reason or "disconnect")
    EventBus.emit(EventBus.EVENTS.PLAYER_QUIT, source, reason)
end

function InterfaceEvents.onPlayerWasted(totalAmmo, killer, killerWeapon, bodypart)
    local source = source
    local charId = getCharacterId(source)
    if charId then
        setElementData(source, "char:health", 0)
        EventBus.emit(EventBus.EVENTS.PLAYER_DEATH, source, killer, killerWeapon)
    end
end

function InterfaceEvents.onPlayerSpawn(spawnpoint)
    local source = source
    local charId = getCharacterId(source)
    if charId and not getElementData(source, "char:selected") then
        Util.savePlayerData(source)
        Characters.showSelector(source)
    end
end

function InterfaceEvents.onClientReady()
    local source = client
    if getAccountId(source) then
        Characters.showSelector(source)
    end
end

function InterfaceEvents.onLogout()
    local source = client
    setElementData(source, "logged_in", false)
    setElementData(source, "char:selected", false)
    local data = getElementData(source)
    if data then
        for k, _ in pairs(data) do
            if string.find(k, "char:") then
                setElementData(source, k, nil)
            end
        end
    end
    triggerClientEvent(source, "mochi:auth-login-success", source)
end

addEvent("mochi:clientReady", true)
addEventHandler("mochi:clientReady", root, InterfaceEvents.onClientReady)

addEvent("mochi:logout", true)
addEventHandler("mochi:logout", root, InterfaceEvents.onLogout)

addEventHandler("onPlayerJoin", root, InterfaceEvents.onPlayerJoin)
addEventHandler("onPlayerQuit", root, InterfaceEvents.onPlayerQuit)
addEventHandler("onPlayerWasted", root, InterfaceEvents.onPlayerWasted)
addEventHandler("onPlayerSpawn", root, InterfaceEvents.onPlayerSpawn)

addEventHandler("onResourceStart", resourceRoot, function()
    EventBus.emit(EventBus.EVENTS.SERVER_START)
    Logger.info("EVENTS", "Mochi Roleplay v%s started", getConfig("server").version)
end)

addEventHandler("onResourceStop", resourceRoot, function()
    EventBus.emit(EventBus.EVENTS.SERVER_STOP)
    for _, player in ipairs(getElementsByType("player")) do
        if getCharacterId(player) then
            Util.savePlayerData(player)
        end
    end
    Util.stopAutoSave()
    Logger.info("EVENTS", "Mochi Roleplay stopped")
end)
