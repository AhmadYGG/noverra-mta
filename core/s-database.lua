db = {}
local connection = nil
local driver = "sqlite"

function db.init()
    local result, err = dbConnect("mysql", "host=127.0.0.1;dbname=mochimta", "root", "")
    if result then
        connection = result
        driver = "mysql"
        Logger.info("DB", "MySQL connected")
        db.migrate()
    else
        Logger.warn("DB", "MySQL connection failed: %s - falling back to SQLite", tostring(err))
        local result2, err2 = dbConnect("sqlite", "mochimta.db")
        if result2 then
            connection = result2
            driver = "sqlite"
            Logger.info("DB", "SQLite connected (fallback)")
            db.migrate()
        else
            Logger.fatal("DB", "All database connections failed")
        end
    end
end

function db.query(sql, ...)
    if not connection then
        Logger.error("DB", "No database connection for query: %s", sql)
        return nil
    end
    local handle, err = dbQuery(connection, sql, ...)
    if not handle then
        Logger.error("DB", "Query error [%s]: %s", sql, tostring(err))
        return nil
    end
    local rows, numRows = dbPoll(handle, -1)
    if getConfig("database").logQueries then
        Logger.debug("DB", "Query OK [%s] rows=%d", sql, numRows or 0)
    end
    return rows, numRows
end

function db.exec(sql, ...)
    if not connection then
        Logger.error("DB", "No database connection for exec: %s", sql)
        return false
    end
    local handle, err = dbQuery(connection, sql, ...)
    if not handle then
        Logger.error("DB", "Exec error [%s]: %s", sql, tostring(err))
        return false, err
    end
    dbPoll(handle, -1)
    Logger.debug("DB", "Exec OK [%s]", sql)
    return true
end

