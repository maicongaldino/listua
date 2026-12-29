import 'package:flutter/material.dart';
import 'config/dependencies.dart';
import 'ui/auth/view_models/login_viewmodel.dart';
import 'ui/auth/widgets/login_screen.dart';
import 'ui/core/themes/atlantic_motion.dart';
import 'ui/core/themes/atlantic_theme.dart';
import 'ui/core/ui/atlantic_backdrop.dart';
import 'ui/history/view_models/history_viewmodel.dart';
import 'ui/history/widgets/history_screen.dart';
import 'ui/home/view_models/home_viewmodel.dart';
import 'ui/home/widgets/home_screen.dart';
import 'ui/list_detail/view_models/list_detail_viewmodel.dart';
import 'ui/list_detail/widgets/list_detail_screen.dart';
import 'ui/market/view_models/market_viewmodel.dart';
import 'ui/market/widgets/market_screen.dart';
import 'ui/profile/view_models/profile_viewmodel.dart';
import 'ui/profile/widgets/profile_screen.dart';

void main() {
  runApp(ListuaApp(dependencies: AppDependencies.local()));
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
  int _tabIndex = 0;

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
    _historyVm = HistoryViewModel(
      shoppingListRepository: deps.shoppingListRepository,
    );
    _profileVm = ProfileViewModel(
      authRepository: deps.authRepository,
      preferencesRepository: deps.preferencesRepository,
    );
  }

  @override
  void dispose() {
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
    final authRepo = widget.dependencies.authRepository;

    return ListenableBuilder(
      listenable: Listenable.merge([prefsRepo, authRepo]),
      builder: (context, _) {
        final prefs = prefsRepo.preferences;

        return MaterialApp(
          title: 'Listua',
          debugShowCheckedModeBanner: false,
          themeMode: prefs.themeMode,
          theme: AtlanticTheme.light(),
          darkTheme: AtlanticTheme.dark(),
          home: authRepo.isAuthenticated
              ? Builder(
                  builder: (navContext) {
                    final pages = [
                      HomeScreen(
                        viewModel: _homeVm,
                        onOpenList: (list) {
                          final detailVm = ListDetailViewModel(
                            listId: list.id,
                            shoppingListRepository: widget.dependencies.shoppingListRepository,
                            preferencesRepository: widget.dependencies.preferencesRepository,
                          );
                          Navigator.of(navContext)
                              .push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ListDetailScreen(
                                    viewModel: detailVm,
                                    onEnterMarketMode: () => setState(() => _tabIndex = 1),
                                  ),
                                ),
                              )
                              .whenComplete(detailVm.dispose);
                        },
                        onContinueMarket: (_) => setState(() => _tabIndex = 1),
                      ),
                      MarketScreen(viewModel: _marketVm),
                      HistoryScreen(
                        viewModel: _historyVm,
                        onListDuplicated: () => setState(() => _tabIndex = 0),
                      ),
                      ProfileScreen(viewModel: _profileVm),
                    ];

                    return Scaffold(
                      body: AtlanticBackdrop(
                        child: SafeArea(
                          child: AnimatedSwitcher(
                            duration: AtlanticMotion.duration(
                              navContext,
                              normalMs: 260,
                              userPrefersReduced: prefs.reducedMotion,
                            ),
                            child: KeyedSubtree(
                              key: ValueKey(_tabIndex),
                              child: pages[_tabIndex],
                            ),
                          ),
                        ),
                      ),
                      bottomNavigationBar: NavigationBar(
                        selectedIndex: _tabIndex,
                        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
                        destinations: const [
                          NavigationDestination(
                            icon: Icon(Icons.list_alt_outlined),
                            selectedIcon: Icon(Icons.list_alt_rounded),
                            label: 'Listas',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.storefront_outlined),
                            selectedIcon: Icon(Icons.storefront_rounded),
                            label: 'Mercado',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.history_outlined),
                            selectedIcon: Icon(Icons.history_rounded),
                            label: 'Histórico',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.person_outline_rounded),
                            selectedIcon: Icon(Icons.person_rounded),
                            label: 'Perfil',
                          ),
                        ],
                      ),
                    );
                  },
                )
              : LoginScreen(viewModel: _loginVm),
        );
      },
    );
  }
}
