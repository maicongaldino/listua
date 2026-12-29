using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.Users.UseCases.DeleteProfile;

public sealed record DeleteUserProfileCommand(string AuthUserId) : ICommand;
