using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Daleel.Api.Models;
using Microsoft.IdentityModel.Tokens;

namespace Daleel.Api.Services;

public class TokenService
{
    private readonly IConfiguration _config;

    public TokenService(IConfiguration config)
    {
        _config = config;
    }

    public string CreateToken(Admin admin, out string expiresIn)
    {
        int hours = int.Parse(_config["Jwt:ExpiresInHours"] ?? "2");
        expiresIn = hours + "h";

        string key = _config["Jwt:Key"] ?? throw new InvalidOperationException("Jwt:Key is missing");
        string issuer = _config["Jwt:Issuer"] ?? "DaleelApi";

        var claims = new List<Claim>
        {
            new Claim("sub", admin.Id.ToString()),
            new Claim("email", admin.Email),
            new Claim("name", admin.Name),
            new Claim("role", admin.Role)
        };

        var credentials = new SigningCredentials(
            new SymmetricSecurityKey(Encoding.UTF8.GetBytes(key)),
            SecurityAlgorithms.HmacSha256);

        var token = new JwtSecurityToken(
            issuer: issuer,
            audience: issuer,
            claims: claims,
            expires: DateTime.UtcNow.AddHours(hours),
            signingCredentials: credentials);

        return new JwtSecurityTokenHandler().WriteToken(token);
    }
}
