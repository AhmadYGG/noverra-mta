--- ============================================================
--- c-Voice: 3D voice chat client handlers
--- Configures spatial audio properties per voice source
--- ============================================================

local VOICE_MIN_DIST = 2.0
local VOICE_MAX_DIST = 30.0

--- Attempt to configure 3D audio on the voice sound element.
--- In MTA, the voice sound is created internally; we try to
--- access it via undocumented internal helpers for optimal
--- spatial audio.
local function configureVoiceSound(player)
    local success = pcall(function()
        -- MTA >= 1.6.0 exposes sound via getPlayerVoiceSound
        -- Not all builds expose this, so we pcall
        local sound = getPlayerVoiceSound and getPlayerVoiceSound(player)
        if sound and isElement(sound) then
            setSoundMinDistance(sound, VOICE_MIN_DIST)
            setSoundMaxDistance(sound, VOICE_MAX_DIST)
        end
    end)
    if not success then
        -- Fallback: MTA engine auto-positions voice in 3D based on
        -- player position + setPlayerVoiceBroadcastTo routing.
        -- No additional client config needed.
    end
end

addEventHandler("onClientPlayerVoiceStart", root, function(player)
    configureVoiceSound(player)
end)

-- Expose config for in-game adjustment
addEvent("core:voice-set-params", true)
addEventHandler("core:voice-set-params", root, function(minDist, maxDist)
    if type(minDist) == "number" and minDist > 0 then VOICE_MIN_DIST = minDist end
    if type(maxDist) == "number" and maxDist > 0 then VOICE_MAX_DIST = maxDist end
end)
