using System.Security.Cryptography;
using System.Text;
using Daleel.Api.Data;
using Daleel.Api.Hubs;
using Daleel.Api.Jobs;
using Daleel.Api.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;

var builder = WebApplication.CreateBuilder(args);
IWebHostEnvironment environment = builder.Environment;

// ---------------------------------------------------------------------------
// 1) Port. Container hosts (Render, Railway, Fly, Koyeb) hand the port over in
//    the PORT variable and expect the app to listen on it. Locally we keep 4000
//    from appsettings.json.
// ---------------------------------------------------------------------------
string? portVariable = Environment.GetEnvironmentVariable("PORT");

if (!string.IsNullOrWhiteSpace(portVariable) && int.TryParse(portVariable, out int port))
{
    builder.WebHost.UseUrls($"http://0.0.0.0:{port}");
}

// ---------------------------------------------------------------------------
// 2) Secrets. Nothing secret lives in appsettings.json any more: the JWT key,
//    the QR signing secret and the seed password come from environment
//    variables (or user-secrets locally). In Development a random key is
//    generated so the project still starts with zero setup.
// ---------------------------------------------------------------------------
string jwtKey = ResolveSecret(builder.Configuration, environment, "Jwt:Key", "JWT_KEY", 32);
string qrSecret = ResolveSecret(builder.Configuration, environment, "Qr:Secret", "QR_SECRET", 16);
string jwtIssuer = builder.Configuration["Jwt:Issuer"] ?? "DaleelApi";

builder.Configuration["Jwt:Key"] = jwtKey;
builder.Configuration["Qr:Secret"] = qrSecret;

builder.Services.AddControllers();

// ---------------------------------------------------------------------------
// 3) Behind the host's reverse proxy the real client IP and the original
//    scheme arrive in X-Forwarded-For / X-Forwarded-Proto. Without this the
//    login rate limiter sees the proxy IP for every visitor and HTTPS
//    redirects loop.
// ---------------------------------------------------------------------------
builder.Services.Configure<ForwardedHeadersOptions>(options =>
{
    options.ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;
    options.KnownIPNetworks.Clear();
    options.KnownProxies.Clear();
});

// ---------------------------------------------------------------------------
// 4) CORS. Only the origins we list may call the API from a browser. Native
//    apps (Flutter on a phone) send no Origin header, so they are unaffected.
//    Configure with CORS_ORIGINS="https://app.example.com,https://x.example.com"
//    or a Cors:AllowedOrigins array. "*" allows any origin (no credentials) and
//    is meant for a quick demo only.
// ---------------------------------------------------------------------------
string[] allowedOrigins = ReadOrigins(builder.Configuration);

builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        if (allowedOrigins.Contains("*"))
        {
            policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod();
            return;
        }

        if (allowedOrigins.Length == 0)
        {
            if (environment.IsDevelopment())
            {
                // Local Flutter web dev server picks a random port.
                policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod();
                return;
            }

            // No origin configured in production: refuse every browser origin
            // instead of silently allowing all of them.
            policy.SetIsOriginAllowed(_ => false).AllowAnyHeader().AllowAnyMethod();
            return;
        }

        policy.WithOrigins(allowedOrigins).AllowAnyHeader().AllowAnyMethod().AllowCredentials();
    });
});

// ---------------------------------------------------------------------------
// 5) Database. PostgreSQL is the deployed provider (free hosts offer it);
//    SQL Server stays available for a machine that already has it.
// ---------------------------------------------------------------------------
string databaseProvider = (Environment.GetEnvironmentVariable("DB_PROVIDER")
    ?? builder.Configuration["Database:Provider"]
    ?? "postgres").Trim().ToLowerInvariant();

string connectionString = ResolveConnectionString(builder.Configuration, databaseProvider);

builder.Services.AddDbContext<DaleelDbContext>(options =>
{
    switch (databaseProvider)
    {
        case "postgres":
        case "postgresql":
            options.UseNpgsql(connectionString);
            break;

        case "sqlserver":
            options.UseSqlServer(connectionString);
            break;

        default:
            throw new InvalidOperationException(
                $"DB_PROVIDER='{databaseProvider}' is not supported. Use 'postgres' or 'sqlserver'.");
    }
});

builder.Services.AddScoped<TokenService>();
builder.Services.AddScoped<QrService>();
builder.Services.AddScoped<ReservationExpiryService>();

builder.Services.AddSingleton<LoginRateLimiter>();
builder.Services.AddSingleton<RealtimeNotifier>();

