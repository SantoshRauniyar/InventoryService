namespace Inventory.Shared.Common;

/// <summary>
/// Standard API response for single item operations.
/// </summary>
/// <typeparam name="T">Response content type.</typeparam>
public class ApiResponse<T>
{
    public bool Success { get; set; }

    public string Message { get; set; } = string.Empty;

    public T? Data { get; set; }
}

/// <summary>
/// Standard API response for collection operations.
/// </summary>
/// <typeparam name="T">Response content type.</typeparam>
public class ApiListResponse<T>
{
    public bool Success { get; set; }

    public string Message { get; set; } = string.Empty;

    public IEnumerable<T> Data { get; set; } = Array.Empty<T>();
}
