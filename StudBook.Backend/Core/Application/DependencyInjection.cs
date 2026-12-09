using Application.Auth;
using Application.Clients;
using Application.Services.CompatibilityRules;
using Application.Services.Horses;
using Application.Services.Placements;
using Microsoft.Extensions.DependencyInjection;

namespace Application;
public static class DependencyInjection
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddScoped<IAuthService, AuthService>();
        services.AddScoped<IHorseService, HorseService>();
        services.AddScoped<IClientService, ClientService>();
        services.AddScoped<ICompatibilityRuleService, CompatibilityRuleService>();
        services.AddScoped<IPlacementService, PlacementService>();
        return services;
    }
}