import 'package:flutter_web_plugins/url_strategy.dart';

/// Ativa URLs limpas sem `#` no Flutter Web (`/listas`, `/mercado`, `/lista/:id`).
void configureUrlStrategy() {
  usePathUrlStrategy();
}
