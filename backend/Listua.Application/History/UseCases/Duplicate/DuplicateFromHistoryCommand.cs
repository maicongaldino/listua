using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.History.UseCases.Duplicate;

public sealed record DuplicateFromHistoryCommand(
    Guid HistoryId,
    string? AuthUserId = null,
    string? OwnerName = null,
    string? NewTitle = null) : ICommand;
