namespace Listua.Domain.ValueObjects;

public readonly record struct ShareCode(string Value)
{
    public static ShareCode Generate()
    {
        var token = Guid.NewGuid().ToString("N")[..8].ToUpperInvariant();
        return new ShareCode($"LST-{token}");
    }
}
