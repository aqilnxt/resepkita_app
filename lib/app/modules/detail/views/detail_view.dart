import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/detail_controller.dart';

class DetailView extends GetView<DetailController> {
  const DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Obx(() {
        final meal = controller.meal.value;
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              // Lingkaran gelap di balik ikon kembali supaya tetap terbaca di atas foto terang
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: Colors.black45,
                  child: BackButton(color: Colors.white, onPressed: Get.back),
                ),
              ),
              expandedHeight: 280,
              flexibleSpace: FlexibleSpaceBar(
                background: Hero(
                  tag: 'meal-${meal.id}',
                  child: CachedNetworkImage(
                    imageUrl: meal.thumbnail,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) =>
                        ColoredBox(color: scheme.surfaceContainerHighest),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              sliver: SliverList.list(
                children: [
                  Text(
                    meal.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.2),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (meal.category.isNotEmpty)
                        Chip(
                          avatar: const Icon(Icons.category_outlined, size: 18),
                          label: Text(meal.category),
                        ),
                      if (meal.area.isNotEmpty)
                        Chip(
                          avatar: const Icon(Icons.public_rounded, size: 18),
                          label: Text(meal.area),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (controller.isLoading.value)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (controller.errorMessage.value.isNotEmpty)
                    _ErrorBox(
                      message: controller.errorMessage.value,
                      onRetry: controller.loadDetail,
                    )
                  else ...[
                    _SectionTitle(
                      'Bahan-bahan',
                      trailing:
                          '${controller.checkedIngredients.length}/${meal.ingredients.length} siap',
                    ),
                    for (final (index, item) in meal.ingredients.indexed)
                      _IngredientTile(
                        label: item,
                        checked: controller.checkedIngredients.contains(index),
                        onTap: () => controller.toggleIngredient(index),
                      ),
                    const SizedBox(height: 24),
                    _SectionTitle('Langkah Memasak', trailing: '${meal.steps.length} langkah'),
                    for (final (index, step) in meal.steps.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: scheme.primary,
                              foregroundColor: Colors.white,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(step, style: const TextStyle(fontSize: 15, height: 1.55)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        );
      }),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: ElevatedButton.icon(
            onPressed: controller.saveToPlan,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Simpan ke Rencana Masak'),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
      ],
    ),
  );
}

/// Bahan yang bisa dicentang sambil menyiapkan bahan di dapur.
class _IngredientTile extends StatelessWidget {
  const _IngredientTile({required this.label, required this.checked, required this.onTap});

  final String label;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              checked ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: checked ? scheme.primary : scheme.outline,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  color: checked ? scheme.onSurfaceVariant : null,
                  decoration: checked ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(message, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Coba Lagi'),
      ),
    ],
  );
}
