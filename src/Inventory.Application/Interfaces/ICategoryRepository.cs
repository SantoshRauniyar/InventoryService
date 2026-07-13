using Inventory.Shared.Dtos;

namespace Inventory.Application.Interfaces;

/// <summary>
/// Repository abstraction for category data access.
/// </summary>
public interface ICategoryRepository
{
    Task<IReadOnlyList<CategorySpResult>> GetAllAsync(CancellationToken cancellationToken);
    Task<CategorySpResult?> GetByIdAsync(int id, CancellationToken cancellationToken);
    Task<CategorySpResult> CreateAsync(CategoryDto request, CancellationToken cancellationToken);
    Task<CategorySpResult> UpdateAsync(CategoryDto request, CancellationToken cancellationToken);
    Task<bool> DeleteAsync(int id, CancellationToken cancellationToken);
}
