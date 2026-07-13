using AutoMapper;
using FluentValidation;
using Inventory.Application.Interfaces;
using Inventory.Shared.Common;
using Inventory.Shared.Dtos;

namespace Inventory.Application.Services;

/// <summary>
/// Service containing business logic for products.
/// </summary>
public class ProductService : IProductService
{
    private readonly IUnitOfWork _unitOfWork;
    private readonly IMapper _mapper;
    private readonly IValidator<ProductCreateDto> _createValidator;
    private readonly IValidator<ProductUpdateDto> _updateValidator;

    public ProductService(IUnitOfWork unitOfWork, IMapper mapper, IValidator<ProductCreateDto> createValidator, IValidator<ProductUpdateDto> updateValidator)
    {
        _unitOfWork = unitOfWork;
        _mapper = mapper;
        _createValidator = createValidator;
        _updateValidator = updateValidator;
    }

    public async Task<ApiListResponse<ProductDto>> GetAllAsync(CancellationToken cancellationToken)
    {
        var results = await _unitOfWork.Products.GetAllAsync(cancellationToken);
        var data = results.Select(x => new ProductDto
        {
            Id = x.Id,
            SKU = x.SKU,
            Barcode = x.Barcode,
            Name = x.Name,
            Description = x.Description,
            CategoryId = x.CategoryId,
            SupplierId = x.SupplierId,
            UnitPrice = x.UnitPrice,
            CostPrice = x.CostPrice,
            Quantity = x.Quantity,
            MinimumStock = x.MinimumStock,
            MaximumStock = x.MaximumStock,
            ReorderLevel = x.ReorderLevel,
            IsActive = x.IsActive,
            CreatedDate = x.CreatedDate ?? DateTime.UtcNow
        }).ToList();

        return new ApiListResponse<ProductDto> { Success = true, Message = "Products retrieved successfully.", Data = data };
    }

    public async Task<ApiResponse<ProductDto>> GetByIdAsync(int id, CancellationToken cancellationToken)
    {
        var result = await _unitOfWork.Products.GetByIdAsync(id, cancellationToken);
        if (result is null)
        {
            return new ApiResponse<ProductDto> { Success = false, Message = "Product not found." };
        }

        return new ApiResponse<ProductDto>
        {
            Success = true,
            Message = "Product retrieved successfully.",
            Data = new ProductDto
            {
                Id = result.Id,
                SKU = result.SKU,
                Barcode = result.Barcode,
                Name = result.Name,
                Description = result.Description,
                CategoryId = result.CategoryId,
                SupplierId = result.SupplierId,
                UnitPrice = result.UnitPrice,
                CostPrice = result.CostPrice,
                Quantity = result.Quantity,
                MinimumStock = result.MinimumStock,
                MaximumStock = result.MaximumStock,
                ReorderLevel = result.ReorderLevel,
                IsActive = result.IsActive,
                CreatedDate = result.CreatedDate ?? DateTime.UtcNow
            }
        };
    }

    public async Task<ApiResponse<ProductDto>> CreateAsync(ProductCreateDto request, CancellationToken cancellationToken)
    {
        var validation = await _createValidator.ValidateAsync(request, cancellationToken);
        if (!validation.IsValid)
        {
            return new ApiResponse<ProductDto> { Success = false, Message = string.Join(" | ", validation.Errors.Select(x => x.ErrorMessage)) };
        }

        if (request.Quantity < 0) throw new InvalidOperationException("Negative stock is not allowed.");
        var result = await _unitOfWork.Products.CreateAsync(request, cancellationToken);

        return new ApiResponse<ProductDto>
        {
            Success = result.Success,
            Message = result.Message,
            Data = new ProductDto
            {
                Id = result.Id,
                SKU = result.SKU,
                Name = result.Name,
                Description = result.Description,
                CategoryId = result.CategoryId,
                SupplierId = result.SupplierId,
                UnitPrice = result.UnitPrice,
                CostPrice = result.CostPrice,
                Quantity = result.Quantity,
                MinimumStock = result.MinimumStock,
                MaximumStock = result.MaximumStock,
                ReorderLevel = result.ReorderLevel,
                IsActive = result.IsActive,
                CreatedDate = result.CreatedDate ?? DateTime.UtcNow
            }
        };
    }

    public async Task<ApiResponse<ProductDto>> UpdateAsync(ProductUpdateDto request, CancellationToken cancellationToken)
    {
        var validation = await _updateValidator.ValidateAsync(request, cancellationToken);
        if (!validation.IsValid)
        {
            return new ApiResponse<ProductDto> { Success = false, Message = string.Join(" | ", validation.Errors.Select(x => x.ErrorMessage)) };
        }

        var result = await _unitOfWork.Products.UpdateAsync(request, cancellationToken);
        return new ApiResponse<ProductDto>
        {
            Success = result.Success,
            Message = result.Message,
            Data = new ProductDto
            {
                Id = result.Id,
                SKU = result.SKU,
                Name = result.Name,
                Description = result.Description,
                CategoryId = result.CategoryId,
                SupplierId = result.SupplierId,
                UnitPrice = result.UnitPrice,
                CostPrice = result.CostPrice,
                Quantity = result.Quantity,
                MinimumStock = result.MinimumStock,
                MaximumStock = result.MaximumStock,
                ReorderLevel = result.ReorderLevel,
                IsActive = result.IsActive,
                CreatedDate = result.CreatedDate ?? DateTime.UtcNow
            }
        };
    }

    public async Task<ApiResponse<bool>> DeleteAsync(int id, CancellationToken cancellationToken)
    {
        var deleted = await _unitOfWork.Products.DeleteAsync(id, cancellationToken);
        return new ApiResponse<bool> { Success = deleted, Message = deleted ? "Product deleted successfully." : "Product not found.", Data = deleted };
    }

    public async Task<ApiListResponse<ProductDto>> SearchAsync(string term, CancellationToken cancellationToken)
    {
        var results = await _unitOfWork.Products.SearchAsync(term, cancellationToken);
        var data = results.Select(x => new ProductDto
        {
            Id = x.Id,
            SKU = x.SKU,
            Barcode = x.Barcode,
            Name = x.Name,
            Description = x.Description,
            CategoryId = x.CategoryId,
            SupplierId = x.SupplierId,
            UnitPrice = x.UnitPrice,
            CostPrice = x.CostPrice,
            Quantity = x.Quantity,
            MinimumStock = x.MinimumStock,
            MaximumStock = x.MaximumStock,
            ReorderLevel = x.ReorderLevel,
            IsActive = x.IsActive,
            CreatedDate = x.CreatedDate ?? DateTime.UtcNow
        }).ToList();

        return new ApiListResponse<ProductDto> { Success = true, Message = "Products retrieved successfully.", Data = data };
    }
}
