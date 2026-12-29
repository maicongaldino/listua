using System.Security.Claims;
using System.Text;
using FluentValidation;
using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Application.ShoppingLists.UseCases.AddItem;
using Listua.Application.ShoppingLists.UseCases.Create;
using Listua.Application.ShoppingLists.UseCases.Duplicate;
using Listua.Application.ShoppingLists.UseCases.GetAll;
using Listua.Application.ShoppingLists.UseCases.GetByShareCode;
using Listua.Application.ShoppingLists.UseCases.RemoveItem;
using Listua.Application.ShoppingLists.UseCases.ToggleItem;
using Listua.Application.Users.UseCases.DeleteProfile;
using Listua.Application.Users.UseCases.GetProfile;
using Listua.Application.Users.UseCases.UpsertProfile;
using Listua.Domain.Services;
using Listua.Infrastructure.Configurations;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// CORS para Flutter Web e landing/convites Cloudflare Pages
var allowedOrigins = builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>();
builder.Services.AddCors(options =>
{
    options.AddPolicy("ListuaDefault", policy =>
    {
        if (allowedOrigins is { Length: > 0 })
        {
            policy.WithOrigins(allowedOrigins).AllowAnyHeader().AllowAnyMethod();
        }
        else
        {
            policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod();
        }
    });
});

// Autenticação Supabase Auth (JWT HS256)
var supabaseJwtSecret = builder.Configuration["Supabase:JwtSecret"];
var supabaseIssuer = builder.Configuration["Supabase:Issuer"];
var supabaseAudience = builder.Configuration["Supabase:Audience"] ?? "authenticated";
var jwtConfigured = !string.IsNullOrWhiteSpace(supabaseJwtSecret);
var allowDevHeaderFallback = builder.Configuration.GetValue<bool?>(
    "Supabase:AllowDevHeaderFallback") ?? !jwtConfigured;

if (jwtConfigured)
{
    builder.Services
        .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
        .AddJwtBearer(options =>
        {
            options.MapInboundClaims = false;
            options.TokenValidationParameters = new TokenValidationParameters
            {
                ValidateIssuerSigningKey = true,
                IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(supabaseJwtSecret!)),
                ValidateIssuer = !string.IsNullOrWhiteSpace(supabaseIssuer),
                ValidIssuer = supabaseIssuer,
                ValidateAudience = !string.IsNullOrWhiteSpace(supabaseAudience),
                ValidAudience = supabaseAudience,
                ValidateLifetime = true,
                ClockSkew = TimeSpan.FromMinutes(1)
            };
        });
}
else
{
    builder.Services.AddAuthentication();
}

builder.Services.AddAuthorization();

builder.Services.AddValidatorsFromAssemblyContaining<CreateShoppingListValidator>();
builder.Services.AddSingleton<ShoppingProgressService>();
builder.Services.AddListuaInfrastructure(builder.Configuration);

builder.Services.AddScoped<IHandler<CreateShoppingListCommand, CreateShoppingListResponse>, CreateShoppingListHandler>();
builder.Services.AddScoped<IHandler<GetAllShoppingListsCommand, GetAllShoppingListsResponse>, GetAllShoppingListsHandler>();
builder.Services.AddScoped<IHandler<AddShoppingItemCommand, AddShoppingItemResponse>, AddShoppingItemHandler>();
builder.Services.AddScoped<IHandler<ToggleShoppingItemCommand, ToggleShoppingItemResponse>, ToggleShoppingItemHandler>();
builder.Services.AddScoped<IHandler<RemoveShoppingItemCommand, RemoveShoppingItemResponse>, RemoveShoppingItemHandler>();
builder.Services.AddScoped<IHandler<GetShoppingListByShareCodeCommand, GetShoppingListByShareCodeResponse>, GetShoppingListByShareCodeHandler>();
builder.Services.AddScoped<IHandler<DuplicateShoppingListCommand, DuplicateShoppingListResponse>, DuplicateShoppingListHandler>();
builder.Services.AddScoped<IHandler<GetUserProfileCommand, GetUserProfileResponse>, GetUserProfileHandler>();
builder.Services.AddScoped<IHandler<UpsertUserProfileCommand, UpsertUserProfileResponse>, UpsertUserProfileHandler>();
builder.Services.AddScoped<IHandler<DeleteUserProfileCommand, DeleteUserProfileResponse>, DeleteUserProfileHandler>();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseCors("ListuaDefault");
app.UseAuthentication();
app.UseAuthorization();

var hasPostgres = !string.IsNullOrWhiteSpace(builder.Configuration.GetConnectionString("DefaultConnection"));

app.MapGet("/health", () => Results.Ok(new
    {
        service = "Listua.API",
        status = "healthy",
        database = hasPostgres ? "postgresql" : "inmemory",
        auth = jwtConfigured ? "supabase-jwt" : "dev-header"
    }))
    .WithName("HealthCheck")
    .WithTags("Sistema");

string? ResolveAuthUserId(HttpContext http)
{
    if (http.User.Identity?.IsAuthenticated == true)
    {
        return http.User.FindFirst("sub")?.Value
            ?? http.User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
    }

    // Se o cliente enviou Authorization Bearer e o JWT falhou, nunca faz fallback para header de dev.
    if (jwtConfigured && http.Request.Headers.ContainsKey("Authorization"))
    {
        return null;
    }

    return allowDevHeaderFallback
        ? http.Request.Headers["X-Auth-User-Id"].FirstOrDefault()
        : null;
}

var usersGroup = app.MapGroup("/api/v1/users").WithTags("Usuários & Perfil");

