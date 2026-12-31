import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../domain/models/shopping_models.dart';
import '../../core/themes/atlantic_colors.dart';
import '../../core/themes/atlantic_motion.dart';
import '../../core/ui/atlantic_budget_bar.dart';
import '../../core/ui/atlantic_entrance.dart';
import '../../core/ui/photo_zoom_dialog.dart';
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
  final _searchCtrl = TextEditingController();
  _ItemFilter _filter = _ItemFilter.all;
  bool _showSearch = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _quickAddCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _quickAdd() {
    if (_quickAddCtrl.text.trim().isEmpty) return;
    HapticFeedback.lightImpact();
    widget.viewModel.addItem.execute(AddItemPayload(name: _quickAddCtrl.text));
    _quickAddCtrl.clear();
  }

  void _openAddSheet() {
    AddItemSheet.show(
      context,
      onSubmit: widget.viewModel.addItem.execute,
      onUploadPhoto: widget.viewModel.uploadItemPhoto,
    );
  }

  void _openEditSheet(ShoppingItem item) {
    AddItemSheet.show(
      context,
      initialItem: item,
      onUploadPhoto: widget.viewModel.uploadItemPhoto,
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
            photoUrl: payload.photoUrl,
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
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text('"${item.name}" removido da lista'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 2800),
        dismissDirection: DismissDirection.horizontal,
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
                photoUrl: item.photoUrl,
                barcode: item.barcode,
              ),
            );
          },
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) controller.close();
    });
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
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      widget.onEnterMarketMode();
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Lista "${list.title}" excluída.')));
  }

  void _openParticipantsModal(ShoppingList list) {
    final p = context.atlantic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    Widget buildContent(BuildContext sheetCtx) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 3.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.primary, p.progress]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.group_outlined, color: p.primary, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Participantes (${list.collaborators.length})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      tooltip: 'Fechar',
                      icon: Icon(Icons.close_rounded, color: p.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...list.collaborators.map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: p.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: c.isOwner ? p.primary : p.progress,
                            foregroundColor: p.onPrimary,
                            child: Text(
                              c.initials,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              c.name,
                              style: Theme.of(context).textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: (c.isOwner ? p.primary : p.progress).withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              c.isOwner ? 'Dono' : 'Participante',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: c.isOwner ? p.primary : p.progress,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetCtx).pop();
                      ShareListSheet.show(context, list: list);
                    },
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                    label: const Text('Convidar mais pessoas'),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (isWide) {
      showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: isDark ? 0.65 : 0.40),
        builder: (dialogCtx) => Dialog(
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: p.primary.withValues(alpha: 0.22)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(27),
                child: buildContent(dialogCtx),
              ),
            ),
          ),
        ),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: buildContent,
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
        final query = _searchQuery.trim().toLowerCase();
        bool matchesSearch(ShoppingItem item) {
          if (query.isEmpty) return true;
          return item.name.toLowerCase().contains(query) ||
              (item.notes?.toLowerCase().contains(query) ?? false);
        }

        final filteredItems = switch (_filter) {
          _ItemFilter.all => [
            ...list.items.where((i) => !i.isPurchased && matchesSearch(i)),
            ...list.items.where((i) => i.isPurchased && matchesSearch(i)),
          ],
          _ItemFilter.pending =>
            list.items.where((i) => !i.isPurchased && matchesSearch(i)).toList(),
          _ItemFilter.purchased =>
            list.items.where((i) => i.isPurchased && matchesSearch(i)).toList(),
        };

        return Scaffold(
          appBar: AppBar(
            title: Text(list.title),
            actions: [
              IconButton(
                tooltip: _showSearch ? 'Fechar busca' : 'Buscar produto na lista',
                onPressed: () {
                  setState(() {
                    _showSearch = !_showSearch;
                    if (!_showSearch) {
                      _searchCtrl.clear();
                      _searchQuery = '';
                    }
                  });
                },
                icon: Icon(_showSearch ? Icons.search_off_rounded : Icons.search_rounded),
              ),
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
                  onPressed: widget.onEnterMarketMode,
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
              AnimatedSwitcher(
                duration: AtlanticMotion.duration(
                  context,
                  normalMs: 220,
                  userPrefersReduced: widget.viewModel.reducedMotion,
                ),
                child: widget.viewModel.activeNotice != null
                    ? Padding(
                        key: ValueKey(widget.viewModel.activeNotice!.itemName),
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 2),
                        child: Semantics(
                          liveRegion: true,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: p.progress.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: p.progress.withValues(alpha: 0.45)),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.notifications_active_outlined,
                                  size: 18,
                                  color: p.progress,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${widget.viewModel.activeNotice!.authorName} adicionou "${widget.viewModel.activeNotice!.itemName}" na lista.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: widget.viewModel.dismissNotice,
                                  borderRadius: BorderRadius.circular(999),
                                  child: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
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
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => _openParticipantsModal(list),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: p.surfaceElevated,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: p.borderSubtle),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.group_outlined, size: 14, color: p.primary),
                                    const SizedBox(width: 5),
                                    Text(
                                      '${list.collaborators.length} ${list.collaborators.length == 1 ? 'participante' : 'participantes'}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (list.budget != null && list.budget! > 0) ...[
                          const SizedBox(height: 12),
                          AtlanticBudgetBar(
                            spent: list.purchasedTotal,
                            budget: list.budget!,
                            reducedMotion: widget.viewModel.reducedMotion,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (_showSearch)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Buscar produto ou observação...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Limpar busca',
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            )
                          : null,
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
                      ? RefreshIndicator(
                          key: const ValueKey('empty-list'),
                          color: p.primary,
                          backgroundColor: p.surfaceElevated,
                          onRefresh: widget.viewModel.refresh,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(28),
                            children: [
                              const SizedBox(height: 36),
                              Column(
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
                            ],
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
                      : RefreshIndicator(
                          key: ValueKey('filled-list-${_filter.name}'),
                          color: p.primary,
                          backgroundColor: p.surfaceElevated,
                          onRefresh: widget.viewModel.refresh,
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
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
                if (item.photoUrl != null && item.photoUrl!.isNotEmpty) ...[
                  GestureDetector(
                    onTap: () => showPhotoZoomDialog(
                      context,
                      photoUrl: item.photoUrl!,
                      title: item.name,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        item.photoUrl!,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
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
