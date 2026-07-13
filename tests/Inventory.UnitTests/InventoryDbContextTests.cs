using Inventory.Infrastructure.Persistence;
using Inventory.Shared.Dtos;
using Microsoft.EntityFrameworkCore;

namespace Inventory.UnitTests;

public class InventoryDbContextTests
{
    [Fact]
    public void StoredProcedureResultTypes_AreRegisteredAsKeylessEntities()
    {
        var options = new DbContextOptionsBuilder<InventoryDbContext>()
            .UseSqlServer("Server=(localdb)\\MSSQLLocalDB;Database=InventoryTest")
            .Options;

        using var context = new InventoryDbContext(options);

        Assert.Null(context.Model.FindEntityType(typeof(ProductReadSpResult))?.FindPrimaryKey());
        Assert.Null(context.Model.FindEntityType(typeof(ProductSpResult))?.FindPrimaryKey());
        Assert.Null(context.Model.FindEntityType(typeof(CategorySpResult))?.FindPrimaryKey());
        Assert.Null(context.Model.FindEntityType(typeof(SupplierSpResult))?.FindPrimaryKey());
        Assert.Null(context.Model.FindEntityType(typeof(InventorySpResult))?.FindPrimaryKey());
    }
}