usersGroup.MapGet("/me", async (
    HttpContext http,
    IHandler<GetUserProfileCommand, GetUserProfileResponse> handler,
    CancellationToken ct) =>
{
    var authUserId = ResolveAuthUserId(http);
    if (string.IsNullOrWhiteSpace(authUserId))
        return Results.Unauthorized();

    var response = await handler.HandleAsync(new GetUserProfileCommand(authUserId), ct);
    return response.Found ? Results.Ok(response) : Results.NotFound();
});

usersGroup.MapPut("/me", async (
    HttpContext http,
    UpsertProfileRequest request,
    IValidator<UpsertUserProfileCommand> validator,
    IHandler<UpsertUserProfileCommand, UpsertUserProfileResponse> handler,
    CancellationToken ct) =>
{
    var authUserId = ResolveAuthUserId(http);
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
});

usersGroup.MapDelete("/me", async (
    HttpContext http,
    IHandler<DeleteUserProfileCommand, DeleteUserProfileResponse> handler,
    CancellationToken ct) =>
{
    var authUserId = ResolveAuthUserId(http);
    if (string.IsNullOrWhiteSpace(authUserId))
        return Results.Unauthorized();

    var response = await handler.HandleAsync(new DeleteUserProfileCommand(authUserId), ct);
    return response.Deleted ? Results.NoContent() : Results.NotFound();
});

var listsGroup = app.MapGroup("/api/v1/lists").WithTags("Listas");

listsGroup.MapGet("/", async (
    IHandler<GetAllShoppingListsCommand, GetAllShoppingListsResponse> handler,
    CancellationToken ct) =>
{
    var response = await handler.HandleAsync(new GetAllShoppingListsCommand(), ct);
    return Results.Ok(response);
});

listsGroup.MapGet("/invite/{shareCode}", async (
    string shareCode,
    IHandler<GetShoppingListByShareCodeCommand, GetShoppingListByShareCodeResponse> handler,
    CancellationToken ct) =>
{
    var response = await handler.HandleAsync(new GetShoppingListByShareCodeCommand(shareCode), ct);
    return response.Found ? Results.Ok(response.List) : Results.NotFound();
});

listsGroup.MapPost("/", async (
    CreateShoppingListCommand command,
    IValidator<CreateShoppingListCommand> validator,
    IHandler<CreateShoppingListCommand, CreateShoppingListResponse> handler,
    CancellationToken ct) =>
{
    var validation = await validator.ValidateAsync(command, ct);
    if (!validation.IsValid)
        return Results.ValidationProblem(validation.ToDictionary());

    var response = await handler.HandleAsync(command, ct);
    return Results.Created($"/api/v1/lists/{response.Id}", response);
});

listsGroup.MapPost("/{listId:guid}/items", async (
    Guid listId,
    AddItemRequest request,
    IValidator<AddShoppingItemCommand> validator,
    IHandler<AddShoppingItemCommand, AddShoppingItemResponse> handler,
    CancellationToken ct) =>
{
    var command = new AddShoppingItemCommand(
        listId,
        request.Name,
        request.Quantity,
        request.Unit,
        request.Notes,
        request.EstimatedPrice,
        request.PhotoUrl,
        request.Barcode);

    var validation = await validator.ValidateAsync(command, ct);
    if (!validation.IsValid)
        return Results.ValidationProblem(validation.ToDictionary());

    var response = await handler.HandleAsync(command, ct);
    return response.Found ? Results.Created($"/api/v1/lists/{listId}/items/{response.ItemId}", response) : Results.NotFound();
});

listsGroup.MapPatch("/{listId:guid}/items/{itemId:guid}/toggle", async (
    Guid listId,
    Guid itemId,
    ToggleItemRequest? request,
    IHandler<ToggleShoppingItemCommand, ToggleShoppingItemResponse> handler,
    CancellationToken ct) =>
{
    var response = await handler.HandleAsync(new ToggleShoppingItemCommand(listId, itemId, request?.ActorName), ct);
    return response.Found ? Results.Ok(response) : Results.NotFound();
});

listsGroup.MapDelete("/{listId:guid}/items/{itemId:guid}", async (
    Guid listId,
    Guid itemId,
    IHandler<RemoveShoppingItemCommand, RemoveShoppingItemResponse> handler,
    CancellationToken ct) =>
{
    var response = await handler.HandleAsync(new RemoveShoppingItemCommand(listId, itemId), ct);
    return response.Found ? Results.NoContent() : Results.NotFound();
});

listsGroup.MapPost("/{listId:guid}/duplicate", async (
    Guid listId,
    DuplicateListRequest? request,
    IHandler<DuplicateShoppingListCommand, DuplicateShoppingListResponse> handler,
    CancellationToken ct) =>
{
    var response = await handler.HandleAsync(new DuplicateShoppingListCommand(listId, request?.NewTitle), ct);
    return response.Found ? Results.Created($"/api/v1/lists/{response.NewListId}", response) : Results.NotFound();
});

app.Run();

public sealed record UpsertProfileRequest(
    string DisplayName,
    string? Email,
    string? AuthProvider,
    string? AvatarUrl,
    string? ThemePreference,
    bool? ReducedMotion,
    bool? NotificationsEnabled,
    string? AcceptedTermsVersion);

public sealed record AddItemRequest(
    string Name,
    decimal Quantity,
    string Unit,
    string? Notes,
    decimal? EstimatedPrice,
    string? PhotoUrl,
    string? Barcode);

public sealed record ToggleItemRequest(string? ActorName);
public sealed record DuplicateListRequest(string? NewTitle);

public partial class Program;
