using FluentValidation;

namespace Listua.Application.Users.UseCases.UpsertProfile;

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
