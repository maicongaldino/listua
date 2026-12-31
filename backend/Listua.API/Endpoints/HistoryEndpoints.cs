using Listua.API.Configurations;
using Listua.API.Endpoints.Contracts;
using Listua.Application.History.UseCases.Duplicate;
using Listua.Application.History.UseCases.GetAll;
using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.API.Endpoints;

public static class HistoryEndpoints
{
    public static IEndpointRouteBuilder MapHistoryEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/history").WithTags("Histórico");

        group.MapGet("/", GetAllAsync);
        group.MapPost("/{historyId:guid}/duplicate", DuplicateAsync);

        return app;
    }

    private static async Task<IResult> GetAllAsync(
        HttpContext http,
        IConfiguration configuration,
        IHandler<GetShoppingHistoryCommand, GetShoppingHistoryResponse> handler,
        CancellationToken ct)
    {
        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        if (SupabaseAuthConfiguration.IsJwtConfigured(configuration) && string.IsNullOrWhiteSpace(authUserId))
            return Results.Unauthorized();

        var response = await handler.HandleAsync(new GetShoppingHistoryCommand(authUserId), ct);
        return Results.Ok(response);
    }

    private static async Task<IResult> DuplicateAsync(
        Guid historyId,
        HttpContext http,
        IConfiguration configuration,
        DuplicateHistoryRequest? request,
        IHandler<DuplicateFromHistoryCommand, DuplicateFromHistoryResponse> handler,
        CancellationToken ct)
    {
        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        if (SupabaseAuthConfiguration.IsJwtConfigured(configuration) && string.IsNullOrWhiteSpace(authUserId))
            return Results.Unauthorized();

        var response = await handler.HandleAsync(
            new DuplicateFromHistoryCommand(historyId, authUserId, request?.OwnerName, request?.NewTitle),
            ct);

        return response.Found && response.List is not null
            ? Results.Created($"/api/v1/lists/{response.List.Id}", response.List)
            : Results.NotFound();
    }
}
