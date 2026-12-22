using Daleel.Api.Data;
using Daleel.Api.Dtos;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Daleel.Api.Controllers;

[ApiController]
public class BooksController : ControllerBase
{
    private readonly DaleelDbContext _db;

    public BooksController(DaleelDbContext db)
    {
        _db = db;
    }

    [HttpGet("api/books")]
    public async Task<IActionResult> GetAll()
    {
        List<Models.Book> books = await _db.Books.AsNoTracking().OrderBy(b => b.Id).ToListAsync();

        return Ok(new
        {
            count = books.Count,
            books = books.Select(BookDto.From).ToList()
        });
    }

    [HttpGet("api/books/{id}")]
    public async Task<IActionResult> GetOne(string id)
    {
        Models.Book? book = await _db.Books.AsNoTracking().FirstOrDefaultAsync(b => b.Id == id);

        if (book == null)
        {
            return NotFound(new ApiErrorDto("BOOK_NOT_FOUND", "الكتاب مش موجود"));
        }

        return Ok(new { book = BookDto.From(book) });
    }
}
