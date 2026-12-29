using FluentValidation;

namespace Listua.Application.ShoppingLists.UseCases.Create;

public sealed class CreateShoppingListValidator : AbstractValidator<CreateShoppingListCommand>
{
    public CreateShoppingListValidator()
    {
        RuleFor(x => x.Title)
            .NotEmpty().WithMessage("O nome da lista é obrigatório.")
            .MaximumLength(100).WithMessage("O nome da lista deve ter no máximo 100 caracteres.");

        RuleFor(x => x.Category)
            .NotEmpty().WithMessage("A categoria é obrigatória.")
            .MaximumLength(40);

        RuleFor(x => x.BudgetAmount)
            .GreaterThanOrEqualTo(0).When(x => x.BudgetAmount.HasValue)
            .WithMessage("O orçamento não pode ser negativo.");
    }
}
