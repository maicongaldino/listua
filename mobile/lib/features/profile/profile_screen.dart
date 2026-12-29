import 'package:flutter/material.dart';
import '../../core/theme/atlantic_colors.dart';
import '../../state/listua_store.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.store});

  final ListuaStore store;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final isDark = store.themeMode == ThemeMode.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text('Perfil & Ajustes', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.borderSubtle),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: p.primary,
                foregroundColor: p.onPrimary,
                child: const Text('MG', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Maicon Galdino', style: Theme.of(context).textTheme.titleMedium),
                    Text('Conta conectada • Família Atlântico', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Material(
          color: p.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: p.borderSubtle),
          ),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Tema Escuro (Atlântico)'),
                subtitle: const Text('Desative para usar o tema claro suave'),
                value: isDark,
                onChanged: (v) => store.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
              ),
              Divider(height: 1, color: p.borderSubtle),
              SwitchListTile(
                title: const Text('Movimento reduzido'),
                subtitle: const Text('Diminui transições e animações do app'),
                value: store.reducedMotion,
                onChanged: store.setReducedMotion,
              ),
              Divider(height: 1, color: p.borderSubtle),
              SwitchListTile(
                title: const Text('Notificações colaborativas'),
                subtitle: const Text('Avisar quando alguém marcar itens no mercado'),
                value: store.notificationsEnabled,
                onChanged: store.setNotificationsEnabled,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
