using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace Daleel.Api.Data;

// Used only by `dotnet ef` at design time, so generating a migration never
// needs a running database or a running API.
public class DaleelDbContextFactory : IDesignTimeDbContextFactory<DaleelDbContext>
{
    public DaleelDbContext CreateDbContext(string[] args)
    {
        string connectionString = Environment.GetEnvironmentVariable("DATABASE_URL")
            ?? "Host=localhost;Port=5433;Database=daleel;Username=daleel;Password=daleel_dev_password";

        var options = new DbContextOptionsBuilder<DaleelDbContext>()
            .UseNpgsql(connectionString)
            .Options;

        return new DaleelDbContext(options);
    }
}
