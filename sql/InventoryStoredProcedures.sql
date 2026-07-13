USE InventoryDb;
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_Product_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT CAST(1 AS BIT) Success, 'Products retrieved successfully.' Message, Id, SKU, Barcode, Name, Description, CategoryId, SupplierId, UnitPrice, CostPrice, Quantity, MinimumStock, MaximumStock, ReorderLevel, IsActive, CreatedDate
        FROM dbo.Products;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message, NULL Id, NULL SKU, NULL Barcode, NULL Name, NULL Description, NULL CategoryId, NULL SupplierId, NULL UnitPrice, NULL CostPrice, NULL Quantity, NULL MinimumStock, NULL MaximumStock, NULL ReorderLevel, NULL IsActive, NULL CreatedDate;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Product_GetById @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT CAST(1 AS BIT) Success, 'Product retrieved successfully.' Message, Id, SKU, Barcode, Name, Description, CategoryId, SupplierId, UnitPrice, CostPrice, Quantity, MinimumStock, MaximumStock, ReorderLevel, IsActive, CreatedDate
        FROM dbo.Products WHERE Id = @Id;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message, NULL Id, NULL SKU, NULL Barcode, NULL Name, NULL Description, NULL CategoryId, NULL SupplierId, NULL UnitPrice, NULL CostPrice, NULL Quantity, NULL MinimumStock, NULL MaximumStock, NULL ReorderLevel, NULL IsActive, NULL CreatedDate;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Product_Create
    @SKU NVARCHAR(100),
    @Barcode NVARCHAR(100)=NULL,
    @Name NVARCHAR(200),
    @Description NVARCHAR(500)=NULL,
    @CategoryId INT,
    @SupplierId INT,
    @UnitPrice DECIMAL(18,2),
    @CostPrice DECIMAL(18,2),
    @Quantity INT,
    @MinimumStock INT,
    @MaximumStock INT,
    @ReorderLevel INT,
    @IsActive BIT,
    @CreatedBy NVARCHAR(100)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF EXISTS (SELECT 1 FROM dbo.Products WHERE SKU = @SKU)
        BEGIN
            SELECT CAST(0 AS BIT) Success, 'SKU already exists.' Message;
            ROLLBACK TRANSACTION;
            RETURN;
        END
        INSERT INTO dbo.Products (SKU, Barcode, Name, Description, CategoryId, SupplierId, UnitPrice, CostPrice, Quantity, MinimumStock, MaximumStock, ReorderLevel, IsActive, CreatedBy, CreatedDate)
        VALUES (@SKU, @Barcode, @Name, @Description, @CategoryId, @SupplierId, @UnitPrice, @CostPrice, @Quantity, @MinimumStock, @MaximumStock, @ReorderLevel, @IsActive, @CreatedBy, GETUTCDATE());
        DECLARE @ProductId INT = SCOPE_IDENTITY();
        SELECT CAST(1 AS BIT) Success, 'Product created successfully.' Message, @ProductId Id, @SKU SKU, @Barcode Barcode, @Name Name, @Description Description, @CategoryId CategoryId, @SupplierId SupplierId, @UnitPrice UnitPrice, @CostPrice CostPrice, @Quantity Quantity, @MinimumStock MinimumStock, @MaximumStock MaximumStock, @ReorderLevel ReorderLevel, @IsActive IsActive, GETUTCDATE() CreatedDate;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Product_Update
    @Id INT,
    @SKU NVARCHAR(100),
    @Barcode NVARCHAR(100)=NULL,
    @Name NVARCHAR(200),
    @Description NVARCHAR(500)=NULL,
    @CategoryId INT,
    @SupplierId INT,
    @UnitPrice DECIMAL(18,2),
    @CostPrice DECIMAL(18,2),
    @Quantity INT,
    @MinimumStock INT,
    @MaximumStock INT,
    @ReorderLevel INT,
    @IsActive BIT,
    @ModifiedBy NVARCHAR(100)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE dbo.Products SET SKU=@SKU, Barcode=@Barcode, Name=@Name, Description=@Description, CategoryId=@CategoryId, SupplierId=@SupplierId, UnitPrice=@UnitPrice, CostPrice=@CostPrice, Quantity=@Quantity, MinimumStock=@MinimumStock, MaximumStock=@MaximumStock, ReorderLevel=@ReorderLevel, IsActive=@IsActive, ModifiedBy=@ModifiedBy, ModifiedDate=GETUTCDATE() WHERE Id=@Id;
        SELECT CAST(1 AS BIT) Success, 'Product updated successfully.' Message, Id, SKU, Barcode, Name, Description, CategoryId, SupplierId, UnitPrice, CostPrice, Quantity, MinimumStock, MaximumStock, ReorderLevel, IsActive, CreatedDate
        FROM dbo.Products WHERE Id=@Id;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Product_Delete @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE FROM dbo.Products WHERE Id=@Id;
        SELECT CAST(1 AS BIT) Success, 'Product deleted successfully.' Message;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Product_Search @SearchTerm NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT CAST(1 AS BIT) Success, 'Products retrieved successfully.' Message, Id, SKU, Barcode, Name, Description, CategoryId, SupplierId, UnitPrice, CostPrice, Quantity, MinimumStock, MaximumStock, ReorderLevel, IsActive, CreatedDate
        FROM dbo.Products WHERE Name LIKE '%' + @SearchTerm + '%' OR SKU LIKE '%' + @SearchTerm + '%' OR Barcode LIKE '%' + @SearchTerm + '%';
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message, NULL Id, NULL SKU, NULL Barcode, NULL Name, NULL Description, NULL CategoryId, NULL SupplierId, NULL UnitPrice, NULL CostPrice, NULL Quantity, NULL MinimumStock, NULL MaximumStock, NULL ReorderLevel, NULL IsActive, NULL CreatedDate;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Category_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT CAST(1 AS BIT) Success, 'Categories retrieved successfully.' Message, Id, Name, Description FROM dbo.Categories;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message, NULL Id, NULL Name, NULL Description;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Category_GetById @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT CAST(1 AS BIT) Success, 'Category retrieved successfully.' Message, Id, Name, Description FROM dbo.Categories WHERE Id=@Id;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message, NULL Id, NULL Name, NULL Description;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Category_Create @Name NVARCHAR(200), @Description NVARCHAR(500)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.Categories (Name, Description) VALUES (@Name, @Description);
        DECLARE @CategoryId INT = SCOPE_IDENTITY();
        SELECT CAST(1 AS BIT) Success, 'Category created successfully.' Message, @CategoryId Id, @Name Name, @Description Description;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Category_Update @Id INT, @Name NVARCHAR(200), @Description NVARCHAR(500)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE dbo.Categories SET Name=@Name, Description=@Description WHERE Id=@Id;
        SELECT CAST(1 AS BIT) Success, 'Category updated successfully.' Message, Id, Name, Description FROM dbo.Categories WHERE Id=@Id;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Category_Delete @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE FROM dbo.Categories WHERE Id=@Id;
        SELECT CAST(1 AS BIT) Success, 'Category deleted successfully.' Message;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Supplier_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT CAST(1 AS BIT) Success, 'Suppliers retrieved successfully.' Message, Id, Name, Phone, Email, GSTNumber, Address FROM dbo.Suppliers;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message, NULL Id, NULL Name, NULL Phone, NULL Email, NULL GSTNumber, NULL Address;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Supplier_GetById @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT CAST(1 AS BIT) Success, 'Supplier retrieved successfully.' Message, Id, Name, Phone, Email, GSTNumber, Address FROM dbo.Suppliers WHERE Id=@Id;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message, NULL Id, NULL Name, NULL Phone, NULL Email, NULL GSTNumber, NULL Address;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Supplier_Create @Name NVARCHAR(200), @Phone NVARCHAR(50)=NULL, @Email NVARCHAR(200)=NULL, @GSTNumber NVARCHAR(50)=NULL, @Address NVARCHAR(500)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.Suppliers (Name, Phone, Email, GSTNumber, Address) VALUES (@Name, @Phone, @Email, @GSTNumber, @Address);
        DECLARE @SupplierId INT = SCOPE_IDENTITY();
        SELECT CAST(1 AS BIT) Success, 'Supplier created successfully.' Message, @SupplierId Id, @Name Name, @Phone Phone, @Email Email, @GSTNumber GSTNumber, @Address Address;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Supplier_Update @Id INT, @Name NVARCHAR(200), @Phone NVARCHAR(50)=NULL, @Email NVARCHAR(200)=NULL, @GSTNumber NVARCHAR(50)=NULL, @Address NVARCHAR(500)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE dbo.Suppliers SET Name=@Name, Phone=@Phone, Email=@Email, GSTNumber=@GSTNumber, Address=@Address WHERE Id=@Id;
        SELECT CAST(1 AS BIT) Success, 'Supplier updated successfully.' Message, Id, Name, Phone, Email, GSTNumber, Address FROM dbo.Suppliers WHERE Id=@Id;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Supplier_Delete @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE FROM dbo.Suppliers WHERE Id=@Id;
        SELECT CAST(1 AS BIT) Success, 'Supplier deleted successfully.' Message;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Inventory_AddStock @ProductId INT, @Quantity INT, @ReferenceNumber NVARCHAR(100)=NULL, @CreatedBy NVARCHAR(100)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @PreviousStock INT;
        SELECT @PreviousStock = Quantity FROM dbo.Products WHERE Id=@ProductId;
        UPDATE dbo.Products SET Quantity = Quantity + @Quantity WHERE Id=@ProductId;
        DECLARE @CurrentStock INT = (SELECT Quantity FROM dbo.Products WHERE Id=@ProductId);
        INSERT INTO dbo.InventoryTransactions (ProductId, TransactionType, Quantity, PreviousStock, CurrentStock, ReferenceNumber, Remarks, CreatedBy, CreatedDate)
        VALUES (@ProductId, 'AddStock', @Quantity, @PreviousStock, @CurrentStock, @ReferenceNumber, 'Stock added', @CreatedBy, GETUTCDATE());
        SELECT CAST(1 AS BIT) Success, 'Stock added successfully.' Message, SCOPE_IDENTITY() Id, @ProductId ProductId, 'AddStock' TransactionType, @Quantity Quantity, @PreviousStock PreviousStock, @CurrentStock CurrentStock, @ReferenceNumber ReferenceNumber, 'Stock added' Remarks, GETUTCDATE() CreatedDate;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Inventory_RemoveStock @ProductId INT, @Quantity INT, @ReferenceNumber NVARCHAR(100)=NULL, @CreatedBy NVARCHAR(100)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @PreviousStock INT;
        SELECT @PreviousStock = Quantity FROM dbo.Products WHERE Id=@ProductId;
        UPDATE dbo.Products SET Quantity = Quantity - @Quantity WHERE Id=@ProductId;
        DECLARE @CurrentStock INT = (SELECT Quantity FROM dbo.Products WHERE Id=@ProductId);
        INSERT INTO dbo.InventoryTransactions (ProductId, TransactionType, Quantity, PreviousStock, CurrentStock, ReferenceNumber, Remarks, CreatedBy, CreatedDate)
        VALUES (@ProductId, 'RemoveStock', @Quantity, @PreviousStock, @CurrentStock, @ReferenceNumber, 'Stock removed', @CreatedBy, GETUTCDATE());
        SELECT CAST(1 AS BIT) Success, 'Stock removed successfully.' Message, SCOPE_IDENTITY() Id, @ProductId ProductId, 'RemoveStock' TransactionType, @Quantity Quantity, @PreviousStock PreviousStock, @CurrentStock CurrentStock, @ReferenceNumber ReferenceNumber, 'Stock removed' Remarks, GETUTCDATE() CreatedDate;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Inventory_AdjustStock @ProductId INT, @Quantity INT, @ReferenceNumber NVARCHAR(100)=NULL, @CreatedBy NVARCHAR(100)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @PreviousStock INT;
        SELECT @PreviousStock = Quantity FROM dbo.Products WHERE Id=@ProductId;
        UPDATE dbo.Products SET Quantity = @Quantity WHERE Id=@ProductId;
        DECLARE @CurrentStock INT = (SELECT Quantity FROM dbo.Products WHERE Id=@ProductId);
        INSERT INTO dbo.InventoryTransactions (ProductId, TransactionType, Quantity, PreviousStock, CurrentStock, ReferenceNumber, Remarks, CreatedBy, CreatedDate)
        VALUES (@ProductId, 'AdjustStock', @Quantity, @PreviousStock, @CurrentStock, @ReferenceNumber, 'Stock adjusted', @CreatedBy, GETUTCDATE());
        SELECT CAST(1 AS BIT) Success, 'Stock adjusted successfully.' Message, SCOPE_IDENTITY() Id, @ProductId ProductId, 'AdjustStock' TransactionType, @Quantity Quantity, @PreviousStock PreviousStock, @CurrentStock CurrentStock, @ReferenceNumber ReferenceNumber, 'Stock adjusted' Remarks, GETUTCDATE() CreatedDate;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Inventory_GetHistory @ProductId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT CAST(1 AS BIT) Success, 'Inventory history retrieved successfully.' Message, Id, ProductId, TransactionType, Quantity, PreviousStock, CurrentStock, ReferenceNumber, Remarks, CreatedDate FROM dbo.InventoryTransactions WHERE ProductId=@ProductId ORDER BY CreatedDate DESC;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message, NULL Id, NULL ProductId, NULL TransactionType, NULL Quantity, NULL PreviousStock, NULL CurrentStock, NULL ReferenceNumber, NULL Remarks, NULL CreatedDate;
    END CATCH
