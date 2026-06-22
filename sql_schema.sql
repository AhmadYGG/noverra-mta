-- MySQL Schema for Mochi Roleplay
-- Database: mochimta

CREATE TABLE IF NOT EXISTS accounts (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS characters (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS inventories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    owner_type INT DEFAULT 0,
    owner_id INT NOT NULL,
    slots INT DEFAULT 40,
    max_weight DOUBLE DEFAULT 50.0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS inventory_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    inventory_id INT NOT NULL,
    item_type INT DEFAULT 0,
    item_name VARCHAR(255) NOT NULL,
    quantity INT DEFAULT 1,
    weight DOUBLE DEFAULT 0.1,
    slot INT DEFAULT 0,
    data TEXT DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS vehicles (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS properties (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS jobs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    type INT DEFAULT 0,
    description TEXT DEFAULT NULL,
    rank_count INT DEFAULT 1,
    salary INT DEFAULT 0,
    whitelist INT DEFAULT 0,
    created_at INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS admin_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    admin_id INT NOT NULL,
    action VARCHAR(50) NOT NULL,
    target_type VARCHAR(50) DEFAULT '',
    target_id INT DEFAULT 0,
    details TEXT DEFAULT NULL,
    timestamp INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS phone_contacts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    owner_id INT NOT NULL,
    contact_name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS phone_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sender_id INT NOT NULL,
    receiver_id INT NOT NULL,
    message TEXT NOT NULL,
    timestamp INT DEFAULT 0,
    `read` INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS economy_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    character_id INT NOT NULL,
    type VARCHAR(50) DEFAULT '',
    amount INT DEFAULT 0,
    balance_before INT DEFAULT 0,
    balance_after INT DEFAULT 0,
    description TEXT DEFAULT NULL,
    timestamp INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS auth_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT DEFAULT 0,
    username VARCHAR(255) DEFAULT '',
    action VARCHAR(50) DEFAULT '',
    ip VARCHAR(45) DEFAULT '',
    timestamp INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS job_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    character_id INT NOT NULL,
    job_id INT DEFAULT 0,
    action VARCHAR(50) DEFAULT '',
    reward INT DEFAULT 0,
    timestamp INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS gacha_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    character_id INT NOT NULL,
    item_name VARCHAR(255) DEFAULT '',
    result TEXT DEFAULT NULL,
    cost INT DEFAULT 0,
    timestamp INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS bans (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS server_stats (
    id INT AUTO_INCREMENT PRIMARY KEY,
    player_count INT NOT NULL DEFAULT 0,
    timestamp INT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS vehicles_core (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
