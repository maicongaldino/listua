using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Application.ShoppingLists.UseCases.GetAll;

namespace Listua.Application.ShoppingLists.UseCases.JoinByShareCode;

public sealed record JoinShoppingListResponse(
    bool Found,
    ShoppingListSummaryDto? List) : IResponse;
