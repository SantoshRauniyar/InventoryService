# Technical Requirements Document (TRD)
## Inventory Management Microservice - Architecture & Technical Specification

**Document Version:** 1.0  
**Date:** July 2026  
**Status:** Active  
**Technical Lead:** Backend Engineering Team  
**Technology Stack:** ASP.NET Core 10, C# 13, SQL Server 2022

---

## 1. Architecture Overview

### 1.1 Architecture Pattern: Clean Architecture

The system follows Clean Architecture principles with clear separation of concerns:

```
┌─────────────────────────────────────────────────────────┐
│                    Inventory.API                         │
│              (Presentation Layer)                        │
│  - Controllers, Middleware, Authentication               │
└────────────────────────┬────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────┐
│              Inventory.Application                       │
│         (Application Services Layer)                     │
│  - Services, DTOs, Validators, Mappings                 │
└────────────────────────┬────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────┐
│              Inventory.Domain                            │
│           (Domain Business Logic Layer)                  │
│  - Entities, Interfaces, Business Rules                 │
└────────────────────────┬────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────┐
│            Inventory.Infrastructure                      │
│        (Data Access & External Services)                │
│  - DbContext, Repositories, Stored Procedures           │
└────────────────────────┬────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────┐
│              SQL Server Database                         │
│         (Persistence Layer)                             │
└─────────────────────────────────────────────────────────┘
```

### 1.2 Layered Architecture Responsibilities

| Layer | Responsibility | Dependencies |
|-------|----------------|--------------|
| **Inventory.API** | HTTP request handling, routing, middleware, swagger docs | Application, Shared |
| **Inventory.Application** | Business logic orchestration, DTOs, validation, mapping | Domain, Shared |
| **Inventory.Domain** | Core business entities, interfaces, domain rules | None (Independent) |
| **Inventory.Infrastructure** | Database access, EF Core config, repositories | Domain, Shared |
| **Inventory.Shared** | Cross-cutting concerns, constants, options | None |

---

## 2. Technology Stack

### 2.1 Runtime & Framework
| Component | Version | Purpose |
|-----------|---------|---------|
| .NET | 10 (LTS) | Runtime environment |
| C# | 13 | Programming language |
| ASP.NET Core | 10 | Web framework |
| Entity Framework Core | Latest | ORM for data access |

### 2.2 Key Libraries & Packages
```
Core Libraries:
├─ Asp.Versioning.Mvc.ApiExplorer (API versioning)
├─ AutoMapper (Object mapping)
├─ FluentValidation (Input validation)
├─ Serilog (Structured logging)
├─ Microsoft.AspNetCore.Authentication.JwtBearer (JWT auth)
└─ Microsoft.EntityFrameworkCore.SqlServer (SQL Server support)

Testing Libraries:
├─ xUnit or MSTest (Unit testing)
├─ Moq (Mocking)
└─ FluentAssertions (Assertion library)

Documentation:
└─ Swagger/OpenAPI (API documentation)
```

### 2.3 Database & Infrastructure
| Component | Version | Purpose |
|-----------|---------|---------|
| SQL Server | 2022 (or 2019+) | Relational database |
| EF Core | Latest | Data access abstraction |
| Stored Procedures | T-SQL | Complex queries & performance |
| Docker | Latest | Containerization |

---

## 3. Data Model & Database Schema

### 3.1 Entity Relationship Diagram

