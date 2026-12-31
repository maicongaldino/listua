import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../domain/models/shopping_models.dart';
import '../../../utils/web_browser_launcher.dart';
import '../../core/themes/atlantic_colors.dart';

class ShareListSheet extends StatelessWidget {
  const ShareListSheet({super.key, required this.list, this.isDialog = false});

  final ShoppingList list;
  final bool isDialog;

  /// Abre como Dialog centralizado no Desktop/Tablet (`>= 640px`) e BottomSheet no Mobile.
  static Future<void> show(BuildContext context, {required ShoppingList list}) {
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
            constraints: const BoxConstraints(maxWidth: 460),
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
                child: ShareListSheet(list: list, isDialog: true),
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
      builder: (_) => ShareListSheet(list: list, isDialog: false),
    );
  }

  static String _resolveWebBaseUrl() {
    if (kIsWeb) {
      final host = Uri.base.host.toLowerCase();
      if (host.endsWith('.listua-app.pages.dev')) {
        final prefix = host.substring(0, host.length - '.listua-app.pages.dev'.length);
        return 'https://$prefix.listua-web.pages.dev';
      }
      if (host == 'listua-app.pages.dev') {
        return 'https://listua-web.pages.dev';
      }
    }
    return 'https://listua.app';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inviteUrl = '${_resolveWebBaseUrl()}/convite/${list.shareCode}';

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
          padding: EdgeInsets.fromLTRB(22, isDialog ? 20 : 12, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isDialog) ...[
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
                      color: p.progress.withValues(alpha: isDark ? 0.16 : 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: p.progress.withValues(alpha: isDark ? 0.28 : 0.22),
                      ),
                    ),
                    child: Icon(Icons.share_rounded, color: p.progress, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Compartilhar "${list.title}"',
                          style: Theme.of(context).textTheme.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Código: ${list.shareCode}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: p.primary,
                          ),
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
              const SizedBox(height: 12),
              Text(
                'Convidados entram pelo link e acompanham em tempo real — sem precisar criar conta.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: p.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.borderSubtle),
                ),
                child: Row(
                  children: [
                    Icon(Icons.link_rounded, size: 18, color: p.primary),
                    const SizedBox(width: 8),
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
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    final message =
                        'Oi! Vem ajudar nas compras da lista "${list.title}" no Listua (não precisa criar conta): $inviteUrl';
                    Clipboard.setData(ClipboardData(text: message));
                    if (kIsWeb) {
                      final waUri = Uri.parse(
                        'https://wa.me/?text=${Uri.encodeComponent(message)}',
                      );
                      launchExternalUrl(waUri);
                    }
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Abrindo WhatsApp (mensagem também copiada)!'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_rounded),
                  label: const Text('Enviar pelo WhatsApp'),
                ),
              ),
              if (list.collaborators.isNotEmpty) ...[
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
            ],
          ),
        ),
      ],
    );
  }
}
