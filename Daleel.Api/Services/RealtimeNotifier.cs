using Daleel.Api.Dtos;
using Daleel.Api.Hubs;
using Daleel.Api.Models;
using Microsoft.AspNetCore.SignalR;

namespace Daleel.Api.Services;

public class RealtimeNotifier
{
    private readonly IHubContext<DaleelHub> _hub;

    public RealtimeNotifier(IHubContext<DaleelHub> hub)
    {
        _hub = hub;
    }

    public Task BookQuantityChangedAsync(Book book, string reason, string? reservationId)
    {
        var message = new
        {
            bookId = book.Id,
            title = book.Title,
            availableQuantity = book.AvailableQuantity,
            totalQuantity = book.TotalQuantity,
            reason,
            reservationId,
            at = DateTime.UtcNow
        };

        return _hub.Clients.All.SendAsync("book:quantity", message);
    }

    public Task ReservationChangedAsync(string eventName, ReservationDto reservation)
    {
        return _hub.Clients.All.SendAsync(eventName, reservation);
    }
}
