using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.History.UseCases.GetAll;

public sealed record GetShoppingHistoryResponse(IReadOnlyCollection<ShoppingHistoryEntryDto> Entries) : IResponse;
