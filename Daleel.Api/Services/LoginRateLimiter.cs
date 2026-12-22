namespace Daleel.Api.Services;

public class LoginRateLimiter
{
    private const int MaxAttempts = 10;
    private static readonly TimeSpan Window = TimeSpan.FromMinutes(5);

    private readonly Dictionary<string, (int Count, DateTime ResetAt)> _attempts = new();
    private readonly object _lock = new();

    public bool IsBlocked(string ip)
    {
        lock (_lock)
        {
            DateTime now = DateTime.UtcNow;

            if (!_attempts.TryGetValue(ip, out (int Count, DateTime ResetAt) record) || now > record.ResetAt)
            {
                record = (0, now.Add(Window));
            }

            record.Count++;
            _attempts[ip] = record;

            return record.Count > MaxAttempts;
        }
    }
}
