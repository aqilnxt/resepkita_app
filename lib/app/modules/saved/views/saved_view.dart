import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/data/models/saved_recipe_model.dart';

import '../controllers/saved_controller.dart';

class SavedView extends GetView<SavedController> {
  const SavedView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Rencana Masak')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primary,
                    foregroundColor: Colors.white,
                    child: Text(controller.email.isEmpty ? '?' : controller.email[0].toUpperCase()),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Masuk sebagai',
                          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                        ),
                        Text(
                          controller.email,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: controller.logout,
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Logout'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: Obx(() => _buildList(scheme))),
        ],
      ),
    );
  }

  Widget _buildList(ColorScheme scheme) {
    if (controller.isLoading.value) return const Center(child: CircularProgressIndicator());

    if (controller.errorMessage.value.isNotEmpty) {
      return Center(child: Text(controller.errorMessage.value, textAlign: TextAlign.center));
    }

    if (controller.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bookmark_border_rounded, size: 64, color: scheme.onSurfaceVariant),
              const SizedBox(height: 16),
              const Text(
                'Rencana Masak Masih Kosong',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Buka resep yang kamu suka, lalu tekan "Simpan ke Rencana Masak".',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: controller.items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _SavedTile(item: controller.items[index]),
    );
  }
}

class _SavedTile extends GetView<SavedController> {
  const _SavedTile({required this.item});

  final SavedRecipeModel item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => controller.openDetail(item),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: item.thumbnail,
                  width: 76,
                  height: 76,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) =>
                      Container(width: 76, height: 76, color: scheme.surfaceContainerHighest),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.mealName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.note.isEmpty ? 'Belum ada catatan' : item.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontStyle: item.note.isEmpty ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    tooltip: 'Ubah catatan',
                    icon: const Icon(Icons.edit_note_rounded),
                    onPressed: () => controller.editNote(item),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade700),
                    onPressed: () => controller.delete(item),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
