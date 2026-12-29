import 'package:flutter/material.dart';
import 'core/theme/atlantic_motion.dart';
import 'core/theme/atlantic_theme.dart';
import 'features/history/history_screen.dart';
import 'features/lists/list_detail_screen.dart';
import 'features/lists/lists_home_screen.dart';
import 'features/market/market_mode_screen.dart';
import 'features/profile/profile_screen.dart';
import 'state/listua_store.dart';

void main() {
  runApp(const ListuaApp());
}

class ListuaApp extends StatefulWidget {
  const ListuaApp({super.key, this.store});

  final ListuaStore? store;

  @override
  State<ListuaApp> createState() => _ListuaAppState();
}

class _ListuaAppState extends State<ListuaApp> {
  late final ListuaStore _store = widget.store ?? ListuaStore();
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Listua',
          debugShowCheckedModeBanner: false,
          themeMode: _store.themeMode,
          theme: AtlanticTheme.light(),
          darkTheme: AtlanticTheme.dark(),
          home: Builder(
            builder: (navContext) {
              final pages = [
                ListsHomeScreen(
                  store: _store,
                  onOpenList: (list) {
                    _store.selectActiveList(list.id);
                    Navigator.of(navContext).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ListDetailScreen(
                          store: _store,
                          listId: list.id,
                          onEnterMarketMode: () => setState(() => _tabIndex = 1),
                        ),
                      ),
                    );
                  },
                  onContinueMarket: (list) {
                    _store.selectActiveList(list.id);
                    setState(() => _tabIndex = 1);
                  },
                ),
                MarketModeScreen(store: _store),
                HistoryScreen(
                  store: _store,
                  onListDuplicated: () => setState(() => _tabIndex = 0),
                ),
                ProfileScreen(store: _store),
              ];

              return Scaffold(
                body: SafeArea(
                  child: AnimatedSwitcher(
                    duration: AtlanticMotion.duration(
                      navContext,
                      normalMs: 240,
                      userPrefersReduced: _store.reducedMotion,
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(_tabIndex),
                      child: pages[_tabIndex],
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
          ),
        );
      },
    );
  }
}
