using System.Text.Json;
using Listua.Application.History.UseCases.GetAll;
using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Application.ShoppingLists.UseCases.GetAll;
using Listua.Domain.Entities;
using Listua.Domain.Interfaces;
using Listua.Domain.Services;
using Listua.Domain.ValueObjects;

namespace Listua.Application.History.UseCases.Duplicate;

public sealed class DuplicateFromHistoryHandler(
    IShoppingHistoryRepository historyRepository,
    IShoppingListRepository listRepository,
    ShoppingProgressService progressService)
    : IHandler<DuplicateFromHistoryCommand, DuplicateFromHistoryResponse>
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public async Task<DuplicateFromHistoryResponse> HandleAsync(
        DuplicateFromHistoryCommand command,
        CancellationToken cancellationToken = default)
    {
        var entry = await historyRepository.GetByIdAsync(command.HistoryId, cancellationToken);
        if (entry is null)
            return new DuplicateFromHistoryResponse(false, null);

        if (!string.IsNullOrWhiteSpace(command.AuthUserId) && !entry.IsOwnedBy(command.AuthUserId))
            return new DuplicateFromHistoryResponse(false, null);

        var title = string.IsNullOrWhiteSpace(command.NewTitle)
            ? $"{entry.Title} (Nova)"
            : command.NewTitle.Trim();
        var budget = entry.TotalSpent > 0m ? Money.Create(entry.TotalSpent) : (Money?)null;
        var ownerAuthId = string.IsNullOrWhiteSpace(command.AuthUserId)
            ? entry.OwnerAuthUserId
            : command.AuthUserId;

        var list = new ShoppingList(
            title,
            entry.Category,
            budget,
            command.OwnerName,
            ownerAuthId);

        List<ShoppingHistoryItemDto> snapshotItems;
        try
        {
            snapshotItems = JsonSerializer.Deserialize<List<ShoppingHistoryItemDto>>(entry.ItemsJson, JsonOptions) ?? [];
        }
        catch (JsonException)
        {
            snapshotItems = [];
        }

        foreach (var item in snapshotItems)
        {
            if (string.IsNullOrWhiteSpace(item.Name)) continue;
            var qty = item.Quantity > 0m ? item.Quantity : 1m;
            var price = item.EstimatedPrice.HasValue && item.EstimatedPrice.Value >= 0m
                ? Money.Create(item.EstimatedPrice.Value)
                : (Money?)null;
            list.AddItem(
                item.Name,
                Quantity.Create(qty, string.IsNullOrWhiteSpace(item.Unit) ? "un" : item.Unit),
                item.Notes,
                price,
                item.PhotoUrl,
                item.Barcode,
                list.OwnerName,
                ownerAuthId);
        }

        await listRepository.AddAsync(list, cancellationToken);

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

        return new DuplicateFromHistoryResponse(true, summary);
    }
}
