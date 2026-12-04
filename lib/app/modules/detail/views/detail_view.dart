import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/theme/app_colors.dart';
import 'package:resepkita_app/app/core/widgets/app_button.dart';
import 'package:resepkita_app/app/core/widgets/app_icon_button.dart';
import 'package:resepkita_app/app/core/widgets/chips.dart';
import 'package:resepkita_app/app/core/widgets/state_message.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';

import '../controllers/detail_controller.dart';
import 'widgets/recipe_items.dart';

class DetailView extends GetView<DetailController> {
  const DetailView({super.key});

  static const _imageHeight = 340.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      body: Obx(() {
        final meal = controller.meal.value;
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: _imageHeight,
              backgroundColor: t.background,
              automaticallyImplyLeading: false,
              leadingWidth: 68,
              leading: Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Center(
                  child: AppIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Kembali',
                    style: AppIconButtonStyle.primary,
                    onPressed: Get.back,
                  ),
                ),
              ),
              actions: [
                AppIconButton(
                  icon: controller.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  tooltip: controller.isSaved
                      ? 'Sudah di Rencana Masak'
                      : 'Simpan ke Rencana Masak',
                  style: AppIconButtonStyle.surface,
                  onPressed: controller.onPrimaryAction,
                ),
                const SizedBox(width: 20),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'meal-${meal.id}',
                      child: CachedNetworkImage(
                        imageUrl: meal.thumbnail,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => ColoredBox(color: t.skeleton),
                      ),
                    ),
                    // Gradasi atas agar status bar & tombol tetap terbaca di foto terang
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment(0, -0.3),
                          colors: [Color(0x73000000), Color(0x00000000)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Lembar putih yang menimpa foto (sudut atas membulat + garis pegangan)
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(28),
                child: Container(
                  height: 28,
                  decoration: BoxDecoration(
                    color: t.background,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: t.line,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
              sliver: SliverList.list(children: _content(context, meal)),
            ),
          ],
        );
      }),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: t.background,
          border: Border(top: BorderSide(color: t.line)),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(24, 14, 24, 14),
          child: Obx(
            () => AppButton(
              label: controller.isSaved ? 'Lihat Rencana Masak' : 'Simpan ke Rencana Masak',
              icon: controller.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              onPressed: controller.onPrimaryAction,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, MealModel meal) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;

    final header = <Widget>[
      Text(meal.name, style: text.displaySmall),
      if (meal.category.isNotEmpty) ...[
        const SizedBox(height: 2),
        Text(meal.category, style: text.bodyLarge?.copyWith(color: t.textMuted, fontSize: 14)),
      ],
    ];

    if (controller.isLoading.value) {
      return [
        ...header,
        const Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (controller.errorMessage.value.isNotEmpty) {
      return [
        ...header,
        StateMessage(
          icon: Icons.wifi_off_rounded,
          title: 'Gagal Memuat Resep',
          message: controller.errorMessage.value,
          actionLabel: 'Coba Lagi',
          actionIcon: Icons.refresh_rounded,
          onAction: controller.loadDetail,
        ),
      ];
    }

    final steps = meal.steps;
    final current = controller.currentStep;
    final saved = controller.saved.value;

    return [
      ...header,
      const SizedBox(height: 16),
      // 1. Info ringan (bukan tombol)
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          InfoChip(label: '${meal.ingredients.length} bahan', icon: Icons.shopping_basket_outlined),
          InfoChip(label: '${steps.length} langkah', icon: Icons.format_list_numbered_rounded),
          if (meal.area.isNotEmpty) InfoChip(label: meal.area, icon: Icons.location_on_outlined),
        ],
      ),
      // 2. Aksi video: hanya jika resep punya link YouTube
      if (meal.youtubeUrl.isNotEmpty) ...[
        const SizedBox(height: 16),
        AppButton(
          label: 'Tonton di YouTube',
          icon: Icons.play_circle_outline_rounded,
          variant: AppButtonVariant.outline,
          onPressed: controller.openYoutube,
        ),
      ],
      // 3. Catatan: hanya muncul jika resep sudah disimpan
      if (saved != null) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
          decoration: BoxDecoration(
            color: t.primarySoft,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: const Icon(
                  Icons.sticky_note_2_outlined,
                  size: 20,
                  color: AppColors.onPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Catatanmu', style: text.labelSmall?.copyWith(color: t.textSecondary)),
                    const SizedBox(height: 2),
                    Text(
                      saved.note.isEmpty ? 'Belum ada catatan' : saved.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyLarge?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: saved.note.isEmpty ? t.textMuted : t.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              AppIconButton(
                icon: Icons.edit_outlined,
                tooltip: 'Ubah catatan',
                style: AppIconButtonStyle.surface,
                size: 36,
                onPressed: controller.editNote,
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 28),
      _SectionTitle(
        'Bahan-bahan',
        '${controller.checkedIngredients.length}/${meal.ingredients.length} siap',
      ),
      for (final (index, item) in meal.ingredients.indexed)
        IngredientTile(
          label: item,
          checked: controller.checkedIngredients.contains(index),
          onTap: () => controller.toggleIngredient(index),
        ),
      const SizedBox(height: 24),
      _SectionTitle(
        'Langkah Memasak',
        '${controller.completedSteps.length}/${steps.length} selesai',
      ),
      const SizedBox(height: 4),
      for (final (index, step) in steps.indexed)
        StepTile(
          number: index + 1,
          description: step,
          status: controller.completedSteps.contains(index)
              ? StepStatus.done
              : (index == current ? StepStatus.current : StepStatus.next),
          isLast: index == steps.length - 1,
          onTap: () => controller.toggleStep(index),
        ),
    ];
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.trailing);

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(title, style: text.titleLarge)),
          Text(trailing, style: text.bodyMedium?.copyWith(color: context.tokens.textMuted)),
        ],
      ),
    );
  }
}
