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
    AddItemSheet.show(context, onSubmit: widget.viewModel.addItem.execute);
  }

  void _openEditSheet(ShoppingItem item) {
    AddItemSheet.show(
      context,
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

  Future<void> _confirmDeleteList(ShoppingList list) async {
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
    if (confirmed != true || !mounted) return;

    await widget.viewModel.deleteList.execute();
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Lista "${list.title}" excluída.')));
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
          _ItemFilter.all => [
            ...list.items.where((i) => !i.isPurchased),
            ...list.items.where((i) => i.isPurchased),
          ],
          _ItemFilter.pending => list.items.where((i) => !i.isPurchased).toList(),
          _ItemFilter.purchased => list.items.where((i) => i.isPurchased).toList(),
        };

        return Scaffold(
          appBar: AppBar(
            title: Text(list.title),
            actions: [
              IconButton(
                tooltip: 'Compartilhar lista',
                onPressed: () => ShareListSheet.show(context, list: list),
                icon: const Icon(Icons.share_outlined),
              ),
              IconButton(
                tooltip: 'Excluir lista',
                onPressed: widget.viewModel.isDeletingList
                    ? null
                    : () => _confirmDeleteList(list),
                icon: widget.viewModel.isDeletingList
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: p.danger),
                      )
                    : Icon(Icons.delete_outline_rounded, color: p.danger),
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
          floatingActionButton: FloatingActionButton.extended(
            onPressed: widget.viewModel.isAddingItem ? null : _openAddSheet,
            backgroundColor: p.primary,
            foregroundColor: p.onPrimary,
            icon: widget.viewModel.isAddingItem
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2, color: p.onPrimary),
                  )
                : const Icon(Icons.add_rounded),
            label: Text(widget.viewModel.isAddingItem ? 'Adicionando...' : 'Novo produto'),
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
                        decoration: InputDecoration(
                          hintText: 'Adicionar item rápido...',
                          prefixIcon: widget.viewModel.isAddingItem
                              ? Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: p.primary,
                                    ),
                                  ),
                                )
                              : const Icon(Icons.add_circle_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: 'Enviar item rápido',
                            onPressed: widget.viewModel.isAddingItem ? null : _quickAdd,
                            icon: Icon(Icons.send_rounded, size: 19, color: p.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Adicionar produto completo',
                      style: IconButton.styleFrom(
                        backgroundColor: p.surfaceElevated,
                        foregroundColor: p.primary,
                        side: BorderSide(color: p.borderSubtle),
                        minimumSize: const Size(52, 52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: widget.viewModel.isAddingItem ? null : _openAddSheet,
                      icon: const Icon(Icons.add_shopping_cart_rounded),
                    ),
                  ],
                ),
              ),
              if (list.items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        _FilterSegmentButton(
                          label: 'Todos',
                          count: list.totalItems,
                          selected: _filter == _ItemFilter.all,
                          accent: p.primary,
                          onTap: () => setState(() => _filter = _ItemFilter.all),
                        ),
                        const SizedBox(width: 4),
                        _FilterSegmentButton(
                          label: 'Pendentes',
                          count: pendingCount,
                          selected: _filter == _ItemFilter.pending,
                          accent: p.primary,
                          onTap: () => setState(() => _filter = _ItemFilter.pending),
                        ),
                        const SizedBox(width: 4),
                        _FilterSegmentButton(
                          label: 'Comprados',
                          count: purchasedCount,
                          selected: _filter == _ItemFilter.purchased,
                          accent: p.progress,
                          onTap: () => setState(() => _filter = _ItemFilter.purchased),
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
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 88),
                          itemCount: filteredItems.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            return KeyedSubtree(
                              key: ValueKey(item.id),
                              child: AtlanticEntrance(
                                index: index,
                                reducedMotion: widget.viewModel.reducedMotion,
                                child: _PlanningItemRow(
                                  item: item,
                                  reducedMotion: widget.viewModel.reducedMotion,
                                  isUpdating: widget.viewModel.isUpdatingItem(item.id),
                                  isRemoving: widget.viewModel.isRemovingItem(item.id),
                                  onToggle: () {
                                    HapticFeedback.lightImpact();
                                    widget.viewModel.toggleItemNow(item.id);
                                  },
                                  onEdit: () => _openEditSheet(item),
                                  onRemove: () => _removeWithUndo(item),
                                ),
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
    required this.isUpdating,
    required this.isRemoving,
    required this.onToggle,
    required this.onEdit,
    required this.onRemove,
  });

  final ShoppingItem item;
  final bool reducedMotion;
  final bool isUpdating;
  final bool isRemoving;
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
      child: AnimatedOpacity(
        duration: dur,
        curve: Curves.easeOutCubic,
        opacity: item.isPurchased ? 0.78 : 1.0,
        child: AnimatedContainer(
          duration: dur,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: item.isPurchased ? p.progress.withValues(alpha: 0.08) : p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: item.isPurchased ? p.progress.withValues(alpha: 0.55) : p.borderSubtle,
              width: item.isPurchased ? 1.3 : 1.0,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  AnimatedScale(
                    duration: dur,
                    curve: Curves.easeOutBack,
                    scale: item.isPurchased ? 1.06 : 1.0,
                    child: AnimatedContainer(
                      duration: dur,
                      curve: Curves.easeOutCubic,
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: item.isPurchased ? p.progress : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: item.isPurchased ? p.progress : p.primary,
                          width: 2,
                        ),
                        boxShadow: item.isPurchased
                            ? [
                                BoxShadow(
                                  color: p.progress.withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                ),
                              ]
                            : const [],
                      ),
                      child: AnimatedSwitcher(
                        duration: dur,
                        switchInCurve: Curves.easeOutBack,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: item.isPurchased
                            ? Icon(
                                Icons.check_rounded,
                                key: const ValueKey('checked'),
                                size: 18,
                                color: p.onPrimary,
                              )
                            : const SizedBox.shrink(key: ValueKey('unchecked')),
                      ),
                    ),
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
                  onPressed: isUpdating || isRemoving ? null : onEdit,
                  icon: isUpdating
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: p.primary),
                        )
                      : Icon(Icons.edit_outlined, size: 19, color: p.textSecondary),
                ),
                IconButton(
                  tooltip: 'Remover ${item.name}',
                  onPressed: isRemoving || isUpdating ? null : onRemove,
                  icon: isRemoving
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: p.danger),
                        )
                      : Icon(Icons.delete_outline_rounded, size: 20, color: p.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _FilterSegmentButton extends StatelessWidget {
  const _FilterSegmentButton({
    required this.label,
    required this.count,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$label ($count)',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? p.onPrimary : p.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
