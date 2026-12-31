using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.GetAll;

public sealed record GetAllShoppingListsCommand(string? AuthUserId = null) : ICommand;
