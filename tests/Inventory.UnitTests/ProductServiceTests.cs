using Inventory.Application.Interfaces;
using Inventory.Application.Services;
using Inventory.Shared.Common;
using Inventory.Shared.Dtos;
using FluentValidation;
using FluentValidation.Results;
using Moq;

namespace Inventory.UnitTests;

public class ProductServiceTests
{
    [Fact]
    public async Task CreateAsync_WhenValidProduct_ReturnsSuccessResponse()
    {
        var unitOfWork = new Mock<IUnitOfWork>();
        var repository = new Mock<IProductRepository>();

        repository.Setup(x => x.CreateAsync(It.IsAny<ProductCreateDto>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(new ProductSpResult { Success = true, Message = "Product created successfully.", Id = 1, SKU = "SKU1", Name = "Widget", CategoryId = 1, SupplierId = 1, UnitPrice = 10m, CostPrice = 5m, Quantity = 100, MinimumStock = 10, MaximumStock = 200, ReorderLevel = 20, IsActive = true, CreatedDate = DateTime.UtcNow });

        unitOfWork.SetupGet(x => x.Products).Returns(repository.Object);

        var createValidator = new Mock<IValidator<ProductCreateDto>>();
        createValidator.Setup(x => x.ValidateAsync(It.IsAny<ProductCreateDto>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(new ValidationResult());

        var service = new ProductService(unitOfWork.Object, null!, createValidator.Object, null!);
        var request = new ProductCreateDto { SKU = "SKU1", Name = "Widget", UnitPrice = 10m, CostPrice = 5m, Quantity = 100, MinimumStock = 10, MaximumStock = 200, ReorderLevel = 20 };

        var response = await service.CreateAsync(request, CancellationToken.None);

        Assert.True(response.Success);
        Assert.Equal("Product created successfully.", response.Message);
        Assert.Equal("Widget", response.Data?.Name);
    }

    [Fact]
    public async Task DeleteAsync_WhenProductDeleted_ReturnsTrue()
    {
        var unitOfWork = new Mock<IUnitOfWork>();
        var repository = new Mock<IProductRepository>();

        repository.Setup(x => x.DeleteAsync(1, It.IsAny<CancellationToken>())).ReturnsAsync(true);
        unitOfWork.SetupGet(x => x.Products).Returns(repository.Object);

        var service = new ProductService(unitOfWork.Object, null!, null!, null!);

        var response = await service.DeleteAsync(1, CancellationToken.None);

        Assert.True(response.Success);
        Assert.True(response.Data);
    }
}
