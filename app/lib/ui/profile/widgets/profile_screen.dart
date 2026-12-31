import 'package:flutter/material.dart';

import '../../core/themes/atlantic_colors.dart';
import '../view_models/profile_viewmodel.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.viewModel});

  final ProfileViewModel viewModel;

  void _showLegalDialog(BuildContext context, {required String title, required String body}) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final user = viewModel.user;
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.displayName);
    final avatarCtrl = TextEditingController(text: user.avatarUrl ?? '');

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar perfil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Apelido',
                hintText: 'Como sua família te chama',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: avatarCtrl,
              decoration: const InputDecoration(
                labelText: 'URL da foto (opcional)',
                hintText: 'Deixe vazio para usar suas iniciais',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final rawAvatar = avatarCtrl.text.trim();
              viewModel.updateProfile.execute(
                UpdateProfilePayload(
                  displayName: nameCtrl.text,
                  avatarUrl: rawAvatar.isEmpty ? null : rawAvatar,
                  clearAvatar: rawAvatar.isEmpty,
                ),
              );
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final prefs = viewModel.preferences;
        final user = viewModel.user;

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
                    child: Text(
                      user?.initials ?? 'LT',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'Você',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'Conectado via ${user?.providerLabel ?? "Local"}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Editar apelido e foto',
                    onPressed: () => _showEditProfileDialog(context),
                    icon: Icon(Icons.edit_outlined, color: p.primary),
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
                    subtitle: const Text('Desative para usar o tema claro em cinza suave'),
                    value: viewModel.isDark,
                    onChanged: viewModel.toggleDarkTheme,
                  ),
                  Divider(height: 1, color: p.borderSubtle),
                  SwitchListTile(
                    title: const Text('Letras maiores (leitura confortável)'),
                    subtitle: const Text('Aumenta os textos para facilitar a leitura no mercado'),
                    value: prefs.largeText,
                    onChanged: viewModel.toggleLargeText,
                  ),
                  Divider(height: 1, color: p.borderSubtle),
                  SwitchListTile(
                    title: const Text('Movimento reduzido'),
                    subtitle: const Text('Diminui transições e animações do app'),
                    value: prefs.reducedMotion,
                    onChanged: viewModel.toggleReducedMotion,
                  ),
                  Divider(height: 1, color: p.borderSubtle),
                  SwitchListTile(
                    title: const Text('Notificações colaborativas'),
                    subtitle: const Text('Avisar quando alguém marcar itens no mercado'),
                    value: prefs.notificationsEnabled,
                    onChanged: viewModel.toggleNotifications,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Privacidade & Legal (LGPD)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Material(
              color: p.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: p.borderSubtle),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.privacy_tip_outlined, color: p.primary),
                    title: const Text('Política de Privacidade'),
                    subtitle: const Text('Coletamos apenas os dados necessários • Sem trackers'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showLegalDialog(
                      context,
                      title: 'Política de Privacidade',
                      body: 'O Listua segue o princípio da minimização da LGPD: coletamos apenas o necessário para sincronizar suas listas. Convidados por link não precisam criar conta e não executamos trackers publicitários.',
                    ),
                  ),
                  Divider(height: 1, color: p.borderSubtle),
                  ListTile(
                    leading: Icon(Icons.description_outlined, color: p.primary),
                    title: const Text('Termos de Serviço'),
                    subtitle: const Text('Regras de uso e transparência de preços estimados'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showLegalDialog(
                      context,
                      title: 'Termos de Serviço',
                      body: 'Os preços estimados e orçamentos cadastrados têm caráter informativo e podem diferir do caixa dos estabelecimentos. Consulte a minuta completa em docs/legal/termos-de-servico.md.',
                    ),
                  ),
                  Divider(height: 1, color: p.borderSubtle),
                  ListTile(
                    leading: Icon(Icons.delete_forever_outlined, color: p.danger),
                    title: Text('Direitos LGPD & Excluir conta', style: TextStyle(color: p.danger)),
                    subtitle: const Text('Exportar seus dados ou excluir conta definitivamente'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Excluir conta (LGPD)'),
                        content: const Text(
                          'Conforme o Art. 18 da LGPD, você pode excluir definitivamente seu perfil e encerrar sua sessão agora. Essa ação não pode ser desfeita.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            child: const Text('Cancelar'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(backgroundColor: p.danger),
                            onPressed: () async {
                              Navigator.of(dialogContext).pop();
                              await viewModel.deleteAccount.execute();
                            },
                            child: const Text('Excluir minha conta'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: viewModel.signOut.execute,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Sair da conta'),
            ),
          ],
        );
      },
    );
  }
}
