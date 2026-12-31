import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/themes/atlantic_colors.dart';
import '../../core/ui/atlantic_entrance.dart';
import '../view_models/history_viewmodel.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.viewModel, required this.onListDuplicated});

  final HistoryViewModel viewModel;
  final VoidCallback onListDuplicated;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final entries = viewModel.history;

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          itemCount: entries.isEmpty ? 2 : entries.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text('Histórico', style: Theme.of(context).textTheme.headlineMedium),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Duplique compras anteriores em um toque para economizar tempo.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                ],
              );
            }

            if (entries.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.borderSubtle),
                ),
                child: Column(
                  children: [
                    Icon(Icons.history_rounded, size: 36, color: p.primary),
                    const SizedBox(height: 12),
                    Text(
                      'Nenhuma compra finalizada ainda',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Quando você concluir uma lista no Modo Mercado, ela ficará salva aqui para duplicar quando quiser.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            }

            final entry = entries[index - 1];
            return AtlanticEntrance(
              index: index - 1,
              child: Container(
                padding: const EdgeInsets.all(18),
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
                          child: Text(entry.title, style: Theme.of(context).textTheme.titleMedium),
                        ),
                        Text(
                          'R\$ ${entry.totalSpent.toStringAsFixed(2)}',
                          style: TextStyle(fontWeight: FontWeight.w800, color: p.progress),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${entry.dateLabel} • ${entry.itemsCount} produtos comprados',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        viewModel.duplicateList.execute(entry);
                        onListDuplicated();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            content: Text('Lista "${entry.title}" duplicada para suas listas!'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Duplicar lista'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
