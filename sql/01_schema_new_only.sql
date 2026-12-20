-- 新規構築専用。既存DBの初期化・削除・原データ変更は行わない。
-- MariaDB10.11.3で検証。共通マスタは既存DBを参照し、本SQLでは複製しない。
CREATE DATABASE coolingwatermonitoring CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE coolingwatermonitoring;
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 異常判定の継続状態と処理位置を保持する
CREATE TABLE `alarm_evaluation_state` (
  `connection_id` bigint(20) unsigned NOT NULL,
  `metric` varchar(40) NOT NULL,
  `threshold_id` bigint(20) unsigned DEFAULT NULL,
  `current_alarm_id` bigint(20) unsigned DEFAULT NULL,
  `current_state` enum('UNKNOWN','NORMAL','WARNING','CRITICAL') NOT NULL DEFAULT 'UNKNOWN',
  `candidate_state` enum('UNKNOWN','NORMAL','WARNING','CRITICAL') DEFAULT NULL,
  `candidate_since_utc` datetime(3) DEFAULT NULL,
  `last_measurement_id` bigint(20) unsigned DEFAULT NULL,
  `last_sample_at_utc` datetime(3) DEFAULT NULL,
  `updated_at_utc` datetime(3) NOT NULL,
  PRIMARY KEY (`connection_id`,`metric`),
  KEY `threshold_id` (`threshold_id`),
  KEY `current_alarm_id` (`current_alarm_id`),
  CONSTRAINT `alarm_evaluation_state_ibfk_1` FOREIGN KEY (`connection_id`) REFERENCES `equipment_connections` (`id`),
  CONSTRAINT `alarm_evaluation_state_ibfk_2` FOREIGN KEY (`threshold_id`) REFERENCES `threshold_settings` (`id`),
  CONSTRAINT `alarm_evaluation_state_ibfk_3` FOREIGN KEY (`current_alarm_id`) REFERENCES `alarm_history` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 異常発生・復旧・確認を別々の日時で記録する
CREATE TABLE `alarm_history` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `connection_id` bigint(20) unsigned NOT NULL,
  `threshold_id` bigint(20) unsigned DEFAULT NULL,
  `metric` varchar(40) NOT NULL,
  `severity` enum('WARNING','CRITICAL') NOT NULL,
  `occurred_at_utc` datetime(3) NOT NULL,
  `recovered_at_utc` datetime(3) DEFAULT NULL,
  `acknowledged_at_utc` datetime(3) DEFAULT NULL,
  `acknowledged_by` bigint(20) unsigned DEFAULT NULL,
  `measured_value` double DEFAULT NULL,
  `threshold_value` double DEFAULT NULL,
  `detail` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_alarm_time` (`occurred_at_utc`),
  KEY `idx_alarm_connection` (`connection_id`,`occurred_at_utc`),
  KEY `threshold_id` (`threshold_id`),
  CONSTRAINT `alarm_history_ibfk_1` FOREIGN KEY (`connection_id`) REFERENCES `equipment_connections` (`id`),
  CONSTRAINT `alarm_history_ibfk_2` FOREIGN KEY (`threshold_id`) REFERENCES `threshold_settings` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- PINを含めず認証試行の結果を保存する
CREATE TABLE `auth_login_history` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `attempted_at_utc` datetime(3) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `login_id` varchar(10) DEFAULT NULL,
  `client_ip` varbinary(16) DEFAULT NULL,
  `result` enum('SUCCESS','INVALID_CREDENTIALS','RATE_LIMITED','MASTER_UNAVAILABLE') NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_auth_time` (`attempted_at_utc`),
  KEY `idx_auth_user` (`login_id`,`attempted_at_utc`),
  KEY `idx_auth_result` (`result`,`attempted_at_utc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 並行認証要求でも試行制限を維持する
CREATE TABLE `auth_rate_limits` (
  `scope` enum('ACCOUNT','CLIENT','GLOBAL') NOT NULL,
  `scope_key` binary(32) NOT NULL,
  `failed_count` int(10) unsigned NOT NULL DEFAULT 0,
  `window_started_at_utc` datetime(3) NOT NULL,
  `blocked_until_utc` datetime(3) DEFAULT NULL,
  `updated_at_utc` datetime(3) NOT NULL,
  PRIMARY KEY (`scope`,`scope_key`),
  KEY `idx_blocked_until` (`blocked_until_utc`),
  KEY `idx_updated_at` (`updated_at_utc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 品目・金型別の基準値と有効期間を保存する
CREATE TABLE `baseline_settings` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `connection_id` bigint(20) unsigned NOT NULL,
  `part_id` bigint(20) unsigned DEFAULT NULL,
  `mold_code` varchar(100) DEFAULT NULL,
  `metric` varchar(40) NOT NULL,
  `baseline_value` double NOT NULL,
  `baseline_min` double DEFAULT NULL,
  `baseline_max` double DEFAULT NULL,
  `standard_deviation` double DEFAULT NULL,
  `sample_count` bigint(20) unsigned DEFAULT NULL,
  `valid_from_utc` datetime(3) NOT NULL,
  `valid_to_utc` datetime(3) DEFAULT NULL,
  `created_by` bigint(20) unsigned DEFAULT NULL,
  `remarks` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_baseline` (`connection_id`,`metric`,`valid_from_utc`),
  CONSTRAINT `baseline_settings_ibfk_1` FOREIGN KEY (`connection_id`) REFERENCES `equipment_connections` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 収集元と設備・冷却回路の有効期間を管理する
CREATE TABLE `equipment_connections` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `source_id` varchar(64) NOT NULL,
  `machine_id` bigint(20) unsigned NOT NULL,
  `circuit_name` varchar(100) NOT NULL,
  `valid_from_utc` datetime(3) NOT NULL,
  `valid_to_utc` datetime(3) DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `remarks` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_source_period` (`source_id`,`valid_from_utc`),
  KEY `idx_machine` (`machine_id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`valid_to_utc` is null or `valid_to_utc` > `valid_from_utc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 保全実績と次回予定を保存する
CREATE TABLE `maintenance_history` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `connection_id` bigint(20) unsigned NOT NULL,
  `maintenance_type` varchar(40) NOT NULL,
  `performed_at_utc` datetime(3) NOT NULL,
  `performed_by` bigint(20) unsigned DEFAULT NULL,
  `next_due_date` date DEFAULT NULL,
  `description` text NOT NULL,
  `result` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_maintenance` (`connection_id`,`performed_at_utc`),
  CONSTRAINT `maintenance_history_ibfk_1` FOREIGN KEY (`connection_id`) REFERENCES `equipment_connections` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 測定原データ。NULL・品質・収集時刻・転送元IDを保持する
CREATE TABLE `measurement_data` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `source_id` varchar(64) NOT NULL,
  `source_sample_id` bigint(20) unsigned NOT NULL,
  `collected_at_utc` datetime(3) NOT NULL,
  `pressure_mpa` double DEFAULT NULL,
  `temperature_c` double DEFAULT NULL,
  `pipe_temperature_c` double DEFAULT NULL,
  `flow_rate_ml_min` double DEFAULT NULL,
  `communication_ok` tinyint(1) NOT NULL DEFAULT 0,
  `pressure_quality` varchar(20) NOT NULL DEFAULT 'UNVERIFIED',
  `temperature_quality` varchar(20) NOT NULL DEFAULT 'UNVERIFIED',
  `pipe_temperature_quality` varchar(20) NOT NULL DEFAULT 'UNVERIFIED',
  `flow_quality` varchar(20) NOT NULL DEFAULT 'NOT_CONFIGURED',
  `detail` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_source_sample` (`source_id`,`source_sample_id`),
  KEY `idx_collected_at` (`collected_at_utc`),
  KEY `idx_cwm_source_time_id_094` (`source_id`,`collected_at_utc`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 時間別・日別集計と有効件数を保存する
CREATE TABLE `measurement_summary` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `connection_id` bigint(20) unsigned NOT NULL,
  `metric` varchar(40) NOT NULL,
  `summary_type` enum('HOURLY','DAILY') NOT NULL,
  `period_start_utc` datetime(3) NOT NULL,
  `period_end_utc` datetime(3) NOT NULL,
  `sample_count` bigint(20) unsigned NOT NULL DEFAULT 0,
  `valid_count` bigint(20) unsigned NOT NULL DEFAULT 0,
  `min_value` double DEFAULT NULL,
  `max_value` double DEFAULT NULL,
  `avg_value` double DEFAULT NULL,
  `stddev_value` double DEFAULT NULL,
  `updated_at_utc` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_summary` (`connection_id`,`metric`,`summary_type`,`period_start_utc`),
  KEY `idx_summary_time` (`period_start_utc`),
  CONSTRAINT `measurement_summary_ibfk_1` FOREIGN KEY (`connection_id`) REFERENCES `equipment_connections` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`valid_count` <= `sample_count`),
  CONSTRAINT `CONSTRAINT_2` CHECK (`period_end_utc` > `period_start_utc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 設備の稼働状態と品目・金型の履歴を保存する
CREATE TABLE `operation_history` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `connection_id` bigint(20) unsigned NOT NULL,
  `part_id` bigint(20) unsigned DEFAULT NULL,
  `mold_code` varchar(100) DEFAULT NULL,
  `operator_id` bigint(20) unsigned DEFAULT NULL,
  `operating_state` varchar(30) NOT NULL,
  `started_at_utc` datetime(3) NOT NULL,
  `ended_at_utc` datetime(3) DEFAULT NULL,
  `remarks` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_operation` (`connection_id`,`started_at_utc`),
  CONSTRAINT `operation_history_ibfk_1` FOREIGN KEY (`connection_id`) REFERENCES `equipment_connections` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`ended_at_utc` is null or `ended_at_utc` > `started_at_utc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 転送・判定・集計の再開位置を保存する
CREATE TABLE `processing_checkpoints` (
  `processor_name` varchar(100) NOT NULL,
  `last_measurement_id` bigint(20) unsigned NOT NULL DEFAULT 0,
  `updated_at_utc` datetime(3) NOT NULL,
  PRIMARY KEY (`processor_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 操作と処理異常の監査ログを保存する
CREATE TABLE `system_log` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `logged_at_utc` datetime(3) NOT NULL,
  `log_level` enum('INFO','WARNING','ERROR') NOT NULL,
  `component` varchar(100) NOT NULL,
  `event_code` varchar(100) DEFAULT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `message` text NOT NULL,
  `detail` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_log_time` (`logged_at_utc`),
  KEY `idx_log_level` (`log_level`,`logged_at_utc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- アプリ設定と変更者・日時を保存する
CREATE TABLE `system_settings` (
  `setting_key` varchar(100) NOT NULL,
  `setting_value` text NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `updated_by` bigint(20) unsigned DEFAULT NULL,
  `updated_at_utc` datetime(3) NOT NULL,
  PRIMARY KEY (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
-- 項目別閾値と検出・復旧継続秒、有効期間を保存する
CREATE TABLE `threshold_settings` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `connection_id` bigint(20) unsigned NOT NULL,
  `metric` varchar(40) NOT NULL,
  `operating_state` varchar(30) NOT NULL DEFAULT 'RUNNING',
  `warning_lower` double DEFAULT NULL,
  `warning_upper` double DEFAULT NULL,
  `critical_lower` double DEFAULT NULL,
  `critical_upper` double DEFAULT NULL,
  `detection_seconds` int(10) unsigned NOT NULL DEFAULT 0,
  `recovery_seconds` int(10) unsigned NOT NULL DEFAULT 0,
  `enabled` tinyint(1) NOT NULL DEFAULT 0,
  `valid_from_utc` datetime(3) NOT NULL,
  `valid_to_utc` datetime(3) DEFAULT NULL,
  `updated_by` bigint(20) unsigned DEFAULT NULL,
  `remarks` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_threshold_period` (`connection_id`,`metric`,`operating_state`,`valid_from_utc`),
  CONSTRAINT `threshold_settings_ibfk_1` FOREIGN KEY (`connection_id`) REFERENCES `equipment_connections` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
