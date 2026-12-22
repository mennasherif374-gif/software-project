using Daleel.Api.Dtos;
using Daleel.Api.Models;
using Daleel.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Daleel.Api.Controllers;

[Authorize]
[ApiController]
public class AdminController : ControllerBase
{
    private readonly ReservationExpiryService _expiry;

    public AdminController(ReservationExpiryService expiry)
    {
        _expiry = expiry;
    }

    [HttpPost("api/admin/run-expiry")]
    public async Task<IActionResult> RunExpiry()
    {
        List<Reservation> expired = await _expiry.ExpireOverdueAsync();

        return Ok(new
        {
            ranAt = DateTime.UtcNow,
            expiredCount = expired.Count,
            expired = expired.Select(ReservationDto.From).ToList()
        });
    }
}
