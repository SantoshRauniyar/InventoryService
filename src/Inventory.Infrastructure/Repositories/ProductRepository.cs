using Inventory.Application.Interfaces;
using Inventory.Shared.Dtos;
using Microsoft.EntityFrameworkCore;
using Inventory.Infrastructure.Persistence;
using System.Data;
using System.Data.Common;

namespace Inventory.Infrastructure.Repositories;

/// <summary>
/// Repository that executes stored procedures for products.
/// </summary>
public class ProductRepository : IProductRepository
{
    private readonly InventoryDbContext _context;

    public ProductRepository(InventoryDbContext context)
    {
        _context = context;
    }

    public async Task<IReadOnlyList<ProductSpResult>> GetAllAsync(CancellationToken cancellationToken)
    {
        return await ExecuteProductReadAsync("sp_Product_GetAll", null, cancellationToken);
    }

    public async Task<ProductSpResult?> GetByIdAsync(int id, CancellationToken cancellationToken)
    {
        var results = await ExecuteProductReadAsync("sp_Product_GetById", id, cancellationToken);
        return results.FirstOrDefault();
    }

    public async Task<ProductSpResult> CreateAsync(ProductCreateDto request, CancellationToken cancellationToken)
    {
        request.Barcode = Guid.NewGuid().ToString();
        var results = await ExecuteProductProcedureAsync("sp_Product_Create", [
            ("@SKU", request.SKU),
            ("@Barcode", request.Barcode),
            ("@Name", request.Name),
            ("@Description", request.Description),
            ("@CategoryId", request.CategoryId),
            ("@SupplierId", request.SupplierId),
            ("@UnitPrice", request.UnitPrice),
            ("@CostPrice", request.CostPrice),
            ("@Quantity", request.Quantity),
            ("@MinimumStock", request.MinimumStock),
            ("@MaximumStock", request.MaximumStock),
            ("@ReorderLevel", request.ReorderLevel),
            ("@IsActive", request.IsActive),
            ("@CreatedBy", request.CreatedBy)
        ], cancellationToken);

        return results.First();
    }

