import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../domain/models/shopping_models.dart';
import '../../../utils/result.dart';
import '../../core/themes/atlantic_colors.dart';
import '../../core/themes/atlantic_motion.dart';
import '../view_models/home_viewmodel.dart';
import 'create_list_sheet.dart';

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

  void _openCreateListSheet(BuildContext context) {
    CreateListSheet.show(
      context,
      onSubmit: (payload) async {
        await viewModel.createList.execute(payload);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lista "${payload.title}" criada!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  void _openJoinByCodeDialog(BuildContext context) {
    final codeCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Entrar por código'),
        content: TextField(
          controller: codeCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Código da lista',
            hintText: 'Ex.: LST-9421',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final code = codeCtrl.text.trim();
              if (code.isEmpty) return;
              Navigator.of(dialogContext).pop();
              HapticFeedback.lightImpact();
              await viewModel.joinByShareCode.execute(code);
              if (!context.mounted) return;
              final result = viewModel.joinByShareCode.result;
              final message = switch (result) {
                Ok<ShoppingList>(value: final joined) => 'Você entrou na lista "${joined.title}"!',
                Error<ShoppingList>() =>
                  'Não foi possível encontrar uma lista com o código "$code".',
                null => 'Código processado.',
              };
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
            },
            child: const Text('Entrar'),
          ),
        ],
      ),
    ).whenComplete(codeCtrl.dispose);
  }

  static String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bom dia';
    if (hour < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final activeLists = viewModel.activeLists;
        final plannedLists = viewModel.plannedLists;

        return RefreshIndicator(
          color: p.primary,
          backgroundColor: p.surfaceElevated,
          onRefresh: viewModel.refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_timeGreeting()}, ${viewModel.userDisplayName}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Toque em uma lista para ver os itens ou entre no Modo Mercado.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Suas listas',
                        style: Theme.of(context).textTheme.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.primary,
                        side: BorderSide(color: p.borderSubtle),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        minimumSize: const Size(44, 40),
                      ),
                      onPressed: () => _openJoinByCodeDialog(context),
                      icon: const Icon(Icons.vpn_key_outlined, size: 16),
                      label: const Text('Código'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.surfaceElevated,
                        foregroundColor: p.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: const Size(44, 40),
                      ),
                      onPressed: viewModel.isCreatingList
                          ? null
                          : () => _openCreateListSheet(context),
                      icon: viewModel.isCreatingList
                          ? SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2, color: p.primary),
                            )
                          : const Icon(Icons.add_rounded, size: 18),
                      label: Text(viewModel.isCreatingList ? 'Criando...' : 'Nova lista'),
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            if (viewModel.isLoadingLists && activeLists.isEmpty && plannedLists.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 2.6, color: p.primary),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Carregando suas listas...',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (activeLists.isEmpty && plannedLists.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: p.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.shopping_basket_outlined, color: p.primary, size: 26),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Nenhuma lista ainda',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Crie sua primeira lista de compras para planejar em casa e acompanhar no Modo Mercado.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => _openCreateListSheet(context),
                          icon: const Icon(Icons.add_rounded, size: 20),
                          label: const Text('Criar primeira lista'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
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
                      isDeleting: viewModel.isDeletingList(list.id),
                      onTap: () {
                        viewModel.selectList(list.id);
                        onOpenList(list);
                      },
                      onContinue: () {
                        viewModel.selectList(list.id);
                        onContinueMarket(list);
                      },
                      onDelete: () => _confirmDeleteList(context, list),
                    );
                  },
                ),
              ),
            if (plannedLists.isNotEmpty) ...[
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
                                  IconButton(
                                    tooltip: 'Excluir ${list.title}',
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    onPressed: viewModel.isDeletingList(list.id)
                                        ? null
                                        : () => _confirmDeleteList(context, list),
                                    icon: viewModel.isDeletingList(list.id)
                                        ? SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: p.danger,
                                            ),
                                          )
                                        : Icon(
                                            Icons.delete_outline_rounded,
                                            size: 18,
                                            color: p.textMuted,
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
            ],
            if (viewModel.suggestions.isNotEmpty) ...[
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
                                content: Text(
                                  '${suggestion.name} adicionado a ${viewModel.activeList.title}',
                                ),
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
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteList(BuildContext context, ShoppingList list) async {
    final p = context.atlantic;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Excluir "${list.title}"?'),
        content: const Text(
          'Esta ação remove a lista e todos os itens dela permanentemente do servidor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: p.danger, foregroundColor: p.onPrimary),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Excluir lista'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await viewModel.deleteList.execute(list.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Lista "${list.title}" excluída.')));
    }
  }
}

class _ActiveListCard extends StatelessWidget {
  const _ActiveListCard({
    required this.list,
    required this.reducedMotion,
    required this.isDeleting,
    required this.onTap,
    required this.onContinue,
    required this.onDelete,
  });

  final ShoppingList list;
  final bool reducedMotion;
  final bool isDeleting;
  final VoidCallback onTap;
  final VoidCallback onContinue;
  final VoidCallback onDelete;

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
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p.progress,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Excluir ${list.title}',
                  onPressed: isDeleting ? null : onDelete,
                  icon: isDeleting
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: p.danger),
                        )
                      : Icon(Icons.delete_outline_rounded, size: 20, color: p.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${list.purchasedItems} de ${list.totalItems} itens comprados',
                    style: Theme.of(context).textTheme.labelLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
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
                duration: AtlanticMotion.duration(
                  context,
                  normalMs: 320,
                  userPrefersReduced: reducedMotion,
                ),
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