```
┌──────────────────┐         ┌──────────────────┐
│   Categories     │         │    Suppliers     │
├──────────────────┤         ├──────────────────┤
│ Id (PK)          │         │ Id (PK)          │
│ Name             │         │ Name             │
│ Description      │         │ Phone            │
└────────┬─────────┘         │ Email            │
         │                   │ GSTNumber        │
         │ 1..N              │ Address          │
         │                   └────────┬─────────┘
         │                          1..N
         │                            │
         └────────┬──────────────────┘
                  │
                  ▼
        ┌──────────────────┐
        │    Products      │
        ├──────────────────┤
        │ Id (PK)          │
        │ SKU (UNIQUE)     │
        │ Barcode          │
        │ Name             │
        │ Description      │
        │ CategoryId (FK)  │
        │ SupplierId (FK)  │
        │ UnitPrice        │
        │ CostPrice        │
        │ Quantity         │
        │ MinimumStock     │
        │ MaximumStock     │
        │ ReorderLevel     │
        │ IsActive         │
        │ CreatedBy        │
        │ CreatedDate      │
        │ ModifiedBy       │
        │ ModifiedDate     │
        └────────┬─────────┘
                 │
                 │ 1..N
                 │
        ┌────────▼──────────────┐
        │ InventoryTransactions  │
        ├────────────────────────┤
        │ Id (PK)                │
        │ ProductId (FK)         │
        │ TransactionType        │
        │ Quantity               │
        │ PreviousStock          │
        │ CurrentStock           │
        │ ReferenceNumber        │
        │ Remarks                │
        │ CreatedBy              │
        │ CreatedDate            │
        └────────────────────────┘
```

### 3.2 Table Specifications

#### Categories Table
```sql
CREATE TABLE dbo.Categories (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    Description NVARCHAR(500) NULL
);
```
- **Purpose:** Organize products into logical groupings
- **Indexing:** Primary key on Id
- **Retention:** Permanent unless soft delete implemented

#### Suppliers Table
```sql
CREATE TABLE dbo.Suppliers (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    Phone NVARCHAR(50) NULL,
    Email NVARCHAR(200) NULL,
    GSTNumber NVARCHAR(50) NULL,
    Address NVARCHAR(500) NULL
);
```
- **Purpose:** Maintain supplier relationship information
- **Indexing:** Primary key on Id
- **Validation:** Email format, phone format

#### Products Table
```sql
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
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(Id),
    CONSTRAINT FK_Products_Suppliers FOREIGN KEY (SupplierId) REFERENCES dbo.Suppliers(Id)
);
```
- **Audit Trail:** CreatedBy, CreatedDate, ModifiedBy, ModifiedDate
- **Stock Rules:** MinimumStock, MaximumStock, ReorderLevel
- **Constraints:** SKU uniqueness, foreign keys for referential integrity

#### InventoryTransactions Table
```sql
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
    CONSTRAINT FK_InventoryTransactions_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(Id)
);
```
- **Purpose:** Complete audit trail of all inventory movements
- **Immutable:** Transactions cannot be deleted, only viewed
- **Transaction Types:** Purchase, Sale, Adjustment, Return, Damage

### 3.3 Indexing Strategy

```sql
-- Frequently queried columns
CREATE INDEX IX_Products_CategoryId ON dbo.Products(CategoryId);
CREATE INDEX IX_Products_SupplierId ON dbo.Products(SupplierId);
CREATE INDEX IX_Products_IsActive ON dbo.Products(IsActive);
CREATE INDEX IX_Products_SKU ON dbo.Products(SKU);
CREATE INDEX IX_InventoryTransactions_ProductId ON dbo.InventoryTransactions(ProductId);
CREATE INDEX IX_InventoryTransactions_CreatedDate ON dbo.InventoryTransactions(CreatedDate);

-- Composite indexes for common queries
CREATE INDEX IX_Products_Category_Active ON dbo.Products(CategoryId, IsActive);
```

---

## 4. API Specification

### 4.1 Base URL & Versioning
```
Base URL: https://api.company.com/api/v1
Versioning: URL-based (v1, v2, v3...)
Protocol: HTTPS/TLS 1.3
Content-Type: application/json
```

### 4.2 API Response Format

#### Success Response (HTTP 200)
```json
{
  "statusCode": 200,
  "message": "Operation successful",
  "data": {
    "id": 1,
    "name": "Product Name",
    ...
  },
  "timestamp": "2026-07-09T10:30:00Z"
}
```

#### Paginated Response (HTTP 200)
```json
{
  "statusCode": 200,
  "message": "Products retrieved successfully",
  "data": [
    { "id": 1, "name": "Product 1" },
    { "id": 2, "name": "Product 2" }
  ],
  "pageNumber": 1,
  "pageSize": 10,
  "totalCount": 25,
  "totalPages": 3,
  "timestamp": "2026-07-09T10:30:00Z"
}
```

