using Application.Auth;
using Application.Clients;
using Application.Services.BreedingRequests;
using Application.Services.CompatibilityRules;
using Application.Services.Horses;
using Application.Services.Placements;
using Application.Services.Records;
using Application.Services.Reports;
using Application.Services.Stubs;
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
        services.AddScoped<IPairCheckService, PairCheckService>();
        services.AddScoped<IBreedingRequestService, BreedingRequestService>();
        services.AddScoped<IPlacementService, PlacementService>();
        services.AddScoped<IHorseRecordService, HorseRecordService>();
        services.AddScoped<IStallionHistoryService, StallionHistoryService>();
        services.AddScoped<IMovementReportService, MovementReportService>();
        services.AddScoped<IStubService, StubService>();
        return services;
    }
}