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
                    _SectionTitle('Bahan-bahan (${meal.ingredients.length})'),
                    for (final item in meal.ingredients)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 7, right: 10),
                              child: Icon(Icons.circle, size: 7, color: scheme.primary),
                            ),
                            Expanded(child: Text(item, style: const TextStyle(fontSize: 15))),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    const _SectionTitle('Langkah Memasak'),
                    Text(meal.instructions, style: const TextStyle(fontSize: 15, height: 1.6)),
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
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
  );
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
