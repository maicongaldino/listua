import 'package:flutter/material.dart';

import '../themes/atlantic_motion.dart';

/// Animação de entrada suave (fade + slide sutil) a 60 FPS para cards e listas.
///
/// Respeita automaticamente `reducedMotion` do usuário e `disableAnimations` do sistema.
class AtlanticEntrance extends StatelessWidget {
  const AtlanticEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.reducedMotion = false,
  });

  final Widget child;
  final int index;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final clampedIndex = index.clamp(0, 6);
    final duration = AtlanticMotion.duration(
      context,
      normalMs: 260 + (clampedIndex * 45),
      userPrefersReduced: reducedMotion,
    );
    if (duration == Duration.zero) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: AtlanticMotion.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(offset: Offset(0, (1 - value) * 12), child: child),
        );
      },
      child: child,
    );
  }
}
