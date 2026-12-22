using Daleel.Api.Data;
using Daleel.Api.Dtos;
using Daleel.Api.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;

namespace Daleel.Api.Hubs;

[Authorize]
public class DaleelHub : Hub
{
    private readonly DaleelDbContext _db;

    public DaleelHub(DaleelDbContext db)
    {
        _db = db;
    }

    public override async Task OnConnectedAsync()
    {
        // Send the current books right after the connection opens.
        List<Book> books = await _db.Books.AsNoTracking().ToListAsync();

        await Clients.Caller.SendAsync("books:snapshot", new
        {
            books = books.Select(BookDto.From).ToList()
        });

        await base.OnConnectedAsync();
    }
}
