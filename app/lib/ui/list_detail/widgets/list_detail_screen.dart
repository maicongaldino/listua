import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../domain/models/shopping_models.dart';
import '../../core/themes/atlantic_colors.dart';
import '../../core/themes/atlantic_motion.dart';
import '../../core/ui/atlantic_entrance.dart';
import '../view_models/list_detail_viewmodel.dart';
import 'add_item_sheet.dart';
import 'share_list_sheet.dart';

class ListDetailScreen extends StatefulWidget {
  const ListDetailScreen({super.key, required this.viewModel, required this.onEnterMarketMode});

  final ListDetailViewModel viewModel;
  final VoidCallback onEnterMarketMode;

  @override
  State<ListDetailScreen> createState() => _ListDetailScreenState();
}

enum _ItemFilter { all, pending, purchased }

class _ListDetailScreenState extends State<ListDetailScreen> {
  final _quickAddCtrl = TextEditingController();
  _ItemFilter _filter = _ItemFilter.all;

  @override
  void dispose() {
    _quickAddCtrl.dispose();
    super.dispose();
  }

  void _quickAdd() {
    if (_quickAddCtrl.text.trim().isEmpty) return;
    HapticFeedback.lightImpact();
    widget.viewModel.addItem.execute(AddItemPayload(name: _quickAddCtrl.text));
    _quickAddCtrl.clear();
  }

  void _openAddSheet() {
    final p = context.atlantic;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddItemSheet(onSubmit: widget.viewModel.addItem.execute),
    );
  }

  void _openEditSheet(ShoppingItem item) {
    final p = context.atlantic;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddItemSheet(
        initialItem: item,
        onSubmit: (payload) {
          HapticFeedback.lightImpact();
          widget.viewModel.updateItem.execute(
            UpdateItemPayload(
              itemId: item.id,
              name: payload.name,
              quantity: payload.quantity,
              unit: payload.unit,
              notes: payload.notes,
              estimatedPrice: payload.estimatedPrice,
            ),
          );
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('"${payload.name.trim()}" atualizado!'),
                behavior: SnackBarBehavior.floating,
              ),
            );
        },
      ),
    );
  }

  void _removeWithUndo(ShoppingItem item) {
    HapticFeedback.lightImpact();
    widget.viewModel.removeItem.execute(item.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${item.name}" removido da lista'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () {
              widget.viewModel.addItem.execute(
                AddItemPayload(
                  name: item.name,
                  quantity: item.quantity,
                  unit: item.unit,
                  notes: item.notes,
                  estimatedPrice: item.estimatedPrice,
                ),
              );
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final list = widget.viewModel.list;
        final pct = (list.progress * 100).round();
        final pendingCount = list.items.where((i) => !i.isPurchased).length;
        final purchasedCount = list.items.where((i) => i.isPurchased).length;
        final filteredItems = switch (_filter) {
          _ItemFilter.all => list.items,
          _ItemFilter.pending => list.items.where((i) => !i.isPurchased).toList(),
          _ItemFilter.purchased => list.items.where((i) => i.isPurchased).toList(),
        };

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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Semantics(
                  liveRegion: true,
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
                            Expanded(
                              child: Text(
                                '${list.purchasedItems} de ${list.totalItems} comprados',
                                style: Theme.of(context).textTheme.labelLarge,
                                overflow: TextOverflow.ellipsis,
                              ),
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
                              userPrefersReduced: widget.viewModel.reducedMotion,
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
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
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
                          _openAddSheet();
                        }
                      },
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
              ),
              if (list.items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text('Todos (${list.totalItems})'),
                          selected: _filter == _ItemFilter.all,
                          onSelected: (_) => setState(() => _filter = _ItemFilter.all),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text('Pendentes ($pendingCount)'),
                          selected: _filter == _ItemFilter.pending,
                          onSelected: (_) => setState(() => _filter = _ItemFilter.pending),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text('Comprados ($purchasedCount)'),
                          selected: _filter == _ItemFilter.purchased,
                          onSelected: (_) => setState(() => _filter = _ItemFilter.purchased),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AtlanticMotion.duration(
                    context,
                    normalMs: 240,
                    userPrefersReduced: widget.viewModel.reducedMotion,
                  ),
                  child: list.items.isEmpty
                      ? Center(
                          key: const ValueKey('empty-list'),
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: p.surfaceElevated,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: p.borderSubtle),
                                  ),
                                  child: Icon(
                                    Icons.shopping_basket_outlined,
                                    size: 30,
                                    color: p.primary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Sua lista está vazia',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Adicione os primeiros produtos acima ou toque no botão abaixo para incluir quantidade e preço estimado.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                  onPressed: _openAddSheet,
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text('Adicionar primeiro item'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : filteredItems.isEmpty
                      ? Center(
                          key: ValueKey('empty-filter-${_filter.name}'),
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.filter_list_off_rounded, size: 36, color: p.textMuted),
                                const SizedBox(height: 12),
                                Text(
                                  _filter == _ItemFilter.pending
                                      ? 'Nenhum item pendente'
                                      : 'Nenhum item comprado ainda',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          key: ValueKey('filled-list-${_filter.name}'),
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          itemCount: filteredItems.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            return AtlanticEntrance(
                              index: index,
                              reducedMotion: widget.viewModel.reducedMotion,
                              child: _PlanningItemRow(
                                item: item,
                                reducedMotion: widget.viewModel.reducedMotion,
                                onToggle: () {
                                  HapticFeedback.lightImpact();
                                  widget.viewModel.toggleItem.execute(item.id);
                                },
                                onEdit: () => _openEditSheet(item),
                                onRemove: () => _removeWithUndo(item),
                              ),
                            );
                          },
                        ),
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
    required this.onEdit,
    required this.onRemove,
  });

  final ShoppingItem item;
  final bool reducedMotion;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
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
                    border: Border.all(color: item.isPurchased ? p.progress : p.primary, width: 2),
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
                  tooltip: 'Editar ${item.name}',
                  onPressed: onEdit,
                  icon: Icon(Icons.edit_outlined, size: 19, color: p.textSecondary),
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
