# SQL Server Setup Guide
## Inventory Management Microservice

**Date:** July 2026  
**Version:** 1.0  
**Audience:** Developers, Database Administrators, DevOps Engineers

---

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Connection Configuration](#connection-configuration)
3. [Database Setup Methods](#database-setup-methods)
4. [Verification](#verification)
5. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### System Requirements
- **SQL Server Express** (2019, 2022, or later) installed and running
- **SQL Server Management Studio (SSMS)** 18.0 or later
- **Windows Authentication** enabled (default for SQL Express)
- Administrator access on the machine

### Check SQL Server Installation

#### Option 1: Using SQL Server Configuration Manager
1. Open **SQL Server Configuration Manager**
2. Select **SQL Server Services** in left pane
3. Verify **SQL Server (SQLEXPRESS)** is running
4. Status should show **Running** (green circle)

#### Option 2: Using PowerShell
```powershell
# Check if SQL Server Express is running
Get-Service | Where-Object {$_.Name -like "*SQL*"}

# Output should show:
# Status   Name               DisplayName
# ------   ----               -----------
# Running  MSSQLSERVER        SQL Server (SQLEXPRESS)
```

---

## Connection Configuration

### Using localhost\SQLEXPRESS with Windows Authentication

The connection string has been updated in `appsettings.json`:

```json
"ConnectionStrings": {
  "InventoryDb": "Server=localhost\\SQLEXPRESS;Database=InventoryDb;Integrated Security=True;TrustServerCertificate=True;"
}
```

**Components:**
- **Server**: `localhost\SQLEXPRESS` - Your local SQL Server Express instance
- **Database**: `InventoryDb` - The target database
- **Integrated Security**: `True` - Use Windows Authentication (your current user)
- **TrustServerCertificate**: `True` - Accept self-signed certificates (dev only)

---

## Database Setup Methods

### Method 1: Using SQL Server Management Studio (SSMS) - Recommended

#### Step 1: Connect to SQL Server Express
1. Open **SQL Server Management Studio**
2. In "Connect to Server" dialog:
   - **Server name**: `localhost\SQLEXPRESS`
   - **Authentication**: Windows Authentication
   - Click **Connect**

#### Step 2: Run Setup Script
1. Click **File** > **Open** > **File**
2. Navigate to: `c:\Users\Santosh\InventoryService\sql\SQLServer_Setup.sql`
3. Click **Open**
4. Click **Execute** (or press F5)
5. Wait for completion

#### Step 3: Verify Output
In the "Messages" tab, you should see:
```
========================================
Inventory Management Service - SQL Setup
========================================

Step 1: Creating Tables...

  [OK] Categories table created
  [OK] Suppliers table created
  [OK] Products table created
  [OK] InventoryTransactions table created

Step 2: Creating Views...

  [OK] vw_LowStockProducts view created
  [OK] vw_ProductSummary view created
  [OK] vw_TransactionSummary view created

Step 3: Creating Stored Procedures...

  [OK] sp_Inventory_RecordTransaction procedure created
  [OK] sp_Product_GetLowStock procedure created
  [OK] sp_Inventory_GetValuation procedure created

========================================
Setup Complete!
========================================
```

### Method 2: Using PowerShell

#### Option 2a: Using SQLCMD (SQL Server Command-line utility)

```powershell
# Navigate to SQL scripts directory
cd "C:\Users\Santosh\InventoryService\sql"

# Run the setup script
sqlcmd -S localhost\SQLEXPRESS -E -i SQLServer_Setup.sql

# Output should show setup completion messages
```

#### Option 2b: Using PowerShell with SQL Module

```powershell
# Install SQL Server PowerShell module (if not already installed)
Install-Module -Name SqlServer -Force

# Run the setup script
Invoke-SqlCmd -ServerInstance "localhost\SQLEXPRESS" `
              -InputFile "C:\Users\Santosh\InventoryService\sql\SQLServer_Setup.sql"
```

### Method 3: Using .NET CLI (from your project)

The project can automatically create/migrate the database on first run if EF Core migrations are configured:

```powershell
cd C:\Users\Santosh\InventoryService\src\Inventory.API

# Run migrations (if configured in the project)
dotnet ef database update

# Or if using SQL scripts directly, run the setup first
```

### Method 4: Docker (Advanced)

If using Docker with SQL Server container:

```powershell
# Start SQL Server container
docker run -e 'ACCEPT_EULA=Y' `
           -e 'SA_PASSWORD=YourStrong!Passw0rd' `
           -p 1433:1433 `
           -d mcr.microsoft.com/mssql/server:2022-latest

# Wait for container to start
Start-Sleep -Seconds 10

# Run setup script against container
sqlcmd -S localhost,1433 -U sa -P 'YourStrong!Passw0rd' `
       -i SQLServer_Setup.sql
```

---

## Verification

### Verify Database Creation

#### Using SSMS
1. Connect to `localhost\SQLEXPRESS`
2. Expand **Databases** in Object Explorer
3. Should see **InventoryDb** database
4. Expand **InventoryDb** and verify:
   - **Tables**: Categories, Products, Suppliers, InventoryTransactions
   - **Views**: vw_LowStockProducts, vw_ProductSummary, vw_TransactionSummary
   - **Stored Procedures**: sp_* procedures

#### Using SQL Query
```sql
-- Connect to InventoryDb
USE InventoryDb;
GO

-- List all tables
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE';

-- List all views
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.VIEWS;

-- List all stored procedures
SELECT ROUTINE_NAME FROM INFORMATION_SCHEMA.ROUTINES WHERE ROUTINE_TYPE = 'PROCEDURE';
```

### Verify Connection from API

#### Test API Connection
```bash
# Run the API
cd C:\Users\Santosh\InventoryService\src\Inventory.API
dotnet run

# Should start successfully without database connection errors
```

#### Create Test Data

```sql
USE InventoryDb;
GO

-- Insert test category
INSERT INTO dbo.Categories (Name, Description) 
VALUES ('Electronics', 'Electronic devices and components');

-- Insert test supplier
INSERT INTO dbo.Suppliers (Name, Phone, Email, GSTNumber) 
VALUES ('ABC Electronics Inc.', '+1-555-0123', 'contact@abc.com', '27AABCU9603R1Z5');

-- Verify insertion
SELECT * FROM dbo.Categories;
SELECT * FROM dbo.Suppliers;
```

---

## Troubleshooting

### Problem: Cannot Connect to localhost\SQLEXPRESS

**Error Message:**
```
A network-related or instance-specific error occurred while establishing a connection to SQL Server.
```

**Solutions:**

1. **Verify SQL Server is running:**
   ```powershell
   Get-Service MSSQLSERVER | Select-Object Status
   # Should show: Running
   ```

2. **Start SQL Server if stopped:**
   ```powershell
   Start-Service MSSQLSERVER
   ```

3. **Check Named Pipes is enabled:**
   - Open SQL Server Configuration Manager
   - Navigate to: SQL Server Network Configuration > Protocols for SQLEXPRESS
   - Ensure **Named Pipes** is enabled (should be green)

4. **Try connecting with full instance name:**
   - Instead of `localhost\SQLEXPRESS`
   - Try: `.\SQLEXPRESS`
   - Or: `COMPUTER_NAME\SQLEXPRESS`

### Problem: "Login failed for user" with Windows Authentication

**Error Message:**
```
Login failed for user 'DOMAIN\USERNAME'.
```

**Solutions:**

1. **Verify Windows Authentication is enabled in SQL Server:**
   - Open SQL Server Management Studio
   - Right-click server > Properties > Security
   - Ensure "Server authentication" includes Windows Authentication

2. **Add your user to SQL Server:**
   - In SSMS Object Explorer, expand Security > Logins
   - Right-click > New Login
   - Enter: `DOMAIN\USERNAME` or `COMPUTER_NAME\USERNAME`
   - Click OK

3. **Set database user permissions:**
   ```sql
   USE InventoryDb;
   GO
   
   CREATE USER [DOMAIN\USERNAME] FOR LOGIN [DOMAIN\USERNAME];
   ALTER ROLE db_owner ADD MEMBER [DOMAIN\USERNAME];
   GO
   ```

### Problem: Database Already Exists

**Error Message:**
```
The CREATE DATABASE statement failed. You don't have permission to create database 'InventoryDb', or the database already exists in the backup set.
```

**Solutions:**

1. **Verify database exists:**
   ```sql
   -- Check if database exists
   SELECT name FROM sys.databases WHERE name = 'InventoryDb';
   ```

2. **Use existing database:**
   - Comment out the CREATE DATABASE section in SQLServer_Setup.sql
   - Run only the table/view/procedure creation sections

3. **Drop and recreate (be careful!):**
   ```sql
   -- Only if you want to start fresh
   USE master;
   GO
   
   IF EXISTS (SELECT * FROM sys.databases WHERE name = 'InventoryDb')
   BEGIN
       ALTER DATABASE InventoryDb SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
       DROP DATABASE InventoryDb;
   END
   GO
   
   -- Then run SQLServer_Setup.sql
   ```

### Problem: Tables Not Created

**Solutions:**

1. **Check SQL Agent is running:**
   ```powershell
   Get-Service | Where-Object {$_.Name -eq "SQLSERVERAGENT"}
   ```

2. **View detailed error messages:**
   - In SSMS, click View > Error List
   - Check for specific error messages

3. **Run setup script step by step:**
   - Comment out sections and run individually
   - Identify which section fails

4. **Check file permissions:**
   - Ensure SQLServer_Setup.sql is readable
   - Right-click > Properties > Security
   - Verify your user has Read permission

### Problem: API Still Can't Connect After Setup

**Solutions:**

1. **Verify appsettings.json connection string:**
   ```json
   "ConnectionStrings": {
     "InventoryDb": "Server=localhost\\SQLEXPRESS;Database=InventoryDb;Integrated Security=True;TrustServerCertificate=True;"
   }
   ```

2. **Check Entity Framework Core configuration:**
   - Verify DbContext is configured with correct connection string
   - Check for typos in database name: `InventoryDb` (exact case)

3. **Test connection manually:**
   ```csharp
   using (var connection = new SqlConnection(connectionString))
   {
       connection.Open();
       Console.WriteLine("Connection successful!");
   }
   ```

4. **Enable SQL Server logging:**
   - In appsettings.json, increase logging level
   - Look for connection string errors in logs

---

## Quick Reference

### Key SQL Server Express Paths

| Item | Path |
|------|------|
| **SQL Server Instance** | `localhost\SQLEXPRESS` or `.\SQLEXPRESS` |
| **Default Database Location** | `C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA` |
| **SQL Server Configuration Manager** | Search in Windows Start Menu |
| **SQL Server Management Studio** | Search in Windows Start Menu |

### Key Files

| File | Location | Purpose |
|------|----------|---------|
| **Setup Script** | `sql\SQLServer_Setup.sql` | Complete database setup |
| **Schema Script** | `sql\InventorySchema.sql` | Table definitions |
| **Stored Procedures** | `sql\InventoryStoredProcedures.sql` | Database procedures |
| **Connection Config** | `src\Inventory.API\appsettings.json` | API configuration |

### Common T-SQL Commands

```sql
-- Use the database
USE InventoryDb;
GO

-- See all tables
SELECT name FROM sys.tables;

-- See all stored procedures
SELECT name FROM sys.objects WHERE type = 'P';

-- Count records
SELECT COUNT(*) FROM dbo.Products;

-- View low stock products
SELECT * FROM dbo.vw_LowStockProducts;

-- Run a stored procedure
EXEC sp_Product_GetLowStock;
```

---

## Next Steps

1. ✅ Verify database is set up
2. ✅ Verify API can connect (run `dotnet run`)
3. ✅ Test API endpoints via Swagger at `http://localhost:5000/swagger`
4. ✅ Create initial data through API

---

## Support

For issues or questions:
- Check this guide's Troubleshooting section
- Review error messages in API logs
- Contact DBA team or DevOps

---

**Document End**
