import 'package:flutter/material.dart';
import '../../core/themes/atlantic_colors.dart';
import '../../core/themes/atlantic_motion.dart';
import '../view_models/market_viewmodel.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key, required this.viewModel});

  final MarketViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final list = viewModel.activeList;
        final pct = (list.progress * 100).round();
        final ordered = viewModel.orderedItems;

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              decoration: BoxDecoration(
                color: p.surface,
                border: Border(bottom: BorderSide(color: p.borderSubtle)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MODO MERCADO',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                                color: p.progress,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(list.title, style: Theme.of(context).textTheme.titleLarge),
                          ],
                        ),
                      ),
                      Text(
                        '$pct%',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: p.progress),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: list.progress),
                      duration: AtlanticMotion.duration(
                        context,
                        normalMs: 280,
                        userPrefersReduced: viewModel.reducedMotion,
                      ),
                      builder: (_, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 10,
                        backgroundColor: p.surfaceElevated,
                        color: p.progress,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${viewModel.pendingItems.length} pendentes • ${viewModel.purchasedItems.length} no carrinho • R\$ ${list.purchasedTotal.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (viewModel.allDone)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: p.progressSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.progress),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.celebration_rounded, color: p.progress),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Compra concluída! Todos os itens estão na cesta.',
                          style: TextStyle(fontWeight: FontWeight.w700, color: p.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                itemCount: ordered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = ordered[index];
                  final dur = AtlanticMotion.duration(
                    context,
                    normalMs: 200,
                    userPrefersReduced: viewModel.reducedMotion,
                  );

                  return Semantics(
                    button: true,
                    checked: item.isPurchased,
                    label: '${item.name}, ${item.quantityLabel}, ${item.isPurchased ? "Comprado" : "Toque para marcar"}',
                    child: AnimatedContainer(
                      duration: dur,
                      constraints: const BoxConstraints(minHeight: 68),
                      decoration: BoxDecoration(
                        color: item.isPurchased ? p.surface.withValues(alpha: 0.6) : p.surfaceElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: item.isPurchased ? p.progress : p.borderSubtle,
                          width: item.isPurchased ? 1.5 : 1,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => viewModel.toggleItem.execute(item.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: dur,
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
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: item.isPurchased ? p.textSecondary : p.textPrimary,
                                        decoration: item.isPurchased ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                    Text(
                                      item.isPurchased ? '${item.quantityLabel} • Comprado' : item.quantityLabel,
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
