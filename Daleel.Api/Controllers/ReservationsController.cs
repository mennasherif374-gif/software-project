using Daleel.Api.Data;
using Daleel.Api.Dtos;
using Daleel.Api.Models;
using Daleel.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Daleel.Api.Controllers;

[Authorize]
[ApiController]
public class ReservationsController : ControllerBase
{
    private readonly DaleelDbContext _db;
    private readonly QrService _qr;
    private readonly RealtimeNotifier _notifier;
    private readonly IConfiguration _config;

    public ReservationsController(
        DaleelDbContext db,
        QrService qr,
        RealtimeNotifier notifier,
        IConfiguration config)
    {
        _db = db;
        _qr = qr;
        _notifier = notifier;
        _config = config;
    }

    [HttpPost("api/reservations")]
    public async Task<IActionResult> Create([FromBody] CreateReservationRequest? request)
    {
        string bookId = (request?.BookId ?? "").Trim();
        string userName = (request?.UserName ?? "").Trim();
        string? userPhone = request?.UserPhone?.Trim();
        string? clientRequestId = request?.ClientRequestId?.Trim();

        if (bookId.Length == 0 || userName.Length < 2)
        {
            return BadRequest(new ApiErrorDto("VALIDATION", "رقم الكتاب واسم المستخدم مطلوبين"));
        }

        await using var transaction = await _db.Database.BeginTransactionAsync();

        if (!string.IsNullOrEmpty(clientRequestId))
        {
            Reservation? existing = await _db.Reservations.AsNoTracking()
                .FirstOrDefaultAsync(r => r.ClientRequestId == clientRequestId);

            if (existing != null)
            {
                Book? existingBook = await _db.Books.AsNoTracking()
                    .FirstOrDefaultAsync(b => b.Id == existing.BookId);

                await transaction.CommitAsync();

                return Ok(new
                {
                    reservation = ReservationDto.From(existing),
                    duplicate = true,
                    book = existingBook == null ? null : BookSummaryDto.From(existingBook)
                });
            }
        }

        // One atomic update: returns 0 when no copy is left.
        int updated = await _db.Books
            .Where(b => b.Id == bookId && b.AvailableQuantity > 0)
            .ExecuteUpdateAsync(setters => setters
                .SetProperty(b => b.AvailableQuantity, b => b.AvailableQuantity - 1));

        Book? book = await _db.Books.AsNoTracking().FirstOrDefaultAsync(b => b.Id == bookId);

        if (book == null)
        {
            await transaction.RollbackAsync();
            return NotFound(new ApiErrorDto("BOOK_NOT_FOUND", "الكتاب مش موجود"));
        }

        if (updated == 0)
        {
            await transaction.RollbackAsync();

            return StatusCode(409, new ApiErrorDto("OUT_OF_STOCK", "الكمية خلصت، مفيش نسخ متاحة من الكتاب ده")
            {
                Book = BookSummaryDto.From(book)
            });
        }

        int ttlMinutes = int.Parse(_config["Reservations:TtlMinutes"] ?? "120");
        DateTime now = DateTime.UtcNow;

        var reservation = new Reservation
        {
            BookId = book.Id,
            BookTitle = book.Title,
            UserName = userName,
            UserPhone = string.IsNullOrWhiteSpace(userPhone) ? null : userPhone,
            ClientRequestId = string.IsNullOrEmpty(clientRequestId) ? null : clientRequestId,
            Status = ReservationStatus.Active,
            CreatedAt = now,
            ExpiresAt = now.AddMinutes(ttlMinutes),
            CreatedByAdminId = CurrentAdminId()
        };

        _db.Reservations.Add(reservation);
        await _db.SaveChangesAsync();
        await transaction.CommitAsync();

        await _notifier.BookQuantityChangedAsync(book, "reservation", ReservationCode.ToCode(reservation.Id));

        return StatusCode(201, new
        {
            reservation = ReservationDto.From(reservation),
            book = BookSummaryDto.From(book)
        });
    }

    [HttpGet("api/reservations")]
    public async Task<IActionResult> GetAll([FromQuery] string? status)
    {
        IQueryable<Reservation> query = _db.Reservations.AsNoTracking();

        if (!string.IsNullOrWhiteSpace(status))
        {
            query = query.Where(r => r.Status == status);
        }

        List<Reservation> reservations = await query.OrderBy(r => r.Id).ToListAsync();

        return Ok(new
        {
            count = reservations.Count,
            reservations = reservations.Select(ReservationDto.From).ToList()
        });
    }

    [HttpGet("api/reservations/{code}")]
    public async Task<IActionResult> GetOne(string code)
    {
        Reservation? reservation = await FindByCodeAsync(code);

        if (reservation == null)
        {
            return NotFound(new ApiErrorDto("RESERVATION_NOT_FOUND", "الحجز مش موجود"));
        }

        return Ok(new { reservation = ReservationDto.From(reservation) });
    }

