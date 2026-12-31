using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;
using Listua.Domain.Services;

namespace Listua.Application.ShoppingLists.UseCases.GetAll;

public sealed class GetAllShoppingListsHandler(
    IShoppingListRepository repository,
    ShoppingProgressService progressService)
    : IHandler<GetAllShoppingListsCommand, GetAllShoppingListsResponse>
{
    public async Task<GetAllShoppingListsResponse> HandleAsync(
        GetAllShoppingListsCommand command,
        CancellationToken cancellationToken = default)
    {
        var lists = string.IsNullOrWhiteSpace(command.AuthUserId)
            ? await repository.GetAllAsync(cancellationToken)
            : await repository.GetAllForUserAsync(command.AuthUserId, cancellationToken);

        var summaries = lists.Select(list =>
        {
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

            return new ShoppingListSummaryDto(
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
        }).ToList();

        return new GetAllShoppingListsResponse(summaries);
    }
}
