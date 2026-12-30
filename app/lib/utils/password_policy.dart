/// Política de senha forte do Listua para criação de conta.
class PasswordPolicy {
  const PasswordPolicy._();

  static const int minLength = 8;

  static bool hasMinLength(String value) => value.length >= minLength;
  static bool hasUppercase(String value) => RegExp(r'[A-Z]').hasMatch(value);
  static bool hasLowercase(String value) => RegExp(r'[a-z]').hasMatch(value);
  static bool hasDigit(String value) => RegExp(r'\d').hasMatch(value);
  static bool hasSpecialChar(String value) => RegExp(r'[^A-Za-z0-9\s]').hasMatch(value);

  static int satisfiedCount(String value) {
    var count = 0;
    if (hasMinLength(value)) count++;
    if (hasUppercase(value)) count++;
    if (hasLowercase(value)) count++;
    if (hasDigit(value)) count++;
    if (hasSpecialChar(value)) count++;
    return count;
  }

  static bool isStrong(String value) => satisfiedCount(value) == 5;

  /// Retorna uma mensagem amigável caso a senha não cumpra os requisitos mínimos.
  static String? validate(String value) {
    if (!hasMinLength(value)) {
      return 'A senha deve ter pelo menos $minLength caracteres.';
    }
    if (!hasUppercase(value)) {
      return 'Inclua pelo menos 1 letra maiúscula na senha.';
    }
    if (!hasLowercase(value)) {
      return 'Inclua pelo menos 1 letra minúscula na senha.';
    }
    if (!hasDigit(value)) {
      return 'Inclua pelo menos 1 número na senha.';
    }
    if (!hasSpecialChar(value)) {
      return 'Inclua pelo menos 1 caractere especial (ex.: @, #, !, \$).';
    }
    return null;
  }
}
