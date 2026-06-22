local ClientEvents = {}

addEvent("mochi:logout", true)
addEventHandler("mochi:logout", root, function()
    setElementData(localPlayer, "logged_in", false)
    setElementData(localPlayer, "char:selected", false)
    local data = getElementData(localPlayer)
    if data then
        for k, _ in pairs(data) do
            if string.find(k, "char:") or string.find(k, "account:") then
                setElementData(localPlayer, k, nil)
            end
        end
    end
    triggerServerEvent("mochi:clientReady", localPlayer)
end)

addEventHandler("onClientPlayerQuit", root, function()
    if getElementData(localPlayer, "char:id") then
        triggerServerEvent("mochi:save-data", localPlayer)
    end
end)
