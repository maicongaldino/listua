using Listua.Application.History.UseCases.GetAll;
using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.Complete;

public sealed record CompleteShoppingListResponse(
    bool Found,
    ShoppingHistoryEntryDto? Entry,
    bool Forbidden = false) : IResponse;
