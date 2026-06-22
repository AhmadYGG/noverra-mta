local hiddenComponents = false

local defaultComponents = {
    "ammo", "weapon", "health", "breath", "armor",
    "wanted", "clock", "vehicle_name", "area_name",
    "radio", "crosshair"
}

local function setDefaultHud(state)
    for _, comp in ipairs(defaultComponents) do
        showPlayerHudComponent(comp, state)
    end
end

local function setRadar(state)
    showPlayerHudComponent("radar", state)
end

local function toggleControls(state)
    toggleControl("chatbox", state)
    toggleControl("console", state)
    toggleControl("map", state)
    toggleControl("next_weapon", not state)
    toggleControl("previous_weapon", not state)
    toggleControl("radio_next", not state)
    toggleControl("radio_previous", not state)
    toggleControl("radio_next_track", not state)
    toggleControl("radio_previous_track", not state)
    toggleControl("vehicle_fire", not state)
    toggleControl("vehicle_secondary_fire", not state)
    toggleControl("vehicle_horn", not state)
end

local function onVehicleEnter(vehicle, seat, jacked)
    setRadar(true)
end

local function onVehicleExit(vehicle, seat, jacker)
    setRadar(false)
end

local function init()
    toggleControls(false)
    setDefaultHud(false)
    setRadar(false)
    setPlayerMoney(0, false)
    setCameraClip(true, true)

    bindKey("F4", "down", function() end)
    bindKey("F11", "down", function() end)
    bindKey("F12", "down", function() end)
    bindKey("m", "down", function() end)

    addEventHandler("onClientPlayerVehicleEnter", root, onVehicleEnter)
    addEventHandler("onClientPlayerVehicleExit", root, onVehicleExit)

    if getPedOccupiedVehicle(localPlayer) then
        setRadar(true)
    end
end

addEventHandler("onClientResourceStart", resourceRoot, init)
