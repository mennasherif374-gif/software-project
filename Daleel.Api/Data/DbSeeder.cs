using Daleel.Api.Models;
using Daleel.Api.Services;

namespace Daleel.Api.Data;

public static class DbSeeder
{
    // Runs only when the tables are empty.
    public static void Seed(DaleelDbContext db, IConfiguration config, IWebHostEnvironment environment)
    {
        if (!db.Admins.Any())
        {
            string? password = Environment.GetEnvironmentVariable("SEED_ADMIN_PASSWORD");

            if (string.IsNullOrWhiteSpace(password))
            {
                password = config["Seed:AdminPassword"];
            }

            if (string.IsNullOrWhiteSpace(password))
            {
                if (!environment.IsDevelopment())
                {
                    // A production database must not be seeded with a password
                    // that is written down in the repository.
                    throw new InvalidOperationException(
                        "SEED_ADMIN_PASSWORD is missing. Set it once so the first admin account gets a real password.");
                }

                password = "Admin@1234";
            }

            db.Admins.Add(new Admin
            {
                Name = config["Seed:AdminName"] ?? "Admin",
                Email = (config["Seed:AdminEmail"] ?? "admin@daleel.app").ToLower(),
                Role = "admin",
                PasswordHash = PasswordService.Hash(password),
                CreatedAt = DateTime.UtcNow
            });
        }

        if (!db.Books.Any())
        {
            db.Books.AddRange(
                new Book
                {
                    Id = "BK-01", Title = "أرض زيكولا", Author = "عمرو عبد الحميد",
                    Publisher = "عصير الكتب", Category = "روايات",
                    Price = 150, TotalQuantity = 3, AvailableQuantity = 3
                },
                new Book
                {
                    Id = "BK-02", Title = "في قلبي أنثى عبرية", Author = "خولة حمدي",
                    Publisher = "كيان", Category = "روايات",
                    Price = 100, TotalQuantity = 2, AvailableQuantity = 2
                },
                new Book
                {
                    Id = "BK-03", Title = "1984", Author = "جورج أورويل",
                    Publisher = "غير محدد", Category = "روايات",
                    Price = 120, TotalQuantity = 1, AvailableQuantity = 1
                },
                new Book
                {
                    Id = "BK-04", Title = "أساسيات الشبكات", Author = "أحمد سمير",
                    Publisher = "دار المعرفة", Category = "حاسبات",
                    Price = 200, TotalQuantity = 2, AvailableQuantity = 2
                },
                new Book
                {
                    Id = "BK-05", Title = "مقدمة في الذكاء الاصطناعي", Author = "منى فؤاد",
                    Publisher = "دار النشر الجامعي", Category = "حاسبات",
                    Price = 180, TotalQuantity = 0, AvailableQuantity = 0
                });
        }

        db.SaveChanges();
    }
}
