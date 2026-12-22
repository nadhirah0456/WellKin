-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Dec 22, 2026 at 06:29 AM
-- Server version: 9.1.0
-- PHP Version: 8.3.14

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `wellkin`
--

-- --------------------------------------------------------

--
-- Table structure for table `access_member_records`
--

DROP TABLE IF EXISTS `access_member_records`;
CREATE TABLE IF NOT EXISTS `access_member_records` (
  `id` int NOT NULL AUTO_INCREMENT,
  `given_access_id` int NOT NULL,
  `owner_user_id` int NOT NULL,
  `approved_user_id` int DEFAULT NULL,
  `relationship` varchar(100) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `ic_number` varchar(12) NOT NULL,
  `age` int DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_given_access_member` (`given_access_id`),
  KEY `idx_access_member_owner` (`owner_user_id`),
  KEY `idx_access_member_approved_user` (`approved_user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `access_member_records`
--

INSERT INTO `access_member_records` (`id`, `given_access_id`, `owner_user_id`, `approved_user_id`, `relationship`, `name`, `ic_number`, `age`, `created_at`, `updated_at`) VALUES
(1, 5, 34, 35, 'Child no 2', 'Diyana Binti Rahimi', '981205123552', 28, '2026-08-16 18:29:12', '2026-08-16 18:30:13'),
(3, 7, 24, 43, 'Niece', '', '021231110878', NULL, '2026-08-17 10:47:13', '2026-08-17 10:47:13'),
(4, 6, 24, 44, 'Nephew 1', '', '010213115698', NULL, '2026-08-17 10:47:15', '2026-08-17 10:47:15'),
(5, 9, 24, 52, 'child no6', '', '031215025869', NULL, '2026-08-18 02:01:46', '2026-08-18 02:01:46');

-- --------------------------------------------------------

--
-- Table structure for table `appointments`
--

DROP TABLE IF EXISTS `appointments`;
CREATE TABLE IF NOT EXISTS `appointments` (
  `appointment_id` int NOT NULL AUTO_INCREMENT,
  `family_records_id` int NOT NULL,
  `disease_name` varchar(255) NOT NULL,
  `appointment_type` varchar(255) NOT NULL,
  `hospital` varchar(255) NOT NULL,
  `person_in_charge` varchar(255) NOT NULL,
  `appointment_time` time NOT NULL,
  `appointment_date` date NOT NULL,
  `caregiver_status` varchar(20) NOT NULL DEFAULT 'Pending',
  `caregiver_completed_at` datetime DEFAULT NULL,
  PRIMARY KEY (`appointment_id`),
  KEY `family_records_id` (`family_records_id`),
  KEY `disease_name` (`disease_name`(250))
) ENGINE=MyISAM AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `appointments`
--

INSERT INTO `appointments` (`appointment_id`, `family_records_id`, `disease_name`, `appointment_type`, `hospital`, `person_in_charge`, `appointment_time`, `appointment_date`, `caregiver_status`, `caregiver_completed_at`) VALUES
(18, 18, 'Diabetes', 'Topup meds', 'HRPZ II', 'Dr. Syahrul', '10:53:00', '2026-05-18', 'Completed', '2026-07-28 12:13:28'),
(19, 18, 'Diabetes', 'Regular Checkup', 'HRPZ II', 'Dr. Amin', '07:53:00', '2026-05-18', 'Completed', '2026-07-28 12:13:25'),
(20, 18, 'Diabetes', 'Take blood', 'HSNZ', 'Nurse Talia', '12:54:00', '2026-05-22', 'Completed', '2026-07-28 12:13:27'),
(21, 19, 'High Blood Pressure', 'Regular Checkup', 'HRPZ II', 'Dr. Azizul', '10:20:00', '2026-05-19', 'Pending', NULL),
(23, 14, 'High Blood Pressure', 'Reg Checkup', 'Salam Hospt.', 'Dr. Syamim', '03:00:00', '2026-05-20', 'Pending', NULL),
(25, 15, 'Hypertension', 'Checkup', 'HSNZ', 'Pharmacist', '17:02:00', '2026-07-27', 'Pending', NULL),
(26, 14, 'High Blood Pressure', 'Weekly Checkup', 'HRPZ', 'Dr. Amir', '09:47:00', '2026-07-27', 'Pending', NULL),
(27, 15, 'Hypertension', 'Xray', 'HRNZ', 'Dr. Amir', '14:15:00', '2026-07-28', 'Pending', NULL),
(28, 14, 'High Blood Pressure', 'Rehab', 'HSNZ', 'Dr Saiful', '17:00:00', '2026-08-16', 'Pending', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `caregivers`
--

DROP TABLE IF EXISTS `caregivers`;
CREATE TABLE IF NOT EXISTS `caregivers` (
  `caregiver_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `caregiver_code` varchar(20) NOT NULL,
  `ic_number` varchar(12) DEFAULT NULL,
  `name` varchar(100) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `speciality` varchar(255) NOT NULL,
  `languages` varchar(255) NOT NULL,
  `status` varchar(50) NOT NULL DEFAULT 'Available',
  `image_url` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`caregiver_id`),
  UNIQUE KEY `unique_caregiver_code` (`caregiver_code`),
  KEY `idx_caregiver_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `caregivers`
--

INSERT INTO `caregivers` (`caregiver_id`, `user_id`, `caregiver_code`, `ic_number`, `name`, `phone`, `email`, `speciality`, `languages`, `status`, `image_url`, `created_at`) VALUES
(1, 15, '001', '001214015646', 'Syaza Binti Saidi', '0198874231', 'intan@gmail.com', 'Diabetes', 'Malay, Tamil', 'On Duty', 'uploads/caregivers/caregiver_1_1787000922.jpg', '2026-08-17 21:07:55'),
(11, NULL, '002', '950516125647', 'Sam Binti Abdul', '0136485709', 'sam@gmail.com', 'Hypertension', 'Malay, Arab', 'On Duty', 'uploads/caregivers/caregiver_1787002468_3cc363a0.jpg', '2026-08-17 21:34:28'),
(12, NULL, '003', '911230112563', 'Salleh Bin Abu', '0134567852', 'salleh@gmail.com', 'Dementia', 'Malay, English', 'On Duty', 'uploads/caregivers/caregiver_1787003516_6ed46cf3.jpg', '2026-08-17 21:51:56'),
(13, NULL, '004', '030614112584', 'Ayumi Binti Rosol', '0135478925', 'yumi@gmail.com', 'Diabetes', 'Malay', 'On Duty', 'uploads/caregivers/caregiver_1787004082_bc688706.jpg', '2026-08-17 22:01:22'),
(14, NULL, '005', '931206041564', 'Liza Binti Yusri', '0186954325', 'liza@gmail.com', 'Stroke', 'Malay, English', 'On Duty', 'uploads/caregivers/caregiver_1787004207_59ba5faf.jpg', '2026-08-17 22:03:27');

-- --------------------------------------------------------

--
-- Table structure for table `caregiver_assignments`
--

DROP TABLE IF EXISTS `caregiver_assignments`;
CREATE TABLE IF NOT EXISTS `caregiver_assignments` (
  `assignment_id` int NOT NULL AUTO_INCREMENT,
  `caregiver_id` int NOT NULL,
  `family_records_id` int NOT NULL,
  `assigned_date` date NOT NULL,
  `end_date` date DEFAULT NULL,
  `assignment_status` varchar(50) NOT NULL DEFAULT 'Active',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`assignment_id`),
  UNIQUE KEY `unique_caregiver_family` (`caregiver_id`,`family_records_id`),
  KEY `idx_caregiver_id` (`caregiver_id`),
  KEY `idx_family_records_id` (`family_records_id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `caregiver_assignments`
--

INSERT INTO `caregiver_assignments` (`assignment_id`, `caregiver_id`, `family_records_id`, `assigned_date`, `end_date`, `assignment_status`, `created_at`) VALUES
(12, 11, 15, '2026-08-18', NULL, 'Active', '2026-08-17 21:35:05'),
(13, 11, 14, '2026-08-18', NULL, 'Active', '2026-08-17 21:35:05'),
(14, 1, 19, '2026-08-18', NULL, 'Active', '2026-08-17 21:50:33'),
(15, 1, 18, '2026-08-18', NULL, 'Active', '2026-08-17 21:50:33'),
(16, 12, 20, '2026-08-18', NULL, 'Active', '2026-08-17 21:52:09'),
(17, 13, 24, '2026-08-18', NULL, 'Active', '2026-08-17 22:01:50'),
(18, 13, 22, '2026-08-18', NULL, 'Active', '2026-08-17 22:01:50'),
(19, 13, 21, '2026-08-18', NULL, 'Active', '2026-08-17 22:01:50'),
(20, 14, 21, '2026-08-18', NULL, 'Active', '2026-08-18 01:49:38');

-- --------------------------------------------------------

--
-- Table structure for table `diseases`
--

DROP TABLE IF EXISTS `diseases`;
CREATE TABLE IF NOT EXISTS `diseases` (
  `id` int NOT NULL AUTO_INCREMENT,
  `family_records_id` int DEFAULT NULL,
  `disease` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=MyISAM AUTO_INCREMENT=37 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `diseases`
--

INSERT INTO `diseases` (`id`, `family_records_id`, `disease`) VALUES
(1, 1, 'Diabetes'),
(2, 1, 'Diabetes'),
(3, 1, 'Diabetes'),
(4, 1, 'Disease'),
(5, 1, 'Diabetes'),
(6, 1, 'Diabetes'),
(7, 18, 'Diabetes'),
(9, 19, 'High Blood Pressure'),
(10, 20, 'Diabetes'),
(11, 14, 'High Blood Pressure'),
(12, 15, 'Hypertension'),
(26, 21, 'Dementia'),
(27, 23, 'Heart Disease'),
(28, 24, 'Diabetes'),
(29, 17, 'High Blood Pressure'),
(30, 17, 'Dementia'),
(31, 26, 'Stroke'),
(32, 8, 'Heart Disease'),
(33, 16, 'Dementia'),
(34, 9, 'Hypertension'),
(35, 22, 'Diabetes'),
(36, 25, 'Stroke');

-- --------------------------------------------------------

--
-- Table structure for table `family_records`
--

DROP TABLE IF EXISTS `family_records`;
CREATE TABLE IF NOT EXISTS `family_records` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `relationship` varchar(50) DEFAULT NULL,
  `name` varchar(100) DEFAULT NULL,
  `ic_number` varchar(12) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `age` int DEFAULT NULL,
  `service` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_user_family` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `family_records`
--

INSERT INTO `family_records` (`id`, `user_id`, `relationship`, `name`, `ic_number`, `age`, `service`) VALUES
(8, 21, 'Dad', 'Halim Bin Abu', '770809113443', 49, 'Care at Home'),
(9, 21, 'Mom', 'Halimah Binti Salleh', '770716115666', 49, 'Care at Home'),
(14, 24, 'Dad', 'Bahanuddin Bin Abd Rahman', '590306115277', 67, 'Care at Home'),
(15, 24, 'Mom', 'Kamariah Bt Deraman', '690522115050', 57, 'Care at Home'),
(16, 25, 'Mom', 'Halimah Binti Haidar', '720718088988', 54, 'Care at Hospital'),
(17, 25, 'Dad', 'Bukhari Bin Rabi', '700917119087', 56, 'Care at Home'),
(18, 15, 'Dad', 'Salim Bin Omar', '610930116759', 65, 'Care at Home'),
(19, 26, 'Dad', 'Salem Bin Azhar', '570924118755', 69, 'Care at Home'),
(20, 26, 'Mom', 'Zaharatul Binti Zaradi', '601213115858', 66, 'Care at Hospital'),
(21, 28, 'Dad', 'Abdul Bin Ali', '561204116577', 68, 'Care at Home'),
(22, 28, 'Mom', 'Khadijah Binti Ramli', '600912115666', 62, 'Care at Hospital'),
(23, 29, 'Dad', 'Azmi Bin Yusri', '550919087877', 72, 'Care at Hospital'),
(24, 29, 'Mom', 'Azmiah Binti Yusof', '600917089942', 67, 'Care at Hospital'),
(25, 34, 'Dad', 'Rahimi Bin Hitam', '551214125447', 71, 'Care at Hospital'),
(26, 34, 'Uncle', 'Haikal Bin Hitam', '600508125677', 66, 'Care at Hospital');

-- --------------------------------------------------------

--
-- Table structure for table `given_access`
--

DROP TABLE IF EXISTS `given_access`;
CREATE TABLE IF NOT EXISTS `given_access` (
  `id` int NOT NULL AUTO_INCREMENT,
  `owner_user_id` int NOT NULL,
  `family_records_id` int NOT NULL,
  `relationship` varchar(100) NOT NULL,
  `ic_number` varchar(20) NOT NULL,
  `patient_name` varchar(150) NOT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `approved_user_id` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `approved_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=MyISAM AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `given_access`
--

INSERT INTO `given_access` (`id`, `owner_user_id`, `family_records_id`, `relationship`, `ic_number`, `patient_name`, `status`, `approved_user_id`, `created_at`, `approved_at`) VALUES
(6, 24, 14, 'Nephew 1', '010213115698', '', 'approved', 44, '2026-08-17 10:41:02', '2026-08-17 18:47:15'),
(5, 34, 25, 'Child no 2', '981205123552', '', 'approved', 35, '2026-08-16 18:28:45', '2026-08-17 02:29:12'),
(7, 24, 14, 'Niece', '021231110878', '', 'approved', 43, '2026-08-17 10:41:27', '2026-08-17 18:47:13'),
(8, 24, 14, 'child no 4', '031205114569', '', 'pending', NULL, '2026-08-18 01:59:35', NULL),
(9, 24, 14, 'child no6', '031215025869', '', 'approved', 52, '2026-08-18 02:00:58', '2026-08-18 10:01:46'),
(10, 24, 14, 'child no 5', '021015112366', '', 'pending', NULL, '2026-08-18 03:21:28', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `medication`
--

DROP TABLE IF EXISTS `medication`;
CREATE TABLE IF NOT EXISTS `medication` (
  `medication_id` int NOT NULL AUTO_INCREMENT,
  `family_records_id` int DEFAULT NULL,
  `disease_name` varchar(255) DEFAULT NULL,
  `medication_name` varchar(255) DEFAULT NULL,
  `per_intake` varchar(100) DEFAULT NULL,
  `meal_time` varchar(100) DEFAULT NULL,
  `medication_time` time DEFAULT NULL,
  `repeat_type` varchar(100) DEFAULT NULL,
  `caregiver_status` varchar(20) NOT NULL DEFAULT 'Pending',
  `caregiver_completed_date` date DEFAULT NULL,
  PRIMARY KEY (`medication_id`),
  KEY `family_records_id` (`family_records_id`),
  KEY `disease_name` (`disease_name`(250))
) ENGINE=MyISAM AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `medication`
--

INSERT INTO `medication` (`medication_id`, `family_records_id`, `disease_name`, `medication_name`, `per_intake`, `meal_time`, `medication_time`, `repeat_type`, `caregiver_status`, `caregiver_completed_date`) VALUES
(18, 18, 'Diabetes', 'Metformin', '1 Tablet', 'After Meal', '08:00:00', 'Tue', 'Completed', '2026-08-18'),
(19, 18, 'Diabetes', 'Panadol', '2 Tablet', 'After Meal', '07:50:00', 'Tue', 'Completed', '2026-08-18'),
(20, 18, 'Diabetes', 'Metformin ', '1 Tablet', 'After Meal', '10:51:00', 'Wed', 'Pending', NULL),
(21, 18, 'Diabetes', 'Vitamin B5', '3 Tablet', 'Before Meal', '12:00:00', 'Mon,Tue,Wed,Thu,Sun,Sat,Fri', 'Pending', NULL),
(22, 19, 'High Blood Pressure', 'Ramipril', '1 Tablet', 'Before/After Meal', '08:00:00', 'Mon,Wed', 'Pending', NULL),
(28, 14, 'High Blood Pressure', 'Doxazosin', '1 Tablet', 'Before/After Meal', '12:59:00', 'Wed', 'Pending', NULL),
(25, 20, 'Diabetes', 'Metformin', '1 Tablet', 'Before Meal', '10:00:00', 'Mon,Sun', 'Pending', NULL),
(26, 20, 'Diabetes', 'Repaglinide', '1/2 Tablet', 'Before/After Meal', '05:51:00', 'Tue', 'Pending', NULL),
(27, 20, 'Diabetes', 'Panadol', '2 Tablet', 'Before/After Meal', '02:00:00', 'Wed,Sat', 'Pending', NULL),
(29, 15, 'Hypertension', 'Amlodipine', '2 Tablet', 'After Meal', '11:01:00', 'Mon,Wed,Tue', 'Pending', NULL),
(30, 14, 'High Blood Pressure', 'Morphine', '1', 'After meals', '07:45:00', 'Every day', 'Pending', NULL),
(31, 18, 'Diabetes', 'Panadol', '2', 'After Meal', '18:04:00', 'Monday', 'Completed', '2026-07-28'),
(33, 14, 'High Blood Pressure', 'Panadol', '4 Tablet', 'After meals', '01:15:00', 'Monday', 'Completed', '2026-08-17'),
(32, 18, 'Diabetes', 'Panadol', '2', 'After Meal', '20:52:00', 'Everyday', 'Completed', '2026-10-15');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
CREATE TABLE IF NOT EXISTS `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) DEFAULT NULL,
  `ic_number` varchar(12) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `phone` varchar(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `role` enum('user','admin') NOT NULL DEFAULT 'user',
  PRIMARY KEY (`id`),
  UNIQUE KEY `ic_number` (`ic_number`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `phone` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `ic_number`, `phone`, `email`, `role`) VALUES
(15, 'Intan Binti Ramli', '990123114768', '0198874231', 'intan@gmail.com', 'user'),
(24, 'Irdina Nadhirah Binti Bahanuddin', '040409110456', '0197490096', 'nadhirah0456@gmail.com', 'user'),
(25, 'Rahman Bin Bukhari', '021221114333', '0125674432', 'Man@gmail.com', 'user'),
(26, 'Adam Idris Bin Salem', '960318111225', '0197673434', 'adam@gmail.com', 'user'),
(28, 'Shamsiah Binti Abdul', '971224117866', '0197664345', 'siah@gmail.com', 'user'),
(29, 'Azmi Bin Hamri', '890723086753', '0176895463', 'azmi@gmail.com', 'user'),
(30, 'admin', '111111111111', '0199870090', 'admin@gmail.com', 'admin'),
(34, 'Syafiq Bin Rahimi', '961203125697', '0169352332', 'fiq@gmail.com', 'user'),
(35, 'Diyana Binti Rahimi', '981205123552', '', '', 'user'),
(52, '', '031215025869', 'access_0312', 'access_031215025869@wellkin.local', 'user');

--
-- Constraints for dumped tables
--

--
-- Constraints for table `caregivers`
--
ALTER TABLE `caregivers`
  ADD CONSTRAINT `fk_caregiver_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `caregiver_assignments`
--
ALTER TABLE `caregiver_assignments`
  ADD CONSTRAINT `fk_assignment_caregiver` FOREIGN KEY (`caregiver_id`) REFERENCES `caregivers` (`caregiver_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_assignment_family_record` FOREIGN KEY (`family_records_id`) REFERENCES `family_records` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
