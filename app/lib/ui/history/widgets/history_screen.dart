import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/themes/atlantic_colors.dart';
import '../../core/ui/atlantic_entrance.dart';
import '../view_models/history_viewmodel.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.viewModel, required this.onListDuplicated});

  final HistoryViewModel viewModel;
  final VoidCallback onListDuplicated;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final Set<String> _expandedIds = <String>{};

  void _toggleExpanded(String id) {
    setState(() {
      if (!_expandedIds.remove(id)) {
        _expandedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final viewModel = widget.viewModel;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final entries = viewModel.history;

        return RefreshIndicator(
          color: p.primary,
          backgroundColor: p.surfaceElevated,
          onRefresh: viewModel.refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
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
                      'Confira os itens comprados ou duplique uma lista em um toque.',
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
              final isExpanded = _expandedIds.contains(entry.id);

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
                        '${entry.dateLabel} • ${entry.itemsCount} ${entry.itemsCount == 1 ? 'produto comprado' : 'produtos comprados'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (isExpanded && entry.items.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.borderSubtle),
                          ),
                          child: Column(
                            children: entry.items.map((it) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle_outline, size: 15, color: p.progress),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        it.name,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      it.quantityLabel,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    if (it.estimatedPrice != null) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        'R\$ ${(it.estimatedPrice! * it.quantity).toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: p.progress,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: viewModel.isDuplicating(entry.id)
                                ? null
                                : () async {
                                    HapticFeedback.selectionClick();
                                    await viewModel.duplicateList.execute(entry);
                                    if (!context.mounted) return;
                                    if (viewModel.duplicateList.error) {
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          const SnackBar(
                                            behavior: SnackBarBehavior.floating,
                                            content: Text(
                                              'Não foi possível duplicar a lista. Tente novamente.',
                                            ),
                                          ),
                                        );
                                      return;
                                    }
                                    widget.onListDuplicated();
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          behavior: SnackBarBehavior.floating,
                                          content: Text(
                                            'Lista "${entry.title}" duplicada para suas listas!',
                                          ),
                                        ),
                                      );
                                  },
                            icon: viewModel.isDuplicating(entry.id)
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: p.primary,
                                    ),
                                  )
                                : const Icon(Icons.copy_rounded, size: 18),
                            label: Text(
                              viewModel.isDuplicating(entry.id)
                                  ? 'Duplicando...'
                                  : 'Duplicar lista',
                            ),
                          ),
                          if (entry.items.isNotEmpty)
                            TextButton.icon(
                              onPressed: () => _toggleExpanded(entry.id),
                              icon: Icon(
                                isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 18,
                              ),
                              label: Text(
                                isExpanded ? 'Ocultar itens' : 'Ver itens (${entry.items.length})',
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
