import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'config/dependencies.dart';
import 'routing/app_router.dart';
import 'ui/auth/view_models/login_viewmodel.dart';
import 'ui/core/themes/atlantic_theme.dart';
import 'ui/history/view_models/history_viewmodel.dart';
import 'ui/home/view_models/home_viewmodel.dart';
import 'ui/market/view_models/market_viewmodel.dart';
import 'ui/profile/view_models/profile_viewmodel.dart';
import 'utils/url_strategy.dart';

void main() {
  final initialUri = Uri.base;
  configureUrlStrategy();
  runApp(ListuaApp(dependencies: AppDependencies.fromEnvironment(initialUri: initialUri)));
}

class ListuaApp extends StatefulWidget {
  const ListuaApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<ListuaApp> createState() => _ListuaAppState();
}

class _ListuaAppState extends State<ListuaApp> {
  late final LoginViewModel _loginVm;
  late final HomeViewModel _homeVm;
  late final MarketViewModel _marketVm;
  late final HistoryViewModel _historyVm;
  late final ProfileViewModel _profileVm;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final deps = widget.dependencies;
    _loginVm = LoginViewModel(authRepository: deps.authRepository);
    _homeVm = HomeViewModel(
      authRepository: deps.authRepository,
      shoppingListRepository: deps.shoppingListRepository,
      preferencesRepository: deps.preferencesRepository,
    );
    _marketVm = MarketViewModel(
      shoppingListRepository: deps.shoppingListRepository,
      preferencesRepository: deps.preferencesRepository,
    );
    _historyVm = HistoryViewModel(shoppingListRepository: deps.shoppingListRepository);
    _profileVm = ProfileViewModel(
      authRepository: deps.authRepository,
      preferencesRepository: deps.preferencesRepository,
    );
    _router = buildListuaRouter(
      dependencies: deps,
      loginVm: _loginVm,
      homeVm: _homeVm,
      marketVm: _marketVm,
      historyVm: _historyVm,
      profileVm: _profileVm,
    );
    deps.initialize();
  }

  @override
  void dispose() {
    _router.dispose();
    _loginVm.dispose();
    _homeVm.dispose();
    _marketVm.dispose();
    _historyVm.dispose();
    _profileVm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefsRepo = widget.dependencies.preferencesRepository;

    return ListenableBuilder(
      listenable: prefsRepo,
      builder: (context, _) {
        final prefs = prefsRepo.preferences;

        return MaterialApp.router(
          title: 'Listua',
          debugShowCheckedModeBanner: false,
          themeMode: prefs.themeMode,
          theme: AtlanticTheme.light(),
          darkTheme: AtlanticTheme.dark(),
          routerConfig: _router,
          builder: (context, child) {
            if (!prefs.largeText || child == null) {
              return child ?? const SizedBox.shrink();
            }
            final mq = MediaQuery.of(context);
            final currentScale = mq.textScaler.scale(1.0);
            final targetScale = currentScale < 1.18 ? 1.18 : currentScale;
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(targetScale)),
              child: child,
            );
          },
        );
      },
    );
  }
}
