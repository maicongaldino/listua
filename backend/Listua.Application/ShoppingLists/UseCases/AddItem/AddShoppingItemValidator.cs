using FluentValidation;

namespace Listua.Application.ShoppingLists.UseCases.AddItem;

public sealed class AddShoppingItemValidator : AbstractValidator<AddShoppingItemCommand>
{
    public AddShoppingItemValidator()
    {
        RuleFor(x => x.Name).NotEmpty().MaximumLength(120);
        RuleFor(x => x.Quantity).GreaterThan(0);
        RuleFor(x => x.Unit).NotEmpty().MaximumLength(20);
        RuleFor(x => x.EstimatedPrice).GreaterThanOrEqualTo(0).When(x => x.EstimatedPrice.HasValue);
    }
}
