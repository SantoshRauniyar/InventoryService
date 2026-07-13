using Inventory.Shared.Dtos;

namespace Inventory.Application.Interfaces;

/// <summary>
/// Repository abstraction for supplier data access.
/// </summary>
public interface ISupplierRepository
{
    Task<IReadOnlyList<SupplierSpResult>> GetAllAsync(CancellationToken cancellationToken);
    Task<SupplierSpResult?> GetByIdAsync(int id, CancellationToken cancellationToken);
    Task<SupplierSpResult> CreateAsync(SupplierDto request, CancellationToken cancellationToken);
    Task<SupplierSpResult> UpdateAsync(SupplierDto request, CancellationToken cancellationToken);
    Task<bool> DeleteAsync(int id, CancellationToken cancellationToken);
}
