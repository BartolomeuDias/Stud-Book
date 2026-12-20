using Application.Abstractions;
using Infrastructure.Persistence;
using Infrastructure.Storage;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using StudBook.Infrastructure.Seed;

namespace Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, string connectionString)
    {
        services.AddDbContext<StudBookDbContext>(options => options.UseNpgsql(connectionString));
        services.AddScoped<IUserRepository, UserRepository>();
        services.AddScoped<IHorseRepository, HorseRepository>();
        services.AddScoped<IClientRepository, ClientRepository>();
        services.AddScoped<ICompatibilityRuleRepository, CompatibilityRuleRepository>();
        services.AddScoped<DatabaseSeeder>();
        services.AddSingleton<IHorseImageStorage, HorseImageStorage>();
        services.AddScoped<IPlacementRepository, PlacementRepository>();
        services.AddScoped<IHorseRecordRepository, HorseRecordRepository>();
        services.AddScoped<IMatingRepository, MatingRepository>();
        services.AddScoped<IBreedingRequestRepository, BreedingRequestRepository>();
        services.AddScoped<IStubRepository, StubRepository>();
        return services;
    }

    public static async Task InitializeDatabaseAsync(this IServiceProvider services)
    {
        using var scope = services.CreateScope();
        await scope.ServiceProvider.GetRequiredService<DatabaseSeeder>().SeedAsync();
    }
}
