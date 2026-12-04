import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/core/services/theme_service.dart';
import 'package:resepkita_app/app/core/theme/app_colors.dart';
import 'package:resepkita_app/app/core/widgets/app_icon_button.dart';
import 'package:resepkita_app/app/core/widgets/brand_logo.dart';
import 'package:resepkita_app/app/core/widgets/chips.dart';
import 'package:resepkita_app/app/core/widgets/offline_banner.dart';
import 'package:resepkita_app/app/core/widgets/state_message.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

import '../controllers/home_controller.dart';
import 'widgets/meal_card.dart';
import 'widgets/meal_grid_shimmer.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.fetchMeals,
          child: Obx(
            () => CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _Header(controller: controller)),
                ..._content(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content() {
    if (controller.isLoading.value) {
      return [const _SectionTitle(trailing: null), const MealGridShimmer()];
    }

    if (controller.errorMessage.value.isNotEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateMessage(
            icon: Icons.wifi_off_rounded,
            title: 'Gagal Memuat Resep',
            message: controller.errorMessage.value,
            actionLabel: 'Coba Lagi',
            actionIcon: Icons.refresh_rounded,
            onAction: controller.fetchMeals,
          ),
        ),
      ];
    }

    final meals = controller.visibleMeals;
    if (meals.isEmpty) {
      final keyword = controller.keyword.value;
      final category = controller.selectedCategory.value;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateMessage(
            icon: Icons.search_off_rounded,
            title: 'Resep Tidak Ditemukan',
            message: keyword.isEmpty
                ? 'Belum ada resep di kategori $category.'
                : 'Tidak ada resep "$keyword" di kategori $category.',
            actionLabel: 'Reset Pencarian & Filter',
            onAction: controller.resetFilters,
          ),
        ),
      ];
    }

    return [
      _SectionTitle(trailing: '${meals.length} resep'),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        sliver: SliverGrid.builder(
          itemCount: meals.length,
          gridDelegate: mealGridDelegate,
          itemBuilder: (context, index) {
            final meal = meals[index];
            return MealCard(meal: meal, onTap: () => controller.openDetail(meal));
          },
        ),
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final auth = AuthService.to;

    // Obx di sini: widget anak dibangun di luar Obx milik CustomScrollView
    return Obx(() {
      final name = auth.isLoggedIn.value ? auth.currentEmail.value.split('@').first : 'Koki';
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AppBar sesuai wireframe: judul kiri, tema / Rencana Masak / akun kanan
            Row(
              children: [
                const BrandLogo(size: 40),
                const SizedBox(width: 10),
                Expanded(child: Text('ResepKita', style: text.titleLarge?.copyWith(fontSize: 20))),
                AppIconButton(
                  icon: ThemeService.to.isDark.value
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  tooltip: ThemeService.to.isDark.value ? 'Mode Terang' : 'Mode Gelap',
                  onPressed: ThemeService.to.toggle,
                ),
                const SizedBox(width: 4),
                AppIconButton(
                  icon: Icons.bookmark_border_rounded,
                  tooltip: 'Rencana Masak',
                  onPressed: controller.openSaved,
                ),
                const SizedBox(width: 4),
                auth.isLoggedIn.value
                    ? Tooltip(
                        message: auth.currentEmail.value,
                        child: InkResponse(
                          onTap: controller.openSaved,
                          radius: 24,
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.primary,
                            child: Text(
                              name.characters.first.toUpperCase(),
                              style: text.titleMedium?.copyWith(color: AppColors.onPrimary),
                            ),
                          ),
                        ),
                      )
                    : AppIconButton(
                        icon: Icons.person_outline_rounded,
                        tooltip: 'Masuk',
                        style: AppIconButtonStyle.primary,
                        onPressed: () => Get.toNamed(Routes.LOGIN),
                      ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Halo, $name!', style: text.bodyLarge?.copyWith(color: t.textMuted)),
            const SizedBox(height: 4),
            Text('Mau masak apa', style: text.headlineSmall?.copyWith(fontSize: 26)),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'hari ini?',
                style: text.headlineSmall?.copyWith(fontSize: 26, color: AppColors.onPrimary),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: controller.searchController,
              onChanged: controller.onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari resep, misal: chicken',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: controller.searchInput.value.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: controller.clearSearch,
                      ),
              ),
            ),
            const SizedBox(height: 16),
            // Bonus A: filter kategori berbentuk chip, sinkron dengan pencarian
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: controller.categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = controller.categories[index];
                  return CategoryChip(
                    label: category,
                    icon: categoryIcon(category),
                    selected: category == controller.selectedCategory.value,
                    onSelected: () => controller.selectCategory(category),
                  );
                },
              ),
            ),
            if (controller.isOffline.value) ...[
              const SizedBox(height: 16),
              OfflineBanner(onReload: controller.fetchMeals),
            ],
            const SizedBox(height: 8),
          ],
        ),
      );
    });
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.trailing});

  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            Expanded(child: Text('Resep Populer', style: text.titleLarge)),
            if (trailing != null)
              Text(trailing!, style: text.bodyMedium?.copyWith(color: context.tokens.textMuted)),
          ],
        ),
      ),
    );
  }
}