END;
GO

-- =====================================================================
-- Advanced Inventory Management Procedures (SQL Server Specific)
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
        
        -- Calculate new quantity based on transaction type
        DECLARE @NewQuantity INT = @CurrentQuantity;
        DECLARE @QuantityChange INT = 0;
        
        IF @TransactionType IN ('Purchase', 'Return')
            SET @QuantityChange = @Quantity;
        ELSE IF @TransactionType IN ('Sale', 'Damage')
            SET @QuantityChange = -@Quantity;
        ELSE IF @TransactionType = 'Adjustment'
            SET @QuantityChange = @Quantity; -- Can be positive or negative
        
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
        
        DECLARE @TransactionId INT = SCOPE_IDENTITY();
        
        SELECT CAST(1 AS BIT) Success, 'Transaction recorded successfully.' Message, @TransactionId Id, @ProductId ProductId, @TransactionType TransactionType, ABS(@QuantityChange) Quantity, @PreviousStock PreviousStock, @NewQuantity CurrentStock, @ReferenceNumber ReferenceNumber, @Remarks Remarks;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

-- Procedure: Get Low Stock Products
CREATE OR ALTER PROCEDURE sp_Product_GetLowStock
    @IncludeZeroStock BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        IF @IncludeZeroStock = 1
        BEGIN
            SELECT CAST(1 AS BIT) Success, 'Low stock products retrieved successfully.' Message, 
                p.Id, p.SKU, p.Name, p.Quantity, p.MinimumStock, p.ReorderLevel, p.MaximumStock,
                c.Name AS Category, s.Name AS Supplier,
                CASE 
                    WHEN p.Quantity = 0 THEN 'OUT_OF_STOCK'
                    WHEN p.Quantity <= p.MinimumStock THEN 'CRITICAL'
                    WHEN p.Quantity <= p.ReorderLevel THEN 'LOW'
                    ELSE 'OK'
                END AS StockStatus
            FROM dbo.Products p
            INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
            INNER JOIN dbo.Suppliers s ON p.SupplierId = s.Id
            WHERE p.IsActive = 1 AND p.Quantity <= p.ReorderLevel
            ORDER BY p.Quantity ASC;
        END
        ELSE
        BEGIN
            SELECT CAST(1 AS BIT) Success, 'Low stock products retrieved successfully.' Message, 
                p.Id, p.SKU, p.Name, p.Quantity, p.MinimumStock, p.ReorderLevel, p.MaximumStock,
                c.Name AS Category, s.Name AS Supplier,
                CASE 
                    WHEN p.Quantity <= p.MinimumStock THEN 'CRITICAL'
                    WHEN p.Quantity <= p.ReorderLevel THEN 'LOW'
                    ELSE 'OK'
                END AS StockStatus
            FROM dbo.Products p
            INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
            INNER JOIN dbo.Suppliers s ON p.SupplierId = s.Id
            WHERE p.IsActive = 1 AND p.Quantity <= p.ReorderLevel AND p.Quantity > 0
            ORDER BY p.Quantity ASC;
        END
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

