namespace Listua.Domain.ValueObjects;

public readonly record struct Money(decimal Amount, string Currency = "BRL")
{
    public static Money Zero(string currency = "BRL") => new(0m, currency);

    public static Money Create(decimal amount, string currency = "BRL")
    {
        if (amount < 0)
            throw new ArgumentOutOfRangeException(nameof(amount), "O valor monetário não pode ser negativo.");

        return new Money(decimal.Round(amount, 2), string.IsNullOrWhiteSpace(currency) ? "BRL" : currency.Trim().ToUpperInvariant());
    }

    public Money Add(Money other) => Create(Amount + other.Amount, Currency);
}
