namespace Daleel.Api.Models;

public class Book
{
    public string Id { get; set; } = "";

    public string Title { get; set; } = "";

    public string Author { get; set; } = "";

    public string Publisher { get; set; } = "";

    public string Category { get; set; } = "";

    public decimal Price { get; set; }

    public int TotalQuantity { get; set; }

    public int AvailableQuantity { get; set; }

    public List<Reservation> Reservations { get; set; } = new();
}