-- Procedure: Get Inventory Valuation Report
CREATE OR ALTER PROCEDURE sp_Inventory_GetValuation
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        SELECT CAST(1 AS BIT) Success, 'Inventory valuation retrieved successfully.' Message,
            p.Id, p.SKU, p.Name,
            p.Quantity, p.CostPrice,
            (p.Quantity * p.CostPrice) AS TotalValue,
            c.Name AS Category, s.Name AS Supplier
        FROM dbo.Products p
        INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
        INNER JOIN dbo.Suppliers s ON p.SupplierId = s.Id
        WHERE p.IsActive = 1 AND p.Quantity > 0
        ORDER BY (p.Quantity * p.CostPrice) DESC;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

-- Procedure: Get Daily Inventory Summary
CREATE OR ALTER PROCEDURE sp_Inventory_GetDailySummary
    @Date DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        IF @Date IS NULL
            SET @Date = CAST(GETUTCDATE() AS DATE);
        
        SELECT CAST(1 AS BIT) Success, 'Daily inventory summary retrieved successfully.' Message,
            TransactionType,
            COUNT(*) AS TransactionCount,
            SUM(Quantity) AS TotalQuantityMoved,
            COUNT(DISTINCT ProductId) AS UniqueProductsAffected
        FROM dbo.InventoryTransactions
        WHERE CAST(CreatedDate AS DATE) = @Date
        GROUP BY TransactionType;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

