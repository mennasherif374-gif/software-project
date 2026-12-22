using Daleel.Api.Services;

namespace Daleel.Api.Jobs;

public class ExpiryBackgroundJob : BackgroundService
{
    private readonly IServiceProvider _services;
    private readonly ILogger<ExpiryBackgroundJob> _logger;

    public ExpiryBackgroundJob(IServiceProvider services, ILogger<ExpiryBackgroundJob> logger)
    {
        _services = services;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                // Check every minute.
                await Task.Delay(TimeSpan.FromMinutes(1), stoppingToken);

                using IServiceScope scope = _services.CreateScope();
                ReservationExpiryService expiry =
                    scope.ServiceProvider.GetRequiredService<ReservationExpiryService>();

                List<Models.Reservation> expired = await expiry.ExpireOverdueAsync();

                if (expired.Count > 0)
                {
                    _logger.LogInformation("Expired {Count} reservation(s)", expired.Count);
                }
            }
            catch (OperationCanceledException)
            {
                break;
            }
            catch (Exception exception)
            {
                _logger.LogError(exception, "Expiry job failed");
            }
        }
    }
}
