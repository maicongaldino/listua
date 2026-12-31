using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.Duplicate;

public sealed record DuplicateShoppingListCommand(
    Guid SourceListId,
    string? NewTitle,
    string? AuthUserId = null) : ICommand;
