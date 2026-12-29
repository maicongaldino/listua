using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.Users.UseCases.GetProfile;

public sealed record GetUserProfileCommand(string AuthUserId) : ICommand;
