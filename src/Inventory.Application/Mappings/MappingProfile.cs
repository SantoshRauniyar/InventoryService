using AutoMapper;
using Inventory.Domain.Entities;
using Inventory.Shared.Dtos;

namespace Inventory.Application.Mappings;

/// <summary>
/// AutoMapper profile for DTO and entity mapping.
/// </summary>
public class MappingProfile : Profile
{
    public MappingProfile()
    {
        CreateMap<Product, ProductDto>();
        CreateMap<ProductCreateDto, Product>();
        CreateMap<ProductUpdateDto, Product>();

        CreateMap<Category, CategoryDto>();
        CreateMap<Supplier, SupplierDto>();
        CreateMap<InventoryTransaction, InventoryTransactionDto>();
    }
}
