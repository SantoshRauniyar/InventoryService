-- =====================================================================
-- SQL Server Express Setup Script for Inventory Management Service
-- =====================================================================
-- This script creates the complete database schema and stored procedures
-- for the Inventory Management Microservice on SQL Server Express
--
-- Prerequisites: SQL Server Express must be running
-- Execution: Run in SQL Server Management Studio as Administrator
--
-- Steps:
-- 1. Open SQL Server Management Studio
-- 2. Connect to: localhost\SQLEXPRESS (Windows Authentication)
-- 3. Open this file
-- 4. Execute (F5) or right-click and "Execute"
--
-- =====================================================================

-- Step 1: Create Database
-- Uncomment below if creating for the first time
-- IF EXISTS (SELECT * FROM sys.databases WHERE name = N'InventoryDb')
-- BEGIN
--     ALTER DATABASE InventoryDb SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
--     DROP DATABASE InventoryDb;
-- END
-- GO

-- CREATE DATABASE InventoryDb;
-- GO

-- If database already exists, use it
USE InventoryDb;
GO

-- Step 2: Set SQL Server Options
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_PADDING ON;
GO

PRINT '========================================';
PRINT 'Inventory Management Service - SQL Setup';
PRINT '========================================';
PRINT '';
PRINT 'Step 1: Creating Tables...';
PRINT '';
GO

-- Drop existing tables if they exist (for fresh setup)
-- Uncomment if doing a complete rebuild
-- IF EXISTS (SELECT * FROM sys.tables WHERE name = 'InventoryTransactions')
--     DROP TABLE dbo.InventoryTransactions;
-- IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Products')
--     DROP TABLE dbo.Products;
-- IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Categories')
--     DROP TABLE dbo.Categories;
-- IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Suppliers')
--     DROP TABLE dbo.Suppliers;
-- GO

-- =====================================================================
-- Categories Table
-- =====================================================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Categories')
BEGIN
    CREATE TABLE dbo.Categories (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        Name NVARCHAR(200) NOT NULL,
        Description NVARCHAR(500) NULL,
        CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE()
    );
    
    CREATE INDEX IX_Categories_Name ON dbo.Categories(Name);
    PRINT '  [OK] Categories table created';
END
ELSE
    PRINT '  [SKIP] Categories table already exists';
GO

-- =====================================================================
-- Suppliers Table
-- =====================================================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Suppliers')
BEGIN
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
    
    CREATE INDEX IX_Suppliers_Name ON dbo.Suppliers(Name);
    CREATE INDEX IX_Suppliers_Email ON dbo.Suppliers(Email);
    PRINT '  [OK] Suppliers table created';
END
ELSE
    PRINT '  [SKIP] Suppliers table already exists';
GO

-- =====================================================================
-- Products Table
-- =====================================================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Products')
BEGIN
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
    
    CREATE INDEX IX_Products_CategoryId ON dbo.Products(CategoryId);
    CREATE INDEX IX_Products_SupplierId ON dbo.Products(SupplierId);
    CREATE INDEX IX_Products_IsActive ON dbo.Products(IsActive);
    CREATE INDEX IX_Products_SKU ON dbo.Products(SKU);
    CREATE INDEX IX_Products_Category_Active ON dbo.Products(CategoryId, IsActive);
    PRINT '  [OK] Products table created';
END
ELSE
    PRINT '  [SKIP] Products table already exists';
GO

-- =====================================================================
-- Inventory Transactions Table (Audit Trail)
-- =====================================================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'InventoryTransactions')
BEGIN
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
    
    CREATE INDEX IX_InventoryTransactions_ProductId ON dbo.InventoryTransactions(ProductId);
    CREATE INDEX IX_InventoryTransactions_CreatedDate ON dbo.InventoryTransactions(CreatedDate);
    CREATE INDEX IX_InventoryTransactions_TransactionType ON dbo.InventoryTransactions(TransactionType);
    CREATE INDEX IX_InventoryTransactions_ProductId_CreatedDate ON dbo.InventoryTransactions(ProductId, CreatedDate);
    PRINT '  [OK] InventoryTransactions table created';
END
ELSE
    PRINT '  [SKIP] InventoryTransactions table already exists';
GO

PRINT '';
PRINT 'Step 2: Creating Views...';
PRINT '';
GO

-- =====================================================================
-- Views for Common Queries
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
PRINT '  [OK] vw_LowStockProducts view created';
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
PRINT '  [OK] vw_ProductSummary view created';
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
PRINT '  [OK] vw_TransactionSummary view created';
GO

PRINT '';
PRINT 'Step 3: Creating Stored Procedures...';
PRINT '';
GO

-- =====================================================================
-- Advanced Inventory Management Stored Procedures
-- =====================================================================

