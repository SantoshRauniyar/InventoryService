using Inventory.Shared.Common;
using Inventory.Shared.Dtos;

namespace Inventory.Application.Interfaces;

/// <summary>
/// Service contract for product operations.
/// </summary>
public interface IProductService
{
    Task<ApiListResponse<ProductDto>> GetAllAsync(CancellationToken cancellationToken);
    Task<ApiResponse<ProductDto>> GetByIdAsync(int id, CancellationToken cancellationToken);
    Task<ApiResponse<ProductDto>> CreateAsync(ProductCreateDto request, CancellationToken cancellationToken);
    Task<ApiResponse<ProductDto>> UpdateAsync(ProductUpdateDto request, CancellationToken cancellationToken);
    Task<ApiResponse<bool>> DeleteAsync(int id, CancellationToken cancellationToken);
    Task<ApiListResponse<ProductDto>> SearchAsync(string term, CancellationToken cancellationToken);
}
