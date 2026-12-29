import 'package:flutter/foundation.dart';

enum AuthProviderType { google, apple, emailOtp, guest }

@immutable
class AuthUser {
  const AuthUser({
    required this.id,
    required this.displayName,
    required this.provider,
    this.email,
    this.avatarUrl,
    this.acceptedTermsVersion = '1.0',
  });

  final String id;
  final String displayName;
  final AuthProviderType provider;
  final String? email;
  final String? avatarUrl;
  final String acceptedTermsVersion;

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'LT';
    if (parts.length == 1) return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  String get providerLabel => switch (provider) {
        AuthProviderType.google => 'Google',
        AuthProviderType.apple => 'Apple',
        AuthProviderType.emailOtp => 'E-mail (código)',
        AuthProviderType.guest => 'Convidado',
      };

  AuthUser copyWith({
    String? displayName,
    String? avatarUrl,
    bool clearAvatar = false,
  }) {
    return AuthUser(
      id: id,
      displayName: displayName ?? this.displayName,
      provider: provider,
      email: email,
      avatarUrl: clearAvatar ? null : (avatarUrl ?? this.avatarUrl),
      acceptedTermsVersion: acceptedTermsVersion,
    );
  }
}
