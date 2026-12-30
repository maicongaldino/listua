import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/themes/atlantic_colors.dart';
import '../../core/ui/listua_logo.dart';
import '../view_models/login_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.viewModel});

  final LoginViewModel viewModel;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _nicknameCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    _nicknameCtrl.dispose();
    super.dispose();
  }

  void _showLegalModal(BuildContext context, String title, String content) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(content)),
        actions: [
          FilledButton(onPressed: () => Navigator.of(dialogCtx).pop(), child: const Text('Fechar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final isApplePlatform =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ListenableBuilder(
                listenable: widget.viewModel,
                builder: (context, _) {
                  final vm = widget.viewModel;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: ListuaLogo(size: 44)),
                      const SizedBox(height: 10),
                      Text(
                        'Sua lista, feita junto.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: p.borderSubtle),
                        ),
                        child: switch (vm.step) {
                          LoginStep.chooseMethod => _buildChooseMethod(
                            context,
                            vm,
                            isApplePlatform,
                          ),
                          LoginStep.enterEmail => _buildEnterEmail(context, vm),
                          LoginStep.verifyOtp => _buildVerifyOtp(context, vm),
                          LoginStep.completeNickname => _buildCompleteNickname(context, vm),
                        },
                      ),
                      if (vm.errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            vm.errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.danger,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Ao continuar, você concorda com os ',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          InkWell(
                            onTap: () => _showLegalModal(
                              context,
                              'Termos de Serviço',
                              'O Listua organiza listas de compras colaborativas. Preços estimados são informativos. Sem promessas ou avaliações falsas.',
                            ),
                            child: Text(
                              'Termos',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: p.primary,
                              ),
                            ),
                          ),
                          Text(' e a ', style: Theme.of(context).textTheme.bodySmall),
                          InkWell(
                            onTap: () => _showLegalModal(
                              context,
                              'Política de Privacidade',
                              'Coletamos apenas os dados necessários (apelido, foto opcional e e-mail privado para autenticação), sem trackers publicitários e com exclusão de conta garantida pela LGPD.',
                            ),
                            child: Text(
                              'Privacidade',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: p.primary,
                              ),
                            ),
                          ),
                          Text('.', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChooseMethod(BuildContext context, LoginViewModel vm, bool isApplePlatform) {
    final p = context.atlantic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Entrar no Listua', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Sem formulários longos — apenas o necessário para sincronizar suas listas.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: vm.signInGoogle.execute,
          icon: const Icon(Icons.g_mobiledata_rounded, size: 26),
          label: const Text('Continuar com Google'),
        ),
        if (isApplePlatform) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: vm.signInApple.execute,
            icon: const Icon(Icons.apple_rounded, size: 22),
            label: const Text('Continuar com Apple'),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: Divider(color: p.borderSubtle)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('ou', style: Theme.of(context).textTheme.bodySmall),
            ),
            Expanded(child: Divider(color: p.borderSubtle)),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => vm.goToStep(LoginStep.enterEmail),
          icon: const Icon(Icons.mail_outline_rounded, size: 20),
          label: const Text('Entrar com e-mail'),
        ),
      ],
    );
  }

  Widget _buildEnterEmail(BuildContext context, LoginViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Entrar com e-mail', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Enviaremos um link de acesso (ou código de 6 dígitos) — sem senha para lembrar.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => vm.requestOtp.execute(_emailCtrl.text),
          decoration: const InputDecoration(labelText: 'Seu e-mail', hintText: 'voce@exemplo.com'),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: vm.requestOtp.running ? null : () => vm.requestOtp.execute(_emailCtrl.text),
          child: const Text('Enviar link de acesso'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => vm.goToStep(LoginStep.chooseMethod),
          child: const Text('Voltar'),
        ),
      ],
    );
  }

  Widget _buildVerifyOtp(BuildContext context, LoginViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Verifique seu e-mail', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Enviamos um e-mail para ${vm.email}. Clique no link do e-mail para entrar automaticamente — ou, se recebeu um código de 6 dígitos, digite abaixo.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _otpCtrl,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => vm.verifyOtp.execute(_otpCtrl.text),
          decoration: const InputDecoration(
            labelText: 'Código de 6 dígitos (opcional)',
            hintText: '000000',
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: vm.verifyOtp.running ? null : () => vm.verifyOtp.execute(_otpCtrl.text),
          child: const Text('Confirmar código'),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => vm.goToStep(LoginStep.enterEmail),
              child: const Text('Trocar e-mail'),
            ),
            TextButton(
              onPressed: vm.requestOtp.running ? null : () => vm.requestOtp.execute(vm.email),
              child: const Text('Reenviar e-mail'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompleteNickname(BuildContext context, LoginViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Como sua família te chama?', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Esse apelido aparece quando você marca itens nas listas compartilhadas.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _nicknameCtrl,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => vm.completeNickname.execute(_nicknameCtrl.text),
          decoration: const InputDecoration(
            labelText: 'Seu apelido',
            hintText: 'Ex.: Maicon, Ana, Mãe',
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => vm.completeNickname.execute(_nicknameCtrl.text),
          child: const Text('Começar no Listua'),
        ),
      ],
    );
  }
}