#### Error Response (HTTP 4xx/5xx)
```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "errors": [
    {
      "field": "name",
      "message": "Name is required"
    }
  ],
  "timestamp": "2026-07-09T10:30:00Z"
}
```

### 4.3 API Endpoints

#### Products Endpoints
```
GET    /api/v1/products              - List all products (paginated)
GET    /api/v1/products/{id}         - Get product by ID
POST   /api/v1/products              - Create new product
PUT    /api/v1/products/{id}         - Update product
DELETE /api/v1/products/{id}         - Delete product
GET    /api/v1/products/search       - Search products
GET    /api/v1/products/low-stock    - Get low stock alerts
```

#### Categories Endpoints
```
GET    /api/v1/categories            - List all categories
GET    /api/v1/categories/{id}       - Get category by ID
POST   /api/v1/categories            - Create category
PUT    /api/v1/categories/{id}       - Update category
DELETE /api/v1/categories/{id}       - Delete category
```

#### Suppliers Endpoints
```
GET    /api/v1/suppliers             - List all suppliers
GET    /api/v1/suppliers/{id}        - Get supplier by ID
POST   /api/v1/suppliers             - Create supplier
PUT    /api/v1/suppliers/{id}        - Update supplier
DELETE /api/v1/suppliers/{id}        - Delete supplier
```

#### Inventory Transactions Endpoints
```
GET    /api/v1/inventory-transactions      - List transactions (paginated)
GET    /api/v1/inventory-transactions/{id} - Get transaction by ID
POST   /api/v1/inventory-transactions      - Record new transaction
GET    /api/v1/products/{id}/transactions  - Get product's transaction history
```

#### Authentication Endpoints
```
POST   /api/v1/auth/login             - User authentication
POST   /api/v1/auth/refresh-token     - Refresh JWT token
POST   /api/v1/auth/logout            - User logout
```

#### Health Endpoints
```
GET    /health                        - Service health status
GET    /health/ready                  - Readiness check
GET    /health/live                   - Liveness check
```

### 4.4 Authentication & Authorization

#### JWT Token Structure
```
Header:
{
  "alg": "HS256",
  "typ": "JWT"
}

Payload:
{
  "sub": "user123",
  "email": "user@company.com",
  "roles": ["Manager"],
  "iat": 1625000000,
  "exp": 1625003600,
  "iss": "InventoryService",
  "aud": "InventoryClients"
}

Signature: HMACSHA256(base64UrlEncode(header) + "." + base64UrlEncode(payload), secret)
```

#### Token Configuration
```json
{
  "Jwt": {
    "Key": "super-secret-key-min-32-chars",
    "Issuer": "InventoryService",
    "Audience": "InventoryClients",
    "ExpiryMinutes": 60
  }
}
```

#### Authorization Headers
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

#### Role-Based Permissions
```
Admin:     Full system access
Manager:   Full inventory operations
User:      Read + limited write
Viewer:    Read-only access
```

---

## 5. Core Services Architecture

### 5.1 Application Services (Business Logic Layer)

#### ProductService
```csharp
public interface IProductService
{
    Task<ProductDto> GetProductByIdAsync(int id);
    Task<PaginatedResponse<ProductDto>> GetProductsAsync(int pageNumber, int pageSize);
    Task<ProductDto> CreateProductAsync(CreateProductRequest request);
    Task<ProductDto> UpdateProductAsync(int id, UpdateProductRequest request);
    Task DeleteProductAsync(int id);
    Task<IEnumerable<ProductDto>> GetLowStockProductsAsync();
}
```

**Responsibilities:**
- Product CRUD operations
- SKU uniqueness validation
- Stock level validation
- Price validation
- Audit trail management

#### InventoryTransactionService
```csharp
public interface IInventoryTransactionService
{
    Task<InventoryTransactionDto> RecordTransactionAsync(CreateTransactionRequest request);
    Task<PaginatedResponse<InventoryTransactionDto>> GetProductTransactionsAsync(
        int productId, int pageNumber, int pageSize);
    Task UpdateProductQuantityAsync(int productId, int quantity, string transactionType);
}
```

**Responsibilities:**
- Transaction recording
- Stock quantity updates
- Previous/current stock tracking
- Transaction history retrieval
- Validation of transaction types

