-- SQL Server 2019+ Version of InventorySchema
-- Database: InventoryDb
-- Created: July 2026

-- Create Database (if not exists - use this for fresh setup)
-- IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = N'InventoryDb')
-- BEGIN
--     CREATE DATABASE InventoryDb;
-- END
-- GO

USE InventoryDb;
GO

-- =====================================================================
-- Categories Table
-- =====================================================================
CREATE TABLE dbo.Categories (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    Description NVARCHAR(500) NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);
GO

CREATE INDEX IX_Categories_Name ON dbo.Categories(Name);
GO

-- =====================================================================
-- Suppliers Table
-- =====================================================================
CREATE TABLE dbo.Suppliers (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    Phone NVARCHAR(50) NULL,
    Email NVARCHAR(200) NULL,
    GSTNumber NVARCHAR(50) NULL,
    Address NVARCHAR(500) NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    ModifiedDate DATETIME2 NULL
);
GO

CREATE INDEX IX_Suppliers_Name ON dbo.Suppliers(Name);
CREATE INDEX IX_Suppliers_Email ON dbo.Suppliers(Email);
GO

-- =====================================================================
-- Products Table
-- =====================================================================
CREATE TABLE dbo.Products (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    SKU NVARCHAR(100) NOT NULL UNIQUE,
    Barcode NVARCHAR(100) NULL,
    Name NVARCHAR(200) NOT NULL,
    Description NVARCHAR(500) NULL,
    CategoryId INT NOT NULL,
    SupplierId INT NOT NULL,
    UnitPrice DECIMAL(18,2) NOT NULL,
    CostPrice DECIMAL(18,2) NOT NULL,
    Quantity INT NOT NULL DEFAULT 0,
    MinimumStock INT NOT NULL DEFAULT 0,
    MaximumStock INT NOT NULL DEFAULT 1000,
    ReorderLevel INT NOT NULL DEFAULT 10,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedBy NVARCHAR(100) NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    ModifiedBy NVARCHAR(100) NULL,
    ModifiedDate DATETIME2 NULL,
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(Id) ON DELETE NO ACTION,
    CONSTRAINT FK_Products_Suppliers FOREIGN KEY (SupplierId) REFERENCES dbo.Suppliers(Id) ON DELETE NO ACTION,
    CONSTRAINT CK_Products_UnitPrice CHECK (UnitPrice > 0),
    CONSTRAINT CK_Products_CostPrice CHECK (CostPrice >= 0),
    CONSTRAINT CK_Products_Quantity CHECK (Quantity >= 0),
    CONSTRAINT CK_Products_MinimumStock CHECK (MinimumStock >= 0),
    CONSTRAINT CK_Products_MaximumStock CHECK (MaximumStock > 0)
);
GO

CREATE INDEX IX_Products_CategoryId ON dbo.Products(CategoryId);
CREATE INDEX IX_Products_SupplierId ON dbo.Products(SupplierId);
CREATE INDEX IX_Products_IsActive ON dbo.Products(IsActive);
CREATE INDEX IX_Products_SKU ON dbo.Products(SKU);
CREATE INDEX IX_Products_Category_Active ON dbo.Products(CategoryId, IsActive);
GO

-- =====================================================================
-- Inventory Transactions Table (Audit Trail)
-- =====================================================================
CREATE TABLE dbo.InventoryTransactions (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ProductId INT NOT NULL,
    TransactionType NVARCHAR(50) NOT NULL,
    Quantity INT NOT NULL,
    PreviousStock INT NOT NULL,
    CurrentStock INT NOT NULL,
    ReferenceNumber NVARCHAR(100) NULL,
    Remarks NVARCHAR(500) NULL,
    CreatedBy NVARCHAR(100) NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_InventoryTransactions_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(Id) ON DELETE CASCADE,
    CONSTRAINT CK_InventoryTransactions_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_InventoryTransactions_Type CHECK (TransactionType IN ('Purchase', 'Sale', 'Adjustment', 'Return', 'Damage'))
);
GO

CREATE INDEX IX_InventoryTransactions_ProductId ON dbo.InventoryTransactions(ProductId);
CREATE INDEX IX_InventoryTransactions_CreatedDate ON dbo.InventoryTransactions(CreatedDate);
CREATE INDEX IX_InventoryTransactions_TransactionType ON dbo.InventoryTransactions(TransactionType);
CREATE INDEX IX_InventoryTransactions_ProductId_CreatedDate ON dbo.InventoryTransactions(ProductId, CreatedDate);
GO

-- =====================================================================
-- Optional: Create Views for Common Queries
-- =====================================================================

-- View: Products with Low Stock
CREATE OR ALTER VIEW dbo.vw_LowStockProducts
AS
SELECT 
    p.Id,
    p.SKU,
    p.Name,
    p.Quantity AS CurrentStock,
    p.MinimumStock,
    p.ReorderLevel,
    p.MaximumStock,
    c.Name AS Category,
    s.Name AS Supplier,
    CASE 
        WHEN p.Quantity <= p.MinimumStock THEN 'CRITICAL'
        WHEN p.Quantity <= p.ReorderLevel THEN 'LOW'
        ELSE 'OK'
    END AS StockStatus
FROM dbo.Products p
INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
INNER JOIN dbo.Suppliers s ON p.SupplierId = s.Id
WHERE p.IsActive = 1 AND p.Quantity <= p.ReorderLevel;
GO

-- View: Product Summary with Category and Supplier
CREATE OR ALTER VIEW dbo.vw_ProductSummary
AS
SELECT 
    p.Id,
    p.SKU,
    p.Name,
    p.Description,
    p.UnitPrice,
    p.CostPrice,
    (p.UnitPrice - p.CostPrice) AS Margin,
    ((p.UnitPrice - p.CostPrice) / p.UnitPrice * 100) AS MarginPercentage,
    p.Quantity,
    p.MinimumStock,
    p.ReorderLevel,
    c.Name AS Category,
    s.Name AS Supplier,
    p.IsActive,
    p.CreatedDate,
    p.ModifiedDate
FROM dbo.Products p
INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
INNER JOIN dbo.Suppliers s ON p.SupplierId = s.Id;
GO

-- View: Transaction History Summary
CREATE OR ALTER VIEW dbo.vw_TransactionSummary
AS
SELECT 
    it.Id,
    p.SKU,
    p.Name,
    it.TransactionType,
    it.Quantity,
    it.PreviousStock,
    it.CurrentStock,
    it.ReferenceNumber,
    it.Remarks,
    it.CreatedBy,
    it.CreatedDate,
    s.Name AS Supplier,
    p.UnitPrice
FROM dbo.InventoryTransactions it
INNER JOIN dbo.Products p ON it.ProductId = p.Id
INNER JOIN dbo.Suppliers s ON p.SupplierId = s.Id;
GO

-- =====================================================================
-- Success Message
-- =====================================================================
PRINT 'Database schema created successfully!';
PRINT 'Tables created: Categories, Suppliers, Products, InventoryTransactions';
PRINT 'Views created: vw_LowStockProducts, vw_ProductSummary, vw_TransactionSummary';
GO
