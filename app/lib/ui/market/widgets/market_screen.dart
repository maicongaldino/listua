import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/themes/atlantic_colors.dart';
import '../../core/themes/atlantic_motion.dart';
import '../../core/ui/atlantic_budget_bar.dart';
import '../../core/ui/atlantic_entrance.dart';
import '../../core/ui/atlantic_progress_ring.dart';
import '../../core/ui/live_pulse_dot.dart';
import '../../core/ui/photo_zoom_dialog.dart';
import '../../list_detail/widgets/add_item_sheet.dart';
import '../view_models/market_viewmodel.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key, required this.viewModel});

  final MarketViewModel viewModel;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  Timer? _tipTimer;
  bool _tipDismissed = false;

  MarketViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _tipTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && !_tipDismissed) {
        setState(() => _tipDismissed = true);
      }
    });
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    super.dispose();
  }

  void _openAddItemSheet(BuildContext context) {
    AddItemSheet.show(
      context,
      onUploadPhoto: viewModel.uploadItemPhoto,
      onSubmit: (payload) async {
        HapticFeedback.lightImpact();
        await viewModel.addItem(payload);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('"${payload.name.trim()}" adicionado ao Modo Mercado!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      },
    );
  }

  void _openListSwitcher(BuildContext context) {
    final p = context.atlantic;
    final lists = viewModel.allLists;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Trocar lista no Modo Mercado', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...lists.map((l) {
                final selected = l.id == viewModel.activeList.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: selected ? p.progress : p.borderSubtle),
                    ),
                    tileColor: selected ? p.progressSoft : p.surfaceElevated,
                    leading: Icon(l.icon, color: selected ? p.progress : p.primary),
                    title: Text(l.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${l.purchasedItems} de ${l.totalItems} comprados'),
                    trailing: selected
                        ? Icon(Icons.check_circle_rounded, color: p.progress)
                        : null,
                    onTap: () {
                      viewModel.selectList(l.id);
                      Navigator.of(sheetCtx).pop();
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final list = viewModel.activeList;
        if (list.id.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: p.borderSubtle),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.storefront_outlined, size: 40, color: p.primary),
                    const SizedBox(height: 12),
                    Text('Nenhuma lista ativa', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Crie ou selecione uma lista na aba Listas para iniciar o Modo Mercado.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final ordered = viewModel.orderedItems;
        final dur = AtlanticMotion.duration(
          context,
          normalMs: 260,
          userPrefersReduced: viewModel.reducedMotion,
        );

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [p.surfaceElevated, p.surface, p.progressSoft]
                      : [p.surfaceElevated, p.surface, p.progressSoft],
                ),
                border: Border(bottom: BorderSide(color: p.borderSubtle)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                LivePulseDot(size: 7, reducedMotion: viewModel.reducedMotion),
                                const SizedBox(width: 6),
                                Text(
                                  'MODO MERCADO',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                    color: p.progress,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Semantics(
                              header: true,
                              child: viewModel.allLists.length > 1
                                  ? InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () => _openListSwitcher(context),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              list.title,
                                              style: Theme.of(context).textTheme.titleLarge,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color: p.primary,
                                            size: 22,
                                          ),
                                        ],
                                      ),
                                    )
                                  : Text(list.title, style: Theme.of(context).textTheme.titleLarge),
                            ),
                            const SizedBox(height: 4),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                '${viewModel.pendingItems.length} ${viewModel.pendingItems.length == 1 ? 'pendente' : 'pendentes'} • R\$ ${list.purchasedTotal.toStringAsFixed(2)} na cesta',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Adicionar item esquecido',
                        style: IconButton.styleFrom(
                          backgroundColor: p.primary.withValues(alpha: 0.16),
                          foregroundColor: p.primary,
                          minimumSize: const Size(42, 42),
                        ),
                        onPressed: () => _openAddItemSheet(context),
                        icon: const Icon(Icons.add_rounded, size: 22),
                      ),
                      const SizedBox(width: 10),
                      AtlanticProgressRing(
                        progress: list.progress,
                        size: 60,
                        reducedMotion: viewModel.reducedMotion,
                      ),
                    ],
                  ),
                  if (list.budget != null && list.budget! > 0) ...[
                    const SizedBox(height: 12),
                    AtlanticBudgetBar(
                      spent: list.purchasedTotal,
                      budget: list.budget!,
                      reducedMotion: viewModel.reducedMotion,
                    ),
                  ],
                  if (viewModel.pendingOfflineCount > 0) ...[
                    const SizedBox(height: 10),
                    Semantics(
                      liveRegion: true,
                      child: Row(
                        children: [
                          Icon(Icons.cloud_off_rounded, size: 14, color: p.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${viewModel.pendingOfflineCount} ${viewModel.pendingOfflineCount == 1 ? 'marcação salva offline' : 'marcações salvas offline'} • sincroniza ao reconectar',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: p.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            AnimatedSwitcher(
              duration: dur,
              switchInCurve: AtlanticMotion.easeOut,
              child: viewModel.activeNotice != null
                  ? Padding(
                      key: ValueKey('market-notice-${viewModel.activeNotice!.itemName}'),
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: Semantics(
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: p.progress.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.progress.withValues(alpha: 0.55)),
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
                                  '${viewModel.activeNotice!.authorName} adicionou "${viewModel.activeNotice!.itemName}" na lista.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: viewModel.dismissNotice,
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
                  : const SizedBox.shrink(key: ValueKey('market-notice-empty')),
            ),
            AnimatedSwitcher(
              duration: dur,
              switchInCurve: AtlanticMotion.easeOut,
              transitionBuilder: (child, anim) => SizeTransition(
                sizeFactor: anim,
                axisAlignment: -1,
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: viewModel.allDone
                  ? Semantics(
                      key: const ValueKey('market-celebration'),
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: p.progressSoft,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: p.progress),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.celebration_rounded, color: p.progress),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Compra 100% concluída! Todos os itens estão na cesta.',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ListenableBuilder(
                                  listenable: viewModel.completeList,
                                  builder: (context, _) {
                                    final saving = viewModel.completeList.running;
                                    return FilledButton.icon(
                                      onPressed: saving
                                          ? null
                                          : () async {
                                              HapticFeedback.mediumImpact();
                                              await viewModel.completeList.execute();
                                              if (!context.mounted) return;
                                              final failed = viewModel.completeList.error;
                                              ScaffoldMessenger.of(context)
                                                ..hideCurrentSnackBar()
                                                ..showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      failed
                                                          ? 'Não foi possível salvar no Histórico. Tente novamente.'
                                                          : 'Compra "${list.title}" salva no Histórico!',
                                                    ),
                                                    behavior: SnackBarBehavior.floating,
                                                  ),
                                                );
                                            },
                                      icon: saving
                                          ? SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: p.onPrimary,
                                              ),
                                            )
                                          : const Icon(Icons.task_alt_rounded, size: 18),
                                      label: Text(
                                        saving
                                            ? 'Salvando no Histórico...'
                                            : 'Finalizar e salvar no Histórico',
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('market-celebration-empty')),
            ),
            AnimatedSwitcher(
              duration: dur,
              switchInCurve: AtlanticMotion.easeOut,
              transitionBuilder: (child, anim) => SizeTransition(
                sizeFactor: anim,
                axisAlignment: -1,
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: (!_tipDismissed && list.purchasedItems == 0 && list.totalItems > 0)
                  ? Padding(
                      key: const ValueKey('market-gentle-tip'),
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: p.primary.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.primary.withValues(alpha: 0.25)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.touch_app_outlined, size: 17, color: p.primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Toque em qualquer produto abaixo quando colocar no carrinho.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => setState(() => _tipDismissed = true),
                              borderRadius: BorderRadius.circular(999),
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: Icon(Icons.close_rounded, size: 16, color: p.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('market-gentle-tip-empty')),
            ),
            Expanded(
              child: RefreshIndicator(
                color: p.primary,
                backgroundColor: p.surfaceElevated,
                onRefresh: viewModel.refresh,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                itemCount: ordered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = ordered[index];
                  final itemDur = AtlanticMotion.duration(
                    context,
                    normalMs: 220,
                    userPrefersReduced: viewModel.reducedMotion,
                  );

                  return AtlanticEntrance(
                    index: index,
                    reducedMotion: viewModel.reducedMotion,
                    child: Semantics(
                      button: true,
                      checked: item.isPurchased,
                      label:
                          '${item.name}, ${item.quantityLabel}, ${item.isPurchased ? "Comprado" : "Toque para marcar"}',
                      child: AnimatedContainer(
                        duration: itemDur,
                        constraints: const BoxConstraints(minHeight: 70),
                        decoration: BoxDecoration(
                          color: item.isPurchased
                              ? p.surface.withValues(alpha: 0.65)
                              : p.surfaceElevated,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: item.isPurchased ? p.progress : p.borderSubtle,
                            width: item.isPurchased ? 1.6 : 1,
                          ),
                        ),
                        child: Material(
                          type: MaterialType.transparency,
                          clipBehavior: Clip.antiAlias,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              final willBePurchased = !item.isPurchased;
                              final willCompleteAll =
                                  willBePurchased && viewModel.pendingItems.length == 1;
                              if (willCompleteAll) {
                                HapticFeedback.mediumImpact();
                              } else {
                                HapticFeedback.lightImpact();
                              }
                              viewModel.toggleItemNow(item.id);
                              if (willBePurchased) {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        willCompleteAll
                                            ? 'Compra 100% concluída!'
                                            : '${item.name} na cesta!',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(milliseconds: 1400),
                                    ),
                                  );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                              child: Row(
                                children: [
                                  AnimatedScale(
                                    scale: item.isPurchased ? 1.06 : 1.0,
                                    duration: itemDur,
                                    curve: Curves.easeOutBack,
                                    child: AnimatedContainer(
                                      duration: itemDur,
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: item.isPurchased ? p.progress : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: item.isPurchased ? p.progress : p.primary,
                                          width: 2.2,
                                        ),
                                      ),
                                      child: item.isPurchased
                                          ? Icon(Icons.check_rounded, size: 22, color: p.onPrimary)
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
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
                                          width: 42,
                                          height: 42,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            color: item.isPurchased
                                                ? p.textSecondary
                                                : p.textPrimary,
                                            decoration: item.isPurchased
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                        Text(
                                          item.isPurchased
                                              ? '${item.quantityLabel} • Na cesta'
                                              : item.quantityLabel,
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (item.estimatedPrice != null)
                                    Text(
                                      'R\$ ${(item.estimatedPrice! * item.quantity).toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: item.isPurchased ? p.progress : p.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
