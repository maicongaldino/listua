using FluentValidation;
using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Entities;
using Listua.Domain.Interfaces;

namespace Listua.Application.Users.UseCases.UpsertProfile;

public sealed record UpsertUserProfileCommand(
    string AuthUserId,
    string DisplayName,
    string? Email,
    string AuthProvider,
    string? AvatarUrl,
    string? ThemePreference,
    bool? ReducedMotion,
    bool? NotificationsEnabled,
    string? AcceptedTermsVersion) : ICommand;

public sealed record UpsertUserProfileResponse(
    Guid Id,
    string AuthUserId,
    string DisplayName,
    string? AvatarUrl,
    string AuthProvider,
    string ThemePreference,
    bool ReducedMotion,
    bool NotificationsEnabled,
    string AcceptedTermsVersion) : IResponse;

public sealed class UpsertUserProfileValidator : AbstractValidator<UpsertUserProfileCommand>
{
    public UpsertUserProfileValidator()
    {
        RuleFor(x => x.AuthUserId).NotEmpty().MaximumLength(128);
        RuleFor(x => x.DisplayName)
            .NotEmpty().WithMessage("O apelido é obrigatório.")
            .MinimumLength(2).WithMessage("O apelido deve ter pelo menos 2 caracteres.")
            .MaximumLength(40).WithMessage("O apelido deve ter no máximo 40 caracteres.");
        RuleFor(x => x.Email).EmailAddress().When(x => !string.IsNullOrWhiteSpace(x.Email));
        RuleFor(x => x.AvatarUrl).MaximumLength(500).When(x => !string.IsNullOrWhiteSpace(x.AvatarUrl));
        RuleFor(x => x.ThemePreference)
            .Must(t => t is null || t.Equals("dark", StringComparison.OrdinalIgnoreCase) || t.Equals("light", StringComparison.OrdinalIgnoreCase))
            .WithMessage("Tema deve ser 'dark' ou 'light'.");
    }
}

public sealed class UpsertUserProfileHandler(IUserProfileRepository repository)
    : IHandler<UpsertUserProfileCommand, UpsertUserProfileResponse>
{
    public async Task<UpsertUserProfileResponse> HandleAsync(
        UpsertUserProfileCommand command,
        CancellationToken cancellationToken = default)
    {
        var existing = await repository.GetByAuthUserIdAsync(command.AuthUserId, cancellationToken);
        if (existing is null)
        {
            var created = new UserProfile(
                command.AuthUserId,
                command.DisplayName,
                command.Email,
                command.AuthProvider,
                command.AvatarUrl,
                command.AcceptedTermsVersion);

            if (command.ThemePreference is not null || command.ReducedMotion.HasValue || command.NotificationsEnabled.HasValue)
            {
                created.UpdateProfile(
                    command.DisplayName,
                    command.AvatarUrl,
                    command.ThemePreference,
                    command.ReducedMotion,
                    command.NotificationsEnabled);
            }

            await repository.AddAsync(created, cancellationToken);
            return Map(created);
        }

        existing.UpdateProfile(
            command.DisplayName,
            command.AvatarUrl,
            command.ThemePreference,
            command.ReducedMotion,
            command.NotificationsEnabled);

        await repository.UpdateAsync(existing, cancellationToken);
        return Map(existing);
    }

    private static UpsertUserProfileResponse Map(UserProfile p) =>
        new(p.Id, p.AuthUserId, p.DisplayName, p.AvatarUrl, p.AuthProvider, p.ThemePreference, p.ReducedMotion, p.NotificationsEnabled, p.AcceptedTermsVersion);
}
