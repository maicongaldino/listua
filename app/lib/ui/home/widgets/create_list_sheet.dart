import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/themes/atlantic_colors.dart';
import '../view_models/home_viewmodel.dart';

class CreateListSheet extends StatefulWidget {
  const CreateListSheet({super.key, required this.onSubmit, this.isDialog = false});

  final ValueChanged<CreateListPayload> onSubmit;
  final bool isDialog;

  /// Abre como Dialog centralizado no Desktop/Tablet (`>= 640px`) e BottomSheet no Mobile.
  static Future<void> show(
    BuildContext context, {
    required ValueChanged<CreateListPayload> onSubmit,
  }) {
    final isWide = MediaQuery.sizeOf(context).width >= 640;
    final p = context.atlantic;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isWide) {
      return showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: isDark ? 0.65 : 0.40),
        builder: (_) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: p.primary.withValues(alpha: isDark ? 0.24 : 0.18)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.14),
                    blurRadius: 36,
                    offset: const Offset(0, 18),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(27),
                child: CreateListSheet(onSubmit: onSubmit, isDialog: true),
              ),
            ),
          ),
        ),
      );
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (_) => CreateListSheet(onSubmit: onSubmit, isDialog: false),
    );
  }

  @override
  State<CreateListSheet> createState() => _CreateListSheetState();
}

class _CreateListSheetState extends State<CreateListSheet> {
  static const _categories = [
    (label: 'Mercado', icon: Icons.shopping_cart_outlined),
    (label: 'Evento', icon: Icons.local_fire_department_outlined),
    (label: 'Farmácia', icon: Icons.medical_services_outlined),
    (label: 'Casa', icon: Icons.home_outlined),
  ];

  final _titleCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  String _selectedCategory = 'Mercado';
  bool _isPlanned = false;
  String? _titleError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Informe um nome para sua lista.');
      return;
    }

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = widget.isDialog ? 0.0 : MediaQuery.of(context).viewInsets.bottom;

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
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(22, widget.isDialog ? 20 : 12, 22, bottomInset + 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.isDialog) ...[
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
                  const SizedBox(height: 14),
                ],
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: p.primary.withValues(alpha: isDark ? 0.16 : 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: p.primary.withValues(alpha: isDark ? 0.28 : 0.22),
                        ),
                      ),
                      child: Icon(Icons.playlist_add_rounded, color: p.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Nova lista', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 2),
                          Text(
                            'Organize por ocasião e compartilhe com quem quiser.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Fechar',
                      icon: Icon(Icons.close_rounded, color: p.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _titleCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) {
                    if (_titleError != null) setState(() => _titleError = null);
                  },
                  decoration: InputDecoration(
                    labelText: 'Nome da lista',
                    hintText: 'Ex.: Feira de sábado, Mercado do mês',
                    prefixIcon: const Icon(Icons.list_alt_rounded, size: 20),
                    errorText: _titleError,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Categoria',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: p.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                for (var row = 0; row < _categories.length; row += 2) ...[
                  if (row > 0) const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var col = 0; col < 2; col++) ...[
                        if (col > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _CategoryOption(
                            label: _categories[row + col].label,
                            icon: _categories[row + col].icon,
                            selected: _selectedCategory == _categories[row + col].label,
                            onTap: () =>
                                setState(() => _selectedCategory = _categories[row + col].label),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                TextField(
                  controller: _budgetCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Orçamento estimado (opcional)',
                    hintText: '0,00',
                    prefixIcon: Icon(Icons.payments_outlined, size: 20),
                    prefixText: 'R\$ ',
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: p.canvas.withValues(alpha: isDark ? 0.45 : 0.55),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.borderSubtle),
                  ),
                  child: SwitchListTile.adaptive(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    title: const Text(
                      'Salvar em Próximas compras',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Ideal para compras planejadas para outro dia',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _isPlanned,
                    onChanged: (value) => setState(() => _isPlanned = value),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    if (widget.isDialog) ...[
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(110, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _submit,
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text('Criar lista'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryOption extends StatelessWidget {
  const _CategoryOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? p.primary.withValues(alpha: isDark ? 0.22 : 0.16) : p.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? p.primary : p.borderSubtle,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: selected ? p.primary : p.textSecondary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? p.primary : p.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
