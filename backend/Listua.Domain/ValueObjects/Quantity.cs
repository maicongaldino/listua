namespace Listua.Domain.ValueObjects;

public readonly record struct Quantity(decimal Value, string Unit)
{
    public static Quantity Create(decimal value, string unit)
    {
        if (value <= 0)
            throw new ArgumentOutOfRangeException(nameof(value), "A quantidade deve ser maior que zero.");

        var normalizedUnit = string.IsNullOrWhiteSpace(unit) ? "un" : unit.Trim();
        return new Quantity(value, normalizedUnit);
    }
}
