import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/dependencies.dart';
import '../utils/result.dart';
import '../ui/auth/view_models/login_viewmodel.dart';
import '../ui/auth/widgets/login_screen.dart';
import '../ui/core/ui/atlantic_backdrop.dart';
import '../ui/core/ui/atlantic_glass_bars.dart';
import '../ui/history/view_models/history_viewmodel.dart';
import '../ui/history/widgets/history_screen.dart';
import '../ui/home/view_models/home_viewmodel.dart';
import '../ui/home/widgets/home_screen.dart';
import '../ui/list_detail/view_models/list_detail_viewmodel.dart';
import '../ui/list_detail/widgets/list_detail_screen.dart';
import '../ui/market/view_models/market_viewmodel.dart';
import '../ui/market/widgets/market_screen.dart';
import '../ui/profile/view_models/profile_viewmodel.dart';
import '../ui/profile/widgets/profile_screen.dart';
import 'routes.dart';

const _listuaNavItems = [
  AtlanticNavItem(
    label: 'Listas',
    icon: Icons.list_alt_outlined,
    selectedIcon: Icons.list_alt_rounded,
  ),
  AtlanticNavItem(
    label: 'Mercado',
    icon: Icons.storefront_outlined,
    selectedIcon: Icons.storefront_rounded,
  ),
  AtlanticNavItem(
    label: 'Histórico',
    icon: Icons.history_outlined,
    selectedIcon: Icons.history_rounded,
  ),
  AtlanticNavItem(
    label: 'Perfil',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
  ),
];

