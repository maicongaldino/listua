using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;

namespace Listua.Application.ShoppingLists.UseCases.Duplicate;

public sealed record DuplicateShoppingListCommand(Guid SourceListId, string? NewTitle) : ICommand;

public sealed record DuplicateShoppingListResponse(
    bool Found,
    Guid? NewListId,
    string? Title,
    int CopiedItemsCount) : IResponse;

public sealed class DuplicateShoppingListHandler(IShoppingListRepository repository)
    : IHandler<DuplicateShoppingListCommand, DuplicateShoppingListResponse>
{
    public async Task<DuplicateShoppingListResponse> HandleAsync(
        DuplicateShoppingListCommand command,
        CancellationToken cancellationToken = default)
    {
        var source = await repository.GetByIdAsync(command.SourceListId, cancellationToken);
        if (source is null)
            return new DuplicateShoppingListResponse(false, null, null, 0);

        var clone = source.Duplicate(command.NewTitle);
        await repository.AddAsync(clone, cancellationToken);

        return new DuplicateShoppingListResponse(true, clone.Id, clone.Title, clone.Items.Count);
    }
}
