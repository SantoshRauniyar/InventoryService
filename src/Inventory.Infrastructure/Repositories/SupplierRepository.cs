using Inventory.Application.Interfaces;
using Inventory.Infrastructure.Persistence;
using Inventory.Shared.Dtos;
using Microsoft.EntityFrameworkCore;

namespace Inventory.Infrastructure.Repositories;

public class SupplierRepository : ISupplierRepository
{
    private readonly InventoryDbContext _context;

    public SupplierRepository(InventoryDbContext context)
    {
        _context = context;
    }

    public async Task<IReadOnlyList<SupplierSpResult>> GetAllAsync(CancellationToken cancellationToken)
    {
        return await _context.Set<SupplierSpResult>()
            .FromSqlInterpolated($"EXEC sp_Supplier_GetAll")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
    }

    public async Task<SupplierSpResult?> GetByIdAsync(int id, CancellationToken cancellationToken)
    {
        var results = await _context.Set<SupplierSpResult>()
            .FromSqlInterpolated($"EXEC sp_Supplier_GetById @Id = {id}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        return results.FirstOrDefault();
    }

    public async Task<SupplierSpResult> CreateAsync(SupplierDto request, CancellationToken cancellationToken)
    {
        var results = await _context.Set<SupplierSpResult>()
            .FromSqlInterpolated($"EXEC sp_Supplier_Create @Name = {request.Name}, @Phone = {request.Phone}, @Email = {request.Email}, @GSTNumber = {request.GSTNumber}, @Address = {request.Address}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        return results.First();
    }

    public async Task<SupplierSpResult> UpdateAsync(SupplierDto request, CancellationToken cancellationToken)
    {
        var results = await _context.Set<SupplierSpResult>()
            .FromSqlInterpolated($"EXEC sp_Supplier_Update @Id = {request.Id}, @Name = {request.Name}, @Phone = {request.Phone}, @Email = {request.Email}, @GSTNumber = {request.GSTNumber}, @Address = {request.Address}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        return results.First();
    }

    public async Task<bool> DeleteAsync(int id, CancellationToken cancellationToken)
    {
        var results = await _context.Set<SupplierSpResult>()
            .FromSqlInterpolated($"EXEC sp_Supplier_Delete @Id = {id}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        var result = results.FirstOrDefault();
        return result?.Success == true;
    }
}
