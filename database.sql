-- =======================================================================
-- E-SEVAI PORTAL - LOGIN & AUTHENTICATION MODULE SCHEMA (MySQL 8.0+)
-- Database: Esevai_db
-- Flow Alignment: Section 1 (User Registration & Approval) & Section 2 (Login Flow)
-- User Roles:
--   1. ADMIN    - System Administrator
--   2. USER     - E-Sevai Shop Owner
--   3. CUSTOMER - Shop Staff / Employee
-- =======================================================================

CREATE DATABASE IF NOT EXISTS `Esevai_db` 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE `Esevai_db`;

SET FOREIGN_KEY_CHECKS = 0;

-- -----------------------------------------------------------------------
-- 1. Table: app_role (Role Entity)
-- -----------------------------------------------------------------------
DROP TABLE IF EXISTS `app_role`;
CREATE TABLE `app_role` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `version` BIGINT NOT NULL DEFAULT 0,
    `name` VARCHAR(100) NOT NULL UNIQUE,
    `authority` VARCHAR(100) DEFAULT NULL,
    `description` VARCHAR(255) DEFAULT NULL,
    `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------
-- 2. Table: esevai_shop (E-Sevai Maiyam / Store Profile)
-- -----------------------------------------------------------------------
DROP TABLE IF EXISTS `esevai_shop`;
CREATE TABLE `esevai_shop` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `version` BIGINT NOT NULL DEFAULT 0,
    `shop_name` VARCHAR(255) NOT NULL,
    `shop_code` VARCHAR(50) NOT NULL UNIQUE,
    `owner_name` VARCHAR(150) NOT NULL,
    `license_number` VARCHAR(100) DEFAULT NULL,
    `address` TEXT DEFAULT NULL,
    `city` VARCHAR(100) DEFAULT NULL,
    `district` VARCHAR(100) DEFAULT NULL,
    `state` VARCHAR(100) DEFAULT 'Tamil Nadu',
    `pincode` VARCHAR(20) DEFAULT NULL,
    `contact_email` VARCHAR(150) DEFAULT NULL,
    `contact_mobile` VARCHAR(20) DEFAULT NULL,
    `subscription_plan` VARCHAR(50) DEFAULT 'STANDARD',
    `subscription_status` VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    `approval_status` VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    `rejection_reason` VARCHAR(500) DEFAULT NULL,
    `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------
-- 3. Table: app_user (User Entity for Admin, Shop Owner, and Employee)
-- -----------------------------------------------------------------------
DROP TABLE IF EXISTS `app_user`;
CREATE TABLE `app_user` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `version` BIGINT NOT NULL DEFAULT 0,
    `username` VARCHAR(150) NOT NULL UNIQUE,
    `password_hash` VARCHAR(255) DEFAULT NULL,
    `full_name` VARCHAR(150) DEFAULT NULL,
    `email` VARCHAR(150) DEFAULT NULL,
    `mobile` VARCHAR(20) DEFAULT NULL,
    `status` VARCHAR(50) NOT NULL DEFAULT 'ACTIVE',
    `user_type` VARCHAR(50) NOT NULL DEFAULT 'USER',
    `shop_id` BIGINT DEFAULT NULL,
    `activation_token` VARCHAR(255) DEFAULT NULL,
    `activation_token_expiry` DATETIME DEFAULT NULL,
    `is_profile_completed` BIT(1) DEFAULT b'0',
    `two_factor_enabled` BIT(1) DEFAULT b'0',
    `two_factor_method` VARCHAR(20) DEFAULT 'EMAIL',
    `require_otp_on_login` BIT(1) DEFAULT b'0',
    `login_otp` VARCHAR(20) DEFAULT NULL,
    `login_otp_expiry` DATETIME DEFAULT NULL,
    `preferred_language` VARCHAR(10) DEFAULT 'en',
    `theme_preference` VARCHAR(20) DEFAULT 'DARK',
    `failed_login_attempts` INT DEFAULT 0,
    `last_login` DATETIME DEFAULT NULL,
    `locked_until` DATETIME DEFAULT NULL,
    `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    CONSTRAINT `fk_user_shop` FOREIGN KEY (`shop_id`) REFERENCES `esevai_shop` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------
-- 4. Table: user_role (User <-> Role Many-to-Many Join Table)
-- -----------------------------------------------------------------------
DROP TABLE IF EXISTS `user_role`;
CREATE TABLE `user_role` (
    `user_id` BIGINT NOT NULL,
    `role_id` BIGINT NOT NULL,
    PRIMARY KEY (`user_id`, `role_id`),
    CONSTRAINT `fk_user_role_user` FOREIGN KEY (`user_id`) REFERENCES `app_user` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_user_role_role` FOREIGN KEY (`role_id`) REFERENCES `app_role` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------
