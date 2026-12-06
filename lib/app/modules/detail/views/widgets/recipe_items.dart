import 'package:flutter/material.dart';

import 'package:resepkita_app/app/core/theme/app_colors.dart';

/// Component "Item Bahan" (Dicentang: Ya / Tidak).
class IngredientTile extends StatelessWidget {
  const IngredientTile({
    super.key,
    required this.label,
    required this.checked,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      checked: checked,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            children: [
              _Marker(checked: checked, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: checked ? t.textMuted : t.textPrimary,
                        decoration: checked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                          color: t.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum StepStatus { done, current, next }

/// Component "Item Langkah" (Status: Selesai / Sekarang / Berikutnya), dengan garis waktu.
class StepTile extends StatelessWidget {
  const StepTile({
    super.key,
    required this.number,
    required this.description,
    required this.status,
    required this.isLast,
    required this.onTap,
  });

  final int number;
  final String description;
  final StepStatus status;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final done = status == StepStatus.done;
    return Semantics(
      checked: done,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 24,
                child: Column(
                  children: [
                    const SizedBox(height: 2),
                    status == StepStatus.current
                        ? Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: t.background,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.primary, width: 3),
                            ),
                          )
                        : _Marker(checked: done, size: 22),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 3,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: done ? AppColors.primary : t.unchecked,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 4 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Langkah $number',
                        style: text.titleMedium?.copyWith(
                          color: done ? t.textMuted : t.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: text.bodyMedium?.copyWith(
                          fontSize: 14,
                          height: 1.5,
                          color: done ? t.textMuted : t.textSecondary,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ],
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

class _Marker extends StatelessWidget {
  const _Marker({required this.checked, required this.size});

  final bool checked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: checked ? AppColors.primary : t.background,
        shape: BoxShape.circle,
        border: checked ? null : Border.all(color: t.unchecked, width: 2),
      ),
      child: checked
          ? Icon(Icons.check_rounded, size: size * 0.68, color: AppColors.onPrimary)
          : null,
    );
  }
}
