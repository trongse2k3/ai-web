-- MySQL dump 10.13  Distrib 8.0.43, for Win64 (x86_64)
--
-- Host: tramway.proxy.rlwy.net    Database: railway
-- ------------------------------------------------------
-- Server version	9.4.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `alembic_version`
--

DROP TABLE IF EXISTS `alembic_version`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `alembic_version` (
  `version_num` varchar(32) NOT NULL,
  PRIMARY KEY (`version_num`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `alembic_version`
--

LOCK TABLES `alembic_version` WRITE;
/*!40000 ALTER TABLE `alembic_version` DISABLE KEYS */;
INSERT INTO `alembic_version` VALUES ('4a33ac69a2ff');
/*!40000 ALTER TABLE `alembic_version` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assignments`
--

DROP TABLE IF EXISTS `assignments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assignments` (
  `assignment_id` int NOT NULL AUTO_INCREMENT,
  `routine_id` int NOT NULL,
  `assigned_by` int NOT NULL,
  `assignment_type` enum('individual','class') NOT NULL,
  `assigned_to_student` int DEFAULT NULL,
  `assigned_to_class` int DEFAULT NULL,
  `deadline` datetime DEFAULT NULL,
  `instructions` text,
  `priority` enum('low','normal','high','urgent') NOT NULL,
  `is_mandatory` tinyint(1) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `instructor_video_url` varchar(500) NOT NULL COMMENT 'Video demo của giảng viên - BẮT BUỘC',
  `grading_method` enum('manual','ai','both') NOT NULL DEFAULT 'manual',
  PRIMARY KEY (`assignment_id`),
  KEY `assigned_by` (`assigned_by`),
  KEY `idx_assignments_class` (`assigned_to_class`),
  KEY `idx_assignments_deadline` (`deadline`),
  KEY `idx_assignments_routine` (`routine_id`),
  KEY `idx_assignments_student` (`assigned_to_student`),
  CONSTRAINT `assignments_ibfk_1` FOREIGN KEY (`assigned_by`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `assignments_ibfk_2` FOREIGN KEY (`assigned_to_class`) REFERENCES `classes` (`class_id`) ON DELETE CASCADE,
  CONSTRAINT `assignments_ibfk_3` FOREIGN KEY (`assigned_to_student`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `assignments_ibfk_4` FOREIGN KEY (`routine_id`) REFERENCES `martial_routines` (`routine_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_assignments_target` CHECK ((((`assignment_type` = _utf8mb4'individual') and (`assigned_to_student` is not null) and (`assigned_to_class` is null)) or ((`assignment_type` = _utf8mb4'class') and (`assigned_to_class` is not null) and (`assigned_to_student` is null))))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assignments`
--

LOCK TABLES `assignments` WRITE;
/*!40000 ALTER TABLE `assignments` DISABLE KEYS */;
INSERT INTO `assignments` VALUES (1,1,2,'class',NULL,1,'2025-12-18 00:36:00','Thực hiện bài võ thứ 2','normal',1,'2025-12-16 15:51:23','2025-12-16 17:36:29','https://storage.railway.app/assembled-lunchbox-2edwaa/assignments/51be5fcc394d407dacf9effcc931c1b0.mp4','ai'),(2,1,2,'class',NULL,1,NULL,'Thực hiện theo hướng dẫn làm đúng theo yêu cầu ','normal',1,'2025-12-16 16:19:56','2025-12-16 17:26:38','https://storage.railway.app/assembled-lunchbox-2edwaa/assignments/f86374f2da9843e0a3def2aa6012e699.mp4','ai');
/*!40000 ALTER TABLE `assignments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_tokens`
--

DROP TABLE IF EXISTS `auth_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_tokens` (
  `token_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `token_hash` varchar(255) NOT NULL,
  `token_type` enum('access','refresh','reset_password','email_verification') NOT NULL,
  `device_info` varchar(200) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `is_revoked` tinyint(1) NOT NULL,
  `created_at` datetime NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  PRIMARY KEY (`token_id`),
  UNIQUE KEY `token_hash` (`token_hash`),
  KEY `idx_tokens_expires` (`expires_at`),
  KEY `idx_tokens_hash` (`token_hash`),
  KEY `idx_tokens_type` (`token_type`),
  KEY `idx_tokens_user` (`user_id`),
  CONSTRAINT `auth_tokens_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_tokens_expiry` CHECK ((`expires_at` > `created_at`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_tokens`
--

LOCK TABLES `auth_tokens` WRITE;
/*!40000 ALTER TABLE `auth_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `class_enrollments`
--

DROP TABLE IF EXISTS `class_enrollments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `class_enrollments` (
  `enrollment_id` int NOT NULL AUTO_INCREMENT,
  `class_id` int NOT NULL,
  `student_id` int NOT NULL,
  `enrollment_status` enum('active','suspended','completed','dropped') NOT NULL,
  `enrolled_at` datetime NOT NULL,
  `completed_at` datetime DEFAULT NULL,
  `notes` text,
  PRIMARY KEY (`enrollment_id`),
  UNIQUE KEY `uq_class_student` (`class_id`,`student_id`),
  KEY `idx_enrollments_class` (`class_id`),
  KEY `idx_enrollments_status` (`enrollment_status`),
  KEY `idx_enrollments_student` (`student_id`),
  CONSTRAINT `class_enrollments_ibfk_1` FOREIGN KEY (`class_id`) REFERENCES `classes` (`class_id`) ON DELETE CASCADE,
  CONSTRAINT `class_enrollments_ibfk_2` FOREIGN KEY (`student_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `class_enrollments`
--

LOCK TABLES `class_enrollments` WRITE;
/*!40000 ALTER TABLE `class_enrollments` DISABLE KEYS */;
INSERT INTO `class_enrollments` VALUES (1,1,4,'active','2025-12-16 15:51:48',NULL,''),(2,1,5,'active','2025-12-16 16:06:07',NULL,''),(3,1,6,'active','2025-12-16 16:06:08',NULL,''),(4,1,7,'active','2025-12-16 16:06:08',NULL,''),(5,1,8,'active','2025-12-16 16:06:09',NULL,'');
/*!40000 ALTER TABLE `class_enrollments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `class_schedules`
--

DROP TABLE IF EXISTS `class_schedules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `class_schedules` (
  `schedule_id` int NOT NULL AUTO_INCREMENT,
  `class_id` int NOT NULL,
  `day_of_week` enum('monday','tuesday','wednesday','thursday','friday','saturday','sunday') NOT NULL,
  `time_start` time NOT NULL,
  `time_end` time NOT NULL,
  `location` varchar(100) DEFAULT NULL,
  `notes` text,
  `is_active` tinyint(1) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`schedule_id`),
  KEY `idx_class_schedule` (`class_id`),
  KEY `idx_day` (`day_of_week`),
  CONSTRAINT `class_schedules_ibfk_1` FOREIGN KEY (`class_id`) REFERENCES `classes` (`class_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_schedule_time` CHECK ((`time_end` > `time_start`))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `class_schedules`
--

LOCK TABLES `class_schedules` WRITE;
/*!40000 ALTER TABLE `class_schedules` DISABLE KEYS */;
INSERT INTO `class_schedules` VALUES (1,1,'monday','13:08:00','15:08:00','Sẽ hẹn sau','',1,'2025-12-16 16:08:37','2025-12-16 16:08:37');
/*!40000 ALTER TABLE `class_schedules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `classes`
--

DROP TABLE IF EXISTS `classes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `classes` (
  `class_id` int NOT NULL AUTO_INCREMENT,
  `class_code` varchar(20) NOT NULL,
  `class_name` varchar(100) NOT NULL,
  `description` text,
  `instructor_id` int NOT NULL,
  `level` enum('beginner','intermediate','advanced') NOT NULL,
  `max_students` int NOT NULL,
  `current_students` int NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date DEFAULT NULL,
  `approval_status` enum('pending','approved','rejected') NOT NULL,
  `approved_by` int DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `rejection_reason` text,
  `is_active` tinyint(1) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`class_id`),
  UNIQUE KEY `class_code` (`class_code`),
  KEY `approved_by` (`approved_by`),
  KEY `idx_approval_status` (`approval_status`),
  KEY `idx_classes_active` (`is_active`),
  KEY `idx_classes_instructor` (`instructor_id`),
  KEY `idx_classes_level` (`level`),
  CONSTRAINT `classes_ibfk_1` FOREIGN KEY (`approved_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  CONSTRAINT `classes_ibfk_2` FOREIGN KEY (`instructor_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_classes_current_students` CHECK (((`current_students` >= 0) and (`current_students` <= `max_students`))),
  CONSTRAINT `chk_classes_date_range` CHECK (((`end_date` is null) or (`end_date` >= `start_date`))),
  CONSTRAINT `chk_classes_max_students` CHECK (((`max_students` > 0) and (`max_students` <= 100)))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `classes`
--

LOCK TABLES `classes` WRITE;
/*!40000 ALTER TABLE `classes` DISABLE KEYS */;
INSERT INTO `classes` VALUES (1,'BK001','Lớp học côn thuật','15 bài quyền công thuật',2,'beginner',30,0,'2025-12-17','2025-12-17','approved',3,'2025-12-16 22:50:18',NULL,1,'2025-12-16 15:50:11','2025-12-16 16:12:05');
/*!40000 ALTER TABLE `classes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `exam_results`
--

DROP TABLE IF EXISTS `exam_results`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exam_results` (
  `result_id` int NOT NULL AUTO_INCREMENT,
  `exam_id` int NOT NULL,
  `student_id` int NOT NULL,
  `video_id` int DEFAULT NULL,
  `attempt_number` int NOT NULL,
  `score` decimal(5,2) DEFAULT NULL,
  `result_status` enum('submitted','grading','graded','passed','failed') NOT NULL,
  `submitted_at` datetime NOT NULL,
  `graded_at` datetime DEFAULT NULL,
  `instructor_comments` text,
  PRIMARY KEY (`result_id`),
  KEY `video_id` (`video_id`),
  KEY `idx_results_exam` (`exam_id`),
  KEY `idx_results_status` (`result_status`),
  KEY `idx_results_student` (`student_id`),
  CONSTRAINT `exam_results_ibfk_1` FOREIGN KEY (`exam_id`) REFERENCES `exams` (`exam_id`) ON DELETE CASCADE,
  CONSTRAINT `exam_results_ibfk_2` FOREIGN KEY (`student_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `exam_results_ibfk_3` FOREIGN KEY (`video_id`) REFERENCES `training_videos` (`video_id`) ON DELETE SET NULL,
  CONSTRAINT `chk_results_attempt` CHECK ((`attempt_number` > 0)),
  CONSTRAINT `chk_results_score` CHECK (((`score` is null) or ((`score` >= 0) and (`score` <= 100))))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exam_results`
--

LOCK TABLES `exam_results` WRITE;
/*!40000 ALTER TABLE `exam_results` DISABLE KEYS */;
INSERT INTO `exam_results` VALUES (1,1,4,3,1,80.00,'passed','2025-12-17 01:14:42','2025-12-17 01:25:24','');
/*!40000 ALTER TABLE `exam_results` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `exams`
--

DROP TABLE IF EXISTS `exams`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exams` (
  `exam_id` int NOT NULL AUTO_INCREMENT,
  `exam_code` varchar(30) NOT NULL,
  `exam_name` varchar(100) NOT NULL,
  `description` text,
  `class_id` int DEFAULT NULL,
  `instructor_id` int NOT NULL,
  `routine_id` int DEFAULT NULL,
  `video_upload_method` enum('routine','upload') NOT NULL,
  `reference_video_path` varchar(500) DEFAULT NULL,
  `video_duration` int DEFAULT NULL,
  `exam_type` enum('midterm','final','practice','certification') NOT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime NOT NULL,
  `duration_minutes` int NOT NULL,
  `pass_score` decimal(5,2) NOT NULL,
  `max_attempts` int NOT NULL,
  `is_published` tinyint(1) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`exam_id`),
  UNIQUE KEY `exam_code` (`exam_code`),
  KEY `routine_id` (`routine_id`),
  KEY `idx_exams_class` (`class_id`),
  KEY `idx_exams_instructor` (`instructor_id`),
  KEY `idx_exams_time` (`start_time`,`end_time`),
  CONSTRAINT `exams_ibfk_1` FOREIGN KEY (`class_id`) REFERENCES `classes` (`class_id`) ON DELETE SET NULL,
  CONSTRAINT `exams_ibfk_2` FOREIGN KEY (`instructor_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `exams_ibfk_3` FOREIGN KEY (`routine_id`) REFERENCES `martial_routines` (`routine_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_exams_duration` CHECK ((`duration_minutes` > 0)),
  CONSTRAINT `chk_exams_max_attempts` CHECK ((`max_attempts` > 0)),
  CONSTRAINT `chk_exams_pass_score` CHECK (((`pass_score` >= 0) and (`pass_score` <= 100))),
  CONSTRAINT `chk_exams_time` CHECK ((`end_time` > `start_time`)),
  CONSTRAINT `chk_exams_video_source` CHECK ((((`video_upload_method` = _utf8mb4'routine') and (`routine_id` is not null)) or ((`video_upload_method` = _utf8mb4'upload') and (`reference_video_path` is not null))))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exams`
--

LOCK TABLES `exams` WRITE;
/*!40000 ALTER TABLE `exams` DISABLE KEYS */;
INSERT INTO `exams` VALUES (1,'ASC01','Bài kiểm tra thi thử môn côn học','Bài kiểm tra thi thử môn côn học',1,2,1,'routine',NULL,NULL,'practice','2025-12-17 01:14:00','2025-12-30 00:54:00',1,70.00,1,1,'2025-12-16 17:54:53','2025-12-16 18:12:16');
/*!40000 ALTER TABLE `exams` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `feedback`
--

DROP TABLE IF EXISTS `feedback`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `feedback` (
  `feedback_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `feedback_type` enum('bug_report','feature_request','complaint','suggestion','praise') NOT NULL,
  `subject` varchar(200) NOT NULL,
  `content` text NOT NULL,
  `priority` enum('low','normal','high','urgent') NOT NULL,
  `feedback_status` enum('pending','in_review','resolved','rejected','implemented') NOT NULL,
  `assigned_to` int DEFAULT NULL,
  `resolution_notes` text,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `resolved_at` datetime DEFAULT NULL,
  PRIMARY KEY (`feedback_id`),
  KEY `assigned_to` (`assigned_to`),
  KEY `idx_feedback_status` (`feedback_status`),
  KEY `idx_feedback_type` (`feedback_type`),
  KEY `idx_feedback_user` (`user_id`),
  CONSTRAINT `feedback_ibfk_1` FOREIGN KEY (`assigned_to`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  CONSTRAINT `feedback_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `feedback`
--

LOCK TABLES `feedback` WRITE;
/*!40000 ALTER TABLE `feedback` DISABLE KEYS */;
/*!40000 ALTER TABLE `feedback` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `manual_evaluations`
--

DROP TABLE IF EXISTS `manual_evaluations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `manual_evaluations` (
  `evaluation_id` int NOT NULL AUTO_INCREMENT,
  `video_id` int NOT NULL,
  `instructor_id` int NOT NULL,
  `overall_score` decimal(5,2) NOT NULL,
  `technique_score` decimal(5,2) DEFAULT NULL,
  `posture_score` decimal(5,2) DEFAULT NULL,
  `spirit_score` decimal(5,2) DEFAULT NULL,
  `comments` text,
  `strengths` text,
  `improvements_needed` text,
  `is_passed` tinyint(1) DEFAULT NULL,
  `evaluation_method` varchar(20) NOT NULL DEFAULT 'manual',
  `evaluated_at` datetime NOT NULL,
  PRIMARY KEY (`evaluation_id`),
  KEY `idx_evaluations_date` (`evaluated_at`),
  KEY `idx_evaluations_instructor` (`instructor_id`),
  KEY `idx_evaluations_video` (`video_id`),
  CONSTRAINT `manual_evaluations_ibfk_1` FOREIGN KEY (`instructor_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `manual_evaluations_ibfk_2` FOREIGN KEY (`video_id`) REFERENCES `training_videos` (`video_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_evaluations_overall` CHECK (((`overall_score` >= 0) and (`overall_score` <= 100))),
  CONSTRAINT `chk_evaluations_posture` CHECK (((`posture_score` is null) or ((`posture_score` >= 0) and (`posture_score` <= 100)))),
  CONSTRAINT `chk_evaluations_spirit` CHECK (((`spirit_score` is null) or ((`spirit_score` >= 0) and (`spirit_score` <= 100)))),
  CONSTRAINT `chk_evaluations_technique` CHECK (((`technique_score` is null) or ((`technique_score` >= 0) and (`technique_score` <= 100))))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `manual_evaluations`
--

LOCK TABLES `manual_evaluations` WRITE;
/*!40000 ALTER TABLE `manual_evaluations` DISABLE KEYS */;
INSERT INTO `manual_evaluations` VALUES (1,3,2,80.00,50.00,20.00,10.00,'ok','ok','ok',1,'manual','2025-12-17 01:25:23');
/*!40000 ALTER TABLE `manual_evaluations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `martial_routines`
--

DROP TABLE IF EXISTS `martial_routines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `martial_routines` (
  `routine_id` int NOT NULL AUTO_INCREMENT,
  `routine_code` varchar(30) NOT NULL,
  `routine_name` varchar(100) NOT NULL,
  `description` text,
  `weapon_id` int NOT NULL,
  `level` enum('beginner','intermediate','advanced') NOT NULL,
  `difficulty_score` decimal(3,1) NOT NULL,
  `reference_video_url` varchar(500) DEFAULT NULL,
  `thumbnail_url` varchar(500) DEFAULT NULL,
  `duration_seconds` int NOT NULL,
  `total_moves` int NOT NULL,
  `instructor_id` int NOT NULL,
  `pass_threshold` decimal(5,2) NOT NULL,
  `is_published` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`routine_id`),
  UNIQUE KEY `routine_code` (`routine_code`),
  KEY `idx_routines_instructor` (`instructor_id`),
  KEY `idx_routines_level` (`level`),
  KEY `idx_routines_published` (`is_published`,`is_active`),
  KEY `idx_routines_weapon` (`weapon_id`),
  CONSTRAINT `martial_routines_ibfk_1` FOREIGN KEY (`instructor_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `martial_routines_ibfk_2` FOREIGN KEY (`weapon_id`) REFERENCES `weapons` (`weapon_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_routines_difficulty` CHECK (((`difficulty_score` >= 1.0) and (`difficulty_score` <= 10.0))),
  CONSTRAINT `chk_routines_duration` CHECK (((`duration_seconds` > 0) and (`duration_seconds` <= 3600))),
  CONSTRAINT `chk_routines_threshold` CHECK (((`pass_threshold` >= 0) and (`pass_threshold` <= 100))),
  CONSTRAINT `chk_routines_total_moves` CHECK ((`total_moves` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `martial_routines`
--

LOCK TABLES `martial_routines` WRITE;
/*!40000 ALTER TABLE `martial_routines` DISABLE KEYS */;
INSERT INTO `martial_routines` VALUES (1,'KL001','Côn thuật buổi 1','Côn thuật buổi 1',3,'beginner',1.0,'https://storage.railway.app/assembled-lunchbox-2edwaa/routines/ecbddda72ad84b14b9877a350e940ffb.mp4',NULL,22,100,2,70.00,1,1,'2025-12-16 15:50:51','2025-12-16 17:16:15');
/*!40000 ALTER TABLE `martial_routines` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `notification_id` int NOT NULL AUTO_INCREMENT,
  `recipient_id` int NOT NULL,
  `sender_id` int DEFAULT NULL,
  `notification_type` enum('assignment','evaluation','system','announcement','reminder') NOT NULL,
  `title` varchar(200) NOT NULL,
  `content` text NOT NULL,
  `related_entity_type` varchar(50) DEFAULT NULL,
  `related_entity_id` int DEFAULT NULL,
  `priority` enum('low','normal','high') NOT NULL,
  `is_read` tinyint(1) NOT NULL,
  `read_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `expires_at` datetime DEFAULT NULL,
  PRIMARY KEY (`notification_id`),
  KEY `sender_id` (`sender_id`),
  KEY `idx_notifications_created` (`created_at`),
  KEY `idx_notifications_recipient` (`recipient_id`,`is_read`),
  KEY `idx_notifications_type` (`notification_type`),
  CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`recipient_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `notifications_ibfk_2` FOREIGN KEY (`sender_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES (1,4,2,'assignment','Bài tập mới cho lớp','Lớp có bài tập mới với video hướng dẫn','assignment',2,'normal',0,NULL,'2025-12-16 16:19:56',NULL),(2,5,2,'assignment','Bài tập mới cho lớp','Lớp có bài tập mới với video hướng dẫn','assignment',2,'normal',0,NULL,'2025-12-16 16:19:56',NULL),(3,6,2,'assignment','Bài tập mới cho lớp','Lớp có bài tập mới với video hướng dẫn','assignment',2,'normal',0,NULL,'2025-12-16 16:19:56',NULL),(4,7,2,'assignment','Bài tập mới cho lớp','Lớp có bài tập mới với video hướng dẫn','assignment',2,'normal',0,NULL,'2025-12-16 16:19:56',NULL),(5,8,2,'assignment','Bài tập mới cho lớp','Lớp có bài tập mới với video hướng dẫn','assignment',2,'normal',0,NULL,'2025-12-16 16:19:56',NULL),(6,4,2,'evaluation','Giảng viên đã chấm điểm video của bạn','Video bài \"Côn thuật buổi 1\" đã được chấm điểm: 80/100','video',3,'normal',0,NULL,'2025-12-16 18:25:23',NULL);
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `role_id` int NOT NULL AUTO_INCREMENT,
  `role_name` varchar(50) NOT NULL,
  `role_code` varchar(20) NOT NULL,
  `description` text,
  `permissions` json DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`role_id`),
  UNIQUE KEY `role_code` (`role_code`),
  UNIQUE KEY `role_name` (`role_name`),
  KEY `idx_role_active` (`is_active`),
  CONSTRAINT `chk_roles_code` CHECK ((`role_code` in (_utf8mb4'STUDENT',_utf8mb4'INSTRUCTOR',_utf8mb4'ADMIN',_utf8mb4'MANAGER')))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'Student','STUDENT','Học viên tập luyện võ thuật','{\"can_upload_videos\": true, \"can_view_routines\": true}',1,'2025-12-16 15:49:31','2025-12-16 15:49:31'),(2,'Instructor','INSTRUCTOR','Huấn luyện viên dạy võ thuật','{\"can_evaluate\": true, \"can_manage_classes\": true, \"can_create_routines\": true}',1,'2025-12-16 15:49:31','2025-12-16 15:49:31'),(3,'Administrator','ADMIN','Quản trị viên hệ thống','{\"can_manage_users\": true, \"can_manage_system\": true}',1,'2025-12-16 15:49:31','2025-12-16 15:49:31'),(4,'Manager','MANAGER','Quản lý võ đường','{\"can_view_reports\": true, \"can_view_analytics\": true}',1,'2025-12-16 15:49:31','2025-12-16 15:49:31');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `training_history`
--

DROP TABLE IF EXISTS `training_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `training_history` (
  `history_id` int NOT NULL AUTO_INCREMENT,
  `student_id` int NOT NULL,
  `routine_id` int NOT NULL,
  `video_id` int DEFAULT NULL,
  `final_score` decimal(5,2) DEFAULT NULL,
  `evaluation_source` enum('instructor') NOT NULL DEFAULT 'instructor',
  `is_passed` tinyint(1) DEFAULT NULL,
  `attempt_number` int NOT NULL,
  `practice_duration_minutes` int DEFAULT NULL,
  `practiced_at` datetime NOT NULL,
  PRIMARY KEY (`history_id`),
  KEY `video_id` (`video_id`),
  KEY `idx_history_date` (`practiced_at`),
  KEY `idx_history_passed` (`is_passed`),
  KEY `idx_history_routine` (`routine_id`),
  KEY `idx_history_student` (`student_id`),
  CONSTRAINT `training_history_ibfk_1` FOREIGN KEY (`routine_id`) REFERENCES `martial_routines` (`routine_id`) ON DELETE RESTRICT,
  CONSTRAINT `training_history_ibfk_2` FOREIGN KEY (`student_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `training_history_ibfk_3` FOREIGN KEY (`video_id`) REFERENCES `training_videos` (`video_id`) ON DELETE SET NULL,
  CONSTRAINT `chk_history_attempt` CHECK ((`attempt_number` > 0)),
  CONSTRAINT `chk_history_final_score` CHECK (((`final_score` is null) or ((`final_score` >= 0) and (`final_score` <= 100))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `training_history`
--

LOCK TABLES `training_history` WRITE;
/*!40000 ALTER TABLE `training_history` DISABLE KEYS */;
/*!40000 ALTER TABLE `training_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `training_videos`
--

DROP TABLE IF EXISTS `training_videos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `training_videos` (
  `video_id` int NOT NULL AUTO_INCREMENT,
  `student_id` int NOT NULL,
  `routine_id` int NOT NULL,
  `assignment_id` int DEFAULT NULL,
  `video_url` varchar(500) NOT NULL,
  `thumbnail_url` varchar(500) DEFAULT NULL,
  `file_size_mb` decimal(10,2) DEFAULT NULL,
  `duration_seconds` int NOT NULL,
  `resolution` varchar(20) DEFAULT NULL,
  `detected_weapon` varchar(50) DEFAULT NULL,
  `weapon_match_status` enum('matched','mismatched','pending') DEFAULT NULL,
  `upload_status` enum('uploading','completed','failed') NOT NULL,
  `processing_status` enum('pending','processing','completed','failed') NOT NULL,
  `uploaded_at` datetime NOT NULL,
  `processed_at` datetime DEFAULT NULL,
  PRIMARY KEY (`video_id`),
  KEY `idx_videos_assignment` (`assignment_id`),
  KEY `idx_videos_routine` (`routine_id`),
  KEY `idx_videos_status` (`processing_status`),
  KEY `idx_videos_student` (`student_id`),
  KEY `idx_videos_uploaded` (`uploaded_at`),
  CONSTRAINT `training_videos_ibfk_1` FOREIGN KEY (`assignment_id`) REFERENCES `assignments` (`assignment_id`) ON DELETE SET NULL,
  CONSTRAINT `training_videos_ibfk_2` FOREIGN KEY (`routine_id`) REFERENCES `martial_routines` (`routine_id`) ON DELETE RESTRICT,
  CONSTRAINT `training_videos_ibfk_3` FOREIGN KEY (`student_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_videos_duration` CHECK ((`duration_seconds` > 0)),
  CONSTRAINT `chk_videos_file_size` CHECK (((`file_size_mb` is null) or (`file_size_mb` > 0)))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `training_videos`
--

LOCK TABLES `training_videos` WRITE;
/*!40000 ALTER TABLE `training_videos` DISABLE KEYS */;
INSERT INTO `training_videos` VALUES (1,4,1,1,'https://storage.railway.app/assembled-lunchbox-2edwaa/videos/98c7220e64064a248cb23e16da67012a.mp4','https://storage.railway.app/assembled-lunchbox-2edwaa/thumbnails/c8a001153dbf490ba131293fd05fafcb.jpg',3.48,22,'480x854',NULL,NULL,'completed','pending','2025-12-16 22:52:05',NULL),(2,4,1,1,'https://storage.railway.app/assembled-lunchbox-2edwaa/videos/eeaf4278016d4faabebc86a91e69eabd.mp4','https://storage.railway.app/assembled-lunchbox-2edwaa/thumbnails/f22f54daab834dc19704c183147c960c.jpg',3.48,22,'480x854',NULL,NULL,'completed','pending','2025-12-16 22:52:20',NULL),(3,4,1,NULL,'https://storage.railway.app/assembled-lunchbox-2edwaa/videos/4190c3a00eac4cdf88038394d23a2948.mp4','https://storage.railway.app/assembled-lunchbox-2edwaa/thumbnails/239688dcc2de4e6bbfd5c5d475471563.jpg',3.48,22,'480x854',NULL,NULL,'completed','pending','2025-12-17 01:14:41',NULL),(4,5,1,1,'https://storage.railway.app/assembled-lunchbox-2edwaa/videos/1cae362ce6ea4d5cb28ea7605aa9615c.mp4','https://storage.railway.app/assembled-lunchbox-2edwaa/thumbnails/dd665c1b11744374aaf330867b46a913.jpg',3.48,22,'480x854',NULL,NULL,'completed','pending','2025-12-17 10:14:43',NULL),(5,5,1,1,'https://storage.railway.app/assembled-lunchbox-2edwaa/videos/b02be21580a8451a9e2f4265911def22.mp4','https://storage.railway.app/assembled-lunchbox-2edwaa/thumbnails/b8397687952e41b1a93b1831b9dd4e6d.jpg',3.48,22,'480x854',NULL,NULL,'completed','pending','2025-12-17 10:14:46',NULL);
/*!40000 ALTER TABLE `training_videos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `email` varchar(100) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `gender` enum('male','female','other') DEFAULT NULL,
  `address` text,
  `avatar_url` varchar(500) DEFAULT NULL,
  `role_id` int NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `is_email_verified` tinyint(1) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `last_login_at` datetime DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `username` (`username`),
  KEY `idx_users_active` (`is_active`),
  KEY `idx_users_email` (`email`),
  KEY `idx_users_role` (`role_id`),
  CONSTRAINT `users_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `roles` (`role_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_users_password_length` CHECK ((char_length(`password_hash`) >= 60)),
  CONSTRAINT `chk_users_username_length` CHECK ((char_length(`username`) >= 3))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'admin','scrypt:32768:8:1$x6V0db0Jr7G6AXPC$9c2f1d545ad613e63eab64b4f77937be74f50ab74fcaec18ebd6f7250333d0a56e5ef034585c97df118c1f64c53fe008806b803e71e3fe3f0dee54967e723381','admin@example.com','Quản trị viên',NULL,NULL,NULL,NULL,NULL,3,1,1,'2025-12-16 15:49:32','2025-12-16 15:49:32',NULL),(2,'instructor1','scrypt:32768:8:1$ewXMqH1uqcIcVaZC$a0f7d8492968a6619b133fdc41a59f05aa8cafbae552cf17a31eb3bf3cd86d3bdf62b873bab5468cc8ab2ee20142a76006beb0006dabe3583189c09d56fb80f3','instructor@test.com','Huấn Luyện Viên Test','0912345678','2025-12-16','male','',NULL,2,1,1,'2025-12-16 15:49:32','2025-12-16 18:39:39','2025-12-16 22:50:00'),(3,'manager1','scrypt:32768:8:1$gwKzVgIsGkwW9jga$1e2195187075e5b9db588b7a8a931937e49716bc94343895af798558d934388374f6130ce488fe8dcf4f9e8f513b426fc5249bcff34179bf7956d323c21733e5','manager@test.com','Quản Lý Võ Đường Test','0923456789',NULL,NULL,NULL,NULL,4,1,1,'2025-12-16 15:49:33','2025-12-16 15:49:33',NULL),(4,'student1','scrypt:32768:8:1$ETfNz5URknLpkgFQ$1670241c585d1ae8647da9a0a9217cbe34f1386407f817c8f0d15807707d7ed5eb7bb3739c2a2ec64964142e16f1c86ba2be084ff911f1b551cdaeac502cc1fc','student1@test.com','Học Viên Test 1','0934567891',NULL,NULL,NULL,NULL,1,1,1,'2025-12-16 15:49:33','2025-12-16 15:49:33',NULL),(5,'student2','scrypt:32768:8:1$uXhwVOBoxeKTmnid$cd8fab5d128869d8022da5a29c920c9504850ee286978f49b1ae28a93adc08efcdd3e5eedca86d22b8c1c9e332f8968876813b08d839869aa8f9b541d4e049f5','student2@test.com','Học Viên Test 2','0934567892',NULL,NULL,NULL,NULL,1,1,1,'2025-12-16 15:49:33','2025-12-17 03:14:09','2025-12-17 10:14:09'),(6,'student3','scrypt:32768:8:1$oN3VszLvVK2YpcX6$5fe1a6c4de0b34bc5bcbb753683d1940e33688d3cccd6cb3d7aa71f04498571f9508278a211352f4d5be9f48e56300338e6a669de3ee3358e13898d868df4ace','student3@test.com','Học Viên Test 3','0934567893',NULL,NULL,NULL,NULL,1,1,1,'2025-12-16 15:49:33','2025-12-16 15:49:33',NULL),(7,'student4','scrypt:32768:8:1$m6S0GHqFyfvXRaZC$0e435fbc3989a221fb4e0dba88f552f5c3afa7abd725f9c7478adc7482a5d943a9a8f90e8ce4277585bfcf870ba2eb010305ab6985f7f8071ccc25cc2afe44e2','student4@test.com','Học Viên Test 4','0934567894',NULL,NULL,NULL,NULL,1,1,1,'2025-12-16 15:49:34','2025-12-16 15:49:34',NULL),(8,'student5','scrypt:32768:8:1$guKvQ4TMpM0s6CBO$d27e47b9cf373217e390cff13614d7062ac8133d426b686b729de8cc29f5a2568a493cce4cda61ce06f54939d654e3488ed6f74d965bc23623f1c1b80c57aa40','student5@test.com','Học Viên Test 5','0934567895',NULL,NULL,NULL,NULL,1,1,1,'2025-12-16 15:49:34','2025-12-16 15:49:34',NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `weapons`
--

DROP TABLE IF EXISTS `weapons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `weapons` (
  `weapon_id` int NOT NULL AUTO_INCREMENT,
  `weapon_name_vi` varchar(50) NOT NULL,
  `weapon_name_en` varchar(50) NOT NULL,
  `weapon_code` varchar(20) NOT NULL,
  `description` text,
  `image_url` varchar(500) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL,
  `display_order` int NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`weapon_id`),
  UNIQUE KEY `weapon_code` (`weapon_code`),
  UNIQUE KEY `weapon_name_en` (`weapon_name_en`),
  UNIQUE KEY `weapon_name_vi` (`weapon_name_vi`),
  KEY `idx_weapons_active` (`is_active`),
  KEY `idx_weapons_order` (`display_order`),
  CONSTRAINT `chk_weapons_code` CHECK ((`weapon_code` in (_utf8mb4'SWORD',_utf8mb4'SPEAR',_utf8mb4'STAFF',_utf8mb4'HALBERD')))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `weapons`
--

LOCK TABLES `weapons` WRITE;
/*!40000 ALTER TABLE `weapons` DISABLE KEYS */;
INSERT INTO `weapons` VALUES (1,'Kiếm','Sword','SWORD',NULL,NULL,1,1,'2025-12-16 15:49:32','2025-12-16 15:49:32'),(2,'Thương','Spear','SPEAR',NULL,NULL,1,2,'2025-12-16 15:49:32','2025-12-16 15:49:32'),(3,'Côn','Staff','STAFF',NULL,NULL,1,3,'2025-12-16 15:49:32','2025-12-16 15:49:32'),(4,'Kích','Halberd','HALBERD',NULL,NULL,1,4,'2025-12-16 15:49:32','2025-12-16 15:49:32');
/*!40000 ALTER TABLE `weapons` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-12-17 11:24:34
