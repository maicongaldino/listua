import 'package:flutter/material.dart';
import '../../core/theme/atlantic_colors.dart';
import '../../core/theme/atlantic_motion.dart';
import '../../models/shopping_models.dart';
import '../../state/listua_store.dart';
import '../collaboration/share_list_sheet.dart';
import 'add_item_sheet.dart';

class ListDetailScreen extends StatefulWidget {
  const ListDetailScreen({
    super.key,
    required this.store,
    required this.listId,
    required this.onEnterMarketMode,
  });

  final ListuaStore store;
  final String listId;
  final VoidCallback onEnterMarketMode;

  @override
  State<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends State<ListDetailScreen> {
  final _quickAddCtrl = TextEditingController();

  @override
  void dispose() {
    _quickAddCtrl.dispose();
    super.dispose();
  }

  void _quickAdd() {
    if (_quickAddCtrl.text.trim().isEmpty) return;
    widget.store.addItem(widget.listId, name: _quickAddCtrl.text);
    _quickAddCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final list = widget.store.allLists.firstWhere((l) => l.id == widget.listId);
        final pct = (list.progress * 100).round();

        return Scaffold(
          appBar: AppBar(
            title: Text(list.title),
            actions: [
              IconButton(
                tooltip: 'Compartilhar lista',
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    backgroundColor: p.surface,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    builder: (_) => ShareListSheet(list: list),
                  );
                },
                icon: const Icon(Icons.share_outlined),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: p.progressSoft,
                    foregroundColor: p.progress,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onEnterMarketMode();
                  },
                  icon: const Icon(Icons.storefront_rounded, size: 18),
                  label: const Text('Mercado'),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // Resumo de progresso, orçamento e atividade colaborativa
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: p.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${list.purchasedItems} de ${list.totalItems} comprados',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          Text(
                            '$pct%',
                            style: TextStyle(fontWeight: FontWeight.w800, color: p.progress),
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
                            normalMs: 280,
                            userPrefersReduced: widget.store.reducedMotion,
                          ),
                          builder: (_, v, _) => LinearProgressIndicator(
                            value: v,
                            minHeight: 8,
                            backgroundColor: p.surfaceElevated,
                            color: p.progress,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              list.recentActivity,
                              style: Theme.of(context).textTheme.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (list.budget != null)
                            Text(
                              'R\$ ${list.purchasedTotal.toStringAsFixed(0)} / R\$ ${list.budget!.toStringAsFixed(0)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Adição rápida inline
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _quickAddCtrl,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _quickAdd(),
                        decoration: const InputDecoration(
                          hintText: 'Adicionar item rápido...',
                          prefixIcon: Icon(Icons.add_circle_outline_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Adicionar com detalhes',
                      style: IconButton.styleFrom(
                        backgroundColor: p.primary,
                        foregroundColor: p.onPrimary,
                        minimumSize: const Size(52, 52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        if (_quickAddCtrl.text.trim().isNotEmpty) {
                          _quickAdd();
                        } else {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: p.surface,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                            ),
                            builder: (_) => AddItemSheet(store: widget.store, listId: list.id),
                          );
                        }
                      },
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
              ),
              // Lista de produtos
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: list.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = list.items[index];
                    return _PlanningItemRow(
                      item: item,
                      reducedMotion: widget.store.reducedMotion,
                      onToggle: () => widget.store.toggleItem(list.id, item.id),
                      onRemove: () => widget.store.removeItem(list.id, item.id),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlanningItemRow extends StatelessWidget {
  const _PlanningItemRow({
    required this.item,
    required this.reducedMotion,
    required this.onToggle,
    required this.onRemove,
  });

  final ShoppingItemModel item;
  final bool reducedMotion;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final dur = AtlanticMotion.duration(context, normalMs: 220, userPrefersReduced: reducedMotion);

    return Semantics(
      checked: item.isPurchased,
      label: '${item.name}, ${item.quantityLabel}, ${item.isPurchased ? "Comprado" : "Pendente"}',
      child: AnimatedContainer(
        duration: dur,
        decoration: BoxDecoration(
          color: item.isPurchased ? p.surface.withValues(alpha: 0.7) : p.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: item.isPurchased ? p.progress : p.borderSubtle),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: dur,
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: item.isPurchased ? p.progress : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: item.isPurchased ? p.progress : p.primary,
                      width: 2,
                    ),
                  ),
                  child: item.isPurchased
                      ? Icon(Icons.check_rounded, size: 18, color: p.onPrimary)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: item.isPurchased ? p.textSecondary : p.textPrimary,
                          decoration: item.isPurchased ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          item.quantityLabel,
                          if (item.notes != null) item.notes!,
                          if (item.isPurchased) 'Comprado',
                        ].join(' • '),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (item.estimatedPrice != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(
                      'R\$ ${(item.estimatedPrice! * item.quantity).toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                IconButton(
                  tooltip: 'Remover ${item.name}',
                  onPressed: onRemove,
                  icon: Icon(Icons.delete_outline_rounded, size: 20, color: p.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
