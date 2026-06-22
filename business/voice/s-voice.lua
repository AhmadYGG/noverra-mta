Voice = {}

local cfg = getConfig("voice")
local RANGE = cfg and cfg.range or 25
local UPDATE_INTERVAL = cfg and cfg.updateInterval or 500

local voiceTimer = nil

local function attenuation(dist)
    if dist <= 0 then return 1 end
    if dist >= RANGE then return 0 end
    local linear = 1 - (dist / RANGE) ^ 2
    local expFalloff = math.exp(-0.05 * dist)
    return math.max(0, linear * expFalloff)
end

local function getHearablePlayers(source)
    local sx, sy, sz = getElementPosition(source)
    local sDim = getElementDimension(source)
    local out = {}
    for _, p in ipairs(getElementsByType("player")) do
        if p ~= source and isVoicePlayerActive(p) then
            local pDim = getElementDimension(p)
            if sDim == pDim then
                local px, py, pz = getElementPosition(p)
                local d = getDistanceBetweenPoints3D(sx, sy, sz, px, py, pz)
                local att = attenuation(d)
                if att > 0.02 then
                    table.insert(out, p)
                end
            end
        end
    end
    return out
end

local function isVoicePlayerActive(player)
    return getElementData(player, "char:id") ~= nil
end

function Voice.updateBroadcast()
    if not isVoiceEnabled() then return end
    for _, p in ipairs(getElementsByType("player")) do
        if isVoicePlayerActive(p) then
            local targets = getHearablePlayers(p)
            if #targets > 0 then
                setPlayerVoiceBroadcastTo(p, targets[1], unpack(targets, 2, #targets))
            else
                setPlayerVoiceBroadcastTo(p)
            end
        end
    end
end

function Voice.start()
    if not isVoiceEnabled() then
        Logger.warn("VOICE", "Voice is not enabled on this server. Add <voice>true</voice> to meta.xml")
        return false
    end
    Voice.stop()
    voiceTimer = setTimer(Voice.updateBroadcast, UPDATE_INTERVAL, 0)
    Logger.info("VOICE", "3D proximity voice started (range=%dm, interval=%dms)", RANGE, UPDATE_INTERVAL)
    return true
end

function Voice.stop()
    if voiceTimer then killTimer(voiceTimer); voiceTimer = nil end
end

function Voice.getRange()
    return RANGE
end

function Voice.getAttenuation(dist)
    return attenuation(dist)
end

function Voice.debug(source)
    local sx, sy, sz = getElementPosition(source)
    local out = {}
    for _, p in ipairs(getElementsByType("player")) do
        if p ~= source then
            local px, py, pz = getElementPosition(p)
            local d = getDistanceBetweenPoints3D(sx, sy, sz, px, py, pz)
            local att = attenuation(d)
            table.insert(out, string.format("%s \xE2\x86\x92 %.1fm (att=%.3f)", getPlayerName(p), d, att))
        end
    end
    table.sort(out)
    for _, line in ipairs(out) do
        sendMessage(source, "info", line)
    end
end