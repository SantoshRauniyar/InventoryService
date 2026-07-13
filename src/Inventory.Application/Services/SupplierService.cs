using Inventory.Application.Interfaces;
using Inventory.Shared.Common;
using Inventory.Shared.Dtos;

namespace Inventory.Application.Services;

public class SupplierService : ISupplierService
{
    private readonly IUnitOfWork _unitOfWork;

    public SupplierService(IUnitOfWork unitOfWork)
    {
        _unitOfWork = unitOfWork;
    }

    public async Task<ApiListResponse<SupplierDto>> GetAllAsync(CancellationToken cancellationToken)
    {
        var data = (await _unitOfWork.Suppliers.GetAllAsync(cancellationToken))
            .Select(x => new SupplierDto { Id = x.Id, Name = x.Name, Phone = x.Phone, Email = x.Email, GSTNumber = x.GSTNumber, Address = x.Address })
            .ToList();
        return new ApiListResponse<SupplierDto> { Success = true, Message = "Suppliers retrieved successfully.", Data = data };
    }

    public async Task<ApiResponse<SupplierDto>> GetByIdAsync(int id, CancellationToken cancellationToken)
    {
        var result = await _unitOfWork.Suppliers.GetByIdAsync(id, cancellationToken);
        if (result is null)
        {
            return new ApiResponse<SupplierDto> { Success = false, Message = "Supplier not found." };
        }

        return new ApiResponse<SupplierDto> { Success = true, Message = "Supplier retrieved successfully.", Data = new SupplierDto { Id = result.Id, Name = result.Name, Phone = result.Phone, Email = result.Email, GSTNumber = result.GSTNumber, Address = result.Address } };
    }

    public async Task<ApiResponse<SupplierDto>> CreateAsync(SupplierDto request, CancellationToken cancellationToken)
    {
        var result = await _unitOfWork.Suppliers.CreateAsync(request, cancellationToken);
        return new ApiResponse<SupplierDto> { Success = result.Success, Message = result.Message, Data = new SupplierDto { Id = result.Id, Name = result.Name, Phone = result.Phone, Email = result.Email, GSTNumber = result.GSTNumber, Address = result.Address } };
    }

    public async Task<ApiResponse<SupplierDto>> UpdateAsync(SupplierDto request, CancellationToken cancellationToken)
    {
        var result = await _unitOfWork.Suppliers.UpdateAsync(request, cancellationToken);
        return new ApiResponse<SupplierDto> { Success = result.Success, Message = result.Message, Data = new SupplierDto { Id = result.Id, Name = result.Name, Phone = result.Phone, Email = result.Email, GSTNumber = result.GSTNumber, Address = result.Address } };
    }

    public async Task<ApiResponse<bool>> DeleteAsync(int id, CancellationToken cancellationToken)
    {
        var deleted = await _unitOfWork.Suppliers.DeleteAsync(id, cancellationToken);
        return new ApiResponse<bool> { Success = deleted, Message = deleted ? "Supplier deleted successfully." : "Supplier not found.", Data = deleted };
    }
}
