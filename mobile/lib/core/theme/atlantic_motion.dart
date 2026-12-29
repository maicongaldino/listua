import 'package:flutter/material.dart';

/// Utilitário de animações 60 FPS que respeita movimento reduzido do sistema e do usuário.
class AtlanticMotion {
  static bool isReduced(BuildContext context, {bool userPrefersReduced = false}) {
    final media = MediaQuery.maybeOf(context);
    return userPrefersReduced || (media?.disableAnimations ?? false);
  }

  static Duration duration(
    BuildContext context, {
    int normalMs = 260,
    bool userPrefersReduced = false,
  }) {
    if (isReduced(context, userPrefersReduced: userPrefersReduced)) {
      return const Duration(milliseconds: 1);
    }
    return Duration(milliseconds: normalMs);
  }

  static const Curve easeOut = Curves.easeOutCubic;
}
