using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.History.UseCases.GetAll;

public sealed record GetShoppingHistoryCommand(string? AuthUserId = null) : ICommand;