#### CategoryService & SupplierService
```csharp
public interface ICategoryService
{
    Task<CategoryDto> GetCategoryByIdAsync(int id);
    Task<IEnumerable<CategoryDto>> GetAllCategoriesAsync();
    Task<CategoryDto> CreateCategoryAsync(CreateCategoryRequest request);
    Task<CategoryDto> UpdateCategoryAsync(int id, UpdateCategoryRequest request);
    Task DeleteCategoryAsync(int id);
}

public interface ISupplierService
{
    Task<SupplierDto> GetSupplierByIdAsync(int id);
    Task<IEnumerable<SupplierDto>> GetAllSuppliersAsync();
    Task<SupplierDto> CreateSupplierAsync(CreateSupplierRequest request);
    Task<SupplierDto> UpdateSupplierAsync(int id, UpdateSupplierRequest request);
    Task DeleteSupplierAsync(int id);
}
```

### 5.2 Repository Pattern

```csharp
public interface IRepository<T> where T : class
{
    Task<T> GetByIdAsync(int id);
    Task<IEnumerable<T>> GetAllAsync();
    Task<T> AddAsync(T entity);
    Task<T> UpdateAsync(T entity);
    Task DeleteAsync(int id);
    Task<int> SaveChangesAsync();
}

public interface IProductRepository : IRepository<Product>
{
    Task<Product> GetBySkuAsync(string sku);
    Task<IEnumerable<Product>> GetByCategoryAsync(int categoryId);
    Task<IEnumerable<Product>> GetLowStockProductsAsync();
}
```

**Implementation Pattern:**
- Generic repository for standard CRUD
- Specialized repositories for complex queries
- Stored procedure integration for performance-critical operations

### 5.3 Unit of Work Pattern

```csharp
public interface IUnitOfWork : IDisposable
{
    IProductRepository Products { get; }
    ICategoryRepository Categories { get; }
    ISupplierRepository Suppliers { get; }
    IInventoryTransactionRepository Transactions { get; }
    
    Task<int> SaveChangesAsync();
    Task<int> BeginTransactionAsync();
    Task<int> CommitAsync();
    Task<int> RollbackAsync();
}
```

---

## 6. Data Access & ORM Strategy

### 6.1 Entity Framework Core Configuration

#### DbContext Setup
```csharp
public class InventoryDbContext : DbContext
{
    public DbSet<Product> Products { get; set; }
    public DbSet<Category> Categories { get; set; }
    public DbSet<Supplier> Suppliers { get; set; }
    public DbSet<InventoryTransaction> Transactions { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        // Configure entities, relationships, constraints
        modelBuilder.Entity<Product>()
            .HasKey(p => p.Id);
        
        modelBuilder.Entity<Product>()
            .HasOne(p => p.Category)
            .WithMany(c => c.Products)
            .HasForeignKey(p => p.CategoryId);
        
        // Add other configurations
    }
}
```

### 6.2 Stored Procedures for Performance

#### Get Products with Pagination
```sql
CREATE PROCEDURE sp_GetProducts
    @PageNumber INT,
    @PageSize INT
AS
BEGIN
    SELECT * FROM dbo.Products
    WHERE IsActive = 1
    ORDER BY CreatedDate DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY
END
```

#### Record Inventory Transaction
```sql
CREATE PROCEDURE sp_RecordInventoryTransaction
    @ProductId INT,
    @TransactionType NVARCHAR(50),
    @Quantity INT,
    @ReferenceNumber NVARCHAR(100),
    @Remarks NVARCHAR(500),
    @CreatedBy NVARCHAR(100)
AS
BEGIN
    BEGIN TRANSACTION
    
    DECLARE @PreviousStock INT
    
    -- Get current stock
    SELECT @PreviousStock = Quantity FROM dbo.Products WHERE Id = @ProductId
    
    -- Update product quantity
    UPDATE dbo.Products
    SET Quantity = Quantity + CASE WHEN @TransactionType IN ('Purchase', 'Return') THEN @Quantity ELSE -@Quantity END
    WHERE Id = @ProductId
    
    -- Record transaction
    INSERT INTO dbo.InventoryTransactions
    (ProductId, TransactionType, Quantity, PreviousStock, CurrentStock, ReferenceNumber, Remarks, CreatedBy, CreatedDate)
    VALUES (@ProductId, @TransactionType, @Quantity, @PreviousStock, 
            @PreviousStock + CASE WHEN @TransactionType IN ('Purchase', 'Return') THEN @Quantity ELSE -@Quantity END,
            @ReferenceNumber, @Remarks, @CreatedBy, GETUTCDATE())
    
    COMMIT TRANSACTION
END
```

