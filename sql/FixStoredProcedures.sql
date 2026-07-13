-- Clean Stored Procedures Script for Inventory Management
-- Execute with: sqlcmd -S localhost\SQLEXPRESS -E -i FixStoredProcedures.sql

USE InventoryDb;
GO

PRINT 'Cleaning up existing procedures...';
GO

-- Drop all existing procedures to start fresh
DROP PROCEDURE IF EXISTS sp_Product_GetAll;
DROP PROCEDURE IF EXISTS sp_Product_GetById;
DROP PROCEDURE IF EXISTS sp_Product_GetBySKU;
DROP PROCEDURE IF EXISTS sp_Product_GetByCategoryId;
DROP PROCEDURE IF EXISTS sp_Product_Search;
DROP PROCEDURE IF EXISTS sp_Product_Create;
DROP PROCEDURE IF EXISTS sp_Product_Update;
DROP PROCEDURE IF EXISTS sp_Product_Delete;
DROP PROCEDURE IF EXISTS sp_Product_GetLowStock;
DROP PROCEDURE IF EXISTS sp_Category_GetAll;
DROP PROCEDURE IF EXISTS sp_Category_GetById;
DROP PROCEDURE IF EXISTS sp_Category_Create;
DROP PROCEDURE IF EXISTS sp_Category_Update;
DROP PROCEDURE IF EXISTS sp_Category_Delete;
DROP PROCEDURE IF EXISTS sp_Supplier_GetAll;
DROP PROCEDURE IF EXISTS sp_Supplier_GetById;
DROP PROCEDURE IF EXISTS sp_Supplier_Create;
DROP PROCEDURE IF EXISTS sp_Supplier_Update;
DROP PROCEDURE IF EXISTS sp_Supplier_Delete;
DROP PROCEDURE IF EXISTS sp_Inventory_RecordTransaction;
DROP PROCEDURE IF EXISTS sp_Inventory_GetHistory;
DROP PROCEDURE IF EXISTS sp_Inventory_GetValuation;
DROP PROCEDURE IF EXISTS sp_Inventory_GetDailySummary;
DROP PROCEDURE IF EXISTS sp_Supplier_GetPerformance;
DROP PROCEDURE IF EXISTS sp_Inventory_StockReconciliation;
DROP PROCEDURE IF EXISTS sp_Inventory_AddStock;
DROP PROCEDURE IF EXISTS sp_Inventory_RemoveStock;
DROP PROCEDURE IF EXISTS sp_Inventory_AdjustStock;
GO

PRINT 'Creating clean stored procedures...';
PRINT '';
GO

-- =====================================================================
-- PRODUCT PROCEDURES
-- =====================================================================

CREATE PROCEDURE sp_Product_GetAll 
    @PageNumber INT = 1,
    @PageSize INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    SELECT Id, SKU, Barcode, Name, Description, CategoryId, SupplierId, UnitPrice, CostPrice, 
           Quantity, MinimumStock, MaximumStock, ReorderLevel, IsActive, CreatedDate, ModifiedDate
    FROM dbo.Products
    WHERE IsActive = 1
    ORDER BY CreatedDate DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END;
GO
PRINT '[OK] sp_Product_GetAll';
GO

CREATE PROCEDURE sp_Product_GetById @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, SKU, Barcode, Name, Description, CategoryId, SupplierId, UnitPrice, CostPrice, 
           Quantity, MinimumStock, MaximumStock, ReorderLevel, IsActive, CreatedDate, ModifiedDate
    FROM dbo.Products WHERE Id = @Id;
END;
GO
PRINT '[OK] sp_Product_GetById';
GO

CREATE PROCEDURE sp_Product_GetBySKU @SKU NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, SKU, Barcode, Name, Description, CategoryId, SupplierId, UnitPrice, CostPrice, 
           Quantity, MinimumStock, MaximumStock, ReorderLevel, IsActive, CreatedDate, ModifiedDate
    FROM dbo.Products WHERE SKU = @SKU;
END;
GO
PRINT '[OK] sp_Product_GetBySKU';
GO

