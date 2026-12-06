import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/theme/app_colors.dart';
import 'package:resepkita_app/app/core/widgets/app_icon_button.dart';
import 'package:resepkita_app/app/core/widgets/state_message.dart';
import 'package:resepkita_app/app/modules/detail/views/widgets/recipe_items.dart';

import '../controllers/shopping_controller.dart';

class ShoppingView extends GetView<ShoppingController> {
  const ShoppingView({super.key});

  @override
  Widget build(BuildContext context) {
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
        title: const Text('Daftar Belanja'),
      ),
      body: Obx(() => _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;

    if (controller.isLoading.value) return const Center(child: CircularProgressIndicator());

    if (controller.errorMessage.value.isNotEmpty) {
      return StateMessage(
        icon: Icons.wifi_off_rounded,
        title: 'Gagal Memuat',
        message: controller.errorMessage.value,
        actionLabel: 'Coba Lagi',
        actionIcon: Icons.refresh_rounded,
        onAction: controller.load,
      );
    }

    if (controller.items.isEmpty) {
      return StateMessage(
        icon: Icons.shopping_basket_outlined,
        title: 'Daftar Belanja masih kosong',
        message: 'Simpan resep ke Rencana Masak dulu, bahannya otomatis muncul di sini.',
        actionLabel: 'Kembali',
        onAction: Get.back,
      );
    }

    final total = controller.items.length;
    final done = controller.items.where((e) => controller.checked.contains(e.key)).length;

    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
            decoration: BoxDecoration(
              color: t.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$done/$total sudah dibeli', style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Dari ${controller.recipeCount.value} resep di Rencana Masak',
                        style: text.bodyMedium?.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: done / total,
                          minHeight: 6,
                          color: AppColors.primary,
                          backgroundColor: t.background,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: done == 0 ? null : controller.clearChecked,
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final item in controller.items)
            IngredientTile(
              label: item.name,
              subtitle: item.uses.join('\n'),
              checked: controller.checked.contains(item.key),
              onTap: () => controller.toggle(item),
            ),
        ],
      ),
    );
  }
}
