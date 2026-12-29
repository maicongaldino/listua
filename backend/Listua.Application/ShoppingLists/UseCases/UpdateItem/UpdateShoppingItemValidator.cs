using FluentValidation;

namespace Listua.Application.ShoppingLists.UseCases.UpdateItem;

public sealed class UpdateShoppingItemValidator : AbstractValidator<UpdateShoppingItemCommand>
{
    public UpdateShoppingItemValidator()
    {
        RuleFor(x => x.Name).NotEmpty().MaximumLength(120);
        RuleFor(x => x.Quantity).GreaterThan(0);
        RuleFor(x => x.Unit).NotEmpty().MaximumLength(20);
        RuleFor(x => x.Notes).MaximumLength(300).When(x => !string.IsNullOrWhiteSpace(x.Notes));
        RuleFor(x => x.EstimatedPrice).GreaterThanOrEqualTo(0).When(x => x.EstimatedPrice.HasValue);
    }
}
