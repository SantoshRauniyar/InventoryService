using Inventory.Application.Interfaces;
using Inventory.Infrastructure.Persistence;
using Inventory.Shared.Dtos;
using Microsoft.EntityFrameworkCore;

namespace Inventory.Infrastructure.Repositories;

public class CategoryRepository : ICategoryRepository
{
    private readonly InventoryDbContext _context;

    public CategoryRepository(InventoryDbContext context)
    {
        _context = context;
    }

    public async Task<IReadOnlyList<CategorySpResult>> GetAllAsync(CancellationToken cancellationToken)
    {
        return await _context.Set<CategorySpResult>()
            .FromSqlInterpolated($"EXEC sp_Category_GetAll")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
    }

    public async Task<CategorySpResult?> GetByIdAsync(int id, CancellationToken cancellationToken)
    {
        var results = await _context.Set<CategorySpResult>()
            .FromSqlInterpolated($"EXEC sp_Category_GetById @Id = {id}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        return results.FirstOrDefault();
    }

    public async Task<CategorySpResult> CreateAsync(CategoryDto request, CancellationToken cancellationToken)
    {
        var results = await _context.Set<CategorySpResult>()
            .FromSqlInterpolated($"EXEC sp_Category_Create @Name = {request.Name}, @Description = {request.Description}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        return results.First();
    }

    public async Task<CategorySpResult> UpdateAsync(CategoryDto request, CancellationToken cancellationToken)
    {
        var results = await _context.Set<CategorySpResult>()
            .FromSqlInterpolated($"EXEC sp_Category_Update @Id = {request.Id}, @Name = {request.Name}, @Description = {request.Description}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        return results.First();
    }

    public async Task<bool> DeleteAsync(int id, CancellationToken cancellationToken)
    {
        var results = await _context.Set<CategorySpResult>()
            .FromSqlInterpolated($"EXEC sp_Category_Delete @Id = {id}")
            .AsNoTracking()
            .ToListAsync(cancellationToken);
        var result = results.FirstOrDefault();
        return result?.Success == true;
    }
}
