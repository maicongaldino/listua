import 'package:flutter/material.dart';

import 'config/dependencies.dart';
import 'main.dart';

/// Entrypoint de desenvolvimento com repositórios locais (padrão Compass App / docs.flutter.dev).
void main() {
  runApp(ListuaApp(dependencies: AppDependencies.local()));
}
