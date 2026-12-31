using FluentValidation;
using Listua.API.Configurations;
using Listua.API.Endpoints.Contracts;
using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Application.ShoppingLists.UseCases.AddItem;
using Listua.Application.ShoppingLists.UseCases.Complete;
using Listua.Application.ShoppingLists.UseCases.Create;
using Listua.Application.ShoppingLists.UseCases.Delete;
using Listua.Application.ShoppingLists.UseCases.Duplicate;
using Listua.Application.ShoppingLists.UseCases.GetAll;
using Listua.Application.ShoppingLists.UseCases.GetByShareCode;
using Listua.Application.ShoppingLists.UseCases.JoinByShareCode;
using Listua.Application.ShoppingLists.UseCases.RemoveItem;
using Listua.Application.ShoppingLists.UseCases.ToggleItem;
using Listua.Application.ShoppingLists.UseCases.UpdateItem;

namespace Listua.API.Endpoints;

public static class ShoppingListEndpoints
{
    public static IEndpointRouteBuilder MapShoppingListEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/lists").WithTags("Listas");

        group.MapGet("/", GetAllAsync);
        group.MapGet("/invite/{shareCode}", GetByShareCodeAsync);
        group.MapPost("/invite/{shareCode}/join", JoinByShareCodeAsync);
        group.MapPost("/", CreateAsync);
        group.MapDelete("/{listId:guid}", DeleteAsync);
        group.MapPost("/{listId:guid}/items", AddItemAsync);
        group.MapPut("/{listId:guid}/items/{itemId:guid}", UpdateItemAsync);
        group.MapPatch("/{listId:guid}/items/{itemId:guid}/toggle", ToggleItemAsync);
        group.MapDelete("/{listId:guid}/items/{itemId:guid}", RemoveItemAsync);
        group.MapPost("/{listId:guid}/complete", CompleteAsync);
        group.MapPost("/{listId:guid}/duplicate", DuplicateAsync);

