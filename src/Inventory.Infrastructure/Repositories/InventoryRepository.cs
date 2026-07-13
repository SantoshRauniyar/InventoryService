using Inventory.Application.Interfaces;
using Inventory.Infrastructure.Persistence;
using Inventory.Shared.Dtos;
using Microsoft.EntityFrameworkCore;

namespace Inventory.Infrastructure.Repositories;

public class InventoryRepository : IInventoryRepository
{
    private readonly InventoryDbContext _context;

    public InventoryRepository(InventoryDbContext context)
    {
        _context = context;
    }

    public async Task<InventorySpResult> AddStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken)
    {
        var results = await _context.Set<InventorySpResult>()
            .FromSqlInterpolated($"EXEC sp_Inventory_AddStock @ProductId = {productId}, @Quantity = {quantity}, @ReferenceNumber = {referenceNumber}, @CreatedBy = {createdBy}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        return results.First();
    }

    public async Task<InventorySpResult> RemoveStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken)
    {
        var results = await _context.Set<InventorySpResult>()
            .FromSqlInterpolated($"EXEC sp_Inventory_RemoveStock @ProductId = {productId}, @Quantity = {quantity}, @ReferenceNumber = {referenceNumber}, @CreatedBy = {createdBy}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        return results.First();
    }

    public async Task<InventorySpResult> AdjustStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken)
    {
        var results = await _context.Set<InventorySpResult>()
            .FromSqlInterpolated($"EXEC sp_Inventory_AdjustStock @ProductId = {productId}, @Quantity = {quantity}, @ReferenceNumber = {referenceNumber}, @CreatedBy = {createdBy}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        return results.First();
    }

    public async Task<IReadOnlyList<InventorySpResult>> GetHistoryAsync(int productId, CancellationToken cancellationToken)
    {
        return await _context.Set<InventorySpResult>()
            .FromSqlInterpolated($"EXEC sp_Inventory_GetHistory @ProductId = {productId}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
    }
}
