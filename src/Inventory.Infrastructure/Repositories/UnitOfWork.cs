using Inventory.Application.Interfaces;

namespace Inventory.Infrastructure.Repositories;

/// <summary>
/// Concrete implementation of the unit of work pattern.
/// </summary>
public class UnitOfWork : IUnitOfWork
{
    public UnitOfWork(IProductRepository products, ICategoryRepository categories, ISupplierRepository suppliers, IInventoryRepository inventory)
    {
        Products = products;
        Categories = categories;
        Suppliers = suppliers;
        Inventory = inventory;
    }

    public IProductRepository Products { get; }
    public ICategoryRepository Categories { get; }
    public ISupplierRepository Suppliers { get; }
    public IInventoryRepository Inventory { get; }
}
