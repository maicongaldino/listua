using Microsoft.IdentityModel.Tokens;

namespace Listua.API.Configurations;

/// Cache em memória com refresh automático para chaves públicas JWKS (ECC P-256 / ES256)
/// emitidas por projetos modernos do Supabase Auth (`{Issuer}/.well-known/jwks.json`).
internal sealed class SupabaseJwksCache
{
    private static readonly TimeSpan CacheTtl = TimeSpan.FromMinutes(15);
    private readonly HttpClient _httpClient;
    private readonly string _jwksUrl;
    private readonly object _sync = new();

    private IReadOnlyList<SecurityKey> _keys = [];
    private DateTimeOffset _expiresAtUtc = DateTimeOffset.MinValue;

    public SupabaseJwksCache(string issuer, HttpClient? httpClient = null)
    {
        _jwksUrl = $"{issuer.TrimEnd('/')}/.well-known/jwks.json";
        _httpClient = httpClient ?? new HttpClient { Timeout = TimeSpan.FromSeconds(5) };
    }

    public IEnumerable<SecurityKey> GetSigningKeys(string? kid)
    {
        var now = DateTimeOffset.UtcNow;
        IReadOnlyList<SecurityKey> snapshot;
        bool shouldRefresh;

        lock (_sync)
        {
            snapshot = _keys;
            shouldRefresh = snapshot.Count == 0
                || now >= _expiresAtUtc
                || (!string.IsNullOrWhiteSpace(kid) && !snapshot.Any(k => string.Equals(k.KeyId, kid, StringComparison.Ordinal)));
        }

        if (shouldRefresh)
        {
            snapshot = RefreshKeys();
        }

        if (!string.IsNullOrWhiteSpace(kid))
        {
            var matching = snapshot.Where(k => string.Equals(k.KeyId, kid, StringComparison.Ordinal)).ToList();
            if (matching.Count > 0)
            {
                return matching;
            }
        }

        return snapshot;
    }

    private IReadOnlyList<SecurityKey> RefreshKeys()
    {
        try
        {
            using var response = _httpClient.GetAsync(_jwksUrl).GetAwaiter().GetResult();
            if (!response.IsSuccessStatusCode)
            {
                return _keys;
            }

            var json = response.Content.ReadAsStringAsync().GetAwaiter().GetResult();
            var jwks = new JsonWebKeySet(json);
            var loaded = jwks.GetSigningKeys().ToList();

            lock (_sync)
            {
                _keys = loaded;
                _expiresAtUtc = DateTimeOffset.UtcNow.Add(CacheTtl);
                return _keys;
            }
        }
        catch
        {
            return _keys;
        }
    }
}