-- Procedure: Record Inventory Transaction with Stock Update
CREATE OR ALTER PROCEDURE sp_Inventory_RecordTransaction
    @ProductId INT,
    @TransactionType NVARCHAR(50),
    @Quantity INT,
    @ReferenceNumber NVARCHAR(100) = NULL,
    @Remarks NVARCHAR(500) = NULL,
    @CreatedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Validate transaction type
        IF @TransactionType NOT IN ('Purchase', 'Sale', 'Adjustment', 'Return', 'Damage')
        BEGIN
            SELECT CAST(0 AS BIT) Success, 'Invalid transaction type.' Message;
            ROLLBACK TRANSACTION;
            RETURN;
        END;
        
        -- Get current product stock
        DECLARE @CurrentQuantity INT;
        DECLARE @PreviousStock INT;
        
        SELECT @CurrentQuantity = Quantity FROM dbo.Products WHERE Id = @ProductId;
        
        IF @CurrentQuantity IS NULL
        BEGIN
            SELECT CAST(0 AS BIT) Success, 'Product not found.' Message;
            ROLLBACK TRANSACTION;
            RETURN;
        END;
        
        SET @PreviousStock = @CurrentQuantity;
        
        -- Calculate new quantity
        DECLARE @NewQuantity INT = @CurrentQuantity;
        DECLARE @QuantityChange INT = 0;
        
        IF @TransactionType IN ('Purchase', 'Return')
            SET @QuantityChange = @Quantity;
        ELSE IF @TransactionType IN ('Sale', 'Damage')
            SET @QuantityChange = -@Quantity;
        ELSE IF @TransactionType = 'Adjustment'
            SET @QuantityChange = @Quantity;
        
        SET @NewQuantity = @CurrentQuantity + @QuantityChange;
        
        -- Validate sufficient stock for sale
        IF @TransactionType = 'Sale' AND @NewQuantity < 0
        BEGIN
            SELECT CAST(0 AS BIT) Success, 'Insufficient stock for sale.' Message;
            ROLLBACK TRANSACTION;
            RETURN;
        END;
        
        -- Update product quantity
        UPDATE dbo.Products 
        SET Quantity = @NewQuantity, 
            ModifiedDate = GETUTCDATE()
        WHERE Id = @ProductId;
        
        -- Record transaction
        INSERT INTO dbo.InventoryTransactions 
        (ProductId, TransactionType, Quantity, PreviousStock, CurrentStock, ReferenceNumber, Remarks, CreatedBy, CreatedDate)
        VALUES 
        (@ProductId, @TransactionType, ABS(@QuantityChange), @PreviousStock, @NewQuantity, @ReferenceNumber, @Remarks, @CreatedBy, GETUTCDATE());
        
        SELECT CAST(1 AS BIT) Success, 'Transaction recorded successfully.' Message;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO
PRINT '  [OK] sp_Inventory_RecordTransaction procedure created';
GO

-- Procedure: Get Low Stock Products
CREATE OR ALTER PROCEDURE sp_Product_GetLowStock
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        SELECT 
            p.Id, p.SKU, p.Name, p.Quantity, p.MinimumStock, p.ReorderLevel, p.MaximumStock,
            c.Name AS Category, s.Name AS Supplier
        FROM dbo.Products p
        INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
        INNER JOIN dbo.Suppliers s ON p.SupplierId = s.Id
        WHERE p.IsActive = 1 AND p.Quantity <= p.ReorderLevel
        ORDER BY p.Quantity ASC;
    END TRY
    BEGIN CATCH
        SELECT 'ERROR' AS Status, ERROR_MESSAGE() AS Message;
    END CATCH
END;
GO
PRINT '  [OK] sp_Product_GetLowStock procedure created';
GO

-- Procedure: Get Inventory Valuation Report
CREATE OR ALTER PROCEDURE sp_Inventory_GetValuation
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        SELECT 
            p.Id, p.SKU, p.Name,
            p.Quantity, p.CostPrice,
            (p.Quantity * p.CostPrice) AS TotalValue,
            c.Name AS Category, s.Name AS Supplier
        FROM dbo.Products p
        INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
        INNER JOIN dbo.Suppliers s ON p.SupplierId = s.Id
        WHERE p.IsActive = 1 AND p.Quantity > 0
        ORDER BY (p.Quantity * p.CostPrice) DESC;
    END TRY
    BEGIN CATCH
        SELECT 'ERROR' AS Status, ERROR_MESSAGE() AS Message;
    END CATCH
END;
GO
PRINT '  [OK] sp_Inventory_GetValuation procedure created';
GO

PRINT '';
PRINT '========================================';
PRINT 'Setup Complete!';
PRINT '========================================';
PRINT '';
PRINT 'Database: InventoryDb';
PRINT 'Tables: 4 (Categories, Suppliers, Products, InventoryTransactions)';
PRINT 'Views: 3 (vw_LowStockProducts, vw_ProductSummary, vw_TransactionSummary)';
PRINT 'Stored Procedures: 3+ (Inventory Management)';
PRINT '';
PRINT 'Ready to use with API!';
PRINT 'Connection String: Server=localhost\SQLEXPRESS;Database=InventoryDb;Integrated Security=True;TrustServerCertificate=True;';
PRINT '';
GO