    [HttpGet("api/reservations/{code}/qr")]
    public async Task<IActionResult> GetQr(string code)
    {
        Reservation? reservation = await FindByCodeAsync(code);

        if (reservation == null)
        {
            return NotFound(new ApiErrorDto("RESERVATION_NOT_FOUND", "الحجز مش موجود"));
        }

        if (reservation.Status != ReservationStatus.Active)
        {
            return Conflict(new ApiErrorDto("NOT_ACTIVE", "الحجز مش نشط، مفيش كود جديد"));
        }

        QrPayloadDto payload = _qr.BuildPayload(reservation);
        string qrData = _qr.Sign(payload);

        return Ok(new QrResponseDto
        {
            ReservationId = ReservationCode.ToCode(reservation.Id),
            BookId = reservation.BookId,
            QrData = qrData,
            Payload = payload,
            ExpiresAt = DateTimeOffset.FromUnixTimeSeconds(payload.Exp).UtcDateTime,
            TtlSeconds = _qr.TtlSeconds
        });
    }

    [HttpPost("api/reservations/verify")]
    public async Task<IActionResult> Verify([FromBody] VerifyQrRequest? request)
    {
        QrCheck check = _qr.Verify(request?.QrData);

        if (!check.Ok)
        {
            string message = check.Reason switch
            {
                "MALFORMED" => "كود الـ QR مش صالح",
                "BAD_SIGNATURE" => "كود الـ QR متعدّل أو مزوّر",
                "EXPIRED" => "كود الـ QR انتهت صلاحيته، اعملي كود جديد",
                _ => "كود غير صالح"
            };

            int status = check.Reason == "EXPIRED" ? 410 : 400;

            return StatusCode(status, new VerifyResponseDto
            {
                Valid = false,
                Reason = check.Reason,
                Message = message
            });
        }

        Reservation? reservation = await FindByCodeAsync(check.ReservationCode);

        if (reservation == null)
        {
            return NotFound(new VerifyResponseDto
            {
                Valid = false,
                Reason = "NOT_FOUND",
                Message = "الحجز مش موجود"
            });
        }

        if (reservation.BookId != check.BookId)
        {
            return BadRequest(new VerifyResponseDto
            {
                Valid = false,
                Reason = "BOOK_MISMATCH",
                Message = "الكود مش تابع للكتاب ده"
            });
        }

        if (reservation.Status == ReservationStatus.Collected)
        {
            return Conflict(new VerifyResponseDto
            {
                Valid = false,
                Reason = "ALREADY_COLLECTED",
                Message = "الحجز اتسلّم قبل كده",
                Reservation = ReservationDto.From(reservation)
            });
        }

        if (reservation.Status != ReservationStatus.Active)
        {
            return Conflict(new VerifyResponseDto
            {
                Valid = false,
                Reason = "NOT_ACTIVE",
                Message = "الحجز مش نشط (ملغي أو منتهي)",
                Reservation = ReservationDto.From(reservation)
            });
        }

        reservation.Status = ReservationStatus.Collected;
        reservation.CollectedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();

        ReservationDto dto = ReservationDto.From(reservation);
        await _notifier.ReservationChangedAsync("reservation:collected", dto);

        return Ok(new VerifyResponseDto { Valid = true, Reservation = dto });
    }

    [HttpPatch("api/reservations/{code}/cancel")]
    public async Task<IActionResult> Cancel(string code)
    {
        Reservation? reservation = await FindByCodeAsync(code);

        if (reservation == null)
        {
            return NotFound(new ApiErrorDto("RESERVATION_NOT_FOUND", "الحجز مش موجود"));
        }

        if (reservation.Status != ReservationStatus.Active)
        {
            return Conflict(new ApiErrorDto("NOT_ACTIVE", "الحجز مش نشط، مش ممكن يتلغي"));
        }

        reservation.Status = ReservationStatus.Cancelled;
        reservation.CancelledAt = DateTime.UtcNow;

        Book? book = await _db.Books.FirstOrDefaultAsync(b => b.Id == reservation.BookId);

        if (book != null)
        {
            book.AvailableQuantity = Math.Min(book.TotalQuantity, book.AvailableQuantity + 1);
        }

        await _db.SaveChangesAsync();

        if (book != null)
        {
            await _notifier.BookQuantityChangedAsync(book, "cancel", ReservationCode.ToCode(reservation.Id));
        }

        await _notifier.ReservationChangedAsync("reservation:cancelled", ReservationDto.From(reservation));

        return Ok(new
        {
            reservation = ReservationDto.From(reservation),
            book = book == null ? null : BookSummaryDto.From(book)
        });
    }

    private async Task<Reservation?> FindByCodeAsync(string code)
    {
        if (!ReservationCode.TryParse(code, out int id)) return null;

        return await _db.Reservations.FirstOrDefaultAsync(r => r.Id == id);
    }

    private int CurrentAdminId()
    {
        string? value = User.FindFirst("sub")?.Value;
        return int.TryParse(value, out int id) ? id : 0;
    }
}
