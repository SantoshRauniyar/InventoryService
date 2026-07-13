using Inventory.Application.Interfaces;
using Inventory.Shared.Common;
using Inventory.Shared.Dtos;

namespace Inventory.Application.Services;

public class InventoryService : IInventoryService
{
    private readonly IUnitOfWork _unitOfWork;

    public InventoryService(IUnitOfWork unitOfWork)
    {
        _unitOfWork = unitOfWork;
    }

    public async Task<ApiResponse<InventoryTransactionDto>> AddStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken)
    {
        if (quantity <= 0) return new ApiResponse<InventoryTransactionDto> { Success = false, Message = "Quantity must be greater than zero." };
        var result = await _unitOfWork.Inventory.AddStockAsync(productId, quantity, referenceNumber, createdBy, cancellationToken);
        return ToResponse(result);
    }

    public async Task<ApiResponse<InventoryTransactionDto>> RemoveStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken)
    {
        if (quantity <= 0) return new ApiResponse<InventoryTransactionDto> { Success = false, Message = "Quantity must be greater than zero." };
        var result = await _unitOfWork.Inventory.RemoveStockAsync(productId, quantity, referenceNumber, createdBy, cancellationToken);
        return ToResponse(result);
    }

    public async Task<ApiResponse<InventoryTransactionDto>> AdjustStockAsync(int productId, int quantity, string referenceNumber, string createdBy, CancellationToken cancellationToken)
    {
        var result = await _unitOfWork.Inventory.AdjustStockAsync(productId, quantity, referenceNumber, createdBy, cancellationToken);
        return ToResponse(result);
    }

    public async Task<ApiListResponse<InventoryTransactionDto>> GetHistoryAsync(int productId, CancellationToken cancellationToken)
    {
        var data = (await _unitOfWork.Inventory.GetHistoryAsync(productId, cancellationToken))
            .Select(x => new InventoryTransactionDto { Id = x.Id, ProductId = x.ProductId, TransactionType = x.TransactionType, Quantity = x.Quantity, PreviousStock = x.PreviousStock, CurrentStock = x.CurrentStock, ReferenceNumber = x.ReferenceNumber, Remarks = x.Remarks, CreatedBy = null, CreatedDate = x.CreatedDate ?? DateTime.UtcNow })
            .ToList();
        return new ApiListResponse<InventoryTransactionDto> { Success = true, Message = "Inventory history retrieved successfully.", Data = data };
    }

    private static ApiResponse<InventoryTransactionDto> ToResponse(InventorySpResult result)
    {
        return new ApiResponse<InventoryTransactionDto>
        {
            Success = result.Success,
            Message = result.Message,
            Data = new InventoryTransactionDto
            {
                Id = result.Id,
                ProductId = result.ProductId,
                TransactionType = result.TransactionType,
                Quantity = result.Quantity,
                PreviousStock = result.PreviousStock,
                CurrentStock = result.CurrentStock,
                ReferenceNumber = result.ReferenceNumber,
                Remarks = result.Remarks,
                CreatedDate = result.CreatedDate ?? DateTime.UtcNow
            }
        };
    }
}
