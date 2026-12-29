import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../domain/models/shopping_models.dart';
import '../../core/themes/atlantic_colors.dart';

class ShareListSheet extends StatelessWidget {
  const ShareListSheet({super.key, required this.list});

  final ShoppingList list;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final inviteUrl = 'https://listua.app/convite/${list.shareCode}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
          Text('Compartilhar "${list.title}"', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Convidados entram pelo link e acompanham em tempo real — sem precisar criar conta.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: p.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.borderSubtle),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    inviteUrl,
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: inviteUrl));
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Link de convite copiado!')),
                    );
                  },
                  child: const Text('Copiar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                Clipboard.setData(
                  ClipboardData(text: 'Vem comprar comigo no Listua: $inviteUrl'),
                );
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mensagem pronta para WhatsApp copiada!')),
                );
              },
              icon: const Icon(Icons.share_rounded),
              label: const Text('Compartilhar pelo WhatsApp'),
            ),
          ),
          const SizedBox(height: 16),
          Text('Participantes', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: list.collaborators.map((c) {
              return Chip(
                avatar: CircleAvatar(
                  backgroundColor: c.isShoppingNow ? p.progress : p.surfaceElevated,
                  child: Text(
                    c.initials,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: c.isShoppingNow ? p.onPrimary : p.textPrimary,
                    ),
                  ),
                ),
                label: Text(c.isShoppingNow ? '${c.name} • comprando' : c.name),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
