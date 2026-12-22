using Daleel.Api.Data;
using Daleel.Api.Dtos;
using Daleel.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace Daleel.Api.Services;

public class ReservationExpiryService
{
    private readonly DaleelDbContext _db;
    private readonly RealtimeNotifier _notifier;

    public ReservationExpiryService(DaleelDbContext db, RealtimeNotifier notifier)
    {
        _db = db;
        _notifier = notifier;
    }

    public async Task<List<Reservation>> ExpireOverdueAsync()
    {
        DateTime now = DateTime.UtcNow;

        List<Reservation> overdue = await _db.Reservations
            .Where(r => r.Status == ReservationStatus.Active && r.ExpiresAt <= now)
            .ToListAsync();

        if (overdue.Count == 0) return overdue;

        List<string> bookIds = overdue.Select(r => r.BookId).Distinct().ToList();
        List<Book> books = await _db.Books.Where(b => bookIds.Contains(b.Id)).ToListAsync();

        foreach (Reservation reservation in overdue)
        {
            reservation.Status = ReservationStatus.Expired;
            reservation.ExpiredAt = now;

            Book? book = books.FirstOrDefault(b => b.Id == reservation.BookId);

            if (book != null)
            {
                book.AvailableQuantity = Math.Min(book.TotalQuantity, book.AvailableQuantity + 1);
            }
        }

        await _db.SaveChangesAsync();

        foreach (Reservation reservation in overdue)
        {
            Book? book = books.FirstOrDefault(b => b.Id == reservation.BookId);

            if (book != null)
            {
                await _notifier.BookQuantityChangedAsync(book, "expire", ReservationCode.ToCode(reservation.Id));
            }
        }

        return overdue;
    }
}
