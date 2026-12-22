using Daleel.Api.Models;

namespace Daleel.Api.Dtos;

public class BookDto
{
    public string Id { get; set; } = "";
    public string Title { get; set; } = "";
    public string Author { get; set; } = "";
    public string Publisher { get; set; } = "";
    public string Category { get; set; } = "";

    public double Price { get; set; }
    public int TotalQuantity { get; set; }
    public int AvailableQuantity { get; set; }
    public bool IsAvailable { get; set; }

    public static BookDto From(Book book) => new()
    {
        Id = book.Id,
        Title = book.Title,
        Author = book.Author,
        Publisher = book.Publisher,
        Category = book.Category,
        Price = (double)book.Price,
        TotalQuantity = book.TotalQuantity,
        AvailableQuantity = book.AvailableQuantity,
        IsAvailable = book.AvailableQuantity > 0
    };
}

public class BookSummaryDto
{
    public string Id { get; set; } = "";
    public string Title { get; set; } = "";
    public int AvailableQuantity { get; set; }
    public int TotalQuantity { get; set; }

    public static BookSummaryDto From(Book book) => new()
    {
        Id = book.Id,
        Title = book.Title,
        AvailableQuantity = book.AvailableQuantity,
        TotalQuantity = book.TotalQuantity
    };
}
