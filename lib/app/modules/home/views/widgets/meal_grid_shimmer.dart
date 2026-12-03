import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Kerangka kartu berkedip selama data resep dimuat.
class MealGridShimmer extends StatelessWidget {
  const MealGridShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: scheme.surfaceContainerHighest,
      highlightColor: scheme.surface,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        gridDelegate: mealGridDelegate,
        itemBuilder: (context, index) => DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

const mealGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  childAspectRatio: 0.78,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
);
