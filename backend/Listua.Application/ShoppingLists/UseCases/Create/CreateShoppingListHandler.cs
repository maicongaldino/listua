using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Entities;
using Listua.Domain.Interfaces;
using Listua.Domain.ValueObjects;

namespace Listua.Application.ShoppingLists.UseCases.Create;

public sealed class CreateShoppingListHandler(IShoppingListRepository repository)
    : IHandler<CreateShoppingListCommand, CreateShoppingListResponse>
{
    public async Task<CreateShoppingListResponse> HandleAsync(
        CreateShoppingListCommand command,
        CancellationToken cancellationToken = default)
    {
        var budget = command.BudgetAmount.HasValue ? Money.Create(command.BudgetAmount.Value) : (Money?)null;
        var list = new ShoppingList(
            command.Title,
            command.Category,
            budget,
            command.OwnerName,
            command.OwnerAuthUserId);

        await repository.AddAsync(list, cancellationToken);

        return new CreateShoppingListResponse(
            list.Id,
            list.Title,
            list.Category,
            list.BudgetAmount,
            list.ShareCodeValue,
            list.CreatedAtUtc);
    }
}
