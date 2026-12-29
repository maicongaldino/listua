/// Configuração de ambiente compilada via `--dart-define`.
///
/// Exemplo para apontar ao backend real e Supabase:
/// ```bash
/// flutter run \
///   --dart-define=LISTUA_API_URL=https://api.listua.app \
///   --dart-define=SUPABASE_URL=https://seu-projeto.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=sua-anon-key
/// ```
class AppEnvironment {
  const AppEnvironment({
    required this.apiBaseUrl,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  factory AppEnvironment.fromDartDefine() {
    return const AppEnvironment(
      apiBaseUrl: String.fromEnvironment('LISTUA_API_URL', defaultValue: ''),
      supabaseUrl: String.fromEnvironment('SUPABASE_URL', defaultValue: ''),
      supabaseAnonKey: String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: ''),
    );
  }

  final String apiBaseUrl;
  final String supabaseUrl;
  final String supabaseAnonKey;

  bool get isRemoteEnabled => apiBaseUrl.trim().isNotEmpty;
  bool get isSupabaseConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;
}