### 6.3 EF Core Query Integration

```csharp
public async Task<IEnumerable<Product>> GetLowStockProductsAsync()
{
    return await _context.Products
        .FromSqlInterpolated($"EXEC sp_GetLowStockProducts")
        .ToListAsync();
}
```

---

## 7. Validation Framework

### 7.1 FluentValidation Implementation

#### ProductValidator
```csharp
public class ProductCreateValidator : AbstractValidator<CreateProductRequest>
{
    public ProductCreateValidator()
    {
        RuleFor(x => x.Name)
            .NotEmpty().WithMessage("Product name is required")
            .Length(3, 200).WithMessage("Name must be between 3 and 200 characters");
        
        RuleFor(x => x.SKU)
            .NotEmpty().WithMessage("SKU is required")
            .Matches(@"^[A-Z0-9-]+$").WithMessage("SKU must contain only uppercase letters, numbers, and hyphens");
        
        RuleFor(x => x.UnitPrice)
            .GreaterThan(0).WithMessage("Unit price must be greater than 0");
        
        RuleFor(x => x.CostPrice)
            .GreaterThan(0).WithMessage("Cost price must be greater than 0");
        
        RuleFor(x => x.CategoryId)
            .GreaterThan(0).WithMessage("Category is required");
        
        RuleFor(x => x.SupplierId)
            .GreaterThan(0).WithMessage("Supplier is required");
    }
}

public class SupplierValidator : AbstractValidator<CreateSupplierRequest>
{
    public SupplierValidator()
    {
        RuleFor(x => x.Name)
            .NotEmpty().WithMessage("Supplier name is required");
        
        RuleFor(x => x.Email)
            .EmailAddress().When(x => !string.IsNullOrEmpty(x.Email));
        
        RuleFor(x => x.Phone)
            .Matches(@"^\+?[\d\s-]+$").When(x => !string.IsNullOrEmpty(x.Phone));
        
        RuleFor(x => x.GSTNumber)
            .Matches(@"^\d{2}[A-Z]{5}\d{4}[A-Z]{1}[A-Z\d]{1}Z\d{1}$")
            .When(x => !string.IsNullOrEmpty(x.GSTNumber))
            .WithMessage("Invalid GST Number format");
    }
}
```

### 7.2 Custom Validation Rules

```csharp
public class TransactionValidator : AbstractValidator<CreateTransactionRequest>
{
    private readonly IProductService _productService;
    
    public TransactionValidator(IProductService productService)
    {
        _productService = productService;
        
        RuleFor(x => x.Quantity)
            .GreaterThan(0).WithMessage("Quantity must be greater than 0");
        
        RuleFor(x => x.TransactionType)
            .IsInEnum().WithMessage("Invalid transaction type");
        
        RuleFor(x => x.ProductId)
            .MustAsync(async (id, _) => await ProductExistsAsync(id))
            .WithMessage("Product not found");
        
        RuleFor(x => x)
            .MustAsync(ValidateSufficientStockAsync)
            .When(x => x.TransactionType == TransactionType.Sale)
            .WithMessage("Insufficient stock for sale");
    }
    
    private async Task<bool> ProductExistsAsync(int productId)
    {
        return await _productService.GetProductByIdAsync(productId) != null;
    }
    
    private async Task<bool> ValidateSufficientStockAsync(CreateTransactionRequest request, CancellationToken ct)
    {
        var product = await _productService.GetProductByIdAsync(request.ProductId);
        return product.Quantity >= request.Quantity;
    }
}
```

---

## 8. Logging & Monitoring

### 8.1 Serilog Configuration