function db.insert(tbl, data)
    local cols, vals, params = {}, {}, {}
    local i = 1
    for col, val in pairs(data) do
        cols[i] = col
        params[i] = val
        i = i + 1
    end
    local sql = string.format("INSERT INTO %s (%s) VALUES (%s)",
        tbl,
        table.concat(cols, ", "),
        string.rep("?, ", #params - 1) .. "?"
    )
    local ok = db.exec(sql, unpack(params))
    if ok then
        local idSql = driver == "mysql" and "SELECT LAST_INSERT_ID() as id" or "SELECT last_insert_rowid() as id"
        local rows = db.query(idSql)
        if rows and rows[1] then
            return rows[1].id
        end
    end
    return nil
end

function db.update(tbl, data, where, wheres)
    local sets, params = {}, {}
    for col, val in pairs(data) do
        sets[#sets + 1] = col .. " = ?"
        params[#params + 1] = val
    end
    if where then
        for i, w in ipairs(where) do
            sets[#sets + 1] = w
        end
    end
    if wheres then
        for _, v in ipairs(wheres) do
            params[#params + 1] = v
        end
    end
    local sql = string.format("UPDATE %s SET %s", tbl, table.concat(sets, ", "))
    if where then
        sql = sql .. " WHERE " .. table.concat(where, " AND ")
    end
    return db.exec(sql, unpack(params))
end

function db.delete(tbl, where, ...)
    local sql = "DELETE FROM " .. tbl
    if where then
        sql = sql .. " WHERE " .. where
    end
    return db.exec(sql, ...)
end

function db.scalar(sql, ...)
    local rows = db.query(sql, ...)
    if rows and rows[1] then
        local row = rows[1]
        for _, v in pairs(row) do
            return v
        end
    end
    return nil
end

function db.row(sql, ...)
    local rows = db.query(sql, ...)
    if rows then return rows[1] end
    return nil
end

function db.exists(tbl, where, ...)
    local sql = string.format("SELECT 1 FROM %s WHERE %s LIMIT 1", tbl, where)
    local rows = db.query(sql, ...)
    return rows and rows[1] ~= nil
end

function db.migrate()
    local function sqliteCols(cols)
        cols = cols:gsub("INT AUTO_INCREMENT PRIMARY KEY", "INTEGER PRIMARY KEY AUTOINCREMENT")
        cols = cols:gsub("INT%(.-%)", "INTEGER")
        cols = cols:gsub("VARCHAR%((%d+)%)", "TEXT")
        cols = cols:gsub("DOUBLE", "REAL")
        cols = cols:gsub("`read`", "read")
        cols = cols:gsub("TEXT DEFAULT NULL", "TEXT DEFAULT ''")
        cols = cols:gsub("ENGINE=InnoDB DEFAULT CHARSET=utf8mb4", "")
        return cols
    end
    local function t(name, cols)
        if driver == "mysql" then
            return "CREATE TABLE IF NOT EXISTS " .. name .. " (" .. cols .. ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
        else
            return "CREATE TABLE IF NOT EXISTS " .. name .. " (" .. sqliteCols(cols) .. ")"
        end
    end
    local tables = {
        accounts = t("accounts", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            username VARCHAR(255) NOT NULL UNIQUE,
            password VARCHAR(255) NOT NULL,
            email VARCHAR(255) DEFAULT '',
            token VARCHAR(255) DEFAULT '',
            last_ip VARCHAR(45) DEFAULT '',
            last_login INT DEFAULT 0,
            created_at INT DEFAULT 0,
            banned INT DEFAULT 0,
            ban_reason TEXT DEFAULT NULL,
            whitelisted INT DEFAULT 1
        ]] ),
        characters = t("characters", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            account_id INT NOT NULL,
            first_name VARCHAR(255) NOT NULL,
            last_name VARCHAR(255) NOT NULL,
            dob VARCHAR(20) DEFAULT '',
            gender INT DEFAULT 0,
            skin INT DEFAULT 0,
            cash INT DEFAULT 500,
            bank INT DEFAULT 0,
            x DOUBLE DEFAULT 0,
            y DOUBLE DEFAULT 0,
            z DOUBLE DEFAULT 3,
            interior INT DEFAULT 0,
            dimension INT DEFAULT 0,
            health DOUBLE DEFAULT 100,
            armor DOUBLE DEFAULT 0,
            admin_level INT DEFAULT 0,
            job INT DEFAULT 0,
            job_rank INT DEFAULT 0,
            phone_number VARCHAR(20) DEFAULT '',
            payday INT DEFAULT 0,
            created_at INT DEFAULT 0,
            last_seen INT DEFAULT 0,
            deleted INT DEFAULT 0
        ]] ),
        inventories = t("inventories", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            owner_type INT DEFAULT 0,
            owner_id INT NOT NULL,
            slots INT DEFAULT 40,
            max_weight DOUBLE DEFAULT 50.0
        ]] ),
        inventory_items = t("inventory_items", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            inventory_id INT NOT NULL,
            item_type INT DEFAULT 0,
            item_name VARCHAR(255) NOT NULL,
            quantity INT DEFAULT 1,
            weight DOUBLE DEFAULT 0.1,
            slot INT DEFAULT 0,
            data TEXT DEFAULT NULL
        ]] ),
        vehicles = t("vehicles", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            owner_id INT NOT NULL,
            model INT NOT NULL,
            plate VARCHAR(20) NOT NULL UNIQUE,
            color1 INT DEFAULT 0,
            color2 INT DEFAULT 0,
            color3 INT DEFAULT 0,
            color4 INT DEFAULT 0,
            x DOUBLE DEFAULT 0,
            y DOUBLE DEFAULT 0,
            z DOUBLE DEFAULT 3,
            rot DOUBLE DEFAULT 0,
            interior INT DEFAULT 0,
            dimension INT DEFAULT 0,
            health DOUBLE DEFAULT 1000,
            fuel DOUBLE DEFAULT 100,
            mileage DOUBLE DEFAULT 0,
            locked INT DEFAULT 1,
            state INT DEFAULT 1,
            mods TEXT DEFAULT NULL,
            created_at INT DEFAULT 0
        ]] ),
        properties = t("properties", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            owner_id INT DEFAULT 0,
            type INT DEFAULT 1,
            name VARCHAR(255) DEFAULT '',
            entrance_x DOUBLE DEFAULT 0,
            entrance_y DOUBLE DEFAULT 0,
            entrance_z DOUBLE DEFAULT 0,
            entrance_int INT DEFAULT 0,
            exit_x DOUBLE DEFAULT 0,
            exit_y DOUBLE DEFAULT 0,
            exit_z DOUBLE DEFAULT 0,
            exit_int INT DEFAULT 0,
            price INT DEFAULT 0,
            rent INT DEFAULT 0,
            locked INT DEFAULT 1,
            furniture_data TEXT DEFAULT NULL,
            created_at INT DEFAULT 0
        ]] ),
        jobs = t("jobs", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(255) NOT NULL,
            type INT DEFAULT 0,
            description TEXT DEFAULT NULL,
            rank_count INT DEFAULT 1,
            salary INT DEFAULT 0,
            whitelist INT DEFAULT 0,
            created_at INT DEFAULT 0
        ]] ),
        admin_logs = t("admin_logs", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            admin_id INT NOT NULL,
            action VARCHAR(50) NOT NULL,
            target_type VARCHAR(50) DEFAULT '',
            target_id INT DEFAULT 0,
            details TEXT DEFAULT NULL,
            timestamp INT DEFAULT 0
        ]] ),
        phone_contacts = t("phone_contacts", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            owner_id INT NOT NULL,
            contact_name VARCHAR(255) NOT NULL,
            phone_number VARCHAR(20) NOT NULL
        ]] ),
        phone_messages = t("phone_messages", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            sender_id INT NOT NULL,
            receiver_id INT NOT NULL,
            message TEXT NOT NULL,
            timestamp INT DEFAULT 0,
            `read` INT DEFAULT 0
        ]] ),
        economy_logs = t("economy_logs", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            character_id INT NOT NULL,
            type VARCHAR(50) DEFAULT '',
            amount INT DEFAULT 0,
            balance_before INT DEFAULT 0,
            balance_after INT DEFAULT 0,
            description TEXT DEFAULT NULL,
            timestamp INT DEFAULT 0
        ]] ),
        auth_logs = t("auth_logs", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            account_id INT DEFAULT 0,
            username VARCHAR(255) DEFAULT '',
            action VARCHAR(50) DEFAULT '',
            ip VARCHAR(45) DEFAULT '',
            timestamp INT DEFAULT 0
        ]] ),
        job_logs = t("job_logs", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            character_id INT NOT NULL,
            job_id INT DEFAULT 0,
            action VARCHAR(50) DEFAULT '',
            reward INT DEFAULT 0,
            timestamp INT DEFAULT 0
        ]] ),
        gacha_logs = t("gacha_logs", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            character_id INT NOT NULL,
            item_name VARCHAR(255) DEFAULT '',
            result TEXT DEFAULT NULL,
            cost INT DEFAULT 0,
            timestamp INT DEFAULT 0
        ]] ),
        bans = t("bans", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            account_id INT DEFAULT NULL,
            character_id INT DEFAULT NULL,
            ip VARCHAR(45) DEFAULT '',
            serial VARCHAR(255) DEFAULT '',
            admin_id INT DEFAULT 0,
            admin_name VARCHAR(255) DEFAULT '',
            reason TEXT DEFAULT NULL,
            ban_date INT DEFAULT 0,
            expires_at INT DEFAULT 0,
            active INT DEFAULT 1,
            unbanned_by INT DEFAULT NULL,
            unbanned_at INT DEFAULT NULL,
            unbanned_reason TEXT DEFAULT NULL
        ]] ),
        server_stats = t("server_stats", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            player_count INT NOT NULL DEFAULT 0,
            timestamp INT NOT NULL DEFAULT 0
        ]] ),
        vehicles_core = t("vehicles_core", [[
            id INT AUTO_INCREMENT PRIMARY KEY,
            owner_id INT NOT NULL,
            model INT NOT NULL,
            plate VARCHAR(20) NOT NULL,
            color1 INT DEFAULT 0,
            color2 INT DEFAULT 0,
            x DOUBLE DEFAULT 0,
            y DOUBLE DEFAULT 0,
            z DOUBLE DEFAULT 3,
            rot DOUBLE DEFAULT 0,
            created_at INT DEFAULT 0
        ]] )
    }
    for name, sql in pairs(tables) do
        if db.exec(sql) then
            Logger.info("MIGRATE", "Table '%s' ready", name)
        end
    end
end

function db.close()
    if connection then
        dbDisconnect(connection)
        connection = nil
        Logger.info("DB", "Connection closed")
    end
end

DB = db
