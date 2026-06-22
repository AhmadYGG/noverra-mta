EventBus = {}
local listeners = {}

function EventBus.on(event, handler, priority)
    priority = priority or 0
    if not listeners[event] then
        listeners[event] = {}
    end
    table.insert(listeners[event], { handler = handler, priority = priority })
    table.sort(listeners[event], function(a, b) return a.priority > b.priority end)
end

function EventBus.off(event, handler)
    if not listeners[event] then return end
    for i = #listeners[event], 1, -1 do
        if listeners[event][i].handler == handler then
            table.remove(listeners[event], i)
        end
    end
    if #listeners[event] == 0 then
        listeners[event] = nil
    end
end

function EventBus.emit(event, ...)
    if not listeners[event] then return true end
    local ok = true
    for _, listener in ipairs(listeners[event]) do
        local success, err = pcall(listener.handler, ...)
        if not success then
            Logger.error("EVENTBUS", "Handler error in '%s': %s", event, tostring(err))
            ok = false
        end
    end
    return ok
end

function EventBus.emitAsync(event, ...)
    if not listeners[event] then return end
    for _, listener in ipairs(listeners[event]) do
        local success, err = pcall(listener.handler, ...)
        if not success then
            Logger.error("EVENTBUS", "Async handler error in '%s': %s", event, tostring(err))
        end
    end
end

function EventBus.clear(event)
    if event then
        listeners[event] = nil
    else
        listeners = {}
    end
end

function EventBus.getListeners(event)
    return listeners[event] and #listeners[event] or 0
end

EventBus.EVENTS = {
    -- Auth
    PLAYER_LOGIN = "mochi:playerLogin",
    PLAYER_LOGOUT = "mochi:playerLogout",
    PLAYER_REGISTER = "mochi:playerRegister",
    -- Character
    CHARACTER_SELECT = "mochi:characterSelect",
    CHARACTER_CREATE = "mochi:characterCreate",
    CHARACTER_DELETE = "mochi:characterDelete",
    CHARACTER_SPAWN = "mochi:characterSpawn",
    -- Inventory
    INVENTORY_OPEN = "mochi:inventoryOpen",
    INVENTORY_CLOSE = "mochi:inventoryClose",
    INVENTORY_USE = "mochi:inventoryUse",
    INVENTORY_DROP = "mochi:inventoryDrop",
    INVENTORY_GIVE = "mochi:inventoryGive",
    -- Vehicle
    VEHICLE_ENTER = "mochi:vehicleEnter",
    VEHICLE_EXIT = "mochi:vehicleExit",
    VEHICLE_START = "mochi:vehicleStart",
    VEHICLE_LOCK = "mochi:vehicleLock",
    -- Property
    PROPERTY_ENTER = "mochi:propertyEnter",
    PROPERTY_EXIT = "mochi:propertyExit",
    PROPERTY_BUY = "mochi:propertyBuy",
    PROPERTY_LOCK = "mochi:propertyLock",
    -- Jobs
    JOB_START = "mochi:jobStart",
    JOB_QUIT = "mochi:jobQuit",
    JOB_COMPLETE = "mochi:jobComplete",
    -- Admin
    ADMIN_ACTION = "mochi:adminAction",
    -- Chat
    CHAT_MESSAGE = "mochi:chatMessage",
    CHAT_ME = "mochi:chatMe",
    CHAT_DO = "mochi:chatDo",
    CHAT_OOC = "mochi:chatOoc",
    CHAT_RADIO = "mochi:chatRadio",
    CHAT_PHONE = "mochi:chatPhone",
    -- Core
    PLAYER_JOIN = "mochi:playerJoin",
    PLAYER_QUIT = "mochi:playerQuit",
    PLAYER_DEATH = "mochi:playerDeath",
    PLAYER_RESPAWN = "mochi:playerRespawn",
    SERVER_START = "mochi:serverStart",
    SERVER_STOP = "mochi:serverStop",
    -- GUI
    GUI_BUTTON_CLICK = "mochi:guiButtonClick",
    GUI_INPUT_CHANGE = "mochi:guiInputChange",
    GUI_CLOSE = "mochi:guiClose",
    -- core_server additions
    AUTH_LOGIN = "core:auth-login",
    AUTH_LOGOUT = "core:auth-logout",
    AUTH_REGISTER = "core:auth-register",
    AUTH_LOGIN_FAIL = "core:auth-login-fail",
    CHAR_SPAWN = "core:char-spawn",
    CHAR_SAVE = "core:char-save",
    ECO_CASH_ADD = "core:eco-cash-add",
    ECO_CASH_REMOVE = "core:eco-cash-remove",
    ECO_BANK_ADD = "core:eco-bank-add",
    ECO_BANK_REMOVE = "core:eco-bank-remove",
    ECO_TRANSFER = "core:eco-transfer",
    ECO_PAYDAY = "core:eco-payday"
}
