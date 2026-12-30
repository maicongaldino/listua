import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../utils/password_policy.dart';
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
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _nicknameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _nicknameCtrl.dispose();
    _codeCtrl.dispose();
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
                          LoginStep.signInPassword => _buildSignInPassword(context, vm),
                          LoginStep.signUp => _buildSignUp(context, vm),
                          LoginStep.verifySignupCode => _buildVerifySignupCode(context, vm),
                        },
                      ),
                      if (vm.infoMessage != null) ...[
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            vm.infoMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.progress,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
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
          'Acesse com sua conta Google ou use e-mail e senha para sincronizar suas listas.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: vm.signInGoogle.running ? null : vm.signInGoogle.execute,
          icon: const Icon(Icons.g_mobiledata_rounded, size: 26),
          label: const Text('Continuar com Google'),
        ),
        if (isApplePlatform) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: vm.signInApple.running ? null : vm.signInApple.execute,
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
          onPressed: () => vm.goToStep(LoginStep.signInPassword),
          icon: const Icon(Icons.mail_outline_rounded, size: 20),
          label: const Text('Entrar com e-mail e senha'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => vm.goToStep(LoginStep.signUp),
          child: const Text('Não tem conta? Criar conta'),
        ),
      ],
    );
  }

  Widget _buildSignInPassword(BuildContext context, LoginViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Entrar com e-mail', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Informe seu e-mail e senha cadastrados no Listua.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Seu e-mail', hintText: 'voce@exemplo.com'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passwordCtrl,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => vm.signInPassword.execute((
            email: _emailCtrl.text,
            password: _passwordCtrl.text,
          )),
          decoration: InputDecoration(
            labelText: 'Sua senha',
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              ),
              tooltip: _obscurePassword ? 'Mostrar senha' : 'Ocultar senha',
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: vm.signInPassword.running
              ? null
              : () => vm.signInPassword.execute((
                  email: _emailCtrl.text,
                  password: _passwordCtrl.text,
                )),
          child: const Text('Entrar'),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => vm.goToStep(LoginStep.chooseMethod),
              child: const Text('Voltar'),
            ),
            TextButton(
              onPressed: () => vm.goToStep(LoginStep.signUp),
              child: const Text('Criar conta'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSignUp(BuildContext context, LoginViewModel vm) {
    final p = context.atlantic;
    final pwd = _passwordCtrl.text;
    final confirmPwd = _confirmPasswordCtrl.text;
    final score = PasswordPolicy.satisfiedCount(pwd);
    final passwordsMatch = confirmPwd.isNotEmpty && pwd == confirmPwd;
    final strengthColor = score <= 2
        ? p.danger
        : (score <= 4 ? p.primary : p.progress);
    final strengthLabel = score == 0
        ? ''
        : (score <= 2 ? 'Senha fraca' : (score <= 4 ? 'Senha média' : 'Senha forte'));

    void submitSignUp() {
      vm.signUp.execute((
        displayName: _nicknameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        confirmPassword: _confirmPasswordCtrl.text,
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Criar conta', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Enviaremos um código de confirmação para validar seu e-mail.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _nicknameCtrl,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Seu apelido',
            hintText: 'Ex.: Maicon, Ana, Mãe',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Seu e-mail', hintText: 'voce@exemplo.com'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passwordCtrl,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Crie uma senha',
            hintText: 'Mínimo 8 caracteres fortes',
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              ),
              tooltip: _obscurePassword ? 'Mostrar senha' : 'Ocultar senha',
            ),
          ),
        ),
        if (pwd.isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: score / 5,
                    minHeight: 6,
                    backgroundColor: p.borderSubtle,
                    valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                strengthLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: strengthColor,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            _buildPasswordRule(context, '8+ caracteres', PasswordPolicy.hasMinLength(pwd)),
            _buildPasswordRule(context, 'Maiúscula', PasswordPolicy.hasUppercase(pwd)),
            _buildPasswordRule(context, 'Minúscula', PasswordPolicy.hasLowercase(pwd)),
            _buildPasswordRule(context, 'Número', PasswordPolicy.hasDigit(pwd)),
            _buildPasswordRule(context, 'Especial (@#!)', PasswordPolicy.hasSpecialChar(pwd)),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _confirmPasswordCtrl,
          obscureText: _obscureConfirmPassword,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => submitSignUp(),
          decoration: InputDecoration(
            labelText: 'Confirme sua senha',
            hintText: 'Digite a senha novamente',
            suffixIcon: IconButton(
              onPressed: () =>
                  setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              tooltip: _obscureConfirmPassword ? 'Mostrar confirmação' : 'Ocultar confirmação',
            ),
          ),
        ),
        if (confirmPwd.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                passwordsMatch ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                size: 15,
                color: passwordsMatch ? p.progress : p.danger,
              ),
              const SizedBox(width: 6),
              Text(
                passwordsMatch ? 'As senhas coincidem' : 'As senhas não coincidem',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: passwordsMatch ? p.progress : p.danger,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: vm.signUp.running ? null : submitSignUp,
          child: const Text('Criar conta e enviar código'),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => vm.goToStep(LoginStep.chooseMethod),
              child: const Text('Voltar'),
            ),
            TextButton(
              onPressed: () => vm.goToStep(LoginStep.signInPassword),
              child: const Text('Já tenho conta'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPasswordRule(BuildContext context, String label, bool met) {
    final p = context.atlantic;
    final color = met ? p.progress : p.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: met ? FontWeight.w700 : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildVerifySignupCode(BuildContext context, LoginViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Confirme seu e-mail', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Enviamos um código de confirmação para ${vm.email}. Digite o código abaixo (ou clique no botão do e-mail) para ativar sua conta.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _codeCtrl,
          keyboardType: TextInputType.number,
          maxLength: 10,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => vm.verifySignupCode.execute(_codeCtrl.text),
          decoration: const InputDecoration(
            labelText: 'Código de confirmação',
            hintText: 'Ex.: 16052170',
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: vm.verifySignupCode.running
              ? null
              : () => vm.verifySignupCode.execute(_codeCtrl.text),
          child: const Text('Confirmar e entrar'),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => vm.goToStep(LoginStep.signInPassword),
              child: const Text('Voltar ao login'),
            ),
            TextButton(
              onPressed: vm.resendCode.running ? null : vm.resendCode.execute,
              child: const Text('Reenviar código'),
            ),
          ],
        ),
      ],
    );
  }
}