builder.Services.AddSignalR();
builder.Services.AddHostedService<ExpiryBackgroundJob>();

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.MapInboundClaims = false;

        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = jwtIssuer,
            ValidateAudience = true,
            ValidAudience = jwtIssuer,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey)),
            ValidateLifetime = true,
            ClockSkew = TimeSpan.Zero
        };

        options.Events = new JwtBearerEvents
        {
            // The SignalR client sends its token in the query string.
            OnMessageReceived = context =>
            {
                string? accessToken = context.Request.Query["access_token"];

                if (!string.IsNullOrEmpty(accessToken) &&
                    context.HttpContext.Request.Path.StartsWithSegments("/hubs"))
                {
                    context.Token = accessToken;
                }

                return Task.CompletedTask;
            },

            // Same JSON error shape as the old Node server.
            OnChallenge = async context =>
            {
                context.HandleResponse();

                bool expired = context.AuthenticateFailure is SecurityTokenExpiredException;
                bool invalidToken = context.AuthenticateFailure != null;

                context.Response.StatusCode = StatusCodes.Status401Unauthorized;

                await context.Response.WriteAsJsonAsync(new
                {
                    error = expired ? "TOKEN_EXPIRED" : "UNAUTHORIZED",
                    message = expired
                        ? "انتهت صلاحية الجلسة، سجّلي دخول تاني"
                        : invalidToken
                            ? "التوكن مش صالح"
                            : "محتاج تسجيل دخول الأول"
                });
            }
        };
    });

builder.Services.AddAuthorization();

var app = builder.Build();

// ---------------------------------------------------------------------------
// 6) Create/migrate the database, then seed it. Retried a few times because a
//    serverless Postgres (Neon) can take a second to wake up on a cold start.
// ---------------------------------------------------------------------------
await InitializeDatabaseAsync(app);

app.UseForwardedHeaders();

app.UseExceptionHandler(errorApp =>
{
    errorApp.Run(async context =>
    {
        Exception? exception = context.Features.Get<IExceptionHandlerFeature>()?.Error;

        Console.WriteLine("[error] " + exception);

        context.Response.StatusCode = StatusCodes.Status500InternalServerError;

        await context.Response.WriteAsJsonAsync(new
        {
            error = "INTERNAL",
            message = "خطأ في السيرفر"
        });
    });
});

// HTTPS is terminated by the host's proxy, so the container itself speaks
// HTTP. HSTS tells the browser to keep using HTTPS from now on.
if (!environment.IsDevelopment())
{
    app.UseHsts();
}

app.UseCors();
app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
app.MapHub<DaleelHub>("/hubs/realtime");

app.MapFallback(() => Results.Json(new
{
    error = "NOT_FOUND",
    message = "المسار مش موجود"
}, statusCode: 404));

Console.WriteLine("========================================");
Console.WriteLine($"  Daleel API is running ({environment.EnvironmentName})");
Console.WriteLine($"  Database provider : {databaseProvider}");
Console.WriteLine($"  CORS origins      : {(allowedOrigins.Length == 0 ? "(none)" : string.Join(", ", allowedOrigins))}");
Console.WriteLine("========================================");

app.Run();

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

static async Task InitializeDatabaseAsync(WebApplication app)
{
    const int attempts = 5;

    // 1) Wait for the database and bring the schema up to date. A serverless
    //    Postgres (Neon) can take a second or two to wake up on a cold start.
    for (int attempt = 1; ; attempt++)
    {
        try
        {
            using IServiceScope scope = app.Services.CreateScope();
            DaleelDbContext db = scope.ServiceProvider.GetRequiredService<DaleelDbContext>();

            if (db.Database.IsNpgsql())
            {
                // PostgreSQL is the deployed provider, so it owns the migrations.
                await db.Database.MigrateAsync();
            }
            else
            {
                // SQL Server on a developer machine: build the schema directly
                // (the SQL Server migrations were replaced by the PostgreSQL set).
                await db.Database.EnsureCreatedAsync();
            }

            break;
        }
        catch (Exception exception) when (attempt < attempts)
        {
            app.Logger.LogWarning(
                exception,
                "Database is not ready (attempt {Attempt}/{Attempts}), retrying in 3s",
                attempt,
                attempts);

            await Task.Delay(TimeSpan.FromSeconds(3));
        }
    }

    // 2) Seed once the schema exists. A configuration mistake here must stop
    //    the app immediately instead of being retried.
    using (IServiceScope scope = app.Services.CreateScope())
    {
        DaleelDbContext db = scope.ServiceProvider.GetRequiredService<DaleelDbContext>();
        DbSeeder.Seed(db, app.Configuration, app.Environment);
    }
}

