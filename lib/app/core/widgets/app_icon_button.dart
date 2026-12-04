import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum AppIconButtonStyle { field, primary, surface, danger }

/// Component "Tombol Ikon" (Gaya: Field / Primary / Surface / Danger).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.style = AppIconButtonStyle.field,
    this.size = 44,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final AppIconButtonStyle style;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg) = switch (style) {
      AppIconButtonStyle.field => (t.field, t.textPrimary),
      AppIconButtonStyle.primary => (AppColors.primary, AppColors.onPrimary),
      AppIconButtonStyle.surface => (t.background, t.textPrimary),
      AppIconButtonStyle.danger => (t.errorSoft, t.error),
    };
    final hit = size < 44 ? 44.0 : size;
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onPressed,
        radius: hit / 2,
        // Area sentuh tetap minimal 44px walau tombol tampil lebih kecil (misal 32px)
        child: SizedBox.square(
          dimension: hit,
          child: Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: size * 0.5, color: fg, semanticLabel: tooltip),
            ),
          ),
        ),
      ),
    );
  }
}