```json
{
  "Serilog": {
    "MinimumLevel": "Information",
    "WriteTo": [
      {
        "Name": "Console",
        "Args": {
          "theme": "Serilog.Sinks.SystemConsole.Themes.AnsiConsoleTheme::Code, Serilog.Sinks.Console",
          "outputTemplate": "[{Timestamp:yyyy-MM-dd HH:mm:ss.fff zzz}] [{Level:u3}] {Message:lj}{NewLine}{Exception}"
        }
      },
      {
        "Name": "File",
        "Args": {
          "path": "logs/inventory-.txt",
          "rollingInterval": "Day",
          "outputTemplate": "{Timestamp:yyyy-MM-dd HH:mm:ss.fff zzz} [{Level:u3}] {Message:lj}{NewLine}{Exception}"
        }
      }
    ],
    "Enrich": [
      "FromLogContext",
      "WithMachineName",
      "WithThreadId",
      "WithEnvironmentName"
    ]
  }
}
```

### 8.2 Structured Logging

```csharp
_logger.LogInformation("Product created successfully. ProductId: {ProductId}, SKU: {SKU}, CreatedBy: {CreatedBy}", 
    product.Id, product.SKU, userId);

_logger.LogError(exception, "Error recording inventory transaction. ProductId: {ProductId}, Quantity: {Quantity}", 
    request.ProductId, request.Quantity);

_logger.LogWarning("Low stock alert: Product {ProductId} stock level: {CurrentStock} below reorder level: {ReorderLevel}",
    product.Id, product.Quantity, product.ReorderLevel);
```

### 8.3 Performance Monitoring

```csharp
public class PerformanceLoggingMiddleware
{
    public async Task InvokeAsync(HttpContext context)
    {
        var stopwatch = Stopwatch.StartNew();
        
        await _next(context);
        
        stopwatch.Stop();
        
        _logger.LogInformation(
            "HTTP {Method} {Path} completed in {ElapsedMilliseconds}ms with status {StatusCode}",
            context.Request.Method,
            context.Request.Path,
            stopwatch.ElapsedMilliseconds,
            context.Response.StatusCode);
    }
}
```

---

## 9. Exception Handling Strategy

### 9.1 Global Exception Handler Middleware

```csharp
public class GlobalExceptionHandlerMiddleware
{
    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (Exception exception)
        {
            await HandleExceptionAsync(context, exception);
        }
    }
    
    private static Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        context.Response.ContentType = "application/json";
        
        var response = new ApiErrorResponse();
        
        switch (exception)
        {
            case ValidationException ve:
                context.Response.StatusCode = StatusCodes.Status400BadRequest;
                response.StatusCode = 400;
                response.Message = "Validation failed";
                response.Errors = ve.Errors.Select(e => new { field = e.PropertyName, message = e.ErrorMessage });
                break;
            
            case NotFoundException nfe:
                context.Response.StatusCode = StatusCodes.Status404NotFound;
                response.StatusCode = 404;
                response.Message = nfe.Message;
                break;
            
            case UnauthorizedAccessException:
                context.Response.StatusCode = StatusCodes.Status401Unauthorized;
                response.StatusCode = 401;
                response.Message = "Unauthorized";
                break;
            
            case ForbiddenException:
                context.Response.StatusCode = StatusCodes.Status403Forbidden;
                response.StatusCode = 403;
                response.Message = "Access forbidden";
                break;
            
            default:
                context.Response.StatusCode = StatusCodes.Status500InternalServerError;
                response.StatusCode = 500;
                response.Message = "Internal server error";
                break;
        }
        
        return context.Response.WriteAsJsonAsync(response);
    }
}
```

### 9.2 Custom Exceptions

```csharp
public class NotFoundException : Exception
{
    public NotFoundException(string message) : base(message) { }
}

public class ValidationException : Exception
{
    public IEnumerable<ValidationFailure> Errors { get; }
    
    public ValidationException(IEnumerable<ValidationFailure> errors)
    {
        Errors = errors;
    }
}

public class ForbiddenException : Exception
{
    public ForbiddenException(string message) : base(message) { }
}
```

---

## 10. Testing Strategy

### 10.1 Unit Testing Structure

