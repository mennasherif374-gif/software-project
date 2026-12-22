using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Daleel.Api.Dtos;
using Daleel.Api.Models;

namespace Daleel.Api.Services;

public class QrCheck
{
    public bool Ok;
    public string Reason = "";
    public string ReservationCode = "";
    public string BookId = "";
}

public class QrService
{
    private readonly string _secret;
    private readonly int _ttlSeconds;

    public QrService(IConfiguration config)
    {
        _secret = config["Qr:Secret"] ?? "dev-qr-secret";
        _ttlSeconds = int.Parse(config["Qr:TtlSeconds"] ?? "900");
    }

    public int TtlSeconds => _ttlSeconds;

    public QrPayloadDto BuildPayload(Reservation reservation)
    {
        return new QrPayloadDto
        {
            Rid = ReservationCode.ToCode(reservation.Id),
            Bid = reservation.BookId,
            Exp = DateTimeOffset.UtcNow.ToUnixTimeSeconds() + _ttlSeconds,
            N = Convert.ToHexString(RandomNumberGenerator.GetBytes(6)).ToLowerInvariant()
        };
    }

    // Format: base64url(json) + "." + base64url(hmac-sha256)
    public string Sign(QrPayloadDto payload)
    {
        string json = JsonSerializer.Serialize(payload, JsonSerializerOptions.Web);
        string payloadPart = ToBase64Url(Encoding.UTF8.GetBytes(json));

        byte[] signature = HMACSHA256.HashData(
            Encoding.UTF8.GetBytes(_secret),
            Encoding.UTF8.GetBytes(payloadPart));

        return payloadPart + "." + ToBase64Url(signature);
    }

    public QrCheck Verify(string? qrData)
    {
        QrCheck result = new QrCheck();

        if (string.IsNullOrWhiteSpace(qrData))
        {
            result.Reason = "MALFORMED";
            return result;
        }

        string[] parts = qrData.Split('.');
        if (parts.Length != 2)
        {
            result.Reason = "MALFORMED";
            return result;
        }

        byte[] expected = HMACSHA256.HashData(
            Encoding.UTF8.GetBytes(_secret),
            Encoding.UTF8.GetBytes(parts[0]));

        byte[] provided;

        try
        {
            provided = FromBase64Url(parts[1]);
        }
        catch (FormatException)
        {
            result.Reason = "MALFORMED";
            return result;
        }

        if (!CryptographicOperations.FixedTimeEquals(provided, expected))
        {
            result.Reason = "BAD_SIGNATURE";
            return result;
        }

        QrPayloadDto? payload;

        try
        {
            payload = JsonSerializer.Deserialize<QrPayloadDto>(
                FromBase64Url(parts[0]), JsonSerializerOptions.Web);
        }
        catch (JsonException)
        {
            result.Reason = "MALFORMED";
            return result;
        }

        if (payload == null || payload.Rid.Length == 0 || payload.Bid.Length == 0)
        {
            result.Reason = "MALFORMED";
            return result;
        }

        result.ReservationCode = payload.Rid;
        result.BookId = payload.Bid;

        if (DateTimeOffset.UtcNow.ToUnixTimeSeconds() > payload.Exp)
        {
            result.Reason = "EXPIRED";
            return result;
        }

        result.Ok = true;
        return result;
    }

    private static string ToBase64Url(byte[] bytes) =>
        Convert.ToBase64String(bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_');

    private static byte[] FromBase64Url(string text)
    {
        string value = text.Replace('-', '+').Replace('_', '/');

        switch (value.Length % 4)
        {
            case 2: value += "=="; break;
            case 3: value += "="; break;
        }

        return Convert.FromBase64String(value);
    }
}
