using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.GetByShareCode;

public sealed record GetShoppingListByShareCodeCommand(string ShareCode) : ICommand;
