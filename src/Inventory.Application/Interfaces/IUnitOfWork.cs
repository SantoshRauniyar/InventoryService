namespace Inventory.Application.Interfaces;

/// <summary>
/// Unit of work abstraction for coordinating repositories.
/// </summary>
public interface IUnitOfWork
{
    IProductRepository Products { get; }
    ICategoryRepository Categories { get; }
    ISupplierRepository Suppliers { get; }
    IInventoryRepository Inventory { get; }
}