CREATE PROCEDURE sp_Product_Create 
    @SKU NVARCHAR(100), @Name NVARCHAR(200), @CategoryId INT, @SupplierId INT,
    @UnitPrice DECIMAL(18,2), @CostPrice DECIMAL(18,2),
    @Barcode NVARCHAR(100) = NULL, @Description NVARCHAR(500) = NULL,
    @Quantity INT = 0, @MinimumStock INT = 0, @MaximumStock INT = 1000,
    @ReorderLevel INT = 10, @CreatedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF EXISTS (SELECT 1 FROM dbo.Products WHERE SKU = @SKU)
        BEGIN
            RAISERROR('SKU already exists', 16, 1);
        END;
        INSERT INTO dbo.Products 
        (SKU, Barcode, Name, Description, CategoryId, SupplierId, UnitPrice, CostPrice, 
         Quantity, MinimumStock, MaximumStock, ReorderLevel, IsActive, CreatedBy, CreatedDate)
        VALUES (@SKU, @Barcode, @Name, @Description, @CategoryId, @SupplierId, @UnitPrice, @CostPrice, 
         @Quantity, @MinimumStock, @MaximumStock, @ReorderLevel, 1, @CreatedBy, GETUTCDATE());
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
PRINT '[OK] sp_Product_Create';
GO

CREATE PROCEDURE sp_Product_Update 
    @Id INT, @SKU NVARCHAR(100), @Name NVARCHAR(200), @CategoryId INT, @SupplierId INT,
    @UnitPrice DECIMAL(18,2), @CostPrice DECIMAL(18,2),
    @Barcode NVARCHAR(100) = NULL, @Description NVARCHAR(500) = NULL,
    @MinimumStock INT = NULL, @MaximumStock INT = NULL, @ReorderLevel INT = NULL,
    @ModifiedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE dbo.Products
        SET SKU = @SKU, Barcode = @Barcode, Name = @Name, Description = @Description,
            CategoryId = @CategoryId, SupplierId = @SupplierId, UnitPrice = @UnitPrice, CostPrice = @CostPrice,
            MinimumStock = ISNULL(@MinimumStock, MinimumStock),
            MaximumStock = ISNULL(@MaximumStock, MaximumStock),
            ReorderLevel = ISNULL(@ReorderLevel, ReorderLevel),
            ModifiedBy = @ModifiedBy, ModifiedDate = GETUTCDATE()
        WHERE Id = @Id;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
PRINT '[OK] sp_Product_Update';
GO

CREATE PROCEDURE sp_Product_Delete @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Products SET IsActive = 0 WHERE Id = @Id;
END;
GO
PRINT '[OK] sp_Product_Delete';
GO

CREATE PROCEDURE sp_Product_GetLowStock
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Id, p.SKU, p.Name, p.Quantity, p.MinimumStock, p.ReorderLevel, p.MaximumStock,
           c.Name AS Category, s.Name AS Supplier,
           CASE WHEN p.Quantity = 0 THEN 'OUT_OF_STOCK'
                WHEN p.Quantity <= p.MinimumStock THEN 'CRITICAL'
                WHEN p.Quantity <= p.ReorderLevel THEN 'LOW'
                ELSE 'OK' END AS StockStatus
    FROM dbo.Products p
    INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
    INNER JOIN dbo.Suppliers s ON p.SupplierId = s.Id
    WHERE p.IsActive = 1 AND p.Quantity <= p.ReorderLevel
    ORDER BY p.Quantity ASC;
END;
GO
PRINT '[OK] sp_Product_GetLowStock';
GO

-- =====================================================================
-- CATEGORY PROCEDURES
-- =====================================================================

CREATE PROCEDURE sp_Category_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Name, Description, CreatedDate FROM dbo.Categories ORDER BY Name;
END;
GO
PRINT '[OK] sp_Category_GetAll';
GO

CREATE PROCEDURE sp_Category_GetById @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Name, Description, CreatedDate FROM dbo.Categories WHERE Id = @Id;
END;
GO
PRINT '[OK] sp_Category_GetById';
GO

CREATE PROCEDURE sp_Category_Create @Name NVARCHAR(200), @Description NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Categories (Name, Description, CreatedDate)
    VALUES (@Name, @Description, GETUTCDATE());
END;
GO
PRINT '[OK] sp_Category_Create';
GO

