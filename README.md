# Inventory Management Microservice

A production-ready Inventory Management microservice built with ASP.NET Core 10, Clean Architecture, EF Core, SQL Server stored procedures, JWT authentication, Serilog, Swagger, API versioning, health checks, and unit tests.

## Solution Structure

- src/Inventory.API – Web API host and controllers
- src/Inventory.Application – Application services, interfaces, DTOs, validators
- src/Inventory.Domain – Domain entities
- src/Inventory.Infrastructure – EF Core DbContext, repositories, DI
- src/Inventory.Shared – Shared contracts and options
- tests/Inventory.UnitTests – Unit tests

## Features

- CRUD for products, categories, and suppliers
- Inventory stock operations with transaction history
- Stored procedure-based repository layer using EF Core `FromSqlInterpolated`
- JWT authentication with role-based authorization
- FluentValidation, AutoMapper, Serilog, Swagger, API versioning, health checks
- Global exception handling and standardized API responses

## Prerequisites

- .NET 10 SDK
- Docker Desktop (optional, for SQL Server and API containers)
- SQL Server 2022 (or Docker)

## Running Locally

1. Restore packages:
   `dotnet restore`
2. Update the connection string in `src/Inventory.API/appsettings.json`
3. Run the API:
   `dotnet run --project src/Inventory.API/Inventory.API.csproj`
4. Open Swagger at:
   `http://localhost:5000/swagger`

## Database Setup

The solution uses SQL Server stored procedures. Create the database and procedures before running the API.

Example SQL script:

```sql
CREATE DATABASE InventoryDb;
GO
USE InventoryDb;
GO
```

Add the stored procedures listed in the repository documentation or create them in SQL Server Management Studio.

## Docker

Run the full stack:

```bash
docker compose up --build
```

## Authentication

Use the login endpoint to obtain a JWT token:

`POST /api/v1/auth/login`

Example credentials:
- admin / Password123!
- manager / Password123!
- staff / Password123!

## API Documentation

Swagger is enabled in development mode.

- Swagger UI: `http://localhost:5000/swagger`
- Base API URL: `http://localhost:5000/api/v1`
- Authentication: bearer JWT required for all protected endpoints.

### Authorization Header Example

Use the `Authorization` header with the bearer token returned from `/api/v1/auth/login`:

```http
GET /api/v1/products HTTP/1.1
Host: localhost:5000
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### API Endpoints

| Path | Method | Purpose |
|------|--------|---------|
| `/api/v1/auth/login` | POST | Authenticate and receive JWT token |
| `/api/v1/products` | GET | List products |
| `/api/v1/products/{id}` | GET | Get product by ID |
| `/api/v1/products` | POST | Create a product |
| `/api/v1/products` | PUT | Update a product |
| `/api/v1/products/{id}` | DELETE | Delete a product |
| `/api/v1/products/search?term={term}` | GET | Search products |
| `/api/v1/categories` | GET | List categories |
| `/api/v1/categories/{id}` | GET | Get category by ID |
| `/api/v1/categories` | POST | Create a category |
| `/api/v1/categories` | PUT | Update a category |
| `/api/v1/categories/{id}` | DELETE | Delete a category |
| `/api/v1/suppliers` | GET | List suppliers |
| `/api/v1/suppliers/{id}` | GET | Get supplier by ID |
| `/api/v1/suppliers` | POST | Create a supplier |
| `/api/v1/suppliers` | PUT | Update a supplier |
| `/api/v1/suppliers/{id}` | DELETE | Delete a supplier |
| `/api/v1/inventory/add-stock` | POST | Add stock for a product |
| `/api/v1/inventory/remove-stock` | POST | Remove stock for a product |
| `/api/v1/inventory/adjust-stock` | POST | Adjust stock for a product |
| `/api/v1/inventory/history/{productId}` | GET | Get inventory history for a product |
| `/health` | GET | Health check |

### Example Request Payloads

#### Login
```json
{
  "username": "admin",
  "password": "Password123!"
}
```

#### Create Product
```json
{
  "sku": "PROD-001",
  "barcode": "1234567890123",
  "name": "Wireless Keyboard",
  "description": "Compact wireless keyboard",
  "categoryId": 1,
  "supplierId": 1,
  "unitPrice": 49.99,
  "costPrice": 30.00,
  "quantity": 100,
  "minimumStock": 10,
  "maximumStock": 200,
  "reorderLevel": 20,
  "isActive": true,
  "createdBy": "admin"
}
```

#### Update Product
```json
{
  "id": 1,
  "sku": "PROD-001",
  "barcode": "1234567890123",
  "name": "Wireless Keyboard",
  "description": "Compact wireless keyboard",
  "categoryId": 1,
  "supplierId": 1,
  "unitPrice": 49.99,
  "costPrice": 30.00,
  "quantity": 120,
  "minimumStock": 10,
  "maximumStock": 200,
  "reorderLevel": 20,
  "isActive": true,
  "modifiedBy": "admin"
}
```

#### Create Category
```json
{
  "name": "Electronics",
  "description": "Electronic devices and accessories"
}
```

#### Create Supplier
```json
{
  "name": "Acme Supplies",
  "phone": "+1-555-0100",
  "email": "sales@acmesupplies.com",
  "gstNumber": "27AABCU9603R1ZV",
  "address": "123 Supply St, Warehouse District"
}
```

#### Inventory Operations
Add stock:
`POST /api/v1/inventory/add-stock?productId=1&quantity=50&referenceNumber=PO-123&createdBy=admin`

Remove stock:
`POST /api/v1/inventory/remove-stock?productId=1&quantity=10&referenceNumber=RS-456&createdBy=admin`

Adjust stock:
`POST /api/v1/inventory/adjust-stock?productId=1&quantity=120&referenceNumber=ADJ-789&createdBy=admin`

#### Inventory History
`GET /api/v1/inventory/history/1`

## Testing

Run the tests:

```bash
dotnet test tests/Inventory.UnitTests/Inventory.UnitTests.csproj
```
