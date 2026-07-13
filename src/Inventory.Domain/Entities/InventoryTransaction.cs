namespace Inventory.Domain.Entities;

/// <summary>
/// Represents a stock movement history record.
/// </summary>
public class InventoryTransaction
{
    public int Id { get; set; }

    public int ProductId { get; set; }

    public string TransactionType { get; set; } = string.Empty;

    public int Quantity { get; set; }

    public int PreviousStock { get; set; }

    public int CurrentStock { get; set; }

    public string? ReferenceNumber { get; set; }

    public string? Remarks { get; set; }

    public string? CreatedBy { get; set; }

    public DateTime CreatedDate { get; set; }
}
