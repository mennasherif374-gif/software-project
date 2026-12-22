using System.Text.Json.Serialization;
using Daleel.Api.Models;

namespace Daleel.Api.Dtos;

public class CreateReservationRequest
{
    public string? BookId { get; set; }
    public string? UserName { get; set; }
    public string? UserPhone { get; set; }
    public string? ClientRequestId { get; set; }
}

public class VerifyQrRequest
{
    public string? QrData { get; set; }
}

public class ReservationDto
{
    public string Id { get; set; } = "";
    public string BookId { get; set; } = "";
    public string BookTitle { get; set; } = "";
    public string UserName { get; set; } = "";
    public string? UserPhone { get; set; }
    public string? ClientRequestId { get; set; }
    public string Status { get; set; } = "";
    public DateTime CreatedAt { get; set; }
    public DateTime ExpiresAt { get; set; }
    public DateTime? CollectedAt { get; set; }
    public DateTime? CancelledAt { get; set; }
    public DateTime? ExpiredAt { get; set; }

    public static ReservationDto From(Reservation reservation) => new()
    {
        Id = ReservationCode.ToCode(reservation.Id),
        BookId = reservation.BookId,
        BookTitle = reservation.BookTitle,
        UserName = reservation.UserName,
        UserPhone = reservation.UserPhone,
        ClientRequestId = reservation.ClientRequestId,
        Status = reservation.Status,
        CreatedAt = reservation.CreatedAt,
        ExpiresAt = reservation.ExpiresAt,
        CollectedAt = reservation.CollectedAt,
        CancelledAt = reservation.CancelledAt,
        ExpiredAt = reservation.ExpiredAt
    };
}

public class QrPayloadDto
{
    public string Rid { get; set; } = "";
    public string Bid { get; set; } = "";
    public long Exp { get; set; }
    public string N { get; set; } = "";
}

public class QrResponseDto
{
    public string ReservationId { get; set; } = "";
    public string BookId { get; set; } = "";
    public string QrData { get; set; } = "";
    public QrPayloadDto Payload { get; set; } = new();
    public DateTime ExpiresAt { get; set; }
    public int TtlSeconds { get; set; }
}

public class VerifyResponseDto
{
    public bool Valid { get; set; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Reason { get; set; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Message { get; set; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public ReservationDto? Reservation { get; set; }
}

public static class ReservationCode
{
    public static string ToCode(int id) => "RES-" + id.ToString("D4");

    public static bool TryParse(string? code, out int id)
    {
        id = 0;

        if (string.IsNullOrWhiteSpace(code)) return false;
        if (!code.StartsWith("RES-")) return false;

        return int.TryParse(code.Substring(4), out id) && id > 0;
    }
}
