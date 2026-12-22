using Daleel.Api.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage.ValueConversion;

namespace Daleel.Api.Data;

public class DaleelDbContext : DbContext
{
    public DaleelDbContext(DbContextOptions<DaleelDbContext> options) : base(options)
    {
    }

    public DbSet<Admin> Admins => Set<Admin>();
    public DbSet<Book> Books => Set<Book>();
    public DbSet<Reservation> Reservations => Set<Reservation>();

    private static readonly ValueConverter<DateTime, DateTime> UtcConverter =
        new(value => value, value => DateTime.SpecifyKind(value, DateTimeKind.Utc));

    private static readonly ValueConverter<DateTime?, DateTime?> NullableUtcConverter =
        new(value => value, value => value.HasValue ? DateTime.SpecifyKind(value.Value, DateTimeKind.Utc) : value);

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        // The check constraint and the filtered index are written in raw SQL,
        // so they need the identifier quoting of the provider that is in use.
        bool isSqlServer = Database.ProviderName?.Contains("SqlServer", StringComparison.OrdinalIgnoreCase) == true;

        string availableQuantityCheck = isSqlServer
            ? "[AvailableQuantity] >= 0 AND [AvailableQuantity] <= [TotalQuantity]"
            : "\"AvailableQuantity\" >= 0 AND \"AvailableQuantity\" <= \"TotalQuantity\"";

        string clientRequestIdFilter = isSqlServer
            ? "[ClientRequestId] IS NOT NULL"
            : "\"ClientRequestId\" IS NOT NULL";

        modelBuilder.Entity<Admin>(entity =>
        {
            entity.HasKey(admin => admin.Id);

            entity.Property(admin => admin.Name).HasMaxLength(100).IsRequired();
            entity.Property(admin => admin.Email).HasMaxLength(200).IsRequired();
            entity.Property(admin => admin.Role).HasMaxLength(20).IsRequired();
            entity.Property(admin => admin.PasswordHash).HasMaxLength(500).IsRequired();
            entity.Property(admin => admin.CreatedAt).HasConversion(UtcConverter);

            entity.HasIndex(admin => admin.Email).IsUnique();
        });

        modelBuilder.Entity<Book>(entity =>
        {
            entity.HasKey(book => book.Id);

            entity.Property(book => book.Id).HasMaxLength(20);
            entity.Property(book => book.Title).HasMaxLength(200).IsRequired();
            entity.Property(book => book.Author).HasMaxLength(100);
            entity.Property(book => book.Publisher).HasMaxLength(100);
            entity.Property(book => book.Category).HasMaxLength(50);
            entity.Property(book => book.Price).HasPrecision(10, 2);

            entity.ToTable(table => table.HasCheckConstraint(
                "CK_Books_AvailableQuantity",
                availableQuantityCheck));
        });

        modelBuilder.Entity<Reservation>(entity =>
        {
            entity.HasKey(reservation => reservation.Id);

            entity.Property(reservation => reservation.BookTitle).HasMaxLength(200).IsRequired();
            entity.Property(reservation => reservation.UserName).HasMaxLength(100).IsRequired();
            entity.Property(reservation => reservation.UserPhone).HasMaxLength(20);
            entity.Property(reservation => reservation.ClientRequestId).HasMaxLength(100);
            entity.Property(reservation => reservation.Status).HasMaxLength(20).IsRequired();

            entity.Property(reservation => reservation.CreatedAt).HasConversion(UtcConverter);
            entity.Property(reservation => reservation.ExpiresAt).HasConversion(UtcConverter);
            entity.Property(reservation => reservation.CollectedAt).HasConversion(NullableUtcConverter);
            entity.Property(reservation => reservation.CancelledAt).HasConversion(NullableUtcConverter);
            entity.Property(reservation => reservation.ExpiredAt).HasConversion(NullableUtcConverter);

            entity.HasIndex(reservation => reservation.ClientRequestId)
                .IsUnique()
                .HasFilter(clientRequestIdFilter);

            entity.HasOne(reservation => reservation.Book)
                .WithMany(book => book.Reservations)
                .HasForeignKey(reservation => reservation.BookId)
                .OnDelete(DeleteBehavior.Restrict);

            entity.HasOne(reservation => reservation.CreatedByAdmin)
                .WithMany(admin => admin.Reservations)
                .HasForeignKey(reservation => reservation.CreatedByAdminId)
                .OnDelete(DeleteBehavior.Restrict);
        });
    }
}
