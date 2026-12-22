using Daleel.Api.Models;

namespace Daleel.Api.Dtos;

public class LoginRequest
{
    public string? Email { get; set; }
    public string? Password { get; set; }
}

public class AdminDto
{
    public int Id { get; set; }
    public string Name { get; set; } = "";
    public string Email { get; set; } = "";
    public string Role { get; set; } = "";

    public static AdminDto From(Admin admin) => new()
    {
        Id = admin.Id,
        Name = admin.Name,
        Email = admin.Email,
        Role = admin.Role
    };
}

public class LoginResponseDto
{
    public string Token { get; set; } = "";
    public string TokenType { get; set; } = "Bearer";
    public string ExpiresIn { get; set; } = "";
    public AdminDto Admin { get; set; } = new();
}
