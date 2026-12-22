using Daleel.Api.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Daleel.Api.Controllers;

[ApiController]
public class HealthController : ControllerBase
{
    private readonly DaleelDbContext _db;

    public HealthController(DaleelDbContext db)
    {
        _db = db;
    }

    [HttpGet("api/health")]
    public async Task<IActionResult> Get()
    {
        return Ok(new
        {
            status = "ok",
            time = DateTime.UtcNow,
            env = Environment.GetEnvironmentVariable("ASPNETCORE_ENVIRONMENT") ?? "Production",
            books = await _db.Books.CountAsync(),
            reservations = await _db.Reservations.CountAsync()
        });
    }
}