-- 5. Table: active_session (Concurrent Session Tracking)
-- -----------------------------------------------------------------------
DROP TABLE IF EXISTS `active_session`;
CREATE TABLE `active_session` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `version` BIGINT NOT NULL DEFAULT 0,
    `user_id` BIGINT NOT NULL,
    `session_key` VARCHAR(255) NOT NULL UNIQUE,
    `ip_address` VARCHAR(50) DEFAULT NULL,
    `login_at` DATETIME DEFAULT NULL,
    `last_seen_at` DATETIME DEFAULT NULL,
    `expires_at` DATETIME DEFAULT NULL,
    `active` BIT(1) NOT NULL DEFAULT b'1',
    `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    CONSTRAINT `fk_session_user` FOREIGN KEY (`user_id`) REFERENCES `app_user` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------
-- 6. Table: login_history (Audit Trail for Logins)
-- -----------------------------------------------------------------------
DROP TABLE IF EXISTS `login_history`;
CREATE TABLE `login_history` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `version` BIGINT NOT NULL DEFAULT 0,
    `user_id` BIGINT DEFAULT NULL,
    `event_type` VARCHAR(50) NOT NULL,
    `ip_address` VARCHAR(50) DEFAULT NULL,
    `user_agent` VARCHAR(500) DEFAULT NULL,
    `success` BIT(1) NOT NULL DEFAULT b'0',
    `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    CONSTRAINT `fk_login_history_user` FOREIGN KEY (`user_id`) REFERENCES `app_user` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------
-- 7. Table: password_policy (System Password Complexity & Lockout Rules)
-- -----------------------------------------------------------------------
DROP TABLE IF EXISTS `password_policy`;
CREATE TABLE `password_policy` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `version` BIGINT NOT NULL DEFAULT 0,
    `min_length` INT NOT NULL DEFAULT 8,
    `require_uppercase` BIT(1) NOT NULL DEFAULT b'1',
    `require_lowercase` BIT(1) NOT NULL DEFAULT b'1',
    `require_number` BIT(1) NOT NULL DEFAULT b'1',
    `require_special` BIT(1) NOT NULL DEFAULT b'1',
    `max_failed_attempts` INT NOT NULL DEFAULT 5,
    `lock_minutes` INT NOT NULL DEFAULT 15,
    `expiry_days` INT NOT NULL DEFAULT 90,
    `active` BIT(1) NOT NULL DEFAULT b'1',
    `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------
-- 8. Table: audit_log (User Activity Interceptor Log)
-- -----------------------------------------------------------------------
DROP TABLE IF EXISTS `audit_log`;
CREATE TABLE `audit_log` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `version` BIGINT NOT NULL DEFAULT 0,
    `user_id` BIGINT DEFAULT NULL,
    `action` VARCHAR(100) NOT NULL,
    `entity_name` VARCHAR(100) DEFAULT NULL,
    `entity_id` BIGINT DEFAULT NULL,
    `uri` VARCHAR(255) DEFAULT NULL,
    `http_method` VARCHAR(10) DEFAULT NULL,
    `details` TEXT DEFAULT NULL,
    `ip_address` VARCHAR(50) DEFAULT NULL,
    `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    CONSTRAINT `fk_audit_log_user` FOREIGN KEY (`user_id`) REFERENCES `app_user` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------
-- 9. Table: job_order (E-Sevai Center Customer Job Orders)
-- -----------------------------------------------------------------------
DROP TABLE IF EXISTS `job_order`;
CREATE TABLE `job_order` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `version` BIGINT NOT NULL DEFAULT 0,
    `job_number` VARCHAR(50) NOT NULL UNIQUE,
    `business_type` VARCHAR(40) NOT NULL DEFAULT 'E_SEVAI',
    `customer_name` VARCHAR(150) DEFAULT NULL,
    `customer_mobile` VARCHAR(20) DEFAULT NULL,
    `service_name` VARCHAR(180) NOT NULL,
    `quantity` INT DEFAULT NULL,
    `unit_price` DECIMAL(12,2) DEFAULT NULL,
    `fee_amount` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    `priority` VARCHAR(20) NOT NULL DEFAULT 'NORMAL',
    `status` VARCHAR(30) NOT NULL DEFAULT 'PENDING',
    `remarks` VARCHAR(500) DEFAULT NULL,
    `shop_id` BIGINT DEFAULT NULL,
    `created_by_id` BIGINT NOT NULL,
    `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    CONSTRAINT `fk_job_order_shop` FOREIGN KEY (`shop_id`) REFERENCES `esevai_shop` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_job_order_user` FOREIGN KEY (`created_by_id`) REFERENCES `app_user` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- =======================================================================
-- INITIAL SEED DATA
-- =======================================================================

-- 1. Core Roles
INSERT INTO `app_role` (`name`, `authority`, `description`) VALUES
('ADMIN', 'ROLE_ADMIN', 'System Administrator with complete access'),
('USER', 'ROLE_USER', 'E-Sevai Shop Owner managing the center'),
('CUSTOMER', 'ROLE_CUSTOMER', 'Shop Staff / Employee handling daily counter operations');

-- 2. Initial Users (Admin Only — Salted PBKDF2WithHmacSHA256)
-- admin: Admin@123
INSERT INTO `app_user` (
    `id`, `username`, `password_hash`, `full_name`, `email`, `mobile`, `status`, `user_type`, `shop_id`, `is_profile_completed`
) VALUES
(1, 'admin', 'pbkdf2:MPXUGUFBmQm4UFOHtMbkMw==:e36eMDGAOvLHx7nQ4z/lHg==', 'Portal Administrator', 'admin@esevai.gov.in', '9876543210', 'ACTIVE', 'ADMIN', NULL, b'1');

-- 3. Role Mappings
-- admin -> ADMIN
INSERT INTO `user_role` (`user_id`, `role_id`) VALUES (1, 1);

-- 5. Default Password Policy
INSERT INTO `password_policy` (
    `min_length`, `require_uppercase`, `require_lowercase`, `require_number`, `require_special`, `max_failed_attempts`, `lock_minutes`, `expiry_days`, `active`
) VALUES (
    8, b'1', b'1', b'1', b'1', 5, 15, 90, b'1'
);
