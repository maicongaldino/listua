import 'package:flutter/material.dart';

import '../themes/atlantic_colors.dart';
import '../themes/atlantic_motion.dart';

/// Barra visual de consumo do orçamento com semântica de cor Atlântico:
/// esmeralda (< 85%), âmbar (85%..100%) e coral (> 100%).
class AtlanticBudgetBar extends StatelessWidget {
  const AtlanticBudgetBar({
    super.key,
    required this.spent,
    required this.budget,
    this.reducedMotion = false,
  });

  final double spent;
  final double budget;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    if (budget <= 0) return const SizedBox.shrink();

    final p = context.atlantic;
    final ratio = spent / budget;
    final clamped = ratio.clamp(0.0, 1.0);
    final isOver = ratio > 1.0;
    final isWarning = !isOver && ratio >= 0.85;
    final barColor = isOver
        ? p.danger
        : isWarning
        ? const Color(0xFFF5B942)
        : p.progress;

    final spentLabel = 'R\$ ${spent.toStringAsFixed(2).replaceAll('.', ',')}';
    final budgetLabel = 'R\$ ${budget.toStringAsFixed(2).replaceAll('.', ',')}';
    final statusText = isOver
        ? 'Acima em R\$ ${(spent - budget).toStringAsFixed(2).replaceAll('.', ',')}'
        : '${(ratio * 100).round()}% do orçamento';

    return Semantics(
      liveRegion: true,
      label: 'Orçamento: $spentLabel de $budgetLabel. $statusText',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isOver ? Icons.warning_amber_rounded : Icons.account_balance_wallet_outlined,
                size: 14,
                color: barColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$spentLabel / $budgetLabel',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: barColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: clamped),
              duration: AtlanticMotion.duration(
                context,
                normalMs: 260,
                userPrefersReduced: reducedMotion,
              ),
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 6,
                backgroundColor: p.surfaceElevated,
                color: barColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
