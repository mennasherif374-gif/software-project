namespace Daleel.Api.Models;

public class Admin
{
    public int Id { get; set; }

    public string Name { get; set; } = "";

    public string Email { get; set; } = "";

    public string Role { get; set; } = "admin";

    public string PasswordHash { get; set; } = "";

    public DateTime CreatedAt { get; set; }

    public List<Reservation> Reservations { get; set; } = new();
}
