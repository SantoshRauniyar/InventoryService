using Inventory.Application.Interfaces;
using Inventory.Shared.Dtos;
using Microsoft.EntityFrameworkCore;
using Inventory.Infrastructure.Persistence;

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
        return await _context.Set<ProductSpResult>()
            .FromSqlInterpolated($"EXEC sp_Product_GetAll")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
    }

    public async Task<ProductSpResult?> GetByIdAsync(int id, CancellationToken cancellationToken)
    {
        return await _context.Set<ProductSpResult>()
            .FromSqlInterpolated($"EXEC sp_Product_GetById @Id = {id}")
            .AsNoTracking()
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<ProductSpResult> CreateAsync(ProductCreateDto request, CancellationToken cancellationToken)
    {
        var result = await _context.Set<ProductSpResult>()
            .FromSqlInterpolated($"EXEC sp_Product_Create @SKU = {request.SKU}, @Barcode = {request.Barcode}, @Name = {request.Name}, @Description = {request.Description}, @CategoryId = {request.CategoryId}, @SupplierId = {request.SupplierId}, @UnitPrice = {request.UnitPrice}, @CostPrice = {request.CostPrice}, @Quantity = {request.Quantity}, @MinimumStock = {request.MinimumStock}, @MaximumStock = {request.MaximumStock}, @ReorderLevel = {request.ReorderLevel}, @IsActive = {request.IsActive}, @CreatedBy = {request.CreatedBy}")
            .AsNoTracking()
            .FirstAsync(cancellationToken);

        return result;
    }

    public async Task<ProductSpResult> UpdateAsync(ProductUpdateDto request, CancellationToken cancellationToken)
    {
        return await _context.Set<ProductSpResult>()
            .FromSqlInterpolated($"EXEC sp_Product_Update @Id = {request.Id}, @SKU = {request.SKU}, @Barcode = {request.Barcode}, @Name = {request.Name}, @Description = {request.Description}, @CategoryId = {request.CategoryId}, @SupplierId = {request.SupplierId}, @UnitPrice = {request.UnitPrice}, @CostPrice = {request.CostPrice}, @Quantity = {request.Quantity}, @MinimumStock = {request.MinimumStock}, @MaximumStock = {request.MaximumStock}, @ReorderLevel = {request.ReorderLevel}, @IsActive = {request.IsActive}, @ModifiedBy = {request.ModifiedBy}")
            .AsNoTracking()
            .FirstAsync(cancellationToken);
    }

    public async Task<bool> DeleteAsync(int id, CancellationToken cancellationToken)
    {
        var result = await _context.Set<ProductSpResult>()
            .FromSqlInterpolated($"EXEC sp_Product_Delete @Id = {id}")
            .AsNoTracking()
            .FirstOrDefaultAsync(cancellationToken);
        return result?.Success == true;
    }

    public async Task<IReadOnlyList<ProductSpResult>> SearchAsync(string term, CancellationToken cancellationToken)
    {
        return await _context.Set<ProductSpResult>()
            .FromSqlInterpolated($"EXEC sp_Product_Search @SearchTerm = {term}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
    }
}
