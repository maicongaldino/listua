using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Application.ShoppingLists.UseCases.GetAll;
using Listua.Domain.Interfaces;
using Listua.Domain.Services;

namespace Listua.Application.ShoppingLists.UseCases.GetByShareCode;

public sealed class GetShoppingListByShareCodeHandler(
    IShoppingListRepository repository,
    ShoppingProgressService progressService)
    : IHandler<GetShoppingListByShareCodeCommand, GetShoppingListByShareCodeResponse>
{
    public async Task<GetShoppingListByShareCodeResponse> HandleAsync(
        GetShoppingListByShareCodeCommand command,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(command.ShareCode))
            return new GetShoppingListByShareCodeResponse(false, null);

        var normalized = command.ShareCode.Trim().ToUpperInvariant();
        var list = await repository.GetByShareCodeAsync(normalized, cancellationToken);
        if (list is null)
            return new GetShoppingListByShareCodeResponse(false, null);

        var progress = progressService.Calculate(list);
        var items = list.Items.Select(i => new ShoppingItemDto(
            i.Id,
            i.Name,
            i.QuantityValue,
            i.Unit,
            i.Notes,
            i.EstimatedPrice,
            i.PhotoUrl,
            i.IsPurchased,
            i.PurchasedBy,
            i.AddedBy,
            i.AddedByAuthUserId)).ToList();

        var participants = list.Participants
            .OrderBy(p => p.Role == "owner" ? 0 : 1)
            .ThenBy(p => p.JoinedAtUtc)
            .Select(p => new ShoppingParticipantDto(
                p.Id,
                p.DisplayName,
                p.Role,
                p.AuthUserId,
                p.JoinedAtUtc))
            .ToList();

        var summary = new ShoppingListSummaryDto(
            list.Id,
            list.Title,
            list.Category,
            list.BudgetAmount,
            list.ShareCodeValue,
            list.IsCompleted,
            progress.TotalItems,
            progress.PurchasedItems,
            progress.CompletionRatio,
            progress.EstimatedTotal,
            progress.PurchasedTotal,
            items,
            list.OwnerName,
            list.OwnerAuthUserId,
            participants);

        return new GetShoppingListByShareCodeResponse(true, summary);
    }
}