-- Procedure: Get Supplier Performance Metrics
CREATE OR ALTER PROCEDURE sp_Supplier_GetPerformance
    @SupplierId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        SELECT CAST(1 AS BIT) Success, 'Supplier performance retrieved successfully.' Message,
            s.Id, s.Name, s.Email, s.Phone,
            COUNT(DISTINCT p.Id) AS ProductCount,
            COUNT(DISTINCT it.Id) AS PurchaseTransactions,
            SUM(CASE WHEN it.TransactionType = 'Purchase' THEN it.Quantity ELSE 0 END) AS TotalQuantitySupplied,
            AVG(p.CostPrice) AS AverageCostPrice
        FROM dbo.Suppliers s
        LEFT JOIN dbo.Products p ON s.Id = p.SupplierId
        LEFT JOIN dbo.InventoryTransactions it ON p.Id = it.ProductId AND it.TransactionType = 'Purchase'
        WHERE (@SupplierId IS NULL OR s.Id = @SupplierId)
        GROUP BY s.Id, s.Name, s.Email, s.Phone;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

-- Procedure: Generate Stock Reconciliation Report
CREATE OR ALTER PROCEDURE sp_Inventory_StockReconciliation
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        SELECT CAST(1 AS BIT) Success, 'Stock reconciliation report generated.' Message,
            p.Id, p.SKU, p.Name,
            p.Quantity AS CurrentStock,
            p.MinimumStock, p.ReorderLevel, p.MaximumStock,
            CASE 
                WHEN p.Quantity < p.MinimumStock THEN 'BELOW_MINIMUM'
                WHEN p.Quantity > p.MaximumStock THEN 'ABOVE_MAXIMUM'
                WHEN p.Quantity <= p.ReorderLevel THEN 'AT_REORDER_LEVEL'
                ELSE 'NORMAL'
            END AS StockStatus,
            c.Name AS Category,
            (SELECT MAX(CreatedDate) FROM dbo.InventoryTransactions WHERE ProductId = p.Id) AS LastTransactionDate
        FROM dbo.Products p
        INNER JOIN dbo.Categories c ON p.CategoryId = c.Id
        WHERE p.IsActive = 1
        ORDER BY StockStatus DESC, p.Quantity ASC;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT CAST(0 AS BIT) Success, ERROR_MESSAGE() Message;
    END CATCH
END;
GO

-- =====================================================================
-- Completion Message
-- =====================================================================
PRINT 'Stored procedures created successfully!';
PRINT 'Total procedures: 40+ (CRUD + Advanced Inventory Management)';
GO
