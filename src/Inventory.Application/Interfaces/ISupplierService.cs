using Inventory.Shared.Common;
using Inventory.Shared.Dtos;

namespace Inventory.Application.Interfaces;

public interface ISupplierService
{
    Task<ApiListResponse<SupplierDto>> GetAllAsync(CancellationToken cancellationToken);
    Task<ApiResponse<SupplierDto>> GetByIdAsync(int id, CancellationToken cancellationToken);
    Task<ApiResponse<SupplierDto>> CreateAsync(SupplierDto request, CancellationToken cancellationToken);
    Task<ApiResponse<SupplierDto>> UpdateAsync(SupplierDto request, CancellationToken cancellationToken);
    Task<ApiResponse<bool>> DeleteAsync(int id, CancellationToken cancellationToken);
}
