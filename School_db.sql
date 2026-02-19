-- 1. Siguraduhon nga naay database
CREATE DATABASE IF NOT EXISTS school_db;
USE school_db;

-- 2. Table structure para sa 'batches'
CREATE TABLE IF NOT EXISTS `batches` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `batch_name` varchar(100) NOT NULL,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Table structure para sa 'users' (Students)
CREATE TABLE IF NOT EXISTS `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `firstname` varchar(100) NOT NULL,
  `lastname` varchar(100) NOT NULL,
  `year_level` int(11) NOT NULL,
  `email` varchar(150) NOT NULL,
  `id_number` varchar(50) NOT NULL,
  `batch_id` int(11) DEFAULT NULL,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `batch_id` (`batch_id`),
  CONSTRAINT `users_ibfk_1` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Table structure para sa 'settings'
CREATE TABLE IF NOT EXISTS `settings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `setting_key` varchar(50) NOT NULL UNIQUE,
  `setting_value` varchar(100) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Table structure para sa 'messages' (Updated with Logs features)
CREATE TABLE IF NOT EXISTS `messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `batch_id` int(11) DEFAULT NULL,
  `subject` varchar(255) NOT NULL,
  `content` text NOT NULL,
  `recipient_count` int(11) DEFAULT 0,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `date_sent` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `batch_id` (`batch_id`),
  CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================================
-- 6. MGA ALTER COMMANDS (Para sa updates sa existing DB)
-- ==========================================================

-- Idugang ang recipient_count kung wala pa (para sa image_016206.png error nimo)
SET @dbname = DATABASE();
SET @tablename = 'messages';
SET @columnname = 'recipient_count';
SET @preparedStatement = (SELECT IF(
  (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = @dbname AND TABLE_NAME = @tablename AND COLUMN_NAME = @columnname) > 0,
  'SELECT 1',
  'ALTER TABLE messages ADD COLUMN recipient_count INT(11) DEFAULT 0 AFTER content'
));
PREPARE stmt FROM @preparedStatement;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Idugang ang created_at sa messages kung wala pa (para sa sorting sa dashboard)
SET @columnname2 = 'created_at';
SET @preparedStatement2 = (SELECT IF(
  (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = @dbname AND TABLE_NAME = @tablename AND COLUMN_NAME = @columnname2) > 0,
  'SELECT 1',
  'ALTER TABLE messages ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP AFTER recipient_count'
));
PREPARE stmt2 FROM @preparedStatement2;
EXECUTE stmt2;
DEALLOCATE PREPARE stmt2;

-- ==========================================================
-- 7. INITIAL DATA
-- ==========================================================

-- Default Academic Year
INSERT IGNORE INTO `settings` (`setting_key`, `setting_value`) VALUES ('academic_year', '2025-2026');

-- Default Batches
INSERT IGNORE INTO `batches` (`id`, `batch_name`) VALUES (1, 'Batch 2024');
INSERT IGNORE INTO `batches` (`id`, `batch_name`) VALUES (2, 'Batch 2025');

-- Sample Students para naay display sa dashboard
INSERT IGNORE INTO `users` (`firstname`, `lastname`, `year_level`, `email`, `id_number`, `batch_id`) 
VALUES ('Marclaurence', 'Moralde', 1, 'marclaurence.moralde@hcdc.edu.ph', '2024-0001', 1);

INSERT IGNORE INTO `users` (`firstname`, `lastname`, `year_level`, `email`, `id_number`, `batch_id`) 
VALUES ('Anthonbrix', 'Timbal', 1, 'anthonbrix.timbal@hcdc.edu.ph', '2024-0002', 1);