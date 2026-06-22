-- Mochi Roleplay v2.0.0
-- Merged: Main Resource + Core Server

-- Initialize Database
db.init()

-- Initialize Module Manager
ModuleManager.init()

-- Register Business Modules
ModuleManager.register("auth", { dependencies = {}, onLoad = function() Logger.info("MAIN", "Auth module loaded") end })
ModuleManager.register("characters", { dependencies = {"auth"}, onLoad = function() Logger.info("MAIN", "Characters module loaded") end })
ModuleManager.register("economy", { dependencies = {"characters"}, onLoad = function() Logger.info("MAIN", "Economy module loaded") end })
ModuleManager.register("inventory", { dependencies = {"characters"}, onLoad = function() Logger.info("MAIN", "Inventory module loaded") end })
ModuleManager.register("vehicles", { dependencies = {"characters"}, onLoad = function() Logger.info("MAIN", "Vehicles module loaded") end })
ModuleManager.register("housing", { dependencies = {"characters"}, onLoad = function() Logger.info("MAIN", "Housing module loaded") end })
ModuleManager.register("jobs", { dependencies = {"characters"}, onLoad = function() Logger.info("MAIN", "Jobs module loaded") end })
ModuleManager.register("emergency", { dependencies = {"characters","jobs"}, onLoad = function() Logger.info("MAIN", "Emergency module loaded") end })
ModuleManager.register("admin", { dependencies = {"characters"}, onLoad = function() Logger.info("MAIN", "Admin module loaded") end })
ModuleManager.register("phone", { dependencies = {"characters"}, onLoad = function() Logger.info("MAIN", "Phone module loaded") end })
ModuleManager.register("clothing", { dependencies = {"characters"}, onLoad = function() Logger.info("MAIN", "Clothing module loaded") end })
ModuleManager.register("gacha", { dependencies = {"economy","inventory"}, onLoad = function() Logger.info("MAIN", "Gacha module loaded") end })
ModuleManager.register("shops", { dependencies = {"economy"}, onLoad = function() Logger.info("MAIN", "Shops module loaded") end })
ModuleManager.register("bans", { dependencies = {"auth"}, onLoad = function() Logger.info("MAIN", "Bans module loaded") end })
ModuleManager.register("voice", { dependencies = {}, onLoad = function() Logger.info("MAIN", "Voice module loaded") end })
ModuleManager.register("status", { dependencies = {"characters"}, onLoad = function() Logger.info("MAIN", "Status module loaded") end })

-- Load all modules
for name, _ in pairs(ModuleManager.getAll()) do
    ModuleManager.load(name)
end

-- Start all modules
for name, _ in pairs(ModuleManager.getAll()) do
    ModuleManager.start(name)
end

-- Re-apply active bans from database
Ban.reapplyAll()

-- Start voice if enabled
if getConfig("voice").enabled then
    Voice.start()
end

-- Start hunger/thirst decay
Status.startDecay(3000)

-- Payday Timer
local paydayTimer = setTimer(function()
    for _, p in ipairs(getElementsByType("player")) do
        if getCharacterId(p) and (getElementData(p, "char:job") or 0) > 0 then
            Economy.payday(p)
        end
    end
end, getConfig("economy").paydayInterval, 0)
Logger.info("MAIN", "Payday timer started (%d ms)", getConfig("economy").paydayInterval)

-- Server stats every 15 min
local statsTimer = setTimer(function()
    local count = #getElementsByType("player")
    DB.exec("INSERT INTO server_stats (player_count, timestamp) VALUES (?, ?)", count, getRealTime().timestamp)
end, 900000, 0)

-- Start auto-save every 2 minutes
Util.startAutoSave(120000)

addEvent("mochi:save-data", true)
addEventHandler("mochi:save-data", root, function()
    Util.savePlayerData(client)
end)

-- Save on resource stop
addEventHandler("onResourceStop", resourceRoot, function()
    if paydayTimer then killTimer(paydayTimer) end
    if statsTimer then killTimer(statsTimer) end
    Status.stopDecay()
    Voice.stop()
    for _, p in ipairs(getElementsByType("player")) do
        if getCharacterId(p) then
            Util.savePlayerData(p)
        end
    end
    Util.stopAutoSave()
    Logger.info("MAIN", "Server stopping - all data saved")
end)

Logger.info("MAIN", string.format("=== Mochi Roleplay v%s started on %s ===",
    getConfig("server").version, getConfig("server").name))