using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Application.ShoppingLists.UseCases.GetAll;

namespace Listua.Application.History.UseCases.Duplicate;

public sealed record DuplicateFromHistoryResponse(
    bool Found,
    ShoppingListSummaryDto? List) : IResponse;