    public async Task<ProductSpResult> UpdateAsync(ProductUpdateDto request, CancellationToken cancellationToken)
    {
        var results = await _context.Set<ProductSpResult>()
            .FromSqlInterpolated($"EXEC sp_Product_Update @Id = {request.Id}, @SKU = {request.SKU}, @Barcode = {request.Barcode}, @Name = {request.Name}, @Description = {request.Description}, @CategoryId = {request.CategoryId}, @SupplierId = {request.SupplierId}, @UnitPrice = {request.UnitPrice}, @CostPrice = {request.CostPrice}, @Quantity = {request.Quantity}, @MinimumStock = {request.MinimumStock}, @MaximumStock = {request.MaximumStock}, @ReorderLevel = {request.ReorderLevel}, @IsActive = {request.IsActive}, @ModifiedBy = {request.ModifiedBy}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);

        return results.First();
    }

    public async Task<bool> DeleteAsync(int id, CancellationToken cancellationToken)
    {
        var results = await _context.Set<ProductSpResult>()
            .FromSqlInterpolated($"EXEC sp_Product_Delete @Id = {id}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        var result = results.FirstOrDefault();
        return result?.Success == true;
    }

    public async Task<IReadOnlyList<ProductSpResult>> SearchAsync(string term, CancellationToken cancellationToken)
    {
        var results = await _context.Set<ProductReadSpResult>()
            .FromSqlInterpolated($"EXEC sp_Product_Search @SearchTerm = {term}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);

        return results.Select(ToProductResult).ToList();
    }

    private async Task<IReadOnlyList<ProductSpResult>> ExecuteProductReadAsync(string procedureName, int? id, CancellationToken cancellationToken)
    {
        return await ExecuteProductProcedureAsync(
            procedureName,
            id.HasValue ? [("@Id", (object?)id.Value)] : [],
            cancellationToken);
    }

    private async Task<IReadOnlyList<ProductSpResult>> ExecuteProductProcedureAsync(
        string procedureName,
        IReadOnlyList<(string Name, object? Value)> parameters,
        CancellationToken cancellationToken)
    {
        var connection = _context.Database.GetDbConnection();
        var openedHere = connection.State != ConnectionState.Open;
        if (openedHere)
        {
            await connection.OpenAsync(cancellationToken);
        }

        try
        {
            await using var command = connection.CreateCommand();
            command.CommandText = procedureName;
            command.CommandType = CommandType.StoredProcedure;

            foreach (var (name, value) in parameters)
            {
                var parameter = command.CreateParameter();
                parameter.ParameterName = name;
                parameter.Value = value ?? DBNull.Value;
                command.Parameters.Add(parameter);
            }

            await using var reader = await command.ExecuteReaderAsync(cancellationToken);
            var columns = Enumerable.Range(0, reader.FieldCount)
                .ToDictionary(reader.GetName, StringComparer.OrdinalIgnoreCase);
            var results = new List<ProductSpResult>();

            while (await reader.ReadAsync(cancellationToken))
            {
                results.Add(new ProductSpResult
                {
                    Success = GetBoolean(reader, columns, "Success", true),
                    Message = GetNullableString(reader, columns, "Message") ?? "Product retrieved successfully.",
                    Id = GetInt32(reader, columns, "Id"),
                    SKU = GetString(reader, columns, "SKU"),
                    Barcode = GetNullableString(reader, columns, "Barcode"),
                    Name = GetString(reader, columns, "Name"),
                    Description = GetNullableString(reader, columns, "Description"),
                    CategoryId = GetInt32(reader, columns, "CategoryId"),
                    SupplierId = GetInt32(reader, columns, "SupplierId"),
                    UnitPrice = GetDecimal(reader, columns, "UnitPrice"),
                    CostPrice = GetDecimal(reader, columns, "CostPrice"),
                    Quantity = GetInt32(reader, columns, "Quantity"),
                    MinimumStock = GetInt32(reader, columns, "MinimumStock"),
                    MaximumStock = GetInt32(reader, columns, "MaximumStock"),
                    ReorderLevel = GetInt32(reader, columns, "ReorderLevel"),
                    IsActive = GetBoolean(reader, columns, "IsActive", true),
                    CreatedDate = GetNullableDateTime(reader, columns, "CreatedDate")
                });
            }

            return results;
        }
        finally
        {
            if (openedHere)
            {
                await connection.CloseAsync();
            }
        }
    }

    private static object? GetValue(DbDataReader reader, IReadOnlyDictionary<string, int> columns, string columnName) =>
        columns.TryGetValue(columnName, out var ordinal) && !reader.IsDBNull(ordinal) ? reader.GetValue(ordinal) : null;

    private static string GetString(DbDataReader reader, IReadOnlyDictionary<string, int> columns, string columnName) =>
        Convert.ToString(GetValue(reader, columns, columnName)) ?? string.Empty;

    private static string? GetNullableString(DbDataReader reader, IReadOnlyDictionary<string, int> columns, string columnName) =>
        Convert.ToString(GetValue(reader, columns, columnName));

    private static int GetInt32(DbDataReader reader, IReadOnlyDictionary<string, int> columns, string columnName) =>
        GetValue(reader, columns, columnName) is { } value ? Convert.ToInt32(value) : 0;

    private static decimal GetDecimal(DbDataReader reader, IReadOnlyDictionary<string, int> columns, string columnName) =>
        GetValue(reader, columns, columnName) is { } value ? Convert.ToDecimal(value) : 0m;

    private static bool GetBoolean(DbDataReader reader, IReadOnlyDictionary<string, int> columns, string columnName, bool defaultValue) =>
        GetValue(reader, columns, columnName) is { } value ? Convert.ToBoolean(value) : defaultValue;

    private static DateTime? GetNullableDateTime(DbDataReader reader, IReadOnlyDictionary<string, int> columns, string columnName) =>
        GetValue(reader, columns, columnName) is { } value ? Convert.ToDateTime(value) : null;

    private static ProductSpResult ToProductResult(ProductReadSpResult product) => new()
    {
        Success = true,
        Message = "Product retrieved successfully.",
        Id = product.Id,
        SKU = product.SKU,
        Barcode = product.Barcode,
        Name = product.Name,
        Description = product.Description,
        CategoryId = product.CategoryId,
        SupplierId = product.SupplierId,
        UnitPrice = product.UnitPrice,
        CostPrice = product.CostPrice,
        Quantity = product.Quantity,
        MinimumStock = product.MinimumStock,
        MaximumStock = product.MaximumStock,
        ReorderLevel = product.ReorderLevel,
        IsActive = product.IsActive,
        CreatedDate = product.CreatedDate
    };
}
