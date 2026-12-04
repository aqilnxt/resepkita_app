import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:resepkita_app/app/core/theme/app_colors.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';

/// Component "Kartu Resep": foto + label kategori, nama (maks. 2 baris), asal.
class MealCard extends StatelessWidget {
  const MealCard({super.key, required this.meal, this.onTap});

  final MealModel meal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'meal-${meal.id}',
                    child: CachedNetworkImage(
                      imageUrl: meal.thumbnail,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => ColoredBox(color: t.skeleton),
                      errorWidget: (context, url, error) => ColoredBox(
                        color: t.skeleton,
                        child: Icon(Icons.no_photography_outlined, color: t.textMuted),
                      ),
                    ),
                  ),
                  if (meal.category.isNotEmpty)
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(235),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          meal.category,
                          style: text.labelSmall?.copyWith(color: AppColors.onPrimary),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(meal.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleMedium),
          if (meal.area.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 15, color: t.textMuted),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    meal.area,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium?.copyWith(color: t.textMuted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
