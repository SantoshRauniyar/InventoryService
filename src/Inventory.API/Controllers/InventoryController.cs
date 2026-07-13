using Asp.Versioning;
using Inventory.Application.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Inventory.API.Controllers;

[ApiController]
[ApiVersion("1.0")]
[Route("api/v{version:apiVersion}/inventory")]
[Authorize]
public class InventoryController : ControllerBase
{
    private readonly IInventoryService _inventoryService;

    public InventoryController(IInventoryService inventoryService)
    {
        _inventoryService = inventoryService;
    }

    [HttpPost("add-stock")]
    [Authorize(Roles = "Admin,Manager")]
    public async Task<IActionResult> AddStock([FromQuery] int productId, [FromQuery] int quantity, [FromQuery] string referenceNumber, [FromQuery] string createdBy, CancellationToken cancellationToken)
    {
        var response = await _inventoryService.AddStockAsync(productId, quantity, referenceNumber, createdBy, cancellationToken);
        return response.Success ? Ok(response) : BadRequest(response);
    }

    [HttpPost("remove-stock")]
    [Authorize(Roles = "Admin,Manager")]
    public async Task<IActionResult> RemoveStock([FromQuery] int productId, [FromQuery] int quantity, [FromQuery] string referenceNumber, [FromQuery] string createdBy, CancellationToken cancellationToken)
    {
        var response = await _inventoryService.RemoveStockAsync(productId, quantity, referenceNumber, createdBy, cancellationToken);
        return response.Success ? Ok(response) : BadRequest(response);
    }

    [HttpPost("adjust-stock")]
    [Authorize(Roles = "Admin,Manager")]
    public async Task<IActionResult> AdjustStock([FromQuery] int productId, [FromQuery] int quantity, [FromQuery] string referenceNumber, [FromQuery] string createdBy, CancellationToken cancellationToken)
    {
        var response = await _inventoryService.AdjustStockAsync(productId, quantity, referenceNumber, createdBy, cancellationToken);
        return response.Success ? Ok(response) : BadRequest(response);
    }

    [HttpGet("history/{productId:int}")]
    [Authorize(Roles = "Admin,Manager,Staff")]
    public async Task<IActionResult> History(int productId, CancellationToken cancellationToken)
    {
        var response = await _inventoryService.GetHistoryAsync(productId, cancellationToken);
        return Ok(response);
    }
}
