import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../themes/atlantic_colors.dart';
import '../themes/atlantic_motion.dart';
import 'listua_logo.dart';

/// Micro-header compacto e translúcido estilo iOS com marca, toggle rápido de tema e avatar de perfil.
class AtlanticCompactHeader extends StatelessWidget {
  const AtlanticCompactHeader({
    super.key,
    required this.userInitials,
    required this.userName,
    required this.isDark,
    required this.reducedMotion,
    required this.onToggleTheme,
    required this.onOpenProfile,
  });

  final String userInitials;
  final String userName;
  final bool isDark;
  final bool reducedMotion;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final glassBg = isDark
        ? const Color(0xFF0F2133).withValues(alpha: 0.72)
        : const Color(0xFFE5ECF2).withValues(alpha: 0.78);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: glassBg,
            border: Border(
              bottom: BorderSide(
                color: isDark
                    ? p.primarySoft.withValues(alpha: 0.16)
                    : p.borderSubtle.withValues(alpha: 0.9),
                width: 0.8,
              ),
            ),
          ),
          child: Row(
            children: [
              const ListuaLogo(size: 24),
              const Spacer(),
              Semantics(
                button: true,
                label: isDark ? 'Alternar para tema claro' : 'Alternar para tema escuro',
                child: IconButton(
                  tooltip: isDark ? 'Tema claro (cinza suave)' : 'Tema escuro (Atlântico)',
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onToggleTheme();
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: p.surfaceElevated.withValues(alpha: 0.75),
                    foregroundColor: p.primary,
                    minimumSize: const Size(38, 38),
                    padding: EdgeInsets.zero,
                  ),
                  icon: AnimatedSwitcher(
                    duration: AtlanticMotion.duration(
                      context,
                      normalMs: 220,
                      userPrefersReduced: reducedMotion,
                    ),
                    transitionBuilder: (child, anim) => RotationTransition(
                      turns: Tween(begin: 0.75, end: 1.0).animate(anim),
                      child: FadeTransition(opacity: anim, child: child),
                    ),
                    child: Icon(
                      isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                      key: ValueKey(isDark),
                      size: 19,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Abrir perfil de $userName',
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onOpenProfile();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: p.progress.withValues(alpha: 0.8), width: 1.5),
                    ),
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: p.primary,
                      foregroundColor: p.onPrimary,
                      child: Text(
                        userInitials,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AtlanticNavItem {
  const AtlanticNavItem({required this.label, required this.icon, required this.selectedIcon});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Navbar inferior translúcida estilo Apple (Liquid Glass / Frosted Dock com BackdropFilter).
class AtlanticAppleNavBar extends StatelessWidget {
  const AtlanticAppleNavBar({
    super.key,
    required this.selectedIndex,
    required this.items,
    required this.reducedMotion,
    required this.onSelected,
  });

  final int selectedIndex;
  final List<AtlanticNavItem> items;
  final bool reducedMotion;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dur = AtlanticMotion.duration(context, normalMs: 220, userPrefersReduced: reducedMotion);

    final glassBg = isDark
        ? const Color(0xFF0F2235).withValues(alpha: 0.72)
        : const Color(0xFFE5ECF2).withValues(alpha: 0.78);

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomGap = bottomInset > 0 ? (bottomInset * 0.35).clamp(4.0, 12.0) : 6.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, bottomGap),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            decoration: BoxDecoration(
              color: glassBg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDark
                    ? p.primarySoft.withValues(alpha: 0.24)
                    : p.borderSubtle.withValues(alpha: 0.95),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: List.generate(items.length, (idx) {
                final item = items[idx];
                final selected = idx == selectedIndex;

                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: selected,
                    label: item.label,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onSelected(idx);
                      },
                      child: AnimatedContainer(
                        duration: dur,
                        curve: AtlanticMotion.easeOut,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? (isDark
                                    ? p.primary.withValues(alpha: 0.18)
                                    : p.primary.withValues(alpha: 0.14))
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              selected ? item.selectedIcon : item.icon,
                              size: 21,
                              color: selected ? p.primary : p.textSecondary,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? p.primary : p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra lateral translúcida estilo Apple para telas largas (Desktop Web / Tablet >= 840px).
class AtlanticGlassSideRail extends StatelessWidget {
  const AtlanticGlassSideRail({
    super.key,
    required this.selectedIndex,
    required this.items,
    required this.reducedMotion,
    required this.onSelected,
  });

  final int selectedIndex;
  final List<AtlanticNavItem> items;
  final bool reducedMotion;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dur = AtlanticMotion.duration(context, normalMs: 220, userPrefersReduced: reducedMotion);

    final glassBg = isDark
        ? const Color(0xFF0F2235).withValues(alpha: 0.68)
        : const Color(0xFFE5ECF2).withValues(alpha: 0.76);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            width: 216,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: glassBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? p.primarySoft.withValues(alpha: 0.20)
                    : p.borderSubtle.withValues(alpha: 0.95),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Text(
                    'NAVEGAÇÃO',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                      color: p.textSecondary,
                    ),
                  ),
                ),
                ...List.generate(items.length, (idx) {
                  final item = items[idx];
                  final selected = idx == selectedIndex;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Semantics(
                      button: true,
                      selected: selected,
                      label: item.label,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => onSelected(idx),
                        child: AnimatedContainer(
                          duration: dur,
                          curve: AtlanticMotion.easeOut,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? (isDark
                                      ? p.primary.withValues(alpha: 0.18)
                                      : p.primary.withValues(alpha: 0.14))
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected
                                  ? p.primary.withValues(alpha: 0.28)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected ? item.selectedIcon : item.icon,
                                size: 20,
                                color: selected ? p.primary : p.textSecondary,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                  color: selected ? p.primary : p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                  child: Text(
                    'Listua Multiplataforma',
                    style: TextStyle(fontSize: 11, color: p.textSecondary.withValues(alpha: 0.8)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
