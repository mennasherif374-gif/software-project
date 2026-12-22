using Daleel.Api.Data;
using Daleel.Api.Dtos;
using Daleel.Api.Models;
using Daleel.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Daleel.Api.Controllers;

[ApiController]
public class AuthController : ControllerBase
{
    private readonly DaleelDbContext _db;
    private readonly TokenService _tokens;
    private readonly LoginRateLimiter _limiter;

    public AuthController(DaleelDbContext db, TokenService tokens, LoginRateLimiter limiter)
    {
        _db = db;
        _tokens = tokens;
        _limiter = limiter;
    }

    [HttpPost("api/auth/login")]
    public async Task<IActionResult> Login([FromBody] LoginRequest? request)
    {
        string email = (request?.Email ?? "").Trim();
        string password = request?.Password ?? "";

        if (email.Length == 0 || password.Length == 0)
        {
            return BadRequest(new ApiErrorDto("VALIDATION", "الإيميل والباسورد مطلوبين"));
        }

        string ip = HttpContext.Connection.RemoteIpAddress?.ToString() ?? "unknown";

        if (_limiter.IsBlocked(ip))
        {
            return StatusCode(429, new ApiErrorDto("TOO_MANY_ATTEMPTS", "محاولات كتير، استني شوية وجرّبي تاني"));
        }

        Admin? admin = await _db.Admins.FirstOrDefaultAsync(a => a.Email == email.ToLower());

        bool passwordIsCorrect = admin != null && PasswordService.Verify(password, admin.PasswordHash);

        if (!passwordIsCorrect)
        {
            return Unauthorized(new ApiErrorDto("INVALID_CREDENTIALS", "الإيميل أو الباسورد غلط"));
        }

        string token = _tokens.CreateToken(admin!, out string expiresIn);

        return Ok(new LoginResponseDto
        {
            Token = token,
            TokenType = "Bearer",
            ExpiresIn = expiresIn,
            Admin = AdminDto.From(admin!)
        });
    }

    [Authorize]
    [HttpGet("api/auth/me")]
    public async Task<IActionResult> Me()
    {
        int adminId = CurrentAdminId();

        Admin? admin = await _db.Admins.AsNoTracking().FirstOrDefaultAsync(a => a.Id == adminId);

        if (admin == null)
        {
            return Unauthorized(new ApiErrorDto("UNAUTHORIZED", "الحساب مش موجود"));
        }

        return Ok(new { admin = AdminDto.From(admin) });
    }

    private int CurrentAdminId()
    {
        string? value = User.FindFirst("sub")?.Value;
        return int.TryParse(value, out int id) ? id : 0;
    }
}
