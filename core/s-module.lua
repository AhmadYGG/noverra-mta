ModuleManager = {}
local loadedModules = {}

function ModuleManager.register(name, def)
    if loadedModules[name] then
        Logger.warn("MODULE", "Module '%s' already registered, skipping", name)
        return false
    end
    loadedModules[name] = {
        name = name,
        def = def,
        state = "registered",
        dependencies = def.dependencies or {}
    }
    Logger.info("MODULE", "Registered module: %s", name)
    return true
end

function ModuleManager.load(name)
    local mod = loadedModules[name]
    if not mod then
        Logger.error("MODULE", "Module '%s' not found", name)
        return false
    end
    for _, dep in ipairs(mod.dependencies) do
        if loadedModules[dep] and loadedModules[dep].state ~= "loaded" then
            ModuleManager.load(dep)
        end
    end
    if mod.def.onLoad then
        local ok, err = pcall(mod.def.onLoad)
        if not ok then
            Logger.error("MODULE", "Failed to load module '%s': %s", name, tostring(err))
            mod.state = "error"
            return false
        end
    end
    mod.state = "loaded"
    Logger.info("MODULE", "Loaded module: %s", name)
    return true
end

function ModuleManager.start(name)
    local mod = loadedModules[name]
    if not mod or mod.state ~= "loaded" then
        Logger.error("MODULE", "Module '%s' not loaded, cannot start", name)
        return false
    end
    for _, dep in ipairs(mod.dependencies) do
        if loadedModules[dep] and loadedModules[dep].state == "loaded" then
            ModuleManager.start(dep)
        end
    end
    if mod.def.onStart then
        local ok, err = pcall(mod.def.onStart)
        if not ok then
            Logger.error("MODULE", "Failed to start module '%s': %s", name, tostring(err))
            mod.state = "error"
            return false
        end
    end
    mod.state = "running"
    Logger.info("MODULE", "Started module: %s", name)
    return true
end

function ModuleManager.stop(name)
    local mod = loadedModules[name]
    if not mod or mod.state ~= "running" then return end
    if mod.def.onStop then
        local ok, err = pcall(mod.def.onStop)
        if not ok then
            Logger.error("MODULE", "Failed to stop module '%s': %s", name, tostring(err))
        end
    end
    mod.state = "stopped"
    Logger.info("MODULE", "Stopped module: %s", name)
end

function ModuleManager.reload(name)
    ModuleManager.stop(name)
    ModuleManager.load(name)
    ModuleManager.start(name)
end

function ModuleManager.getState(name)
    local mod = loadedModules[name]
    return mod and mod.state or "not_found"
end

function ModuleManager.getAll()
    return loadedModules
end

function ModuleManager.init()
    Logger.info("MODULE", "Module Manager initialized")
    addEventHandler("onResourceStop", resourceRoot, function()
        for name, _ in pairs(loadedModules) do
            ModuleManager.stop(name)
        end
    end)
end
