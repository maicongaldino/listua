using FluentValidation;
using Listua.Application.History.UseCases.Duplicate;
using Listua.Application.History.UseCases.GetAll;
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
using Listua.Application.Users.UseCases.DeleteProfile;
using Listua.Application.Users.UseCases.GetProfile;
using Listua.Application.Users.UseCases.UpsertProfile;
using Listua.Domain.Services;

namespace Listua.API.Configurations;

public static class UseCasesConfiguration
{
    public static WebApplicationBuilder AddListuaUseCases(this WebApplicationBuilder builder)
    {
        builder.Services.AddValidatorsFromAssemblyContaining<CreateShoppingListValidator>();
        builder.Services.AddSingleton<ShoppingProgressService>();

        builder.Services.AddScoped<IHandler<CreateShoppingListCommand, CreateShoppingListResponse>, CreateShoppingListHandler>();
        builder.Services.AddScoped<IHandler<DeleteShoppingListCommand, DeleteShoppingListResponse>, DeleteShoppingListHandler>();
        builder.Services.AddScoped<IHandler<GetAllShoppingListsCommand, GetAllShoppingListsResponse>, GetAllShoppingListsHandler>();
        builder.Services.AddScoped<IHandler<GetShoppingListByShareCodeCommand, GetShoppingListByShareCodeResponse>, GetShoppingListByShareCodeHandler>();
        builder.Services.AddScoped<IHandler<JoinShoppingListCommand, JoinShoppingListResponse>, JoinShoppingListHandler>();
        builder.Services.AddScoped<IHandler<AddShoppingItemCommand, AddShoppingItemResponse>, AddShoppingItemHandler>();
        builder.Services.AddScoped<IHandler<UpdateShoppingItemCommand, UpdateShoppingItemResponse>, UpdateShoppingItemHandler>();
        builder.Services.AddScoped<IHandler<ToggleShoppingItemCommand, ToggleShoppingItemResponse>, ToggleShoppingItemHandler>();
        builder.Services.AddScoped<IHandler<RemoveShoppingItemCommand, RemoveShoppingItemResponse>, RemoveShoppingItemHandler>();
        builder.Services.AddScoped<IHandler<CompleteShoppingListCommand, CompleteShoppingListResponse>, CompleteShoppingListHandler>();
        builder.Services.AddScoped<IHandler<DuplicateShoppingListCommand, DuplicateShoppingListResponse>, DuplicateShoppingListHandler>();

        builder.Services.AddScoped<IHandler<GetShoppingHistoryCommand, GetShoppingHistoryResponse>, GetShoppingHistoryHandler>();
        builder.Services.AddScoped<IHandler<DuplicateFromHistoryCommand, DuplicateFromHistoryResponse>, DuplicateFromHistoryHandler>();

        builder.Services.AddScoped<IHandler<GetUserProfileCommand, GetUserProfileResponse>, GetUserProfileHandler>();
        builder.Services.AddScoped<IHandler<UpsertUserProfileCommand, UpsertUserProfileResponse>, UpsertUserProfileHandler>();
        builder.Services.AddScoped<IHandler<DeleteUserProfileCommand, DeleteUserProfileResponse>, DeleteUserProfileHandler>();

        return builder;
    }
}
