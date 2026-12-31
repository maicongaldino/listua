import 'package:flutter/material.dart';

import '../../../domain/models/shopping_models.dart';
import '../../core/themes/atlantic_colors.dart';
import '../../list_detail/view_models/list_detail_viewmodel.dart';

class AddItemSheet extends StatefulWidget {
  const AddItemSheet({
    super.key,
    required this.onSubmit,
    this.initialItem,
    this.isDialog = false,
  });

  final ValueChanged<AddItemPayload> onSubmit;
  final ShoppingItem? initialItem;
  final bool isDialog;

  /// Abre como Dialog centralizado no Desktop/Tablet (`>= 640px`) e BottomSheet no Mobile.
  static Future<void> show(
    BuildContext context, {
    required ValueChanged<AddItemPayload> onSubmit,
    ShoppingItem? initialItem,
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
            constraints: const BoxConstraints(maxWidth: 500),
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
                child: AddItemSheet(
                  onSubmit: onSubmit,
                  initialItem: initialItem,
                  isDialog: true,
                ),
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
      builder: (_) => AddItemSheet(
        onSubmit: onSubmit,
        initialItem: initialItem,
        isDialog: false,
      ),
    );
  }

  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> {
  static const _quickUnits = ['un', 'kg', 'g', 'L', 'ml', 'pct', 'cx', 'dz'];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _priceCtrl;
  late String _selectedUnit;
  String? _nameError;
  String? _inlineNotice;

  bool get _isEditing => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _nameCtrl = TextEditingController(text: item?.name ?? '');
    _qtyCtrl = TextEditingController(
      text: item == null
          ? '1'
          : (item.quantity == item.quantity.roundToDouble()
                ? item.quantity.toInt().toString()
                : item.quantity.toString()),
    );
    _selectedUnit = (item?.unit.trim().isNotEmpty ?? false) ? item!.unit.trim() : 'un';
    _notesCtrl = TextEditingController(text: item?.notes ?? '');
    _priceCtrl = TextEditingController(
      text: item?.estimatedPrice != null ? item!.estimatedPrice!.toStringAsFixed(2) : '',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _notesCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  double get _currentQty {
    final parsed = double.tryParse(_qtyCtrl.text.replaceAll(',', '.'));
    return (parsed == null || parsed <= 0) ? 1 : parsed;
  }

  double? get _currentPrice {
    final raw = _priceCtrl.text.trim();
    if (raw.isEmpty) return null;
    final parsed = double.tryParse(raw.replaceAll(',', '.'));
    return (parsed == null || parsed < 0) ? null : parsed;
  }

  void _stepQuantity(double delta) {
    final step = (_selectedUnit == 'kg' || _selectedUnit == 'L') && _currentQty < 2 ? 0.5 : 1.0;
    final next = (_currentQty + (delta > 0 ? step : -step)).clamp(0.5, 999.0);
    final formatted = next == next.roundToDouble()
        ? next.toInt().toString()
        : next.toStringAsFixed(1);
    setState(() {
      _qtyCtrl.text = formatted;
    });
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Digite o nome do produto para adicionar.');
      return;
    }

    widget.onSubmit(
      AddItemPayload(
        name: name,
        quantity: _currentQty,
        unit: _selectedUnit,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        estimatedPrice: _currentPrice,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = widget.isDialog ? 0.0 : MediaQuery.of(context).viewInsets.bottom;

    final units = _quickUnits.contains(_selectedUnit)
        ? _quickUnits
        : [_selectedUnit, ..._quickUnits];
    final price = _currentPrice;
    final qty = _currentQty;
    final showSubtotal = price != null && price > 0 && qty != 1;
    final subtotal = (price ?? 0) * qty;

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
                      child: Icon(
                        _isEditing ? Icons.edit_rounded : Icons.shopping_basket_outlined,
                        color: p.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEditing ? 'Editar produto' : 'Adicionar produto',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isEditing
                                ? 'Atualize quantidade, preço ou observação.'
                                : 'Preencha o nome e ajuste em poucos toques.',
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
                  controller: _nameCtrl,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Nome do produto',
                    hintText: 'Ex.: Azeite extravirgem, Leite integral',
                    prefixIcon: const Icon(Icons.local_mall_outlined, size: 20),
                    errorText: _nameError,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.canvas.withValues(alpha: isDark ? 0.45 : 0.55),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Quantidade',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: p.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          _StepIconButton(
                            icon: Icons.remove_rounded,
                            tooltip: 'Diminuir quantidade',
                            onTap: () => _stepQuantity(-1),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 68,
                            child: TextField(
                              controller: _qtyCtrl,
                              textAlign: TextAlign.center,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (_) => setState(() {}),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StepIconButton(
                            icon: Icons.add_rounded,
                            tooltip: 'Aumentar quantidade',
                            onTap: () => _stepQuantity(1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (var row = 0; row < units.length; row += 4) ...[
                        if (row > 0) const SizedBox(height: 6),
                        Row(
                          children: [
                            for (var col = 0; col < 4; col++) ...[
                              if (col > 0) const SizedBox(width: 6),
                              if (row + col < units.length)
                                Expanded(
                                  child: _UnitPill(
                                    label: units[row + col],
                                    selected: units[row + col] == _selectedUnit,
                                    onTap: () =>
                                        setState(() => _selectedUnit = units[row + col]),
                                  ),
                                )
                              else
                                const Expanded(child: SizedBox.shrink()),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Preço estimado (opcional)',
                    hintText: '0,00',
                    prefixIcon: Icon(Icons.payments_outlined, size: 20),
                    prefixText: 'R\$ ',
                  ),
                ),
                if (showSubtotal) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calculate_outlined, size: 15, color: p.progress),
                      const SizedBox(width: 6),
                      Text(
                        'Total estimado: R\$ ${subtotal.toStringAsFixed(2).replaceAll('.', ',')}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: p.progress,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _notesCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Observação (opcional)',
                    hintText: 'Ex.: Marca preferida ou bem maduro',
                    prefixIcon: Icon(Icons.notes_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _FutureToolButton(
                        icon: Icons.qr_code_scanner_rounded,
                        label: 'Código',
                        onTap: () {
                          setState(() {
                            _inlineNotice =
                                'Leitura de código de barras preparada para a próxima versão.';
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _FutureToolButton(
                        icon: Icons.photo_camera_outlined,
                        label: 'Foto / Preço',
                        onTap: () {
                          setState(() {
                            _inlineNotice =
                                'Captura de foto e preço preparada para a próxima versão.';
                          });
                        },
                      ),
                    ),
                  ],
                ),
                if (_inlineNotice != null) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: p.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.primary.withValues(alpha: 0.30)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded, size: 17, color: p.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _inlineNotice!,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => setState(() => _inlineNotice = null),
                            borderRadius: BorderRadius.circular(999),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Icon(Icons.close_rounded, size: 16, color: p.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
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
                        icon: Icon(
                          _isEditing ? Icons.check_rounded : Icons.add_rounded,
                          size: 20,
                        ),
                        label: Text(_isEditing ? 'Salvar alterações' : 'Adicionar à lista'),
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

class _UnitPill extends StatelessWidget {
  const _UnitPill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.primary.withValues(alpha: isDark ? 0.24 : 0.18) : p.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? p.primary : p.borderSubtle,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? p.primary : p.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _StepIconButton extends StatelessWidget {
  const _StepIconButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: p.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.borderSubtle),
          ),
          child: Icon(icon, size: 19, color: p.primary),
        ),
      ),
    );
  }
}

class _FutureToolButton extends StatelessWidget {
  const _FutureToolButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: p.surfaceElevated.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.borderSubtle),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: p.textSecondary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: p.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
