-- MySQL-compatible version of InventorySchema.sql
-- Uses utf8mb4 charset and InnoDB engine

CREATE DATABASE IF NOT EXISTS InventoryDb
  DEFAULT CHARACTER SET = utf8mb4
  DEFAULT COLLATE = utf8mb4_unicode_ci;
USE InventoryDb;

CREATE TABLE IF NOT EXISTS `Categories` (
  `Id` INT NOT NULL AUTO_INCREMENT,
  `Name` VARCHAR(200) NOT NULL,
  `Description` VARCHAR(500) DEFAULT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Suppliers` (
  `Id` INT NOT NULL AUTO_INCREMENT,
  `Name` VARCHAR(200) NOT NULL,
  `Phone` VARCHAR(50) DEFAULT NULL,
  `Email` VARCHAR(200) DEFAULT NULL,
  `GSTNumber` VARCHAR(50) DEFAULT NULL,
  `Address` VARCHAR(500) DEFAULT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Products` (
  `Id` INT NOT NULL AUTO_INCREMENT,
  `SKU` VARCHAR(100) NOT NULL,
  `Barcode` VARCHAR(100) DEFAULT NULL,
  `Name` VARCHAR(200) NOT NULL,
  `Description` VARCHAR(500) DEFAULT NULL,
  `CategoryId` INT NOT NULL,
  `SupplierId` INT NOT NULL,
  `UnitPrice` DECIMAL(18,2) NOT NULL,
  `CostPrice` DECIMAL(18,2) NOT NULL,
  `Quantity` INT NOT NULL DEFAULT 0,
  `MinimumStock` INT NOT NULL DEFAULT 0,
  `MaximumStock` INT NOT NULL DEFAULT 1000,
  `ReorderLevel` INT NOT NULL DEFAULT 10,
  `IsActive` TINYINT(1) NOT NULL DEFAULT 1,
  `CreatedBy` VARCHAR(100) DEFAULT NULL,
  `CreatedDate` DATETIME NOT NULL DEFAULT (UTC_TIMESTAMP()),
  `ModifiedBy` VARCHAR(100) DEFAULT NULL,
  `ModifiedDate` DATETIME DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UQ_Products_SKU` (`SKU`),
  KEY `IX_Products_CategoryId` (`CategoryId`),
  KEY `IX_Products_SupplierId` (`SupplierId`),
  CONSTRAINT `FK_Products_Categories` FOREIGN KEY (`CategoryId`) REFERENCES `Categories`(`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `FK_Products_Suppliers` FOREIGN KEY (`SupplierId`) REFERENCES `Suppliers`(`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `InventoryTransactions` (
  `Id` INT NOT NULL AUTO_INCREMENT,
  `ProductId` INT NOT NULL,
  `TransactionType` VARCHAR(50) NOT NULL,
  `Quantity` INT NOT NULL,
  `PreviousStock` INT NOT NULL,
  `CurrentStock` INT NOT NULL,
  `ReferenceNumber` VARCHAR(100) DEFAULT NULL,
  `Remarks` VARCHAR(500) DEFAULT NULL,
  `CreatedBy` VARCHAR(100) DEFAULT NULL,
  `CreatedDate` DATETIME NOT NULL DEFAULT (UTC_TIMESTAMP()),
  PRIMARY KEY (`Id`),
  KEY `IX_InventoryTransactions_ProductId` (`ProductId`),
  CONSTRAINT `FK_InventoryTransactions_Products` FOREIGN KEY (`ProductId`) REFERENCES `Products`(`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