static string ResolveSecret(IConfiguration config, IWebHostEnvironment environment, string key, string envVariable, int minLength)
{
    string? value = Environment.GetEnvironmentVariable(envVariable);

    if (string.IsNullOrWhiteSpace(value))
    {
        value = config[key];
    }

    bool missing = string.IsNullOrWhiteSpace(value);
    bool tooShort = !missing && value!.Length < minLength;
    bool isPlaceholder = !missing && value!.Contains("change-me", StringComparison.OrdinalIgnoreCase);

    if (missing || tooShort || isPlaceholder)
    {
        if (environment.IsDevelopment())
        {
            string generated = Convert.ToBase64String(RandomNumberGenerator.GetBytes(48));

            Console.WriteLine($"[config] {envVariable} is not set, generated a temporary development value.");

            return generated;
        }

        throw new InvalidOperationException(
            $"{envVariable} is missing or too weak (needs at least {minLength} characters, no 'change-me'). " +
            $"Set it in the host's environment variables before starting the API.");
    }

    return value!;
}

static string[] ReadOrigins(IConfiguration config)
{
    string? fromEnvironment = Environment.GetEnvironmentVariable("CORS_ORIGINS");

    IEnumerable<string> raw = !string.IsNullOrWhiteSpace(fromEnvironment)
        ? fromEnvironment.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
        : config.GetSection("Cors:AllowedOrigins").GetChildren()
            .Select(child => child.Value)
            .Where(value => !string.IsNullOrWhiteSpace(value))
            .Select(value => value!.Trim());

    return raw
        .Select(origin => origin.TrimEnd('/'))
        .Distinct(StringComparer.OrdinalIgnoreCase)
        .ToArray();
}

static string ResolveConnectionString(IConfiguration config, string provider)
{
    string? value = Environment.GetEnvironmentVariable("DATABASE_URL");

    if (string.IsNullOrWhiteSpace(value))
    {
        value = config.GetConnectionString("DefaultConnection");
    }

    if (string.IsNullOrWhiteSpace(value))
    {
        if (provider is "postgres" or "postgresql")
        {
            // Matches docker-compose.yml so `docker compose up` needs no setup.
            value = "Host=localhost;Port=5433;Database=daleel;Username=daleel;Password=daleel_dev_password";
        }
        else
        {
            value = "Server=localhost;Database=DaleelDb;Trusted_Connection=True;TrustServerCertificate=True;MultipleActiveResultSets=true";
        }
    }

    value = value.Trim();

    // Neon, Supabase, Render and friends hand out a postgres:// URL.
    if (value.StartsWith("postgres://", StringComparison.OrdinalIgnoreCase) ||
        value.StartsWith("postgresql://", StringComparison.OrdinalIgnoreCase))
    {
        value = FromPostgresUrl(value);
    }

    return value;
}

// postgres://user:password@host:5432/dbname?sslmode=require
//   -> Host=host;Port=5432;Database=dbname;Username=user;Password=password;SSL Mode=Require
static string FromPostgresUrl(string url)
{
    Uri uri = new(url);

    string[] userInfo = uri.UserInfo.Split(':', 2);

    var builder = new Npgsql.NpgsqlConnectionStringBuilder
    {
        Host = uri.Host,
        Port = uri.IsDefaultPort ? 5432 : uri.Port,
        Database = uri.AbsolutePath.Trim('/'),
        Username = Uri.UnescapeDataString(userInfo[0]),
        Password = userInfo.Length > 1 ? Uri.UnescapeDataString(userInfo[1]) : ""
    };

    foreach (string pair in uri.Query.TrimStart('?').Split('&', StringSplitOptions.RemoveEmptyEntries))
    {
        string[] parts = pair.Split('=', 2);

        if (parts.Length == 2 && parts[0].Equals("sslmode", StringComparison.OrdinalIgnoreCase))
        {
            builder.SslMode = parts[1] switch
            {
                "disable" => Npgsql.SslMode.Disable,
                "allow" => Npgsql.SslMode.Allow,
                "prefer" => Npgsql.SslMode.Prefer,
                "require" => Npgsql.SslMode.Require,
                "verify-ca" => Npgsql.SslMode.VerifyCA,
                "verify-full" => Npgsql.SslMode.VerifyFull,
                _ => Npgsql.SslMode.Prefer
            };
        }
    }

    return builder.ConnectionString;
}