        return app;
    }

    private static async Task<IResult> GetAllAsync(
        HttpContext http,
        IConfiguration configuration,
        IHandler<GetAllShoppingListsCommand, GetAllShoppingListsResponse> handler,
        CancellationToken ct)
    {
        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        if (SupabaseAuthConfiguration.IsJwtConfigured(configuration) && string.IsNullOrWhiteSpace(authUserId))
            return Results.Unauthorized();

        var response = await handler.HandleAsync(new GetAllShoppingListsCommand(authUserId), ct);
        return Results.Ok(response);
    }

    private static async Task<IResult> GetByShareCodeAsync(
        string shareCode,
        IHandler<GetShoppingListByShareCodeCommand, GetShoppingListByShareCodeResponse> handler,
        CancellationToken ct)
    {
        var response = await handler.HandleAsync(new GetShoppingListByShareCodeCommand(shareCode), ct);
        return response.Found ? Results.Ok(response.List) : Results.NotFound();
    }

    private static async Task<IResult> JoinByShareCodeAsync(
        string shareCode,
        HttpContext http,
        IConfiguration configuration,
        JoinListRequest request,
        IHandler<JoinShoppingListCommand, JoinShoppingListResponse> handler,
        CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(request.DisplayName) || request.DisplayName.Trim().Length < 2)
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["displayName"] = ["Informe um apelido com pelo menos 2 caracteres."]
            });

        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        var effectiveParticipantId = !string.IsNullOrWhiteSpace(authUserId)
            ? authUserId
            : (!string.IsNullOrWhiteSpace(request.GuestId) ? $"guest:{request.GuestId.Trim()}" : null);
        var response = await handler.HandleAsync(
            new JoinShoppingListCommand(shareCode, request.DisplayName, effectiveParticipantId),
            ct);
        return response.Found ? Results.Ok(response.List) : Results.NotFound();
    }

    private static async Task<IResult> CreateAsync(
        HttpContext http,
        IConfiguration configuration,
        CreateShoppingListCommand command,
        IValidator<CreateShoppingListCommand> validator,
        IHandler<CreateShoppingListCommand, CreateShoppingListResponse> handler,
        CancellationToken ct)
    {
        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        if (SupabaseAuthConfiguration.IsJwtConfigured(configuration) && string.IsNullOrWhiteSpace(authUserId))
            return Results.Unauthorized();

        var enriched = command with { OwnerAuthUserId = authUserId ?? command.OwnerAuthUserId };
        var validation = await validator.ValidateAsync(enriched, ct);
        if (!validation.IsValid)
            return Results.ValidationProblem(validation.ToDictionary());

        var response = await handler.HandleAsync(enriched, ct);
        return Results.Created($"/api/v1/lists/{response.Id}", response);
    }

    private static async Task<IResult> AddItemAsync(
        Guid listId,
        HttpContext http,
        IConfiguration configuration,
        AddItemRequest request,
        IValidator<AddShoppingItemCommand> validator,
        IHandler<AddShoppingItemCommand, AddShoppingItemResponse> handler,
        CancellationToken ct)
    {
        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        var command = new AddShoppingItemCommand(
            listId,
            request.Name,
            request.Quantity,
            request.Unit,
            request.Notes,
            request.EstimatedPrice,
            request.PhotoUrl,
            request.Barcode,
            request.AddedBy,
            authUserId);

        var validation = await validator.ValidateAsync(command, ct);
        if (!validation.IsValid)
            return Results.ValidationProblem(validation.ToDictionary());

        var response = await handler.HandleAsync(command, ct);
        return response.Found
            ? Results.Created($"/api/v1/lists/{listId}/items/{response.ItemId}", response)
            : Results.NotFound();
    }

    private static async Task<IResult> UpdateItemAsync(
        Guid listId,
        Guid itemId,
        UpdateItemRequest request,
        IValidator<UpdateShoppingItemCommand> validator,
        IHandler<UpdateShoppingItemCommand, UpdateShoppingItemResponse> handler,
        CancellationToken ct)
    {
        var command = new UpdateShoppingItemCommand(
            listId,
            itemId,
            request.Name,
            request.Quantity,
            request.Unit,
            request.Notes,
            request.EstimatedPrice,
            request.PhotoUrl);

        var validation = await validator.ValidateAsync(command, ct);
        if (!validation.IsValid)
            return Results.ValidationProblem(validation.ToDictionary());

        var response = await handler.HandleAsync(command, ct);
        return response.Found ? Results.Ok(response) : Results.NotFound();
    }

    private static async Task<IResult> ToggleItemAsync(
        Guid listId,
        Guid itemId,
        ToggleItemRequest? request,
        IHandler<ToggleShoppingItemCommand, ToggleShoppingItemResponse> handler,
        CancellationToken ct)
    {
        var response = await handler.HandleAsync(new ToggleShoppingItemCommand(listId, itemId, request?.ActorName), ct);
        return response.Found ? Results.Ok(response) : Results.NotFound();
    }

    private static async Task<IResult> RemoveItemAsync(
        Guid listId,
        Guid itemId,
        IHandler<RemoveShoppingItemCommand, RemoveShoppingItemResponse> handler,
        CancellationToken ct)
    {
        var response = await handler.HandleAsync(new RemoveShoppingItemCommand(listId, itemId), ct);
        return response.Found ? Results.NoContent() : Results.NotFound();
    }

    private static async Task<IResult> CompleteAsync(
        Guid listId,
        HttpContext http,
        IConfiguration configuration,
        IHandler<CompleteShoppingListCommand, CompleteShoppingListResponse> handler,
        CancellationToken ct)
    {
        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        if (SupabaseAuthConfiguration.IsJwtConfigured(configuration) && string.IsNullOrWhiteSpace(authUserId))
            return Results.Unauthorized();

        var response = await handler.HandleAsync(new CompleteShoppingListCommand(listId, authUserId), ct);
        return response.Found && response.Entry is not null
            ? Results.Created($"/api/v1/history/{response.Entry.Id}", response.Entry)
            : Results.NotFound();
    }

    private static async Task<IResult> DuplicateAsync(
        Guid listId,
        DuplicateListRequest? request,
        IHandler<DuplicateShoppingListCommand, DuplicateShoppingListResponse> handler,
        CancellationToken ct)
    {
        var response = await handler.HandleAsync(new DuplicateShoppingListCommand(listId, request?.NewTitle), ct);
        return response.Found
            ? Results.Created($"/api/v1/lists/{response.NewListId}", response)
            : Results.NotFound();
    }

    private static async Task<IResult> DeleteAsync(
        Guid listId,
        HttpContext http,
        IConfiguration configuration,
        IHandler<DeleteShoppingListCommand, DeleteShoppingListResponse> handler,
        CancellationToken ct)
    {
        var authUserId = SupabaseAuthConfiguration.ResolveAuthUserId(http, configuration);
        if (SupabaseAuthConfiguration.IsJwtConfigured(configuration) && string.IsNullOrWhiteSpace(authUserId))
            return Results.Unauthorized();

        var response = await handler.HandleAsync(new DeleteShoppingListCommand(listId, authUserId), ct);
        if (response.Forbidden)
            return Results.Problem(
                title: "Apenas o dono pode excluir esta lista.",
                statusCode: StatusCodes.Status403Forbidden);

        return response.Deleted ? Results.NoContent() : Results.NotFound();
    }
}