/// Constrói o [GoRouter] principal do Listua com URLs reais na Web,
/// deep links no Mobile e guarda reativa de autenticação.
GoRouter buildListuaRouter({
  required AppDependencies dependencies,
  required LoginViewModel loginVm,
  required HomeViewModel homeVm,
  required MarketViewModel marketVm,
  required HistoryViewModel historyVm,
  required ProfileViewModel profileVm,
}) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'listua-root');
  final authRepo = dependencies.authRepository;
  final prefsRepo = dependencies.preferencesRepository;
  String? pendingInviteCode = dependencies.initialUri?.queryParameters['convite'];

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: authRepo.isAuthenticated ? Routes.lists : Routes.login,
    refreshListenable: authRepo,
    redirect: (context, state) {
      final isAuth = authRepo.isAuthenticated;
      final loc = state.matchedLocation;

      if (loc.startsWith('/convite/')) {
        final code = state.pathParameters['code'];
        if (code != null && code.isNotEmpty) {
          pendingInviteCode = code;
        }
      }
      final queryInvite = state.uri.queryParameters['convite'];
      if (queryInvite != null && queryInvite.isNotEmpty) {
        pendingInviteCode = queryInvite;
      }

      if (!isAuth) {
        return loc == Routes.login ? null : Routes.login;
      }

      if (pendingInviteCode != null && pendingInviteCode!.isNotEmpty) {
        final codeToJoin = pendingInviteCode!;
        pendingInviteCode = null;
        return Routes.invite(codeToJoin);
      }

      if (loc == '/' || loc == Routes.login) {
        return Routes.lists;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: Routes.login,
        builder: (context, state) => LoginScreen(viewModel: loginVm),
      ),
      GoRoute(
        path: '/convite/:code',
        builder: (context, state) {
          final code = state.pathParameters['code'] ?? '';
          return _InviteJoinRoutePage(code: code, dependencies: dependencies);
        },
      ),
      GoRoute(
        path: '/lista/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final listId = state.pathParameters['id'] ?? '';
          return _ListDetailRoutePage(
            listId: listId,
            dependencies: dependencies,
            onEnterMarketMode: () => context.go(Routes.market),
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ListenableBuilder(
            listenable: Listenable.merge([prefsRepo, authRepo]),
            builder: (context, _) {
              final prefs = prefsRepo.preferences;
              final user = authRepo.currentUser;
              final isDark = prefs.themeMode == ThemeMode.dark;

              return LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 840;
                  final activeContent = Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isWide ? 880 : double.infinity,
                      ),
                      child: Padding(
                        padding: EdgeInsets.only(bottom: isWide ? 16 : 76),
                        child: navigationShell,
                      ),
                    ),
                  );

                  return Scaffold(
                    extendBody: !isWide,
                    body: AtlanticBackdrop(
                      child: SafeArea(
                        bottom: false,
                        child: Column(
                          children: [
                            AtlanticCompactHeader(
                              userInitials: user?.initials ?? 'LT',
                              userName: user?.displayName ?? 'Você',
                              isDark: isDark,
                              reducedMotion: prefs.reducedMotion,
                              onToggleTheme: () => prefsRepo.setThemeMode(
                                isDark ? ThemeMode.light : ThemeMode.dark,
                              ),
                              onOpenProfile: () => navigationShell.goBranch(3),
                            ),
                            Expanded(
                              child: isWide
                                  ? Row(
                                      children: [
                                        AtlanticGlassSideRail(
                                          selectedIndex: navigationShell.currentIndex,
                                          items: _listuaNavItems,
                                          reducedMotion: prefs.reducedMotion,
                                          onSelected: navigationShell.goBranch,
                                        ),
                                        Expanded(child: activeContent),
                                      ],
                                    )
                                  : activeContent,
                            ),
                          ],
                        ),
                      ),
                    ),
                    bottomNavigationBar: isWide
                        ? null
                        : AtlanticAppleNavBar(
                            selectedIndex: navigationShell.currentIndex,
                            items: _listuaNavItems,
                            reducedMotion: prefs.reducedMotion,
                            onSelected: navigationShell.goBranch,
                          ),
                  );
                },
              );
            },
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.lists,
                builder: (context, state) => HomeScreen(
                  viewModel: homeVm,
                  onOpenList: (list) => context.push(Routes.listDetail(list.id)),
                  onContinueMarket: (_) => context.go(Routes.market),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.market,
                builder: (context, state) => MarketScreen(viewModel: marketVm),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.history,
                builder: (context, state) => HistoryScreen(
                  viewModel: historyVm,
                  onListDuplicated: () => context.go(Routes.lists),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (context, state) => ProfileScreen(viewModel: profileVm),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _ListDetailRoutePage extends StatefulWidget {
  const _ListDetailRoutePage({
    required this.listId,
    required this.dependencies,
    required this.onEnterMarketMode,
  });

  final String listId;
  final AppDependencies dependencies;
  final VoidCallback onEnterMarketMode;

  @override
  State<_ListDetailRoutePage> createState() => _ListDetailRoutePageState();
}

class _ListDetailRoutePageState extends State<_ListDetailRoutePage> {
  late final ListDetailViewModel _detailVm;

  @override
  void initState() {
    super.initState();
    _detailVm = ListDetailViewModel(
      listId: widget.listId,
      shoppingListRepository: widget.dependencies.shoppingListRepository,
      preferencesRepository: widget.dependencies.preferencesRepository,
    );
  }

  @override
  void dispose() {
    _detailVm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListDetailScreen(
      viewModel: _detailVm,
      onEnterMarketMode: widget.onEnterMarketMode,
    );
  }
}

class _InviteJoinRoutePage extends StatefulWidget {
  const _InviteJoinRoutePage({required this.code, required this.dependencies});

  final String code;
  final AppDependencies dependencies;

  @override
  State<_InviteJoinRoutePage> createState() => _InviteJoinRoutePageState();
}

class _InviteJoinRoutePageState extends State<_InviteJoinRoutePage> {
  @override
  void initState() {
    super.initState();
    _join();
  }

  Future<void> _join() async {
    final res = await widget.dependencies.shoppingListRepository.joinByShareCode(widget.code);
    if (!mounted) return;
    switch (res) {
      case Ok(value: final joined):
        context.go(Routes.listDetail(joined.id));
      case Error():
        context.go(Routes.lists);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: AtlanticBackdrop(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 14),
              Text('Entrando na lista compartilhada...'),
            ],
          ),
        ),
      ),
    );
  }
}
