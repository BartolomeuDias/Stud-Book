using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace Infrastructure.Persistence;

/// <summary>
/// Нужна только командам dotnet ef: собирает модель, не поднимая веб-приложение и сидер.
/// </summary>
public class StudBookDbContextFactory : IDesignTimeDbContextFactory<StudBookDbContext>
{
    public StudBookDbContext CreateDbContext(string[] args)
    {
        var options = new DbContextOptionsBuilder<StudBookDbContext>()
            .UseNpgsql("Host=127.0.0.1;Port=5433;Database=studbook;Username=studbook;Password=studbook")
            .Options;

        return new StudBookDbContext(options);
    }
}