```csharp
public class ProductServiceTests
{
    private readonly Mock<IProductRepository> _mockRepository;
    private readonly IMapper _mapper;
    private readonly ProductService _service;
    
    public ProductServiceTests()
    {
        _mockRepository = new Mock<IProductRepository>();
        _mapper = MapperConfiguration();
        _service = new ProductService(_mockRepository.Object, _mapper);
    }
    
    [Fact]
    public async Task GetProductById_WithValidId_ReturnsProductDto()
    {
        // Arrange
        var productId = 1;
        var expectedProduct = new Product { Id = productId, Name = "Test Product" };
        _mockRepository.Setup(r => r.GetByIdAsync(productId))
            .ReturnsAsync(expectedProduct);
        
        // Act
        var result = await _service.GetProductByIdAsync(productId);
        
        // Assert
        Assert.NotNull(result);
        Assert.Equal("Test Product", result.Name);
    }
}
```

### 10.2 Test Coverage Goals
- Unit Tests: > 80% code coverage
- Integration Tests: Critical paths and edge cases
- Performance Tests: API response time < 200ms (p95)
- Security Tests: OWASP Top 10 vulnerabilities

---

## 11. Deployment & DevOps

### 11.1 Docker Configuration

```dockerfile
FROM mcr.microsoft.com/dotnet/aspnet:10 AS base
WORKDIR /app
EXPOSE 80 443

FROM mcr.microsoft.com/dotnet/sdk:10 AS build
WORKDIR /src
COPY . .
RUN dotnet restore
RUN dotnet build -c Release -o /app/build

FROM build AS publish
RUN dotnet publish -c Release -o /app/publish

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "Inventory.API.dll"]
```

### 11.2 Docker Compose

```yaml
version: '3.8'
services:
  inventory-api:
    build: .
    ports:
      - "5000:80"
    environment:
      - ConnectionStrings__InventoryDb=Server=mssql;Database=InventoryDb;User Id=sa;Password=YourStrong!Passw0rd
    depends_on:
      - mssql
  
  mssql:
    image: mcr.microsoft.com/mssql/server:2022-latest
    environment:
      - SA_PASSWORD=YourStrong!Passw0rd
      - ACCEPT_EULA=Y
    ports:
      - "1433:1433"
    volumes:
      - sqldata:/var/opt/mssql

volumes:
  sqldata:
```

### 11.3 CI/CD Pipeline

**Build Stage:**
- Restore NuGet packages
- Compile code
- Run unit tests
- Perform code analysis (SonarQube)

**Test Stage:**
- Run integration tests
- Performance testing
- Security scanning

**Deploy Stage:**
- Build Docker image
- Push to container registry
- Deploy to staging environment
- Run smoke tests
- Deploy to production (blue-green)

---

## 12. Security Considerations

### 12.1 Authentication & Authorization
- JWT token-based authentication
- Role-based access control (RBAC)
- Token expiration and refresh mechanisms
- Secure key storage (Azure Key Vault)

### 12.2 Data Protection
- HTTPS/TLS 1.3 for data in transit
- Sensitive data encryption at rest (SQL Server TDE)
- Password hashing (bcrypt)
- SQL Server Transparent Data Encryption (TDE)

### 12.3 Input Validation
- All user inputs validated using FluentValidation
- Type checking and range validation
- SQL injection prevention via parameterized queries
- XSS prevention through output encoding

### 12.4 Rate Limiting & DDoS Protection
```csharp
services.AddRateLimiter(options =>
{
    options.AddFixedWindowLimiter(
        policyName: "fixed",
        options => options.PermitLimit = 100);
});
```

---

## 13. Performance Optimization

### 13.1 Caching Strategy
```csharp
// In-memory caching for frequently accessed data
services.AddMemoryCache();

// Distributed caching (Redis) for scalability
services.AddStackExchangeRedisCache(options =>
{
    options.Configuration = Configuration.GetConnectionString("Redis");
});
```

### 13.2 Database Optimization
- Proper indexing on frequently queried columns
- Query optimization using EXPLAIN plans
- Connection pooling: Min 5, Max 100 connections
- Asynchronous database operations

### 13.3 API Response Optimization
- Response pagination (default 10, max 100 items)
- Data projection (select only required fields)
- Compression (gzip)

---

## 14. Monitoring & Alerting

