-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Jan 23, 2026 at 09:28 AM
-- Server version: 8.0.30
-- PHP Version: 8.1.10

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `management_pengeluaran`
--

-- --------------------------------------------------------

--
-- Table structure for table `pengeluaran`
--

CREATE TABLE `pengeluaran` (
  `id_pengeluaran` int NOT NULL,
  `tanggal` date NOT NULL,
  `kategori` enum('Makan','Transport','Pendidikan','Hiburan','Kesehatan','Lainnya') NOT NULL,
  `keterangan` varchar(150) DEFAULT NULL,
  `jumlah` int NOT NULL,
  `metode_pembayaran` enum('Tunai','E-Wallet','Transfer') NOT NULL,
  `bukti` varchar(150) DEFAULT NULL,
  `tanggal_input` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `pengeluaran`
--

INSERT INTO `pengeluaran` (`id_pengeluaran`, `tanggal`, `kategori`, `keterangan`, `jumlah`, `metode_pembayaran`, `bukti`, `tanggal_input`) VALUES
(6, '2026-01-12', 'Transport', 'Bensin motor', 40000, 'Tunai', 'nota_transport_2.jpg', '2026-01-12'),
(7, '2026-01-15', 'Kesehatan', 'Beli obat', 20000, 'Tunai', '1769159398_Screenshot 2025-09-25 215341.png', '2026-01-15'),
(9, '2026-02-12', 'Kesehatan', 'sakit banget', 1000000, 'Transfer', '1769159384_ChatGPT Image Oct 20, 2025, 04_11_46 PM.png', '2026-01-23'),
(10, '2026-02-12', 'Makan', 'dcdac', 1002000, 'Tunai', '1769158655_66204.jpg', '2026-01-23'),
(11, '2026-03-29', 'Pendidikan', 'membeli buku', 15000, 'E-Wallet', '1769159435_Untitled Diagram.drawio.png', '2026-01-23');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `pengeluaran`
--
ALTER TABLE `pengeluaran`
  ADD PRIMARY KEY (`id_pengeluaran`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `pengeluaran`
--
ALTER TABLE `pengeluaran`
  MODIFY `id_pengeluaran` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
