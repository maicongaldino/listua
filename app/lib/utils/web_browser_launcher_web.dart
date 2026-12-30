import 'dart:js_interop';

@JS('window.location.assign')
external void _locationAssign(JSString url);

@JS('window.history.replaceState')
external void _historyReplaceState(JSAny? data, JSString title, JSString url);

@JS('window.location.pathname')
external JSString get _locationPathname;

@JS('window.location.search')
external JSString get _locationSearch;

/// Redireciona o navegador (Web/PWA) para a URL de autenticação OAuth do Supabase.
Future<void> launchExternalUrl(Uri uri) async {
  _locationAssign(uri.toString().toJS);
}

/// Remove fragmentos sensíveis (`#access_token=...` / `#error=...`) da barra de endereços.
void clearUrlAuthFragment() {
  final cleanUrl = '${_locationPathname.toDart}${_locationSearch.toDart}';
  _historyReplaceState(null, ''.toJS, cleanUrl.toJS);
}
