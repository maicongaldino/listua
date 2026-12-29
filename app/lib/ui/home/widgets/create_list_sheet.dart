import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/themes/atlantic_colors.dart';
import '../view_models/home_viewmodel.dart';

class CreateListSheet extends StatefulWidget {
  const CreateListSheet({super.key, required this.onSubmit});

  final ValueChanged<CreateListPayload> onSubmit;

  @override
  State<CreateListSheet> createState() => _CreateListSheetState();
}

class _CreateListSheetState extends State<CreateListSheet> {
  static const _categories = ['Mercado', 'Evento', 'Farmácia', 'Casa'];

  final _titleCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  String _selectedCategory = 'Mercado';
  bool _isPlanned = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    final budget = double.tryParse(_budgetCtrl.text.replaceAll(',', '.'));
    HapticFeedback.lightImpact();

    widget.onSubmit(
      CreateListPayload(
        title: title,
        category: _selectedCategory,
        budget: budget,
        isPlanned: _isPlanned,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: p.borderSubtle,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Nova lista', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            TextField(
              controller: _titleCtrl,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nome da lista',
                hintText: 'Ex.: Feira de sábado',
              ),
            ),
            const SizedBox(height: 14),
            Text('Categoria', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((category) {
                final selected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedCategory = category),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _budgetCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Orçamento estimado (opcional)',
                prefixText: 'R\$ ',
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Salvar em Próximas compras'),
              subtitle: const Text('Ideal para compras planejadas para outro dia'),
              value: _isPlanned,
              onChanged: (value) => setState(() => _isPlanned = value),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _submit, child: const Text('Criar lista')),
            ),
          ],
        ),
      ),
    );
  }
}