CREATE PROCEDURE sp_Category_Update @Id INT, @Name NVARCHAR(200), @Description NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Categories SET Name = @Name, Description = @Description WHERE Id = @Id;
END;
GO
PRINT '[OK] sp_Category_Update';
GO

CREATE PROCEDURE sp_Category_Delete @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Categories WHERE Id = @Id;
END;
GO
PRINT '[OK] sp_Category_Delete';
GO

-- =====================================================================
-- SUPPLIER PROCEDURES
-- =====================================================================

CREATE PROCEDURE sp_Supplier_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Name, Phone, Email, GSTNumber, Address, IsActive, CreatedDate, ModifiedDate
    FROM dbo.Suppliers ORDER BY Name;
END;
GO
PRINT '[OK] sp_Supplier_GetAll';
GO

CREATE PROCEDURE sp_Supplier_GetById @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Name, Phone, Email, GSTNumber, Address, IsActive, CreatedDate, ModifiedDate
    FROM dbo.Suppliers WHERE Id = @Id;
END;
GO
PRINT '[OK] sp_Supplier_GetById';
GO

CREATE PROCEDURE sp_Supplier_Create 
    @Name NVARCHAR(200), @Phone NVARCHAR(50) = NULL, @Email NVARCHAR(200) = NULL,
    @GSTNumber NVARCHAR(50) = NULL, @Address NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Suppliers (Name, Phone, Email, GSTNumber, Address, IsActive, CreatedDate)
    VALUES (@Name, @Phone, @Email, @GSTNumber, @Address, 1, GETUTCDATE());
END;
GO
PRINT '[OK] sp_Supplier_Create';
GO

CREATE PROCEDURE sp_Supplier_Update 
    @Id INT, @Name NVARCHAR(200), @Phone NVARCHAR(50) = NULL, @Email NVARCHAR(200) = NULL,
    @GSTNumber NVARCHAR(50) = NULL, @Address NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Suppliers
    SET Name = @Name, Phone = @Phone, Email = @Email, GSTNumber = @GSTNumber, Address = @Address, ModifiedDate = GETUTCDATE()
    WHERE Id = @Id;
END;
GO
PRINT '[OK] sp_Supplier_Update';
GO

CREATE PROCEDURE sp_Supplier_Delete @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Suppliers WHERE Id = @Id;
END;
GO
PRINT '[OK] sp_Supplier_Delete';
GO

-- =====================================================================
-- INVENTORY PROCEDURES
-- =====================================================================

CREATE PROCEDURE sp_Inventory_RecordTransaction
    @ProductId INT, @TransactionType NVARCHAR(50), @Quantity INT,
    @ReferenceNumber NVARCHAR(100) = NULL, @Remarks NVARCHAR(500) = NULL, @CreatedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        IF @TransactionType NOT IN ('Purchase', 'Sale', 'Adjustment', 'Return', 'Damage')
            RAISERROR('Invalid transaction type', 16, 1);
        
        DECLARE @CurrentQuantity INT, @PreviousStock INT;
        SELECT @CurrentQuantity = Quantity FROM dbo.Products WHERE Id = @ProductId;
        
        IF @CurrentQuantity IS NULL
            RAISERROR('Product not found', 16, 1);
        
        SET @PreviousStock = @CurrentQuantity;
        DECLARE @NewQuantity INT = @CurrentQuantity;
        DECLARE @QuantityChange INT = 0;
        
        IF @TransactionType IN ('Purchase', 'Return')
            SET @QuantityChange = @Quantity;
        ELSE IF @TransactionType IN ('Sale', 'Damage')
            SET @QuantityChange = -@Quantity;
        ELSE IF @TransactionType = 'Adjustment'
            SET @QuantityChange = @Quantity;
        
        SET @NewQuantity = @CurrentQuantity + @QuantityChange;
        
        IF @TransactionType = 'Sale' AND @NewQuantity < 0
            RAISERROR('Insufficient stock for sale', 16, 1);
        
        UPDATE dbo.Products SET Quantity = @NewQuantity, ModifiedDate = GETUTCDATE() WHERE Id = @ProductId;
        
        INSERT INTO dbo.InventoryTransactions 
        (ProductId, TransactionType, Quantity, PreviousStock, CurrentStock, ReferenceNumber, Remarks, CreatedBy, CreatedDate)
        VALUES (@ProductId, @TransactionType, ABS(@QuantityChange), @PreviousStock, @NewQuantity, @ReferenceNumber, @Remarks, @CreatedBy, GETUTCDATE());
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
PRINT '[OK] sp_Inventory_RecordTransaction';
GO

