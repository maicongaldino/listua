using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Application.ShoppingLists.UseCases.GetAll;

namespace Listua.Application.ShoppingLists.UseCases.GetByShareCode;

public sealed record GetShoppingListByShareCodeResponse(
    bool Found,
    ShoppingListSummaryDto? List) : IResponse;
