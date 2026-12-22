namespace Daleel.Api.Models;

public static class ReservationStatus
{
    public const string Active = "active";
    public const string Collected = "collected";
    public const string Cancelled = "cancelled";
    public const string Expired = "expired";
}

public class Reservation
{
    public int Id { get; set; }

    public string BookId { get; set; } = "";
    public Book? Book { get; set; }

    public string BookTitle { get; set; } = "";

    public string UserName { get; set; } = "";

    public string? UserPhone { get; set; }

    public string? ClientRequestId { get; set; }

    public string Status { get; set; } = ReservationStatus.Active;

    public DateTime CreatedAt { get; set; }

    public DateTime ExpiresAt { get; set; }

    public DateTime? CollectedAt { get; set; }

    public DateTime? CancelledAt { get; set; }

    public DateTime? ExpiredAt { get; set; }

    public int CreatedByAdminId { get; set; }
    public Admin? CreatedByAdmin { get; set; }
}
