import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:resepkita_app/app/core/theme/app_colors.dart';

/// Kerangka kartu berkedip selama data resep dimuat.
class MealGridShimmer extends StatelessWidget {
  const MealGridShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: t.skeleton, borderRadius: BorderRadius.circular(8)),
    );
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      sliver: SliverGrid.builder(
        itemCount: 4,
        gridDelegate: mealGridDelegate,
        itemBuilder: (context, index) => Shimmer.fromColors(
          baseColor: t.skeleton,
          highlightColor: t.background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: t.skeleton,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              bar(120, 16),
              const SizedBox(height: 8),
              bar(80, 12),
            ],
          ),
        ),
      ),
    );
  }
}

const mealGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  mainAxisExtent: 268,
  crossAxisSpacing: 16,
  mainAxisSpacing: 20,
);
