using System.Text;
using Daleel.Api.Data;
using Daleel.Api.Hubs;
using Daleel.Api.Jobs;
using Daleel.Api.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();

builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
        policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod());
});

builder.Services.AddDbContext<DaleelDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

builder.Services.AddScoped<TokenService>();
builder.Services.AddScoped<QrService>();
builder.Services.AddScoped<ReservationExpiryService>();

builder.Services.AddSingleton<LoginRateLimiter>();
builder.Services.AddSingleton<RealtimeNotifier>();

builder.Services.AddSignalR();
builder.Services.AddHostedService<ExpiryBackgroundJob>();

string jwtKey = builder.Configuration["Jwt:Key"] ?? throw new InvalidOperationException("Jwt:Key is missing");
string jwtIssuer = builder.Configuration["Jwt:Issuer"] ?? "DaleelApi";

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

using (IServiceScope scope = app.Services.CreateScope())
{
    DaleelDbContext db = scope.ServiceProvider.GetRequiredService<DaleelDbContext>();

    // Creates the database and applies migrations on startup.
    db.Database.Migrate();
    DbSeeder.Seed(db, builder.Configuration);
}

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
Console.WriteLine("  Daleel API is running on http://localhost:4000");
Console.WriteLine("  Login: admin@daleel.app / Admin@1234");
Console.WriteLine("========================================");

app.Run();
