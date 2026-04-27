-- MySQL 8.0+
CREATE TABLE `user` (
  `user_id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `openid` VARCHAR(64) NOT NULL UNIQUE,
  `unionid` VARCHAR(64) NULL,
  `nickname` VARCHAR(64) NULL,
  `avatar_url` VARCHAR(255) NULL,
  `mobile` VARCHAR(20) NULL,
  `member_type` ENUM('free','pro','enterprise') DEFAULT 'free',
  `member_expire_at` DATETIME NULL,
  `remaining_upload_times` INT DEFAULT 20,
  `status` ENUM('active','blocked') DEFAULT 'active',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_member_expire (`member_expire_at`)
);

CREATE TABLE `file` (
  `file_id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `file_name` VARCHAR(255) NOT NULL,
  `file_type` ENUM('pdf','doc','docx','image','mp4','other') NOT NULL,
  `file_size` BIGINT NOT NULL,
  `cos_object_key` VARCHAR(512) NOT NULL,
  `preview_object_key` VARCHAR(512) NULL,
  `encrypt_key_ref` VARCHAR(128) NULL,
  `access_password_hash` VARCHAR(255) NULL,
  `max_views` INT DEFAULT 0 COMMENT '0=无限',
  `viewed_count` INT DEFAULT 0,
  `effective_at` DATETIME NULL,
  `expire_at` DATETIME NULL,
  `allow_download` TINYINT(1) DEFAULT 0,
  `allow_copy` TINYINT(1) DEFAULT 0,
  `allow_print` TINYINT(1) DEFAULT 0,
  `allow_forward` TINYINT(1) DEFAULT 0,
  `watermark_enabled` TINYINT(1) DEFAULT 1,
  `watermark_text_tpl` VARCHAR(255) DEFAULT '{nickname} {time}',
  `status` ENUM('normal','expired','burned','blocked') DEFAULT 'normal',
  `share_code` VARCHAR(32) NOT NULL UNIQUE,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_file_user FOREIGN KEY (`user_id`) REFERENCES `user`(`user_id`),
  INDEX idx_file_user (`user_id`),
  INDEX idx_file_status (`status`),
  INDEX idx_file_expire (`expire_at`)
);

CREATE TABLE `file_whitelist` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `file_id` BIGINT NOT NULL,
  `allow_openid` VARCHAR(64) NULL,
  `allow_mobile` VARCHAR(20) NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_whitelist_file FOREIGN KEY (`file_id`) REFERENCES `file`(`file_id`),
  INDEX idx_whitelist_file (`file_id`)
);

CREATE TABLE `visit_log` (
  `log_id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `file_id` BIGINT NOT NULL,
  `visitor_openid` VARCHAR(64) NULL,
  `visitor_nickname` VARCHAR(64) NULL,
  `visit_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `device_info` VARCHAR(255) NULL,
  `ip_addr` VARCHAR(64) NULL,
  `duration_sec` INT DEFAULT 0,
  `result` ENUM('pass','denied_password','denied_expired','denied_count','denied_whitelist','denied_status') DEFAULT 'pass',
  CONSTRAINT fk_log_file FOREIGN KEY (`file_id`) REFERENCES `file`(`file_id`),
  INDEX idx_log_file_time (`file_id`, `visit_at`),
  INDEX idx_log_visitor (`visitor_openid`)
);

CREATE TABLE `policy_template` (
  `template_id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `template_name` VARCHAR(64) NOT NULL,
  `allow_download` TINYINT(1) DEFAULT 0,
  `allow_copy` TINYINT(1) DEFAULT 0,
  `allow_print` TINYINT(1) DEFAULT 0,
  `allow_forward` TINYINT(1) DEFAULT 0,
  `watermark_enabled` TINYINT(1) DEFAULT 1,
  `max_views` INT DEFAULT 0,
  `expire_hours` INT DEFAULT 24,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_tpl_user FOREIGN KEY (`user_id`) REFERENCES `user`(`user_id`),
  INDEX idx_tpl_user (`user_id`)
);
