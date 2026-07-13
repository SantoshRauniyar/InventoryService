using Inventory.Shared.Dtos;

namespace Inventory.Application.Interfaces;

/// <summary>
/// Repository abstraction for product data access.
/// </summary>
public interface IProductRepository
{
    Task<IReadOnlyList<ProductSpResult>> GetAllAsync(CancellationToken cancellationToken);
    Task<ProductSpResult?> GetByIdAsync(int id, CancellationToken cancellationToken);
    Task<ProductSpResult> CreateAsync(ProductCreateDto request, CancellationToken cancellationToken);
    Task<ProductSpResult> UpdateAsync(ProductUpdateDto request, CancellationToken cancellationToken);
    Task<bool> DeleteAsync(int id, CancellationToken cancellationToken);
    Task<IReadOnlyList<ProductSpResult>> SearchAsync(string term, CancellationToken cancellationToken);
}
