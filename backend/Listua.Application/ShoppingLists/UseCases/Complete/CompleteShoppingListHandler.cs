using System.Text.Json;
using Listua.Application.History.UseCases.GetAll;
using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Entities;
using Listua.Domain.Interfaces;

namespace Listua.Application.ShoppingLists.UseCases.Complete;

public sealed class CompleteShoppingListHandler(
    IShoppingListRepository listRepository,
    IShoppingHistoryRepository historyRepository)
    : IHandler<CompleteShoppingListCommand, CompleteShoppingListResponse>
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public async Task<CompleteShoppingListResponse> HandleAsync(
        CompleteShoppingListCommand command,
        CancellationToken cancellationToken = default)
    {
        var list = await listRepository.GetByIdAsync(command.ListId, cancellationToken);
        if (list is null)
            return new CompleteShoppingListResponse(false, null);

        if (!list.HasAccess(command.AuthUserId))
            return new CompleteShoppingListResponse(false, null, Forbidden: true);

        var purchasedItems = list.Items.Where(i => i.IsPurchased).ToList();
        var itemsForTotal = purchasedItems.Count > 0 ? purchasedItems : list.Items.ToList();
        var totalSpent = itemsForTotal.Sum(i => (i.EstimatedPrice ?? 0m) * i.QuantityValue);
        var itemsCount = purchasedItems.Count > 0 ? purchasedItems.Count : list.Items.Count;

        var snapshotItems = list.Items.Select(i => new ShoppingHistoryItemDto(
            i.Name,
            i.QuantityValue,
            i.Unit,
            i.Notes,
            i.EstimatedPrice,
            i.PhotoUrl,
            i.Barcode)).ToList();

        var itemsJson = JsonSerializer.Serialize(snapshotItems, JsonOptions);
        var ownerAuthId = string.IsNullOrWhiteSpace(command.AuthUserId)
            ? list.OwnerAuthUserId
            : command.AuthUserId;

        var entry = new ShoppingHistoryEntry(
            list.Id,
            ownerAuthId,
            list.Title,
            list.Category,
            totalSpent,
            itemsCount,
            itemsJson);

        await historyRepository.AddAsync(entry, cancellationToken);

        list.ResetPurchasedItems();
        await listRepository.UpdateAsync(list, cancellationToken);

        var dto = new ShoppingHistoryEntryDto(
            entry.Id,
            entry.SourceListId,
            entry.Title,
            entry.Category,
            entry.TotalSpent,
            entry.ItemsCount,
            entry.CompletedAtUtc,
            snapshotItems);

        return new CompleteShoppingListResponse(true, dto);
    }
}
