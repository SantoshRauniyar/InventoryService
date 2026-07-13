using Inventory.Shared.Common;
using Inventory.Shared.Dtos;

namespace Inventory.Application.Interfaces;

public interface ICategoryService
{
    Task<ApiListResponse<CategoryDto>> GetAllAsync(CancellationToken cancellationToken);
    Task<ApiResponse<CategoryDto>> GetByIdAsync(int id, CancellationToken cancellationToken);
    Task<ApiResponse<CategoryDto>> CreateAsync(CategoryDto request, CancellationToken cancellationToken);
    Task<ApiResponse<CategoryDto>> UpdateAsync(CategoryDto request, CancellationToken cancellationToken);
    Task<ApiResponse<bool>> DeleteAsync(int id, CancellationToken cancellationToken);
}
