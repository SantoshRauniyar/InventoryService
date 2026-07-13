using FluentValidation;
using Inventory.Shared.Dtos;

namespace Inventory.Application.Validators;

/// <summary>
/// Validates product creation requests.
/// </summary>
public class ProductCreateValidator : AbstractValidator<ProductCreateDto>
{
    public ProductCreateValidator()
    {
        RuleFor(x => x.SKU).NotEmpty().WithMessage("SKU is required.");
        RuleFor(x => x.Name).NotEmpty().WithMessage("Product name is required.");
        RuleFor(x => x.UnitPrice).GreaterThan(0).WithMessage("Unit price must be greater than zero.");
        RuleFor(x => x.CostPrice).GreaterThanOrEqualTo(0).WithMessage("Cost price cannot be negative.");
        RuleFor(x => x.Quantity).GreaterThanOrEqualTo(0).WithMessage("Quantity cannot be negative.");
        RuleFor(x => x.MinimumStock).GreaterThanOrEqualTo(0).WithMessage("Minimum stock cannot be negative.");
        RuleFor(x => x.MaximumStock).GreaterThanOrEqualTo(0).WithMessage("Maximum stock cannot be negative.");
    }
}
