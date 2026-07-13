using Inventory.Shared.Dtos;

namespace Inventory.Application.Interfaces;

/// <summary>
/// Repository abstraction for inventory operations.
/// </summary>
public interface IInventoryRepository
{
    Task<InventorySpResult> AddStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken);
    Task<InventorySpResult> RemoveStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken);
    Task<InventorySpResult> AdjustStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken);
    Task<IReadOnlyList<InventorySpResult>> GetHistoryAsync(int productId, CancellationToken cancellationToken);
}
