local config = {
    server = {
        name = "Mochi Roleplay",
        version = "2.0.0",
        maxPlayers = 100,
        language = "en",
        debug = false
    },
    database = {
        type = "mysql",
        host = "127.0.0.1",
        port = 3306,
        user = "root",
        password = "",
        db = "mochimta",
        poolSize = 5,
        logQueries = false
    },
    economy = {
        currency = "$",
        startBalance = 500,
        maxCash = 1000000,
        maxBank = 100000000,
        interestRate = 0.003,
        taxRate = 0.05,
        paydayInterval = 300000,
        jobBaseSalary = 200
    },
    spawn = {
        x = 1543, y = -1675, z = 13.6,
        interior = 0, dimension = 0,
        skin = 0,
        locations = {
            { name = "Los Santos - City Hall", x = 1543, y = -1675, z = 13.6, interior = 0, dimension = 0 },
            { name = "Los Santos - Beach", x = 315, y = -1785, z = 4.8, interior = 0, dimension = 0 },
            { name = "Los Santos - Vinewood", x = 1278, y = -798, z = 84.9, interior = 0, dimension = 0 },
            { name = "San Fierro - Downtown", x = -1839, y = 601, z = 35.2, interior = 0, dimension = 0 },
            { name = "Las Venturas - Strip", x = 1691, y = 1443, z = 10.8, interior = 0, dimension = 0 }
        }
    },
    limits = {
        charactersPerAccount = 3,
        vehiclesPerCharacter = 5,
        propertiesPerCharacter = 3,
        inventorySlots = 40,
        inventoryWeight = 50,
        nameMinLength = 2,
        nameMaxLength = 32,
        usernameMinLength = 3,
        usernameMaxLength = 32,
        passwordMinLength = 4
    },
    voice = {
        enabled = true,
        range = 25,
        updateInterval = 500
    },
    jobs = {
        types = {
            { id = 0, name = "Unemployed", salary = 0 },
            { id = 1, name = "Taxi Driver", salary = 200 },
            { id = 2, name = "Mechanic", salary = 300 },
            { id = 3, name = "Trucker", salary = 400 },
            { id = 4, name = "Fisher", salary = 250 },
            { id = 5, name = "Lumberjack", salary = 250 },
            { id = 6, name = "Miner", salary = 300 },
            { id = 7, name = "Delivery", salary = 200 }
        }
    },
    auth = {
        allowRegister = true,
        whitelistOnly = false,
        sessionTimeout = 3600,
        maxLoginAttempts = 5,
        banOnMaxAttempts = false
    }
}

function getConfig(key)
    local keys = split(key, ".")
    local val = config
    for _, k in ipairs(keys) do
        val = val[k]
        if val == nil then return nil end
    end
    return val
end

function setConfig(key, value)
    local keys = split(key, ".")
    local parent = config
    for i = 1, #keys - 1 do
        if parent[keys[i]] == nil then
            parent[keys[i]] = {}
        end
        parent = parent[keys[i]]
    end
    parent[keys[#keys]] = value
end
