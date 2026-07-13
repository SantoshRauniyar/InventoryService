namespace Inventory.Domain.Entities;

/// <summary>
/// Represents a supplier.
/// </summary>
public class Supplier
{
    public int Id { get; set; }

    public string Name { get; set; } = string.Empty;

    public string? Phone { get; set; }

    public string? Email { get; set; }

    public string? GSTNumber { get; set; }

    public string? Address { get; set; }
}
