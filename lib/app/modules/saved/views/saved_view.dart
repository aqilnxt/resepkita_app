import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/theme/app_colors.dart';
import 'package:resepkita_app/app/core/widgets/app_button.dart';
import 'package:resepkita_app/app/core/widgets/app_icon_button.dart';
import 'package:resepkita_app/app/core/widgets/state_message.dart';
import 'package:resepkita_app/app/data/models/saved_recipe_model.dart';

import '../controllers/saved_controller.dart';

class SavedView extends GetView<SavedController> {
  const SavedView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 68,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Center(
            child: AppIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              tooltip: 'Kembali',
              onPressed: Get.back,
            ),
          ),
        ),
        title: const Text('Rencana Masak'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kartu akun: email + Logout (rubrik: info pengguna & tombol Logout)
          Container(
            margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
            decoration: BoxDecoration(
              color: t.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    controller.email.isEmpty ? '?' : controller.email[0].toUpperCase(),
                    style: text.titleLarge?.copyWith(color: AppColors.onPrimary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Masuk sebagai', style: text.bodyMedium?.copyWith(fontSize: 12)),
                      Text(
                        controller.email,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium?.copyWith(fontSize: 15),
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
                    foregroundColor: t.error,
                    backgroundColor: t.background,
                    side: BorderSide(color: t.error.withAlpha(90), width: 1.5),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    textStyle: text.labelMedium,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: Obx(() => _buildList(context))),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;

    if (controller.isLoading.value) return const Center(child: CircularProgressIndicator());

    if (controller.errorMessage.value.isNotEmpty) {
      return StateMessage(
        icon: Icons.wifi_off_rounded,
        title: 'Gagal Memuat',
        message: controller.errorMessage.value,
      );
    }

    if (controller.items.isEmpty) {
      return StateMessage(
        icon: Icons.bookmark_border_rounded,
        title: 'Rencana Masak masih kosong',
        message: 'Buka resep yang kamu suka, lalu tekan "Simpan ke Rencana Masak".',
        actionLabel: 'Cari Resep',
        actionIcon: Icons.search_rounded,
        onAction: controller.openHome,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: [
        Row(
          children: [
            Expanded(child: Text('Tersimpan', style: text.titleLarge)),
            Text(
              '${controller.items.length} resep',
              style: text.bodyMedium?.copyWith(color: t.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AppButton(
          label: 'Lihat Daftar Belanja',
          icon: Icons.shopping_basket_outlined,
          variant: AppButtonVariant.outline,
          onPressed: controller.openShopping,
        ),
        const SizedBox(height: 16),
        for (final item in controller.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SavedTile(item: item),
          ),
      ],
    );
  }
}

/// Component "Kartu Tersimpan".
class _SavedTile extends GetView<SavedController> {
  const _SavedTile({required this.item});

  final SavedRecipeModel item;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Material(
      color: t.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: t.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => controller.openDetail(item),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: CachedNetworkImage(
                  imageUrl: item.thumbnail,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) =>
                      Container(width: 80, height: 80, color: t.skeleton),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.mealName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium,
                    ),
                    if (item.category.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: t.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(item.category, style: text.labelSmall),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      item.note.isEmpty ? 'Belum ada catatan' : item.note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        fontSize: 12,
                        color: item.note.isEmpty ? t.textMuted : t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIconButton(
                    icon: Icons.edit_outlined,
                    tooltip: 'Ubah catatan',
                    size: 32,
                    onPressed: () => controller.editNote(item),
                  ),
                  AppIconButton(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'Hapus',
                    size: 32,
                    style: AppIconButtonStyle.danger,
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
