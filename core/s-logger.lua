Logger = {}
local logLevels = { DEBUG = 1, INFO = 2, WARN = 3, ERROR = 4, FATAL = 5 }
local currentLevel = logLevels.DEBUG

local logFile = "logs/mochi.log"

function Logger.setLevel(level)
    currentLevel = logLevels[level] or logLevels.INFO
end

function Logger._log(level, tag, message, ...)
    if logLevels[level] < currentLevel then return end
    local timestamp = getRealTime()
    local formatted = string.format("[%s][%s][%s] %s",
        string.format("%02d:%02d:%02d", timestamp.hour, timestamp.minute, timestamp.second),
        level, tag, string.format(message, ...)
    )
    local colorMap = { DEBUG = 0xAAAAAA, INFO = 0x00FF00, WARN = 0xFFFF00, ERROR = 0xFF0000, FATAL = 0xFF00FF }
    iprint(string.format("#%06x%s", colorMap[level] or 0xFFFFFF, formatted))
    if getConfig("server.debug") or logLevels[level] >= logLevels.WARN then
        local file = fileOpen(logFile, false)
        if file then
            fileSetPos(file, fileGetSize(file))
            fileWrite(file, formatted .. "\n")
            fileClose(file)
        else
            file = fileCreate(logFile)
            if file then
                fileWrite(file, formatted .. "\n")
                fileClose(file)
            end
        end
    end
end

function Logger.debug(tag, msg, ...) Logger._log("DEBUG", tag, msg, ...) end
function Logger.info(tag, msg, ...) Logger._log("INFO", tag, msg, ...) end
function Logger.warn(tag, msg, ...) Logger._log("WARN", tag, msg, ...) end
function Logger.error(tag, msg, ...) Logger._log("ERROR", tag, msg, ...) end
function Logger.fatal(tag, msg, ...) Logger._log("FATAL", tag, msg, ...) end
