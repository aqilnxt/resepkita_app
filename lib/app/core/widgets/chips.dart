import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Component "Chip Kategori" (Dipilih: Ya / Tidak), dibangun di atas ChoiceChip.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = selected ? AppColors.onPrimary : t.textPrimary;
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      avatar: Icon(icon, size: 20, color: fg),
      label: Text(label),
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
      labelPadding: const EdgeInsets.only(left: 2, right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      backgroundColor: t.field,
      selectedColor: AppColors.primary,
      side: BorderSide.none,
      shape: const StadiumBorder(),
    );
  }
}

/// Component "Chip Info": info ringan (bukan tombol), misal "7 bahan".
class InfoChip extends StatelessWidget {
  const InfoChip({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: EdgeInsets.fromLTRB(icon == null ? 12 : 10, 7, 14, 7),
      decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: t.textPrimary),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: t.textPrimary),
          ),
        ],
      ),
    );
  }
}

/// Ikon Material untuk tiap kategori TheMealDB (kategori lain memakai ikon umum).
IconData categoryIcon(String category) => switch (category.toLowerCase()) {
  'semua' => Icons.restaurant_rounded,
  'beef' || 'goat' || 'lamb' => Icons.kebab_dining_rounded,
  'chicken' => Icons.egg_rounded,
  'dessert' => Icons.cake_rounded,
  'seafood' => Icons.set_meal_rounded,
  'pasta' => Icons.ramen_dining_rounded,
  'pork' => Icons.lunch_dining_rounded,
  'vegan' || 'vegetarian' => Icons.eco_rounded,
  'breakfast' => Icons.free_breakfast_rounded,
  'side' => Icons.rice_bowl_rounded,
  'starter' => Icons.tapas_rounded,
  _ => Icons.restaurant_menu_rounded,
};
