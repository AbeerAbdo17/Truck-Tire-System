-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 23, 2025 at 06:30 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `tire_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `company`
--

CREATE TABLE `company` (
  `id` int(11) NOT NULL,
  `name` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `location` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `phone` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `company`
--

INSERT INTO `company` (`id`, `name`, `location`, `phone`) VALUES
(1, 'Kian SoftWare Solutions', 'PosrtSudan,Sudan', '0912300000');

-- --------------------------------------------------------

--
-- Table structure for table `driver`
--

CREATE TABLE `driver` (
  `id` int(11) NOT NULL,
  `driver_no` varchar(50) DEFAULT NULL,
  `name` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

--
-- Dumping data for table `driver`
--

INSERT INTO `driver` (`id`, `driver_no`, `name`) VALUES
(1, '0912600012', 'علي'),
(2, '1213', 'محمد');

-- --------------------------------------------------------

--
-- Table structure for table `purchase`
--

CREATE TABLE `purchase` (
  `id` int(11) NOT NULL,
  `purchase_date` date DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `total_price` decimal(10,2) DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

--
-- Dumping data for table `purchase`
--

INSERT INTO `purchase` (`id`, `purchase_date`, `notes`, `total_price`) VALUES
(1, '2025-11-16', '', 144000.00),
(2, '2025-11-16', '', 11110000.00),
(3, '2025-11-16', '', 36521000.00),
(4, '2025-11-17', '', 0.00),
(5, '2025-11-17', '', 2160000.00),
(6, '2025-11-17', '', 0.00),
(7, '2025-11-17', '', 0.00),
(8, '2025-11-17', '', 0.00),
(9, '2025-11-17', '', 144000.00),
(10, '2025-11-17', '', 12000.00),
(11, '2025-11-18', '', 48000.00),
(12, '2025-11-18', '', 1111000.00),
(13, '2025-11-18', '', 580000.00),
(14, '2025-11-18', '', 1520.00);

-- --------------------------------------------------------

--
-- Table structure for table `purchase_item`
--

CREATE TABLE `purchase_item` (
  `id` int(11) NOT NULL,
  `purchase_id` int(11) DEFAULT NULL,
  `tire_id` int(11) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `unit_price` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

--
-- Dumping data for table `purchase_item`
--

INSERT INTO `purchase_item` (`id`, `purchase_id`, `tire_id`, `quantity`, `unit_price`) VALUES
(1, 1, 1, 12, 12000.00),
(2, 2, 1, 10, 1111000.00),
(3, 3, 1, 150, 150000.00),
(4, 3, 1, 11, 1111000.00),
(5, 3, 2, 10, 180000.00),
(6, 5, 2, 12, 180000.00),
(7, 9, 4, 12, 12000.00),
(8, 10, 4, 1, 12000.00),
(9, 11, 4, 4, 12000.00),
(10, 12, 1, 1, 1111000.00),
(11, 13, 4, 10, 58000.00),
(12, 14, 5, 1, 1520.00);

-- --------------------------------------------------------

--
-- Table structure for table `tire`
--

CREATE TABLE `tire` (
  `id` int(11) NOT NULL,
  `type_name` varchar(100) DEFAULT NULL,
  `manufacturer` varchar(100) DEFAULT NULL,
  `industry_type` varchar(50) DEFAULT NULL,
  `status` enum('جديد','مستعمل') DEFAULT 'جديد',
  `manufacture_date` date DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `qnt` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

--
-- Dumping data for table `tire`
--

INSERT INTO `tire` (`id`, `type_name`, `manufacturer`, `industry_type`, `status`, `manufacture_date`, `price`, `qnt`) VALUES
(1, 'pu1544', 'yokohoma', NULL, 'جديد', NULL, 1111000.00, 176),
(2, 'pgf22', 'yokohoma', 'vvsv', 'جديد', NULL, 180000.00, 20),
(3, 'puio487', 'honda', NULL, 'جديد', NULL, 15000.00, 0),
(4, 'ti 16', 'leuo', NULL, 'جديد', NULL, 58000.00, 25),
(5, 'tit 87', 'heluxi', NULL, 'جديد', NULL, 1520.00, 0);

-- --------------------------------------------------------

--
-- Table structure for table `tire_change`
--

CREATE TABLE `tire_change` (
  `id` int(11) NOT NULL,
  `tire_id` int(11) DEFAULT NULL,
  `truck_plate` varchar(50) DEFAULT NULL,
  `trailer_plate` varchar(50) DEFAULT NULL,
  `driver_id` int(11) DEFAULT NULL,
  `change_date` date DEFAULT NULL,
  `current_odometer` int(11) DEFAULT NULL,
  `locations` text DEFAULT NULL,
  `action` enum('تركيب','إزالة','استبدال') DEFAULT 'تركيب',
  `notes` text DEFAULT NULL,
  `serial_no` varchar(250) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

--
-- Dumping data for table `tire_change`
--

INSERT INTO `tire_change` (`id`, `tire_id`, `truck_plate`, `trailer_plate`, `driver_id`, `change_date`, `current_odometer`, `locations`, `action`, `notes`, `serial_no`) VALUES
(31, 1, 'ا ب ت 1234', NULL, 1, '2025-11-17', 58, 'الجزء الايسر امامي', 'تركيب', '', '11111'),
(32, 1, 'ا ب ت 1234', NULL, 1, '2025-11-17', 58, 'الجزء الايمن خلفي', 'تركيب', '', '22222'),
(33, 3, NULL, 'بي', 1, '2025-11-17', 58000, 'الجزء الايسر امامي', 'تركيب', '', '4545'),
(34, 2, 'ا ب ت 1234', NULL, 1, '2025-11-18', 12, 'الجزء الايمن خلفي', 'تركيب', '', '111'),
(35, 1, 'ا ب ت 1234', NULL, 1, '2025-11-18', 12, 'الجزء الايسر امامي', 'تركيب', '', '111'),
(36, 1, 'ا ب ت 1234', NULL, 1, '2025-11-18', 12, 'الجزء الايسر امامي', 'تركيب', '', '111'),
(37, 4, 'ا ب ت 1234', NULL, 1, '2025-11-18', 26000, 'الجزء الايسر امامي', 'تركيب', '', '123'),
(38, 1, 'ا ب ت 1234', NULL, 1, '2025-11-18', 852, 'الجزء الايسر امامي', 'تركيب', '', '15879'),
(39, 4, 'ا ب ت 1234', NULL, 1, '2025-11-18', 147, 'الجزء الايسر امامي', 'تركيب', '', '124'),
(40, 1, 'ا ب ت 1234', NULL, 1, '2025-11-18', 15, 'الجزء الايسر امامي', 'تركيب', '', '152'),
(41, 2, 'ا ب ت 1234', NULL, 1, '2025-11-18', 1231, 'الجزء الايسر امامي', 'تركيب', '', '1333'),
(42, 1, 'ا ب ت 1234', NULL, 1, '2025-11-18', 52, 'الجزء الايمن خلفي', 'تركيب', '', '123'),
(43, 1, 'ا ب ت 1234', NULL, 1, '2025-11-18', 258, 'الجزء الايمن خلفي', 'تركيب', '', '152'),
(44, 1, NULL, 'ترل 2 480', 2, '2025-11-18', 1580, 'الجزء الايمن امام', 'تركيب', '', '1598'),
(45, 5, 'ه ع غ 41234', NULL, 2, '2025-11-18', 230, 'الجزء الايسر امامي', 'تركيب', '', '1520'),
(46, 1, 'ع ه غ 1617', 'ت ر ل 1 3 6', 1, '2025-11-18', 5000, 'الجزء الايسر امامي', 'تركيب', '', '787878'),
(47, 2, 'ع ه غ 1617', 'ت ر ل 1 3 6', 1, '2025-11-18', 5000, 'الجزء الايمن خلفي', 'تركيب', '', '7788888'),
(48, 3, 'ع ه غ 1617', 'ت ر ل 1 3 6', 1, '2025-11-18', 5000, 'الجزء الايسر امامي', 'تركيب', '', '4555'),
(49, 1, 'ا ب ت 1234', NULL, 1, '2025-11-18', 45666, 'الجزء الايسر امامي', 'تركيب', '', '7777777'),
(50, 1, 'ا ب ت 1234', NULL, 1, '2025-11-23', 20000, 'الجزء الايسر امامي', 'تركيب', '', '121211'),
(51, 5, 'ا ب ت 1234', NULL, 1, '2025-11-23', 20000, 'الجزء الايمن خلفي', 'تركيب', '', '548844');

-- --------------------------------------------------------

--
-- Table structure for table `tire_locations`
--

CREATE TABLE `tire_locations` (
  `id` int(11) NOT NULL,
  `part` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `location_name` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `tire_locations`
--

INSERT INTO `tire_locations` (`id`, `part`, `location_name`) VALUES
(1, 'truck', 'الجزء الايمن امامي'),
(2, 'trailer1', 'الجزء الايمن امامي'),
(3, 'truck', 'الجزء الايمن خلفي'),
(4, 'trailer1', 'الجزء الايمن خلفي'),
(5, 'truck', 'الجزء الايسر امامي'),
(6, 'trailer1', 'الجزء الايسر امامي'),
(7, 'trailer2', 'الجزء الايمن امام');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `password`) VALUES
(1, '1', '123');

-- --------------------------------------------------------

--
-- Table structure for table `vehicle`
--

CREATE TABLE `vehicle` (
  `id` int(11) NOT NULL,
  `truck_plate` varchar(50) DEFAULT NULL,
  `trailer1_plate` varchar(50) DEFAULT NULL,
  `trailer2_plate` varchar(50) DEFAULT NULL,
  `name` varchar(100) DEFAULT NULL,
  `current_odometer` int(11) DEFAULT 0,
  `driver_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

