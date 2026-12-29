import 'package:flutter/material.dart';
import '../../../domain/models/shopping_models.dart';
import '../../core/themes/atlantic_colors.dart';
import '../../core/themes/atlantic_motion.dart';
import '../../core/ui/listua_logo.dart';
import '../view_models/home_viewmodel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.onOpenList,
    required this.onContinueMarket,
  });

  final HomeViewModel viewModel;
  final ValueChanged<ShoppingList> onOpenList;
  final ValueChanged<ShoppingList> onContinueMarket;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final activeLists = viewModel.activeLists;
        final plannedLists = viewModel.plannedLists;

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const ListuaLogo(size: 30),
                    Semantics(
                      button: true,
                      label: 'Notificações',
                      child: IconButton.filledTonal(
                        style: IconButton.styleFrom(
                          backgroundColor: p.surfaceElevated,
                          foregroundColor: p.textPrimary,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(viewModel.activeList.recentActivity),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        icon: Badge(
                          backgroundColor: p.progress,
                          child: const Icon(Icons.notifications_none_rounded),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Olá, ${viewModel.userDisplayName}', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Planeje em casa ou siga direto para o Modo Mercado.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: Text('Suas listas', style: Theme.of(context).textTheme.titleLarge),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: activeLists.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final list = activeLists[index];
                  return _ActiveListCard(
                    list: list,
                    reducedMotion: viewModel.reducedMotion,
                    onTap: () {
                      viewModel.selectList(list.id);
                      onOpenList(list);
                    },
                    onContinue: () {
                      viewModel.selectList(list.id);
                      onContinueMarket(list);
                    },
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: Text('Próximas compras', style: Theme.of(context).textTheme.titleLarge),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 138,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: plannedLists.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final list = plannedLists[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        viewModel.selectList(list.id);
                        onOpenList(list);
                      },
                      child: Container(
                        width: 210,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: p.borderSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: p.surfaceElevated,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(list.icon, size: 20, color: p.primary),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    list.category,
                                    style: Theme.of(context).textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  list.title,
                                  style: Theme.of(context).textTheme.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${list.totalItems} itens planejados',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: Text('Sugestões para você', style: Theme.of(context).textTheme.titleLarge),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.separated(
                itemCount: viewModel.suggestions.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final suggestion = viewModel.suggestions[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: p.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(suggestion.icon, color: p.primarySoft),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(suggestion.name, style: Theme.of(context).textTheme.labelLarge),
                              Text(
                                '1 ${suggestion.unit} • R\$ ${suggestion.estimatedPrice.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            backgroundColor: p.surfaceElevated,
                            foregroundColor: p.primary,
                            minimumSize: const Size(48, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          onPressed: () {
                            viewModel.addSuggestion.execute(suggestion);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${suggestion.name} adicionado a ${viewModel.activeList.title}'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: const Text('+ Lista'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ActiveListCard extends StatelessWidget {
  const _ActiveListCard({
    required this.list,
    required this.reducedMotion,
    required this.onTap,
    required this.onContinue,
  });

  final ShoppingList list;
  final bool reducedMotion;
  final VoidCallback onTap;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final pct = (list.progress * 100).round();
    final activeShoppers = list.collaborators.where((c) => c.isShoppingNow).length;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: p.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(list.title, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(list.recentActivity, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                if (activeShoppers > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: p.progressSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: p.progress, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$activeShoppers ao vivo',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.progress),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${list.purchasedItems} de ${list.totalItems} itens comprados',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(
                  '$pct%',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: p.progress),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: list.progress),
                duration: AtlanticMotion.duration(context, normalMs: 320, userPrefersReduced: reducedMotion),
                curve: AtlanticMotion.easeOut,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: p.surfaceElevated,
                  color: p.progress,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (list.budget != null)
                  Expanded(
                    child: Text(
                      'Orçamento: R\$ ${list.purchasedTotal.toStringAsFixed(0)} / R\$ ${list.budget!.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                FilledButton.icon(
                  onPressed: onContinue,
                  icon: const Icon(Icons.shopping_cart_checkout_rounded, size: 18),
                  label: const Text('Continuar compra'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
