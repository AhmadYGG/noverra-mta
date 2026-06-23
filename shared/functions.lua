function split(str, sep)
    if not str then return {} end
    if sep == nil then sep = "," end
    local result, i = {}, 1
    for part in string.gmatch(str, "([^" .. sep .. "]+)") do
        result[i] = part
        i = i + 1
    end
    return result
end

function trim(str)
    if not str then return "" end
    return string.match(str, "^%s*(.-)%s*$") or str
end

function utf8len(str)
    if not str then return 0 end
    local _, count = string.gsub(str, "[^\128-\193]", "")
    return count
end

function isValidName(str)
    if not str or #str < 2 or #str > 32 then return false end
    return string.match(str, "^[A-Za-z][A-Za-z0-9_ ]*$") ~= nil
end

function deepCopy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in pairs(t) do
        copy[deepCopy(k)] = deepCopy(v)
    end
    return copy
end

function tableSize(t)
    local count = 0
    for _ in pairs(t) do count = count + 1 end
    return count
end

function randomString(len)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local str = ""
    math.randomseed(getTickCount())
    for _ = 1, len do
        str = str .. string.sub(chars, math.random(1, #chars), math.random(1, #chars))
    end
    return str
end

function tableFind(t, val)
    for i, v in ipairs(t) do
        if v == val then return i end
    end
    return false
end

function tableKeys(t)
    local keys = {}
    for k in pairs(t) do keys[#keys + 1] = k end
    return keys
end

function hashPassword(password)
    return md5(password .. "mochi_salt_2024")
end

function generateToken()
    return randomString(32)
end

function getCharacterId(source)
    if not source then return nil end
    return getElementData(source, "char:id") or nil
end

function getAccountId(source)
    if not source then return nil end
    return getElementData(source, "account:id") or nil
end

function hasAdminLevel(source, level)
    local admin = getElementData(source, "char:admin_level") or 0
    return admin >= level
end

local CHAT_CEF_COLORS = {
    info = {68, 136, 255}, success = {68, 255, 68}, error = {255, 68, 68},
    admin = {255, 68, 255}, server = {255, 215, 0}, economy = {68, 221, 68},
    job = {255, 170, 0}, me = {194, 162, 218}, ["do"] = {194, 162, 218},
    ooc = {148, 204, 255}, news = {255, 215, 0}
}

local function cefChat(target, p, msg, msgType)
    if triggerClientEvent then
        local c = CHAT_CEF_COLORS[msgType] or {255, 255, 255}
        local clean = msg:gsub("#%x%x%x%x%x%x", ""):gsub("%[%w+%]", function(tag) return tag end)
        triggerClientEvent(target, "mochi:chat-cef", target, p .. " " .. clean, c[1], c[2], c[3])
    end
end

function sendMessage(source, msgType, msg)
    local prefix = {
        info = "#4488FF[INFO]", success = "#44FF44[SUCCESS]", error = "#FF4444[ERROR]",
        admin = "#FF44FF[ADMIN]", server = "#FFD700[SERVER]", me = "#C2A2DA",
        ["do"] = "#C2A2DA", ooc = "#94CCFF", news = "#FFD700"
    }
    local p = prefix[msgType] or "#FFFFFF"
    outputChatBox(p .. " " .. msg, source, 255, 255, 255, true)
    cefChat(source, p, msg, msgType)
end

function sendToAll(msgType, msg)
    local prefix = {
        info = "#4488FF[INFO]", success = "#44FF44[SUCCESS]", error = "#FF4444[ERROR]",
        server = "#FFD700[SERVER]", news = "#FFD700[NEWS]"
    }
    local p = prefix[msgType] or "#FFFFFF"
    outputChatBox(p .. " " .. msg, root, 255, 255, 255, true)
    for _, p in ipairs(getElementsByType("player")) do
        cefChat(p, p, msg, msgType)
    end
end

function sendToAdmins(msg)
    for _, player in ipairs(getElementsByType("player")) do
        local admin = getElementData(player, "char:admin_level") or 0
        if admin > 0 then
            outputChatBox("#FF44FF[ADMIN] " .. msg, player, 255, 255, 255, true)
        end
    end
end

function distance3D(x1, y1, z1, x2, y2, z2)
    return math.sqrt((x2 - x1)^2 + (y2 - y1)^2 + (z2 - z1)^2)
end

function round(num, decimals)
    if not decimals then decimals = 0 end
    local mult = 10^decimals
    return math.floor(num * mult + 0.5) / mult
end

function toNumberSafe(val)
    local num = tonumber(val)
    return num or 0
end

function serialize(t)
    if not t then return "{}" end
    local json = toJSON(t)
    return json or "{}"
end

function deserialize(str)
    if not str or str == "" then return {} end
    local ok, val = pcall(fromJSON, str)
    if ok and val then return val end
    return {}
end

function getPlayerById(id)
    for _, player in ipairs(getElementsByType("player")) do
        if getElementData(player, "char:id") == id then
            return player
        end
    end
    return nil
end
