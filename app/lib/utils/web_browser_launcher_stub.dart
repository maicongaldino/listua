/// Fallback fora da Web (Android/iOS/testes VM).
Future<void> launchExternalUrl(Uri uri) async {
  throw UnsupportedError('Abertura externa não configurada nesta plataforma: $uri');
}

/// Limpa fragmentos de autenticação (`#access_token=...`) da URL na Web.
void clearUrlAuthFragment() {}