### 14.1 Key Metrics
```
API Metrics:
- Request count per endpoint
- Response time (p50, p95, p99)
- Error rate
- Exception types and frequency

Database Metrics:
- Query execution time
- Connection pool utilization
- Lock wait times
- Deadlock detection

Business Metrics:
- Low stock alerts triggered
- Inventory transaction volume
- Data consistency checks
```

### 14.2 Alerting Rules
```yaml
alerts:
  - name: HighErrorRate
    threshold: > 1%
    action: Page on-call engineer
  
  - name: SlowQueryExecution
    threshold: > 1000ms
    action: Log and investigate
  
  - name: DatabaseConnectionPoolExhausted
    threshold: > 80%
    action: Immediate escalation
```

---

## 15. Scalability Considerations

### 15.1 Horizontal Scaling
- Stateless API design for easy load balancing
- Session management via external cache (Redis)
- Database read replicas for reporting queries

### 15.2 Vertical Scaling
- Asynchronous processing for long-running operations
- Background job processing (Hangfire/Quartz)
- Database query optimization

### 15.3 Database Scaling
- Partitioning of InventoryTransactions table by date
- Archive old transaction records to separate storage
- Query optimization and materialized views

---

## 16. API Documentation

### 16.1 Swagger/OpenAPI Configuration
```csharp
services.AddSwaggerGen(options =>
{
    options.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "Inventory Management API",
        Version = "v1.0.0",
        Description = "Comprehensive inventory management microservice",
        Contact = new OpenApiContact { Email = "support@company.com" }
    });
    
    var xmlFile = $"{Assembly.GetExecutingAssembly().GetName().Name}.xml";
    var xmlPath = Path.Combine(AppContext.BaseDirectory, xmlFile);
    options.IncludeXmlComments(xmlPath);
});
```

### 16.2 XML Documentation
```csharp
/// <summary>
/// Retrieves a product by its unique identifier.
/// </summary>
/// <param name="id">The product ID</param>
/// <returns>Product details if found</returns>
/// <response code="200">Product retrieved successfully</response>
/// <response code="404">Product not found</response>
[HttpGet("{id}")]
public async Task<IActionResult> GetProduct(int id)
```

---

## 17. Configuration Management

### 17.1 Appsettings Structure
```json
{
  "ConnectionStrings": {
    "InventoryDb": "..."
  },
  "Jwt": {
    "Key": "...",
    "Issuer": "...",
    "Audience": "...",
    "ExpiryMinutes": 60
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information"
    }
  },
  "Features": {
    "EnableLowStockAlerts": true,
    "MaxPageSize": 100,
    "DefaultPageSize": 10
  }
}
```

### 17.2 Environment-Specific Configuration
```
appsettings.json           - Common settings
appsettings.Development.json - Development overrides
appsettings.Staging.json   - Staging overrides
appsettings.Production.json - Production overrides
```

---

## 18. Version Control & Code Standards

### 18.1 Git Branching Strategy
```
main               - Production-ready code
develop            - Integration branch
feature/*          - Feature development
bugfix/*           - Bug fixes
hotfix/*           - Production emergency fixes
```

### 18.2 Code Standards
- C# coding standards (PascalCase for classes/methods, camelCase for variables)
- Comments for complex logic
- SOLID principles adherence
- DRY (Don't Repeat Yourself) principle
- Meaningful naming conventions

---

## 19. Disaster Recovery & Backup Strategy

### 19.1 Backup Policy
- **Frequency:** Daily at 02:00 UTC
- **Retention:** 30 days
- **Location:** Separate geographic region
- **Verification:** Weekly restore tests

### 19.2 Recovery Procedures
- **RTO (Recovery Time Objective):** < 4 hours
- **RPO (Recovery Point Objective):** < 1 hour
- **Failover mechanism:** Automated to standby database
- **Communication plan:** Escalation matrix defined

---

## 20. Approval & Sign-Off

| Role | Name | Date | Signature |
|------|------|------|-----------|
| Technical Lead | TBD | | |
| Architecture Lead | TBD | | |
| DevOps Lead | TBD | | |
| Security Lead | TBD | | |
| DBA Lead | TBD | | |

---

**Document End**

*For technical clarifications, contact the Backend Engineering Team.*