CREATE PROCEDURE sp_Inventory_GetHistory @ProductId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, ProductId, TransactionType, Quantity, PreviousStock, CurrentStock, 
           ReferenceNumber, Remarks, CreatedBy, CreatedDate
    FROM dbo.InventoryTransactions WHERE ProductId = @ProductId ORDER BY CreatedDate DESC;
END;
GO
PRINT '[OK] sp_Inventory_GetHistory';
GO

CREATE PROCEDURE sp_Inventory_GetValuation
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Id, p.SKU, p.Name, p.Quantity, p.CostPrice, (p.Quantity * p.CostPrice) AS TotalValue,
           c.Name AS Category, s.Name AS Supplier
    FROM dbo.Products p
    INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
    INNER JOIN dbo.Suppliers s ON p.SupplierId = s.Id
    WHERE p.IsActive = 1 AND p.Quantity > 0
    ORDER BY (p.Quantity * p.CostPrice) DESC;
END;
GO
PRINT '[OK] sp_Inventory_GetValuation';
GO

CREATE PROCEDURE sp_Inventory_GetDailySummary @Date DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @Date IS NULL SET @Date = CAST(GETUTCDATE() AS DATE);
    SELECT TransactionType, COUNT(*) AS TransactionCount,
           SUM(Quantity) AS TotalQuantityMoved, COUNT(DISTINCT ProductId) AS UniqueProductsAffected
    FROM dbo.InventoryTransactions
    WHERE CAST(CreatedDate AS DATE) = @Date
    GROUP BY TransactionType;
END;
GO
PRINT '[OK] sp_Inventory_GetDailySummary';
GO

CREATE PROCEDURE sp_Supplier_GetPerformance @SupplierId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.Id, s.Name, s.Email, s.Phone,
           COUNT(DISTINCT p.Id) AS ProductCount,
           COUNT(DISTINCT it.Id) AS PurchaseTransactions,
           SUM(CASE WHEN it.TransactionType = 'Purchase' THEN it.Quantity ELSE 0 END) AS TotalQuantitySupplied,
           AVG(p.CostPrice) AS AverageCostPrice
    FROM dbo.Suppliers s
    LEFT JOIN dbo.Products p ON s.Id = p.SupplierId
    LEFT JOIN dbo.InventoryTransactions it ON p.Id = it.ProductId AND it.TransactionType = 'Purchase'
    WHERE (@SupplierId IS NULL OR s.Id = @SupplierId)
    GROUP BY s.Id, s.Name, s.Email, s.Phone;
END;
GO
PRINT '[OK] sp_Supplier_GetPerformance';
GO

CREATE PROCEDURE sp_Inventory_StockReconciliation
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Id, p.SKU, p.Name, p.Quantity AS CurrentStock,
           p.MinimumStock, p.ReorderLevel, p.MaximumStock,
           CASE WHEN p.Quantity < p.MinimumStock THEN 'BELOW_MINIMUM'
                WHEN p.Quantity > p.MaximumStock THEN 'ABOVE_MAXIMUM'
                WHEN p.Quantity <= p.ReorderLevel THEN 'AT_REORDER_LEVEL'
                ELSE 'NORMAL' END AS StockStatus,
           c.Name AS Category,
           (SELECT MAX(CreatedDate) FROM dbo.InventoryTransactions WHERE ProductId = p.Id) AS LastTransactionDate
    FROM dbo.Products p
    INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
    WHERE p.IsActive = 1
    ORDER BY StockStatus DESC, p.Quantity ASC;
END;
GO
PRINT '[OK] sp_Inventory_StockReconciliation';
GO

PRINT '';
PRINT '========================================';
PRINT 'ALL PROCEDURES CREATED SUCCESSFULLY!';
PRINT '========================================';
PRINT 'Total: 25 stored procedures';
PRINT '';
GO