--
-- Dumping data for table `vehicle`
--

INSERT INTO `vehicle` (`id`, `truck_plate`, `trailer1_plate`, `trailer2_plate`, `name`, `current_odometer`, `driver_id`) VALUES
(1, 'ب ح ر 1413658', NULL, NULL, 'daf1010', 1200, 1),
(2, 'ا ب ت 1234', 'ع ه خ 7679 ', NULL, 'مارسيدس', 20000, 1),
(4, 'ع ه غ 1617', 'ت ر ل 1 3 6', 'ت ر ل 2 4 6', 'ليو', 5000, 1);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `company`
--
ALTER TABLE `company`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `driver`
--
ALTER TABLE `driver`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `purchase`
--
ALTER TABLE `purchase`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `purchase_item`
--
ALTER TABLE `purchase_item`
  ADD PRIMARY KEY (`id`),
  ADD KEY `purchase_id` (`purchase_id`),
  ADD KEY `tire_id` (`tire_id`);

--
-- Indexes for table `tire`
--
ALTER TABLE `tire`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `tire_change`
--
ALTER TABLE `tire_change`
  ADD PRIMARY KEY (`id`),
  ADD KEY `tire_id` (`tire_id`),
  ADD KEY `driver_id` (`driver_id`);

--
-- Indexes for table `tire_locations`
--
ALTER TABLE `tire_locations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indexes for table `vehicle`
--
ALTER TABLE `vehicle`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `truck_plate` (`truck_plate`),
  ADD KEY `driver_id` (`driver_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `company`
