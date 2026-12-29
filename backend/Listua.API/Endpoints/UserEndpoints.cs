using FluentValidation;
using Listua.API.Configurations;
using Listua.API.Endpoints.Contracts;
using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Application.Users.UseCases.DeleteProfile;
using Listua.Application.Users.UseCases.GetProfile;
using Listua.Application.Users.UseCases.UpsertProfile;

namespace Listua.API.Endpoints;

public static class UserEndpoints
{
    public static IEndpointRouteBuilder MapUserEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/users").WithTags("Usuários & Perfil");

        group.MapGet("/me", GetProfileAsync);
        group.MapPut("/me", UpsertProfileAsync);
        group.MapDelete("/me", DeleteProfileAsync);

        return app;
    }

    private static async Task<IResult> GetProfileAsync(
        HttpContext http,
        IConfiguration configuration,
        IHandler<GetUserProfileCommand, GetUserProfileResponse> handler,
        CancellationToken ct)
    {
        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        if (string.IsNullOrWhiteSpace(authUserId))
            return Results.Unauthorized();

        var response = await handler.HandleAsync(new GetUserProfileCommand(authUserId), ct);
        return response.Found ? Results.Ok(response) : Results.NotFound();
    }

    private static async Task<IResult> UpsertProfileAsync(
        HttpContext http,
        IConfiguration configuration,
        UpsertProfileRequest request,
        IValidator<UpsertUserProfileCommand> validator,
        IHandler<UpsertUserProfileCommand, UpsertUserProfileResponse> handler,
        CancellationToken ct)
    {
        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        if (string.IsNullOrWhiteSpace(authUserId))
            return Results.Unauthorized();

        var command = new UpsertUserProfileCommand(
            authUserId,
            request.DisplayName,
            request.Email,
            request.AuthProvider ?? "google",
            request.AvatarUrl,
            request.ThemePreference,
            request.ReducedMotion,
            request.NotificationsEnabled,
            request.AcceptedTermsVersion);

        var validation = await validator.ValidateAsync(command, ct);
        if (!validation.IsValid)
            return Results.ValidationProblem(validation.ToDictionary());

        var response = await handler.HandleAsync(command, ct);
        return Results.Ok(response);
    }

    private static async Task<IResult> DeleteProfileAsync(
        HttpContext http,
        IConfiguration configuration,
        IHandler<DeleteUserProfileCommand, DeleteUserProfileResponse> handler,
        CancellationToken ct)
    {
        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        if (string.IsNullOrWhiteSpace(authUserId))
            return Results.Unauthorized();

        var response = await handler.HandleAsync(new DeleteUserProfileCommand(authUserId), ct);
        return response.Deleted ? Results.NoContent() : Results.NotFound();
    }
}
