import 'package:flutter/material.dart';

/// Paleta oficial Atlântico do Listua com contraste WCAG AA/AAA nos dois temas.
@immutable
class AtlanticPalette extends ThemeExtension<AtlanticPalette> {
  const AtlanticPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primarySoft,
    required this.onPrimary,
    required this.progress,
    required this.progressSoft,
    required this.warning,
    required this.danger,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSubtle;
  final Color borderSubtle;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color primarySoft;
  final Color onPrimary;
  final Color progress;
  final Color progressSoft;
  final Color warning;
  final Color danger;

  static const dark = AtlanticPalette(
    canvas: Color(0xFF0B1B2B),
    surface: Color(0xFF13273A),
    surfaceElevated: Color(0xFF19334A),
    surfaceSubtle: Color(0xFF1E3C56),
    borderSubtle: Color(0xFF24445F),
    textPrimary: Color(0xFFEDF3F7),
    textSecondary: Color(0xFFA9BAC9),
    textMuted: Color(0xFF7A92A6),
    primary: Color(0xFF78B8F5),
    primarySoft: Color(0xFFA8D4F8),
    onPrimary: Color(0xFF081624),
    progress: Color(0xFF62D6B8),
    progressSoft: Color(0xFF163B3D),
    warning: Color(0xFFF5B971),
    danger: Color(0xFFF27B82),
  );

  static const light = AtlanticPalette(
    canvas: Color(0xFFDCE4EC),
    surface: Color(0xFFE5ECF2),
    surfaceElevated: Color(0xFFEDF2F6),
    surfaceSubtle: Color(0xFFD1DCE6),
    borderSubtle: Color(0xFFBCCAD8),
    textPrimary: Color(0xFF11202E),
    textSecondary: Color(0xFF3E5366),
    textMuted: Color(0xFF576C80),
    primary: Color(0xFF1A5FA6),
    primarySoft: Color(0xFFCDE0F2),
    onPrimary: Color(0xFFEDF2F6),
    progress: Color(0xFF138268),
    progressSoft: Color(0xFFCBE6DF),
    warning: Color(0xFFA85F0C),
    danger: Color(0xFFB8323F),
  );

  @override
  AtlanticPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? borderSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? primarySoft,
    Color? onPrimary,
    Color? progress,
    Color? progressSoft,
    Color? warning,
    Color? danger,
  }) {
    return AtlanticPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      onPrimary: onPrimary ?? this.onPrimary,
      progress: progress ?? this.progress,
      progressSoft: progressSoft ?? this.progressSoft,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  AtlanticPalette lerp(ThemeExtension<AtlanticPalette>? other, double t) {
    if (other is! AtlanticPalette) return this;
    return AtlanticPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      progress: Color.lerp(progress, other.progress, t)!,
      progressSoft: Color.lerp(progressSoft, other.progressSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension AtlanticPaletteContext on BuildContext {
  AtlanticPalette get atlantic =>
      Theme.of(this).extension<AtlanticPalette>() ?? AtlanticPalette.dark;
}
