Status = { timers = {} }

function Status.initPlayer(player)
    local h = getElementData(player, "char:hunger") or 100
    local t = getElementData(player, "char:thirst") or 100
    setElementData(player, "char:hunger", h)
    setElementData(player, "char:thirst", t)
end

function Status.getHunger(player)
    return getElementData(player, "char:hunger") or 100
end

function Status.getThirst(player)
    return getElementData(player, "char:thirst") or 100
end

function Status.setHunger(player, val)
    val = math.max(0, math.min(100, val))
    setElementData(player, "char:hunger", val)
    return val
end

function Status.setThirst(player, val)
    val = math.max(0, math.min(100, val))
    setElementData(player, "char:thirst", val)
    return val
end

function Status.addHunger(player, amt)
    return Status.setHunger(player, Status.getHunger(player) + amt)
end

function Status.addThirst(player, amt)
    return Status.setThirst(player, Status.getThirst(player) + amt)
end

function Status.processDecay()
    for _, p in ipairs(getElementsByType("player")) do
        local charId = getElementData(p, "char:id")
        if charId then
            local h = Status.getHunger(p) - 0.05
            local t = Status.getThirst(p) - 0.08
            Status.setHunger(p, h)
            Status.setThirst(p, t)
            if h <= 20 or t <= 20 then
                triggerClientEvent(p, "core:hud-notification", p, "WARNING: " .. (h <= 20 and "Hungry" or "") .. (h <= 20 and t <= 20 and " & " or "") .. (t <= 20 and "Thirsty" or "") .. "!", "error")
            end
            if h <= 0 or t <= 0 then
                local hp = getElementHealth(p)
                setElementHealth(p, math.max(0, hp - 0.5))
            end
        end
    end
end

function Status.startDecay(interval)
    interval = interval or 3000
    Status.stopDecay()
    Status.timers.decay = setTimer(Status.processDecay, interval, 0)
    Logger.info("STATUS", "Decay timer started (%d ms)", interval)
end

function Status.stopDecay()
    if Status.timers.decay then
        killTimer(Status.timers.decay)
        Status.timers.decay = nil
    end
end

EventBus.on(EventBus.EVENTS.CHAR_SPAWN, function(player)
    Status.initPlayer(player)
end)