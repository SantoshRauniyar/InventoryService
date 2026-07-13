using Inventory.Application.Interfaces;
using Inventory.Shared.Common;
using Inventory.Shared.Dtos;

namespace Inventory.Application.Services;

public class CategoryService : ICategoryService
{
    private readonly IUnitOfWork _unitOfWork;

    public CategoryService(IUnitOfWork unitOfWork)
    {
        _unitOfWork = unitOfWork;
    }

    public async Task<ApiListResponse<CategoryDto>> GetAllAsync(CancellationToken cancellationToken)
    {
        var data = (await _unitOfWork.Categories.GetAllAsync(cancellationToken))
            .Select(x => new CategoryDto { Id = x.Id, Name = x.Name, Description = x.Description })
            .ToList();
        return new ApiListResponse<CategoryDto> { Success = true, Message = "Categories retrieved successfully.", Data = data };
    }

    public async Task<ApiResponse<CategoryDto>> GetByIdAsync(int id, CancellationToken cancellationToken)
    {
        var result = await _unitOfWork.Categories.GetByIdAsync(id, cancellationToken);
        if (result is null)
        {
            return new ApiResponse<CategoryDto> { Success = false, Message = "Category not found." };
        }

        return new ApiResponse<CategoryDto> { Success = true, Message = "Category retrieved successfully.", Data = new CategoryDto { Id = result.Id, Name = result.Name, Description = result.Description } };
    }

    public async Task<ApiResponse<CategoryDto>> CreateAsync(CategoryDto request, CancellationToken cancellationToken)
    {
        var result = await _unitOfWork.Categories.CreateAsync(request, cancellationToken);
        return new ApiResponse<CategoryDto> { Success = result.Success, Message = result.Message, Data = new CategoryDto { Id = result.Id, Name = result.Name, Description = result.Description } };
    }

    public async Task<ApiResponse<CategoryDto>> UpdateAsync(CategoryDto request, CancellationToken cancellationToken)
    {
        var result = await _unitOfWork.Categories.UpdateAsync(request, cancellationToken);
        return new ApiResponse<CategoryDto> { Success = result.Success, Message = result.Message, Data = new CategoryDto { Id = result.Id, Name = result.Name, Description = result.Description } };
    }

    public async Task<ApiResponse<bool>> DeleteAsync(int id, CancellationToken cancellationToken)
    {
        var deleted = await _unitOfWork.Categories.DeleteAsync(id, cancellationToken);
        return new ApiResponse<bool> { Success = deleted, Message = deleted ? "Category deleted successfully." : "Category not found.", Data = deleted };
    }
}
