-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jun 22, 2026 at 01:22 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `mochimta`
--

-- --------------------------------------------------------

--
-- Table structure for table `accounts`
--

CREATE TABLE `accounts` (
  `id` int(11) NOT NULL,
  `username` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `email` varchar(255) DEFAULT '',
  `token` varchar(255) DEFAULT '',
  `last_ip` varchar(45) DEFAULT '',
  `last_login` int(11) DEFAULT 0,
  `created_at` int(11) DEFAULT 0,
  `banned` int(11) DEFAULT 0,
  `ban_reason` text DEFAULT NULL,
  `whitelisted` int(11) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `accounts`
--

INSERT INTO `accounts` (`id`, `username`, `password`, `email`, `token`, `last_ip`, `last_login`, `created_at`, `banned`, `ban_reason`, `whitelisted`) VALUES
(1, 'pokari', 'E978482B2A8F71983D1DBECFCC8DDE95', 'pokari@mochi.gg', '', '127.0.0.1', 1782060195, 1782034568, 0, '', 1);

-- --------------------------------------------------------

--
-- Table structure for table `admin_logs`
--

CREATE TABLE `admin_logs` (
  `id` int(11) NOT NULL,
  `admin_id` int(11) NOT NULL,
  `action` varchar(50) NOT NULL,
  `target_type` varchar(50) DEFAULT '',
  `target_id` int(11) DEFAULT 0,
  `details` text DEFAULT NULL,
  `timestamp` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin_logs`
--

INSERT INTO `admin_logs` (`id`, `admin_id`, `action`, `target_type`, `target_id`, `details`, `timestamp`) VALUES
(1, 1, 'skin', 'player', 1, 'Set skin 291 for pokari', 1782043148),
(2, 1, 'skin', 'player', 1, 'Set skin 29 for pokari', 1782043166),
(3, 1, 'veh', 'player', 1, 'Spawned Elegy (562)', 1782043198),
(4, 1, 'dvall', 'server', 0, 'Deleted 0 spawned vehicles', 1782043595),
(5, 1, 'veh', 'player', 1, 'Spawned Sultan (560)', 1782043612),
(6, 1, 'dv', 'vehicle', 0, 'Deleted spawned vehicle model 560', 1782043632),
(7, 1, 'skin', 'player', 1, 'Set skin 291 for pokari', 1782043749),
(8, 1, 'veh', 'player', 1, 'Spawned Mesa (500)', 1782043766),
(9, 1, 'dv', 'vehicle', 0, 'Deleted spawned vehicle model 500', 1782043774),
(10, 1, 'announce', 'server', 0, 'test', 1782044788),
(11, 1, 'announce', 'server', 0, 'hallo', 1782044938),
(12, 1, 'announce', 'server', 0, 'test', 1782045407),
(13, 1, 'veh', 'player', 1, 'Spawned Elegy (562)', 1782045881),
(14, 1, 'dvall', 'server', 0, 'Deleted 1 spawned vehicles', 1782045929),
(15, 1, 'veh', 'player', 1, 'Spawned Elegy (562)', 1782046094),
(16, 1, 'dvall', 'server', 0, 'Deleted 1 spawned vehicles', 1782046128),
(17, 1, 'veh', 'player', 1, 'Spawned Elegy (562)', 1782046785),
(18, 1, 'veh', 'player', 1, 'Spawned Elegy (562)', 1782047339),
(19, 1, 'dv', 'vehicle', 0, 'Deleted spawned vehicle model 562', 1782047356),
(20, 1, 'veh', 'player', 1, 'Spawned Elegy (562)', 1782049194),
(21, 1, 'veh', 'player', 1, 'Spawned Mesa (500)', 1782049930),
(22, 1, 'veh', 'player', 1, 'Spawned Sultan (560)', 1782052397),
(23, 1, 'veh', 'player', 1, 'Spawned Mesa (500)', 1782054066);

-- --------------------------------------------------------

--
-- Table structure for table `auth_logs`
--

CREATE TABLE `auth_logs` (
  `id` int(11) NOT NULL,
  `account_id` int(11) DEFAULT 0,
  `username` varchar(255) DEFAULT '',
  `action` varchar(50) DEFAULT '',
  `ip` varchar(45) DEFAULT '',
  `timestamp` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bans`
--

CREATE TABLE `bans` (
  `id` int(11) NOT NULL,
  `account_id` int(11) DEFAULT NULL,
  `character_id` int(11) DEFAULT NULL,
  `ip` varchar(45) DEFAULT '',
  `serial` varchar(255) DEFAULT '',
  `admin_id` int(11) DEFAULT 0,
  `admin_name` varchar(255) DEFAULT '',
  `reason` text DEFAULT NULL,
  `ban_date` int(11) DEFAULT 0,
  `expires_at` int(11) DEFAULT 0,
  `active` int(11) DEFAULT 1,
  `unbanned_by` int(11) DEFAULT NULL,
  `unbanned_at` int(11) DEFAULT NULL,
  `unbanned_reason` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `character`
--

CREATE TABLE `character` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `char_name` varchar(64) NOT NULL,
  `cash` bigint(20) DEFAULT 500,
  `bank` bigint(20) DEFAULT 0,
  `job` int(11) DEFAULT 0,
  `health` float DEFAULT 100,
  `armor` float DEFAULT 0,
  `hunger` float DEFAULT 100,
  `thirst` float DEFAULT 100,
  `last_x` float DEFAULT 0,
  `last_y` float DEFAULT 0,
  `last_z` float DEFAULT 3,
  `created_at` int(11) DEFAULT 0,
  `last_seen` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `characters`
--

CREATE TABLE `characters` (
  `id` int(11) NOT NULL,
  `account_id` int(11) NOT NULL,
  `first_name` varchar(255) NOT NULL,
  `last_name` varchar(255) NOT NULL,
  `dob` varchar(20) DEFAULT '',
  `gender` int(11) DEFAULT 0,
  `skin` int(11) DEFAULT 0,
  `cash` int(11) DEFAULT 500,
  `bank` int(11) DEFAULT 0,
  `x` double DEFAULT 0,
  `y` double DEFAULT 0,
  `z` double DEFAULT 3,
  `interior` int(11) DEFAULT 0,
  `dimension` int(11) DEFAULT 0,
  `health` double DEFAULT 100,
  `armor` double DEFAULT 0,
  `admin_level` int(11) DEFAULT 0,
  `job` int(11) DEFAULT 0,
  `job_rank` int(11) DEFAULT 0,
  `phone_number` varchar(20) DEFAULT '',
  `payday` int(11) DEFAULT 0,
  `created_at` int(11) DEFAULT 0,
  `last_seen` int(11) DEFAULT 0,
  `deleted` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `characters`
--

INSERT INTO `characters` (`id`, `account_id`, `first_name`, `last_name`, `dob`, `gender`, `skin`, `cash`, `bank`, `x`, `y`, `z`, `interior`, `dimension`, `health`, `armor`, `admin_level`, `job`, `job_rank`, `phone_number`, `payday`, `created_at`, `last_seen`, `deleted`) VALUES
(1, 1, 'Pablo', 'De Ville', '03/03/2003', 0, 291, 500, 0, 0, 0, 3, 0, 0, 100, 0, 8, 0, 0, '555-1011', 0, 1782035801, 1782035801, 0);

-- --------------------------------------------------------

--
-- Table structure for table `character_item`
--

CREATE TABLE `character_item` (
  `id` int(11) NOT NULL,
  `char_id` int(11) NOT NULL,
  `item_name` varchar(64) NOT NULL,
  `quantity` int(11) DEFAULT 1,
  `slot_index` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `economy_logs`
--

CREATE TABLE `economy_logs` (
  `id` int(11) NOT NULL,
  `character_id` int(11) NOT NULL,
  `type` varchar(50) DEFAULT '',
  `amount` int(11) DEFAULT 0,
  `balance_before` int(11) DEFAULT 0,
  `balance_after` int(11) DEFAULT 0,
  `description` text DEFAULT NULL,
  `timestamp` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `gacha_logs`
--

CREATE TABLE `gacha_logs` (
  `id` int(11) NOT NULL,
  `character_id` int(11) NOT NULL,
  `item_name` varchar(255) DEFAULT '',
  `result` text DEFAULT NULL,
  `cost` int(11) DEFAULT 0,
  `timestamp` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `inventories`
--

CREATE TABLE `inventories` (
  `id` int(11) NOT NULL,
  `owner_type` int(11) DEFAULT 0,
  `owner_id` int(11) NOT NULL,
  `slots` int(11) DEFAULT 40,
  `max_weight` double DEFAULT 50
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `inventories`
--

INSERT INTO `inventories` (`id`, `owner_type`, `owner_id`, `slots`, `max_weight`) VALUES
(1, 0, 1, 40, 50);

-- --------------------------------------------------------

--
-- Table structure for table `inventory_items`
--

CREATE TABLE `inventory_items` (
  `id` int(11) NOT NULL,
  `inventory_id` int(11) NOT NULL,
  `item_type` int(11) DEFAULT 0,
  `item_name` varchar(255) NOT NULL,
  `quantity` int(11) DEFAULT 1,
  `weight` double DEFAULT 0.1,
  `slot` int(11) DEFAULT 0,
  `data` text DEFAULT '{}'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `type` int(11) DEFAULT 0,
  `description` text DEFAULT NULL,
  `rank_count` int(11) DEFAULT 1,
  `salary` int(11) DEFAULT 0,
  `whitelist` int(11) DEFAULT 0,
  `created_at` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_logs`
--

CREATE TABLE `job_logs` (
  `id` int(11) NOT NULL,
  `character_id` int(11) NOT NULL,
  `job_id` int(11) DEFAULT 0,
  `action` varchar(50) DEFAULT '',
  `reward` int(11) DEFAULT 0,
  `timestamp` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `phone_contacts`
--

CREATE TABLE `phone_contacts` (
  `id` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `contact_name` varchar(255) NOT NULL,
  `phone_number` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `phone_messages`
--

CREATE TABLE `phone_messages` (
  `id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `receiver_id` int(11) NOT NULL,
  `message` text NOT NULL,
  `timestamp` int(11) DEFAULT 0,
  `read` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `properties`
--

CREATE TABLE `properties` (
  `id` int(11) NOT NULL,
  `owner_id` int(11) DEFAULT 0,
  `type` int(11) DEFAULT 1,
  `name` varchar(255) DEFAULT '',
  `entrance_x` double DEFAULT 0,
  `entrance_y` double DEFAULT 0,
  `entrance_z` double DEFAULT 0,
  `entrance_int` int(11) DEFAULT 0,
  `exit_x` double DEFAULT 0,
  `exit_y` double DEFAULT 0,
  `exit_z` double DEFAULT 0,
  `exit_int` int(11) DEFAULT 0,
  `price` int(11) DEFAULT 0,
  `rent` int(11) DEFAULT 0,
  `locked` int(11) DEFAULT 1,
  `furniture_data` text DEFAULT '{}',
  `created_at` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `server_bans`
--

CREATE TABLE `server_bans` (
  `id` int(11) NOT NULL,
  `serial_pc` varchar(64) NOT NULL DEFAULT '',
  `player_name` varchar(64) NOT NULL DEFAULT '',
  `reason` text NOT NULL,
  `banned_by` varchar(64) NOT NULL DEFAULT 'System',
  `ban_date` int(11) NOT NULL DEFAULT 0,
  `unban_date` int(11) DEFAULT 0,
  `active` tinyint(4) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `server_stats`
--

CREATE TABLE `server_stats` (
  `id` int(11) NOT NULL,
  `player_count` int(11) NOT NULL DEFAULT 0,
  `timestamp` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `server_stats`
--

INSERT INTO `server_stats` (`id`, `player_count`, `timestamp`) VALUES
(1, 0, 1782052751),
(2, 0, 1782056438);

-- --------------------------------------------------------

--
-- Table structure for table `user`
--

CREATE TABLE `user` (
  `id` int(11) NOT NULL,
  `ucp_name` varchar(32) NOT NULL,
  `password` varchar(64) NOT NULL,
  `serial_pc` varchar(64) NOT NULL DEFAULT '',
  `ip_address` varchar(45) NOT NULL DEFAULT '',
  `admin_level` int(11) NOT NULL DEFAULT 0,
  `created_at` int(11) DEFAULT 0,
  `last_login` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `vehicles`
--

CREATE TABLE `vehicles` (
  `id` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `model` int(11) NOT NULL,
  `plate` varchar(20) NOT NULL,
  `color1` int(11) DEFAULT 0,
  `color2` int(11) DEFAULT 0,
  `color3` int(11) DEFAULT 0,
  `color4` int(11) DEFAULT 0,
  `x` double DEFAULT 0,
  `y` double DEFAULT 0,
  `z` double DEFAULT 3,
  `rot` double DEFAULT 0,
  `interior` int(11) DEFAULT 0,
  `dimension` int(11) DEFAULT 0,
  `health` double DEFAULT 1000,
  `fuel` double DEFAULT 100,
  `mileage` double DEFAULT 0,
  `locked` int(11) DEFAULT 1,
  `state` int(11) DEFAULT 1,
  `mods` text DEFAULT '{}',
  `created_at` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `vehicles_core`
--

CREATE TABLE `vehicles_core` (
  `id` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `model` int(11) NOT NULL,
  `plate` varchar(20) NOT NULL,
  `color1` int(11) DEFAULT 0,
  `color2` int(11) DEFAULT 0,
  `x` double DEFAULT 0,
  `y` double DEFAULT 0,
  `z` double DEFAULT 3,
  `rot` double DEFAULT 0,
  `created_at` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `accounts`
--
ALTER TABLE `accounts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indexes for table `admin_logs`
--
ALTER TABLE `admin_logs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `auth_logs`
--
ALTER TABLE `auth_logs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `bans`
--
ALTER TABLE `bans`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `character`
--
ALTER TABLE `character`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`);

--
-- Indexes for table `characters`
--
ALTER TABLE `characters`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `character_item`
--
ALTER TABLE `character_item`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_char` (`char_id`),
  ADD KEY `idx_slot` (`char_id`,`slot_index`);

--
-- Indexes for table `economy_logs`
--
ALTER TABLE `economy_logs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `gacha_logs`
--
ALTER TABLE `gacha_logs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `inventories`
--
ALTER TABLE `inventories`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `inventory_items`
--
ALTER TABLE `inventory_items`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `job_logs`
--
ALTER TABLE `job_logs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `phone_contacts`
--
ALTER TABLE `phone_contacts`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `phone_messages`
--
ALTER TABLE `phone_messages`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `properties`
--
ALTER TABLE `properties`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `server_bans`
--
ALTER TABLE `server_bans`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_serial_ban` (`serial_pc`),
  ADD KEY `idx_active` (`active`);

--
-- Indexes for table `server_stats`
--
ALTER TABLE `server_stats`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `user`
--
ALTER TABLE `user`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ucp_name` (`ucp_name`),
  ADD KEY `idx_serial` (`serial_pc`),
  ADD KEY `idx_ip` (`ip_address`);

--
-- Indexes for table `vehicles`
--
ALTER TABLE `vehicles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `plate` (`plate`);

--
-- Indexes for table `vehicles_core`
--
ALTER TABLE `vehicles_core`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `accounts`
--
ALTER TABLE `accounts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `admin_logs`
--
ALTER TABLE `admin_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT for table `auth_logs`
--
ALTER TABLE `auth_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bans`
--
ALTER TABLE `bans`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `character`
--
ALTER TABLE `character`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `characters`
--
ALTER TABLE `characters`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `character_item`
--
ALTER TABLE `character_item`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `economy_logs`
--
ALTER TABLE `economy_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `gacha_logs`
--
ALTER TABLE `gacha_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `inventories`
--
ALTER TABLE `inventories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `inventory_items`
--
ALTER TABLE `inventory_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `job_logs`
--
ALTER TABLE `job_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `phone_contacts`
--
ALTER TABLE `phone_contacts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `phone_messages`
--
ALTER TABLE `phone_messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `properties`
--
ALTER TABLE `properties`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `server_bans`
--
ALTER TABLE `server_bans`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `server_stats`
--
ALTER TABLE `server_stats`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `user`
--
ALTER TABLE `user`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `vehicles`
--
ALTER TABLE `vehicles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `vehicles_core`
--
ALTER TABLE `vehicles_core`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `character`
--
ALTER TABLE `character`
  ADD CONSTRAINT `character_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `character_item`
--
ALTER TABLE `character_item`
  ADD CONSTRAINT `character_item_ibfk_1` FOREIGN KEY (`char_id`) REFERENCES `character` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