--
ALTER TABLE `company`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `driver`
--
ALTER TABLE `driver`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `purchase`
--
ALTER TABLE `purchase`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `purchase_item`
--
ALTER TABLE `purchase_item`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `tire`
--
ALTER TABLE `tire`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `tire_change`
--
ALTER TABLE `tire_change`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=52;

--
-- AUTO_INCREMENT for table `tire_locations`
--
ALTER TABLE `tire_locations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `vehicle`
--
ALTER TABLE `vehicle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `purchase_item`
--
ALTER TABLE `purchase_item`
  ADD CONSTRAINT `purchase_item_ibfk_1` FOREIGN KEY (`purchase_id`) REFERENCES `purchase` (`id`),
  ADD CONSTRAINT `purchase_item_ibfk_2` FOREIGN KEY (`tire_id`) REFERENCES `tire` (`id`);

--
-- Constraints for table `tire_change`
--
ALTER TABLE `tire_change`
  ADD CONSTRAINT `tire_change_ibfk_1` FOREIGN KEY (`tire_id`) REFERENCES `tire` (`id`),
  ADD CONSTRAINT `tire_change_ibfk_2` FOREIGN KEY (`driver_id`) REFERENCES `driver` (`id`);

--
-- Constraints for table `vehicle`
--
ALTER TABLE `vehicle`
  ADD CONSTRAINT `vehicle_ibfk_1` FOREIGN KEY (`driver_id`) REFERENCES `driver` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
