using Inventory.Shared.Common;
using Inventory.Shared.Dtos;

namespace Inventory.Application.Interfaces;

public interface IInventoryService
{
    Task<ApiResponse<InventoryTransactionDto>> AddStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken);
    Task<ApiResponse<InventoryTransactionDto>> RemoveStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken);
    Task<ApiResponse<InventoryTransactionDto>> AdjustStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken);
    Task<ApiListResponse<InventoryTransactionDto>> GetHistoryAsync(int productId, CancellationToken cancellationToken);
}
